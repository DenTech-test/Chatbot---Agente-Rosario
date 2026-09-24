# Nodo 13: Avisar al paciente (cancelar dentista)

- **ID en n8n**: `32934cb1-037b-4e0a-bd4d-4af7c7eb0d32`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, POST)
- **Nombre visible**: Avisar al paciente (cancelar dentista)
- **Grupo funcional**: Aviso al paciente — envío por Chatwoot
- **Estado**: Productivo.

- **Descripción**:
  Manda el mensaje de aviso de cancelación al paciente.

- **Rol en el sistema**:
  Envío efectivo del aviso — sin este nodo el paciente no se entera de que
  su turno fue cancelado por el dentista.

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`).

- **Entradas**: `{ conversationId, mensajeCancelacion, ... }`. Viene de: `Preparar mensaje de cancelación`.

- **Parámetros técnicos**:
  - Method: `POST`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $json.conversationId }}/messages`.
  - Send Headers: On — `Content-Type: application/json`.
  - Send Body: On — Body Parameters → `content` = `={{ $json.mensajeCancelacion }}`.

- **Expresiones clave**:
  - `{{ $json.conversationId }}` / `.mensajeCancelacion` → salida de `Preparar mensaje de cancelación`.

- **Comportamiento**: Publica el mensaje en la conversación como saliente.

- **Salidas**: respuesta de la API de Chatwoot. Va a: `Guardar aviso en historial (cancelar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Preparar mensaje de cancelación`.
  - Nodo(s) siguiente(s): `Guardar aviso en historial (cancelar dentista)`.

- **Manejo de errores (configuración)**: N/A por defecto (sin `onError: continue`).

- **Notas / gotchas**: Usa la credencial de bot (`FYcxpI51skYx27JV`), distinta
  de la de admin que usan los nodos de búsqueda anteriores.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
