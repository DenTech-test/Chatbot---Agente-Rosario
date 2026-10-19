# Workflow: Barrido de turnos sin confirmar

- **ID del workflow**: `E4G8z2LvH7jl2XnI`
- **Grupo**: `7-Stock`
- **Estado**: Productivo pero apagado a propósito (`active: false`) hasta el
  paso a datos reales (paso 46 de `today's plan/control-de-stock.md`)
- **`updatedAt` documentado**: 2026-09-26T19:18:16.955Z

## Propósito
Cron diario que, a las 06:00, cierra en silencio los turnos terminados que el
dentista nunca marcó (ni contestó el cierre de día ni la pregunta por turno
terminado): los pasa a `atendido` y descuenta el stock con `confirmado = false`
y la nota "Descuento sin confirmar (barrido)" (decisión 8). Sin él, un turno
sin marcar nunca descontaría su consumo. No le manda ningún mensaje al
dentista (decisión 19: minimizar fricción).

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|
| Nadie (arranca solo por su `Schedule Trigger`) | N/A | N/A |

## Entrada (trigger)
- `Schedule Trigger` (nodo 1): todos los días a las 06:00, hora de
  `America/Argentina/Buenos_Aires` (`settings.timezone` del workflow). Las
  06:00 se eligieron porque dan toda la noche para que el dentista conteste el
  cierre de las 20:00 y corren antes de que abran los turnos del día.
- Sin `pinData`.

## Nodos, en orden

### 1. Schedule Trigger — `n8n-nodes-base.scheduleTrigger` (v1.4) — ID `761b5b29-199c-4005-a329-7a9da925177b`
- **Qué hace**: dispara el workflow una vez por día a las 06:00.
- **Parámetros / query / expresiones**: `rule.interval`: `[{ "triggerAtHour": 6 }]`.
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 2. Dentistas a revisar — `n8n-nodes-base.postgres` (v2.7) — ID `06fbec18-57e5-4ec2-b4ff-b71393542bba`
- **Qué hace**: trae los ids de los dentistas de los consultorios con el cierre
  de día prendido (`hora_cierre_dia IS NOT NULL`). Es el mismo filtro de los
  otros crons de stock, sin teléfono ni conversación porque no hacen falta.
- **Parámetros / query / expresiones**: `executeQuery`, sin `queryReplacement`:
- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```sql
SELECT d.id::int AS dentista_id
FROM clientes d
JOIN consultorios c ON c.id = d.consultorio_id
WHERE d.rol = 'dentista'
  AND c.hora_cierre_dia IS NOT NULL
ORDER BY d.id
```
- **Credencial**: "Postgres account" (id `BxgCJtUlvqAcshZQ`), Postgres.
- **Manejo de errores**: sin `onError`, sin `retryOnFail`, sin
  `alwaysOutputData`. Con 0 filas el flujo termina acá, que es lo esperado en
  un cron.

### 3. Loop Over Items — `n8n-nodes-base.splitInBatches` (v3) — ID `3ed09907-e817-4d73-ad7c-620311e5879b`
- **Qué hace**: recorre los dentistas de a uno (`options: {}`, lote de 1).
  Output 0 (`done`) sin conexión; Output 1 (`loop`) va al Call.
- **Parámetros / query / expresiones**: `options`: `{}`.
- **Credencial**: N/A.
- **Manejo de errores**: N/A.

### 4. Call 'Registrar cierre de día' — `n8n-nodes-base.executeWorkflow` (v1.3) — ID `76214d72-249b-4057-b5ad-9c4f832439d9`
- **Qué hace**: llama a "Registrar cierre de día" (`fsXcGxrDrZO6IbQS`) en
  modo barrido: sin ausentes, sin ajustes y sin turnos elegidos, lo que cierra
  **todos** los pendientes de la ventana de 3 días de ese dentista.
- **Parámetros / query / expresiones**: `workflowId` `fsXcGxrDrZO6IbQS`
  (`mode: list`, "Registrar cierre de día"), `mappingMode: defineBelow`,
  `matchingColumns: []`, `attemptToConvertTypes: false`,
  `convertFieldsToString: true`. Inputs (los tres arrays son expresiones con
  `=`, no el texto `[]`):

```
confirmado: false
dentista_id: ={{ $json.dentista_id }}
ausentes: ={{ [] }}
ajustes: ={{ [] }}
turno_ids: ={{ [] }}
```
  Esquema declarado: `dentista_id` number, `ausentes` array, `ajustes` array,
  `confirmado` boolean, `turno_ids` array.
- **Credencial**: N/A (las tiene el sub-workflow).
- **Manejo de errores**: `onError: continueRegularOutput` (un error de un
  dentista no frena al resto); sin `retryOnFail`, sin `alwaysOutputData`.
- **Sub-workflow invocado**: "Registrar cierre de día" (`fsXcGxrDrZO6IbQS`);
  ver `nodos/7-Stock/Registrar cierre de día/workflow.md`. Input que espera:
  `dentista_id`, `ausentes`, `ajustes`, `confirmado`, `turno_ids`. Devuelve un
  JSON con conteos que este cron no usa.

## Conexiones
`Schedule Trigger` (Output 0) → `Dentistas a revisar` (Output 0).
`Dentistas a revisar` (Output 0) → `Loop Over Items` (Output 0).
`Loop Over Items` (Output 0, `done`) → nada.
`Loop Over Items` (Output 1, `loop`) → `Call 'Registrar cierre de día'` (Output 0).
`Call 'Registrar cierre de día'` (Output 0) → `Loop Over Items` (Output 0).

Total: 4 conexiones (más la salida `done` vacía). Sin ramas de decisión.

## Salida
Ninguna útil: un cron no entrega el resultado a nadie. Con 0 dentistas
(ningún consultorio con `hora_cierre_dia`) termina sin hacer nada; con un
dentista sin pendientes, "Registrar cierre de día" no cambia nada (es
idempotente: el `UPDATE` solo toca turnos en `confirmado`).

## Notas / gotchas
- **Apagado**: `active: false`, `activeVersionId: null`, `triggerCount: 1`. Se
  prende con el paso 46. Disparado a mano, tampoco hace nada mientras
  `hora_cierre_dia` esté en `NULL`; para probarlo hay que cargar la columna
  durante la prueba y volverla a `NULL` después.
- **Sin `settings.errorWorkflow`**: si falla, nadie se entera. Ya anotado en
  "A confirmar" del node-list para cuando se active (decisión 2 de
  `today's plan/hallazgos-auditoria-final.md`).
- **Zona horaria**: la del workflow (`America/Argentina/Buenos_Aires`) para el
  trigger; las queries de "Registrar cierre de día" ya usan `AT TIME ZONE`.
  Este workflow no compara fechas.
- **Bug de las listas vacías** (paso 35): los tres arrays deben ser
  expresiones (`={{ [] }}`); si quedan como texto `[]`, n8n manda el string
  `"[]"` y rompe `jsonb_array_length` en el SQL. Hoy están bien.
- **Escribe en `turnos`** a través de "Registrar cierre de día"
  (`estado = 'atendido'`): esa query actualiza `updated_at` y no completa
  `modificado_por` (pendiente de `today's plan/historial-de-turnos.md`); ver la
  nota de ese sub-workflow.
- **`consultorio_id`**: no lo usa directamente; cada dentista resuelve su
  consultorio dentro del sub-workflow.

## Historial de cambios
- 2026-09-22 (`today's plan/control-de-stock.md`, paso 35): workflow creado y
  probado a mano contra los turnos de prueba; se corrigió el bug de los
  arrays; después, guarda `hora_cierre_dia IS NOT NULL` en `Dentistas a
  revisar`.
- 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt
  2026-09-26T19:18:16.955Z).
