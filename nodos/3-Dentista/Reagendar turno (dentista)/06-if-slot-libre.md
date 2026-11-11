# Nodo 06: If: ¿Slot libre?

- **ID en n8n**: `d04c3c84-f507-4456-8532-18dc14fe6265`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿Slot libre?
- **Grupo funcional**: Bifurcación slot-libre / slot-ocupado
- **Estado**: Productivo.

- **Descripción**:
  Evalúa el resultado de `Revalidar slot libre` para decidir si sigue
  adelante con el reagendado o corta con un mensaje de "horario no disponible".

- **Rol en el sistema**:
  Es el punto donde se aplica la revalidación de último momento — si el
  horario se ocupó entre que el `AI Agent` lo chequeó y esta ejecución, acá
  se corta antes de escribir el cambio.

- **Credenciales**: N/A.

- **Entradas**: `{ ocupado: boolean }`. Viene de: `Revalidar slot libre`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.ocupado }}`
    - Operador: `true` (boolean, single value)

- **Expresiones clave**:
  - `{{ $json.ocupado }}` → `true` si ya hay otro turno confirmado en esa fecha/hora.

- **Comportamiento**:
  - `true` (ocupado) → `horario no disponible`.
  - `false` (libre) → `Duración del tratamiento`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Revalidar slot libre`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `ocupado == true` | `horario no disponible` |
    | false | `ocupado == false` | `Duración del tratamiento` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: desde el 2026-11-09 `ocupado: true` también llega cuando la hora nueva ya pasó (la query de `Revalidar slot libre` lo suma con un `OR`); este If no distingue el motivo y ambos casos van a `horario no disponible`.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt 2026-09-16T22:54:36.622Z); renumerada de 26 a 06; sin cambios de contenido.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-11-09: el nodo no cambió (condición, conexiones y asignaciones iguales); solo se aclara en gotchas que `ocupado` ahora cubre también la hora pasada. Cotejado con n8n-nativo, `updatedAt` `2026-11-09T19:32:34.996Z`.
