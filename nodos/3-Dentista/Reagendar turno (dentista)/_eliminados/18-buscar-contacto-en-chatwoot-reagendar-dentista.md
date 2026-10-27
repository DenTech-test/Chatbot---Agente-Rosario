# Nodo 18: Buscar contacto en Chatwoot (reagendar dentista)

- **ID en n8n**: `33913550-527b-4471-bc0a-67ca94d1670f`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5, GET)
- **Nombre visible**: Buscar contacto en Chatwoot (reagendar dentista)
- **Grupo funcional**: Aviso al paciente — búsqueda de contacto en Chatwoot
- **Estado**: Productivo.

- **Descripción**:
  Busca el contacto de Chatwoot del paciente por su teléfono.

- **Rol en el sistema**:
  Primer paso de la cadena de aviso al paciente (Función 3 de
  `today's plan/notificacion-acciones-dentista.md`).

- **Credenciales**:
  - `Header Auth - Agente (chatwoot admin)` (id `Go0HhtlskCjSC2sV`).

- **Entradas**: ítem de `Cerrar renegociación si corresponde` (rama true, en paralelo con
  `Responder éxito`). Viene de: `Cerrar renegociación si corresponde`.

- **Parámetros técnicos**:
  - Method: `GET`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ $('Traer turno').item.json.telefono_paciente }}`.
  - Authentication: `Generic Credential Type` → `Header Auth`.

- **Expresiones clave**:
  - `$('Traer turno').item.json.telefono_paciente` → teléfono a buscar.

- **Comportamiento**: Devuelve la lista de contactos que matchean ese teléfono.

- **Salidas**: `{ payload: [{ id, ... }] }`. Va a: `Buscar conversación vigente (reagendar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Cerrar renegociación si corresponde` | `main` / 0 | `Buscar contacto en Chatwoot (reagendar dentista)` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar contacto en Chatwoot (reagendar dentista)` | `main` / 0 | `Buscar conversación vigente (reagendar dentista)` / 0 |


- **Manejo de errores (configuración)**:
  - `onError: continueRegularOutput`: si falla la búsqueda en Chatwoot, continúa por la salida regular para que el aviso no detenga el workflow después de cambiar el turno. Sin reintentos configurados.

- **Notas / gotchas**: `account_id` fijo en `1`. Mismo patrón que "Agendar
  turno (dentista)"/"Cancelar turno (dentista)".

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-08: publicado `onError: continueRegularOutput` para la búsqueda del aviso al paciente.

- 2026-10-12: conexiones de la tanda-renegociacion verificadas contra publicado (`updatedAt` 2026-10-11T22:30:40.784Z). Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.
