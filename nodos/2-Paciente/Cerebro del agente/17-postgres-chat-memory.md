# Nodo 17: Postgres Chat Memory

- **ID en n8n**: `5ddf2d6d-5b52-486f-ad9f-4c5214391c7c`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Postgres Chat Memory (`@n8n/n8n-nodes-langchain.memoryPostgresChat`, v1.4)
- **Nombre visible**: Postgres Chat Memory
- **Grupo funcional**: Configuración de IA — memoria de conversación del `AI Agent`
- **Estado**: Productivo

- **Descripción**:
  Guarda y recupera el historial de la conversación (formato LangChain) en
  Postgres, para que `AI Agent` recuerde los mensajes previos dentro de la
  misma `conversationId`.

- **Rol en el sistema**:
  Es la memoria conversacional real del agente de pacientes — sin ella, el
  `AI Agent` respondería cada mensaje sin contexto de lo hablado antes.

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: N/A (no recibe datos por `main`; se conecta a `AI Agent`
  vía `ai_memory`).

- **Parámetros técnicos**:
  - `sessionIdType`: `customKey`.
  - `sessionKey`: `={{ $json.conversationId.toString() }}`.
  - `contextWindowLength`: `15`.

- **Expresiones clave**:
  - `{{ $json.conversationId.toString() }}` → castea a string, ya que
    `sessionKey` espera texto.

- **Comportamiento**: Persiste y recupera automáticamente el historial de
  la sesión (`conversationId`), sin lógica propia adicional.

- **Salidas**: conexión `ai_memory` hacia `AI Agent` (no es una salida
  `main`).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (no recibe conexión `main`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_memory`). **No** conecta a
    `AI Agent(reintento)`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Conectada **solo** a `AI Agent`, a propósito — `AI Agent(reintento)`
    (nodo 29) no tiene memoria conectada, para evitar duplicar el
    historial de LangChain cuando se dispara el reintento (mismo turno de
    conversación, no un mensaje nuevo).

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
