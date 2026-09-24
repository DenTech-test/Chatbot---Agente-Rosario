# Nodo 23: Call 'Derivar a dentista' (Cerebro del agente)

- **ID en n8n**: `efb36803-4e46-4437-8a50-b0b95e78613f`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Derivar a dentista'
- **Grupo funcional**: Tool del `AI Agent` de pacientes — regla 4 (derivar cuando ninguna herramienta resuelve el pedido)
- **Estado**: Productivo, probado el 2026-08-10 (ejecución `2766`).

- **Descripción**:
  Le permite al `AI Agent` de pacientes etiquetar la conversación con
  `necesita-dentista` cuando el pedido no lo puede resolver ninguna otra
  herramienta (pregunta clínica, pedido de excepción, reclamo).

- **Rol en el sistema**:
  Reemplaza la respuesta anterior ("llamá a la clínica") por un mecanismo
  real (decisión 8 de `asesor-dentista.md`) — Dueño señaló que decirle al
  paciente que llame contradice el propósito del bot (ser la secretaria, no
  reenviarle trabajo). Esta tool hace que lo que el bot promete ("ya queda
  anotada tu consulta") sea cierto: un dentista la va a ver etiquetada en el
  panel de Chatwoot.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: `{ conversationId, accountId }` (del ítem actual, vía `Edit
  Fields`) + `motivo` decidido por el modelo.

- **Parámetros técnicos**:
  - `description`: "Etiqueta la conversación para que un dentista la
    revise, cuando el pedido no lo puede resolver ninguna herramienta
    (pregunta clínica, pedido de excepción, reclamo, etc.). Parámetro
    opcional: motivo."
  - `workflowId`: `z976901fyjbuhaBy` ("Derivar a dentista").
  - `workflowInputs` → `account_id`: `={{ $json.accountId }}` (fijo);
    `conversation_id`: `={{ $json.conversationId }}` (fijo); `motivo`: modo
    IA (`$fromAI`).

- **Expresiones clave**:
  - `{{ $json.accountId }}` / `{{ $json.conversationId }}` → del ítem
    actual (poblado por `Edit Fields`, nodo 38), no de una referencia
    cruzada a `'Llamada de recepción'` como decía el diseño original del
    plan — cambio de diseño válido encontrado durante la verificación del
    2026-08-10 (ver `38-edit-fields-cerebro.md`).

- **Comportamiento**: Se dispara en la regla 4 del `systemMessage` de
  pacientes, cuando ninguna otra tool cubre el pedido.

- **Salidas**: array de labels actualizado (respuesta de Chatwoot) — no es
  la respuesta final al paciente, el `AI Agent` arma esa respuesta en base a
  la regla 4 ("ya queda anotada la consulta").

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` **y** `AI Agent(reintento)` (vía
    `ai_tool`, a los dos) — las 7 tools de pacientes (18-24) están
    conectadas a ambos agentes, para que el reintento del nodo 29 pueda
    volver a llamar a cualquier herramienta.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El diseño original de `asesor-dentista.md` decía que este nodo mapearía
    `account_id`/`conversation_id` fijos desde `$('Llamada de
    recepción').item.json...` — la implementación real usa `$json.accountId`/
    `$json.conversationId` en su lugar, gracias al nodo `Edit Fields`
    agregado antes del `AI Agent` (ver nota 38). Es una solución válida al
    mismo problema (evitar el bug de referencia cruzada frágil dentro de
    sub-nodos del `AI Agent`), documentada recién en esta sesión de
    documentación final.

- **Historial de cambios**:
  - 2026-08-10: nodo creado (paso 8ter), probado y verificado en producción.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-10T02:21:58.090Z);
    sin cambios de parámetros, se corrigió la conexión de salida (también
    va a `AI Agent(reintento)`, agregado después de esta nota) y se agregó
    el bloque "Sub-workflow invocado". Renumerada de 39 a 23 según el orden
    real del flujo.

---

## Sub-workflow invocado

- **Workflow invocado**: `Derivar a dentista` (`z976901fyjbuhaBy`).
- **Tools que expone**: N/A — sub-workflow simple, no actúa como un agente
  con múltiples tools propias.
- **Input que espera**: `{ account_id: number, conversation_id: number,
  motivo: string }`.
- **Output que devuelve**: array de labels actualizado de la conversación en
  Chatwoot (no un `{ output: <texto> }` — es una tool intermedia).
