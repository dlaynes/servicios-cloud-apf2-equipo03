# osTicket en `restovuds/osticket`

La imagen `restovuds/osticket:1.18.4-php8.4.27` ejecuta la edicion
Community de osTicket y instala la aplicacion automaticamente desde
variables de entorno.

Rutas principales:

| Ruta | Uso |
|---|---|
| `http://localhost:8081/open.php` | Creacion publica de tickets. |
| `http://localhost:8081/scp/login.php` | Panel del personal/administrador. |

## Variables principales

| Variable | Uso |
|---|---|
| `OSTICKET_PORT` | Puerto publicado en el host (8081 por defecto). |
| `OSTICKET_IMAGE_TAG` | Etiqueta concreta de la imagen, para reproducibilidad. |
| `OSTICKET_APP_URL` | URL publica usada por osTicket, con `/` final. |
| `OSTICKET_DB_PASSWORD` | Contrasena del usuario exclusivo de la base de datos `osticket`. |
| `OSTICKET_DB_ROOT_PASSWORD` | Contrasena root de la base de datos dedicada. |
| `OSTICKET_INSTALL_SECRET` | Sal de instalacion; generela una vez y no la cambie. |
| `OSTICKET_INSTALL_EMAIL` | Correo de la mesa de ayuda; debe ser distinto al administrador. |
| `OSTICKET_ADMIN_EMAIL` | Correo del administrador inicial. |
| `OSTICKET_ADMIN_USER` | Usuario del administrador; `admin` esta reservado por la imagen. |
| `OSTICKET_ADMIN_PASS` | Contrasena del administrador inicial. |
| `OSTICKET_TIMEZONE` | Zona horaria de la mesa de ayuda. |

## Operacion local

```bash
docker compose -f docker/compose-helpdesk.yaml --env-file .env config --quiet
docker compose -f docker/compose-helpdesk.yaml --env-file .env up -d
docker compose -f docker/compose-helpdesk.yaml --env-file .env ps
bash scripts/verificar-rf09.sh http://localhost:8081
```

La instalacion automatica ejecuta el esquema solo sobre la base de datos
inicial vacia. El contenido de tickets queda persistido en
`apf2_osticket_db_data`; los logs del contenedor se dirigen a
`apf2_osticket_data`.

## Correo

Los valores vacios de `SMTP_HOST`, `SMTP_USER` y `SMTP_PASS` dejan osTicket
sin envio SMTP externo. Esto permite la demo local sin cuenta transaccional.
En produccion configure:

```text
SMTP_TLS=1
SMTP_HOST=<servidor-smtp>
SMTP_PORT=587
SMTP_USER=<usuario-smtp>
SMTP_PASS=<contrasena-smtp>
SMTP_FROM=<remitente-de-la-mesa-de-ayuda>
```

## Login del administrador

Los valores usados por `ostadmin` provienen de `OSTICKET_ADMIN_USER` y
`OSTICKET_ADMIN_PASS`, no de las variables `ENAO_*` del backend. Usa:

```text
http://localhost:8081/scp/login.php
```

Si el login falla aunque las credenciales parezcan correctas, revisa la tabla
de staff. Esto ayuda a confirmar si el admin existe y sigue activo:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\consultar-osticket-staff.ps1 -Username ostadmin
```

Si usas el comando directo, envia el SQL por stdin y usa `exec -i -T`:

```powershell
"SELECT username,email,isactive,LEFT(passwd,24) FROM ost_staff WHERE username='ostadmin';" |
  docker compose -f docker/compose-helpdesk.yaml --env-file .env exec -i -T helpdesk-db sh -lc 'mysql -u root -p"$MYSQL_ROOT_PASSWORD" osticket'
```


Si la fila existe pero el login sigue fallando, la causa mas comun es que
el volumen conserva el hash de una instalacion o prueba anterior o de una
contrasena con un `\r` final. Verifica la contrasena que llego al hash:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\verificar-osticket-admin.ps1
```

El script imprime `MATCH` si la contrasena actual de `.env` corresponde al
hash guardado, y `MISMATCH` si no coincide.

Para mantener el esquema y los tickets, puedes restablecer el hash del staff con:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\restablecer-osticket-admin.ps1
```

El script usa el valor actual de `OSTICKET_ADMIN_PASS` y no lo imprime.
Solo cambia el hash e `isactive` en `ost_staff`.

Si prefieres limpiar el volumen en un entorno de prueba:

```bash
docker compose -f docker/compose-helpdesk.yaml --env-file .env down -v
docker compose -f docker/compose-helpdesk.yaml --env-file .env up -d
```

Si quieres revalidar el login sin cambiar la base, intenta con el valor
exacto de `OSTICKET_ADMIN_PASS` desde `.env` y el nombre exacto de
`OSTICKET_ADMIN_USER`.

## Persistencia

- `apf2_osticket_db_data`: esquema y tickets.
- `apf2_osticket_data`: logs del contenedor.
- `docker/osticket/uploads.ini`: limites de adjuntos.

Para conservar los tickets, use `docker compose ... restart helpdesk-db`; no
elimine el volumen con `down -v`.

## Referencia

- Proyecto osTicket Community: <https://osticket.com/>
- Imagen usada: <https://hub.docker.com/r/restovuds/osticket>
- Licencia de osTicket Community: GPL-2.0

