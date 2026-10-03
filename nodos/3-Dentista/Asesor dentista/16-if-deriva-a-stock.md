# Nodo 16: If: ¿deriva a stock?

- **ID en n8n**: `60e9ad4b-4f4c-403e-ab38-ef0de2c0cc66`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿deriva a stock?
- **Grupo funcional**: Enrutamiento hacia el asistente de Stock (pipeline 7, "Derivar a Stock")
- **Estado**: Productivo

- **Descripción**:
  Decide si la respuesta que acaba de generar el `AI Agent` es el sentinel
  `DERIVAR_STOCK` — en ese caso, el mensaje del dentista se reenvía al
  sub-workflow "Stock" en vez de contestarle directo.

- **Rol en el sistema**:
  Es la bisagra entre "Asesor dentista" y "Stock" (mismo mecanismo que ya
  usa el sentinel `NO_RESPONDER` del pipeline 10, pero acá dispara una
  llamada a otro workflow en vez de cortar la respuesta). Sin este nodo, el
  texto literal `DERIVAR_STOCK` le llegaría al dentista tal cual, en vez de
  disparar la consulta a Stock.

- **Credenciales**: N/A.

- **Entradas**: `{ output: string, ... }` — salida del `AI Agent`.

- **Parámetros técnicos**:
  - Condición: `{{ $json.output }}` `equals` `DERIVAR_STOCK` (string,
    `caseSensitive: true`, `typeValidation: strict`).

- **Expresiones clave**:
  - `{{ $json.output }}` → texto generado por el `AI Agent` en este turno.

- **Comportamiento**: Si el `AI Agent` respondió exactamente `DERIVAR_STOCK`
  (pipeline 7, paso 2), toma la rama `true`; en cualquier otro caso (texto
  normal o `NO_RESPONDER`), toma la rama `false`.

- **Salidas**: mismo ítem que recibió, sin transformarlo.

- **Conexiones**:
  - Nodo(s) anterior(es): `AI Agent`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `$json.output == 'DERIVAR_STOCK'` | `If: ¿Ya pasó por stock?` |
    | Output 1 (false) | cualquier otro texto (incluido `NO_RESPONDER`) | `No Operation, do nothing` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug real encontrado y corregido (fecha exacta no registrada en el
    repo, según `today's plan/control-de-stock.md` paso 16)**: en la primera
    versión de este nodo, solo la salida `true` estaba cableada (a `Call
    'Stock'`) — la rama `false` (la mayoría de los turnos, cualquier
    pipeline que no derive a Stock) no tenía nodo terminal, y el workflow
    tiraba "The workflow did not return a response" para toda respuesta
    normal. Corregido agregando `No Operation, do nothing` en la rama
    `false` — mismo patrón estándar del proyecto para "sub-workflow sin
    respuesta" (`alwaysOutputData` + nodo explícito), aunque acá el fix fue
    agregar un nodo terminal en vez de `alwaysOutputData`, porque el
    problema no era 0 filas de una query sino una rama sin conectar.

- **Historial de cambios**:
  - 2026-09-16 (`today's plan/control-de-stock.md`, paso 16): nodo creado
    junto con `Call 'Stock'`; bug de la rama `false` sin conectar
    encontrado y corregido en la misma sesión, antes del retest end-to-end.
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T15:05:14.818Z).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-10-01T17:45:56.401Z); la rama `true` ya no va directo a `Call 'Stock'`: pasa antes por `If: ¿Ya pasó por stock?` (escalón 4), que corta si el mensaje ya vino de Stock. Condición sin cambios.
