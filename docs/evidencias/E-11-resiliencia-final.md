# E-11 - Resiliencia, recuperacion y RTO/RPO

**Que demuestra:** deteccion, contencion y recuperacion ante falla del backend, respaldo y restauracion, y persistencia tras reinicio de DB.

**Estado actual:** script de resiliencia listo; falta la corrida completa en Docker y el registro de resultados.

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
