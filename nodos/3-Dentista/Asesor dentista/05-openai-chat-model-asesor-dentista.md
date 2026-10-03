# Nodo 05: OpenAI Chat Model (Asesor dentista)

- **ID en n8n**: `1988d5d2-c519-4101-9a3a-7e6984a89478`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: OpenAI Chat Model (`@n8n/n8n-nodes-langchain.lmChatOpenAi`, v1.3)
- **Nombre visible**: OpenAI Chat Model
- **Grupo funcional**: Configuración de IA — modelo de lenguaje del `AI Agent` de este workflow
- **Estado**: Productivo

- **Descripción**:
  Provee el modelo de lenguaje (`gpt-5.6-terra`) que usa el `AI Agent` de
  "Asesor dentista" para generar sus respuestas. Instancia propia del nodo,
  independiente del `OpenAI Chat Model` de "Cerebro del agente" (mismo tipo
  de nodo, pero otra instancia, en otro workflow).

- **Rol en el sistema**:
  Sin este nodo, el `AI Agent` de "Asesor dentista" no tendría motor de
  generación de texto conectado.

- **Credenciales**:
  - `OpenAI Agente rosario` (OpenAI API, id `nZcUK9PRsR8ZtkKf`).

- **Entradas**: N/A (no recibe datos por `main`; se conecta al `AI Agent` vía `ai_languageModel`).

- **Parámetros técnicos**:
  - Modelo: `gpt-5.6-terra` (mismo modelo que "Cerebro del agente", elegido
    por `today's plan/modelo-por-agente.md`: carga de razonamiento temporal
    en lenguaje libre + lógica ramificada de la cascada "no atiendo ese
    día").
  - `builtInTools`: ninguna habilitada.
  - `options.reasoningEffort`: `"low"` (confirmado por Dueño el 29/09,
    `today's plan/modelo-por-agente.md`, decisión 7).
  - `options.promptCacheKey`: `asesor` (texto fijo por agente para aprovechar
    mejor el caché de OpenAI).

- **Expresiones clave**: N/A.

- **Comportamiento**: Expone el modelo configurado al `AI Agent`; no tiene lógica propia.

- **Salidas**:
  - Conexión `ai_languageModel` hacia `AI Agent` (no es una salida `main`).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (no recibe conexión `main`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_languageModel`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **`reasoningEffort` en `low` es a propósito**: el 24/09 no coincidía con
    lo que registraba `today's plan/modelo-por-agente.md` (`high`); Dueño lo
    confirmó el 29/09 (decisión 7 de ese plan). Queda para revisar con el
    banco del Asesor `low` contra `high` (mismo plan, sección
    `## Banco del Asesor: low contra high`).
  - El Asesor ya no recibe los mensajes de stock: los separa antes el
    `Clasificador` (nota 20), que usa su propio modelo (`OpenAI Chat Model1`,
    nota 21).

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado como parte del paso 6.2 de "Asesor dentista",
    modelo `gpt-4.1-mini`.
  - 2026-09-06 (`today's plan/modelo-por-agente.md`): modelo cambiado a
    `gpt-5.6-terra`, `reasoningEffort` agregado (el plan y su verificación
    por MCP de esa fecha registran el valor en `high`).
  - 2026-09-24 (L5): nota revisada contra n8n (updatedAt
    2026-09-23T15:05:14.818Z); modelo confirmado `gpt-5.6-terra`, pero
    `reasoningEffort` real es `low`, no `high` (ver "Notas / gotchas").
  - 2026-09-24 (L5b, corrección post-auditoría): sacado el gotcha de
    "credencial distinta a la de Cerebro del agente" — verificado de nuevo
    contra n8n (los dos `OpenAI Chat Model`, de este workflow y de "Cerebro
    del agente"): ambos usan la **misma** credencial `OpenAi account` (id
    `zo6bVOy7danTBQuk`). El dato anterior era incorrecto.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 0 y escalón 1): credencial cambiada de `OpenAi account` (`zo6bVOy7danTBQuk`) a `OpenAI Agente rosario`; agregado `promptCacheKey: asesor`. Dueño confirmó que `low` es el valor buscado (decisión 7 de `modelo-por-agente.md`).
  - 2026-10-01: revisada contra n8n (updatedAt 2026-10-01T17:45:56.401Z).
