# Nodo 02: OpenAI Chat Model (Asesor dentista)

- **ID en n8n**: `1988d5d2-c519-4101-9a3a-7e6984a89478`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: OpenAI Chat Model (`@n8n/n8n-nodes-langchain.lmChatOpenAi`, v1.3)
- **Nombre visible**: OpenAI Chat Model
- **Grupo funcional**: Configuración de IA — modelo de lenguaje del `AI Agent` de este workflow
- **Estado**: Productivo

- **Descripción**:
  Provee el modelo de lenguaje (`gpt-4.1-mini`) que usa el `AI Agent` de
  "Asesor dentista" para generar sus respuestas. Instancia propia del nodo,
  independiente del `OpenAI Chat Model` de "Cerebro del agente" (mismo tipo
  y modelo, pero es otro nodo, en otro workflow).

- **Rol en el sistema**:
  Sin este nodo, el `AI Agent` de "Asesor dentista" no tendría motor de
  generación de texto conectado.

- **Credenciales**:
  - `OpenAi account` (OpenAI API, id `zo6bVOy7danTBQuk`).

- **Entradas**: N/A (no recibe datos por `main`; se conecta al `AI Agent` vía `ai_languageModel`).

- **Parámetros técnicos**:
  - Modelo: `gpt-4.1-mini` (mismo modelo que "Cerebro del agente").
  - `builtInTools`: ninguna habilitada.
  - Sin opciones adicionales configuradas.

- **Expresiones clave**: N/A.

- **Comportamiento**: Expone el modelo configurado al `AI Agent`; no tiene lógica propia.

- **Salidas**:
  - Conexión `ai_languageModel` hacia `AI Agent` (no es una salida `main`).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (no recibe conexión `main`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_languageModel`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Usa una credencial `OpenAi account` distinta en id (`zo6bVOy7danTBQuk`) a
    la que usa "Cerebro del agente" (`zZhU9jyhIcYQ8Kpa`) — mismo servicio
    OpenAI, pero dos credenciales separadas dadas de alta en n8n. No es un
    error, solo una diferencia a tener en cuenta si algún día hay que
    rotar/revisar claves de API.

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado como parte del paso 6.2 de "Asesor dentista".
