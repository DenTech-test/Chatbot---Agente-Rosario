# Nodo 17: Insertar turno

- **ID en n8n**: `15f4815e-0afe-4030-9a2a-26c9f30c67e0`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Insertar turno
- **Grupo funcional**: Persistencia del turno
- **Estado**: Productivo

- **Descripción**:
  Inserta el nuevo turno en la tabla `turnos` con estado `confirmado`.

- **Rol en el sistema**:
  Es el punto donde el turno queda oficialmente reservado en base de
  datos, antes de sincronizarlo con Google Calendar.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `hora_inicio`, `hora_fin` — vienen de `Calcular hora_fin` (item
    actual).
  - `cliente_id`, `tratamiento_id`, `dentista_id`, `fecha`, `como_particular`
    — vienen de `Agendar turno` (trigger).

- **Parámetros técnicos**:
  - `schema`: `public`; `table`: `turnos`; `operation`: `insert (valor por defecto; no aparece explícito)`.
  - `columns.mappingMode`: `defineBelow`; `matchingColumns`: ["id"].
  - `columns.value` completo:

```json
{
  "recordatorio_24h_enviado": false,
  "recordatorio_2h_enviado": false,
  "cliente_id": "={{$('Agendar turno').item.json.cliente_id}}",
  "tratamiento_id": "={{$('Agendar turno').item.json.tratamiento_id}}",
  "dentista_id": "={{$('Agendar turno').item.json.dentista_id}}",
  "fecha": "={{$('Agendar turno').item.json.fecha}}",
  "hora_inicio": "={{$json.hora_inicio}}",
  "hora_fin": "={{$json.hora_fin}}",
  "estado": "confirmado",
  "modificado_por": "paciente",
  "obra_social": "={{ $('Agendar turno').item.json.como_particular === 'true' ? 'particular' : null }}"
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
  - `columns.schema` también tiene `obra_social` (`string`, `removed: false`, mapeada arriba) y `obra_social_numero` (`string`, `removed: true`, no se escribe); `id` figura con `removed: true`.
  - `attemptToConvertTypes`: `false`; `convertFieldsToString`: `false`; `options`: `{}`.

- **Expresiones clave**:
  - `{{$('Agendar turno').item.json.cliente_id}}`, `.tratamiento_id`,
    `.dentista_id`, `.fecha` → datos del trigger original.
  - `{{$json.hora_inicio}}`, `{{$json.hora_fin}}` → salida de `Calcular
    hora_fin`.
  - `{{ $('Agendar turno').item.json.como_particular === 'true' ? 'particular' : null }}` → `'particular'` si el paciente eligió venir como particular; `NULL` si no.

- **Comportamiento**:
  Como no se pasa `id` para matchear, siempre inserta una fila nueva (no
  actualiza una existente) — esta es la ruta "sin turno error previo"; la
  ruta de reintento (nodos 05-08) evita llegar hasta acá cuando ya existe
  una fila reutilizable. `google_event_id` queda `NULL` hasta que
  "Sincronizar turno con Calendar" lo complete.

- **Salidas**:
  - Fila insertada en `turnos`, incluyendo el `id` autogenerado.
  - Va a `Preparar id para sync`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Calcular hora_fin`
  - Nodo(s) siguiente(s): `Preparar id para sync`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  - `modificado_por = 'paciente'`: atribuye el agendado a quien lo pidió (paciente).
  - `obra_social`: solo se escribe `'particular'` cuando `como_particular` es `'true'`; en otro caso queda `NULL` (no se copia la obra social del paciente al turno).
  Entre `Revalidar slot libre` (nodo 02) y este insert hay una ventana de
  tiempo (varias queries en el medio) en la que otra ejecución concurrente
  podría reservar el mismo horario — no hay constraint único en base de
  datos que lo bloquee a nivel DB, la protección es solo a nivel
  aplicación.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; actualizada la conexión de
    salida (antes iba a `Buscar calendario del dentista`, hoy va a
    `Preparar id para sync`); agregada nota de `modificado_por` pendiente.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
  - 2026-11-11: cotejado con n8n-nativo (versión `1a17130e-644e-4dce-b275-ae81dacc5f9c`, `updatedAt` `2026-11-01T18:33:59.603Z`, publicado = borrador): nueva columna `obra_social` en `columns.value` (`'particular'` o `NULL` según `como_particular`) y `obra_social_numero` en el esquema como `removed: true`. Resto sin cambios.
