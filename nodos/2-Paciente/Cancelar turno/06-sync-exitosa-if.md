# Nodo 06: ¿Sync exitosa?

- **ID en n8n**: `3729f604-15f2-4f0b-80f2-151e5d719781`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Sync exitosa?
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Bifurca según si el borrado del evento en Google Calendar salió bien.

- **Rol en el sistema**:
  Decide si solo se responde éxito, o si además hay que avisarle a Dueño
  por Telegram que el evento no se pudo borrar.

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
  En ambas ramas se responde "cancelación confirmada" al paciente — la
  cancelación en base de datos ya es un hecho consumado en el nodo 04, sin
  importar qué pase con Calendar. La única diferencia es que la rama
  `false` además dispara un aviso interno.

- **Salidas**:
  - Sin transformar el item, solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Sincronizar turno con Calendar'`
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `sync_exitosa == true` | `Responder cancelación confirmada` |
    | Output 1 (false) | `sync_exitosa == false` | `Responder cancelación confirmada` **y** `Avisar fallo de borrado en Calendar` |

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  A diferencia de "Agendar turno" y "Reagendar turno" (donde un fallo de
  sync cambia la respuesta al paciente), acá el paciente siempre recibe
  "turno cancelado" — tiene sentido: el turno efectivamente está cancelado
  en base de datos; lo único que puede fallar es la limpieza del evento en
  el calendario del dentista, que es un problema interno, no del paciente.

- **Historial de cambios**:
  - Fecha no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
