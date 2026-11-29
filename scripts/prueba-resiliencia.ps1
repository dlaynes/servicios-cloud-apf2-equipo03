# =====================================================================
# Prueba de resiliencia controlada (PowerShell + Docker Compose).
#
# Uso:
#   .\scripts\prueba-resiliencia.ps1
#   .\scripts\prueba-resiliencia.ps1 -BaseUrl http://localhost:8080
# =====================================================================
[CmdletBinding()]
param(
    [string]$BaseUrl = 'http://localhost:8080',
    [string]$EnvFile = '.env'
)

$ErrorActionPreference = 'Stop'
$RootDir = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
Push-Location $RootDir

$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$BackupDir = Join-Path $RootDir 'evidencias\backups'
$EvidenceDir = Join-Path $RootDir 'docs\evidencias'
$LogPath = Join-Path $EvidenceDir "E-11-resiliencia-$Stamp.log"
$DumpPath = Join-Path $BackupDir "backup-$Stamp.sql"
$ComposeFile = Join-Path $RootDir 'docker\compose.yaml'
$ComposeBase = @('compose', '-f', $ComposeFile, '--env-file', $EnvFile)

function Write-Info {
    param([string]$Message)
    Write-Host $Message
}

function Write-Ok {
    param([string]$Message)
    Write-Host "[OK]   $Message"
}

function Write-Fail {
    param([string]$Message)
    Write-Host "[FALLA] $Message"
}

function Test-LastExit {
    param([string]$Context)
    if ($LASTEXITCODE -ne 0) {
        throw "$Context (codigo $LASTEXITCODE)"
    }
}

function Invoke-Compose {
    param([string[]]$Arguments)
    $output = & docker @ComposeBase @Arguments
    Test-LastExit "docker compose $($Arguments -join ' ')"
    return $output
}

function Invoke-SqlScalar {
    param([string]$Sql)
    # Enviamos el SQL por stdin para evitar problemas con comillas y punto y
    # coma al pasar comandos compuestos desde PowerShell hacia sh.
    $mysqlCommand = 'exec mysql -u root -p"$MYSQL_ROOT_PASSWORD" enao -N'
    $result = $Sql | & docker @ComposeBase @('exec', '-T', 'db', 'sh', '-lc', $mysqlCommand)
    Test-LastExit "Ejecucion SQL en db"
    return ($result | Select-Object -Last 1)
}

try {
    New-Item -ItemType Directory -Force -Path $BackupDir, $EvidenceDir | Out-Null
    Start-Transcript -Path $LogPath -Append | Out-Null

    Write-Info "== Prueba de resiliencia controlada =="
    Write-Info ("Fecha: " + (Get-Date -Format o))
    Write-Info ("Stack: docker/compose.yaml")
    Write-Info ("Base API: $BaseUrl")
    Write-Info ""

    if (-not (Test-Path $EnvFile)) {
        throw "No existe el archivo de entorno $EnvFile"
    }
    Write-Ok "Archivo de entorno presente: $EnvFile"

    & docker @ComposeBase 'ps' | Out-Null
    Test-LastExit "Docker/Compose no disponible o .env invalido"
    Write-Ok "Docker/Compose disponible"

    # 1) Reinicio de backend y deteccion por healthcheck.
    Write-Info ""
    Write-Info "== 1) Reinicio de backend y salto por /api/health =="
    $backendIds = (& docker @ComposeBase 'ps', '-q', 'backend') | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
    Test-LastExit "No se pudo obtener el contenedor backend"
    if (-not $backendIds -or @($backendIds).Count -eq 0) {
        throw "No hay contenedor del servicio backend en marcha"
    }

    $backendStatuses = foreach ($id in $backendIds) {
        & docker inspect --format '{{.State.Health.Status}}' $id
    }
    Test-LastExit "No se pudo leer el healthcheck del backend"
    Write-Info ("Estado antes: " + ($backendStatuses -join ', '))

    Write-Info "Reinicio del servicio backend..."
    & docker @ComposeBase 'restart', 'backend' | Out-Null
    Test-LastExit "No se pudo reiniciar backend"

    $recovered = $false
    for ($attempt = 1; $attempt -le 36; $attempt++) {
        $backendStatuses = foreach ($id in $backendIds) {
            & docker inspect --format '{{.State.Health.Status}}' $id
        }
        $unhealthyCount = @($backendStatuses | Where-Object { $_ -ne 'healthy' }).Count
        if ($unhealthyCount -eq 0) {
            $recovered = $true
            break
        }
        Start-Sleep -Seconds 5
    }
    if (-not $recovered) {
        throw "backend no regreso a healthy en 180 s"
    }
    Write-Ok ("backend healthy despues del reinicio. Estado: " + ($backendStatuses -join ', '))

    $health = Invoke-RestMethod -Uri "$BaseUrl/api/health" -TimeoutSec 5
    if ($health.status -ne 'UP') {
        throw "$BaseUrl/api/health no confirma estado UP"
    }
    Write-Ok "API publica responde UP y la base de datos esta accesible"
    Write-Info "RTO observado por healthcheck: hasta 180 s en esta corrida."

    # 2) Backup y restauracion de tabla de prueba.
    Write-Info ""
    Write-Info "== 2) Backup y restore de una tabla de prueba =="
    $tableSuffix = ($Stamp -replace '[^A-Za-z0-9_]', '_')
    $testTable = "backup_restore_test_$tableSuffix"
    $dbId = (& docker @ComposeBase 'ps', '-q', 'db') | Select-Object -First 1
    Test-LastExit "No se pudo obtener el contenedor db"
    if ([string]::IsNullOrWhiteSpace($dbId)) {
        throw "No hay contenedor del servicio db en marcha"
    }

    $tableSql = "CREATE TABLE if not exists $testTable (id int auto_increment primary key, marker varchar(64) not null); INSERT INTO $testTable (marker) VALUES ('before-restore');"
    Invoke-SqlScalar $tableSql | Out-Null
    Write-Ok "Tabla de prueba creada antes del backup: $testTable"

    $mysqldumpCommand = "exec mysqldump --opt --single-transaction --routines --triggers -u root -p`"`$MYSQL_ROOT_PASSWORD`" --databases enao"
    $dumpContent = Invoke-Compose @('exec', '-T', 'db', 'sh', '-lc', $mysqldumpCommand)
    if (-not $dumpContent) {
        throw "El backup esta vacio"
    }
    [System.IO.File]::WriteAllLines($DumpPath, [string[]]$dumpContent, [System.Text.UTF8Encoding]::new($false))
    Write-Ok "Backup guardado en $DumpPath"

    $dropSql = "DROP TABLE if exists $testTable;"
    Invoke-SqlScalar $dropSql | Out-Null
    Write-Info "Tabla de prueba eliminada. Ahora restaurar..."

    & docker @ComposeBase 'stop', 'backend', 'frontend' | Out-Null
    Test-LastExit "No se pudo detener backend/frontend para el restore"

    $remoteDumpPath = "/tmp/backup-$Stamp.sql"
    & docker cp $DumpPath "$($dbId):$remoteDumpPath"
    Test-LastExit "No se pudo copiar el backup al contenedor db"

    $restoreCommand = "exec mysql -u root -p`"`$MYSQL_ROOT_PASSWORD`" enao < $remoteDumpPath"
    & docker @ComposeBase 'exec', '-T', 'db', 'sh', '-lc', $restoreCommand | Out-Null
    Test-LastExit "El restore no se completo"

    & docker @ComposeBase 'exec', '-T', 'db', 'rm', '-f', $remoteDumpPath | Out-Null
    & docker @ComposeBase 'start', 'backend', 'frontend' | Out-Null
    Test-LastExit "No se pudo reiniciar backend/frontend despues del restore"

    $recoveredCount = Invoke-SqlScalar "SELECT COUNT(*) FROM $testTable;"
    Write-Info "Registros recuperados de la tabla de prueba: $recoveredCount"
    if ($recoveredCount -ne '1') {
        throw "La restauracion no devolvio 1 registro"
    }
    Write-Ok "RESTAURACION OK"
    Invoke-SqlScalar "DROP TABLE if exists $testTable;" | Out-Null
    Write-Ok "Backup conservado como evidencia en $DumpPath"

    # 3) Persistencia tras reinicio de db.
    Write-Info ""
    Write-Info "== 3) Persistencia tras reinicio de la base de datos =="
    $beforeCount = Invoke-SqlScalar "SELECT COUNT(*) FROM applicants;"
    Write-Info "applicants antes: $beforeCount"

    & docker @ComposeBase 'restart', 'db' | Out-Null
    Test-LastExit "No se pudo reiniciar db"

    $dbReady = $false
    for ($attempt = 1; $attempt -le 18; $attempt++) {
        $dbStatus = & docker inspect --format '{{.State.Health.Status}}' $dbId
        if ($dbStatus -eq 'healthy') {
            $dbReady = $true
            break
        }
        Start-Sleep -Seconds 5
    }
    if (-not $dbReady) {
        throw "db no regreso a healthy despues del reinicio"
    }
    Write-Ok "db healthy despues del reinicio"

    $afterCount = Invoke-SqlScalar "SELECT COUNT(*) FROM applicants;"
    Write-Info "applicants despues: $afterCount"
    if ($beforeCount -ne $afterCount) {
        throw "La persistencia de applicants cambio despues del reinicio de db"
    }
    Write-Ok "PERSISTENCIA OK tras reinicio de db"

    Write-Info ""
    Write-Info "== Resultado final: todas las comprobaciones pasaron =="
    Write-Info ("Evidencia: $LogPath")
}
catch {
    Write-Fail $_.Exception.Message
    exit 1
}
finally {
    try { Stop-Transcript | Out-Null } catch { }
    Pop-Location
}
