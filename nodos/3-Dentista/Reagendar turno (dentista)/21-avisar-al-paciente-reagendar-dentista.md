# Nodo 21: Avisar al paciente (reagendar dentista)

- **ID en n8n**: `99bfdd87-7029-4da3-b961-a7f9d5e6b0ef`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, POST)
- **Nombre visible**: Avisar al paciente (reagendar dentista)
- **Grupo funcional**: Aviso al paciente — envío por Chatwoot
- **Estado**: Productivo.

- **Descripción**:
  Manda el mensaje de aviso de reagendado al paciente.

- **Rol en el sistema**:
  Envío efectivo del aviso — sin este nodo el paciente no se entera de que
  su turno fue movido de horario por el dentista.

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`).

- **Entradas**: `{ conversationId, mensajeReagendado, ... }`. Viene de: `Preparar mensaje de reagendado`.

- **Parámetros técnicos**:
  - Method: `POST`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $json.conversationId }}/messages`.
  - Send Headers: On — `Content-Type: application/json`.
  - Send Body: On — Body Parameters → `content` = `={{ $json.mensajeReagendado }}`.

- **Expresiones clave**:
  - `{{ $json.conversationId }}` / `.mensajeReagendado` → salida de `Preparar mensaje de reagendado`.

- **Comportamiento**: Publica el mensaje en la conversación como saliente.

- **Salidas**: respuesta de la API de Chatwoot. Va a: `Guardar aviso en historial (reagendar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Preparar mensaje de reagendado`.
  - Nodo(s) siguiente(s): `Guardar aviso en historial (reagendar dentista)`.

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`. Si Chatwoot falla al enviar el aviso, el flujo sigue por la salida normal (el historial se intenta igual) y el sub-workflow no cae a `error`: el aviso es secundario y la acción principal ya se hizo (fix de `today's plan/aviso-al-paciente-no-rompe-respuesta.md`).

- **Notas / gotchas**: Usa la credencial de bot (`FYcxpI51skYx27JV`), distinta
  de la de admin que usan los nodos de búsqueda anteriores.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-03 (fecha-en-avisos): `onError: continueRegularOutput`, para que una falla del aviso no tire el sub-workflow. Verificado contra n8n (updatedAt 2026-10-03T02:28:55.144Z).
