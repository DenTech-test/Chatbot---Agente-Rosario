# Nodo 10: Buscar contacto en Chatwoot (cancelar dentista)

- **ID en n8n**: `d102096d-0dd7-4c34-acf3-78b779495d61`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, GET)
- **Nombre visible**: Buscar contacto en Chatwoot (cancelar dentista)
- **Grupo funcional**: Aviso al paciente — búsqueda de contacto en Chatwoot
- **Estado**: Productivo.

- **Descripción**:
  Busca el contacto de Chatwoot del paciente por su teléfono.

- **Rol en el sistema**:
  Primer paso de la cadena de aviso al paciente (Función 2 de
  `today's plan/notificacion-acciones-dentista.md`) — corre en paralelo a
  `Call 'Sincronizar turno con Calendar'`, sin esperarlo.

- **Credenciales**:
  - `Header Auth - Agente (chatwoot admin)` (id `Go0HhtlskCjSC2sV`).

- **Entradas**: ítem de `Traer turno` (vía `Update rows in a table`). Viene
  de: `Update rows in a table` (en paralelo con `Call 'Sincronizar turno con
  Calendar'`).

- **Parámetros técnicos**:
  - Method: `GET`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ $('Traer turno').item.json.telefono_paciente }}`.
  - Authentication: `Generic Credential Type` → `Header Auth`.

- **Expresiones clave**:
  - `$('Traer turno').item.json.telefono_paciente` → teléfono a buscar.

- **Comportamiento**: Devuelve la lista de contactos que matchean ese teléfono.

- **Salidas**: `{ payload: [{ id, ... }] }`. Va a: `Buscar conversación vigente (cancelar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Cerrar renegociación (cancelar dentista)` | `main` / 0 | `Buscar contacto en Chatwoot (cancelar dentista)` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar contacto en Chatwoot (cancelar dentista)` | `main` / 0 | `Buscar conversación vigente (cancelar dentista)` / 0 |


- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`: si falla la búsqueda en Chatwoot, continúa por la salida regular para que el aviso no detenga el workflow después de cambiar el turno. Sin reintentos configurados.

- **Notas / gotchas**: `account_id` fijo en `1` en la URL (decisión 4 de
  `notificacion-acciones-dentista.md`). Mismo patrón que el nodo homónimo de
  "Agendar turno (dentista)" y "Reagendar turno (dentista)".

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: publicado `onError: continueRegularOutput` para la búsqueda del aviso al paciente.

- 2026-10-12: conexiones de la tanda-renegociacion verificadas contra publicado (`updatedAt` 2026-10-11T22:30:41.586Z). Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno.
