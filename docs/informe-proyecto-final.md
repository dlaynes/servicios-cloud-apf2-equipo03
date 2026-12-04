# Informe tecnico final - ASPEFO

## 6.1 Ficha del proyecto

| Campo | Valor |
|---|---|
| Titulo | Implementacion de una plataforma cloud para el portal institucional y el sistema de inscripcion al ENAO de ASPEFO |
| Problema empresarial | El portal institucional y el proceso de inscripcion al ENAO estan separados y sin visibilidad operativa; se requiere centralizar la postulacion, el control documental, los reportes y la atencion de incidencias. |
| Usuario/beneficiario | Postulantes, personal administrativo de ASPEFO y equipo de soporte. |
| Objetivo general | Disenar, implementar, desplegar y justificar una solucion en nube con arquitectura segmentada, contenedores, persistencia, observabilidad, resiliencia y recuperacion. |
| Objetivos especificos | 1) RF-01..RF-08 funcionales; 2) arquitectura multi-contenedor; 3) monitoreo y alerta; 4) escalabilidad y resiliencia controladas; 5) documento final trazable. |
| Repositorio y version evaluada | `https://github.com/dlaynes/servicios-cloud-apf2-equipo04`, rama `main`, commit/tag final pendiente. |
| Entorno | Docker local con redes segmentadas y equivalencia documentada en AWS; los recursos de AWS son diseno simulado. |
| Estado por componente | Frontend/backend/db/contenedores/red/persistencia/RF03-08 IMPLEMENTADO. RF-09, monitoreo, escalabilidad y resiliencia implementados localmente y pendientes de corridas evidenciadas. AWS SIMULADO. |

## 6.2 Resumen ejecutivo

ASPEFO requiere una plataforma unica para el portal institucional y el sistema ENAO: gestionar postulantes, validar documentos, emitir comprobantes, generar reportes y atender incidencias. La solucion implementada usa una arquitectura multi-contenedor con un frente Nginx, backend Spring Boot y base MySQL 8, sobre redes segmentadas con un unico puerto publicado. El ciclo funcional RF-01..RF-08 ya esta verificado y el proyecto suma soporte, observabilidad y pruebas de resiliencia. Los recursos de AWS permanecen como diseno simulado para evitar despliegue real en esta fase.

## 6.3 Requisitos y criterios de exito

| Requisito | Evidencia |
|---|---|
| RF-01 login y registro | E-04 |
| RF-02 administracion postulante | E-04 |
| RF-03 documentos adjuntos con validacion | E-07 |
| RF-04 comprobante descargable | E-07 |
| RF-05 estado y resultados | E-04 |
| RF-06 gestion administrativa | E-04 |
| RF-07 noticias/eventos/normas | E-04 |
| RF-08 reportes agregados | E-07 |
| RF-09 tickets | E-08 |
| RNF-01 disponibilidad / RNF-02 escalabilidad / RNF-03 rendimiento | E-10 |
| RNF-07 monitoreo | E-09 |
| RNF-06 resiliencia/backup | E-11 |

## 6.4 Continuidad con avances

| Elemento | Propuesta inicial | Versi?n final |
|---|---|---|
| ALCANCE | Portal + ENAO | Portal, ENAO, soporte, metricas y resiliencia |
| ARQUITECTURA | Multi-contenedor basico | Multi-contenedor con monitoreo y mesa de ayuda |
| INFRAESTRUCTURA | Docker local | Docker local, equivalencia AWS documentada |
| DESPLIEGUE | Compose | Compose con healthchecks y replicas opcionales |
| ORQUESTACION | Compose | Compose con replicas y escalado horizontal |
| MONITOREO | Logs y healthcheck | Actuator/Prometheus/Grafana y reglas |
| RESILIENCIA | Persistencia basica | Backup/restore, reinicio y rollback |
| VIDEO | Pendiente | Guion creado; pendiente grabacion |
| INFORME | Pendiente | Documento final en construccion |

## 6.5 Arquitectura final

| Codigo | Componente | Tecnologia | Estado |
|---|---|---|---|
| C-01 | Frontend | React/Nginx | Implementado |
| C-02 | Backend | Spring Boot/Java 21 | Implementado |
| C-03 | Base de datos | MySQL 8 | Implementado |
| C-04 | Red publica | Bridge | Implementado |
| C-05 | Red privada | Bridge internal | Implementado |
| C-06 | Volumen DB | Docker volume | Implementado |
| C-07 | VPC AWS | Terraform | Simulado |
| C-08 | Volumen backend/documents | Docker volume | Implementado |
| C-09 | Helpdesk | osTicket | Implementado localmente |
| C-10 | Monitoring | Prometheus/Grafana | Implementado localmente |

## 6.6 Infraestructura, red y seguridad

| Aspecto | Estado | Evidencia |
|---|---|---|
| Puertos | frontend 8080 publicado, backend/db sin publicar | E-01 |
| Redes | apf2_public 172.28.10.0/24, apf2_private 172.28.20.0/24 | E-01 |
| Segmentacion | backend/db en red privada sin salida a Internet | E-01 |
| Secretos | fuera del repo (`config/ejemplos.env` y `.env` no versionados) | E-05 |
| Minimo privilegio | backend/db no publicados | E-01 |

## 6.7 Implementacion, contenedores y despliegue

| Servicio | Dockerfile | Estado |
|---|---|---|
| frontend | `docker/Dockerfile.frontend` | Implementado |
| backend | `docker/Dockerfile.backend` | Implementado |
| db | imagen MySQL 8 | Implementado |
| helpdesk | `docker/compose-helpdesk.yaml` | Implementado localmente |
| monitoring | `docker/compose-monitoring.yaml` | Implementado localmente |

## 6.8 Datos y persistencia

| Recurso | Datos | Persistencia |
|---|---|---|
| apf2_db_data | applicants, exam_results, comprobantes, documentos | Volumet persistente, backup/restore E-11 |
| apf2_backend_data | documentos y comprobantes | Volumen dedicado |
| apf2_osticket_db_data | tickets y soporte | Volumen dedicado |

## 6.9 Orquestacion y gestion

| Aspecto | Solucion |
|---|---|
| Orquestacion | Docker Compose |
| Healthchecks | `/api/health`, `/health.txt`, MySQL ping, Prometheus/Grafana |
| Escalado | replicas de backend con `--scale` |
| Actualizacion | build/rebuild de imagenes |
| Rollback | imagen/tag/version anterior + `docker compose up -d` |

## 6.10 Escalabilidad y rendimiento

| Aspecto | Estado |
|---|---|
| Script de carga | `scripts/prueba-carga.sh` |
| Variables | p50, p95, tasa de error, duracion, CPU/memoria |
| Comparacion | corrida base vs. mas replicas o mas CPU |
| Pendiente | ejecutar y registrar resultados |

## 6.11 Monitoreo y observabilidad

| Indicador | Fuente | Alerta |
|---|---|---|
| Disponibilidad | `up{job="backend-enao"}` | BackendUnavailable |
| Latencia p95 | histograma HTTP | HttpLatencyP95High |
| Tasa de errores 5xx | contadores HTTP | Http5xxRateHigh |
| Errores de JavaScript/API del navegador | `aspefo_client_errors_total` via `/api/client-logs` | ClientErrorsHigh |
| CPU/memoria | metricas JVM/Actuator | umbral configurable |
| Logs | docker logs + backend logs de telemetria | revision manual |

## 6.12 Resiliencia y tolerancia a fallas

| Escenario | Mecanismo | Evidencia |
|---|---|---|
| Backend cai | healthcheck + restart | E-11 |
| Dependencia SQL lenta | healthcheck, timeout y pool | E-11 |
| Version defectuosa | rollback de imagen/tag | E-11 |
| Perdida de datos | backup/restore MySQL | E-11 |

**RTO propuesto:** <= 5 min.
**RPO propuesto:** 0 min tras restore inmediato; <= 1h con backup automatico.

## 6.13 Datacenter / comparacion

| Aspecto | On-premise | Cloud/hybrid |
|---|---|---|
| Red | control fisico | segmentacion virtual |
| Costo inicial | mayor (solicitudes) | menor (uso) |
| Escalabilidad | limitada por hardware | elastica |
| Operacion | mayor mantenimiento | menor mantenimiento |
| Disponibilidad | depende de un solo DC | posible multi-AZ |

## 6.14 Pruebas

| ID | Tipo | Estado |
|---|---|---|
| T-01 | funcional RF-01..RF-08 | E-07 |
| T-02 | conectividad/red/puertos | E-01 |
| T-03 | persistencia | E-03/E-11 |
| T-04 | carga/escalado | E-10 |
| T-05 | falla/recuperacion | E-11 |
| T-06 | secretos/codificacion | auditar-final |

## 6.15 Costos, riesgos y trade-offs

| Decision | Beneficio | Riesgo |
|---|---|---|
| Docker local | menor costo y reproducibilidad | no equivale a despliegue en la nube |
| Compose | simple y local | menos elasticidad que Kubernetes |
| Prometheus/Grafana | observabilidad directa | consume recursos del host |
| osTicket self-hosted | sin SaaS externo | requiere mantenimiento/backup |
| Filesystem local en RF-03 | funciona en local | migracion a S3 en produccion |

## 6.16 Repositorio y reproducibilidad

| Requisito | Evidencia |
|---|---|
| README ejecutable | `README.md` |
| Evidencias | `docs/evidencias/` |
| Scripts | `scripts/` |
| Codificacion | `verificar-codificacion.py` |
| Secretos | `auditar-final.sh` |

## 6.17 Conclusiones y trabajo futuro

La base funcional esta lograda y verificada. El proyecto integra RF-03/RF-04/RF-08 y prepara los mecanismos finales de observabilidad, escalabilidad y resiliencia. El trabajo pendiente para el cierre es ejecutar las corridas de evidencia, completar el video y publicar el PDF. Para produccion, la siguiente fase deberia migrar el almacenamiento de documentos a S3, la base a RDS y el frente a un balanceador con TLS.

## 6.18 Registro de evidencias

| ID | Evidencia | Ubicacion |
|---|---|---|
| E-01 | Red/seguridad | `docs/evidencias/E-01-red-y-seguridad.md` |
| E-02 | Computo | `docs/evidencias/E-02-computo.md` |
| E-03 | Persistencia | `docs/evidencias/E-03-persistencia.md` |
| E-04 | Contenedores | `docs/evidencias/E-04-contenedores.md` |
| E-05 | Repositorio | `docs/evidencias/E-05-repositorio.md` |
| E-06 | Observabilidad base | `docs/evidencias/E-06-observabilidad.md` |
| E-07 | RF-03/RF-04/RF-08 | `docs/evidencias/E-07-ciclo-funcional-rf.md` |
| E-08 | RF-09 | `docs/evidencias/E-08-rf09-ticket-e2e.md` |
| E-09 | Monitoreo | `docs/evidencias/E-09-observabilidad-final.md` |
| E-10 | Escalabilidad | `docs/evidencias/E-10-escalabilidad-final.md` |
| E-11 | Resiliencia/backup | `docs/evidencias/E-11-resiliencia-final.md` |
