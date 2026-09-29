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
  - `OpenAi account` (OpenAI API, id `zo6bVOy7danTBQuk`).

- **Entradas**: N/A (no recibe datos por `main`; se conecta al `AI Agent` vía `ai_languageModel`).

- **Parámetros técnicos**:
  - Modelo: `gpt-5.6-terra` (mismo modelo que "Cerebro del agente", elegido
    por `today's plan/modelo-por-agente.md`: carga de razonamiento temporal
    en lenguaje libre + lógica ramificada de la cascada "no atiendo ese
    día").
  - `builtInTools`: ninguna habilitada.
  - `options.reasoningEffort`: `"low"`.

- **Expresiones clave**: N/A.

- **Comportamiento**: Expone el modelo configurado al `AI Agent`; no tiene lógica propia.

- **Salidas**:
  - Conexión `ai_languageModel` hacia `AI Agent` (no es una salida `main`).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (no recibe conexión `main`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_languageModel`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **`reasoningEffort` real (`low`) no coincide con `today's plan/modelo-por-agente.md`**,
    que registra `high` como aplicado y "verificado por MCP" el 2026-09-06
    para este mismo nodo. Hoy (24/09) el valor real es `low`. No hay ningún
    plan en el repo que documente ese cambio de `high` a `low` — ver
    "Discrepancias" y "A confirmar con Dueño" en
    `project status/node-list-sistema.md`.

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
