# Nodo 07: Call 'Sincronizar pantalla de stock'

- **ID en n8n**: `35477448-b72b-4d26-bcb7-f81dee5ab34c`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Sincronizar pantalla de stock'
- **Grupo funcional**: Refresco de la planilla de stock
- **Estado**: Productivo

- **Descripción**:
  Llama al workflow "Sincronizar pantalla de stock" para que la planilla
  espejo de Google Sheets refleje el ajuste.

- **Rol en el sistema**:
  La planilla es la vista del stock para los dentistas (decisión 13 de
  `today's plan/control-de-stock.md`); sin este nodo quedaría vieja hasta el
  próximo refresco.

- **Credenciales**: N/A (las tiene el sub-workflow invocado).

- **Entradas**: ítem `{ stock_actual }` de `Actualizar stock_actual`.

- **Parámetros técnicos**:
  - `workflowId`: `Cycu3ROINJr965W0` (`mode: list`, "Sincronizar pantalla de
    stock").
  - `mappingMode: defineBelow`, `matchingColumns: ["consultorio_id"]`,
    `attemptToConvertTypes: false`, `convertFieldsToString: true`.
  - Input: `consultorio_id`: `1` (valor fijo, no expresión).

- **Expresiones clave**: N/A.

- **Comportamiento**: ejecuta la sincronización y sigue.

- **Salidas**: lo que devuelva el sub-workflow (o el ítem de entrada más el
  error si falla), a `Respuesta ok`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Actualizar stock_actual`.
  - Nodo(s) siguiente(s): `Respuesta ok` (Output 0).

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`:
  si la planilla falla, el ajuste ya hecho igual se confirma al dentista
  (patrón de "error no capturado tira la respuesta", sección 5).

- **Notas / gotchas**:
  - `consultorio_id` fijo en 1: decisión 24 de `today's plan/control-de-stock.md`
    (esta etapa es solo para el consultorio 1). ⚠️ a confirmar con Dueño
    para el alcance multi-clínica.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, pasos 38/39): enganche de
    la planilla en los lugares que escriben `movimientos_stock`.
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-23T19:10:36.396Z).

---

## Sub-workflow invocado

- **Workflow invocado**: "Sincronizar pantalla de stock" (`Cycu3ROINJr965W0`);
  se documenta en el L10b.
- **Tools que expone**: N/A.
- **Input que espera**: `{ consultorio_id: number }`.
- **Output que devuelve**: no se lee (⚠️ se documenta en el L10b); este
  workflow no usa su respuesta.
