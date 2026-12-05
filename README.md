# Proyecto Final - Servicios Cloud | Plataforma Cloud para ASPEFO

Proyecto Final del curso **Servicios Cloud (100000S91T)**, construido sobre
el avance APF2 de la plataforma de ASPEFO: **Portal Institucional**,
**Sistema de Inscripcion al ENAO**, cierre funcional de RF-03/RF-04/RF-08
y base de la mesa de ayuda RF-09.

| Dato | Valor |
|---|---|
| Titulo | IMPLEMENTACION DE UNA PLATAFORMA CLOUD PARA EL PORTAL INSTITUCIONAL Y EL SISTEMA DE INSCRIPCION AL ENAO DE ASPEFO |
| Organizacion | ASPEFO (Asociacion Peruana de Facultades de Odontologia) |
| Curso | Servicios Cloud (100000S91T) - Semana 16 - PF |
| Docente | Rodriguez Vilcarromero, Carlos Daniel |
| Seccion | 42880 |
| Integrantes | Figueroa Quispe, Marlon Dayer; Laynes Gonzales, Donato Cassel (U23201439); Puma Polo, Paolo Ricardo (U21300760); Quispe Rodriguez, Marita Lizet (U23209774) |
| Repositorio | https://github.com/dlaynes/servicios-cloud-apf2-equipo04 |

## 1. Que contiene este repositorio

```text
|-- README.md                 Este documento
|-- app/                      Codigo de la solucion
|   |-- aspefo-demo/          Frontend React + Vite (portal institucional y ENAO)
|   `-- backend-enao-ti/      API REST Spring Boot 3.3.0 (modulo ENAO)
|-- docker/
|   |-- Dockerfile.backend    Build multi-stage del backend
|   |-- Dockerfile.frontend   Build multi-stage del frontend
|   |-- nginx-frontend.conf   SPA + proxy inverso hacia la API (mesa de ayuda en puerto 8081)
|   |-- compose.yaml          Orquestacion del portal, el backend y la base de datos
|   `-- compose-helpdesk.yaml Orquestacion de la mesa de ayuda (RF-09, osTicket)
|-- infra/
|   |-- cloud/                Manifiestos Terraform de la VPC de destino
|   |   |-- vpc.tf
|   |   `-- security-groups.tf
|   |-- k8s/                   Manifiestos declarativos Kubernetes/Kustomize
|   `-- network/README.md     Equivalencia Docker <-> AWS
|-- config/ejemplos.env       Variables de ejemplo, sin secretos
|-- docs/                     Documentacion tecnica, evidencias y guias
|   `-- sql/                  Indices complementarios para RF-03, RF-04 y RF-08
|-- scripts/                  Utilidades de verificacion
`-- evidencias/               Capturas y salidas de consola
```

## 2. Codigo de la aplicacion en `app/`

El frontend (`app/aspefo-demo`) y el backend (`app/backend-enao-ti`) forman
**parte de este repositorio**: no hay submodulos, de modo que la revision del
Proyecto Final puede hacerse clonando un unico repositorio. Los origenes con sus
respectivos historiales son:

| Ruta | Repositorio de origen |
|---|---|
| `app/aspefo-demo` | https://github.com/dlaynes/aspefo-demo |
| `app/backend-enao-ti` | https://github.com/dlaynes/backend-enao-ti |

Clonar y trabajar sobre el repositorio:

```bash
git clone https://github.com/dlaynes/servicios-cloud-apf2-equipo04.git
cd servicios-cloud-apf2-equipo04
```

Con este esquema `git status` del repositorio muestra directamente los
cambios dentro de `app/`, lo mismo que los cambios de documentacion, sin
necesidad de revisar repositorios separados.

## 3. Requisitos

| Herramienta | Version | Uso |
|---|---|---|
| Docker Engine | 24 o superior | Ejecucion de los contenedores |
| Docker Compose | v2 o superior (incluido en Docker Desktop) | Orquestacion multi-contenedor |
| Kubernetes | kubectl 1.28+ y Kind o Docker Kubernetes habilitado | Orquestacion y despliegue con Kustomize |
| Git | 2.30 o superior | Clonado del repositorio |
| Java | 21 (JDK) | Solo para ejecutar el backend fuera de Docker |
| Maven | 3.9 o superior | Solo para compilar el backend fuera de Docker |
| Node.js | 22 (LTS) | Solo para el desarrollo del frontend |

Para la sustentacion basta con Docker Desktop + Kind; Java, Maven y Node solo
son necesarios para trabajar sobre el codigo sin contenedores.

## 4. Configuracion

El repositorio **no contiene credenciales**. Copie el archivo de ejemplo
y complete los valores:

```bash
cp config/ejemplos.env .env
```

| Variable | Obligatoria | Descripcion |
|---|---|---|
| `FRONTEND_PORT` | No | Puerto del host donde se publica el frontend. Por defecto `8080`. |
| `MYSQL_PASSWORD` | Si | Contrasena del usuario `enao` de MySQL. |
| `MYSQL_ROOT_PASSWORD` | Si | Contrasena del usuario `root` de MySQL. |
| `JWT_SECRET` | Si | Secreto de firma de los tokens JWT (HS256). Minimo 32 bytes. |
| `CORS_ALLOWED_ORIGINS` | No | Origenes permitidos, separados por coma. Por defecto `http://localhost:8080`. |

### Mesa de ayuda (osTicket)

Estas variables aplica solo al compose `docker/compose-helpdesk.yaml`:

| Variable | Obligatoria | Descripcion |
|---|---|---|
| `OSTICKET_PORT` | No | Puerto publico de osTicket. Por defecto `8081`. |
| `OSTICKET_IMAGE_TAG` | No | Etiqueta de imagen. Por defecto `1.18.4-php8.4.27`. |
| `OSTICKET_DB_PASSWORD` | Si | Contrasena del usuario de la base dedicada. |
| `OSTICKET_DB_ROOT_PASSWORD` | Si | Contrasena root de la base dedicada. |
| `OSTICKET_INSTALL_SECRET` | Si | Sal de instalacion; generela una vez y mantengala estable. |
| `OSTICKET_INSTALL_EMAIL` | Si | Correo de la mesa de ayuda, distinto al administrador. |
| `OSTICKET_ADMIN_EMAIL` | Si | Correo del administrador inicial. |
| `OSTICKET_ADMIN_USER` | No | Usuario del administrador inicial. `ostadmin` por defecto, porque `admin` esta reservado. |
| `OSTICKET_ADMIN_PASS` | Si | Contrasena del administrador inicial. |
| `OSTICKET_APP_URL` | No | URL publica con `/` final. Por defecto `http://localhost:8081/`. |



### Sembrado de datos y usuario del personal

El backend ya no depende de un switch en el entorno:
`DataSeeder` revisa directamente si las tablas `users` y `applicants` estan
vacias. Si la tabla tiene datos, omite la insercion. Si esta vacia y llegan
las contrasenas, crea los usuarios iniciales y el postulante de ejemplo
Si las contrasenas van vacias, `AdminBootstrap` puede crear al administrador
la primera vez con `ENAO_ADMIN_BOOTSTRAP_PASSWORD`.

Como indicador de estado, `/api/health` devuelve tambien `adminAccount`:

```text
{"status":"UP","service":"backend-enao","timestamp":"...","database":"UP","adminAccount":"CONFIGURED"}
```

`CONFIGURED` significa que hay un usuario de personal; `MISSING`, que no, y que
definir `ENAO_ADMIN_BOOTSTRAP_PASSWORD` es lo que hace falta. Se usan variables separadas por proposito y no exponen
credenciales.

### Sembrado por tablas vacias

El backend no depende de un switch en el entorno. Controla el seed por vacios:

- `users` vacia y `ENAO_SEED_ADMIN_PASSWORD` + `ENAO_SEED_MAINTAINER_PASSWORD` configuradas: inserta los usuarios.
- `applicants` vacia y `ENAO_SEED_DEMO_PASSWORD` configurada: inserta el postulante y su resultado.
- Cualquiera de las dos tablas con datos: el seed se omite.
- Contraseñas vacias: no hay inserciones.

Esto sirve tanto para desarrollo como para el despliegue con contenedores.

Generar secretos aleatorios:

```bash
# Linux / macOS
openssl rand -base64 48

# Windows PowerShell
[Convert]::ToBase64String((1..48 | ForEach-Object { Get-Random -Maximum 256 }))
```

> `.env` esta en `.gitignore`. No lo versione nunca.

## 5. Construccion y ejecucion

### 5.1 Con Docker (reproducible)

```bash
# Construir las imagenes
docker compose -f docker/compose.yaml --env-file .env build

# Levantar los servicios
docker compose -f docker/compose.yaml --env-file .env up -d

# Ver el estado
docker compose -f docker/compose.yaml --env-file .env ps

# Seguir los logs
docker compose -f docker/compose.yaml --env-file .env logs -f
```

La aplicacion queda disponible en **http://localhost:8080**.

El orden de arranque esta controlado por comprobaciones de salud:
la base de datos debe estar sana antes de que arranque el backend, y el
backend debe estar sano antes de que arranque el frontend.

### 5.2 Con Kubernetes y Kind (Kustomize)

Los manifiestos declarativos estan en `infra/k8s/base` (namespace, redes,
volumenes, servicios, healthchecks, monitoreo y helpdesk) y `infra/k8s/overlays/local`
(NodePorts para el laboratorio). No hay secretos versionados.

1. Crear el cluster local con Kind:

```powershell
kind create cluster --config infra/k8s/kind-config.yaml --name apf2-aspefo
kubectl config use-context kind-apf2-aspefo
kubectl get nodes
```

2. Construir y cargar imagenes locales:

```powershell
docker compose -f docker/compose.yaml --env-file .env build
kind load docker-image apf2/backend-enao:2.0-apf2 apf2/aspefo-demo:2.0-apf2 --name apf2-aspefo
```

3. Validar manifiestos con salida compacta:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\validar-k8s-manifiestos.ps1
```

4. Crear secretos desde `.env`:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\configurar-k8s-secrets.ps1
```

5. Desplegar con Kustomize:

```powershell
kubectl apply -k infra/k8s/overlays/local
```

6. Estado y acceso:

```bash
kubectl -n apf2-aspefo get pods,services,pvc
kubectl -n apf2-aspefo rollout status deployment/backend --timeout=180s
```

7. Verificacion rapida del cluster:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-k8s.ps1
```

Con el overlay local, los bordes publicos quedan en:

| Componente | URL |
|---|---|
| Portal | http://localhost:30080 |
| Mesa de ayuda | http://localhost:30081/open.php |
| Grafana | http://localhost:30100 |

Para probar el backend sin exponerlo, usa:

```powershell
kubectl -n apf2-aspefo port-forward svc/backend 8080:8080
```

Backend, con base de datos H2 en memoria y datos de ejemplo:

```bash
cd app/backend-enao-ti
mvn spring-boot:run
```

El perfil por defecto es `dev` (H2 en memoria, sembrado activado con
usuarios de prueba). La API queda en http://localhost:8080.

Frontend:

```bash
cd app/aspefo-demo
npm ci
npm run dev
```

El frontend de desarrollo escucha en el puerto 3000 y usa
`VITE_API_URL` para apuntar a la API.

> En desarrollo el frontend se conecta al backend por un origen distinto
> (3000 frente a 8080), por eso en el perfil `dev` estan habilitados los
> origenes `http://localhost:3000` e `http://127.0.0.1:3000` en CORS.
> En el despliegue con contenedores el navegador usa un unico origen y
> CORS no se activa.

## 6. Verificacion

### 6.1 Salud de los servicios

```bash
bash scripts/verificar-salud.sh http://localhost:8080
```

Comprueba que la SPA responde, que el proxy inverso alcanza el backend,
que el backend declara su base de datos en estado `UP`, que un login
invalido devuelve `400` (y no `500`) y que MySQL no esta publicado en el
host.

### 6.2 Codificacion de los archivos

```bash
python scripts/verificar-codificacion.py .
```

Comprueba que ningun archivo de texto tiene BOM, que todos decodifican
como UTF-8 estricto y que no hay caracteres de control C1, que son la
huella de una doble codificacion. Es una comprobacion de referencia del
proyecto: todo el codigo se versiona en UTF-8 sin BOM.

### 6.3 Mesa de ayuda (RF-09)

```bash
bash scripts/verificar-rf09.sh http://localhost:8081
```

La mesa de ayuda queda publicada en `http://localhost:8081/open.php` y el portal enlaza a este borde dedicado.

### 6.3 Verificacion de monitoreo

```bash
bash scripts/verificar-monitoring.sh http://localhost:8080 http://localhost:3000
```

El stack de monitoreo local usa Prometheus y Grafana definidos en
`docker/compose-monitoring.yaml`. Para iniciar:

```bash
docker compose -f docker/compose-monitoring.yaml --env-file .env up -d
```

Ademas de metricas del backend, el portal captura errores de JavaScript,
recursos y llamadas API con `app/aspefo-demo/src/lib/clientTelemetry.ts`.
Los eventos se envian a `POST /api/client-logs`, se registran como logs sin
datos personales y se convierten en la metrica Prometheus
`aspefo_client_errors_total`.

### 6.4 Comprobaciones manuales de la aplicacion

```bash
# Estado del backend
curl -s http://localhost:8080/api/health

# Login de administrador (usuarios de ejemplo del perfil dev)
curl -s -X POST http://localhost:8080/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"docNumber":"admin","password":"admin123"}'

# Aislamiento de la red privada
docker network inspect apf2_private --format '{{.Internal}}'
# Debe imprimir: true

# Persistencia: reiniciar la base de datos no debe borrar los datos
docker compose -f docker/compose.yaml restart db
```

### 6.5 Prueba de carga

```bash
bash scripts/prueba-carga.sh http://localhost:8080/api/health 40
```

En Windows:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\prueba-carga.ps1 -Url http://localhost:8080/api/health -Iterations 40
```

### 6.6 Prueba de resiliencia

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\prueba-resiliencia.ps1 -BaseUrl http://localhost:8080 -EnvFile .env
```


### 6.7 Scripts compatibles con Windows

En Windows 10/11 usa los archivos `.ps1` desde PowerShell. No uses WSL ni Git Bash para las verificaciones principales:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-rf.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-rf09.ps1 -BaseUrl http://localhost:8081
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-monitoring.ps1 -BaseUrl http://localhost:8080 -GrafanaUrl http://localhost:3000
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\consultar-osticket-staff.ps1 -Username ostadmin
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-salud.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\prueba-carga.ps1 -Url http://localhost:8080/api/health -Iterations 40
```

## 7. Arquitectura en resumen

```text
Navegador
   |
   |  http://localhost:8080
   v
+---------------------------+        red publica        +---------------------------+
|  frontend (Nginx)         |-------------------------->|  backend (Spring Boot)    |
|  SPA estatica             |   /api/ -> backend:8080   |  API REST ENAO            |
|  apf2_public             |                           |  apf2_private             |
+---------------------------+                           +---------------------------+
                                                                  |
                                                                  | 3306/tcp
                                                                  v
                                                      +---------------------------+
                                                      |  db (MySQL 8)             |
                                                      |  volumen apf2_db_data    |
                                                      |  apf2_private             |
                                                      +---------------------------+
```

- Solo el **frontend** publica un puerto hacia el host.
- El **backend** y la **base de datos** no son alcanzables desde el host.
- La red `apf2_private` es `internal: true`: sin salida a Internet.
- El navegador usa **un unico origen**, por lo que no se requiere CORS.

Detalle completo en `docs/topologia-red.md` y `docs/arquitectura.md`.

## 8. Estado real de los componentes

El proyecto distingue tres estados. Este es el estado verificable en la version actual:

| Componente | Estado | Detalle |
|---|---|---|
| Red segmentada y aislamiento | **IMPLEMENTADO** | Dos redes Docker con CIDR fijo, red privada `internal`, unico puerto publicado. |
| Contenedores y comunicacion | **IMPLEMENTADO** | 3 servicios en `compose.yaml` con healthchecks y dependencias ordenadas. |
| Imagenes multi-stage | **IMPLEMENTADO** | Backend: solo el JAR sobre JRE Alpine, usuario no-root. Frontend: solo el build sobre Nginx. |
| Persistencia de datos | **IMPLEMENTADO** | Volumen Docker `apf2_db_data` para MySQL. |
| API REST ENAO | **IMPLEMENTADO** | Login con JWT, roles ADMIN/MAINTAINER/APPLICANT, ciclo de postulacion y resultados verificado. |
| RF-03 documentos | **IMPLEMENTADO** | Subida, validacion de contenido y tamano, SHA-256, revision y persistencia verificadas por E-07. |
| RF-04 comprobante | **IMPLEMENTADO** | Generacion de PDF, serial, hash, verificacion publica y anulacion verificadas por E-07. |
| RF-08 reportes | **IMPLEMENTADO** | Agregaciones por estado, periodo, sede e institucion y exportaciones verificadas por E-07. |
| RF-09 mesa de ayuda | **PARCIALMENTE IMPLEMENTADO** | osTicket tiene Compose y Kind desplegados, con red y PVC; falta el ticket extremo a extremo desde el portal. |
| Portal institucional | **IMPLEMENTADO** | Frontend React compilado, 0 errores de TypeScript. |
| VPC de AWS, RDS, ALB, NAT | **SIMULADO** | Definido en `infra/cloud/` con Terraform; no desplegado en AWS. |
| Monitoreo y alertas | **IMPLEMENTADO LOCALMENTE** | Prometheus/Grafana activos; backend y errores del navegador (`aspefo_client_errors_total`). Falta captura formal del dashboard/regla. |
| Orquestacion declarativa | **IMPLEMENTADO EN KIND** | Manifiestos en `infra/k8s/`, overlay local, PVC, NetworkPolicies y secretos creados con Kubernetes. |

> No se afirma en ningun documento que exista un despliegue en la nube.
> Los recursos de AWS son el diseno del destino, no un despliegue
> realizado.

## 9. Documentacion adicional

| Documento | Contenido |
|---|---|
| `docs/arquitectura.md` | Componentes, flujo de datos y decisiones tecnicas. |
| `docs/topologia-red.md` | Subredes, rutas, puertos y reglas de seguridad. |
| `docs/inventario-computo-almacenamiento.md` | Inventario de recursos con estado. |
| `docs/matriz-trazabilidad.md` | Requisito -> componente -> archivo -> evidencia. |
| `docs/pendientes-proyecto-final.md` | Pendientes y criterios del Proyecto Final. |
| `docs/informe-proyecto-final.md` | Informe tecnico final en formato texto. |
| `docs/evidencias/` | Evidencias E-01 a E-11. |
| `infra/network/README.md` | Equivalencia entre Docker y AWS. |
| `docs/guia-verificacion-evidencias.md` | Guia general ordenada para verificar E-01 a E-11. |
| `docs/floci-cli.md` | Guia opcional del emulador AWS (Floci) para pruebas locales. |
| `docs/plan-rf-pendientes.md` | Cierre tecnico y trazabilidad de RF-03, RF-04, RF-08 y RF-09. |
| `docs/sql/schema-complementario.sql` | Esquema e indices complementarios usados por RF-03, RF-04 y RF-08. |
