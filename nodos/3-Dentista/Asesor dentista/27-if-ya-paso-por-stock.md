# Nodo 27: If: ¿Ya pasó por stock?

- **ID en n8n**: `978456a1-5cc3-4679-9f78-0f37251291b7`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿Ya pasó por stock?
- **Grupo funcional**: Corte de la ida y vuelta entre agentes (escalón 4)
- **Estado**: Productivo desde el 2026-09-29.

- **Descripción**:
  Cuando el Asesor contesta `DERIVAR_STOCK`, mira si el mensaje ya había
  pasado por Stock. Si ya pasó, no lo vuelve a mandar: sale un mensaje fijo.

- **Rol en el sistema**:
  Evita el ping-pong: Stock dice "no es mío" (`DERIVAR_ASESOR`), el Asesor
  dice "no es mío" (`DERIVAR_STOCK`), y así sin fin. Con este corte, un
  mensaje usa como máximo 3 llamadas a modelos grandes.

- **Credenciales**: N/A.

- **Entradas**: `{ output: "DERIVAR_STOCK" }` — rama `true` de
  `If: ¿deriva a stock?`.

- **Parámetros técnicos**:
  - Condición (boolean `true`, `singleValue: true`, `typeValidation: strict`):
    - Izquierda: `={{ $('Preparar Asesor').item.json.vino_de_stock }}`

- **Expresiones clave**:
  - `$('Preparar Asesor').item.json.vino_de_stock` → `true` si el mensaje
    llegó al Asesor porque Stock lo devolvió.

- **Comportamiento**: `true` si ya pasó por Stock; `false` si el mensaje
  llegó al Asesor por el clasificador.

- **Salidas**: el mismo ítem, sin cambios.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿deriva a stock?` (rama `true`).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `vino_de_stock` es `true` | `Mensaje fijo` |
    | Output 1 (false) | el mensaje no pasó por Stock | `Call 'Stock'` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Caso real que cayó acá (01/10, ejec. 9960, con el Asesor v23): "listo lo
    de guantes, ¿qué tengo el jueves?" → clasificador agenda → Asesor
    `DERIVAR_STOCK` → Stock `DERIVAR_ASESOR` → el dentista recibió el
    mensaje fijo. Ese caso pasó por `If: ¿Stock lo devuelve?1` (nota 29),
    no por este. Lo arregló el Asesor v24.

- **Historial de cambios**:
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
