# Nodo 03: Cliente existe

- **ID en n8n**: `d99b3979-0c38-4c32-bf49-70b5f445eb20`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: Cliente existe
- **Grupo funcional**: Resolución de identidad del cliente
- **Estado**: Productivo

- **Descripción**:
  Evalúa si la búsqueda por teléfono devolvió un cliente existente o no.

- **Rol en el sistema**:
  Bifurca entre continuar directo con el historial (cliente conocido) o dar de alta un registro nuevo antes de seguir (cliente nuevo).

- **Credenciales**: N/A.

- **Entradas**:
  - `{ id, nombre, rol }` (si existe) o item vacío (si no existe).
  - Viene de: `Buscar cliente por telefono`.

- **Parámetros técnicos**:
  - Condición única, combinador `and`, `typeValidation: strict`, versión 3.
    - Condición (boolean, `true`, singleValue): `{{ $json.id !== undefined }}`.

- **Expresiones clave**:
  - `{{ $json.id !== undefined }}` → true si la query anterior devolvió una fila con `id`.

- **Comportamiento**:
  - TRUE (`id` existe) → cliente ya registrado → sigue directo a `Traer historial de conversacion`.
  - FALSE (`id` no existe) → cliente nuevo → sigue a `Crear cliente nuevo` antes de traer historial.

- **Salidas**:
  - Mismo dato de entrada en ambas ramas, sin modificar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar cliente por telefono`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | TRUE (output 0) | `id !== undefined` (cliente ya existe) | `Traer historial de conversacion` |
    | FALSE (output 1) | `id === undefined` (cliente nuevo) | `Crear cliente nuevo` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
