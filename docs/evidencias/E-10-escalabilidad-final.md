# E-10 - Escalabilidad y elasticidad del Proyecto Final

**Que demuestra:** como cambia la respuesta ante carga con la configuracion actual y con mas instancias/recursos backend.

**Estado actual:** verificada con corridas base y escalada; 0 errores y metricas registradas en logs.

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


## Resultados registrados

| Escenario | Metodo | Metrica | Resultado |
|---|---|---|---|
| Corrida base | 40 iteraciones a `/api/health` | p50 / p95 | 3.361 ms / 3.645 ms |
| Corrida escalada | 40 iteraciones a `/api/health` con 2 replicas | p50 / p95 | 8.445 ms / 13.830 ms |
| Errores | Total en ambas corridas | Tasa de error | 0 |
| Consumo | `docker stats --no-stream` | CPU y memoria | Capturado en logs base/final |

Log base: `E-10-escalabilidad-base.log`. Log escalado: `E-10-escalabilidad-final.log`.
