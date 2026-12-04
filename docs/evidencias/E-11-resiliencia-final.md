# E-11 - Resiliencia, recuperacion y RTO/RPO

**Que demuestra:** deteccion, contencion y recuperacion ante falla del backend, respaldo y restauracion, y persistencia tras reinicio de DB.

**Estado actual:** verificada en Docker con reinicio de backend/db, backup/restore y persistencia. Resultado final OK.

## Procedimiento

1. Ejecutar la prueba controlada en PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\prueba-resiliencia.ps1 -BaseUrl http://localhost:8080 -EnvFile .env
```

2. Confirmar que el archivo generado `docs/evidencias/E-11-resiliencia-*.log` contiene:
- reinicio del backend,
- deteccion por healthcheck,
- backup y restore de la base de datos,
- conteo de registros despues del restore,
- persistencia tras reinicio de DB.

3. Registrar el RTO observado y definir el RPO del escenario local.

**Criterio de cierre:** el script termina con `RESULTADO FINAL: todas las comprobaciones pasaron` y los conteos de restore/persistencia coinciden.


## Resultados registrados

| Prueba | Resultado |
|---|---|
| Reinicio backend/db | Ambos regresan a estado healthy. |
| Backup y restore de tabla de prueba | 1 registro restaurado correctamente. |
| Persistencia tras reinicio de db | `applicants` mantiene 8 registros antes y despues. |
| Backup conservado | `evidencias/backups/backup-20261128-205146.sql`. |
| RTO observado | Hasta 180 segundos en esta corrida. |
| RPO local | 0 minutos tras restore inmediato. |

Log completo: `E-11-resiliencia-20261128-205146.log`.
