# Nodo 18: No Operation, do nothing

- **ID en n8n**: `f226aca1-edd1-4bdc-92e5-239e4dd4cd0b`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: NoOp (`n8n-nodes-base.noOp`, v1)
- **Nombre visible**: No Operation, do nothing
- **Grupo funcional**: Nodo terminal de la rama "no deriva a stock"
- **Estado**: Productivo

- **Descripción**:
  No hace nada — es el nodo terminal de la rama `false` de `If: ¿deriva a
  stock?`, para que el workflow tenga una salida explícita en el caso normal
  (cualquier respuesta del `AI Agent` que no sea `DERIVAR_STOCK`).

- **Rol en el sistema**:
  Existe únicamente para corregir el bug real documentado en
  `16-if-deriva-a-stock.md`: sin un nodo terminal en la rama `false`, n8n
  tiraba "The workflow did not return a response" para toda respuesta
  normal del `AI Agent` (que es la inmensa mayoría de los turnos — Derivar a
  Stock es la excepción). Con este nodo, el ítem que trae `$json.output`
  (el texto de respuesta normal, o `NO_RESPONDER`) queda como salida final
  del workflow, tal cual generó el `AI Agent`.

- **Credenciales**: N/A.

- **Entradas**: `{ output: string, ... }` — mismo ítem que recibió `If:
  ¿deriva a stock?`.

- **Parámetros técnicos**: ninguno (nodo sin configuración).

- **Expresiones clave**: N/A.

- **Comportamiento**: Pasa el ítem tal cual, sin transformarlo.

- **Salidas**: `{ output: <texto normal o NO_RESPONDER> }` — mismo shape que
  espera `Call 'Asesor dentista'` en "Cerebro del agente".

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿deriva a stock?` (rama `false`).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Es un patrón mínimo (nodo NoOp puro) frente al patrón estándar del
    proyecto para "sub-workflow sin respuesta" (`alwaysOutputData` + Code
    con ítem explícito, documentado en varios otros workflows) — acá
    alcanza con NoOp porque el problema no era una query con 0 filas, sino
    una rama del `If` que directamente no tenía ningún nodo conectado.

- **Historial de cambios**:
  - 2026-09-16 (`today's plan/control-de-stock.md`, paso 16): nodo agregado
    para corregir el bug de "The workflow did not return a response" en la
    rama normal, antes del retest end-to-end.
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T15:05:14.818Z).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-10-01T17:45:56.401Z); sin cambios. Desde el escalón 4 hay otros dos nodos terminales del mismo tipo (`No Operation, do nothing1` y `2`, notas 31 y 25) y dos `Mensaje fijo` (notas 28 y 30).
