# Nodo 28: Call 'Cerebro del agente'

- **ID en n8n**: `aed029d2-4cbb-4577-9030-b127fcb120f6`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Cerebro del agente'
- **Grupo funcional**: Salida hacia el flujo principal (Cerebro del agente) — rama "es primer mensaje"
- **Estado**: Productivo

- **Descripción**:
  Invoca el workflow `Cerebro del agente` pasándole los datos armados por `Datos para Flujo Principal`, con `es_primer_mensaje: true`.

- **Rol en el sistema**:
  Es el punto donde "Recepción anterior" entrega el control a "Cerebro del agente" cuando el mensaje recién llegado es el primero de la conversación (no hay historial previo en Postgres). El cerebro necesita saber esto para decidir si debe saludar/presentarse distinto que en una conversación en curso.

- **Credenciales**: N/A (workflow interno del mismo proyecto n8n, sin credencial externa).

- **Entradas**:
  - Desde `Datos para Flujo Principal`: `{ content, conversation_id, telefono, nombre, account_id, es_primer_mensaje: true }`.

- **Parámetros técnicos**:
  - Workflow invocado: `Cerebro del agente` (`workflowId: 5ap95dap1xBGUVTw`).
  - Modo de mapeo de inputs: `defineBelow` (cada campo mapeado explícitamente, no "pasar todo").
  - `waitForSubWorkflow: true` — el nodo espera a que el Cerebro termine su ejecución antes de continuar.

- **Expresiones clave**:
  - `{{ $json.conversation_id }}`, `{{ $json.content }}`, `{{ $json.telefono }}`, `{{ $json.nombre }}`, `{{ $json.account_id }}` → pasan tal cual los valores que trae `Datos para Flujo Principal`.
  - `es_primer_mensaje` se manda fijo en `true` (no es una expresión, es el valor booleano literal).

- **Comportamiento**:
  Sin lógica condicional propia: siempre dispara el mismo sub-workflow con los mismos seis campos, solo cambia el valor fijo de `es_primer_mensaje` respecto a su par `Call 'Cerebro del agente'1`.

- **Salidas**:
  - Lo que devuelva el workflow `Cerebro del agente` al terminar (dado `waitForSubWorkflow: true`).
  - No tiene nodos siguientes conectados — es el final de esta rama del flujo.

- **Conexiones**:
  - Nodo(s) anterior(es): `Datos para Flujo Principal`.
  - Nodo(s) siguiente(s): `None` (fin de rama).

- **Manejo de errores (configuración)**: N/A (comportamiento por defecto de n8n). A nivel workflow, `settings.errorWorkflow` apunta a `Notificación de error` (`GauPCQRT2vpzfG9C`).

- **Notas / gotchas**:
  - Existe un nodo gemelo (`Call 'Cerebro del agente'1`) para la rama "no es primer mensaje" — misma configuración salvo el valor de `es_primer_mensaje`. Si se cambia algo en uno (ej. agregar un campo nuevo al mapeo), replicar el cambio en el otro.
  - El sub-workflow del Cerebro se documenta en el L2 (`index/2-Paciente/Cerebro del agente.md`, ver `project status/node-list-sistema.md`).

- **Historial de cambios**:
  - 2026-07-24: Nota creada — nodo detectado como faltante al comparar `nodos/` contra `Recepción anterior(1).json`.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); sin cambios (ID y parámetros coinciden exactamente con lo ya documentado; se corrigió únicamente el `typeVersion` a 1.3, dato exacto verificado ahora). Movida a `nodos/1-Entrada/Recepción anterior/`.

## Sub-workflow invocado

- **Workflow invocado**: `Cerebro del agente` (`5ap95dap1xBGUVTw`).
- **Tools que expone**: N/A — no se invoca como agente con múltiples tools vía `$fromAI`; es un `Execute Workflow` clásico con mapeo de campos fijo (`defineBelow`), no un `toolWorkflow` de un AI Agent.
- **Input que espera**: `{ content: string, conversation_id: number, telefono: string, nombre: string, account_id: number, es_primer_mensaje: boolean }`.
- **Output que devuelve**: lo que retorne el flujo `Cerebro del agente` al finalizar su ejecución (no se propaga a ningún nodo siguiente en este workflow).
