# Nodo 04: OpenAI Chat Model

- **ID en n8n**: `c03f94e6-69cb-4f9a-867b-e2a92bda9f3e`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: OpenAI Chat Model (`@n8n/n8n-nodes-langchain.lmChatOpenAi`, v1.3)
- **Nombre visible**: OpenAI Chat Model
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Modelo de lenguaje que alimenta al `AI Agent` de este workflow.

- **Rol en el sistema**:
  Motor de generación de texto — instancia propia de este workflow, misma infraestructura que "Cerebro del agente" y "Asesor Dentista".

- **Credenciales**: `OpenAI Agente rosario` (OpenAI API, id `nZcUK9PRsR8ZtkKf`).

- **Configuración de IA**:
  - **Modelo**: `gpt-5.6-terra` (subido desde `gpt-4.1-mini`, y después desde `gpt-5.6-luna`, ver Historial).
  - **Temperature / parámetros de generación**: `reasoningEffort: "low"` (`options.reasoningEffort`) y `promptCacheKey: "renegociación"` (`options.promptCacheKey`, texto fijo por agente para aprovechar mejor el caché de OpenAI; la tilde no importa), resto por defecto.
  - **System prompt**: N/A directamente en este nodo (lo define el `AI Agent`, ver nota 05).
  - **Tools adjuntas**: N/A (este nodo solo aporta el modelo, no las tools).
  - **Memoria / contexto**: N/A directamente (ver nota 03).

- **Entradas**: N/A (se conecta al `AI Agent` vía el puerto `ai_languageModel`).

- **Parámetros técnicos**: ver Configuración de IA.

- **Expresiones clave**: N/A.

- **Comportamiento**: Genera texto a partir del prompt + historial + tools que le pasa el `AI Agent`.

- **Salidas**: N/A (conexión tipo `ai_languageModel`).

- **Conexiones**:
  - Nodo(s) anterior(es): N/A.
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_languageModel`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `modelo-por-agente.md` (2026-09-06) registra `gpt-5.6-luna` / `reasoningEffort: high` como estado "aplicado" — quedó desactualizado por el cambio de v8 (ver nota 05), no es una regresión.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan), modelo `gpt-4.1-mini`.
  - Fecha no registrada en ningún plan del repo: modelo subido a `gpt-5.6-luna` / `reasoningEffort: high` (`modelo-por-agente.md`, 2026-09-06).
  - 2026-09-16 (`prompt-renegociacion-turno.md` v8): modelo bajado a `gpt-5.6-terra` / `reasoningEffort: low`.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 12 a 04, modelo y `reasoningEffort` corregidos.
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 0 y escalón 1): credencial cambiada de `OpenAi account` a `OpenAI Agente rosario`; agregado `promptCacheKey: renegociación`.
  - 2026-10-01: revisada contra n8n (updatedAt 2026-09-29T17:28:46.670Z). Solo se revisó este nodo; el resto del workflow no cambió por los escalones 0-2.
