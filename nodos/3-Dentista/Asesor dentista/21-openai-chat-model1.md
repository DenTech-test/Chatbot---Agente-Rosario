# Nodo 21: OpenAI Chat Model1

- **ID en n8n**: `2f0657a9-d175-450f-b6a5-9342011ae28b`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: OpenAI Chat Model (`@n8n/n8n-nodes-langchain.lmChatOpenAi`, v1.3)
- **Nombre visible**: OpenAI Chat Model1
- **Grupo funcional**: Clasificación stock/agenda — modelo del `Clasificador`
- **Estado**: Productivo desde el 2026-09-29.

- **Descripción**:
  Provee el modelo `gpt-5.6-luna` al `Clasificador`. Es otra instancia,
  distinta del `OpenAI Chat Model` del `AI Agent` (nota 05, Terra).

- **Rol en el sistema**:
  Es el modelo barato del escalón 4: US$0,20 por millón de tokens de entrada
  contra US$2 de Terra. Ganó el banco del clasificador con 86/86
  (`today's plan/banco-clasificador-casos.md`, `## Resultados`; decisión 6
  de `today's plan/modelo-por-agente.md`).

- **Credenciales**:
  - `OpenAI Agente rosario` (OpenAI API, id `nZcUK9PRsR8ZtkKf`).

- **Entradas**: N/A (se conecta al `Clasificador` por `ai_languageModel`).

- **Parámetros técnicos**:
  - Modelo: `gpt-5.6-luna` (modo lista).
  - `builtInTools`: ninguna.
  - `options.reasoningEffort`: `"low"`.
  - `options.promptCacheKey`: `clasificador`.

- **Expresiones clave**: N/A.

- **Comportamiento**: expone el modelo al `Clasificador`; no tiene lógica propia.

- **Salidas**: conexión `ai_languageModel` hacia `Clasificador`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Clasificador` (vía `ai_languageModel`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El nombre `OpenAI Chat Model1` lo pone n8n solo, al agregar un segundo
    modelo en el mismo workflow.

- **Historial de cambios**:
  - 2026-09-29 (escalón 4): nodo creado por Dueño.
  - 2026-10-01: nota nueva, escrita contra n8n (updatedAt
    2026-10-01T17:45:56.401Z).
