# Nodo 23: If: ¿turno existe? (Reagendar turno (dentista))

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

- **Entradas**: `{ dentista_id, tratamiento_id, google_event_id, google_calendar_id }` (0 o 1 fila). Viene de: `Traer turno`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.dentista_id }}`
    - Operador: `notEmpty` (string, single value)

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → vacío si `Traer turno` no devolvió filas.

- **Comportamiento**:
  - `true` (turno encontrado) → `Revalidar slot libre`.
  - `false` (turno no encontrado/no autorizado) → `Edit Fields`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer turno`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `dentista_id` no vacío | `Revalidar slot libre` |
    | false | `dentista_id` vacío | `Edit Fields` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Mismo patrón que el `If` (sin nombre distintivo) de "Cancelar turno
    (dentista)" — acá sí tiene un nombre descriptivo (`If: ¿turno existe?`),
    heredado del workflow original de pacientes.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
