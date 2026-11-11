# Nodo 04: Update rows in a table (Cancelar turno (dentista))

- **ID en n8n**: `f9fdcb58-1d40-4f1b-9ad2-421b79d84557`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `operation: update`)
- **Nombre visible**: Update rows in a table
- **Grupo funcional**: Persistencia de la cancelación
- **Estado**: Productivo.

- **Descripción**:
  Actualiza el turno a `estado = 'cancelado'`.

- **Rol en el sistema**:
  Es la escritura real que efectiviza la cancelación en `turnos` — libera el
  horario para que `Consultar disponibilidad` vuelva a ofrecerlo. Es
  irreversible: a partir de acá no hay ningún nodo que "revierta" la
  cancelación (decisión 3 de `today's plan/notificacion-acciones-dentista.md`).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ id, dentista_id, cliente_id, tratamiento_id, fecha, hora_inicio, google_event_id, google_calendar_id, nombre_dentista, telefono_paciente, nombre_paciente, idioma_paciente }` (de `Traer turno`, vía la rama `true` de `If`).
  - Viene de: `If` (rama true).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - `schema`: `public`; `table`: `turnos`; `operation`: `update`.
  - `columns.mappingMode`: `defineBelow`; `matchingColumns`: ["id"].
  - `columns.value` completo:

```json
{
  "id": "={{ $('When Executed by Another Workflow').item.json.turno_id }}",
  "estado": "cancelado",
  "modificado_por": "dentista"
}
```

  - Entrada de `modificado_por` en `columns.schema`:

```json
{
  "id": "modificado_por",
  "displayName": "modificado_por",
  "required": false,
  "defaultMatch": false,
  "display": true,
  "type": "string",
  "canBeUsedToMatch": true,
  "removed": false
}
```

  - La columna se incluye en el esquema guardado y en el mapeo para que n8n la reconozca al escribir.
  - `attemptToConvertTypes`: `false`; `convertFieldsToString`: `false`; `options`: `{}`.

- **Expresiones clave**:
  - `{{ $('When Executed by Another Workflow').item.json.turno_id }}` →
    referencia directa al trigger.

- **Comportamiento**: Actualiza `estado` y `modificado_por` de la fila con ese `id`.

- **Salidas**: `{ success: true }` → `Cerrar renegociación (cancelar dentista)`. Ese nodo va en serie antes de `Call 'Sincronizar turno con Calendar'`; el aviso al paciente viene después, ya en serie (ver `05-call-sincronizar-turno-con-calendar.md`).

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `If` | `main` / 0 | `Update rows in a table` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Update rows in a table` | `main` / 0 | `Cerrar renegociación (cancelar dentista)` / 0 |


- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - `modificado_por = 'dentista'`: atribuye el cancelado a quien lo pidió (dentista).
  - A diferencia del nodo homónimo del "Cancelar turno" original (que
    conectaba directo a un único `Borrar turno en Google Calendar`, HTTP
    DELETE), este ahora pasa primero por `Cerrar renegociación (cancelar dentista)`; después todo corre **en serie**: sincronización
    con Calendar (vía sub-workflow compartido), `¿Sync exitosa?` y el aviso al paciente. El
    aviso se prepara en las dos ramas de `¿Sync exitosa?` (si Calendar falla, antes pasa por el
    Telegram a Dueño), así que al paciente siempre se le avisa la cancelación (ya es un hecho
    en base), aunque el borrado del evento de Calendar falle. (Desde el 2026-10-21 ya no hay
    ramas en paralelo: ver el historial.)

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-12/16 (aprox.): recableado — antes iba directo a `Borrar turno en
    Google Calendar` (HTTP DELETE), ahora dispara en paralelo `Call
    'Sincronizar turno con Calendar'` y la cadena de aviso al paciente
    (`today's plan/notificacion-acciones-dentista.md`, Función 2).
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:57:50.479Z); renumerada de 18 a 04; reescrita la sección
    "Salidas"/"Conexiones" (la nota vieja decía que iba a "Borrar turno en
    Google Calendar", que ya no existe).
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.

- 2026-10-12: conexiones de la tanda-renegociacion verificadas contra publicado (`updatedAt` 2026-10-11T22:30:41.586Z). Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:51.241Z`.
  - 2026-11-09: texto de "Notas / gotchas" y "Salidas" corregido (decía dos ramas en paralelo; el cableado en serie existe desde W6, 2026-10-21). Parámetros y conexión sin cambios; cotejado con n8n-nativo, versión `49f5a56f-5cfd-44e9-a1d4-30987974fa5f`, `updatedAt` `2026-11-09T19:32:34.722Z`.
