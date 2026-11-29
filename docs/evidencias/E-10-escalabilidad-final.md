# E-10 - Escalabilidad y elasticidad del Proyecto Final

**Que demuestra:** como cambia la respuesta ante carga con la configuracion actual y con mas instancias/recursos backend.

**Estado actual:** script de carga listo; falta ejecutar y registrar dos corridas comparables.

## Procedimiento

1. Ejecutar la corrida base:

```bash
bash scripts/prueba-carga.sh http://localhost:8080/api/health 40
```

2. Registrar el uso de recursos de baseline:

```bash
docker compose -f docker/compose.yaml --env-file .env ps
docker stats --no-stream
```

3. Aumentar el backend a dos replicas:

```bash
docker compose -f docker/compose.yaml --env-file .env up -d --scale backend=2 --no-deps backend
docker compose -f docker/compose.yaml --env-file .env ps
docker stats --no-stream
```

4. Ejecutar la misma carga:

```bash
bash scripts/prueba-carga.sh http://localhost:8080/api/health 40
```

5. Comparar p50, p95 y tasa de error entre las dos corridas.

**Criterio de cierre:** existe una comparacion de datos medidos, con la misma metodologia, carga y duracion.
