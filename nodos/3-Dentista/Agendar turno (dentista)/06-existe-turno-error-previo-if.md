# Nodo 06: ¿existe turno error previo?

- **ID en n8n**: `cd86e75b-9789-4325-ae03-de1c73dc77cc`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿existe turno error previo? (minúscula — nombre real del nodo en n8n, se copia tal cual)
- **Grupo funcional**: Bifurcación fila `error` reutilizable / insertar fila nueva
- **Estado**: Productivo.

- **Descripción**:
  Evalúa si `Buscar turno error existente` encontró una fila reutilizable.

- **Rol en el sistema**:
  Decide si el flujo reactiva una fila `error` existente o inserta un turno
  nuevo desde cero — mismo patrón que "Agendar turno" (paciente).

- **Credenciales**: N/A.

- **Entradas**: `{ id }` o `{}`. Viene de: `Buscar turno error existente`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.id }}`
    - Operador: `notEmpty` (single value)

- **Expresiones clave**:
  - `{{ $json.id }}` → vacío si no hay fila `error` reutilizable.

- **Comportamiento**:
  - `true` (hay fila `error`) → `Reactiva turno existente`.
  - `false` (no hay) → `Duración del tratamiento`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar turno error existente`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `id` no vacío | `Reactiva turno existente` |
    | false | `id` vacío | `Duración del tratamiento` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Idéntico en lógica al nodo homónimo de "Agendar turno"
  (paciente), incluido el nombre en minúscula.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
