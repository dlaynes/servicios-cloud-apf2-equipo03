# E-09 - Monitoreo y observabilidad del Proyecto Final

**Que demuestra:** metricas de disponibilidad, latencia, errores 5xx, errores del navegador, CPU/memoria y alertas centralizadas en la solucion final.

**Estado actual:** stack Prometheus/Grafana activo y dashboard accesible; telemetria del navegador implementada; falta captura formal del dashboard y de las reglas.

## Procedimiento

1. Preparar el entorno:

```bash
cp config/ejemplos.env .env
docker compose -f docker/compose.yaml --env-file .env build
docker compose -f docker/compose.yaml --env-file .env up -d
docker compose -f docker/compose-monitoring.yaml --env-file .env up -d
```

2. Verificar metricas y reglas:

```bash
bash scripts/verificar-monitoring.sh http://localhost:8080 http://localhost:3000
```

3. Abrir `http://localhost:3000` y revisar el dashboard `ASPEFO - Plataforma`.

4. Capturar metricas clave:

```bash
docker compose -f docker/compose-monitoring.yaml exec -T prometheus \
  wget -qO- http://localhost:9090/api/v1/query?query=up

docker compose -f docker/compose-monitoring.yaml exec -T prometheus \
  wget -qO- 'http://localhost:9090/api/v1/query?query=aspefo_client_errors_total'
```

5. Probar una alerta controlada:

```bash
docker compose -f docker/compose.yaml kill backend
sleep 45
docker compose -f docker/compose-monitoring.yaml exec -T prometheus \
  wget -qO- http://localhost:9090/api/v1/query?query=up
```

**Indicadores esperados:** disponibilidad, latencia p95, tasa de errores 5xx, errores del navegador, CPU y memoria JVM. Las reglas incluyen backend caido, latencia/errores 5xx sobre umbral, y mas de 10 errores de navegador en 5 minutos.

**Limitaciones:** el endpoint `POST /api/client-logs` es publico y acepta solo lotes de hasta 20 eventos; los mensajes se recortan a 500 caracteres y no se persisten. En produccion se debe agregar cuota, autenticacion o firmado del evento antes de exposicion publica.

**Diagnostico rapido:** si la prueba manual devuelve 403 en `POST /api/client-logs`, la imagen del backend todavia no incluye la nueva configuracion de seguridad; reconstruye `backend` y `frontend` antes de la corrida final.
