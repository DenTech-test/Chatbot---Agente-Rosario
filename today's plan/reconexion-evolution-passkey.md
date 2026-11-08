> **Tamaño:** M · **Construye:** Dueño con la guía de Claude (es infraestructura, no n8n; Codex no entra) · **Etapa actual:** 1. Planificar (esperando revisión de Dueño con Opus)
> - [ ] 1 Planificar (OK Dueño —)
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

**Estado al 08/11/2026:**
- Servidor sano: `evoapicloud/evolution-api:v2.3.7` (oficial, última estable), n8n 2.37.10, Chatwoot, Redis, Postgres, Easypanel y Traefik arriba.
- Se borró la instancia vieja y se creó `PruebasDenTech` (canal Baileys, sin número). Quedó en `connecting`: **hay que limpiarla** (logout o borrarla, y cerrar la sesión de Evolution en "Dispositivos vinculados" del celular) antes de seguir.
- Actualizar no sirve: no hay versión que lo arregle (`latest` es la 2.4.0-rc1, exige licencia y da 503 sin ella; el parche #2727 de emparejamiento está abierto y arregla otro paso).
- Al borrar la instancia se perdió su configuración de Chatwoot. Falta verificar si la integración se cargaba ahí y, si sí, volver a cargarla (URL, ID de cuenta, token, inbox `PruebasDenTech`).

## Alcance
**Incluido:**
- Dejar una instancia de Evolution en estado `open` con el número de pruebas de Dueño, que envíe y reciba texto y audio y los pase a Chatwoot.
- Revisar con Opus el método elegido y las alternativas antes de ejecutarlo.

**Explícitamente fuera de esta etapa:**
- El integrador oficial (Twilio / 360dialog): queda para el final, a pedido de Dueño.
- El número de la clínica real: nada de esto se prueba con él.
- Cualquier cambio en workflows de n8n o en prompts.

## Decisiones (con el porqué)

### 1. El bloqueo es de WhatsApp, no de Evolution ni de la instalación
Desde fines de junio de 2026 WhatsApp pide la passkey para vincular dispositivos
nuevos. Evolution (Baileys) no completa ese paso. No hay versión ni parche oficial
que lo resuelva.

**Por qué**: la imagen ya es la última estable y una instancia nueva con un solo QR
da el mismo resultado, así que cambiar versión o repetir el QR no ayuda y solo suma
riesgo de que WhatsApp restrinja la cuenta.

### 2. Método propuesto: vincular en WhatsApp Web (Chrome) e importar esa sesión a Evolution
Un navegador real sí completa la passkey. La sesión resultante se extrae con la
extensión `whatsapp-session-extractor` y se carga en la tabla `Session` de la base de
Evolution con `import_evolution_session.js` (repo `arqsevo`). Solo una persona reportó
que le funcionó (issue #2618 de Evolution).

**Por qué**: es la única vía con código revisable y cero dependencia de que WhatsApp
cambie. Las otras (puente de passkey, whatskey, EvoGo) son más pesadas o no están
verificadas (ver "Alternativas a evaluar").

### 3. Solo con el número de pruebas; las herramientas se usan desde copias fijadas
Las dos herramientas son de terceros y se revisaron completas el 08/11 (sin envío a
servidores externos). Se usan únicamente los commits revisados:
`arqsevo` `c3152024fd3aa5e14509d14f2540253fc61e4278` (07/07/2026) y
`whatsapp-session-extractor` `b2752d85bf4374e88a76aa81605a7609e3b89305` (02/07/2026).
La extensión se carga "sin empaquetar" desde una carpeta propia, no desde ninguna tienda.

**Por qué**: el JSON de sesión equivale a la llave de la cuenta, y un cambio posterior
en esos repos no pasó por la revisión. Un número de pruebas limita el daño si WhatsApp
detecta el cliente o si el archivo se filtra.

### 4. El script corre dentro del VPS, nunca abriendo el puerto de la base
El puerto 5432 está cerrado por el firewall a propósito.

**Por qué**: abrir la base de Evolution a internet deshace la defensa de seguridad
(`defensa-de-seguridad.md`). Los datos de conexión salen de las variables del servicio
en Easypanel y no se pegan en el chat ni en el repo.

## Próximos pasos
1. **Dueño con Opus:** revisar este plan y buscar alternativas (lista abajo). Anotar acá la decisión y el OK.
2. **Limpiar el estado:** instancia `PruebasDenTech` en `connecting` (logout/borrar) y "Dispositivos vinculados" del celular sin sesiones de Evolution.
3. **Guardar las herramientas auditadas** en una carpeta estable fuera del repo, en los commits de la decisión 3. (Hoy están en la carpeta temporal de la sesión, que se borra.)
4. **Vincular en web.whatsapp.com** desde Chrome con el número de pruebas (la passkey la completa el navegador). Cargar la extensión sin empaquetar, extraer el JSON (`wa-session-*.json`) y dejarlo fuera del repo y de la nube. Tratarlo como una contraseña: no se pega en el chat.
5. **Crear la instancia en Evolution** (Baileys, sin número) y pedir el QR **una vez** para que exista la fila en `Session`. Es el "esqueleto" que el script necesita.
6. **Con el OK de Dueño, otra vez:** copiar el JSON y el script al VPS, instalar `pg`, `tweetnacl`, `@whiskeysockets/baileys` y `axios` (nombres exactos), completar los datos de conexión con los valores del servicio de Easypanel y correrlo. El script guarda `creds_backup.json` antes de escribir.
7. **Verificar** que la instancia pasa a `open`, y volver a vincular WhatsApp Web si quedó cerrada.
8. **Volver a cargar la integración con Chatwoot** de la instancia si hace falta (URL, cuenta, token, inbox `PruebasDenTech`; debe reusar el inbox existente, sin duplicar).
9. **Borrar el JSON y el script del VPS y de la laptop** al terminar; guardar el token de la instancia en Bitwarden.
10. Correr los casos de abajo. Si todo da ✅, cerrar el paso 7 de la tanda 4 de stock (`Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`).

## Alternativas a evaluar con Opus
| Alternativa | Qué es | Lo que se sabe |
|---|---|---|
| Puente de passkey | Baileys con `signPasskeyAssertion` + extensión de Chrome que firma el desafío en una pestaña de web.whatsapp.com | Requiere build propio de Evolution; el PR #2689 de Baileys figura abierto o cerrado según la fuente; hoy ninguna librería lo trae |
| `whatskey` (gowaplatform) | App para conectar cuentas con passkey en Evolution 2.3.7 | Sin explicación ni verificación en el hilo; habría que leer el repo |
| EvoGo 0.7.2 | Otro proyecto de la misma familia (no es Evolution API) | Un usuario conectó sin que le pidiera passkey; no se sabe si fue el programa o un cambio de WhatsApp |
| Otro número de WhatsApp | Una cuenta que WhatsApp todavía no obligue a usar passkey | Algunos reportes (julio-agosto) dicen que dejó de pedirse; no se sabe a quién |
| Esperar | Arreglo de Baileys/Evolution o marcha atrás de WhatsApp | Sin fecha; los issues #2618 y #2696 siguen abiertos |
| Línea de prueba del integrador | Sandbox de Twilio/360dialog solo para probar el flujo | Contradice "integrador al final"; queda como último recurso |

## Verificación
| # | Qué se prueba | Resultado esperado |
|---|---|---|
| 1 | Estado de la instancia en Evolution | `open` y se mantiene tras 10 minutos y tras reiniciar el servicio |
| 2 | Mensaje de texto desde otro WhatsApp al número de pruebas | Llega a Chatwoot y el bot responde por WhatsApp |
| 3 | Audio enviado al bot | Llega, se transcribe y el bot responde |
| 4 | Paciente manda texto con acentos y emojis | Llega entero a Chatwoot, sin duplicados |
| 5 | Dentista de prueba: `cuántos guantes hay?` | Responde el Stock (cierra el paso 7 de la tanda 4); se revisa con `/revisa` |
| 6 | Reinicio del contenedor de Evolution | Sigue conectado sin pedir QR |
| 7 | WhatsApp Web en el navegador | Se vuelve a vincular sin problema y la instancia sigue `open` |
| 8 | Límite de riesgo | Sin avisos de WhatsApp de cuenta restringida durante 48 h |

Mientras no esté ✅ el caso 2, el resto de las pruebas del sistema sigue por `scripts/probar.py`.

## Riesgos
- Un solo reporte de éxito; puede no funcionar en esta versión.
- El JSON de sesión da acceso a la cuenta; si se filtra, se cierra la sesión desde el celular.
- WhatsApp puede detectar el cliente: por eso solo el número de pruebas.
- La sesión de WhatsApp Web y la de Evolution comparten claves; una puede cerrar a la otra.
- Dependencias de npm: usar solo los cuatro nombres exactos (hubo paquetes falsos de WhatsApp en npm).
- Reintentar muchas veces el QR puede dar una restricción de la cuenta (hay un reporte de 24 h).

## Cierre (etapa 7)
Si el método funciona: anotar en `pase-a-produccion.md` (decisión 2) que Evolution se
sostuvo con sesión importada, y sumar a `REFERENCES.md` el procedimiento si se va a
repetir. Si no funciona: registrar qué falló y pasar a la alternativa elegida o a
esperar el integrador.
