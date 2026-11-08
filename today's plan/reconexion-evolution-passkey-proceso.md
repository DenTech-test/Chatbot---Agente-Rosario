# Proceso de investigación — 08/11/2026

### El bloqueo es de WhatsApp, no de Evolution ni de la instalación
Fuente: `docker ps` del VPS (imagen `evoapicloud/evolution-api:v2.3.7`); API de Docker Hub (`latest` = 06/05/2026 = 2.4.0-rc1, `homolog` 14/07/2026) y releases de GitHub (2.3.7 del 05/12/2025 es la última estable; 2.4.0 solo rc); issues de `evolution-foundation/evolution-api` #2618 (passkey, abierto 30/06/2026, sin respuesta de los mantenedores), #2696 (pairing, 17/08/2026) y PR #2727 (abierto, 21/09/2026) y #2759 (backport, abierto, 27/10/2026); `develop` sin commits desde el 14/07/2026. Otros proyectos con el mismo bloqueo: Baileys #2672, wa-js #3621, OpenWA #560, ZeroClaw #8627.

### Método propuesto: vincular en WhatsApp Web e importar esa sesión a Evolution
Fuente: comentarios del issue #2618 (samucashow15, 6-7/07/2026). Repos `samucashow15/arqsevo` y `marcoscarraro/whatsapp-session-extractor`, clonados el 08/11/2026 en una carpeta temporal y leídos completos, sin ejecutar nada. Extensión v1.3: permisos `activeTab`, `scripting`, `downloads`, `clipboardWrite`; sin `fetch`, `XMLHttpRequest`, `sendBeacon`, `WebSocket` ni `eval`; sin scripts remotos; lee `localStorage` e `IndexedDB` de web.whatsapp.com y descarga un JSON. Script: lee `wa-session.json`, consulta `"Instance"` y `"Session"` en Postgres, guarda `creds_backup.json`, escribe `creds` nuevas y llama a `GET /instance/connect/<instancia>`. Los datos de ejemplo del script (clave global, contraseña) son del autor. Aviso: el comentario original del hilo publicó esa clave y esa contraseña.

### Solo con el número de pruebas; herramientas desde copias fijadas
Fuente: hashes leídos con `git rev-parse HEAD` en las copias clonadas (los dos de arriba). Referencia a paquetes falsos en npm: The Hacker News, 12/2025.

### El script corre dentro del VPS, nunca abriendo el puerto de la base
Fuente: `today's plan/defensa-de-seguridad.md` (firewall de Hostinger: 22/80/443 abiertos, 5432 cerrado, probado el 22/10). La base de Evolution es el servicio `n8n_evolution-api-db` (postgres:17), visible en el `docker ps` del 08/11.
