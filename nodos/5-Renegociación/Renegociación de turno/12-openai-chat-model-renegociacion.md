# Nodo 12: OpenAI Chat Model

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

- **Credenciales**: `OpenAi account` (OpenAI API Key).

- **Configuración de IA**:
  - **Modelo**: `gpt-4.1-mini`.
  - **Temperature / parámetros de generación**: valores por defecto (no sobreescritos, `options: {}`).
  - **System prompt**: N/A directamente en este nodo (lo define el `AI Agent`, ver nodo 13).
  - **Tools adjuntas**: N/A (este nodo solo aporta el modelo, no las tools).
  - **Memoria / contexto**: N/A directamente (ver nodo 11).

- **Entradas**: N/A (se conecta al `AI Agent` vía el puerto `ai_languageModel`).

- **Parámetros técnicos**: ver Configuración de IA.

- **Expresiones clave**: N/A.

- **Comportamiento**: Genera texto a partir del prompt + historial + tools que le pasa el `AI Agent`.

- **Salidas**: N/A (conexión tipo `ai_languageModel`).

- **Conexiones**:
  - Nodo(s) anterior(es): N/A.
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_languageModel`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan).
