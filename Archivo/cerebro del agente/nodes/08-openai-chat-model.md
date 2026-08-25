# Nodo 08: OpenAI Chat Model

- **ID en n8n**: `57a00ee5-488c-43d6-9932-59e6e5856a21`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: OpenAI Chat Model (`@n8n/n8n-nodes-langchain.lmChatOpenAi`, v1.3)
- **Nombre visible**: OpenAI Chat Model
- **Grupo funcional**: Configuración de IA — modelo de lenguaje del AI Agent
- **Estado**: Productivo

- **Descripción**:
  Provee el modelo de lenguaje (`gpt-4.1-mini`, ver Historial de cambios) que usa el `AI Agent` para generar sus respuestas. No es un nodo del flujo principal (`main`) — se conecta al `AI Agent` por el puerto especial `ai_languageModel`.

- **Rol en el sistema**:
  Sin este nodo, `AI Agent` no tendría motor de generación de texto conectado.

- **Credenciales**:
  - `OpenAI account` (OpenAI API, id `zZhU9jyhIcYQ8Kpa`).

- **Entradas**: N/A (no recibe datos por el flujo `main`; es consumido por `AI Agent` vía conexión `ai_languageModel`).

- **Parámetros técnicos**:
  - Modelo: `gpt-4.1-mini` (cambiado desde `gpt-4o-mini` el 2026-07-27).
  - `builtInTools`: ninguna habilitada.
  - Sin opciones adicionales configuradas.

- **Expresiones clave**: N/A.

- **Comportamiento**: Expone el modelo configurado al `AI Agent`; no tiene lógica propia.

- **Salidas**:
  - Conexión `ai_languageModel` hacia `AI Agent` (no es una salida de datos `main`).

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (no recibe conexión `main`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_languageModel`, no `main`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `gpt-4.1-mini` sigue siendo un modelo chico/económico — si la calidad de las respuestas del bot no alcanza, este es el primer parámetro a revisar (cambiar a un modelo más grande tiene impacto directo en costo por conversación).

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
  - 2026-07-27: Cambiado de `gpt-4o-mini` a `gpt-4.1-mini`. Motivo: el bot repetía preguntas ya respondidas y no llamaba a las tools conectadas, con la sugerencia de n8n "None of your tools were used in this run". Parte del problema era de memoria/parámetros (ver `09-ai-agent.md`), pero también se evaluó que `gpt-4o-mini` es notoriamente más débil siguiendo instrucciones largas y decidiendo cuándo usar herramientas que `gpt-4.1-mini`, a costo similar o menor — se cambió como mejora preventiva, no solo como reacción al bug puntual.
