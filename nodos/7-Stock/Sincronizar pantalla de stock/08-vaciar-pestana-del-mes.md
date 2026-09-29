# Nodo 08: Vaciar pestaña del mes

- **ID en n8n**: `8164e59f-2539-4b02-9169-7507a3f6a0e7`
- **Workflow / archivo**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`).
- **Tipo**: Google Sheets (`n8n-nodes-base.googleSheets`, v4.7)
- **Nombre visible**: Vaciar pestaña del mes
- **Grupo funcional**: Historial de movimientos por mes (pestañas "Movimientos ...")
- **Estado**: Productivo

- **Descripción**:
  Borra todo el contenido de la pestaña `Movimientos <mes> <año>` del ítem
  actual.

- **Rol en el sistema**:
  La pestaña del mes se reescribe entera en cada sincronización (pocas filas
  por mes, no vale la pena sumar de a una).

- **Credenciales**: "Google Sheets account - Agente Rosario" (id
  `yZzNAA4Kta6xCF1G`), Google Sheets OAuth2.

- **Entradas**: 1 o 2 ítems `{ consultorio_id, mes, pestana }` de `Esperar
  pestaña`.

- **Parámetros técnicos**:
  - `operation`: `clear` (sin `clear` explícito: queda el valor por defecto,
    toda la hoja).
  - `documentId`: modo `list`, valor `<SHEET_ID_STOCK>`
    ("Control de stock").
  - `sheetName`: modo `name`, valor
    `={{ $('Meses a sincronizar').item.json.pestana }}`.

- **Expresiones clave**: `$('Meses a sincronizar').item.json.pestana` → nombre
  de la pestaña de este ítem.

- **Comportamiento**: corre una vez por mes y vacía la pestaña de ese mes.

- **Salidas**: un ítem por mes, a `Consultar movimientos del mes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Esperar pestaña`.
  - Nodo(s) siguiente(s): `Consultar movimientos del mes` (Output 0).

- **Manejo de errores (configuración)**: sin `onError`, sin `retryOnFail`,
  sin `alwaysOutputData`.

- **Notas / gotchas**:
  - Si `Create sheet` falló por un motivo real (no "ya existe"), este nodo
    falla con "pestaña no encontrada" y detiene el workflow.

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 39c): nodo creado
    (nodo 7 del diseño).
  - 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:55:59.476Z).
