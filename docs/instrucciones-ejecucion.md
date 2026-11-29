# Instrucciones de ejecuci?n final (sin AWS)

## 1. Objetivo

Este documento te deja el paso a paso para terminar los pendientes t?cnicos del Proyecto Final en tu equipo local con Docker. No incluye despliegues en AWS ni recursos pagos en la nube.

Si Docker a?n te niega el acceso, revisa la secci?n de soluci?n de problemas antes de continuar.

## 2. Preparaci?n del entorno

1. Abrir PowerShell en la carpeta del proyecto:

```powershell
cd "C:/Users/Donato/Downloads/Agosto 2026/Servicios-cloud/semana-16/fuente"
```

2. Verificar Docker y Compose:

```powershell
docker --version
docker compose version
docker context ls
```

3. Contexto de Docker:

```powershell
docker context use desktop-linux
docker info --format '{{.ServerVersion}}'
```

4. Verificar que existe `.env` desde la ra?z del proyecto. Si no existe, crearlo a partir del ejemplo:

```powershell
Copy-Item .\config\ejemplos.env .\.env
```

> `.env` no debe versionarse nunca.

## 3. Arranque del stack principal

```powershell
docker compose -f docker/compose.yaml --env-file .env config --quiet
docker compose -f docker/compose.yaml --env-file .env build
docker compose -f docker/compose.yaml --env-file .env up -d
docker compose -f docker/compose.yaml --env-file .env ps
```

Si todo sale bien, ejecutar las verificaciones base:

```powershell
bash ./scripts/verificar-salud.sh http://localhost:8080
bash ./scripts/verificar-rf.sh http://localhost:8080
```

Guarda la salida de `verificar-rf.sh` si quieres conservar una evidencia reproducible.

## 4. RF-09 ? Mesa de ayuda extremo a extremo

1. Levantar la mesa de ayuda:

```powershell
docker compose -f docker/compose-helpdesk.yaml --env-file .env up -d
docker compose -f docker/compose-helpdesk.yaml --env-file .env ps
```

2. Verificar acceso:

```powershell
bash ./scripts/verificar-rf09.sh http://localhost:8081/login
```

3. Hacer el caso manual completo:
- abrir `http://localhost:8081/login`
- enviar un ticket de prueba
- responder el ticket desde la vista de personal
- reiniciar `helpdesk-db` y verificar que el ticket sigue?:

```powershell
docker compose -f docker/compose-helpdesk.yaml --env-file .env restart helpdesk-db
```

4. Guardar capturas de la creaci?n y la respuesta en:

```text
docs/evidencias/E-08-rf09-ticket-e2e.md
```

## 4.1 Diagn?stico r?pido de helpdesk

Si solo `helpdesk-db` aparece `healthy` y `helpdesk` sigue en `unhealthy`:

```powershell
docker compose -f docker/compose-helpdesk.yaml --env-file .env ps helpdesk
docker compose -f docker/compose-helpdesk.yaml --env-file .env logs -f helpdesk
docker compose -f docker/compose-helpdesk.yaml --env-file .env logs -f helpdesk-db
```

La primera corrida de FreeScout puede demorar entre 2 y 5 minutos. Si despu?s de ese tiempo el app sigue fallando, revisa si los logs muestran variables faltantes o credenciales inv?lidas.

## 5. Observabilidad ? Prometheus y Grafana

1. Aseg?rate de tener en `.env`, solo si a?n no existen:

```text
GRAFANA_ADMIN_USER=admin
GRAFANA_ADMIN_PASSWORD=<contrase?a>
GRAFANA_PORT=3000
GRAFANA_URL=http://localhost:3000
```

2. Levantar el stack de monitoreo:

```powershell
docker compose -f docker/compose-monitoring.yaml --env-file .env up -d
docker compose -f docker/compose-monitoring.yaml --env-file .env ps
```

3. Verificar el endpoint de m?tricas del backend:

```powershell
docker compose -f docker/compose.yaml --env-file .env exec backend wget -qO- http://localhost:8080/actuator/prometheus

docker compose -f docker/compose-monitoring.yaml --env-file .env exec prometheus wget -qO- http://backend:8080/actuator/prometheus
```

4. Verificar reglas y dashboard:

```powershell
bash ./scripts/verificar-monitoring.sh http://localhost:8080 http://localhost:3000
```

5. Abrir Grafana en:

```text
http://localhost:3000
```

Revisa los indicadores:
- disponibilidad
- latencia
- tasa de errores
- CPU
- memoria

6. Guarda capturas del dashboard y de la regla de alerta en:

```text
docs/evidencias/E-09-observabilidad-final.md
```

## 6. Escalabilidad y elasticidad

1. Corrida base:

```powershell
bash ./scripts/prueba-carga.sh http://localhost:8080/api/health 40 > ./docs/evidencias/E-10-escalabilidad-base.log
docker stats --no-stream | Tee-Object -FilePath ./docs/evidencias/E-10-docker-stats-base.log
```

2. Capturar el estado antes del escalamiento:

```powershell
docker compose -f docker/compose.yaml --env-file .env ps
```

3. Escalar el backend a dos r?plicas:

```powershell
docker compose -f docker/compose.yaml --env-file .env up -d --scale backend=2 --no-deps backend
docker compose -f docker/compose.yaml --env-file .env ps
```

4. Corrida escalada:

```powershell
bash ./scripts/prueba-carga.sh http://localhost:8080/api/health 40 > ./docs/evidencias/E-10-escalabilidad-final.log
docker stats --no-stream | Tee-Object -FilePath ./docs/evidencias/E-10-docker-stats-final.log
```

5. Comparar `p50`, `p95`, tasa de errores y duraci?n entre las dos corridas.

## 7. Resiliencia, backup y restore

Ejecutar el script en PowerShell, porque algunos entornos Windows/WSL no exponen
el Docker Desktop desde su sesion Bash:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\prueba-resiliencia.ps1 -BaseUrl http://localhost:8080 -EnvFile .env
```

El script genera una evidencia con marca de tiempo:

```text
docs/evidencias/E-11-resiliencia-<fecha>.log
```

Debe confirmar:
- reinicio de backend
- detecci?n por healthcheck
- respaldo y restauraci?n
- conteo de registros tras restauraci?n
- persistencia tras reinicio de base de datos

Guarda los valores medidos como RTO y RPO.

## 8. Rollback controlado

Antes de aplicar cambios finales, guarda los hashes previos:

```powershell
git log --oneline -n 5
```

Recomendaci?n:
- anota el hash previo al cambio
- si el despliegue falla, vuelve a ese commit
- reconstruye con `docker compose build backend frontend`
- recrea con `docker compose up -d --force-recreate --no-deps backend frontend`
- confirma con `docker compose ps`
- ejecuta `bash ./scripts/verificar-salud.sh http://localhost:8080`

## 9. Informe y video

1. Completa y actualiza:

```text
docs/informe-proyecto-final.md
docs/informe-proyecto-final.docx
```

2. Completa el guion en:

```text
docs/video-sustentacion.md
```

3. El video debe:
- durar 8 a 12 minutos
- tener participaci?n de todos los integrantes
- mostrar demo funcional
- mostrar monitoreo
- mostrar prueba de carga
- mostrar falla y recuperaci?n
- finalizar con conclusiones

## 10. Auditor?a final

Cuando ya existan las evidencias y el informe, ejecuta:

```powershell
python ./scripts/verificar-codificacion.py .
bash ./scripts/auditar-final.sh
```

Criterios:
- sin BOM
- sin doble codificaci?n
- sin secretos
- repositorio limpio
- evidencias trazables
- README reproducible

## 11. Cierre y tag final

Si la auditor?a pasa, commit y tag final:

```powershell
git add .
git commit -m "cierra proyecto final"
git tag -a proyecto-final-2026-2 -m "Proyecto Final ASPEFO 2026-2"
git push --tags
```

Solo haz el tag si la auditor?a final pasa.

## 12. Soluci?n de problemas

### Docker dice `permission denied`
1. Reinicia Docker Desktop.
2. Ejecuta `docker context use desktop-linux`.
3. Si a?n falla, a?ade tu usuario al grupo de Docker:
   ```powershell
   net localgroup docker-users %USERNAME% /add
   ```
4. Reinicia Docker Desktop y prueba de nuevo:
   ```powershell
   docker info --format '{{.ServerVersion}}'
   ```

### El stack main no arranca
1. Revisa logs:
   ```powershell
   docker compose -f docker/compose.yaml --env-file .env logs -f
   ```
2. Especial atenci?n en `backend` y `db`.
3. Confirma que `.env` tenga `MYSQL_PASSWORD`, `MYSQL_ROOT_PASSWORD` y `JWT_SECRET`.

### El dashboard no abre
1. Revisa:
   ```powershell
   docker compose -f docker/compose-monitoring.yaml --env-file .env logs -f prometheus
   docker compose -f docker/compose-monitoring.yaml --env-file .env logs -f grafana
   ```
2. Confirma el puerto y contrase?a de Grafana en `.env`.

### La mesa de ayuda no responde
1. Revisa:
   ```powershell
   docker compose -f docker/compose-helpdesk.yaml --env-file .env logs -f helpdesk
   ```
2. Si la ruta `http://localhost:8081/login` devuelve error:
   - confirma que FreeScout est? healthy
   - reinicia el frontend:
     ```powershell
     docker compose -f docker/compose.yaml --env-file .env up -d --force-recreate --no-deps frontend
     ```

## 13. Resumen de evidencias a producir

- E-08 RF-09 end-to-end
- E-09 Observabilidad
- E-10 Escalabilidad
- E-11 Resiliencia / Backup / Restore
- Informe final
- Video
- Auditor?a final
- Tag final

