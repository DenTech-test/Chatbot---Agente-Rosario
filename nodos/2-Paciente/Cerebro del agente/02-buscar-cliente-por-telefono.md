# Nodo 02: Buscar cliente por telefono

- **ID en n8n**: `dea7267d-2a34-4387-9e74-bc0d29407f32`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Buscar cliente por telefono
- **Grupo funcional**: Resolución de identidad del cliente
- **Estado**: Productivo

- **Descripción**:
  Busca en `clientes` si el número de teléfono que escribe ya existe, para
  decidir si hay que crear un registro nuevo o reusar el existente.

- **Rol en el sistema**:
  Primer paso de todo el flujo: sin saber quién escribe (`id`, `rol`,
  `nombre_completo`), ningún nodo siguiente podría personalizar la
  respuesta ni distinguir paciente de dentista.

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ telefono }` de `Llamada de recepción`. Viene de: `Llamada
  de recepción`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: `executeQuery`.
  - `alwaysOutputData: true` — para que `Cliente existe` siempre reciba un
    ítem, aunque la query no devuelva filas.
  - Query:
    ```sql
    SELECT id, nombre, nombre_completo, rol, idioma FROM clientes WHERE numero = $1
    ```
  - Query Replacement: `={{ $json.telefono }}`

- **Expresiones clave**:
  - `{{ $json.telefono }}` → el teléfono que llegó del trigger.

- **Comportamiento**: Devuelve 0 o 1 fila. Si el teléfono no está
  registrado, devuelve `{}` (por `alwaysOutputData`).

- **Salidas**: `{ id, nombre, nombre_completo, rol, idioma }` si existe, o `{}` si
  no. Va a: `Cliente existe`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Llamada de recepción`.
  - Nodo(s) siguiente(s): `Cliente existe`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Mismo patrón `alwaysOutputData: true` con 0 filas → `{}` que otros
    Postgres del proyecto (gotcha general: un `Code` que asuma un campo sin
    guarda puede romper con "Invalid time value" o similar — acá el nodo
    siguiente es un `If` que sí contempla el caso vacío).

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): La consulta devuelve también `clientes.idioma`. Publicado `5bedaa38-8674-45d1-9bf5-7c258da01516` = borrador; `updatedAt: 2026-11-10T11:24:34.753Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
