# Nodo 12: ¿Sync exitosa?

- **ID en n8n**: `e3d346f8-9e40-4474-b8f3-9e66d38b235b`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Sync exitosa?
- **Grupo funcional**: Sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Bifurca según si la sincronización con Google Calendar salió bien.

- **Rol en el sistema**:
  Decide si el sub-workflow cierra la renegociación (si corresponde),
  avisa al dentista y responde éxito, o si hay que revertir el turno a su horario anterior.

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
  Si `sync_exitosa == true`, cierra renegociaciones pendientes de ese
  turno, avisa al dentista (`Call 'Avisar cambio al dentista'`) y responde
  éxito. Si `sync_exitosa == false`, revierte el turno a
  su horario anterior en base de datos y responde error.

- **Salidas**:
  - Sin transformar el item, solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Sincronizar turno con Calendar'`
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `sync_exitosa == true` | `Cerrar renegociación si corresponde` |
    | Output 1 (false) | `sync_exitosa == false` | `Revertir turno a horario anterior` |

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  A diferencia de "Agendar turno" (donde el fallo de sync deja el turno en
  `estado = 'error'` para reintentar), acá el fallo revierte el turno al
  horario que tenía **antes** de este reagendo — porque el turno ya
  existía y estaba confirmado; no tiene sentido dejarlo en `error`.

- **Historial de cambios**:
  - Fecha no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); el If y sus conexiones no cambiaron; Comportamiento y Rol mencionan el aviso al dentista que ahora ocurre en la rama true.
