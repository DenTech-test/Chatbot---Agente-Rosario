# Nodo 29: If: ¿Stock lo devuelve?1

- **ID en n8n**: `5fb96f3d-73a6-45d0-9584-e809e04b53bb`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿Stock lo devuelve?1
- **Grupo funcional**: Corte de la ida y vuelta entre agentes (escalón 4)
- **Estado**: Productivo desde el 2026-09-29.

- **Descripción**:
  En el camino Asesor → Stock, mira si Stock contestó `DERIVAR_ASESOR`. Como
  el Asesor ya habló, no se le devuelve el mensaje: sale un mensaje fijo.

- **Rol en el sistema**:
  Es el segundo corte del ping-pong, del otro lado que
  `If: ¿Ya pasó por stock?` (nota 27).

- **Credenciales**: N/A.

- **Entradas**: `{ output }` — respuesta de `Call 'Stock'`.

- **Parámetros técnicos**:
  - Condición (string `equals`, `caseSensitive: true`,
    `typeValidation: strict`):
    - Izquierda: `={{ ($json.output || '').trim() }}`
    - Derecha: `DERIVAR_ASESOR`.

- **Expresiones clave**:
  - `($json.output || '').trim()` → la respuesta de Stock sin espacios en
    las puntas.

- **Comportamiento**: `true` solo si Stock contestó exactamente
  `DERIVAR_ASESOR`.

- **Salidas**: el mismo ítem, sin cambios.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Stock'`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `output` es `DERIVAR_ASESOR` | `Mensaje fijo1` |
    | Output 1 (false) | respuesta normal o `NO_RESPONDER` | `No Operation, do nothing1` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Acá cayó el caso 9 de las pruebas del 01/10 (ejec. 9960) y un "si"
    suelto (9918): el Asesor v23 derivaba confirmaciones cortas. Con el
    Asesor v24 (deriva solo lo explícito) esos casos los contesta el Asesor
    (9980, 9985).

- **Historial de cambios**:
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
