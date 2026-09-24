# Nodo 10: ¿Sync exitosa?

- **ID en n8n**: `beaebb2d-3d07-421a-8f64-b124be67a81b`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Sync exitosa?
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Bifurca según si la sincronización con Google Calendar salió bien.

- **Rol en el sistema**:
  Decide si el sub-workflow responde éxito al agente o si hay que marcar
  el turno con error y avisar.

- **Credenciales**:
  N/A

- **Entradas**:
  - `{ sync_exitosa: boolean }` — viene de `Call 'Sincronizar turno con
    Calendar'`.

- **Parámetros técnicos**:
  - Condición: `{{ $json.sync_exitosa }}` — operador `true` (boolean,
    single value), case sensitive, type validation strict.

- **Expresiones clave**:
  - `{{ $json.sync_exitosa }}`

- **Comportamiento**:
  Si `sync_exitosa == true`, responde éxito. Si `sync_exitosa == false`,
  marca el turno con `estado = 'error'` y avisa por Telegram.

- **Salidas**:
  - Sin transformar el item, solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Sincronizar turno con Calendar'`
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `sync_exitosa == true` | `Responder éxito` |
    | Output 1 (false) | `sync_exitosa == false` | `Marcar turno con error de sync` |

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  N/A

- **Historial de cambios**:
  - Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
