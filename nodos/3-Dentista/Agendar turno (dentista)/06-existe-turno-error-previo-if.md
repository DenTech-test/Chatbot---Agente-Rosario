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
  - `conditions` completo (una condición; combinador `and`):

```json
{
  "options": {
    "caseSensitive": true,
    "leftValue": "",
    "typeValidation": "strict",
    "version": 3
  },
  "conditions": [
    {
      "id": "324cceef-8b87-4eb6-a206-757901f0febc",
      "leftValue": "={{ $json.id ? String($json.id) : '' }}",
      "rightValue": "",
      "operator": {
        "type": "string",
        "operation": "notEmpty",
        "singleValue": true
      }
    }
  ],
  "combinator": "and"
}
```

  - `options`: `{}`.

- **Expresiones clave**:
  - `={{ $json.id ? String($json.id) : '' }}` → convierte el id a texto; si falta, produce una cadena vacía.

- **Comportamiento**:
  - `true` (hay fila `error`) → `Reactiva turno existente`.
  - `false` (no hay) → `Duración del tratamiento`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar turno error existente`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `id` no vacío | `Reactiva turno existente` |
    | Output 1 (false) | `id` vacío | `Duración del tratamiento` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - La conversión a `String` y el operador `string/notEmpty` evitan el error de validación estricta cuando Postgres devuelve el id como texto (Ronda 1).
 Idéntico en lógica al nodo homónimo de "Agendar turno"
  (paciente), incluido el nombre en minúscula.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: Ronda 1 publicada: id convertido a texto y operador `string/notEmpty`; conexiones sin cambios.
