# Nodo 05: Call 'Consultar stock'

- **ID en n8n**: `c3c17fd5-26c6-459a-b344-5fd05f837e75`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: Tool Workflow (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar stock'
- **Grupo funcional**: Tools del agente de Stock (lectura)
- **Estado**: Productivo

- **Descripción**:
  Tool que el `AI Agent` usa para leer el stock de insumos del consultorio
  del dentista: uno puntual (por nombre) o el listado completo.

- **Rol en el sistema**:
  Es la única fuente de `insumo_id`, `stock_actual` y del listado de
  insumos: la regla dura del prompt prohíbe inventar esos datos. Los
  pipelines 1, 2, 3 (con uso concreto de insumo), 4 y 8 la llaman primero.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**:
  - Del `AI Agent` (ai_tool): lo que decide el modelo para `insumo_nombre`;
    `dentista_id` sale del ítem del trigger.

- **Parámetros técnicos**:
  - `workflowId`: `BcSkTYcF7NFZAuyK` (`mode: list`, "Consultar stock").
  - `workflowInputs.mappingMode`: `defineBelow`; `attemptToConvertTypes:
    false`, `convertFieldsToString: false`; `matchingColumns: []`.
  - Esquema: `dentista_id` (number), `insumo_nombre` (string).
  - `description` (literal):

```
=Consulta el stock de insumos del consultorio del dentista
  que está escribiendo. Si se pasa insumo_nombre, filtra por ese nombre
  (ignora tildes/mayúsculas, puede devolver varios). Si ese nombre no
  coincide con ningún insumo, devuelve el listado completo con
  coincide_nombre: false, para que elijas vos el insumo que corresponde. Si
  insumo_nombre va vacío, devuelve el listado completo. No pedir
  dentista_id, se completa solo. Devuelve {cantidad, coincide_nombre,
  insumos: [...]}, cada insumo con id, nombre, unidad_consumo, stock_actual,
  consumo_diario_estimado, dias_alerta, es_critico,
  dias_estimados_restantes. cantidad: 0 significa que el consultorio no
  tiene insumos cargados, no es un error.
```

- **Expresiones clave**:
  - `dentista_id`: `={{ $json.dentista_id }}` → id del dentista que escribe
    (del trigger).
  - `insumo_nombre`:
    `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('insumo_nombre', ``, 'string') }}`
    → texto libre que decide el modelo; vacío si pide el panorama general.

- **Comportamiento**:
  Ejecuta el sub-workflow con los dos inputs y devuelve su resultado al
  agente como respuesta de la tool.

- **Salidas**:
  - Al `AI Agent` (ai_tool): `{ cantidad, coincide_nombre, insumos: [...] }`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `AI Agent` (ai_tool, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El `$fromAI('insumo_nombre', ``, 'string')` va con la descripción vacía
    (dos backticks sin texto): el modelo sabe qué poner solo por la
    `description` de la tool.
  - La descripción no lista `stock_minimo` entre los campos devueltos, pero
    el sub-workflow sí lo trae (ver `workflow.md` de "Consultar stock").

- **Historial de cambios**:
  - 2026-09-15/16 (`today's plan/control-de-stock.md`): tool creada con el
    escalón 1.
  - 2026-09-23 (paso 34d, decisión 35): la descripción pasa a devolver el
    listado completo con `coincide_nombre: false` si el nombre no coincide.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).

---

## Sub-workflow invocado

- **Workflow invocado**: "Consultar stock" (`BcSkTYcF7NFZAuyK`), documentado en
  `nodos/7-Stock/Consultar stock/workflow.md`.
- **Tools que expone**: N/A (es un sub-workflow simple, no un agente).
- **Input que espera**: `{ dentista_id: number, insumo_nombre: string }`
  (`insumo_nombre` puede ir vacío).
- **Output que devuelve**: `{ cantidad: number, coincide_nombre: boolean, insumos: [...] }`.
