# Nodo 20: Buscar conversación vigente (agendar dentista)

- **ID en n8n**: `f2abe9c3-4568-4c2f-b943-c56634228276`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, GET)
- **Nombre visible**: Buscar conversación vigente (agendar dentista)
- **Grupo funcional**: Aviso al paciente — conversación destino
- **Estado**: Productivo.

- **Descripción**:
  Trae las conversaciones de Chatwoot del contacto encontrado.

- **Rol en el sistema**:
  El mensaje de aviso tiene que mandarse dentro de una conversación
  existente — este nodo trae la lista para que el siguiente elija la más
  reciente.

- **Credenciales**:
  - `Header Auth - Agente (chatwoot admin)` (id `Go0HhtlskCjSC2sV`).

- **Entradas**: `{ payload: [...] }`. Viene de: `Buscar contacto en Chatwoot (agendar dentista)`.

- **Parámetros técnicos**:
  - Method: `GET`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ $json.payload[0].id }}/conversations`.
  - Authentication: `Generic Credential Type` → `Header Auth`.

- **Expresiones clave**:
  - `$json.payload[0].id` → toma el primer contacto encontrado, sin
    desambiguar si hubiera más de uno.

- **Comportamiento**: Devuelve la lista de conversaciones del contacto.

- **Salidas**: `{ payload: [{ id, last_activity_at, ... }] }`. Va a: `Preparar mensaje de agendado`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar contacto en Chatwoot (agendar dentista)`.
  - Nodo(s) siguiente(s): `Preparar mensaje de agendado`.

- **Manejo de errores (configuración)**: N/A por defecto (sin `onError: continue`).

- **Notas / gotchas**: Mismo patrón que el nodo homónimo de "Vencer
  renegociaciones" y de "Cancelar turno (dentista)"/"Reagendar turno
  (dentista)".

- **Historial de cambios**:
  - 2026-09-12: nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
