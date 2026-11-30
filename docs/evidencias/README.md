# Evidencias de validacion - APF2 y cierre funcional

Registro de las verificaciones realizadas en el avance y cierre funcional
del Proyecto Final. Cada evidencia tiene un identificador estable (E-01 a
E-07) que se usa en la matriz de trazabilidad, el informe y el video.

## Indice

| ID | Que demuestra | Tipo | Archivo |
|---|---|---|---|
| E-01 | Red virtual segmentada y reglas de seguridad | Texto | `E-01-red-y-seguridad.md` |
| E-02 | Computo: compilacion y arranque del backend | Texto | `E-02-computo.md` |
| E-03 | Almacenamiento persistente | Texto | `E-03-persistencia.md` |
| E-04 | Contenerizacion y comunicacion entre servicios | Texto | `E-04-contenedores.md` |
| E-05 | Repositorio, documentacion y control de secretos | Texto | `E-05-repositorio.md` |
| E-06 | Observabilidad: logs, healthchecks y metricas | Texto | `E-06-observabilidad.md` |
| E-07 | Ciclo funcional end-to-end de RF-03, RF-04 y RF-08 | Texto | `E-07-ciclo-funcional-rf.md` |
| E-08 | RF-09 ticket end-to-end en FreeScout | Texto | `E-08-rf09-ticket-e2e.md` |
| E-09 | Observabilidad final | Texto | `E-09-observabilidad-final.md` |
| E-10 | Escalabilidad y elasticidad final | Texto | `E-10-escalabilidad-final.md` |
| E-11 | Resiliencia, respaldo y restauracion | Texto | `E-11-resiliencia-final.md` |

## Estado de las evidencias

| ID | Estado actual |
|---|---|
| E-01 | Verificada en el laboratorio Docker; el equivalente AWS permanece simulado. |
| E-02 | Verificada con compilacion, endpoint de salud y matriz de roles. |
| E-03 | Verificada como persistencia entre reinicios; backup/restore verificado en E-11. |
| E-04 | Configuracion verificada y despliegue real registrado; E-07 confirma el stack en marcha. |
| E-05 | Repositorio, codificacion y ausencia de secretos verificadas. |
| E-06 | Parcial: muestra healthchecks y logs; requiere metricas, panel y alerta para el Proyecto Final. |
| E-07 | Verificada el 24/10/2026 con 28 de 28 comprobaciones RF-03/RF-04/RF-08. |
| E-08 | Infraestructura RF-09 lista en `http://localhost:8081/login`; falta caso end-to-end. |
| E-09 | Stack activo y dashboard accesible; falta captura formal del dashboard y regla. |
| E-10 | Verificada con corridas base y escalada; logs registrados. |
| E-11 | Verificada con reinicio backend/db, backup/restore y persistencia. |

E-04 y E-07 quedan como la fuente de verdad del despliegue con contenedores.
Las evidencias anteriores conservan el historico del bloqueo de Docker que
existio en el entorno de elaboracion, pero no representan un pendiente de
ejecucion en la version actual.

## Como reproducir las verificaciones base

```bash
# 1. Preparar las variables de entorno
cp config/ejemplos.env .env
# Editar .env y colocar valores aleatorios en MYSQL_PASSWORD,
# MYSQL_ROOT_PASSWORD y JWT_SECRET.

# 2. Construir las imagenes
docker compose -f docker/compose.yaml --env-file .env build

# 3. Levantar los servicios
docker compose -f docker/compose.yaml --env-file .env up -d

# 4. Capturar el estado
docker compose -f docker/compose.yaml --env-file .env ps

# 5. Capturar los logs de arranque
docker compose -f docker/compose.yaml --env-file .env logs --tail 40

# 6. Comprobar la salud
bash scripts/verificar-salud.sh http://localhost:8080

# 7. Comprobar el aislamiento de la red
docker network inspect apf2_public apf2_private
docker ps --format 'table {{.Names}}\t{{.Ports}}'

# 8. Comprobar la persistencia
docker compose -f docker/compose.yaml --env-file .env exec db \
  mysql -uenao -p"$MYSQL_PASSWORD" enao -e "SELECT COUNT(*) FROM applicants;"
docker compose -f docker/compose.yaml --env-file .env restart db
docker compose -f docker/compose.yaml --env-file .env exec db \
  mysql -uenao -p"$MYSQL_PASSWORD" enao -e "SELECT COUNT(*) FROM applicants;"

# 9. Recoger el uso de recursos
docker stats --no-stream

# 10. Verificar el ciclo funcional RF-03, RF-04 y RF-08
bash scripts/verificar-rf.sh http://localhost:8080
```

Guardar la salida de cada comando como `.txt` en esta misma carpeta
(por ejemplo `E-04-contenedores-salida.txt`) y adjuntar las capturas
correspondientes. El resultado esperado del paso 10 es un resumen con
28 comprobaciones `[OK]`.
