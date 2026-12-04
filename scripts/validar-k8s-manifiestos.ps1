param(
  [string]$Namespace = 'apf2-aspefo'
)

if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
  throw "kubectl no esta disponible en el PATH."
}

Write-Host "== Validacion de manifiestos Kubernetes ASPEFO =="
Write-Host "Namespace: ${Namespace}"
Write-Host

kubectl kustomize .\infra\k8s\base > $null
if ($LASTEXITCODE -ne 0) {
  throw "Kustomize fallo para infra/k8s/base"
}
Write-Host "[OK]   infra/k8s/base"

kubectl kustomize .\infra/k8s/overlays/local > $null
if ($LASTEXITCODE -ne 0) {
  throw "Kustomize fallo para infra/k8s/overlays/local"
}
Write-Host "[OK]   infra/k8s/overlays/local"
