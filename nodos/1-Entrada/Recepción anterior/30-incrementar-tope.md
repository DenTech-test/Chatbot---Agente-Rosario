# Nodo 30: Incrementar tope

- **ID en n8n**: `d4c850ab-0e95-4d5e-9dfb-dd88569d01fb`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Redis (`n8n-nodes-base.redis`, v1)
- **Nombre visible**: Incrementar tope
- **Grupo funcional**: Tope de 40 respuestas por hora (escalón 2 de `today's plan/reduccion-tokens-openai.md`)
- **Estado**: Productivo desde el 2026-09-29.

- **Descripción**:
  Suma 1 al contador de respuestas de esta conversación en la hora de reloj
  actual.

- **Rol en el sistema**:
  Es el freno de gasto por conversación: si alguien (o un loop con otro bot)
  manda mensajes sin parar, el bot deja de contestar al pasar 40 respuestas
  en la hora. Va después de `Borrar buffer` (así el buffer se vacía igual) y
  cuenta una sola vez por respuesta, porque solo llega acá la ejecución que
  pasó el debounce.

- **Credenciales**:
  - `Redis account` (id `aXg4118Ge2gpTbDW`).

- **Entradas**: el ítem de `Borrar buffer`.

- **Parámetros técnicos**:
  - Operation: `incr`.
  - Key: `={{ $('Guardar en buffer').item.json.conversation_id }}_tope_{{ $now.toFormat('yyyyMMddHH') }}`
  - `expire`: `true`, `ttl`: `3600` (segundos).

- **Expresiones clave**:
  - `$('Guardar en buffer').item.json.conversation_id` → la conversación de
    Chatwoot (mismo patrón que las keys `_humano` y `_buffer`).
  - `$now.toFormat('yyyyMMddHH')` → año, mes, día y hora de reloj, en la
    zona horaria de n8n.

- **Comportamiento**:
  Incrementa la key (si no existe, la crea en 1) y le pone vencimiento de 1
  hora.

- **Salidas**:
  - `{ "<key>": <número> }` — **solo** ese campo: el `incr` no deja pasar el
    ítem que recibe. Por eso después hace falta `Recuperar mensajes`.
  - Va a: `¿Dentro del tope?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Borrar buffer`.
  - Nodo(s) siguiente(s): `¿Dentro del tope?` (main, índice 0).

- **Manejo de errores (configuración)**: N/A (sin `onError`). Si Redis falla,
  se corta el mensaje entero (igual que con los otros nodos Redis del flujo).

- **Notas / gotchas**:
  - **Por qué la hora va en la key:** el nodo vuelve a poner el vencimiento
    en cada incremento. Con una key fija, un dentista que escribe al menos
    una vez por hora nunca la vería vencer y llegaría a 40 a lo largo del
    día. Con la hora en la key, el tope es "40 por hora de reloj" y se
    reinicia solo.
  - El nombre del campo de salida cambia con la conversación y la hora; los
    `If` siguientes lo leen con `Object.values(...)[0]`.

- **Historial de cambios**:
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 2): nodo
    creado por Dueño. Probado con tope 3 (ejec. 9775 y 9779 pasaron igual;
    lo más probable es que el cambio a 3 todavía no hubiera tomado efecto;
    el 6.º mensaje se frenó bien). Publicado con 40.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-09-29T17:47:46.865Z).
