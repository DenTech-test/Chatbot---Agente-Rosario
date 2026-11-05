# Nodo 08: Vaciar pestaña del mes

- **ID en n8n**: `8164e59f-2539-4b02-9169-7507a3f6a0e7`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: `n8n-nodes-base.googleSheets` (v4.7).
- **Nombre visible**: Vaciar pestaña del mes
- **Grupo funcional**: Sincronizar pantalla de stock, grupo `7-Stock`.
- **Estado**: Productivo; publicado = borrador.
- **`updatedAt` documentado**: `2026-10-22T03:22:15.017Z`.

- **Descripción**: Borra la pestaña después de consultar y armar su contenido. Obtiene pestana del ítem entrante de Armar hoja del mes.
- **Rol en el sistema**: La pestaña del mes se reescribe entera en cada sincronización (pocas filas por mes, no vale la pena sumar de a una). Corre después de consultar y armar la hoja, para que una consulta fallida no deje la pestaña vacía.
- **Credenciales**: "Google Sheets account - Agente Rosario" (id `yZzNAA4Kta6xCF1G`, `googleSheetsOAuth2Api`).
- **Entradas**: `Armar hoja del mes` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "operation": "clear",
  "documentId": {
    "__rl": true,
    "value": "<SHEET_ID_STOCK>",
    "mode": "list",
    "cachedResultName": "Control de stock"
  },
  "sheetName": {
    "__rl": true,
    "value": "={{ $json.pestana }}",
    "mode": "name"
  }
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Borra la pestaña después de consultar y armar su contenido. Obtiene pestana del ítem entrante de Armar hoja del mes.
- **Salidas**: La respuesta del borrado de Google Sheets, hacia `Escribir hoja del mes`, que toma sus datos de `Armar hoja del mes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Armar hoja del mes` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Escribir hoja del mes` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: Si `Create sheet` falló por un motivo real (no "ya existe"), este nodo falla con "pestaña no encontrada" y detiene el workflow.

## Historial de cambios

- 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado
    (nodo 7 del diseño).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
