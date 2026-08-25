# Nodo 02: Buscar cliente por telefono

- **ID en n8n**: `41f8433d-4bdc-4f34-80c1-725f100bb618`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Buscar cliente por telefono
- **Grupo funcional**: Resolución de identidad del cliente
- **Estado**: Productivo

- **Descripción**:
  Busca en la tabla `clientes` si ya existe un registro para el número de teléfono que escribió.

- **Rol en el sistema**:
  Es el primer paso para saber quién está escribiendo — determina si es un cliente/dentista ya conocido (con `rol` asignado) o alguien nuevo que todavía no está en la base.

- **Credenciales**:
  - `Postgres account` (Postgres, id `4ITzgBXmID6eug6l`).

- **Entradas**:
  - `{ content, conversation_id, telefono, nombre, account_id, es_primer_mensaje }`.
  - Viene de: `Llamada de recepción`.

- **Parámetros técnicos**:
  - Operación: `executeQuery`.
  - Query: `SELECT id, nombre, rol FROM clientes WHERE numero = $1`.
  - Query replacement: `{{ $json.telefono }}` (parámetro `$1`).

- **Expresiones clave**:
  - `{{ $json.telefono }}` → número de teléfono recibido del trigger, usado como filtro exacto.

- **Comportamiento**:
  Si existe una fila con ese `numero`, devuelve `{ id, nombre, rol }`. Si no existe, la query no devuelve filas — el item de salida queda vacío/sin `id`.

- **Salidas**:
  - `{ id, nombre, rol }` si el cliente existe; sin datos (0 items) si no existe.
  - Va a: `Cliente existe`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Llamada de recepción`.
  - Nodo(s) siguiente(s): `Cliente existe`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Esta es la query que resuelve el campo `rol` (`cliente` o `dentista`) que después usa el `AI Agent` (vía `Preparar entrada`) para tratar distinto a un paciente de un dentista administrador.
  - Si la query no devuelve fila, `Cliente existe` evalúa `$json.id !== undefined` como falso, disparando el alta en `Crear cliente nuevo`.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
