# Nodo 29: Call 'Cerebro del agente'1

- **ID en n8n**: `3ac3ac6d-673e-48ca-979c-c5fa5415b2f0`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Cerebro del agente'1
- **Grupo funcional**: Salida hacia el flujo principal (Cerebro del agente) — rama "no es primer mensaje"
- **Estado**: Productivo

- **Descripción**:
  Invoca el workflow `Cerebro del agente` pasándole los datos armados por `Datos para Flujo Principal (No es primer mensaje)`, con `es_primer_mensaje: false`.

- **Rol en el sistema**:
  Nodo gemelo de `Call 'Cerebro del agente'` (ver `28-call-cerebro-del-agente.md`), pero para la rama donde ya existe historial de conversación (`Es Primer Mensaje` evaluó falso). Permite que el Cerebro distinga si debe saludar como si fuera la primera vez o continuar la conversación en curso.

- **Credenciales**: N/A (workflow interno del mismo proyecto n8n, sin credencial externa).

- **Entradas**:
  - Desde `Datos para Flujo Principal (No es primer mensaje)`: `{ content, conversation_id, telefono, nombre, account_id, es_primer_mensaje: false }`.

- **Parámetros técnicos**:
  - Workflow invocado: `Cerebro del agente` (`workflowId: 5ap95dap1xBGUVTw`) — mismo sub-workflow que su par.
  - Modo de mapeo de inputs: `defineBelow`.
  - `waitForSubWorkflow: true`.

- **Expresiones clave**:
  - `{{ $json.conversation_id }}`, `{{ $json.content }}`, `{{ $json.telefono }}`, `{{ $json.nombre }}`, `{{ $json.account_id }}` → pasan tal cual los valores que trae `Datos para Flujo Principal (No es primer mensaje)`.
  - `es_primer_mensaje` se manda fijo en `false`.

- **Comportamiento**:
  Idéntico a `Call 'Cerebro del agente'`, solo cambia el valor fijo de `es_primer_mensaje`.

- **Salidas**:
  - Lo que devuelva el workflow `Cerebro del agente` al terminar.
  - No tiene nodos siguientes conectados — es el final de esta rama del flujo.

- **Conexiones**:
  - Nodo(s) anterior(es): `Datos para Flujo Principal (No es primer mensaje)`.
  - Nodo(s) siguiente(s): `None` (fin de rama).

- **Manejo de errores (configuración)**: N/A (comportamiento por defecto de n8n). A nivel workflow, `settings.errorWorkflow` apunta a `Notificación de error` (`GauPCQRT2vpzfG9C`).

- **Notas / gotchas**:
  - Ver notas de `28-call-cerebro-del-agente.md` — cualquier cambio en el mapeo de inputs debe replicarse en ambos nodos.

- **Historial de cambios**:
  - 2026-07-24: Nota creada — nodo detectado como faltante al comparar `nodos/` contra `Recepción anterior(1).json`.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); sin cambios (ID y parámetros coinciden exactamente con lo ya documentado; se corrigió únicamente el `typeVersion` a 1.3). Movida a `nodos/1-Entrada/Recepción anterior/`.

## Sub-workflow invocado

- **Workflow invocado**: `Cerebro del agente` (`5ap95dap1xBGUVTw`).
- **Tools que expone**: N/A — `Execute Workflow` clásico con mapeo fijo, no `toolWorkflow` de un AI Agent.
- **Input que espera**: `{ content: string, conversation_id: number, telefono: string, nombre: string, account_id: number, es_primer_mensaje: boolean }`.
- **Output que devuelve**: lo que retorne el flujo `Cerebro del agente` al finalizar su ejecución (no se propaga a ningún nodo siguiente en este workflow).
