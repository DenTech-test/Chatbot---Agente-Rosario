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

- **Entradas**: ítem `{ consultorio_id }` de `When Executed by Another
  Workflow` (no lo usa).

- **Parámetros técnicos**:
  - `operation`: `clear`, `clear`: `specificRange`, `range`: `Stock!B3:H`.
  - `documentId`: modo `list`, valor `<SHEET_ID_STOCK>`
    (nombre en caché: "Control de stock").
  - `sheetName`: modo `list`, valor `gid=0` (nombre en caché: "Stock").

- **Expresiones clave**: N/A.

- **Comportamiento**: limpia de `B3` a `H` hacia abajo (columnas B a H, sin
  tope de fila). La fila 2 (encabezados) y lo que haya arriba o en la columna
  A no se toca.

- **Salidas**: el ítem que sigue a `Consultar stock de planilla` (nota 03),
  que de ahí lee `consultorio_id` (ver ⚠️ en esa nota).

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow`.
  - Nodo(s) siguiente(s): `Consultar stock de planilla` (Output 0).

- **Manejo de errores (configuración)**: sin `onError` (por defecto, si
  falla, el workflow se detiene), sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - El diseño original del paso 39 usaba el rango `Stock!A2:G10000`; el nodo
    real usa `Stock!B3:H` (datos desde la fila 3 y columna B). Ver
    "Discrepancias" del node-list.
  - Borra antes de leer la base: si `Consultar stock de planilla` falla
    después, la pestaña queda vacía hasta la próxima sincronización.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, pasos 38/39): nodo
    creado con el workflow (en el diseño se llamaba `Vaciar planilla`).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
