# E-09 - Monitoreo y observabilidad del Proyecto Final

**Que demuestra:** metricas de disponibilidad, latencia, tasa de errores, CPU/memoria y alerta centralizada en la solucion final.

**Estado actual:** stack Prometheus/Grafana activo y dashboard accesible; falta captura formal del dashboard y de la regla.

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
```

5. Probar una alerta controlada:

```bash
docker compose -f docker/compose.yaml kill backend
sleep 45
docker compose -f docker/compose-monitoring.yaml exec -T prometheus \
  wget -qO- http://localhost:9090/api/v1/query?query=up
```

**Indicadores esperados:** disponibilidad, latencia p95, tasa de errores 5xx, CPU y memoria JVM. La regla de alerta debe dispararse con backend caido o con latencia/errores sobre el umbral.
