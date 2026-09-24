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

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:54:36.622Z); renumerada de 23 a 03; corregida la rama
    `true` — la nota vieja decía que iba directo a "Revalidar slot libre",
    pero en n8n hoy pasa primero por `¿Turno es futuro?` (nodo agregado
    después de que se escribió la nota original); actualizado el campo
    "Entradas" con el shape real (que creció).
