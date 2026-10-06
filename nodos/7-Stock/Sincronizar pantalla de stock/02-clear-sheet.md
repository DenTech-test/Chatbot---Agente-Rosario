# Nodo 02: Clear sheet

- **ID en n8n**: `428716e6-8a86-458e-afda-322c5d17370e`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: Google Sheets (`n8n-nodes-base.googleSheets`, v4.7)
- **Nombre visible**: Clear sheet
- **Grupo funcional**: Pestaña "Stock" de la planilla (vaciar y reescribir)
- **Estado**: Productivo

- **Descripción**:
  Borra las filas de datos de la pestaña `Stock` de la planilla "Control de
  stock", dejando intactos el título y los encabezados.

- **Rol en el sistema**:
  La pestaña se reescribe entera en cada sincronización (no se editan filas
  sueltas). Sin este borrado, las filas nuevas se sumarían a las viejas.

- **Credenciales**: "Google Sheets account - Agente Rosario" (id
  `yZzNAA4Kta6xCF1G`), Google Sheets OAuth2.

- **Entradas**: Filas de `Consultar stock de planilla`, o `{}` cuando no hay insumos.
  `executeOnce: true` usa solo el primer ítem y borra una vez por ejecución.

- **Parámetros técnicos**:
  - `operation`: `clear`, `clear`: `specificRange`, `range`: `Stock!B3:H`.
  - `documentId`: modo `list`, valor `<SHEET_ID_STOCK>`
    (nombre en caché: "Control de stock").
  - `sheetName`: modo `list`, valor `gid=0` (nombre en caché: "Stock").

- **Expresiones clave**: N/A.

- **Comportamiento**: limpia de `B3` a `H` hacia abajo (columnas B a H, sin
  tope de fila). La fila 2 (encabezados) y lo que haya arriba o en la columna
  A no se toca.

- **Salidas**: Salida regular del borrado a `Recuperar filas de stock` (Output 0).
  Sus datos no se usan: las filas se recuperan por nombre desde el SELECT.

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultar stock de planilla` (Output 0).
  - Nodo(s) siguiente(s): `Recuperar filas de stock` (Output 0).

- **Manejo de errores (configuración)**: `executeOnce: true`; sin `onError`, `retryOnFail` ni
  `alwaysOutputData`. Si falla el borrado, se detiene el workflow.

- **Notas / gotchas**:
  - Conserva el rango `Stock!B3:H`, dejando los encabezados en la fila 2.
  - El SELECT corre antes: si falla, no se borra la pestaña Stock.
  - Un fallo posterior en la escritura todavía puede dejar Stock vacía;
    el orden nuevo no hace atómica la actualización de Sheets.
  - `executeOnce` evita repetir el borrado por cada insumo.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, pasos 38/39): nodo
    creado con el workflow (en el diseño se llamaba `Vaciar planilla`).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
  - 2026-10-06 (tanda 1): SELECT antes del borrado, `executeOnce: true` y recuperación de filas después. Verificado contra la versión publicada
    `65469fb5-951c-4630-9849-da8658c58262` (updatedAt 2026-10-06T22:18:24.526Z).
