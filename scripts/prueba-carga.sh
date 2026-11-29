
#!/usr/bin/env bash
# =====================================================================
# Prueba de carga reproducible. Produce p50, p95 y tasa de error para
# el endpoint indicado. Se puede repetir la misma corrida para la base
# o para una variacion de instancias/recursos.
#
# Uso:
#   bash scripts/prueba-carga.sh http://localhost:8080/api/health 40
# =====================================================================
set -uo pipefail
BASE="${1:-http://localhost:8080/api/health}"
ITERATIONS="${2:-30}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

if ! command -v curl >/dev/null 2>&1; then
  echo "FALTA curl" >&2
  exit 2
fi
if ! [[ "$ITERATIONS" =~ ^[0-9]+$ ]] || [ "$ITERATIONS" -lt 2 ]; then
  echo "ITERATIONS debe ser un entero >= 2" >&2
  exit 2
fi

echo "== Prueba de carga reproducible =="
echo "URL: $BASE"
echo "Iteraciones: $ITERATIONS"
echo
printf '%s\n' "iteration,http_code,time_total_seconds" > "$TMP/medidas.csv"
START=$(date +%s)
for ((i=1; i<=ITERATIONS; i++)); do
  line=$(curl -sS -o /dev/null -w '%{http_code},%{time_total}' "$BASE" 2>/dev/null)
  printf '%s,%s\n' "$i" "$line" >> "$TMP/medidas.csv"
done
END=$(date +%s)

tail -n +2 "$TMP/medidas.csv" > "$TMP/datos.csv"
errors=$(cut -d',' -f2 "$TMP/datos.csv" | awk '$1 == 0 || $1 >= 500 {n++} END{print n+0}')
p50=$(cut -d',' -f3 "$TMP/datos.csv" | sort -n | awk -v n="$(wc -l < "$TMP/datos.csv")" 'NR==int((n+1)*0.50){print; exit}')
p95=$(cut -d',' -f3 "$TMP/datos.csv" | sort -n | awk -v n="$(wc -l < "$TMP/datos.csv")" 'NR==int((n+1)*0.95){print; exit}')
total=$(wc -l < "$TMP/datos.csv")

echo "Total: $total"
echo "Errores/5xx/errores curl: $errors"
echo "p50: ${p50}s"
echo "p95: ${p95}s"
echo "Duracion total: $((END-START))s"
echo
echo "Detalle crudo:"
cat "$TMP/datos.csv"
