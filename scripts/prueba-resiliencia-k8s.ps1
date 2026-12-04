param(
    [string]$Namespace = 'apf2-aspefo',
    [string]$BaseUrl = 'http://localhost:30080',
    [int]$TimeoutSec = 180,
    [switch]$SkipBackup
)

$ErrorActionPreference = 'Stop'
$RootDir = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
Push-Location $RootDir
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$EvidenceDir = Join-Path $RootDir 'docs\evidencias'
$BackupDir = Join-Path $RootDir 'evidencias\backups'
$LogFile = Join-Path $EvidenceDir "E-13-resiliencia-k8s-$Stamp.log"
$DumpPath = Join-Path $BackupDir "k8s-backup-$Stamp.sql"
$MysqlCmd = 'mysql -u root -p"$MYSQL_ROOT_PASSWORD" enao -N'

function Test-LastExit {
    param([string]$Context)
    if ($LASTEXITCODE -ne 0) { throw "$Context (codigo $LASTEXITCODE)" }
}

function Test-Health {
    try {
        $health = Invoke-RestMethod -Uri "$BaseUrl/api/health" -TimeoutSec 5
        return ($health.status -eq 'UP' -and $health.database -eq 'UP')
    } catch {
        return $false
    }
}

function Invoke-Mysql {
    param(
        [string]$Pod,
        [string]$Sql
    )
    $Sql | kubectl -n $Namespace exec -i $Pod -- sh -lc $MysqlCmd
    Test-LastExit "No se pudo ejecutar MySQL en $Pod"
}

function Get-PodName {
    param([string]$Label)
    $pod = kubectl -n $Namespace get pods -l app.kubernetes.io/component=$Label -o jsonpath='{.items[0].metadata.name}'
    if ([string]::IsNullOrWhiteSpace($pod)) {
        throw "No se encontro pod de $Label"
    }
    return $pod
}

try {
    New-Item -ItemType Directory -Force -Path $EvidenceDir, $BackupDir | Out-Null
    Start-Transcript -Path $LogFile -Append | Out-Null

    Write-Host "== Prueba de falla y recuperacion Kubernetes =="
    Write-Host "Namespace: $Namespace"
    Write-Host "Base API: $BaseUrl"
    Write-Host "Timeout: $TimeoutSec s"
    Write-Host ""

    kubectl -n $Namespace get deployments,statefulsets,pods,services --no-headers
    Test-LastExit "No hay acceso al cluster o namespace"

    if (-not (Test-Health)) { throw "El health endpoint no estaba UP antes de la prueba" }
    Write-Host "[OK]   Estado inicial UP"

    Write-Host ""
    Write-Host "== 1) Fallo del backend y self-healing =="
    $oldBackendPod = Get-PodName -Label backend
    Write-Host "Pod eliminado: $oldBackendPod"
    $started = Get-Date
    kubectl -n $Namespace delete pod $oldBackendPod
    Test-LastExit "No se pudo eliminar el pod del backend"

    $newBackendPod = $null
    for ($i = 1; $i -le $TimeoutSec; $i += 5) {
        $pod = Get-PodName -Label backend
        if ($pod -ne $oldBackendPod) { $newBackendPod = $pod; break }
        Start-Sleep -Seconds 5
    }
    if (-not $newBackendPod) { throw "El backend no recupero un pod nuevo en $TimeoutSec s" }
    kubectl -n $Namespace wait --for=condition=Ready pod/$newBackendPod --timeout="$($TimeoutSec)s" | Out-Null
    Test-LastExit "El nuevo pod de backend no quedo Ready"
    $recovered = $false
    for ($i = 1; $i -le 60; $i++) {
        if (Test-Health) { $recovered = $true; break }
        Start-Sleep -Seconds 1
    }
    if (-not $recovered) { throw "El health endpoint no recupero UP tras self-healing" }
    $rto = [int](New-TimeSpan -Start $started -End (Get-Date)).TotalSeconds
    Write-Host "[OK]   Nuevo pod Ready: $newBackendPod"
    Write-Host "[OK]   RTO observado con self-healing: $rto s"

    if (-not $SkipBackup) {
        Write-Host ""
        Write-Host "== 2) Backup, drop y restore en Kubernetes =="
        $dbPod = Get-PodName -Label db
        $testTable = "backup_restore_" + ($Stamp -replace "[^a-zA-Z0-9_]", "_")
        $createSql = "CREATE TABLE if not exists $testTable (id int auto_increment primary key, marker varchar(64) not null); INSERT INTO $testTable (marker) VALUES ('before-restore');"
        Invoke-Mysql -Pod $dbPod -Sql $createSql | Out-Null

        $dumpCmd = 'mysqldump --opt --single-transaction --routines --triggers -u root -p"$MYSQL_ROOT_PASSWORD" --databases enao'
        kubectl -n $Namespace exec $dbPod -- sh -lc $dumpCmd > $DumpPath
        Test-LastExit "No se pudo generar el backup"
        if ((Get-Item $DumpPath).Length -lt 1000) { throw "El backup parece vacio" }
        # Normaliza el backup a UTF-8 sin BOM para que sea portable y auditable.
        $utf16 = [System.IO.File]::ReadAllText($DumpPath, [System.Text.Encoding]::Unicode)
        [System.IO.File]::WriteAllText($DumpPath, $utf16, [System.Text.UTF8Encoding]::new($false))
        Write-Host "[OK]   Backup guardado en $DumpPath"

        $dropSql = "DROP TABLE if exists $testTable;"
        Invoke-Mysql -Pod $dbPod -Sql $dropSql | Out-Null

        Get-Content -LiteralPath $DumpPath -Raw | kubectl -n $Namespace exec -i $dbPod -- sh -lc $MysqlCmd
        Test-LastExit "El restore no completo"
        $countSql = "SELECT COUNT(*) FROM $testTable;"
        $recoveredCount = (Invoke-Mysql -Pod $dbPod -Sql $countSql) | Select-Object -Last 1
        if ("$recoveredCount" -ne '1') { throw "Restore devolvio $recoveredCount registros, se esperaba 1" }
        Write-Host "[OK]   Restore verificado: 1 registro"
    }

    Write-Host ""
    Write-Host "== 3) Fallo de la base de datos y persistencia con PVC =="
    $dbPod = Get-PodName -Label db
    $countSql = "SELECT COUNT(*) FROM applicants;"
    $beforeCount = (Invoke-Mysql -Pod $dbPod -Sql $countSql) | Select-Object -Last 1
    Write-Host "applicants antes: $beforeCount"

    kubectl -n $Namespace delete pod $dbPod
    Test-LastExit "No se pudo eliminar el pod de base de datos"
    kubectl -n $Namespace rollout status statefulset/db --timeout="$($TimeoutSec)s"
    Test-LastExit "El StatefulSet de base de datos no volvio a Ready"
    $dbPod = Get-PodName -Label db
    kubectl -n $Namespace wait --for=condition=Ready pod/$dbPod --timeout="$($TimeoutSec)s" | Out-Null
    Test-LastExit "El nuevo pod de base de datos no quedo Ready"

    $afterCount = (Invoke-Mysql -Pod $dbPod -Sql $countSql) | Select-Object -Last 1
    Write-Host "applicants despues: $afterCount"
    if ("$beforeCount" -ne "$afterCount") { throw "La persistencia de applicants cambio tras reinicio del pod" }
    Write-Host "[OK]   Persistencia con PVC verificada"

    Write-Host ""
    Write-Host "== Resultado final: pruebas Kubernetes comprobadas =="
    Write-Host "RTO backend: $rto s"
    Write-Host "Evidencia: $LogFile"
}
catch {
    Write-Host "[FALLA] $($_.Exception.Message)"
    exit 1
}
finally {
    try { Stop-Transcript | Out-Null } catch { }
    Pop-Location
}
