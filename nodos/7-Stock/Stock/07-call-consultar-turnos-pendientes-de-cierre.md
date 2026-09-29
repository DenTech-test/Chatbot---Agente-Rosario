# Nodo 07: Call 'Consultar turnos pendientes de cierre'

- **ID en n8n**: `d1542763-9851-479a-9626-3daf1dac6877`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: Tool Workflow (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar turnos pendientes de cierre'
- **Grupo funcional**: Tools del agente de Stock (lectura, cierre de día)
- **Estado**: Productivo

- **Descripción**:
  Tool que devuelve los turnos del dentista que ya terminaron y siguen sin
  marcar (últimos 3 días), más dos banderas que dicen a qué mensaje
  proactivo está contestando el dentista.

- **Rol en el sistema**:
  Es el primer paso del pipeline 3 (cierre de día): el agente nunca
  inventa un `turno_id`, lo traduce desde esta lista (regla dura 6). Las
  banderas `esperando_cierre` y `turnos_preguntados` le dicen si tiene que
  mandar `turno_ids` a "Registrar cierre de día".

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**:
  - Ambos inputs salen del ítem del trigger (no del modelo): no hay
    `$fromAI`.

- **Parámetros técnicos**:
  - `workflowId`: `JJPA73cGR1wTesUs` (`mode: list`, "Consultar turnos
    pendientes de cierre").
  - `workflowInputs.mappingMode`: `defineBelow`; `attemptToConvertTypes:
    false`, `convertFieldsToString: false`; `matchingColumns:
    ["dentista_id"]`.
  - Esquema: `dentista_id` (number), `conversationId` (string).
  - `description` (literal):

```
=Devuelve los turnos del dentista que ya terminaron
y siguen sin marcar (últimos 3 días). No pedir dentista_id ni conversationId,
se completan solos. Devuelve {cantidad, esperando_cierre, turnos_preguntados,
pendientes: [{turno_id, fecha, dia_semana, hora_inicio, hora_fin, tratamiento,
paciente, preguntado}]}. esperando_cierre es true si en las últimas 14 horas se
le mandó al dentista el mensaje de cierre de día. turnos_preguntados son los
turno_id por los que se le preguntó '¿todo en orden?' en las últimas 14 horas.
Llamarla siempre antes de registrar un cierre. cantidad: 0 significa que no
queda nada pendiente, no es un error. error: true sí es un fallo.
```

- **Expresiones clave**:
  - `dentista_id`: `={{ $json.dentista_id }}`
  - `conversationId`: `={{ $json.conversationId }}` → se usa para buscar en
    `mensajes_historial` los mensajes del cron que le preguntaron al
    dentista.

- **Comportamiento**:
  Ejecuta el sub-workflow y devuelve su salida al agente.

- **Salidas**:
  - Al `AI Agent` (ai_tool): `{ cantidad, esperando_cierre, turnos_preguntados, pendientes: [...] }`
    (o `{ error: true, mensaje, cantidad: 0, pendientes: [] }` si falta
    `dentista_id`).

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `AI Agent` (ai_tool, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Ninguno de los dos inputs es `$fromAI`: el modelo no elige nada al
    llamarla.
  - `matchingColumns` lleva `["dentista_id"]`, a diferencia de las tools
    de lectura/ajuste de Stock, donde está vacío: no cambia el
    comportamiento, es cosmético.

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): tool creada
    con el pipeline de cierre de día.
  - 2026-09-23 (paso 34c, v6 del prompt): el agente pasa a contestar la
    pregunta por turno terminado; el sub-workflow devuelve
    `esperando_cierre` y `turnos_preguntados` (updatedAt del workflow
    2026-09-23T14:53:30.777Z).
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).

---

## Sub-workflow invocado

- **Workflow invocado**: "Consultar turnos pendientes de cierre"
  (`JJPA73cGR1wTesUs`), documentado en
  `nodos/7-Stock/Consultar turnos pendientes de cierre/workflow.md`.
- **Tools que expone**: N/A.
- **Input que espera**: `{ dentista_id: number, conversationId: string }`.
- **Output que devuelve**: `{ cantidad, esperando_cierre, turnos_preguntados, pendientes: [...] }`.
