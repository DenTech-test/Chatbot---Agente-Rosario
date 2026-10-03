# Nodo 03: Edit Fields (Asesor dentista)

- **ID en n8n**: `a52a471a-ec79-411c-970d-6e1f5bb6e42c`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Edit Fields / Set (`n8n-nodes-base.set`, v3.5)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Preparación del contexto de la conversación — arma el ítem final que recibe el `AI Agent`
- **Estado**: Productivo

- **Descripción**:
  Junta los 6 campos originales del trigger (que `Traer agenda del dentista`
  no reenvía, porque su salida es solo lo que devuelve la query) con los 4
  campos nuevos de agenda/cierre, en un solo objeto.

- **Rol en el sistema**:
  Como el nodo Postgres intermedio (`Traer agenda del dentista`) reemplaza
  el ítem por el resultado de su query, sin este `Edit Fields` se perderían
  `dentista_id`, `nombre`, `chatInput`, `conversationId`, `contextoTemporal`
  y `rol` — todos los campos que el `systemMessage` del `AI Agent` necesita
  vía `{{ $json.* }}`. Recompone el ítem completo antes de llegar al agente.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ dias_atencion, hora_atencion_inicio, hora_atencion_fin, cierre_pendiente }`
    (de `Traer agenda del dentista`, ítem actual) + los 6 campos originales,
    leídos por nombre de nodo desde `When Executed by Another Workflow`.
  - Viene de: `Traer agenda del dentista`.

- **Parámetros técnicos**:
  - 10 assignments:
    - `dentista_id` (number): `={{ $('When Executed by Another Workflow').item.json.dentista_id }}`
    - `nombre` (string): `={{ $('When Executed by Another Workflow').item.json.nombre }}`
    - `chatInput` (string): `={{ $('When Executed by Another Workflow').item.json.chatInput }}`
    - `conversationId` (string): `={{ $('When Executed by Another Workflow').item.json.conversationId }}`
    - `contextoTemporal` (string): `={{ $('When Executed by Another Workflow').item.json.contextoTemporal }}`
    - `rol` (string): `={{ $('When Executed by Another Workflow').item.json.rol }}`
    - `dias_atencion` (string): `={{ $json.dias_atencion }}`
    - `hora_atencion_inicio` (string): `={{ $json.hora_atencion_inicio }}`
    - `hora_atencion_fin` (string): `={{ $json.hora_atencion_fin }}`
    - `cierre_pendiente` (boolean): `={{ $json.cierre_pendiente }}`

- **Expresiones clave**:
  - `{{ $('When Executed by Another Workflow').item.json.<campo> }}` → lee
    los 6 campos originales por nombre de nodo, no por `$json` (que en este
    punto es la salida de `Traer agenda del dentista`, no la del trigger).
  - `{{ $json.<campo> }}` → los 4 campos de agenda/cierre, esos sí del ítem
    actual (`Traer agenda del dentista`).

- **Comportamiento**: Arma el objeto de 10 campos, sin lógica condicional.
  El `AI Agent` lo recibe como `$json` a través de `Preparar Asesor`.

- **Salidas**:
  - `{ dentista_id, nombre, chatInput, conversationId, contextoTemporal, rol, dias_atencion, hora_atencion_inicio, hora_atencion_fin, cierre_pendiente }`.
  - Va a: `Último mensaje del bot`. Desde el escalón 4 el ítem ya no llega
    directo al `AI Agent`: lo leen por nombre de nodo `Último mensaje del
    bot`, el `Clasificador` y `Preparar Asesor` (que lo rearma para el
    agente).

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer agenda del dentista`.
  - Nodo(s) siguiente(s): `Último mensaje del bot`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Mismo patrón por nombre de nodo (`$('When Executed by Another
    Workflow')`) que usa el "Edit Fields" homónimo de "Cerebro del agente"
    para el mismo problema (un nodo intermedio pisa `$json`) — ver
    `nodos/2-Paciente/Cerebro del agente/` para el caso equivalente del lado
    paciente.

- **Historial de cambios**:
  - 2026-09-16: nodo creado (`agenda-dentista-y-preview-afectados.md`, paso
    4), junto con `Traer agenda del dentista`.
  - 2026-09-24: nota nueva, escrita contra n8n (updatedAt
    2026-09-23T15:05:14.818Z).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-10-01T17:45:56.401Z); la salida ya no va al `AI Agent` sino a `Último mensaje del bot` (escalón 4 de `today's plan/reduccion-tokens-openai.md`); los 10 campos sin cambios.
