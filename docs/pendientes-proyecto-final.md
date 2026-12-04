# Pendientes Proyecto Final 2026-2 - ASPEFO

| Campo | Valor |
|---|---|
| Fecha de elaboracion | 26/11/2026 |
| Fecha de entrega del Proyecto Final | 03/12/2026 |
| Documento fuente | `S16_s1 - Proyecto Final - 2026-2.docx` |
| Proyecto base | Plataforma cloud para el portal institucional y el sistema de inscripcion ENAO de ASPEFO |
| Alcance declarado previamente | Docker local con redes segmentadas y diseno AWS simulado; no se declara un despliegue real en la nube |
| Estado general | Base funcional y despliegue local verificables. Escalabilidad, resiliencia y backup/restore estan ejecutadas y evidenciadas; quedan RF-09 end-to-end, captura formal de monitoreo, rollback, PDF final y tag de cierre |

## 1. Objetivo

Este documento consolida los pendientes del Proyecto Final a partir de la plantilla S16, el estado real del repositorio y las evidencias existentes. Su proposito es:

1. identificar los entregables obligatorios que aun no cumplen la plantilla final;
2. definir la evidencia esperada y el criterio de aceptacion de cada pendiente;
3. evitar retrabajo reutilizando las evidencias E-01 a E-07 ya obtenidas;
4. fijar el orden recomendado de trabajo para llegar al 03/12/2026.

## 2. Estado de partida

### 2.1 Lo que ya esta implementado o verificado

| Componente o evidencia | Estado | Observacion |
|---|---|---|
| Portal institucional, registro, login, gestion ENAO y resultados | Implementado | Cubre RF-01, RF-02, RF-05, RF-06 y RF-07. |
| RF-03 documentos adjuntos | Implementado y verificado | Subida, validacion por tamano y tipo, integridad SHA-256, revision y rechazos. |
| RF-04 comprobante de inscripcion | Implementado y verificado | Emision, PDF, serial, hash, verificacion publica y anulacion. |
| RF-08 reportes agregados | Implementado y verificado | Agrupaciones por estado, periodo, sede e institucion; exportacion JSON/CSV/PDF. |
| Red segmentada en Docker | Implementado | `apf2_public` y `apf2_private` con aislamiento y un solo puerto publicado. |
| Contenedores y despliegue | Implementado | Dockerfiles multi-stage, Compose, healthchecks y orden de arranque. |
| Persistencia | Implementado | Volumen Docker para MySQL y volumen para documentos. |
| Ciclo funcional RF-03/RF-04/RF-08 | Verificado | E-07 registra 28 de 28 comprobaciones correctas. |
| Repositorio, README y no-secretos | Implementado en APF2 | Requiere revision final antes del cierre. |
| Diseno AWS | Simulado | Terraform y equivalencias documentadas, sin despliegue en AWS. |
| RF-09 mesa de ayuda | Parcial | osTicket y su compose existen en `http://localhost:8081/open.php`, con enlace desde el portal; queda probar el ticket extremo a extremo. |
| Monitoreo | Implementado localmente | Prometheus/Grafana activos; backend, JVM y errores del navegador con dashboard y reglas. Falta captura final en E-09. |
| Resiliencia y RTO/RPO | Parcial | Mecanismos definidos, pero faltan pruebas controladas y valores medidos. |
| Escalabilidad y elasticidad | Pendiente | No hay prueba de carga ni comparacion con variacion de instancias/recursos. |
| Informe final S16 | Pendiente | La plantilla no esta completada ni convertida en PDF final. |
| Video final | Pendiente | No hay grabacion 8-12 minutos en YouTube no listado. |

### 2.2 Correccion documental aplicada

El README, la matriz de trazabilidad, el plan RF y el indice de evidencias
fueron reconciliados con `E-07` el 26/11/2026. RF-03, RF-04 y RF-08 ahora
aparecen como implementados y verificados; RF-09 sigue parcial hasta
completar su evidencia end-to-end.

## 2.3 Estado al 29/11/2026 y 02/12/2026

| Pendiente | Estado actual | Pendiente restante |
|---|---|---|
| P-02 RF-09 | Infraestructura lista en Docker y Kind; ruta activa `http://localhost:30081/open.php` en Kind y enlace desde el portal. | Ejecutar el ticket extremo a extremo y registrar su persistencia. |
| P-03 Monitoreo | Stack Prometheus/Grafana activo; backend, CPU/memoria y errores del navegador ya tienen metricas, dashboard y reglas. | Ejecutar captura final del panel/regla y registrar `E-09`. |
| P-04 Escalabilidad | Corridas base/escalada en Docker y carga K6 en Kubernetes con 0 errores y p95<3 s. | Ninguna. |
| P-05 Resiliencia | Reinicio backend/db, self-healing en Kubernetes, backup/restore y persistencia con PVC verificados. | Ninguna. |
| P-06 Backup/Restore | Backup/restore controlado verificados en Docker y Kubernetes (mysqldump + PVC). | Ninguna. |
| P-07 Rollback | Procedimiento documentado en `E-11`. | Ejecutar si existe imagen/tag anterior. |
| P-11 Kubernetes | Cluster Kind activo; secretos aplicados y stack desplegado con Kustomize. | Ninguna; conservar la salida de `scripts/verificar-k8s.ps1` y E-12. |
## 3. Pendientes importantes del Proyecto Final

| ID | Pendiente | Objetivo | Criterio de aceptacion | Evidencia sugerida | Prioridad |
|---|---|---|---|---|---|
| P-01 | ~~Actualizar trazabilidad y estados del repositorio~~ | Registrar la correccion documental aplicada. | CERRADO el 26/11/2026: README, matriz, plan RF e indice de evidencias reconciliados con E-07; sin contradicciones de estado. | Cambios en `README.md`, `docs/matriz-trazabilidad.md`, `docs/plan-rf-pendientes.md` y `docs/evidencias/README.md`. | Cerrada |
| P-02 | Cerrar RF-09 extremo a extremo | Demostrar la mesa de ayuda desde el portal hasta la respuesta interna, no solo el compose. | Ruta activa en Kind `http://localhost:30081/open.php`, osTicket disponible, portal enlaza a la mesa de ayuda, se crea un ticket desde el usuario final y otro usuario responde; persistencia verificada tras reinicio. | `docs/evidencias/E-08-rf09-ticket-e2e.md` con capturas, logs, estado de pods y verificacion de PVC/volumen. | **Importante** |
| P-03 | Completar monitoreo y observabilidad | Cubrir indicadores de backend, aplicacion y navegador con logs y alertas. | Metricas visibles para disponibilidad, latencia, errores 5xx, errores de JavaScript/API, CPU y memoria; logs accesibles; reglas `BackendUnavailable`, `HttpLatencyP95High`, `Http5xxRateHigh` y `ClientErrorsHigh` cargadas y probadas. | `docs/evidencias/E-09-observabilidad-final.md`, dashboard, reglas, salida de metricas y captura de alerta. | **Importante** |
| P-04 | Ejecutar prueba de carga y variacion de instancias | Cubrir escalabilidad/elasticidad con datos medidos, no solo analisis. | Script reproducible y corrida en dos condiciones; resultados con p50/p95, tasa de errores y consumo; comparacion con backend o replicas ajustadas. | `docs/evidencias/E-10-escalabilidad-final.md`, script, salidas crudas y grafico o tabla. | Cerrada |
| P-05 | Ejecutar prueba de falla y recuperacion | Medir recuperacion ante instancia caida y aplicar dos mecanismos demonstrables. | Fallas controladas de backend y/o base de datos; healthcheck/reinicio/persistencia comprobados; tiempos de deteccion y recuperacion registrados. | `docs/evidencias/E-11-resiliencia-final.md` con comando, hora, salida y analisis RTO. | Cerrada |
| P-06 | Ejecutar backup y restore | Comprobar RPO/continuidad con restauracion real en el alcance local. | `mysqldump` y restauracion ejecutadas; datos verificables antes y despues; RPO definido y razonado. | `docs/evidencias/E-11-resiliencia-final.md` o evidencia separada, con conteo/hash antes y despues. | Cerrada |
| P-07 | Documentar rollback controlado | Cubrir rollback como mecanismo de resiliencia. | Procedimiento reproducible que regrese a imagen/tag/commit anterior; el portal vuelve aHealthy y el flujo principal responde. | `docs/evidencias/E-11-resiliencia-final.md` con hashes, comandos, salida `docker compose ps` y prueba funcional. | **Importante** |
| P-08 | Completar informe tecnico S16 | Convertir la plantilla en informe de 12-20 paginas con trazabilidad y estados transparentes. | Todas las secciones 6.1 a 6.18 completas; componente por componente declarado como Implementado/Parcial/Simulado; evidencias referenciadas por ID. | `docs/informe-proyecto-final.docx/pdf`. | **Importante** |
| P-09 | Grabar video de sustentacion | Cumplir el entregable audiovisual con participacion de todos. | Video 8-12 minutos en YouTube no listado, con demo funcional, monitoreo, escalabilidad, falla/recuperacion y conclusiones. | URL no listada y guion final. | Omitida |
| P-10 | Congelar version final y auditoria | Garantizar reproducibilidad y entrega ordenada. | Tag final, README ejecutable, `git status` limpio, sin secretos, sin BOM/encoding defectuoso y con instrucciones de verificacion actualizadas. | Tag, commit final, salidas de verificacion y `git log`. | **Importante** |
| P-11 | ~~Desplegar en Kubernetes~~ | Validar la orquestacion declarativa del stack. | CERRADO el 01/12/2026: pods Ready, PVC enlazados, backend healthcheck UP, portal en `30080`, helpdesk en `30081` y Grafana en `30100`. | `scripts/verificar-k8s.ps1`, `docs/evidencias/E-12-kubernetes.md`. | Cerrada |

## 4. Pendientes por seccion del informe final

| Seccion del Word S16 | Estado actual | Trabajo pendiente |
|---|---|---|
| 6.1 Ficha del proyecto | Pendiente | Completar titulo, problema, beneficiarios, objetivos, repositorio, commit/tag y estados. |
| 6.2 Resumen ejecutivo | Pendiente | Redactar 200-300 palabras con problema, solucion, pruebas, resultados y limitaciones. |
| 6.3 Requisitos y criterios | Requiere revision | Actualizar lista completa RF/RNF y criterios medibles con identificadores de evidencia. |
| 6.4 Continuidad | Pendiente | Comparar APF1/APF2 con version final y justificar cambios. |
| 6.5 Arquitectura final | Ya hay base | Refrescar diagrama para incluir RF-03/04/08, RF-09, observabilidad y mecanismos resilientes. |
| 6.6 Infraestructura, red y seguridad | Ya hay base | Declarar Docker local como entorno ejecutado y AWS como diseno simulado. |
| 6.7 Implementacion y despliegue | Ya hay base | Actualizar servicios, rutas, comandos y healthchecks; agregar mesa de ayuda si se habilita. |
| 6.8 Datos y persistencia | Ya hay base | Agregar prueba de backup/restore y explicacion de RPO. |
| 6.9 Orquestacion y gestion | Ya hay base | Actualizar con Compose, healthchecks, dependencias y limitaciones frente a Kubernetes. |
| 6.10 Escalabilidad y rendimiento | Medido localmente | Datos de p50/p95 y consumo registrados en E-10; falta interpretacion productiva. |
| 6.11 Monitoreo y observabilidad | Implementado localmente | Stack activo; falta captura formal de dashboard y regla. |
| 6.12 Resiliencia y recuperacion | Implementado localmente | Resiliencia, backup/restore y persistencia verificados en E-11; rollback pendiente de ejecutar. |
| 6.13 Datacenter/comparacion | Pendiente | Completar comparacion on-premise, cloud e hibrido o justificar no aplica. |
| 6.14 Pruebas | Requiere revision | Consolidar T-01 a T-06 con esperado, obtenido, estado y evidencia. |
| 6.15 Costos, riesgos y trade-offs | Pendiente | Documentar decisiones, alternativas y riesgos. |
| 6.16 Repositorio y reproducibilidad | Ya hay base | Actualizar estructura, contribuciones, commit/hash y verificacion. |
| 6.17 Conclusiones y trabajo futuro | Pendiente | Sintetizar logros, limitaciones y evolucion a produccion. |
| 6.18 Registro de evidencias | Requiere revision | Mapear E-01 a E-11 y definir ubicaciones finales. |

## 5. Implementacion tecnica recomendada

### 5.1 RF-09

1. Revisar `docker/compose-helpdesk.yaml` y variables de `config/ejemplos.env`.
2. Confirmar que `app/aspefo-demo/src/components/Header.tsx` enlace a `http://localhost:8081/open.php` y que `App.tsx` redirija la ruta antigua `/soporte` hacia ese enlace.
3. Probar osTicket, crear un ticket desde el portal o su interfaz publica y responderlo desde el personal.
4. Reiniciar `helpdesk-db` y verificar que el ticket sobrevive.
5. Registrar el caso, incluir captura de ambos lados y documentar la licencia GPL-2.0.

### 5.2 Observabilidad

1. Exponer metricas desde el backend o recolectar metricas de Docker.
2. Agregar colector/panel al Compose o documentar la alternativa local usada.
3. Definir al menos: disponibilidad, latencia, tasa de errores, CPU y memoria.
4. Configurar una alerta/regla, por ejemplo latencia p95 superior a 3 segundos o backend unhealthy.
5. Guardar dashboard, logs, salida de metricas y captura de la regla.

### 5.3 Escalabilidad

1. Crear un script reproducible de carga para el endpoint publico principal.
2. Ejecutar una corrida base con la configuracion actual.
3. Ejecutar una segunda corrida con mas recursos o replicas.
4. Registrar carga, duracion, p50, p95, errores, CPU y memoria.
5. Interpretar cuando conviene escalar horizontalmente y cuando el cuello de botella es la base de datos.

### 5.4 Resiliencia y backup/restore

1. Probar caida/reinicio del backend y verificacion de healthcheck.
2. Probar caida/reinicio de la base de datos y verificacion de persistencia.
3. Ejecutar `mysqldump`, provocar perdida controlada y restaurar.
4. Comparar conteos o hash antes y despues.
5. Definir RTO y RPO como objetivos del alcance documentado.
6. Probar rollback a un tag/commit anterior si el tiempo lo permite.

## 6. Agenda sugerida hasta el 03/12/2026

| Fecha | Actividad |
|---|---|
| 26/11 | Validar entorno y correr el ciclo funcional actual. |
| 27/11 | Cerrar RF-09 (P-02); P-01 ya quedo como correccion documental aplicada. |
| 28/11 | Implementar y evidenciar monitoreo, alerta y logs P-03. |
| 29/11 | Ejecutar prueba de carga, escalado, falla, backup/restore y rollback P-04 a P-07. |
| 30/11 | Completar secciones tecnicas del informe S16 P-08. |
| 01/12 | Auditoria final de repo y evidencias P-10. |
| 02/12 | Grabar y editar video P-09. |
| 03/12 | Revision final, generacion de PDF, URL del video y entrega. |

## 7. Riesgos principales

| Riesgo | Impacto | Mitigacion |
|---|---|---|
| La imagen osTicket requiere variables exactas y una version fijada | Retraso en RF-09 | Acotar demo a un ticket extremo a extremo y registrar limitaciones. |
| Entorno Docker no disponible en alguna maquina | Bloquea pruebas | Reproducir en la maquina del equipo, capturar bloqueos y dividir evidencias. |
| Datos personales en logs o capturas | Riesgo de seguridad | Filtrar logs, usar datos de prueba y ocultar credenciales. |
| Resultados insuficientes de carga | Seccion de escalabilidad debil | Documentar simulacion y limitacion; no inventar resultados. |
| Documentos con estados contradictorios | Penalizacion en trazabilidad | Ejecutar P-01 antes de redactar el informe. |
| Video sin evidencia real | Incumplimiento del entregable | Iniciar grabacion con demo, metricas y recuperacion ya listas. |

## 8. Checklist final de cierre

- [x] P-01 documentacion reconciliada (26/11/2026).
- [ ] P-02 ticket RF-09 completo.
- [ ] P-03 observabilidad con dashboard, logs y alerta.
- [x] P-04 prueba de carga y variantes de instancias/recursos.
- [x] P-05 falla controlada y recuperacion.
- [x] P-06 backup y restore.
- [ ] P-07 rollback documentado.
- [x] P-11 Kubernetes en Kind desplegado y verificado (01/12/2026).
- [ ] P-08 informe completo y PDF.
- [ ] P-09 video 8-12 minutos.
- [ ] P-10 tag final y version congelada.
- [ ] Sin secretos ni credenciales en repo, imagenes, capturas, logs o video.
- [ ] Estados transparentes: Implementado, Parcial o Simulado.
