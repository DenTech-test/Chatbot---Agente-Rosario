# Nodo 08: Avisar al paciente

- **ID en n8n**: `b8f89c52-70f9-4b4c-88e5-883d4fd6e8d0`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, POST)
- **Nombre visible**: Avisar al paciente
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo.

- **Descripción**:
  Manda al paciente, por WhatsApp (vía Chatwoot), el mensaje de cierre: no se pudo coordinar un nuevo horario y el turno quedó cancelado.

- **Rol en el sistema**:
  El paciente estuvo recibiendo ofertas de horario del bot; dejarlo en visto sin avisar que el turno se canceló es peor que un cierre claro — mismo criterio que el resto del proyecto (siempre confirmar acciones que afectan al paciente).

- **Credenciales**: `Header Auth - Agent Bot (Recepción Anterior)` (`FYcxpI51skYx27JV`) — mismo token que usa "Renegociación de turno" (nota 16) para mandar mensajes, autorizado para `POST conversations/{id}/messages`.

- **Entradas**: `{ ..., mensajeCierre: string }` de `Preparar mensaje de cierre`.

- **Parámetros técnicos**:
  - Método: POST.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $('Renegociaciones a vencer').item.json.conversation_id }}/messages`
  - Authentication: `genericCredentialType` → `httpHeaderAuth`.
  - Send Headers: On — `Content-Type: application/json`.
  - Send Body: On — Body Parameters: `content` = `={{ $('Preparar mensaje de cierre').item.json.mensajeCierre }}`.

- **Expresiones clave**:
  - `account_id` fijo en `1` (única cuenta de Chatwoot del proyecto), a diferencia de otros nodos del sistema que lo reciben como parámetro — acá no hace falta, no varía.

- **Comportamiento**: Un POST por cada renegociación vencida con `conversation_id`.

- **Salidas**: respuesta de Chatwoot con el mensaje creado → `Guardar aviso en el historial`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Preparar mensaje de cierre`.
  - Nodo(s) siguiente(s): `Guardar aviso en el historial`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
