# Nodo 06: ¿Tiene conversación?

- **ID en n8n**: `4e8caba2-dffe-4f0a-8a1f-dc440d395624`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Tiene conversación?
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo.

- **Descripción**:
  Decide si se le puede avisar al paciente por WhatsApp (tiene `conversation_id` guardado) o hay que avisar por Telegram a la clínica (caso borde sin `conversation_id`).

- **Rol en el sistema**:
  El `conversation_id` lo guarda "Detectar turnos afectados" (nota 07, `Guardar conversation_id en renegociación`) de forma no-bloqueante — puede faltar si ese `UPDATE` falló, o si la fila es vieja (creada antes de que existiera esa columna). Este `If` es la red de contención para ese caso.

- **Credenciales**: N/A.

- **Entradas**: la salida de `Call 'Cancelar turno'` (no se usa su contenido); lee `conversation_id` de `Renegociaciones a vencer`.

- **Parámetros técnicos**:
  - Condición única, combinator `AND`.
  - Left value: `={{ Number($('Renegociaciones a vencer').item.json.conversation_id) }}`
  - Operador: `number` / `notEmpty` (`singleValue: true`).
  - `caseSensitive: true`, `typeValidation: strict`.

- **Expresiones clave**:
  - `Number($('Renegociaciones a vencer').item.json.conversation_id)` → castea el `conversation_id` (columna `bigint`, llega como string desde Postgres) a número antes de evaluarlo.

- **Comportamiento**:
  | Rama / output | Condición | Nodo destino |
  |---|---|---|
  | true | `Number(conversation_id)` no vacío | `Preparar mensaje de cierre` |
  | false | `Number(conversation_id)` vacío | `Avisar gap por telegram` |

- **Salidas**: el mismo ítem, sin modificar, por la rama que corresponda.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Cancelar turno'`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `conversation_id` presente | `Preparar mensaje de cierre` |
    | false | `conversation_id` ausente | `Avisar gap por telegram` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug 2 de `retest-renegociacion-pendientes.md` (sección 2), riesgo sin cerrar del todo**: la configuración original (`boolean` / `is not empty` sobre el `conversation_id` string crudo) tiraba `Wrong type: '7' is a string but was expecting a boolean`. Dueño aplicó el fix que se ve arriba (`Number(...)` + operador `number`/`notEmpty`) — confirmado en n8n. Pero ese mismo documento señala un riesgo que **no llegó a probarse formalmente**: si `conversation_id` es `NULL`, `Number(null)` da `0`, y `0` evaluado con `notEmpty` de tipo `number` podría dar `true` (en vez de tratarse como "vacío") — mandaría el ítem a la rama `true` (`Avisar al paciente`, un POST a la conversación `0` que fallaría) en vez de a `Avisar gap por telegram`. El caso de prueba que lo confirmaría (V8 del retest, `retest-renegociacion-pendientes.md` sección 7, bloque 3.5) no está registrado como corrido. `nodos/5-Renegociación/Renegociación de turno/` no tiene forma de saber si esto se ejecutó desde la última vez — se deja como "A confirmar con Dueño" en el node-list.
  - Contradicción de fuentes: la nota vieja del `node-list-Renegociación de turno.md` (heredada, ver Discrepancias del node-list-sistema) decía "Bug 2 corregido por Dueño el 2026-09-10 (rama del aviso al paciente confirmada funcionando)" — eso confirma que la rama `true` (con conversación) funciona, pero no confirma el caso `NULL` que motiva el riesgo de arriba.

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado con operador `boolean`/`is not empty` (bug 2 latente).
  - 2026-09-08/09 (Dueño, `retest-renegociacion-pendientes.md` bug 2): cambiado a `Number(...)` + operador `number`/`notEmpty` — parcialmente corregido, caso `NULL` sin confirmar.
  - 2026-09-24: primera documentación (L7).
