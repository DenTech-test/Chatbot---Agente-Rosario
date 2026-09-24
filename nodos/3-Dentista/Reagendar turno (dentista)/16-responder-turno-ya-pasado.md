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
  - Assignment: `mensaje` (string) = `=Ese turno ya pasó (era el {{
    $('Traer turno').item.json.fecha.slice(0,10) }} a las {{ $('Traer
    turno').item.json.hora_inicio }}). No lo puedo mover — si querés, te
    agendo uno nuevo para otro horario.`

- **Expresiones clave**:
  - `$('Traer turno').item.json.fecha.slice(0,10)` → recorta la parte de
    fecha (por si `fecha` viniera con hora incluida desde Postgres).
  - `$('Traer turno').item.json.hora_inicio` → hora original del turno.

- **Comportamiento**: Reemplaza el ítem por `{ mensaje: string }`.

- **Salidas**: `{ mensaje: string }`. Nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Turno es futuro?` (rama false).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Sujeto al mismo gotcha de zona horaria que `¿Turno es futuro?`/`Traer
    turno` (nodo 02): un turno de hoy puede caer acá (marcado "ya pasado")
    hasta 3 h antes de la hora real, porque `es_futuro` compara contra
    `now()` sin corregir a hora de {{CIUDAD}}.

- **Historial de cambios**:
  - 2026-08-09 (aprox., fecha exacta no registrada): nodo clonado del
    original "Reagendar turno" (paciente).
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
