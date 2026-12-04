param(
  [string]$Namespace = 'apf2-aspefo',
  [string]$EnvFile = (Join-Path (Get-Location) '.env')
)

if (-not (Test-Path $EnvFile)) {
  throw "No existe $EnvFile. Copia config/ejemplos.env como .env y completa los valores."
}

$envMap = @{}
foreach ($line in Get-Content -LiteralPath $EnvFile) {
  if ($line -match '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)\s*$') {
    $key = $matches[1]
    $value = $matches[2]
    if ($value.StartsWith('"') -and $value.EndsWith('"') -and $value.Length -ge 2) {
      $value = $value.Substring(1, $value.Length - 2)
    }
    $envMap[$key] = $value
  }
}

$secretGroups = [ordered]@{
  'apf2-mysql'    = @('MYSQL_PASSWORD', 'MYSQL_ROOT_PASSWORD')
  'apf2-backend'  = @('JWT_SECRET', 'ENAO_SEED_ADMIN_PASSWORD', 'ENAO_SEED_MAINTAINER_PASSWORD', 'ENAO_SEED_DEMO_PASSWORD', 'ENAO_ADMIN_BOOTSTRAP_PASSWORD')
  'apf2-grafana'  = @('GRAFANA_ADMIN_USER', 'GRAFANA_ADMIN_PASSWORD')
  'apf2-osticket' = @('OSTICKET_DB_PASSWORD', 'OSTICKET_DB_ROOT_PASSWORD', 'OSTICKET_ADMIN_PASS', 'OSTICKET_INSTALL_SECRET')
}

$required = $secretGroups.Values | ForEach-Object { $_ } | Sort-Object -Unique
foreach ($key in $required) {
  if (-not ($envMap.ContainsKey($key))) {
    throw "Falta la variable obligatoria $key en $EnvFile"
  }
  if ([string]::IsNullOrWhiteSpace($envMap[$key])) {
    throw "La variable $key esta vacia en $EnvFile"
  }
}

kubectl create namespace $Namespace --dry-run=client -o yaml | kubectl apply -f -

foreach ($entry in $secretGroups.GetEnumerator()) {
  $temp = New-TemporaryFile
  $tempPath = $temp.FullName
  $secretName = $entry.Key
  foreach ($key in $entry.Value) {
    Add-Content -LiteralPath $tempPath -Value "$key=$($envMap[$key])"
  }
  kubectl create secret generic $secretName --namespace $Namespace --from-env-file=$tempPath --dry-run=client -o yaml | kubectl apply -f -
  Remove-Item -LiteralPath $tempPath -Force
}

Write-Host "Secretos verificados en el namespace ${Namespace}:"
kubectl -n $Namespace get secrets
