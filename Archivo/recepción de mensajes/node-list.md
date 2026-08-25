# Registro de notas por nodo — flujo: recepción de mensajes

## Qué es esto
Lista de estado que indica qué nodos del flujo **recepción de mensajes** (`flows/flow.json`) ya tienen su nota escrita (según la plantilla en `guías de escritura/1. nodes/readme-nodes-2.md`) y cuáles todavía faltan. Es la fuente única para saber qué falta documentar de este flujo, sin necesidad de consultar el workflow de n8n cada vez.

Este archivo es una instancia de la plantilla `project status/node-list.md` — ver esa plantilla para el formato base a copiar cuando se arranque un flujo nuevo.

## Cómo usarla
- Cada vez que se agregue/elimine un nodo en n8n, reflejarlo acá (agregar fila / marcar como eliminado).
- Cada vez que se termine de escribir la nota de un nodo, cambiar su estado a ✅.
- Estados posibles: ✅ escrita · ⬜ pendiente · 🟡 en progreso.

| Nodo (ID en n8n) | Nombre visible | Workflow | Estado nota |
|---|---|---|---|
| `75734b9a-1f1b-4e02-9586-b33b110f42d9` | Webhook | Recepción anterior | ✅ |
| `5cf5af28-c621-4c4e-91bb-1aca503afff9` | Mensaje Creado | Agente rosario | ✅ |
| `d8bd461a-2eb8-4bbd-9a7a-3276a81e95dc` | ¿Tiene contenido? | Agente rosario | ✅ |
| `3faaafd6-4d50-4d78-a0e4-152cb83d196f` | ¿es incoming? | Agente rosario | ✅ |
| `203cb773-48df-447a-8b9c-5694be9f7760` | Leer flag humano | Agente rosario | ✅ |
| `01cfbe8c-8e8e-498f-ab75-e53da91059c8` | Verificar label humano | Agente rosario | ✅ |
| `74b1163a-d195-4eaa-8b61-7046cacc3620` | Edit Fields | Agente rosario | ✅ |
| `4d317869-ad4c-44c2-a6ca-4074ccbd11e9` | Guardar en buffer | Agente rosario | ✅ |
| `49864d02-5bc0-4d51-9f4f-9dc7ccbb835a` | Wait | Agente rosario | ✅ |
| `1da04847-2e5d-440f-a18e-02b9669b9485` | Leef buffer | Agente rosario | ✅ |
| `d8492071-6978-43ea-8608-ceac40f15082` | Verificar debounce | Agente rosario | ✅ |
| `3ac9e304-289b-4c42-bb7a-4f4236801f1b` | Borrar buffer | Agente rosario | ✅ |
| `4d1ba227-657d-4a26-b6b0-89ae91a1f42a` | Split Out | Agente rosario | ✅ |
| `a8516e6b-ead8-4cee-8615-71e5011a19df` | Parsear mensaje | Agente rosario | ✅ |
| `af30080f-ea1e-47e3-b8c6-ac872e5803a4` | Switch1 | Agente rosario | ✅ |
| `1226d328-26c9-49ba-81c7-6a2de6646155` | Datos texto | Agente rosario | ✅ |
| `dbd8a2a3-13e4-41f3-9459-41a9f44bcffb` | Descarga Audio | Agente rosario | ✅ |
| `2ef35cb2-0f38-4891-a15e-fde37d34acb2` | OpenAI | Agente rosario | ✅ |
| `909026a9-3081-4621-b7af-52512bfe1889` | Mensaje Audio1 | Agente rosario | ✅ |
| `8528f8cb-9262-46e1-b6cb-2ff709daa064` | Merge | Recepción anterior | ✅ |
| `f116a949-57aa-4131-a342-29b82ed37153` | Unir mensajes | Recepción de mensajes | ✅ |
| `1a3d331e-01a5-4e1c-891b-209acd335525` | Contar Mensajes Previos | Agente rosario | ✅ |
| `1aeac7a3-314e-4887-8ddb-2f8e6bc5bff0` | Es Primer Mensaje | Agente rosario | ✅ |
| `880c8a11-74dd-4fb9-baee-2a7a2a2ca0d8` | Datos para Flujo Principal | Recepción anterior | ✅ |
| `5586e665-92f5-4d4d-b472-b45f3f04c8e9` | Datos para Flujo Principal (No es primer mensaje) | Recepción anterior | ✅ |
| `873112f0-ceba-401a-afe5-d61c0cd49f34` | ¿Es agente humano? | Agente rosario | ✅ |
| `a92c9071-91eb-47f1-82a0-a459740a2cab` | Marcar humano activo | Agente rosario | ✅ |
| `aed029d2-4cbb-4577-9030-b127fcb120f6` | Call 'Cerebro del agente' | Recepción anterior | ✅ |
| `3ac3ac6d-673e-48ca-979c-c5fa5415b2f0` | Call 'Cerebro del agente'1 | Recepción anterior | ✅ |

## Historial de cambios
- 2026-07-15: Creación del archivo a partir de la plantilla `node-list.md`, con las 28 notas de nodo ya escritas en `nodos/`.
- 2026-07-21: Agregada fila `Merge mensajes` (nodo nuevo, fix de doble ejecución). Corregidos ID y workflow de `Unir mensajes` a los valores reales del workflow activo "Recepción de mensajes" (el resto de las filas todavía referencian IDs de "Agente rosario" y quedan pendientes de una revisión completa si hace falta).
- 2026-07-24: Reconciliado contra `flows/Recepción de mensajes/Recepción anterior(1).json` (fuente de verdad elegida por Dueño, no `Recepción de mensajes(3).json`). Eliminadas las filas `Execute a SQL query` y `No Operation, do nothing` (no existen en ese JSON — notas borradas de `nodos/`). Agregadas las filas `Call 'Cerebro del agente'` y `Call 'Cerebro del agente'1` (nodos nuevos, notas creadas). Renombrada `Merge mensajes` → `Merge` (mismo rol, nodo renombrado en n8n). Corregidos ID/workflow de `Webhook` (antes "Webhook1"), `Datos para Flujo Principal` y `Datos para Flujo Principal (No es primer mensaje)` (antes "...(No)") para que coincidan con el JSON activo. El resto de las filas todavía referencia IDs de "Agente rosario"/workflows anteriores — el nombre visible coincide con el nodo actual, pero el ID es una revisión pendiente si hace falta exactitud total.
