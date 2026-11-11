# Nodo 03: ¿Slot libre?

- **ID en n8n**: `d84d9947-3b0c-44fa-b495-423634eb67a1`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Slot libre?
- **Grupo funcional**: Bifurcación slot-libre / slot-ocupado
- **Estado**: Productivo.

- **Descripción**:
  Evalúa el resultado de `Revalidar slot libre`.

- **Rol en el sistema**:
  Corta el flujo temprano si el horario ya no está disponible, antes de
  intentar buscar reintentos previos o insertar nada.

- **Credenciales**: N/A.

- **Entradas**: `{ ocupado: boolean }`. Viene de: `Revalidar slot libre`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{$json.ocupado}}`
    - Operador: `true` (boolean, single value)

- **Expresiones clave**:
  - `{{$json.ocupado}}` → `true` si ya hay un turno confirmado en esa fecha/hora o si la hora pedida ya pasó (desde 2026-11-09, ver `02-revalidar-slot-libre.md`).

- **Comportamiento**:
  - `true` (ocupado) → `Responder no dispobible`.
  - `false` (libre) → `Buscar turno error existente`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Revalidar slot libre`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `ocupado == true` | `Responder no dispobible` |
    | false | `ocupado == false` | `Buscar turno error existente` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Idéntico en lógica al nodo homónimo de "Agendar turno" (paciente).

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
