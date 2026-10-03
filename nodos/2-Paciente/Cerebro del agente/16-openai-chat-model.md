# Nodo 16: OpenAI Chat Model

- **ID en n8n**: `625d1b30-49e6-40d5-ac93-60195764c13f`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: OpenAI Chat Model (`@n8n/n8n-nodes-langchain.lmChatOpenAi`, v1.3)
- **Nombre visible**: OpenAI Chat Model
- **Grupo funcional**: Configuración de IA — modelo de lenguaje de `AI
  Agent` y `AI Agent(reintento)`
- **Estado**: Productivo

- **Descripción**:
  Provee el modelo de lenguaje (`gpt-5.6-terra`) que usan tanto `AI Agent`
  (nodo 15) como `AI Agent(reintento)` (nodo 29) para generar sus
  respuestas.

- **Rol en el sistema**:
  Única instancia de modelo del workflow — sin este nodo, ninguno de los
  dos `AI Agent` tendría motor de generación de texto conectado.

- **Credenciales**: `OpenAI Agente rosario` (OpenAI API, id `nZcUK9PRsR8ZtkKf`).

- **Entradas**: N/A (no recibe datos por `main`; se conecta a los dos `AI
  Agent` vía `ai_languageModel`).

- **Parámetros técnicos**:
  - Modelo: `gpt-5.6-terra` (modo lista).
  - `options.promptCacheKey`: `cerebro` (texto fijo por agente: ayuda a que
    OpenAI mande los pedidos de este agente a la misma copia del caché).
  - Sin `reasoningEffort` configurado (usa el valor por defecto del modelo).

- **Expresiones clave**: N/A.

- **Comportamiento**: Expone el modelo configurado a los dos `AI Agent`; no
  tiene lógica propia.

- **Salidas**: conexión `ai_languageModel` hacia `AI Agent` **y** `AI
  Agent(reintento)` (no es una salida `main`).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (no recibe conexión `main`).
  - Nodo(s) siguiente(s): `AI Agent`, `AI Agent(reintento)` (vía
    `ai_languageModel`, a los dos).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Discrepancia con `today's plan/modelo-por-agente.md`**: ese plan
    dice "Cerebro del agente: `gpt-5.6-terra` ✅ aplicado, `reasoningEffort:
    high` ✅ aplicado (verificado por MCP el 2026-09-06)". El nodo real hoy
    (2026-09-24) tiene `options: {}` vacío, sin `reasoningEffort` seteado.
    No hay forma de saber, sin preguntarle a Dueño, si se sacó a propósito
    o es una regresión — ver "A confirmar con Dueño" en
    `project status/node-list-sistema.md`.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 0 y escalón 1): credencial cambiada de `OpenAi account` (`zo6bVOy7danTBQuk`) a `OpenAI Agente rosario`; agregado `promptCacheKey: cerebro`.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-09-29T17:27:28.975Z). Solo se revisó este nodo; el resto del workflow no cambió por los escalones 0-2.
