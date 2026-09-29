# Nodo 11: Escribir hoja del mes

- **ID en n8n**: `353f9ceb-54b0-460b-bc7e-e8a6d62754d7`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.5)
- **Nombre visible**: Escribir hoja del mes
- **Grupo funcional**: Historial de movimientos por mes (pestañas "Movimientos ...")
- **Estado**: Productivo

- **Descripción**:
  Escribe la tabla completa de cada mes en su pestaña, con una sola llamada
  `PUT` a la API de valores de Google Sheets.

- **Rol en el sistema**:
  Es la escritura final del historial. Se usa la API directa y no el nodo de
  Google Sheets porque `Append Row` ubica cada dato según los encabezados de
  la fila 1 y no puede escribir títulos de día, encabezados repetidos ni filas
  vacías entre días. Es el último nodo: lo que devuelve es lo que devuelve el
  workflow.

- **Credenciales**: "Google Sheets account - Agente Rosario" (id
  `yZzNAA4Kta6xCF1G`), Google Sheets OAuth2 (`authentication:
  predefinedCredentialType`, `nodeCredentialType: googleSheetsOAuth2Api`).

- **Entradas**: 1 o 2 ítems `{ pestana, values }` de `Armar hoja del mes`.

- **Parámetros técnicos**:
  - Método `PUT`.
  - URL: `=https://sheets.googleapis.com/v4/spreadsheets/<SHEET_ID_STOCK>/values/{{ encodeURIComponent("'" + $json.pestana + "'!A1") }}?valueInputOption=RAW`
  - `sendBody`: true, `specifyBody`: `json`, `jsonBody`:
    `={{ { values: $json.values } }}`
  - `options`: `{}` (sin headers extra, sin reintentos, sin timeout propio).

- **Expresiones clave**:
  - `encodeURIComponent("'" + $json.pestana + "'!A1")` → rango A1 de la
    pestaña, con el nombre entre comillas simples y codificado.
  - `{ values: $json.values }` → cuerpo con la tabla como lista de filas.

- **Comportamiento**: pega la tabla desde la celda A1 de la pestaña, con
  `valueInputOption=RAW` (los textos como `14/09` no se convierten en fechas).
  Un ítem, una llamada, por mes.

- **Salidas**: la respuesta de Google (`spreadsheetId`, `updatedRange`,
  `updatedRows`, ...), un ítem por mes. Es lo que termina el workflow.

- **Conexiones**:
  - Nodo(s) anterior(es): `Armar hoja del mes`.
  - Nodo(s) siguiente(s): None (nodo final).

- **Manejo de errores (configuración)**: sin `onError`, sin `retryOnFail`,
  sin `alwaysOutputData`.

- **Notas / gotchas**:
  - Cuesta 3 llamadas a Google por sincronización (crear, vaciar, escribir):
    1 o 2 segundos más antes de que el bot confirme un ajuste, porque la
    sincronización va en serie antes de la respuesta.
  - El ID de la planilla está escrito en la URL (no viene de una expresión ni
    de una credencial): si se cambia de planilla hay que editarlo acá y en los
    `documentId` de los demás nodos de Google Sheets.
  - Si la fila anterior era más larga, `PUT` no borra lo que sobra; por eso
    `Vaciar pestaña del mes` corre antes.
  - Riesgo de la credencial OAuth2 de Google: si el proyecto de Google Cloud
    sigue en modo "Testing", el refresh token vence (mismo riesgo que Google
    Calendar); ver `today's plan/control-de-stock.md`, paso 38.

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado
    (nodo 10 del diseño).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
