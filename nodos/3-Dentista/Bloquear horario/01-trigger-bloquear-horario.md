# Nodo 01: When Executed by Another Workflow (trigger de "Bloquear horario")

- **ID en n8n**: `71a5ddd3-b7d0-433b-a03c-48e4d27f99dd`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Punto de entrada del sub-workflow de bloqueo de agenda
- **Estado**: Productivo

- **Descripción**:
  Recibe el rango de fecha(s)/hora(s) a bloquear, invocado por `Call
  'Bloquear horario'` desde "Asesor dentista".

- **Rol en el sistema**:
  Frontera de entrada del sub-workflow — sin él no habría forma de invocarlo
  como tool.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ dentista_id: number, fecha_inicio: string, fecha_fin: string, hora_inicio?: string, hora_fin?: string, motivo?: string }`.
  - Viene de: `Call 'Bloquear horario'` en "Asesor dentista".

- **Parámetros técnicos**:
  - Workflow Inputs → Values, 6 campos: `dentista_id` (Number),
    `fecha_inicio` (String), `fecha_fin` (String), `hora_inicio` (String,
    opcional), `hora_fin` (String, opcional), `motivo` (String, opcional).

- **Expresiones clave**: N/A.

- **Comportamiento**: Pasa los 6 campos tal cual al siguiente nodo.

- **Salidas**: mismo objeto recibido. Va a: `Chequear bloqueo existente`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Chequear bloqueo existente`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `fecha_inicio`/`fecha_fin` reemplazaron a un diseño original de una sola
    `fecha` — extendido el 2026-08-08 (antes de armar el nodo en n8n) para
    soportar bloqueos de varios días con horas distintas en los extremos
    (decisión 7bis de `asesor-dentista.md`). `fecha_inicio = fecha_fin`
    cuando es un solo día.
  - La nota anterior (movida por el L0) mencionaba un workflow duplicado y
    viejo, también llamado "Bloquear horario" (id `GsDehwDC9UZrV8px`, 1 solo
    nodo, inactivo, intento suelto de 2026-08-08 antes de definir el diseño
    final). Confirmado el 24/09 con `n8n_get_workflow` sobre ese ID: **ya no
    existe** (`404 Not Found`) — se borró en algún momento no registrado en
    ningún plan del repo. Dato corregido en esta revisión.

- **Historial de cambios**:
  - 2026-08-09: nodo creado con el diseño de rango multi-día ya definido.
  - 2026-09-24 (L5, renumerada de 10 a 01): nota revisada contra n8n
    (updatedAt 2026-09-11T23:19:35.699Z). Conexión de salida corregida:
    ya no va directo a `Insertar bloqueo`, sino a `Chequear bloqueo
    existente` (nodo nuevo agregado por
    `today's plan/plan maestro de mejora/cobertura-parcial-bloqueo.md`, que
    reescribió todo el tramo de inserción para soportar cobertura parcial de
    rangos). Los 6 campos de entrada, sin cambios. Corregido además el dato
    del workflow duplicado `GsDehwDC9UZrV8px`: confirmado que ya no existe en
    n8n (ver "Notas / gotchas").
