# Nodo 06: ¿existe turno error previo?

- **ID en n8n**: `96dc34b5-fa81-41d1-99d3-f3db12e86cbd`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿existe turno error previo?
- **Grupo funcional**: Deduplicación de reintentos (fix de duplicados)
- **Estado**: Productivo

- **Descripción**:
  Decide si hay que reutilizar una fila `error` existente o insertar un
  turno nuevo.

- **Rol en el sistema**:
  Es el punto de decisión del fix de deduplicación: separa el camino de
  "reactivar la fila que ya existía" del camino normal de "insertar una
  fila nueva".

- **Credenciales**:
  N/A

- **Entradas**:
  - `{ id }` o `{}` — viene de `Buscar turno error existente`.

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
  Si `id` no está vacío (se encontró una fila `error` previa), reutiliza
  esa fila. Si está vacío, sigue el camino normal de insertar un turno
  nuevo.

- **Salidas**:
  - Sin transformar el item, solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar turno error existente`
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `id` no vacío (existe turno `error` previo) | `Reactiva turno existente` |
    | Output 1 (false) | `id` vacío (no existe) | `Duración del tratamiento` |

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  - La conversión a `String` y el operador `string/notEmpty` evitan el error de validación estricta cuando Postgres devuelve el id como texto (Ronda 1).

  El plan `today's plan/corrección de duplicados en db.md` nombra este
  nodo como `¿Existe turno error previo?` (con mayúscula inicial); el
  nombre real en n8n es `¿existe turno error previo?` (minúscula) — se
  documenta el nombre real.

- **Historial de cambios**:
  - 2026-08-23 (aprox.): nodo creado como parte del fix de duplicados.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: Ronda 1 publicada: id convertido a texto y operador `string/notEmpty`; conexiones sin cambios.
