# Nodo 16: HTTP Request

- **ID en n8n**: `35fbbd45-cb87-4da9-92e0-f869866592b3`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4, POST)
- **Nombre visible**: HTTP Request
- **Grupo funcional**: Cola de salida propia (Fase 3, decisión 5 del plan)
- **Estado**: Productivo, probado en producción el 2026-08-11 (mensajes reales entregados por WhatsApp).

- **Descripción**:
  Envía el mensaje actual a Chatwoot (que lo reenvía por WhatsApp real) — mismo endpoint y credencial que usa "Cerebro del agente" para mandar mensajes.

- **Rol en el sistema**:
  Es el envío real — a diferencia de `Buscar contacto en Chatwoot`/`Buscar conversación vigente` (que necesitan la credencial de agente humano), este nodo usa la de Agent Bot porque `POST conversations/{id}/messages` sí está autorizado para bots.

- **Credenciales**: `Header Auth - Agent Bot (Recepción Anterior)` (Header Auth).

- **Entradas**: `{ mensaje, conversationId, accountId }`, de `Esperar 2 segundos`.

- **Parámetros técnicos**:
  - Método: POST.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.accountId }}/conversations/{{ $json.conversationId }}/messages`
  - Headers: `Content-Type: application/json`.
  - Body: `{ content: {{ $json.mensaje }} }`.

- **Expresiones clave**: N/A más allá de lo ya listado.

- **Comportamiento**: Un POST por cada mensaje del lote (vía el loop), con la credencial de Agent Bot.

- **Salidas**: respuesta de Chatwoot con el mensaje creado (`id`, `content`, `conversation_id`, etc.) — no se consume, nodo final.

- **Conexiones**:
  - Nodo(s) anterior(es): `Esperar 2 segundos`.
  - Nodo(s) siguiente(s): ninguno (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan). Confirmado en producción entregando mensajes reales por WhatsApp (ejecuciones `3411`-`3419`).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 21 a 16, sin cambios de contenido.
