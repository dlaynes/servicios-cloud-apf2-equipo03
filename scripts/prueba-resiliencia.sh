
#!/usr/bin/env bash
# =====================================================================
# Prueba de resiliencia controlada en Docker Compose:
#   1. backup/restore de la base de datos,
#   2. reinicio de backend y deteccion por healthcheck,
#   3. reinicio de db y verificacion de persistencia.
#
# Uso:
#   bash scripts/prueba-resiliencia.sh [URL_BASE]
# URL_BASE por defecto: http://localhost:8080
# =====================================================================
set -uo pipefail
ENV_FILE=${ENV_FILE:-.env}
BASE=${1:-http://localhost:8080}
COMPOSE="docker compose -f docker/compose.yaml --env-file $ENV_FILE"
STAMP=$(date +%Y%m%d-%H%M%S)
OUT="evidencias/backups"
mkdir -p "$OUT" "docs/evidencias"
LOG="docs/evidencias/E-11-resiliencia-$STAMP.log"
exec > >(tee -a "$LOG") 2>&1

echo "== Prueba de resiliencia controlada =="
echo "Fecha: $(date -Iseconds)"
echo "Stack: docker/compose.yaml"
echo

# Verificar Docker/Compose antes de manipular el entorno.
if ! $COMPOSE ps >/dev/null 2>&1; then
  echo "FALLA: Docker/Compose no esta disponible o .env no es valido."
  echo "Detalle del diagnostico:"
  if ! $COMPOSE ps; then
    echo "Stack no visible desde este shell."
  fi
  echo "Solucion recomendada: usar el script en PowerShell (ver docs/instrucciones-ejecucion.md)."
  exit 1
fi

# --- 1) Backend: reinicio y deteccion por health check.
# El script no usa `docker compose kill`: Compose puede considerarlo parada
# manual y la politica `restart` no siempre vuelve a levantar el servicio.
# El objetivo aqui es medir RTO con un reinicio controlado y healthcheck.
echo "== 1) Reinicio de backend y salto por /api/health =="
backend_id=$($COMPOSE ps -q backend | head -n1 | tr -d '
')
if [ -z "$backend_id" ]; then
  echo "FALLA: no hay contenedor del servicio backend en marcha."
  exit 1
fi

before_status=$(docker inspect -f '{{.State.Health.Status}}' "$backend_id" 2>/dev/null || true)
echo "Estado antes: $before_status"
echo "Reinicio del servicio backend..."
$COMPOSE restart backend >/dev/null 2>&1
echo "Esperando hasta 180 s para reingresar healthy..."
OK=0
for i in $(seq 1 36); do
  after_status=$(docker inspect -f '{{.State.Health.Status}}' "$backend_id" 2>/dev/null || true)
  if [ "$after_status" = "healthy" ]; then
    OK=1
    break
  fi
  sleep 5
done
if [ "$OK" -ne 1 ]; then
  echo "FALLA: backend no regreso a healthy en 180 s."
  exit 1
fi
echo "Estado despues: $(docker inspect -f '{{.State.Health.Status}}' "$backend_id" 2>/dev/null || true)"

health_json=$(curl -fsS --max-time 5 "$BASE/api/health" 2>/dev/null || true)
if echo "$health_json" | grep -q '"status":"UP"'; then
  echo "Salto por $BASE/api/health OK"
else
  echo "FALLA: $BASE/api/health no confirma estado UP tras el reinicio."
  exit 1
fi
echo "RTO (deteccion + reconstruccion del estado via healthcheck): hasta 180 s en la corrida."

# --- 2) Backup y restore controlado.
echo "== 2) Backup y restore de una tabla de prueba =="
TEST_TABLE="backup_restore_test_$STAMP"
TEST_DB_TABLE=$(echo "$TEST_TABLE" | tr '-' '_')
$COMPOSE exec -T db sh -lc "mysql -u root -p\"\$MYSQL_ROOT_PASSWORD\" enao -e \"CREATE TABLE if not exists $TEST_DB_TABLE (id int auto_increment primary key, marker varchar(64) not null); INSERT INTO $TEST_DB_TABLE (marker) VALUES ('before-restore');\""
echo "Tabla de prueba creada antes del backup: $TEST_DB_TABLE"
dump_file="$OUT/backup-$STAMP.sql"
echo "Usando mysqldump --single-transaction ..."
$COMPOSE exec -T db sh -lc "exec mysqldump --opt --single-transaction --routines --triggers -u root -p\"\$MYSQL_ROOT_PASSWORD\" --databases enao" > "$dump_file" 2>/dev/null
echo "Backup guardado en $dump_file"
$COMPOSE exec -T db sh -lc "mysql -u root -p\"\$MYSQL_ROOT_PASSWORD\" enao -e \"DROP TABLE if exists $TEST_DB_TABLE;\""
echo "Tabla de prueba eliminada. Ahora restaurar..."
$COMPOSE stop backend frontend >/dev/null 2>&1
$COMPOSE exec -T db sh -lc "exec mysql -u root -p\"\\$MYSQL_ROOT_PASSWORD\" enao < /dev/null" >/dev/null 2>&1 || true
if command -v docker >/dev/null; then
  # Restore via stdin inside the same container, using a docker exec redirection.
  docker compose -f docker/compose.yaml --env-file "$ENV_FILE" exec -T db sh -lc 'exec mysql -u root -p"$MYSQL_ROOT_PASSWORD" enao' < "$dump_file"
else
  echo "docker command not available"
fi
$COMPOSE start backend frontend >/dev/null 2>&1
recovered=$($COMPOSE exec -T db sh -lc "mysql -u root -p\"\$MYSQL_ROOT_PASSWORD\" enao -N -e \"SELECT COUNT(*) FROM $TEST_DB_TABLE;\"")
echo "Registros recuperados de la tabla de prueba: $recovered"
if [ "$recovered" = "1" ]; then
  echo "RESTAURACION OK"
else
  echo "RESTAURACION FALLA"
  exit 1
fi
$COMPOSE exec -T db sh -lc "mysql -u root -p\"\\$MYSQL_ROOT_PASSWORD\" enao -e \"DROP TABLE if exists $TEST_DB_TABLE;\""

# --- 3) Persistencia tras reinicio de db.
echo "== 3) Persistencia tras reinicio de la base de datos =="
before_count=$($COMPOSE exec -T db sh -lc "mysql -u root -p\"\\$MYSQL_ROOT_PASSWORD\" enao -N -e 'SELECT COUNT(*) FROM applicants;'")
$COMPOSE restart db >/dev/null 2>&1
after_count=$($COMPOSE exec -T db sh -lc "mysql -u root -p\"\\$MYSQL_ROOT_PASSWORD\" enao -N -e 'SELECT COUNT(*) FROM applicants;'")
echo "applicants antes: $before_count"
echo "applicants despues: $after_count"
if [ "$before_count" = "$after_count" ]; then
  echo "PERSISTENCIA OK tras reinicio de db"
else
  echo "PERSISTENCIA FALLA tras reinicio de db"
  exit 1
fi

echo
echo "== Resultado final: todas las comprobaciones pasaron =="
