# Nodo 16: Responder turno ya pasado

- **ID en n8n**: `7d493b52-b94d-4f57-8cf8-ebc9aa08ea6d`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder turno ya pasado
- **Grupo funcional**: Manejo de caso "turno ya pasó"
- **Estado**: Productivo.

- **Descripción**:
  Arma la respuesta cuando `¿Turno es futuro?` determina que el turno
  original ya pasó.

- **Rol en el sistema**:
  Le da al `AI Agent` un mensaje claro que además sugiere la alternativa
  (agendar un turno nuevo) en vez de un error genérico.

- **Credenciales**: N/A.

- **Entradas**: ítem de `¿Turno es futuro?` (rama false), con `fecha`/`hora_inicio` de `Traer turno`.

- **Parámetros técnicos**:
  - Assignment: `mensaje` (string) = `=Ese turno ya pasó (era el {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Traer turno').item.json.fecha) }} a las {{ String($('Traer turno').item.json.hora_inicio).slice(0, 5) }}). No lo puedo mover — si querés, te agendo uno nuevo para otro horario.`

- **Expresiones clave**:
  - `(f => { ... timeZone: 'UTC' ... })($('Traer turno').item.json.fecha)` → fecha original en lenguaje natural, leída en UTC.
  - `String($('Traer turno').item.json.hora_inicio).slice(0, 5)` → hora original `HH:MM`.

- **Comportamiento**: Reemplaza el ítem por `{ mensaje: string }`.

- **Salidas**: `{ mensaje: string }`. Nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Turno es futuro?` (rama false).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Fecha en lenguaje natural (fecha-en-avisos)**: antes citaba
    `fecha.slice(0,10)` (`AAAA-MM-DD`) y la hora cruda. Ahora dice, por
    ejemplo, "era el martes 6 de octubre a las 11:00". **Lee la fecha en UTC
    (`timeZone: 'UTC'`) sin convertirla a hora de Argentina**: `fecha` es un
    `date` que n8n entrega como Date a medianoche UTC y convertirla a UTC-3
    daría el día anterior. **Acepta Date o texto `AAAA-MM-DD`** (si es string
    usa `slice(0, 10)`); si no se puede interpretar devuelve el valor crudo.
  - Hasta el 2026-09-26, un turno de hoy podía caer acá hasta 3 h antes
    de la hora real (zona horaria). Ya no: `es_futuro` se calcula en hora
    de {{CIUDAD}} (ver `Traer turno`, nodo 02).

- **Historial de cambios**:
  - 2026-08-09 (aprox., fecha exacta no registrada): nodo clonado del
    original "Reagendar turno" (paciente).
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-03 (fecha-en-avisos): fecha en lenguaje natural y hora `HH:MM` en el texto. Verificado contra n8n (updatedAt 2026-10-03T02:28:55.144Z).
