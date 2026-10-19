# Nodo 04: Update rows in a table

- **ID en n8n**: `66d21f8b-d1f5-448d-9427-86bc316ee919`
- **Workflow / archivo**: `"Cancelar turno"` (`PG4C3sSwatVgIMjx`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Update rows in a table
- **Grupo funcional**: Persistencia de la cancelación
- **Estado**: Productivo

- **Descripción**:
  Marca el turno como `cancelado` en la tabla `turnos`.

- **Rol en el sistema**:
  Es el paso que efectivamente libera el horario en base de datos — a
  partir de acá, el slot vuelve a estar disponible para otros clientes.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id` — viene de `When Executed by Another Workflow` (trigger).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - `schema`: `public`; `table`: `turnos`; `operation`: `update`.
  - `columns.mappingMode`: `defineBelow`; `matchingColumns`: ["id"].
  - `columns.value` completo:

```json
{
  "id": "={{ $('When Executed by Another Workflow').item.json.turno_id }}",
  "estado": "cancelado",
  "modificado_por": "={{ $('When Executed by Another Workflow').item.json.origen || 'paciente' }}"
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
    id del turno, tomado del trigger original (no del item actual, que en
    este punto viene de `If`).

- **Comportamiento**:
  Update de `estado` y `modificado_por` sobre una sola fila, sin tocar `google_event_id` — el turno queda marcado como cancelado pero conserva el
  `google_event_id` hasta que la sincronización con Calendar lo borre.

- **Salidas**:
  - Fila de `turnos` actualizada.
  - Va a `Call 'Sincronizar turno con Calendar'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If` (rama true)
  - Nodo(s) siguiente(s): `Call 'Sincronizar turno con Calendar'`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  - `modificado_por` toma `origen` del trigger y usa `paciente` cuando falta o está vacío. El Cerebro y Cancelar turno (renegociación) conservan ese valor por defecto; solo Vencer renegociaciones envía `sistema` para atribuir la cancelación automática.
  No borra ni actualiza `google_event_id` a `NULL` — si el turno se
  vuelve a reactivar en el futuro por algún proceso, quedaría con un
  `google_event_id` apuntando a un evento que "Sincronizar turno con
  Calendar" debería haber borrado.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-15T23:20:09.302Z);
    movida a `nodos/2-Paciente/Cancelar turno/`; actualizada la conexión
    de salida (antes iba directo a `Borrar turno en Google Calendar`, hoy
    va a `Call 'Sincronizar turno con Calendar'`); agregada nota de
    `modificado_por` pendiente.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
