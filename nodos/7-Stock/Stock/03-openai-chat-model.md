# Nodo 03: OpenAI Chat Model

- **ID en n8n**: `6773b0d4-8d3c-4d77-b65e-f358800eae4f`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: OpenAI Chat Model (`@n8n/n8n-nodes-langchain.lmChatOpenAi`, v1.3)
- **Nombre visible**: OpenAI Chat Model
- **Grupo funcional**: Modelo de lenguaje del agente de Stock
- **Estado**: Productivo

- **Descripción**:
  Modelo de lenguaje que usa el `AI Agent` de "Stock".

- **Rol en el sistema**:
  Es el "cerebro" que interpreta los mensajes del dentista y decide qué
  pipeline seguir y qué tool llamar. Sin él el agente no puede generar
  respuesta.

- **Credenciales**:
  - `OpenAI Agente rosario` (OpenAI API, id `nZcUK9PRsR8ZtkKf`).

- **Entradas**: N/A (nodo de configuración; no recibe ítems).

- **Parámetros técnicos**:
  - `model`: `gpt-5.6-terra` (`mode: list`, `cachedResultName: gpt-5.6-terra`).
  - `builtInTools`: `{}` (vacío).
  - `options.reasoningEffort`: `low`.
  - `options.promptCacheKey`: `stock` (texto fijo por agente para aprovechar
    mejor el caché de OpenAI).

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Se conecta al puerto `ai_languageModel` del `AI Agent`. No tiene lógica
  propia.

- **Salidas**:
  - Modelo de lenguaje → `AI Agent` (ai_languageModel).

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `AI Agent` (ai_languageModel, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `reasoningEffort` en `low`: no hay ningún plan del repo que fije otro
    valor para "Stock" (a diferencia de "Cerebro del agente" y "Asesor
    dentista", que sí figuran en `today's plan/modelo-por-agente.md`).

- **Historial de cambios**:
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 0 y escalón 1): credencial cambiada de `OpenAi account` (`zo6bVOy7danTBQuk`) a `OpenAI Agente rosario`; agregado `promptCacheKey: stock`.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-09-29T19:58:01.276Z).
