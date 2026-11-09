# Revisión con Opus — 09/11/2026

### Dos bloqueos encimados
Fuente: Baileys #2737 (`companion_reg_refresh` desde 28/07, reproducido en whatsmeow; cerrado por inactividad el 04/11, no arreglado) y PR #2765 (abierto al 03/11); Evolution PR #2727 y #2759 (abiertos). Baileys #2886 (06/11): la llave se sigue pidiendo, así que los reportes de agosto de "dejó de pedirse" no alcanzan. `package.json` de Evolution en la etiqueta 2.3.7: `baileys 7.0.0-rc.9`.

### Reportes de éxito de la importación
Comentarios del issue #2618 de Evolution, leído entero por `gh`: diegofelipeee (v2.3.7, Postgres y MySQL, cuenta normal y Business), ArturGPJ, lusqua, dmscorp, HouseOfSharks, samucashow15. La plantilla del procedimiento es de kennedysmartins. samucashow15 también reporta que después de importar deja de funcionar la sesión del navegador.

### Código de Evolution que define el orden
Etiqueta 2.3.7: `instance.controller.ts:322` (en `connecting`, `connect` devuelve el QR y no relee), `whatsapp.baileys.service.ts:556` (Redis con `SAVE_INSTANCES` tiene prioridad sobre Prisma), `use-multi-file-auth-state-prisma.ts` (doble stringify de `creds`; las demás claves van a Redis o archivo), `monitor.service.ts:296` (al arrancar conecta solo `open` o `connecting`).

### Script y extensión
`import_evolution_session.js` en el commit fijado, releído completo: coincide con la descripción del 08/11. Pide `@whiskeysockets/baileys` sin versión, por eso se adapta a `baileys` de la imagen. `pg` está en las dependencias de Evolution; `tweetnacl` no figura directo: la verificación X25519 se resuelve con lo que haya en la imagen o con `node:crypto`. `popup.js` de la extensión: formatos `baileys` y `ticketz`; el script espera `noiseCandidates`, que es el crudo del formato `baileys`.

### Alternativas
Baileys PR #2689 cerrado sin merge (20/08); webschnecke en Baileys #2672 (06/11) usa código propio. whatsmeow PR #1186, soporte de passkey (mergeado 01/07); `evolution-go` v0.7.2 (03/07) trae `passkey-helper` y `pkg/passkey`, sin archivos ni mención de Chatwoot en el árbol y README de `main`; issues abiertos #107, #148, #173. `gowaplatform/whatskey` empaqueta `import_evolution_session.js` en un `server.js`, 1 estrella. La inferencia sobre las claves descartables del primer mensaje es mía, a confirmar en la prueba.

# Proceso de investigación — 08/11/2026

### El bloqueo es de WhatsApp, no de Evolution ni de la instalación
Fuente: `docker ps` del VPS (imagen `evoapicloud/evolution-api:v2.3.7`); API de Docker Hub (`latest` = 06/05/2026 = 2.4.0-rc1, `homolog` 14/07/2026) y releases de GitHub (2.3.7 del 05/12/2025 es la última estable; 2.4.0 solo rc); issues de `evolution-foundation/evolution-api` #2618 (passkey, abierto 30/06/2026, sin respuesta de los mantenedores), #2696 (pairing, 17/08/2026) y PR #2727 (abierto, 21/09/2026) y #2759 (backport, abierto, 27/10/2026); `develop` sin commits desde el 14/07/2026. Otros proyectos con el mismo bloqueo: Baileys #2672, wa-js #3621, OpenWA #560, ZeroClaw #8627.

### Método propuesto: vincular en WhatsApp Web e importar esa sesión a Evolution
Fuente: comentarios del issue #2618 (samucashow15, 6-7/07/2026). Repos `samucashow15/arqsevo` y `marcoscarraro/whatsapp-session-extractor`, clonados el 08/11/2026 en una carpeta temporal y leídos completos, sin ejecutar nada. Extensión v1.3: permisos `activeTab`, `scripting`, `downloads`, `clipboardWrite`; sin `fetch`, `XMLHttpRequest`, `sendBeacon`, `WebSocket` ni `eval`; sin scripts remotos; lee `localStorage` e `IndexedDB` de web.whatsapp.com y descarga un JSON. Script: lee `wa-session.json`, consulta `"Instance"` y `"Session"` en Postgres, guarda `creds_backup.json`, escribe `creds` nuevas y llama a `GET /instance/connect/<instancia>`. Los datos de ejemplo del script (clave global, contraseña) son del autor. Aviso: el comentario original del hilo publicó esa clave y esa contraseña.

### Solo con el número de pruebas; herramientas desde copias fijadas
Fuente: hashes leídos con `git rev-parse HEAD` en las copias clonadas (los dos de arriba). Referencia a paquetes falsos en npm: The Hacker News, 12/2025.

### El script corre dentro del VPS, nunca abriendo el puerto de la base
Fuente: `today's plan/defensa-de-seguridad.md` (firewall de Hostinger: 22/80/443 abiertos, 5432 cerrado, probado el 22/10). La base de Evolution es el servicio `n8n_evolution-api-db` (postgres:17), visible en el `docker ps` del 08/11.
