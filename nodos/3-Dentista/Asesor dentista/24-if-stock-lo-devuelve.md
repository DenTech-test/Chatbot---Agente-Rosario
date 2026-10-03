# Nodo 24: If: ¿Stock lo devuelve?

- **ID en n8n**: `0e0a0ee1-2606-4a5f-9c11-a73f15ce95d2`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿Stock lo devuelve?
- **Grupo funcional**: Red de seguridad del clasificador (escalón 4)
- **Estado**: Productivo; probado el 2026-10-01 (prueba 12, ejec. 10006).

- **Descripción**:
  Mira si Stock contestó `DERIVAR_ASESOR` (el mensaje no era de stock y el
  `Clasificador` se equivocó). En ese caso, el mensaje pasa al Asesor.

- **Rol en el sistema**:
  Es la red de seguridad: un mensaje de agenda mandado a Stock por error
  termina igual en el agente que lo sabe resolver.

- **Credenciales**: N/A.

- **Entradas**: `{ output }` — respuesta de `Call 'Stock'2`.

- **Parámetros técnicos**:
  - Condición (string `equals`, `caseSensitive: true`,
    `typeValidation: strict`):
    - Izquierda: `={{ ($json.output || '').trim() }}`
    - Derecha: `DERIVAR_ASESOR`.

- **Expresiones clave**:
  - `($json.output || '').trim()` → la respuesta de Stock sin espacios en
    las puntas; si viniera vacía, compara contra `''`.

- **Comportamiento**: `true` solo si Stock contestó exactamente
  `DERIVAR_ASESOR`.

- **Salidas**: el mismo ítem `{ output }`, sin cambios.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Stock'2`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `output` es `DERIVAR_ASESOR` | `Preparar Asesor` |
    | Output 1 (false) | respuesta normal o `NO_RESPONDER` | `No Operation, do nothing2` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Mismo condicional que `If: ¿Stock lo devuelve?1` (nota 29), pero en el
    otro camino: acá todavía no habló el Asesor, así que se le da el
    mensaje; allá ya habló, y sale el mensaje fijo.

- **Historial de cambios**:
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
