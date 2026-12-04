# Kustomize - ASPEFO en Kubernetes

Esta carpeta define la version declarativa del stack sin AWS. Incluye:

- Namespace `apf2-aspefo`.
- MySQL StatefulSet con PVC para el modulo ENAO.
- Backend Spring Boot como Deployment con probes y PVC de documentos.
- Frontend Nginx como Deployment.
- Prometheus y Grafana con `ConfigMap`, PVC y servicios.
- osTicket con base de datos dedicada, PVC y secretos.
- NetworkPolicy para separar borde publico, backend, datos y monitoreo.

## Uso

```bash
# 0) Crear el cluster Kind local
kind create cluster --config infra/k8s/kind-config.yaml --name apf2-aspefo
kubectl config use-context kind-apf2-aspefo
kubectl get nodes

# 1) Verificar la definicion declarativa con salida compacta
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validar-k8s-manifiestos.ps1

# 1.1) Al reconstruir frontend para el overlay local, fijar el NodePort del helpdesk:
#      .env: VITE_HELPDESK_URL=http://localhost:30081/open.php

# 2) Preparar secretos a partir del archivo .env
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\configurar-k8s-secrets.ps1

# 3) Aplicar el overlay local
kubectl apply -k infra/k8s/overlays/local

# 4) Estado
kubectl -n apf2-aspefo get pods,services,pvc
kubectl -n apf2-aspefo rollout status deployment/backend --timeout=180s
kubectl -n apf2-aspefo rollout status statefulset/db --timeout=180s

# 5) Verificacion rapida
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-k8s.ps1
```

## Acceso con el overlay local

| Componente | Servicio | URL |
|---|---|---|
| Portal | `frontend` | http://localhost:30080 |
| Mesa de ayuda | `helpdesk` | http://localhost:30081/open.php |
| Grafana | `grafana` | http://localhost:30100 |

## Secretos

No se versionan credenciales. `scripts/configurar-k8s-secrets.ps1` crea:

- `apf2-mysql`
- `apf2-backend`
- `apf2-grafana`
- `apf2-osticket`

Los secretos se actualizan de forma idempotente con `kubectl apply`.
