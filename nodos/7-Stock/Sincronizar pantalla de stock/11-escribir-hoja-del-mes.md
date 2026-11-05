# Nodo 11: Escribir hoja del mes

- **ID en n8n**: `353f9ceb-54b0-460b-bc7e-e8a6d62754d7`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: `n8n-nodes-base.httpRequest` (v4.5).
- **Nombre visible**: Escribir hoja del mes
- **Grupo funcional**: Sincronizar pantalla de stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-10-22T03:22:15.017Z`.

- **Descripción**: Escribe por PUT desde A1 la tabla del mes, después del borrado. Lee pestana y values de Armar hoja del mes para conservarlos aunque el borrado cambie el ítem.
- **Rol en el sistema**: Es la escritura final del historial. Se usa la API directa y no el nodo de Google Sheets porque `Append Row` ubica cada dato según los encabezados de la fila 1 y no puede escribir títulos de día, encabezados repetidos ni filas vacías entre días.
- **Credenciales**: "Google Sheets account - Agente Rosario" (id `yZzNAA4Kta6xCF1G`, `googleSheetsOAuth2Api`).
- **Entradas**: `Vaciar pestaña del mes` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "method": "PUT",
  "url": "=https://sheets.googleapis.com/v4/spreadsheets/<SHEET_ID_STOCK>/values/{{ encodeURIComponent(\"'\" + $('Armar hoja del mes').item.json.pestana + \"'!A1\") }}?valueInputOption=RAW",
  "authentication": "predefinedCredentialType",
  "nodeCredentialType": "googleSheetsOAuth2Api",
  "sendBody": true,
  "specifyBody": "json",
  "jsonBody": "={{ { values: $('Armar hoja del mes').item.json.values } }}",
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Pega la tabla desde la celda A1 de la pestaña, con `valueInputOption=RAW` (los textos como `14/09` no se convierten en fechas). Un ítem, una llamada, por mes. Lee `pestana` y `values` de `Armar hoja del mes`, porque el borrado cambia el ítem.
- **Salidas**: La respuesta del `PUT` de Google. No tiene nodo siguiente.

- **Conexiones**:
  - Nodo(s) anterior(es): `Vaciar pestaña del mes` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - None (nodo final).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: Cuesta 3 llamadas a Google por sincronización (crear, vaciar, escribir): 1 o 2 segundos más antes de que el bot confirme un ajuste, porque la sincronización va en serie antes de la respuesta. El ID de la planilla está escrito en la URL: si se cambia de planilla hay que editarlo acá y en los `documentId` de los demás nodos de Google Sheets. Si la fila anterior era más larga, `PUT` no borra lo que sobra; por eso `Vaciar pestaña del mes` corre antes. Riesgo de la credencial OAuth2 de Google: si el proyecto de Google Cloud sigue en modo "Testing", el refresh token vence (mismo riesgo que Google Calendar); ver `today's plan/control-de-stock.md`, paso 38.

## Historial de cambios

- 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado
    (nodo 10 del diseño).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
