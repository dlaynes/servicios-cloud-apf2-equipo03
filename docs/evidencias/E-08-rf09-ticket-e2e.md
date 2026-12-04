# E-08 - RF-09 Ticket extremo a extremo (osTicket)

**Que demuestra:** que la mesa de ayuda queda accesible en el borde dedicado `http://localhost:8081/open.php` y permite el ciclo completo de ticket.

**Estado actual:** osTicket esta desplegado en Docker y Kind. Rutas: Docker `http://localhost:8081/open.php`; Kind `http://localhost:30081/open.php`. Falta evidencia end-to-end.

## Procedimiento

1. Iniciar la plataforma principal:

```bash
cp config/ejemplos.env .env
docker compose -f docker/compose.yaml --env-file .env build
docker compose -f docker/compose.yaml --env-file .env up -d
```

2. Iniciar la mesa de ayuda y publicarla en el puerto 8081:

```bash
docker compose -f docker/compose-helpdesk.yaml --env-file .env up -d
```

3. Confirmar que la ruta directa responde:

```bash
bash scripts/verificar-rf09.sh http://localhost:8081
```

4. Abrir `http://localhost:8081/open.php`, crear un ticket de prueba y responderlo desde el rol de personal.

5. Reiniciar la base de datos de la mesa de ayuda y verificar que el ticket persiste:

```bash
docker compose -f docker/compose-helpdesk.yaml restart helpdesk-db
curl -fsS -o /dev/null -w `%{http_code}\n` http://localhost:8081/open.php
```

6. Registrar capturas de:
- creacion del ticket desde el portal,
- respuesta desde el rol de personal,
- persistencia despues del reinicio.

**Criterio de cierre:** RF-09 se considera cerrado cuando el ticket creado por el usuario aparece en la vista del personal y la respuesta del personal es visible para el usuario.
