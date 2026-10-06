# Nodo 04: Escribir filas

- **ID en n8n**: `6fe859e8-5522-4cfb-9be8-1cd8d566e259`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: Google Sheets (`n8n-nodes-base.googleSheets`, v4.7)
- **Nombre visible**: Escribir filas
- **Grupo funcional**: Pestaña "Stock" de la planilla (vaciar y reescribir)
- **Estado**: Productivo

- **Descripción**:
  Agrega a la pestaña `Stock` una fila por insumo con lo que devolvió la
  consulta.

- **Rol en el sistema**:
  Es la escritura de la pantalla de stock que ven los dentistas (decisión 13
  de `today's plan/control-de-stock.md`).

- **Credenciales**: "Google Sheets account - Agente Rosario" (id
  `yZzNAA4Kta6xCF1G`), Google Sheets OAuth2.

- **Entradas**: Filas `{ insumo, stock, dias_dura, fecha_agotamiento, estado,
  proveedor, ultimo_movimiento }` de `Recuperar filas de stock`. Sin insumos activos,
  recibe una fila con `insumo: "Sin insumos activos"` y el resto vacío (`dias_dura: null`).

- **Parámetros técnicos**:
  - `operation`: `append`; `documentId` y `sheetName` iguales a los de
    `Clear sheet` (planilla `<SHEET_ID_STOCK>`,
    pestaña `gid=0` "Stock").
  - `options.locationDefine.values.headerRow`: `2` (los encabezados están en
    la fila 2).
  - `columns.mappingMode`: `defineBelow`, `matchingColumns`: `[]`,
    `attemptToConvertTypes: false`, `convertFieldsToString: false`.
  - `columns.value` (encabezado de la planilla → valor):

    | Encabezado | Valor |
    |---|---|
    | `Insumo` | `={{ $json.insumo }}` |
    | `Stock actual` | `={{ $json.stock }}` |
    | `Días que dura` | `={{ $json.dias_dura }}` |
    | `Fecha estimada de agotamiento` | `={{ $json.fecha_agotamiento }}` |
    | `Dónde se compra` | `={{ $json.proveedor }}` |
    | `Último movimiento` | `={{ $json.ultimo_movimiento }}` |
    | `Estado` | `={{ $json.estado }}` |

  - `columns.schema`: las 7 columnas anteriores, todas de tipo `string`.

- **Expresiones clave**: las 7 de la tabla.

- **Comportamiento**: cada ítem entrante se agrega como una fila nueva debajo
  de los encabezados, ubicando cada dato por el nombre del encabezado.

- **Salidas**: un ítem por fila escrita, a `Meses a sincronizar`. Ese nodo
  corre en modo "una vez para todos los ítems", así que corre una sola vez.

- **Conexiones**:
  - Nodo(s) anterior(es): `Recuperar filas de stock` (Output 0).
  - Nodo(s) siguiente(s): `Meses a sincronizar` (Output 0).

- **Manejo de errores (configuración)**: sin `onError`, sin `retryOnFail`,
  sin `alwaysOutputData`.

- **Notas / gotchas**:
  - El orden de las columnas de la planilla lo da la fila de encabezados, no
    el orden del `schema` del nodo.
  - Si se renombra un encabezado en la planilla, la columna queda sin datos:
    el mapeo es por nombre. El 40b renombró `En alerta` a `Estado`.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, pasos 38/39): nodo
    creado.
  - 2026-09-23 (paso 40b): la columna `En alerta` pasó a `Estado`.
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
  - 2026-10-06 (tanda 1): Entrada desde la recuperación posterior al borrado; mapeo de columnas sin cambios. Verificado contra la versión publicada
    `65469fb5-951c-4630-9849-da8658c58262` (updatedAt 2026-10-06T22:18:24.526Z).
