
#!/usr/bin/env bash
# =====================================================================
# Auditoria final del repositorio y del Proyecto Final:
#   - composicion valida de Compose,
#   - codificacion UTF-8 sin BOM,
#   - busqueda de patrones de secretos,
#   - estado del repo si esta presente.
# =====================================================================
set -uo pipefail
FALLOS=0

echo "== Auditoria final del Proyecto Final =="
if [ -f docker/compose.yaml ]; then
  if docker compose -f docker/compose.yaml --env-file .env config --quiet >/dev/null 2>&1; then
    echo "[OK]   docker/compose.yaml valido"
  else
    echo "[FALLA] docker/compose.yaml"
    FALLOS=$((FALLOS+1))
  fi
  if docker compose -f docker/compose-monitoring.yaml --env-file .env config --quiet >/dev/null 2>&1; then
    echo "[OK]   docker/compose-monitoring.yaml valido"
  else
    echo "[FALLA] docker/compose-monitoring.yaml"
    FALLOS=$((FALLOS+1))
  fi
fi
if python scripts/verificar-codificacion.py . > /dev/null 2>&1; then
  echo "[OK]   Codificacion UTF-8 sin BOM y sin doble codificacion"
else
  echo "[FALLA] Codificacion"
  python scripts/verificar-codificacion.py .
  FALLOS=$((FALLOS+1))
fi
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "[OK]   Repositorio Git presente"
  if [ -n "$(git status --porcelain)" ]; then
    echo "[INFO]  Hay cambios sin confirmar:"
    git status --porcelain
  fi
fi
# Look for obvious secrets. This is an audit, not a replacement for git history scan.
if grep -RInE --exclude-dir=node_modules --exclude-dir=target --exclude='*.env' \
  '(password|api[_-]?key|secret)\s*=\s*[^[:space:]]' \
  app docker docs scripts config > "$PWD/.auditoria-final.tmp" 2>/dev/null; then
  if [ -s "$PWD/.auditoria-final.tmp" ]; then
    echo "[INFO] Coincidencias a revisar manualmente:"
    cat "$PWD/.auditoria-final.tmp"
    rm -f "$PWD/.auditoria-final.tmp"
  else
    echo "[OK] Sin coincidencias de secretos aparentes"
  fi
fi
echo
if [ $FALLOS -eq 0 ]; then
  echo "RESULTADO: auditoria final correcta."
  exit 0
fi
echo "RESULTADO: $FALLOS error(es)."
exit 1
