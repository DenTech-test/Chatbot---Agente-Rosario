# Nodo 03: Postgres Chat Memory

- **ID en n8n**: `2ea4add2-e64d-45e7-86ba-f72520c5d02a`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Postgres Chat Memory (`@n8n/n8n-nodes-langchain.memoryPostgresChat`, v1.4)
- **Nombre visible**: Postgres Chat Memory
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Memoria de conversación nativa del `AI Agent` de este workflow, con clave de sesión propia (`conversation_id`).

- **Rol en el sistema**:
  Le da continuidad a la negociación a lo largo de varios mensajes (el paciente puede tardar en responder, pedir otro horario, etc.) sin depender de que el modelo "se acuerde" — mismo mecanismo e instancia de infraestructura que "Cerebro del agente" y "Asesor Dentista", pero con `sessionKey` propio.

- **Credenciales**: `Postgres account` (Postgres).

- **Configuración de IA**:
  - **Modelo**: N/A (nodo de memoria, no de lenguaje — ver nota 04).
  - **Memoria / contexto**: `sessionIdType: customKey`, `sessionKey = {{ $json.conversation_id }}`, `contextWindowLength: 25` — mismos 25 mensajes de ventana que "Cerebro del agente" y "Asesor Dentista".

- **Entradas**: N/A (se conecta al `AI Agent` vía el puerto `ai_memory`, no recibe ítems por `main`).

- **Parámetros técnicos**: ver Configuración de IA arriba.

- **Expresiones clave**:
  - `{{ $json.conversation_id }}` → usa el `conversation_id` real de Chatwoot como clave de sesión, igual que "Cerebro del agente" (a diferencia de "Asesor Dentista", que usa `conversationId` en camelCase por venir de otro trigger).

- **Comportamiento**: Guarda y recupera el historial de mensajes de LangChain (formato `messages`, no la tabla `mensajes_historial` propia del proyecto) para la sesión actual.

- **Salidas**: N/A (conexión tipo `ai_memory`, no `main`).

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (alimenta al `AI Agent`, no recibe de otro nodo por `main`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_memory`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 11 a 03, sin cambios de contenido.
