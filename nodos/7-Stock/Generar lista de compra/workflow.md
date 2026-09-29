# Workflow: Generar lista de compra

- **ID del workflow**: `Ih33GYNAknuIGfEu`
- **Grupo**: `7-Stock`
- **Estado**: Productivo pero apagado a propósito (`active: false`) hasta el
  paso a datos reales (paso 46 de `today's plan/control-de-stock.md`)
- **`updatedAt` documentado**: 2026-09-23T21:09:27.981Z

## Propósito
Cron diario que, a las 09:00, busca los consultorios cuyo día de compra es
mañana y le pide a "Generar lista de compras" (`01UuCF3kex78L22W`) que arme la
lista de compra de cada uno. Sin él, las listas solo se generarían a mano.
(Ojo con los nombres: este es el cron, en singular; el que arma la lista es
`Generar lista de compras`, en plural. En el diseño del paso 41 los nombres
eran otros: el sub-workflow `Generar lista de compra` y el cron `Generar
listas de compra`.)

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Nadie (arranca solo por su `Schedule Trigger`) | N/A | N/A |

## Entrada (trigger)
- `Schedule Trigger` (nodo 1): todos los días a las 09:00 en la zona
  `America/Argentina/Buenos_Aires` (`settings.timezone` del workflow).
- Sin `pinData`.

## Nodos, en orden

### 1. Schedule Trigger — `n8n-nodes-base.scheduleTrigger` (v1.4) — ID `7b93761e-5611-490e-b3ec-a77318b91174`
- **Qué hace**: dispara el workflow una vez por día a las 09:00.
- **Parámetros / query / expresiones**: `rule.interval`: `[{ "triggerAtHour": 9 }]`.
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Consultorios que compran mañana — `n8n-nodes-base.postgres` (v2.7) — ID `3f23e312-8ccd-43c1-a5cb-9ab9aa9f7b0d`
- **Qué hace**: devuelve el `id` de cada consultorio cuya próxima compra es
  mañana y que tiene configurados los días entre compras.
- **Parámetros / query / expresiones**:

```sql
SELECT id::int AS consultorio_id
FROM consultorios
WHERE proxima_compra = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date + 1
  AND dias_entre_compras IS NOT NULL
```

  Sin `queryReplacement`.
- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`).
- **Manejo de errores**: sin `alwaysOutputData`, sin `onError`. Con 0 filas (lo
  normal: casi todos los días ningún consultorio compra mañana) el flujo
  termina acá sin llamar a nadie, que es lo correcto; no hay un If ni un Code
  después que lo necesiten.

### 3. Call 'Generar lista de compras' — `n8n-nodes-base.executeWorkflow` (v1.3) — ID `15b391ad-5e10-4a82-a10f-4a6b7948451e`
- **Qué hace**: llama a "Generar lista de compras" (`01UuCF3kex78L22W`) una
  vez por consultorio devuelto.
- **Parámetros / query / expresiones**: `workflowId` `01UuCF3kex78L22W`
  (`mode: list`, "Generar lista de compras"), `mappingMode: defineBelow`,
  `matchingColumns: ["consultorio_id"]`, `attemptToConvertTypes: false`,
  `convertFieldsToString: true`. Input: `consultorio_id`:
  `={{ $json.consultorio_id }}`
- **Credencial**: N/A (las tiene el sub-workflow).
- **Manejo de errores**: sin `onError`, sin `retryOnFail`, sin
  `alwaysOutputData`.
- **Sub-workflow invocado**: "Generar lista de compras" (`01UuCF3kex78L22W`);
  ver `nodos/7-Stock/Generar lista de compras/workflow.md`.

## Conexiones
`Schedule Trigger` (Output 0) → `Consultorios que compran mañana` (Output 0) → `Call 'Generar lista de compras'` (Output 0).

Total: 2 conexiones. Sin ramas.

## Salida
Lo que devuelva el sub-workflow por consultorio (`{ resultado: { listas_vencidas,
listas } }`); un cron no entrega el resultado a nadie. Nadie manda la lista
por WhatsApp todavía (paso 42).

## Notas / gotchas
- **Apagado**: `active: false`, `activeVersionId: null`. Se prende con el
  paso 46 (datos reales).
- **Sin `settings.errorWorkflow`**: cuando se active debería llevar
  "Notificación de error" (`GauPCQRT2vpzfG9C`) (decisión 2 de
  `today's plan/hallazgos-auditoria-final.md`); anotado en "A confirmar" para
  el L10c.
- **Zona horaria**: correcta. La comparación de fecha pasa a hora de
  {{CIUDAD}} (`AT TIME ZONE 'America/Argentina/Buenos_Aires'`) y el trigger
  usa `settings.timezone` del workflow. Ajustes: `callerPolicy:
  workflowsFromSameOwner`, `availableInMCP: false`, `timeSavedMode: fixed`.
- **Pendiente del paso 42**: si `proxima_compra` queda en el pasado (nadie
  confirmó la compra), este cron nunca más genera lista para ese consultorio.
- **Prueba** (2026-09-23, sesión 24): con `proxima_compra` = mañana y
  `dias_entre_compras = 7`, corrió el cron completo y venció las listas
  anteriores, generando 2 nuevas; base restaurada después.
- No escribe en `turnos`.

## Historial de cambios
- 2026-09-23 (`today's plan/control-de-stock.md`, paso 41): workflow creado
  (en el diseño se llamaba `Generar listas de compra`).
- 2026-09-28 (L10b): nota nueva, escrita contra n8n (updatedAt
  2026-09-23T21:09:27.981Z).
