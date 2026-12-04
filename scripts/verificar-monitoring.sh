#!/usr/bin/env bash
# =====================================================================
# Verificacion del monitoreo local del Proyecto Final.
# Comprueba metricas del backend, target/reglas en Prometheus y API
# de Grafana. Requiere ejecutarse desde un shell con Docker visible.
# =====================================================================
set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR" || exit 1

BASE="${1:-http://localhost:8080}"
GRAFANA_URL="${2:-http://localhost:3000}"
ENV_FILE="${ENV_FILE:-.env}"
FALLOS=0

echo "== Verificacion de monitoreo local =="
echo "Base backend: $BASE"
echo "Grafana: $GRAFANA_URL"
echo

ok() { echo "[OK]   $1"; }
falla() { echo "[FALLA] $1"; echo "        $2"; FALLOS=$((FALLOS+1)); }

http_code() {
  local url="$1"
  if command -v curl >/dev/null 2>&1; then
    curl -sS --max-time 5 -o /dev/null -w '%{http_code}' "$url" 2>/dev/null
  elif command -v wget >/dev/null 2>&1; then
    wget -T 5 -q -O /dev/null "$url" 2>/dev/null && echo 200 || echo 000
  else
    echo 000
  fi
}

# 1. Variables necesarias para Compose. No se imprimen valores.
if [ ! -f "$ENV_FILE" ]; then
  falla "Archivo de entorno" "no existe $ENV_FILE en $ROOT_DIR"
else
  ok "Archivo de entorno presente: $ENV_FILE"
  for variable in MYSQL_PASSWORD MYSQL_ROOT_PASSWORD JWT_SECRET GRAFANA_ADMIN_PASSWORD; do
    if grep -Eq "^[[:space:]]*${variable}[[:space:]]*=[[:space:]]*[^[:space:]]+" "$ENV_FILE"; then
      ok "Variable Compose presente: $variable"
    else
      falla "Variable Compose presente: $variable" "Agregue $variable a $ENV_FILE"
    fi
  done
fi

docker_compose_ps() {
  local archivo="$1"
  docker compose -f "$archivo" --env-file "$ENV_FILE" ps --services --filter status=running 2>/dev/null | tr -d '
'
}

docker_visible=false
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
  docker_visible=true
else
  echo "[INFO]  Docker no esta visible desde este shell; se omiten pruebas container-local."
fi

# 2. Backend y metricas expuestas con Actuator.
main_running=""
if [ "$docker_visible" = true ]; then
  main_running=$(docker_compose_ps "docker/compose.yaml" || true)
  if echo "$main_running" | grep -qx 'backend'; then
    ok "Servicio backend en marcha"
  else
    falla "Servicio backend en marcha" "Inicie el stack principal o revise el estado con: docker compose -f docker/compose.yaml --env-file $ENV_FILE ps"
  fi
  if echo "$main_running" | grep -qx 'db'; then
    ok "Servicio db en marcha"
  else
    falla "Servicio db en marcha" "Inicie el stack principal o revise el estado con: docker compose -f docker/compose.yaml --env-file $ENV_FILE ps"
  fi
fi

# La API publica puede validarse incluso cuando Docker CLI no es visible.
frontend_code=$(http_code "$BASE/api/health")
if [ "$frontend_code" = "200" ]; then
  ok "Frontend proxiea salud del backend en $BASE/api/health"
else
  falla "Frontend proxiea salud del backend en $BASE/api/health" "codigo HTTP $frontend_code"
fi

# 2.3 Telemetria del navegador: se envia un evento de prueba tecnica antes
# de consultar Prometheus, para asegurar la existencia del contador.
probe_code=000
if command -v curl >/dev/null 2>&1; then
  probe_code=$(curl -sS --max-time 5 -o /dev/null -w '%{http_code}' \
    -H 'Content-Type: application/json' \
    -d '{"events":[{"level":"warning","type":"javascript_error","message":"prueba observabilidad"}]}' \
    "$BASE/api/client-logs" 2>/dev/null)
fi
if [ "$probe_code" = "202" ]; then
  ok "Endpoint de telemetria del navegador acepta eventos (POST 202)"
else
  falla "Endpoint de telemetria del navegador acepta eventos" "codigo POST $probe_code; revise SecurityConfig y logs del backend"
fi

if echo "$main_running" | grep -qx 'backend'; then
  metricas=$(docker compose -f docker/compose.yaml --env-file "$ENV_FILE" exec -T backend \
    wget -qO- http://localhost:8080/actuator/prometheus 2>/dev/null || true)
  if echo "$metricas" | grep -q 'http_server_requests_seconds_count'; then
    ok "Metricas HTTP disponibles en /actuator/prometheus"
  else
    falla "Metricas HTTP disponibles" "el backend no expone http_server_requests_seconds_count"
  fi
  if echo "$metricas" | grep -q 'jvm_memory_used_bytes'; then
    ok "Metricas JVM disponibles en /actuator/prometheus"
  else
    falla "Metricas JVM disponibles" "el backend no expone jvm_memory_used_bytes"
  fi
  if echo "$metricas" | grep -q 'aspefo_client_errors_total'; then
    ok "Metricas de errores del navegador disponibles"
  elif [ "$probe_code" = "202" ]; then
    falla "Metricas de errores del navegador" "no se encontro aspefo_client_errors_total"
  fi
fi

# 3. Prometheus: contenedor health API, target y reglas cargadas.
monitor_running=""
if [ "$docker_visible" = true ]; then
  monitor_running=$(docker_compose_ps "docker/compose-monitoring.yaml" || true)
  if echo "$monitor_running" | grep -qx 'prometheus'; then
    ok "Servicio Prometheus en marcha"
  else
    falla "Servicio Prometheus en marcha" "Inicie el stack con: docker compose -f docker/compose-monitoring.yaml --env-file $ENV_FILE up -d"
  fi
  if echo "$monitor_running" | grep -qx 'grafana'; then
    ok "Servicio Grafana en marcha"
  else
    falla "Servicio Grafana en marcha" "Inicie el stack con: docker compose -f docker/compose-monitoring.yaml --env-file $ENV_FILE up -d"
  fi
fi

grafana_code=$(http_code "$GRAFANA_URL/api/health")
if [ "$grafana_code" = "200" ]; then
  ok "Grafana responde 200 en $GRAFANA_URL/api/health"
else
  falla "Grafana responde 200 en $GRAFANA_URL/api/health" "codigo HTTP $grafana_code"
fi

if echo "$monitor_running" | grep -qx 'prometheus'; then
  targets=$(docker compose -f docker/compose-monitoring.yaml --env-file "$ENV_FILE" exec -T prometheus \
    wget -qO- http://127.0.0.1:9090/api/v1/targets 2>/dev/null || true)
  if echo "$targets" | grep -q '"scrapeUrl":"http://backend:8080/actuator/prometheus"' && \
     echo "$targets" | grep -q '"health":"up"'; then
    ok "Target backend-enao esta up en Prometheus"
  else
    falla "Target backend-enao esta up en Prometheus" "revise docker/monitoring/prometheus.yml, red apf2_private y logs de Prometheus"
  fi

  reglas=$(docker compose -f docker/compose-monitoring.yaml --env-file "$ENV_FILE" exec -T prometheus \
    wget -qO- http://127.0.0.1:9090/api/v1/rules 2>/dev/null || true)
  for regla in BackendUnavailable HttpLatencyP95High Http5xxRateHigh ClientErrorsHigh; do
    if echo "$reglas" | grep -q "$regla"; then
      ok "Regla cargada en Prometheus: $regla"
    else
      falla "Regla cargada en Prometheus: $regla" "revise docker/monitoring/rules.yml"
    fi
  done
fi

# 4. Archivos de provisionamiento.
for archivo in docker/monitoring/prometheus.yml docker/monitoring/rules.yml \
               docker/monitoring/grafana-datasource.yml \
               docker/monitoring/grafana-provider.yml \
               docker/monitoring/grafana-dashboard.json; do
  if [ -f "$archivo" ]; then
    ok "Archivo de provisionamiento presente: $archivo"
  else
    falla "Archivo de provisionamiento presente: $archivo" "no existe"
  fi
done

if grep -q 'aspefo_client_errors_total' docker/monitoring/grafana-dashboard.json; then
  ok "Panel de errores del navegador presente en Grafana"
else
  falla "Panel de errores del navegador presente en Grafana" "revise docker/monitoring/grafana-dashboard.json"
fi

echo
if [ $FALLOS -eq 0 ]; then
  echo "RESULTADO: verificacion de monitoreo correcta."
  exit 0
fi

echo "RESULTADO: $FALLOS comprobacion(es) fallaron."
exit 1
