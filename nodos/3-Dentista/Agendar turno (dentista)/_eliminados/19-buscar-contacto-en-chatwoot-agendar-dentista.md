# Nodo 19: Buscar contacto en Chatwoot (agendar dentista)

- **ID en n8n**: `f8b2e1f7-9003-4d78-b610-a7d049312f01`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, GET)
- **Nombre visible**: Buscar contacto en Chatwoot (agendar dentista)
- **Grupo funcional**: Aviso al paciente — búsqueda de contacto en Chatwoot
- **Estado**: Productivo.

- **Descripción**:
  Busca el contacto de Chatwoot del paciente por su teléfono.

- **Rol en el sistema**:
  Paso previo obligatorio para poder mandar el aviso por la API de
  conversaciones de Chatwoot — hace falta el `contact.id` para buscar sus
  conversaciones. Mismo patrón que el nodo homónimo de "Detectar turnos
  afectados".

- **Credenciales**:
  - `Header Auth - Agente (chatwoot admin)` (id `Go0HhtlskCjSC2sV`).

- **Entradas**: `{ telefono_paciente, nombre_paciente, nombre_dentista }`. Viene de: `Traer datos de contacto`.

- **Parámetros técnicos**:
  - Method: `GET`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ $('Traer datos de contacto').item.json.telefono_paciente }}`.
  - Authentication: `Generic Credential Type` → `Header Auth`.

- **Expresiones clave**:
  - `$('Traer datos de contacto').item.json.telefono_paciente` → teléfono a buscar.

- **Comportamiento**: Devuelve la lista de contactos que matchean ese teléfono.

- **Salidas**: `{ payload: [{ id, ... }] }`. Va a: `Buscar conversación vigente (agendar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer datos de contacto`.
  - Nodo(s) siguiente(s): `Buscar conversación vigente (agendar dentista)`.

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`; sin `retryOnFail` ni `alwaysOutputData`.
  Una falla continúa por la salida regular: el aviso es secundario y el turno ya
  está agendado y sincronizado. No se transforma la confirmación en error.

- **Notas / gotchas**:
  - El `account_id` va fijo en `1` en la URL, no como input parametrizado —
    es la única cuenta de Chatwoot del proyecto (decisión 4 de
    `today's plan/notificacion-acciones-dentista.md`).
  - No hay guarda si `payload` viene vacío (el paciente nunca escribió en
    Chatwoot): el nodo siguiente asume `payload[0].id` existe.

- **Historial de cambios**:
  - 2026-09-12: nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-06 (tanda 1): Cadena de aviso completa con `onError: continueRegularOutput` (nodos 18-23). Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
