# Nodo 11: Buscar conversación vigente (cancelar dentista)

- **ID en n8n**: `c139be35-a580-4cdc-998f-9d910ac1abea`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, GET)
- **Nombre visible**: Buscar conversación vigente (cancelar dentista)
- **Grupo funcional**: Aviso al paciente — conversación destino
- **Estado**: Productivo.

- **Descripción**:
  Trae las conversaciones de Chatwoot del contacto encontrado.

- **Rol en el sistema**:
  Mismo rol que su equivalente en "Agendar turno (dentista)"/"Reagendar
  turno (dentista)": encuentra la conversación donde mandar el aviso.

- **Credenciales**:
  - `Header Auth - Agente (chatwoot admin)` (id `Go0HhtlskCjSC2sV`).

- **Entradas**: `{ payload: [...] }`. Viene de: `Buscar contacto en Chatwoot (cancelar dentista)`.

- **Parámetros técnicos**:
  - Method: `GET`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ $json.payload[0].id }}/conversations`.
  - Authentication: `Generic Credential Type` → `Header Auth`.

- **Expresiones clave**:
  - `$json.payload[0].id` → toma el primer contacto encontrado.

- **Comportamiento**: Devuelve la lista de conversaciones del contacto.

- **Salidas**: `{ payload: [{ id, last_activity_at, ... }] }`. Va a: `Preparar mensaje de cancelación`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar contacto en Chatwoot (cancelar dentista)`.
  - Nodo(s) siguiente(s): `Preparar mensaje de cancelación`.

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`: si falla la búsqueda en Chatwoot, continúa por la salida regular para que el aviso no detenga el workflow después de cambiar el turno. Sin reintentos configurados.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: publicado `onError: continueRegularOutput` para la búsqueda del aviso al paciente.
