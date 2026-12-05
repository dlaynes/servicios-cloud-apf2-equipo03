param(
    [string]$Namespace = 'apf2-aspefo',
    [int]$TimeoutSec = 300,
    [switch]$KeepJob
)

$ErrorActionPreference = 'Stop'
$RootDir = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
Push-Location $RootDir
$Stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$EvidenceDir = Join-Path $RootDir 'docs\evidencias'
$LogFile = Join-Path $EvidenceDir "E-10-carga-k8s-$Stamp.log"

function Test-LastExit {
    param([string]$Context)
    if ($LASTEXITCODE -ne 0) { throw "$Context (codigo $LASTEXITCODE)" }
}

try {
    New-Item -ItemType Directory -Force -Path $EvidenceDir | Out-Null
    Start-Transcript -Path $LogFile -Append | Out-Null
    Write-Host "== Prueba de carga Kubernetes con K6 Job =="
    Write-Host "Namespace: $Namespace"
    Write-Host "Timeout: $TimeoutSec s"
    Write-Host ""

    kubectl -n $Namespace get deployment backend --no-headers
    kubectl -n $Namespace get deployment frontend --no-headers
    Test-LastExit "Los servicios backend/frontend no estan disponibles"

    kubectl -n $Namespace delete job apf2-loadtest --ignore-not-found
    kubectl -n $Namespace apply -f infra/k8s/loadtest.yaml -n $Namespace
    Test-LastExit "No se pudo aplicar el Job de carga"

    Write-Host "Esperando la ejecucion de K6 (hasta $TimeoutSec s)..."
    kubectl -n $Namespace wait --for=condition=complete job/apf2-loadtest --timeout="$($TimeoutSec)s"
    if ($LASTEXITCODE -ne 0) { throw "El Job de carga no completo en $TimeoutSec s" }

    $succeeded = kubectl -n $Namespace get job apf2-loadtest -o jsonpath='{.status.succeeded}'
    if ("$succeeded" -ne '1') { throw "El Job de carga no reporto 1 exito" }

    Write-Host ""
    Write-Host "== Salida del Job de carga =="
    kubectl -n $Namespace logs job/apf2-loadtest --tail=200
    Test-LastExit "No se pudo leer la salida del Job"

    Write-Host ""
    Write-Host "[OK]   Prueba de carga Kubernetes finalizada"
    Write-Host "[INFO] Evidencia: $LogFile"
}
finally {
    if (-not $KeepJob) {
        kubectl -n $Namespace delete job apf2-loadtest --ignore-not-found | Out-Null
    }
    try { Stop-Transcript | Out-Null } catch { }
    Pop-Location
}
