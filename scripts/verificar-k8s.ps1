param(
  [string]$Namespace = 'apf2-aspefo',
  [int]$TimeoutSec = 180
)

if (-not (Get-Command kubectl -ErrorAction SilentlyContinue)) {
  throw "kubectl no esta disponible en el PATH."
}

Write-Host "== Verificacion de Kubernetes ASPEFO =="
Write-Host "Namespace: $Namespace"
Write-Host

kubectl get namespace $Namespace -o name | Out-Null
if ($LASTEXITCODE -ne 0) {
  throw "No hay acceso al cluster o no existe namespace $Namespace."
}

Write-Host "[INFO] Recursos del namespace:"
kubectl -n $Namespace get deployments,statefulsets,services,pods -o wide

Write-Host
Write-Host "[INFO] Esperando pods Ready..."
kubectl -n $Namespace wait --for=condition=Ready pods -l app.kubernetes.io/name=apf2-aspefo --timeout="$($TimeoutSec)s"
if ($LASTEXITCODE -ne 0) {
  throw "Algunos pods no quedaron Ready en $TimeoutSec segundos."
}

$expectedResources = @(
  'configmap/apf2-config',
  'configmap/apf2-monitoring-config',
  'secret/apf2-mysql',
  'secret/apf2-backend',
  'secret/apf2-grafana',
  'secret/apf2-osticket',
  'service/frontend',
  'service/backend',
  'service/db',
  'service/grafana',
  'service/prometheus',
  'service/helpdesk',
  'service/helpdesk-db'
)

foreach ($resource in $expectedResources) {
  kubectl -n $Namespace get $resource --no-headers | Out-Null
  if ($LASTEXITCODE -eq 0) {
    Write-Host "[OK]   $resource"
  } else {
    throw "Falta $resource en $Namespace"
  }
}

Write-Host
Write-Host "Bordes publicos del overlay local:"
kubectl -n $Namespace get service frontend helpdesk grafana -o custom-columns='NAME:.metadata.name,NODEPORT:.spec.ports[0].nodePort'
