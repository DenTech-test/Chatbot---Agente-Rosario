# Nodo 17: If (Cancelar turno (dentista))

- **ID en n8n**: `50930151-0ebf-4299-b6ac-4dcb6dd60137`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If
- **Grupo funcional**: Bifurcación turno-encontrado / turno-no-encontrado
- **Estado**: Productivo.

- **Descripción**:
  Evalúa si `Traer turno` devolvió una fila (turno encontrado y autorizado)
  o ninguna.

- **Rol en el sistema**:
  Evita que el resto del workflow (update + borrado en Google Calendar) se
  ejecute sobre un ítem vacío cuando el turno no existe o no pertenece al
  dentista que pide cancelar.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ dentista_id, google_event_id, google_calendar_id }` (0 o 1 fila).
  - Viene de: `Traer turno`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.dentista_id }}`
    - Operador: `notEmpty` (string, single value)

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → si `Traer turno` no devolvió filas, este
    campo no existe en el ítem y la condición evalúa `false`.

- **Comportamiento**:
  - `true` (turno encontrado) → `Update rows in a table`.
  - `false` (turno no encontrado o no autorizado) → `Edit Fields`.

- **Salidas**: mismo ítem de entrada, sin transformar, por la rama que corresponda.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer turno`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `dentista_id` no vacío (turno encontrado) | `Update rows in a table` |
    | false | `dentista_id` vacío (turno no encontrado/no autorizado) | `Edit Fields` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - No estaba explícitamente descripto en el plan original de
    `asesor-dentista.md` (que solo mencionaba "If, Update rows, Borrar en
    Google Calendar: idéntico al original, sin cambios de lógica") —
    confirmado contra el workflow real en n8n que sí existe, con el mismo
    patrón que el resto de los workflows de turnos del proyecto
    (turno-no-encontrado → mensaje, sin tocar Google Calendar).

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original "Cancelar turno".
