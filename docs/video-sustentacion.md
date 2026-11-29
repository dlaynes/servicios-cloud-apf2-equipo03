# Guion de video - Proyecto Final ASPEFO

| Bloque | Tiempo | Contenido | Responsable |
|---|---|---|---|
| Identificacion | 30-45 s | Presentar a los integrantes y problema | Todos |
| Arquitectura | 1-1.5 min | Diagrama y justificacion | [Nombre] |
| Infraestructura y despliegue | 1.5 min | Docker, red, contenedores, healthchecks | [Nombre] |
| Demostracion funcional | 2 min | RF-01/RF-02/RF-05/RF-06/RF-07 y RF-03/RF-04/RF-08 | [Nombre] |
| Gestion y monitoreo | 1-1.5 min | Logs, metricas, dashboard y alerta | [Nombre] |
| Escalabilidad | 1 min | Comparacion baseline vs. replicas | [Nombre] |
| Resiliencia | 1.5 min | Falla controlada, healthcheck, backup/restore, RTO/RPO | [Nombre] |
| Conclusiones | 30-45 s | Logros y limitaciones | Todos |

## Demostracion sugerida

1. Abrir `http://localhost:8080` y mostrar el portal.
2. Crear un postulante y hacer login.
3. Subir documento, descargar comprobante y ver reportes.
4. Mostrar `/actuator/prometheus`.
5. Abrir Grafana y explicar indicadores.
6. Ejecutar carga/resiliencia con scripts.
7. Mostrar rollback y backup.
