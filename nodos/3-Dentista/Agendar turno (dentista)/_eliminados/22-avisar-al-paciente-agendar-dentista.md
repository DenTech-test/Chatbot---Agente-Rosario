# Nodo 22: Avisar al paciente (agendar dentista)

- **ID en n8n**: `5ba1fde0-b255-4c7c-aaf1-f71cb84d2928`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, POST)
- **Nombre visible**: Avisar al paciente (agendar dentista)
- **Grupo funcional**: Aviso al paciente — envío por Chatwoot
- **Estado**: Productivo.

- **Descripción**:
  Manda el mensaje de aviso al paciente, como mensaje saliente de la
  conversación de Chatwoot encontrada.

- **Rol en el sistema**:
  Es el envío efectivo del aviso — sin este nodo, el paciente nunca se
  entera de que el dentista le agendó un turno (Función 1 de
  `today's plan/notificacion-acciones-dentista.md`).

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`).

- **Entradas**: `{ conversationId, mensajeAgendado, ... }`. Viene de: `Preparar mensaje de agendado`.

- **Parámetros técnicos**:
  - Method: `POST`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $json.conversationId }}/messages`.
  - Send Headers: On — `Content-Type: application/json`.
  - Send Body: On — Body Parameters → `content` = `={{ $json.mensajeAgendado }}`.

- **Expresiones clave**:
  - `{{ $json.conversationId }}` / `.mensajeAgendado` → salida de `Preparar mensaje de agendado`.

- **Comportamiento**: Publica el mensaje en la conversación como saliente
  (mismo bot/credencial que usa "Recepción anterior" para responder).

- **Salidas**: respuesta de la API de Chatwoot (mensaje creado). Va a:
  `Guardar aviso en historial (agendar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Preparar mensaje de agendado`.
  - Nodo(s) siguiente(s): `Guardar aviso en historial (agendar dentista)`.

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`; sin `retryOnFail` ni `alwaysOutputData`.
  Una falla continúa por la salida regular: el aviso es secundario y el turno ya
  está agendado y sincronizado. No se transforma la confirmación en error.

- **Notas / gotchas**: Usa la misma credencial de bot que "Cancelar turno
  (dentista)" y "Reagendar turno (dentista)" para sus avisos — no la
  credencial de admin (`Header Auth - Agente (chatwoot admin)`) que usan los
  nodos de búsqueda anteriores.

- **Historial de cambios**:
  - 2026-09-12: nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-03 (fecha-en-avisos): `onError: continueRegularOutput`, para que una falla del aviso no tire el sub-workflow. Verificado contra n8n (updatedAt 2026-10-03T02:28:37.899Z).
  - 2026-10-06 (tanda 1): Cadena de aviso completa con `onError: continueRegularOutput` (nodos 18-23). Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
