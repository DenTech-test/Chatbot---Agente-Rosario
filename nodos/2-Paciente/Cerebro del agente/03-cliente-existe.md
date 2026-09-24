# Nodo 03: Cliente existe

- **ID en n8n**: `35c4845c-6572-4c63-8525-3645b00448ae`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: Cliente existe
- **Grupo funcional**: Resolución de identidad del cliente
- **Estado**: Productivo

- **Descripción**:
  Decide si el teléfono que escribe ya tiene un registro en `clientes`
  (rama true, con `id` presente) o si hay que crearlo (rama false).

- **Rol en el sistema**:
  Bifurca entre "cliente existente" y "cliente nuevo" antes de traer el
  historial de conversación — un cliente nuevo tiene que crearse primero
  para tener un `id` con el que consultar/guardar el resto del flujo.

- **Credenciales**: N/A.

- **Entradas**: `{ id, nombre, nombre_completo, rol }` o `{}` de `Buscar
  cliente por telefono`. Viene de: `Buscar cliente por telefono`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{$json.id !== undefined}}`
    - Operador: Boolean `is true`

- **Expresiones clave**:
  - `{{$json.id !== undefined}}` → `true` si la query anterior trajo fila
    (existe `id`), `false` si vino `{}`.

- **Comportamiento**:
  - `true` (existe) → `Traer historial de conversacion`.
  - `false` (no existe) → `Crear cliente nuevo`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar cliente por telefono`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `id !== undefined` | `Traer historial de conversacion` |
    | false | `id === undefined` | `Crear cliente nuevo` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - La Sticky Note del canvas (`d7d87779-d4a0-4392-ae3a-474eaafdaae4`)
    todavía dice "DEFINIR — si no hay match (cliente nuevo), definir con
    Dueño qué pasa" — quedó desactualizada: la rama `false` sí crea el
    registro acá, vía `Crear cliente nuevo`. Ver el index de este workflow,
    sección "Notas del canvas".

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
