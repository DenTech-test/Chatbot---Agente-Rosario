# Nodo 06: Call 'Ajustar stock'

- **ID en n8n**: `2ffd6a87-19c9-42c7-9fe8-9fb428ef4bb8`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: Tool Workflow (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Ajustar stock'
- **Grupo funcional**: Tools del agente de Stock (escritura)
- **Estado**: Productivo

- **Descripción**:
  Tool que aplica un ajuste manual (con signo) al stock de un insumo del
  consultorio del dentista, tras la confirmación de este.

- **Rol en el sistema**:
  Es el camino del pipeline 2 (un motivo puntual: se rompió, llegó una
  compra, se usó de más). Recibe siempre un `delta` con signo y el
  `insumo_id` que salió de "Consultar stock", nunca un nombre ni un valor
  final (decisión 35 / paso 34d).

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**:
  - Del `AI Agent` (ai_tool): `insumo_id`, `delta`, `nota`; `dentista_id`
    sale del ítem del trigger.

- **Parámetros técnicos**:
  - `workflowId`: `EDgQdsBlFBtw5kWW` (`mode: list`, "Ajustar stock").
  - `workflowInputs.mappingMode`: `defineBelow`; `attemptToConvertTypes:
    false`, `convertFieldsToString: false`; `matchingColumns: []`.
  - Esquema (orden real): `dentista_id` (number), `insumo_id` (number),
    `delta` (number), `nota` (string).
  - `description` (literal):

```
=Ajusta manualmente el stock de un insumo del consultorio
  del dentista que está escribiendo: registra un movimiento de tipo
  'ajuste' y actualiza stock_actual en la misma operación. insumo_id es el
  campo id que devolvió Consultar stock, nunca un nombre. delta va siempre
  con signo (negativo resta, positivo suma) en la unidad_consumo del
  insumo — nunca un valor final, nunca convertido de unidad de compra.
  nota es opcional, un motivo corto. No pedir dentista_id, se completa
  solo. Confirmar el cambio con el dentista antes de llamar a esta
  herramienta. Devuelve resultado: 'ok' (con stock_actual y mensaje ya
  armado con el nombre del insumo) o 'no_encontrado' (con mensaje).
```

- **Expresiones clave**:
  - `dentista_id`: `={{ $json.dentista_id }}`
  - `delta`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('delta', ``, 'number') }}`
  - `nota`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nota', ``, 'string') }}`
  - `insumo_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('insumo_id', `el campo id del insumo, sacado de Consultar stock`, 'number') }}`

- **Comportamiento**:
  Ejecuta el sub-workflow y devuelve su resultado al agente.

- **Salidas**:
  - Al `AI Agent` (ai_tool): `{ resultado: 'ok', stock_actual, mensaje }` o
    `{ resultado: 'no_encontrado', mensaje }` (ver el gotcha de la rama
    `no_encontrado` en `nodos/7-Stock/Ajustar stock/04-if-insumo-resuelto.md`).

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `AI Agent` (ai_tool, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `delta` y `nota` van con la descripción del `$fromAI` vacía (dos
    backticks); `insumo_id` sí lleva una descripción.
  - El prompt pide confirmar con el dentista **antes** de llamarla; la tool
    no lo verifica.

- **Historial de cambios**:
  - 2026-09-15/16 (`today's plan/control-de-stock.md`): tool creada con el
    escalón 1.
  - 2026-09-23 (paso 34d, decisión 35): `insumo_nombre` reemplazado por
    `insumo_id` (número sacado de "Consultar stock").
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).

---

## Sub-workflow invocado

- **Workflow invocado**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`), documentado en
  `nodos/7-Stock/Ajustar stock/` (una nota por nodo) e
  `index/7-Stock/Ajustar stock.md`.
- **Tools que expone**: N/A.
- **Input que espera**: `{ dentista_id: number, insumo_id: number, delta: number, nota?: string }`.
- **Output que devuelve**: `{ resultado: 'ok', stock_actual: number, mensaje: string }`
  o `{ resultado: 'no_encontrado', mensaje: string }`.
