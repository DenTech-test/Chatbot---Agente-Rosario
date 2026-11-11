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
  - Assignment: `mensaje` (string) = `=Ese turno ya pasó (era el {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Traer turno').item.json.fecha) }} a las {{ String($('Traer turno').item.json.hora_inicio).slice(0, 5) }}). No lo puedo mover — si querés, te agendo uno nuevo para otro horario.`

- **Expresiones clave**:
  - `(f => { ... timeZone: 'UTC' ... })($('Traer turno').item.json.fecha)` → fecha original en lenguaje natural, leída en UTC.
  - `String($('Traer turno').item.json.hora_inicio).slice(0, 5)` → hora original `HH:MM`.

- **Comportamiento**:
  Arma un mensaje dinámico citando la fecha (en lenguaje natural) y la hora original del turno.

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
  **Fecha en lenguaje natural (fecha-en-avisos)**: antes citaba
  `fecha.slice(0,10)` (`AAAA-MM-DD`) y la hora cruda. Ahora dice, por
  ejemplo, "era el martes 6 de octubre a las 11:00". **Lee la fecha en UTC
  (`timeZone: 'UTC'`) sin convertirla a hora de Argentina**: `fecha` es un
  `date` que n8n entrega como Date a medianoche UTC y convertirla a UTC-3
  daría el día anterior. **Acepta Date o texto `AAAA-MM-DD`** (si es string
  usa `slice(0, 10)`); si no se puede interpretar devuelve el valor crudo.
  Depende del mismo gotcha de zona horaria que `¿Turno es futuro?` (nodo
  04): puede mostrarse para un turno que en realidad todavía no pasó.

- **Historial de cambios**:
  - Fecha no registrada: nodo creado junto con `¿Turno es futuro?`.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-10-03 (fecha-en-avisos): fecha en lenguaje natural y hora `HH:MM` en el texto. Verificado contra n8n (updatedAt 2026-10-03T02:29:03.808Z).
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); sin cambios.
