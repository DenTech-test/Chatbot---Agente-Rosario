# Nodo 17: Responder turno ya pasado

- **ID en n8n**: `b42e583f-c4a6-4902-a694-bbe34007dec2`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder turno ya pasado
- **Grupo funcional**: Validación de titularidad del turno — respuesta de error
- **Estado**: Productivo

- **Descripción**:
  Arma la respuesta de error para cuando el turno a reagendar ya pasó.

- **Rol en el sistema**:
  Es el mensaje de salida cuando `¿Turno es futuro?` da `false` — le
  ofrece al paciente agendar un turno nuevo en vez de "mover" uno que ya
  sucedió.

- **Credenciales**:
  N/A

- **Entradas**:
  - `fecha`, `hora_inicio` (de `Traer turno`) — viene de `¿Turno es
    futuro?` (rama false).

- **Parámetros técnicos**:
  - Assignment: `mensaje` (string) = `=Ese turno ya pasó (era el {{
    $('Traer turno').item.json.fecha.slice(0,10) }} a las {{
    $('Traer turno').item.json.hora_inicio }}). No lo puedo mover — si
    querés, te agendo uno nuevo para otro horario.`

- **Expresiones clave**:
  - `$('Traer turno').item.json.fecha.slice(0,10)` → toma solo la parte
    `YYYY-MM-DD` de `fecha`.
  - `$('Traer turno').item.json.hora_inicio` → hora original del turno.

- **Comportamiento**:
  Arma un mensaje dinámico citando la fecha y hora original del turno.

- **Salidas**:
  - `{ mensaje: string }`
  - Nodo terminal (no tiene salida conectada).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Turno es futuro?` (rama false)
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A

- **Notas / gotchas**:
  No incluye el campo `disponible` (a diferencia de `horario no
  disponible` y `Edit Fields`, que sí lo tienen) — otra pequeña
  inconsistencia de formato entre las ramas de error del flujo.
  Depende del mismo gotcha de zona horaria que `¿Turno es futuro?` (nodo
  04): puede mostrarse para un turno que en realidad todavía no pasó.

- **Historial de cambios**:
  - Fecha no registrada: nodo creado junto con `¿Turno es futuro?`.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
