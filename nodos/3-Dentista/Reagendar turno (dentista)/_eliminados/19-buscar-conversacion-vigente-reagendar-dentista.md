# Nodo 19: Buscar conversación vigente (reagendar dentista)

- **ID en n8n**: `d46278bf-d69b-4e0d-9342-2a2b07078bac`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, GET)
- **Nombre visible**: Buscar conversación vigente (reagendar dentista)
- **Grupo funcional**: Aviso al paciente — conversación destino
- **Estado**: Productivo.

- **Descripción**:
  Trae las conversaciones de Chatwoot del contacto encontrado.

- **Rol en el sistema**:
  Encuentra la conversación donde mandar el aviso de reagendado.

- **Credenciales**:
  - `Header Auth - Agente (chatwoot admin)` (id `Go0HhtlskCjSC2sV`).

- **Entradas**: `{ payload: [...] }`. Viene de: `Buscar contacto en Chatwoot (reagendar dentista)`.

- **Parámetros técnicos**:
  - Method: `GET`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ $json.payload[0].id }}/conversations`.
  - Authentication: `Generic Credential Type` → `Header Auth`.

- **Expresiones clave**:
  - `$json.payload[0].id` → toma el primer contacto encontrado.

- **Comportamiento**: Devuelve la lista de conversaciones del contacto.

- **Salidas**: `{ payload: [{ id, last_activity_at, ... }] }`. Va a: `Preparar mensaje de reagendado`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar contacto en Chatwoot (reagendar dentista)`.
  - Nodo(s) siguiente(s): `Preparar mensaje de reagendado`.

- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`: si falla la búsqueda en Chatwoot, continúa por la salida regular para que el aviso no detenga el workflow después de cambiar el turno. Sin reintentos configurados.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-08: publicado `onError: continueRegularOutput` para la búsqueda del aviso al paciente.
