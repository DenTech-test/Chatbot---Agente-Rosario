# Workflow: Actualizar planilla de stock

- **ID del workflow**: `Dr5qi021lbslILWt`
- **Grupo**: `7-Stock`
- **Estado**: Borrador sin publicar (`active: false`, `activeVersionId: null`) hasta el
  paso a datos reales (paso 46 de `today's plan/control-de-stock.md`)
- **`updatedAt` documentado**: 2026-10-22T03:21:44.363Z

## Propósito
Cron diario que refresca la planilla de stock a las 07:00, para que la
pestaña muestre el estado del día aunque nadie haya cargado movimientos (el
estado de compra y los días que dura cambian con el paso del tiempo). Sin él,
la planilla solo se actualizaría después de un ajuste, cierre, recuento o alta.

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Nadie (arranca solo por su `Schedule Trigger`) | N/A | N/A |

## Entrada (trigger)
- `Schedule Trigger` (ver nodo 1): todos los días a las 07:00, hora de
  `America/Argentina/Buenos_Aires` (`settings.timezone` del workflow).
- Sin `pinData`.

## Nodos, en orden

### 1. Schedule Trigger — `n8n-nodes-base.scheduleTrigger` (v1.4) — ID `e16179b1-5091-42fa-a9a3-bf6002357acd`
- **Qué hace**: dispara el workflow una vez por día a las 07:00.
- **Parámetros / query / expresiones**: `rule.interval`: `[{ "triggerAtHour": 7 }]`.
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Call 'Sincronizar pantalla de stock' — `n8n-nodes-base.executeWorkflow` (v1.3) — ID `d32297f5-fc8e-41e6-90d6-a2635175bc1a`
- **Qué hace**: llama al workflow "Sincronizar pantalla de stock"
  (`Cycu3ROINJr965W0`) para el consultorio 1.
- **Parámetros / query / expresiones**: `workflowId` `Cycu3ROINJr965W0`
  (`mode: list`, "Sincronizar pantalla de stock"), `mappingMode: defineBelow`,
  `matchingColumns: ["consultorio_id"]`, `attemptToConvertTypes: false`,
  `convertFieldsToString: true`. Input: `consultorio_id`: `1` (literal, no
  expresión).
- **Credencial**: N/A (las tiene el sub-workflow).
- **Manejo de errores**: sin `onError`, sin `retryOnFail`, sin
  `alwaysOutputData`.
- **Sub-workflow invocado**: "Sincronizar pantalla de stock"
  (`Cycu3ROINJr965W0`); ver `nodos/7-Stock/Sincronizar pantalla de stock/` y
  `index/7-Stock/Sincronizar pantalla de stock.md`.

## Conexiones
`Schedule Trigger` (salida 0) → `Call 'Sincronizar pantalla de stock'` (entrada 0).

Total: 1 conexión. Sin ramas.

## Salida
Lo que devuelva el sub-workflow (un ítem por mes escrito, respuesta de la API
de Sheets); un cron no entrega el resultado a nadie. Si el sub-workflow no
devuelve ítems (por ejemplo, 0 insumos activos) o falla, la ejecución del
cron queda vacía o en error. Tiene errorWorkflow configurado en el borrador para fallos de producción cuando se publique; una salida de 0 ítems no equivale por sí sola a un error.

## Notas / gotchas
- **Apagado**: `active: false`, `activeVersionId: null`. Se prende con el
  paso 46 (datos reales).
- **`settings.errorWorkflow`**: `GauPCQRT2vpzfG9C` (Notificación de error), ya configurado en el borrador. No se verificó su ejecución ni entrega de Telegram: el cron está apagado y sin publicar.
- **Zona horaria**: el `Schedule Trigger` corre en la zona del workflow
  (`settings.timezone` = `America/Argentina/Buenos_Aires`), no en la de n8n
  (Nueva York). Ajustes del workflow: `callerPolicy: workflowsFromSameOwner`,
  `availableInMCP: true`, `timeSavedMode: fixed`.
- **`consultorio_id` fijo en 1** (decisión 24).
- No escribe en `turnos`.

## Historial de cambios
- 2026-09-22 (`today's plan/control-de-stock.md`, pasos 38/39): workflow
  creado (cron de las 07:00 de la planilla).
- 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
  2026-09-26T19:18:51.171Z).

- 2026-10-26: cotejado con n8n-nativo; sin versión publicada; nodos y conexión del borrador verificados, updatedAt actualizado.
