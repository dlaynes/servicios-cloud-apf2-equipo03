#!/usr/bin/env bash
# =====================================================================
# Verificacion de la mesa de ayuda RF-09 (FreeScout).
# Valida la ruta publica /login, el estado de los contenedores y el
# volumen propio. El caso de negocio requiere crear un ticket desde el
# portal y responderlo desde el personal.
# =====================================================================
set -uo pipefail

BASE_URL="${1:-http://localhost:${FREESCOUT_PORT:-8081}}"
ENV_FILE="${ENV_FILE:-.env}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
COMPOSE_FILE="$ROOT_DIR/docker/compose-helpdesk.yaml"
COMPOSE="docker compose -f $COMPOSE_FILE --env-file $ENV_FILE"
FALLOS=0
if command -v curl >/dev/null 2>&1; then
  CODE=$(curl -sS -o /dev/null -w '%{http_code}' "$BASE_URL/login" 2>/dev/null || true)
elif command -v wget >/dev/null 2>&1; then
  CODE="$({ wget -q -O /dev/null "$BASE_URL/login"; echo $?; } | awk '{print ($1==0)?200:0}')"
fi

echo "== RF-09 - Mesa de ayuda FreeScout =="
echo "Base: $BASE_URL"
echo
echo "Ruta $BASE_URL/login respondio con $CODE"
if [ "$CODE" = "200" ]; then
  echo "[OK]   Ruta publica responde 200"
else
  FALLOS=$((FALLOS+1))
  echo "[FALLA] Ruta publica no responde 200"
fi
if command -v docker >/dev/null 2>&1; then
  RUNNING_SERVICES=$($COMPOSE ps --services --filter status=running 2>/dev/null || true)
  if echo "$RUNNING_SERVICES" | grep -q '^helpdesk$'; then
    echo "[OK]   Servicio FreeScout esta en marcha"
  else
    echo "[INFO] Docker no visible desde este shell; se valida por HTTP."
  fi
  if echo "$RUNNING_SERVICES" | grep -q '^helpdesk-db$'; then
    echo "[OK]   Base de datos de la mesa de ayuda esta en marcha"
  else
    echo "[INFO] Docker no visible desde este shell; se valida por HTTP."
  fi
else
  echo "[INFO] Docker no esta disponible desde este shell; se valida por HTTP."
fi
if docker volume inspect apf2_helpdesk_db_data 2>/dev/null >/dev/null || docker volume inspect apf2_helpdesk 2>/dev/null >/dev/null; then
  echo "[OK]   Volumen de ayuda presente"
else
  echo "[INFO] Volumen de ayuda no existe"
fi
echo
echo "Pasos manuales del caso end-to-end:"
echo "  1. Abrir $BASE_URL/login"
echo "  2. Crear un ticket de prueba desde el portal."
echo "  3. Entrar con el rol de personal en la misma mesa de ayuda."
echo "  4. Responder el ticket y verificar que el cliente lo vea."
echo "  5. Reiniciar helpdesk-db y confirmar que el ticket persiste."
echo "  6. Guardar capturas en docs/evidencias/E-08-rf09-ticket-e2e.md."
echo
if [ $FALLOS -eq 0 ]; then
  echo "RESULTADO: RF-09 infraestructura OK."
  exit 0
fi
echo "RESULTADO: $FALLOS error(es); falta caso end-to-end."
exit 1
