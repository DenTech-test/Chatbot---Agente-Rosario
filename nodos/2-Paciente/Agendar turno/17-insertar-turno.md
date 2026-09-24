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
  - `cliente_id`, `tratamiento_id`, `dentista_id`, `fecha` — vienen de
    `Agendar turno` (trigger).

- **Parámetros técnicos**:
  - Operation: Insert/Update (upsert), tabla `turnos`, matching column
    `id`.
  - Columnas asignadas: `cliente_id`, `tratamiento_id`, `dentista_id`,
    `fecha`, `hora_inicio`, `hora_fin`, `estado = "confirmado"`,
    `recordatorio_24h_enviado = false`, `recordatorio_2h_enviado = false`.

- **Expresiones clave**:
  - `{{$('Agendar turno').item.json.cliente_id}}`, `.tratamiento_id`,
    `.dentista_id`, `.fecha` → datos del trigger original.
  - `{{$json.hora_inicio}}`, `{{$json.hora_fin}}` → salida de `Calcular
    hora_fin`.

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
  N/A (comportamiento por defecto de n8n). **No completa `modificado_por`**
  (pendiente de `today's plan/historial-de-turnos.md`, paso 4 — el valor
  esperado para este workflow sería `paciente`).

- **Notas / gotchas**:
  Entre `Revalidar slot libre` (nodo 02) y este insert hay una ventana de
  tiempo (varias queries en el medio) en la que otra ejecución concurrente
  podría reservar el mismo horario — no hay constraint único en base de
  datos que lo bloquee a nivel DB, la protección es solo a nivel
  aplicación.
  No completa la columna `modificado_por` — ver "Manejo de errores" arriba.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; actualizada la conexión de
    salida (antes iba a `Buscar calendario del dentista`, hoy va a
    `Preparar id para sync`); agregada nota de `modificado_por` pendiente.
