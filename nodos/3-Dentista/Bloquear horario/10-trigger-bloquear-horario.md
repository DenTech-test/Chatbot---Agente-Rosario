# Nodo 10: When Executed by Another Workflow (trigger de "Bloquear horario")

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

- **Salidas**: mismo objeto recibido. Va a: `Insertar bloqueo`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Insertar bloqueo`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `fecha_inicio`/`fecha_fin` reemplazaron a un diseño original de una sola
    `fecha` — extendido el 2026-08-08 (antes de armar el nodo en n8n) para
    soportar bloqueos de varios días con horas distintas en los extremos
    (decisión 7bis de `asesor-dentista.md`). `fecha_inicio = fecha_fin`
    cuando es un solo día.
  - Existe un workflow duplicado y viejo, también llamado "Bloquear
    horario" (id `GsDehwDC9UZrV8px`, 1 solo nodo, inactivo, intento suelto
    de 2026-08-08 antes de definir el diseño final). No está conectado a
    nada — Dueño tiene pendiente confirmar si lo borra, no bloquea nada.

- **Historial de cambios**:
  - 2026-08-09: nodo creado con el diseño de rango multi-día ya definido.
