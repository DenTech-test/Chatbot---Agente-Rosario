# Nodo 03: If: ¿turno existe? (Reagendar turno (dentista))

- **ID en n8n**: `6fe0380a-5a81-4532-bf17-dbc49b45615d`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿turno existe?
- **Grupo funcional**: Bifurcación turno-encontrado / turno-no-encontrado
- **Estado**: Productivo.

- **Descripción**:
  Evalúa si `Traer turno` devolvió una fila (turno encontrado y autorizado).

- **Rol en el sistema**:
  Mismo rol que el `If` de "Cancelar turno (dentista)" — corta el flujo
  antes de intentar revalidar disponibilidad o actualizar un turno que no
  existe/no es del dentista que pide reagendar.

- **Credenciales**: N/A.

- **Entradas**: `{ id, fecha, hora_inicio, hora_fin, dentista_id, cliente_id, tratamiento_id, google_event_id, google_calendar_id, nombre_dentista, telefono_paciente, nombre_paciente, es_futuro }` (0 o 1 fila). Viene de: `Traer turno`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.dentista_id }}`
    - Operador: `notEmpty` (string, single value)

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → vacío si `Traer turno` no devolvió filas.

- **Comportamiento**:
  - `true` (turno encontrado) → `¿Turno es futuro?`.
  - `false` (turno no encontrado/no autorizado) → `Edit Fields`.
  - **En la práctica, la rama false casi nunca se ejecuta**: `Traer turno`
    (nodo 02) no tiene `alwaysOutputData`, así que cuando el turno no
    existe/no es del dentista/no está confirmado, ese nodo no emite ningún
    ítem — este `If` directamente no corre, y el sub-workflow se corta en
    `Traer turno` sin devolver nada (patrón de "sub-workflow sin
    respuesta"). Ver "Notas / gotchas" y `02-traer-turno.md`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer turno`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `dentista_id` no vacío | `¿Turno es futuro?` |
    | false | `dentista_id` vacío | `Edit Fields` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Mismo patrón que el `If` (sin nombre distintivo) de "Cancelar turno
    (dentista)" — acá sí tiene un nombre descriptivo (`If: ¿turno existe?`),
    heredado del workflow original de pacientes.
  - **La rama false es en gran medida código muerto**: existe para el caso
    "turno no encontrado", pero sin `alwaysOutputData` en `Traer turno` ese
    caso nunca llega a este `If` — el sub-workflow ya cortó antes. Mismo
    patrón que "Reagendar turno" (paciente). Ver
    `today's plan/hallazgos-documentacion.md`, tema 1.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:54:36.622Z); renumerada de 23 a 03; corregida la rama
    `true` — la nota vieja decía que iba directo a "Revalidar slot libre",
    pero en n8n hoy pasa primero por `¿Turno es futuro?` (nodo agregado
    después de que se escribió la nota original); actualizado el campo
    "Entradas" con el shape real (que creció).
  - 2026-09-25 (L9b): agregado el mismo gotcha que el L5b aplicó a
    "Reagendar turno" (paciente) — con 0 filas `Traer turno` no emite ítem,
    este `If` no corre, y en la práctica la rama false no se usa.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
