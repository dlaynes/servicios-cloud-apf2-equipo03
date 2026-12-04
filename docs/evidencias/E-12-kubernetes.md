# E-12 - Stack declarativo desplegado en Kind

**Que demuestra:** que la plataforma principal, osTicket, Prometheus y Grafana se
despliegan de forma declarativa con Kubernetes/Kustomize en un cluster local Kind.

**Estado:** VERIFICADA el 01/12/2026. Todos los pods quedaron `Ready`, los PVC
quedaron enlazados y los tres bordes publicos respondieron `HTTP 200`.

## Comandos ejecutados

```powershell
kind create cluster --config infra/k8s/kind-config.yaml --name apf2-aspefo
kubectl config use-context kind-apf2-aspefo
kubectl get nodes

docker compose -f docker/compose.yaml --env-file .env build
kind load docker-image apf2/backend-enao:2.0-apf2 apf2/aspefo-demo:2.0-apf2 --name apf2-aspefo

powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validar-k8s-manifiestos.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\configurar-k8s-secrets.ps1
kubectl apply -k infra/k8s/overlays/local
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-k8s.ps1
```

## Resultado

```text
deployment.apps/backend      1/1 Running
deployment.apps/frontend     1/1 Running
deployment.apps/grafana      1/1 Running
deployment.apps/helpdesk     1/1 Running
deployment.apps/prometheus   1/1 Running
statefulset.apps/db          1/1 Running
statefulset.apps/helpdesk-db 1/1 Running
```

```text
service/frontend      NodePort 80:30080/TCP
service/helpdesk      NodePort 80:30081/TCP
service/grafana       NodePort 3000:30100/TCP
```

```text
200 http://localhost:30080/health.txt
200 http://localhost:30080/api/health
200 http://localhost:30081/open.php
200 http://localhost:30100/api/health
```

`http://localhost:30080/api/health` devolvio:

```json
{"status":"UP","service":"backend-enao","database":"UP","adminAccount":"CONFIGURED"}
```

## Componentes

| Recurso | Tipo | Componente | Estado |
|---|---|---|---|
| `backend` | Deployment | Spring Boot ENAO | `Ready` |
| `frontend` | Deployment | Nginx + React build | `Ready` |
| `db` | StatefulSet | MySQL ENAO | `Ready` |
| `helpdesk` | Deployment | osTicket | `Ready` |
| `helpdesk-db` | StatefulSet | MySQL osTicket | `Ready` |
| `grafana` | Deployment | Grafana | `Ready` |
| `prometheus` | Deployment | Prometheus | `Ready` |

## Notas

- La primera corrida de osTicket demora varios minutos hasta terminar la
  inicializacion y pasar su readiness probe.
- Las credenciales se crean con `scripts/configurar-k8s-secrets.ps1` desde
  `.env`; no se versionan.
- `infra/k8s/kind-config.yaml` expone los NodePorts `30080`, `30081` y `30100` al host.
