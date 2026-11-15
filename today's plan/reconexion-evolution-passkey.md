> **Tamaño:** M · **Construye:** Claude con Dueño (es infraestructura, no n8n; Codex no entra) · **Etapa actual:** 4. Probar (inicio 16:11 UTC del 09/11. ✅ casos 1, 2, 3, 4, 5 y 6, con la Ronda 1 publicada; ejecuciones de stock 20503-20507; registros del dentista de prueba y Dueño restaurados. Caso 8 ✅ 15/11 (sin avisos de WhatsApp en más de 48 h, según Dueño; n8n sin errores de WhatsApp; mensaje de prueba contestado). `Switch1` documentado 15/11 (Codex, revisado). Faltan, de Dueño: borrar el perfil de Chrome, guardar el token en Bitwarden y `ssh-add -D`; con eso se archiva el plan)
> - [x] 1 Planificar (OK Dueño 09/11)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** ninguno. Toca el servicio `n8n_evolution-api` de Easypanel (imagen `evoapicloud/evolution-api:v2.3.7`) y su base `n8n_evolution-api-db` (postgres:17).

# Reconectar Evolution API con WhatsApp (bloqueo de passkey)

## Contexto
La sesión de WhatsApp de Evolution se cayó (07-08/11/2026) y no se puede volver a
vincular: se escanea el QR, WhatsApp pide la llave de acceso ("continuá en tu otro
dispositivo… es posible que tengas que escanear otro código QR para usar tu llave de
acceso") y Evolution queda en `connecting` para siempre. Sin esa conexión no hay
mensajes reales por WhatsApp, y quedan frenadas las pruebas de envío y recepción de
texto y audio y el paso 7 de la tanda 4 de stock.

Dueño quiere seguir con su propia instancia de Evolution hasta que el sistema esté
probado entero, y recién ahí cambiar al integrador oficial (decisión 2 de
`pase-a-produccion.md`, que sigue en pie). Este plan solo busca volver a conectar
Evolution mientras tanto. Las pruebas que no necesitan WhatsApp siguen por
`scripts/probar.py` (Chatwoot).

**Estado al 09/11/2026:**
- Servidor sano: `evoapicloud/evolution-api:v2.3.7` (oficial, última estable), n8n 2.37.10, Chatwoot, Redis, Postgres, Easypanel y Traefik arriba.
- Se borró la instancia vieja y se creó `PruebasDenTech` (canal Baileys, sin número). Quedó en `connecting`.
- Al borrar la instancia se perdió su configuración de Chatwoot. n8n no llama a Evolution directamente (la documentación de `nodos/` no la nombra): todo pasa por Chatwoot.

## Alcance
**Incluido:**
- Dejar la instancia `PruebasDenTech` en estado `open` con el número de pruebas de Dueño, que envíe y reciba texto y audio y los pase a Chatwoot.

**Explícitamente fuera de esta etapa:**
- El integrador oficial (Twilio / 360dialog): queda para el final, a pedido de Dueño.
- El número de la clínica real: nada de esto se prueba con él.
- Cualquier cambio en workflows de n8n o en prompts.

## Decisiones (con el porqué)

### 1. Hay dos bloqueos encimados, y la importación esquiva los dos
Desde fines de junio de 2026 WhatsApp pide la llave de acceso a parte de las cuentas.
Desde el 28/07 además agregó un paso nuevo al vincular dispositivos, que la versión
de Baileys de Evolution 2.3.7 descarta: ninguna vinculación por QR termina, con
llave o sin ella.

**Por qué importa**: cambiar de número no alcanza, porque un número sin llave
tampoco se vincula con la imagen actual. Tampoco alcanza el parche #2759, porque
resuelve el paso nuevo pero no la llave. Una sesión importada ya está vinculada, así
que no pasa por ninguno de los dos.

### 2. Método: vincular en Chrome e importar esa sesión a Evolution
Un navegador real sí completa la llave. La sesión se extrae con la extensión
`whatsapp-session-extractor` y se carga en la tabla `Session` de la base de Evolution.
Hay al menos seis personas que reportan que les funcionó, una de ellas en v2.3.7 con
Postgres.

**Por qué**: es el único camino con varios éxitos reportados en nuestra misma versión,
y no obliga a cambiar de programa ni a volver a armar la integración con Chatwoot.

### 3. Solo con el número de pruebas; las herramientas se usan desde copias fijadas
Las dos herramientas son de terceros y se revisaron completas (08/11; el script y el
formato de salida de la extensión, otra vez el 09/11). Se usan únicamente estos commits:
`arqsevo` `c3152024fd3aa5e14509d14f2540253fc61e4278` (07/07/2026) y
`whatsapp-session-extractor` `b2752d85bf4374e88a76aa81605a7609e3b89305` (02/07/2026).
La extensión se carga "sin empaquetar" desde una carpeta propia, no desde ninguna tienda.

**Por qué**: el JSON de sesión equivale a la llave de la cuenta, y un cambio posterior
en esos repos no pasó por la revisión. Un número de pruebas limita el daño si WhatsApp
detecta el cliente o si el archivo se filtra.

### 4. La importación corre dentro del servidor, sin instalar nada
El script se adapta para usar la copia de Baileys que ya trae la imagen de Evolution
y el SQL se aplica desde adentro del contenedor de la base. No se instala ningún
paquete de npm y el puerto 5432 sigue cerrado.

**Por qué**: evita los paquetes falsos de WhatsApp en npm y garantiza que el formato
sea el mismo que después va a leer Evolution (Baileys 7.0.0-rc.9). Abrir la base a
internet desharía `defensa-de-seguridad.md`.

### 5. Evolution se apaga antes de escribir y se prende después
La sesión se escribe con el servicio detenido. No se usa el último paso del script
original, la llamada a `/instance/connect`.

**Por qué**: con la instancia en `connecting`, esa llamada devuelve el QR y no relee
la base, y el proceso en marcha puede pisar lo escrito con las claves que tiene en
memoria. Al arrancar, Evolution conecta solo las instancias en `open` o `connecting`
leyendo la base. Si la instancia estuviera en `close`, ahí sí se llama a `connect`.

### 6. Se reusa la instancia `PruebasDenTech`
No se borra ni se pide otro QR, si el chequeo confirma que ya tiene su fila en
`Session`.

**Por qué**: la fila ya sirve de molde y cada QR extra suma riesgo de restricción.

### 7. Después de extraer, nunca "Cerrar sesión" en ese Chrome
Evolution pasa a ser ese mismo dispositivo vinculado: comparten identidad. Se usa un
perfil de Chrome solo para esto, se cierra apenas se extrae y se borra al final, sin
tocar "Cerrar sesión". En el celular, esa entrada de "Dispositivos vinculados" tampoco
se cierra mientras se use Evolution.

**Por qué**: cerrar sesión desvincula el dispositivo y mata también la conexión de
Evolution. Dos clientes abiertos con la misma identidad se expulsan entre sí.

## Próximos pasos
1. **OK de Dueño** a este plan.
2. **Chequeo sin cambios en el servidor.** Confirmar: `CACHE_REDIS_SAVE_INSTANCES` no es `true` (si lo es, la sesión vive en Redis y la tabla `Session` se ignora: frenar y ajustar el método); `PROVIDER_ENABLED` no es `true`; la fila de `PruebasDenTech` en `Session` existe (solo si existe y su largo, sin mostrar el contenido); estado de la instancia; nombre real de contenedores. Sin imprimir ninguna otra variable.
3. **En el celular:** tener creada la llave de acceso del número de pruebas y mirar "Dispositivos vinculados": sacar solo sesiones viejas de Evolution, si hay.
4. **Guardar las herramientas auditadas** en una carpeta estable fuera del repo, en los commits de la decisión 3, y comprobar el hash.
5. **Vincular en web.whatsapp.com** desde un perfil nuevo de Chrome, con el Bluetooth de la laptop prendido. Si solo ofrece llave USB, iniciar en ese perfil la sesión de la cuenta de Google del celular. Esperar a que terminen de cargar los chats.
6. **Extraer** con la extensión, con formato `Baileys` y el botón de descarga (no "Copiar JSON"). El archivo queda fuera del repo y de la nube, no se pega en el chat. Cerrar ese perfil de Chrome sin cerrar sesión (decisión 7).
7. **Cargar la integración con Chatwoot** en la instancia: URL, cuenta, token e inbox `PruebasDenTech`, con creación automática de inbox apagada para no duplicarlo. Comprobar en Chatwoot que el webhook de ese inbox apunte a `/chatwoot/webhook/PruebasDenTech`: si la instancia vieja tenía otro nombre, las respuestas del bot no saldrían por WhatsApp.
8. **Con el OK de Dueño, otra vez:** copiar el JSON y el script adaptado al servidor con permisos solo para root. Armar el SQL con la imagen de Evolution, guardar `creds_backup.json`, detener Evolution, aplicar el SQL y volver a prenderlo.
9. **Verificar** `open` y el número correcto en la instancia. Si vuelve a ofrecer QR, **no reintentar**: restaurar el respaldo, anotar el error y pasar a "Si la importación falla".
10. **Borrar el JSON, el SQL, el respaldo y el script** del servidor y la laptop; borrar el perfil de Chrome; guardar el token de la instancia en Bitwarden.
11. Correr los casos de abajo. Si todo da ✅, cerrar el paso 7 de la tanda 4 de stock (`Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`).

## Si la importación falla
| Orden | Camino | Qué implica |
|---|---|---|
| 1 | EvoGo con su ayudante de llave de acceso | Soporte real de la llave, y crea un dispositivo nuevo sin copiar sesión. No trae integración con Chatwoot: habría que armar ese puente, y tiene reportes abiertos de ceremonias trabadas. Es un cambio de programa, necesita plan propio |
| 2 | Línea de prueba del integrador | Contradice "integrador al final"; solo con decisión de Dueño |

## Alternativas descartadas (09/11)
| Alternativa | Por qué no |
|---|---|
| Otro número sin llave | Con la imagen actual tampoco se vincula (decisión 1). Necesitaría además un build propio con el parche #2759 |
| Parche #2727 / #2759 | No resuelve la llave, y sigue sin aprobarse |
| Puente de passkey sobre Baileys | El PR #2689 se cerró sin aceptarse (20/08). Quien lo logró (06/11) usa código propio no publicado |
| `whatskey` | Es el mismo script dentro de una app web de terceros, con 1 estrella: suma superficie sin sumar capacidad |
| Esperar | Sin fecha: el arreglo de Baileys para el paso nuevo sigue abierto y el último reporte de la llave es del 06/11 |

## Verificación
| # | Qué se prueba | Resultado esperado |
|---|---|---|
| 1 | Estado de la instancia en Evolution | `open` y se mantiene tras 10 minutos y tras reiniciar el servicio |
| 2 | Mensaje de texto desde otro WhatsApp al número de pruebas | Llega a Chatwoot y el bot responde por WhatsApp |
| 3 | Audio enviado al bot | Llega, se transcribe y el bot responde |
| 4 | Paciente manda texto con acentos y emojis | Llega entero a Chatwoot, sin duplicados |
| 5 | Dentista de prueba: `cuántos guantes hay?` | Responde el Stock (cierra el paso 7 de la tanda 4); se revisa con `/revisa` |
| 6 | Reinicio del contenedor de Evolution | Sigue conectado sin pedir QR |
| 7 | Inbox de Chatwoot | Sigue habiendo un solo `PruebasDenTech` |
| 8 | Límite de riesgo | Sin avisos de WhatsApp de cuenta restringida durante 48 h |

Puede que el primer mensaje de cada contacto no se descifre y haya que mandarlo otra
vez: la sesión importada no trae las claves descartables del navegador. Si pasa más
de una vez con el mismo contacto, cuenta como falla.

Mientras no esté ✅ el caso 2, el resto de las pruebas del sistema sigue por `scripts/probar.py`.

## Ronda 1 — el audio llega pero el bot no responde (S, 09/11)
- **Causa:** ejecución 20496 de `Recepción anterior` (`v0AU0ExcDt4flZK9`): `Switch1` salió sin ninguna rama. El adjunto llegó como `audio/ogg` y la regla "Audio" exigía `audio/opus` exacto. El último audio bueno es del 06/10; Chatwoot se actualizó el 22/10. La importación de la sesión no interviene.
- **Encargo:** `Switch1`, regla 2: `attachment_content_type` **empieza con** `audio/`. Sin cambiar conexiones. Respaldo `v0AU0ExcDt4flZK9-2026-11-09-1311.json`.
- **Casos a repetir:** verificación 3 (audio), y un texto normal para confirmar que no se rompió.

## Riesgos
- La importación puede no funcionar en esta cuenta: hay varios éxitos, todos de julio; desde entonces WhatsApp ya cambió otra parte de la vinculación.
- El JSON de sesión da acceso a la cuenta; si se filtra, se cierra esa sesión desde el celular.
- WhatsApp puede detectar el cliente: por eso solo el número de pruebas.
- Si en el futuro se necesita WhatsApp Web en ese número, se vincula como dispositivo nuevo y vuelve a pedir la llave.
- Reintentar muchas veces el QR puede dar una restricción de la cuenta (hay un reporte de 24 h).
- Si la sesión se cae después, hay que repetir desde el paso 5: es un parche hasta el integrador.

## Cierre (etapa 7)
Si el método funciona: anotar en `pase-a-produccion.md` (decisión 2) que Evolution se
sostuvo con sesión importada, y sumar a `REFERENCES.md` el procedimiento si se va a
repetir. Si no funciona: registrar qué falló y seguir por "Si la importación falla".
