# Instrucciones de ejecucion final (Local)

## 1. Objetivo

Despliegue local con **Kubernetes + Kind + Kustomize**. No incluye despliegues en AWS ni recursos de pago en la nube.

Las pruebas funcionales, carga y resiliencia usan el cluster de Kubernetes y sus NodePorts. Docker Compose queda solo como herramienta de construccion de imagenes y referencia historica, no como el motor principal de pruebas.

## 2. Preparacion del entorno



1. Abrir PowerShell en la carpeta del proyecto.

2. Verificar herramientas:
```powershell
docker --version
docker compose version
```

El comando para instalar kind en Windows es:

`winget install -e --id Kubernetes.Kind`

Despues verifica:

`kind version`

Si winget no esta instalado, alternativas:

`choco install kind -y`

o

`scoop install kind`

```powershell
kind version
kubectl version --client
```

3. Verificar `.env` desde la raiz del proyecto. Si no existe:
```powershell
Copy-Item .\config\ejemplos.env .\.env
```
> `.env` no debe versionarse nunca.

### 2.1 Si vas a probar Kubernetes, dete los contenedores de Compose

Para evitar conflictos de puertos y no mezclar pruebas, baja el stack de Docker antes de empezar:

```powershell
docker compose -f docker/compose.yaml --env-file .env down
docker compose -f docker/compose-helpdesk.yaml --env-file .env down
docker compose -f docker/compose-monitoring.yaml --env-file .env down
```

Opcional para revisar que no queden contenedores activos:

```powershell
docker ps
```

## 3. Stack principal en Kubernetes

1. Validar manifiestos:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validar-k8s-manifiestos.ps1
```

2. Crear o reutilizar el cluster Kind:
```powershell
kind create cluster --config infra/k8s/kind-config.yaml --name apf2-aspefo
kubectl config use-context kind-apf2-aspefo
kubectl get nodes
```

3. Cargar imagenes locales a Kind:
```powershell
docker compose -f docker/compose.yaml --env-file .env build
kind load docker-image apf2/backend-enao:2.0-apf2 apf2/aspefo-demo:2.0-apf2 --name apf2-aspefo
```

4. Crear secretos desde `.env`:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\configurar-k8s-secrets.ps1
```

5. Aplicar el overlay local:
```powershell
kubectl apply -k infra/k8s/overlays/local
```

6. Estado y salud:
```powershell
kubectl -n apf2-aspefo get pods,services,pvc
kubectl -n apf2-aspefo rollout status deployment/backend --timeout=180s
kubectl -n apf2-aspefo rollout status statefulset/db --timeout=180s
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-k8s.ps1
```

## 4. Verificacion base del portal

Use los NodePorts del overlay local:

| Componente | URL |
|---|---|
| Portal | http://localhost:30080 |
| Mesa de ayuda | http://localhost:30081/open.php |
| Grafana | http://localhost:30100 |

Salud del stack:
```powershell
bash ./scripts/verificar-salud.sh http://localhost:30080
```

Verificacion RF-03, RF-04 y RF-08:
```powershell
bash ./scripts/verificar-rf.sh http://localhost:30080
```

Guarda la salida si quieres conservar una evidencia reproducible.

## 5. RF-09 Mesa de ayuda end-to-end

1. Verificar variables de osTicket en `.env`:
   `OSTICKET_DB_PASSWORD`, `OSTICKET_DB_ROOT_PASSWORD`,
   `OSTICKET_INSTALL_SECRET`, `OSTICKET_INSTALL_EMAIL`,
   `OSTICKET_ADMIN_EMAIL`, `OSTICKET_ADMIN_USER` y `OSTICKET_ADMIN_PASS`.

2. Verificar servicio:
```powershell
bash ./scripts/verificar-rf09.sh http://localhost:30081
```

3. Caso manual:
- abrir `http://localhost:30081/open.php`
- crear ticket de prueba
- entrar con el personal en `http://localhost:30081/scp/login.php`
- responder el ticket y verificar la vista del cliente

4. Restart de la base de ayuda para verificar persistencia en el PVC:
```powershell
kubectl -n apf2-aspefo rollout restart statefulset/helpdesk-db
kubectl -n apf2-aspefo rollout status statefulset/helpdesk-db --timeout=180s
```

5. Guardar capturas en:
```text
docs/evidencias/E-08-rf09-ticket-e2e.md
```

## 6. Observabilidad en Kubernetes

1. Consultar metricas del backend:
```powershell
kubectl -n apf2-aspefo exec deployment/backend -- wget -qO- http://localhost:8080/actuator/prometheus
```

2. Consultar targets y reglas de Prometheus:
```powershell
kubectl -n apf2-aspefo exec deployment/prometheus -- wget -qO- http://127.0.0.1:9090/api/v1/targets
kubectl -n apf2-aspefo exec deployment/prometheus -- wget -qO- http://127.0.0.1:9090/api/v1/rules
```

3. Probar telemetria del navegador:
```powershell
curl.exe -i -X POST http://localhost:30080/api/client-logs -H 'Content-Type: application/json' -d '{"events":[{"level":"warning","type":"javascript_error","message":"prueba observabilidad"}]}'
```

4. Verificar Grafana:
```powershell
curl.exe -i http://localhost:30100/api/health
```

5. Abrir el tablero:
```text
http://localhost:30100
```

6. Guardar evidencias en:
```text
docs/evidencias/E-09-observabilidad-final.md
```

## 7. Escalabilidad y elasticidad en Kubernetes

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\prueba-carga-k8s.ps1 -TimeoutSec 300
```

Revisa:
- p50
- p95
- tasa de errores
- peticiones por segundo
- estado del job de K6

Evidencia:
```text
docs/evidencias/E-10-carga-k8s-<fecha>.log
```

## 8. Resiliencia, backup y restore en Kubernetes

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\prueba-resiliencia-k8s.ps1 -TimeoutSec 180
```

Si solo quieres validar self-healing y persistencia sin backup/restore:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\prueba-resiliencia-k8s.ps1 -TimeoutSec 180 -SkipBackup
```

El script mide:
- self-healing del backend
- RTO observado
- backup y restore
- persistencia en PVC

Evidencia:
```text
docs/evidencias/E-13-resiliencia-k8s-<fecha>.log
```

## 9. Rollback controlado en Kubernetes

Guardar el estado previo:
```powershell
kubectl -n apf2-aspefo rollout history deployment/backend
git log --oneline -n 5
```

Si el cambio falla:
```powershell
kubectl -n apf2-aspefo rollout undo deployment/backend
kubectl -n apf2-aspefo rollout status deployment/backend --timeout=180s
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-k8s.ps1
```

## 10. Informe y video

Completa y actualiza:
```text
docs/informe-proyecto-final.md
docs/informe-proyecto-final.docx
docs/video-sustentacion.md
```

## 11. Auditoria final

```powershell
python ./scripts/verificar-codificacion.py .
bash ./scripts/auditar-final.sh
```

Criterios:
- sin BOM
- sin doble codificacion
- sin secretos
- evidencias trazables
- README reproducible

## 12. Cierre y tag final

Si la auditoria pasa:
```powershell
git add .
git commit -m "cierra proyecto final"
git tag -a proyecto-final-2026-2 -m "Proyecto Final ASPEFO 2026-2"
git push --tags
```

## 13. Solucion de problemas en Kubernetes

### Pod no Ready
```powershell
kubectl -n apf2-aspefo get pods
kubectl -n apf2-aspefo describe pod <pod>
kubectl -n apf2-aspefo logs <pod>
```

### Servicio no responde
```powershell
kubectl -n apf2-aspefo get svc frontend helpdesk grafana -o wide
kubectl -n apf2-aspefo rollout status deployment/frontend
```

### Error de port-forward
```powershell
kubectl -n apf2-aspefo port-forward svc/backend 30080:8080
```

## 14. Sobre Docker durante las pruebas Kubernetes

Se pueden desactivar los contenedores de Docker sin apagar Docker Desktop:

```powershell
docker compose -f docker/compose.yaml --env-file .env down
docker compose -f docker/compose-helpdesk.yaml --env-file .env down
docker compose -f docker/compose-monitoring.yaml --env-file .env down
```

Lo que ya no recomendo es usar Docker Compose como motor principal de pruebas. Para Kubernetes necesitas que Docker Desktop siga encendido porque Kind corre como contenedor dentro del host Docker. Si apagas Docker completo, kubectl dejara de poder hablar con el cluster.
