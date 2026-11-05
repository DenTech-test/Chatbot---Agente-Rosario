# Grupo: 7-Stock

## Qué hace este grupo

El control de stock de insumos del consultorio. El dentista le escribe al
"Asesor dentista", que pasa las consultas y avisos de insumos y de asistencia
al agente "Stock" (desde el 2026-09-29, un clasificador los separa antes de
que hable el Asesor); ese agente consulta y ajusta el stock, cierra turnos
(descuenta por receta), registra recuentos y da de alta insumos con 8 tools
propias. Después de cada cambio se refresca la planilla espejo de Google
Sheets (la "pantalla" de stock). Además hay 6 crons que corren solos (hoy
**apagados a propósito** hasta el paso 46, el paso a datos reales de
`today's plan/control-de-stock.md`): 3 le escriben al dentista por Chatwoot
(cierre de día, pregunta por turno terminado y recuento), uno cierra en
silencio los turnos sin marcar (barrido), uno refresca la planilla y otro arma
la lista de compra. Los crons de cierre, pregunta y recuento conservan sus guardas. El cron de listas usa `avisos_stock_activos`, `lista_enviada_para` y `recordada_at`; sigue sin publicar hasta el paso 46.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Stock | `p3z8kXAtFMURi26C` | Por nodo | Agente de stock: consulta/ajusta insumos, cierra turnos, recuenta y da de alta insumos | `nodos/7-Stock/Stock/`, `index/7-Stock/Stock.md` |
| Consultar stock | `BcSkTYcF7NFZAuyK` | Simple (`workflow.md`) | Lee los insumos del consultorio | `nodos/7-Stock/Consultar stock/workflow.md` |
| Ajustar stock | `EDgQdsBlFBtw5kWW` | Por nodo | Ajuste manual con signo de un insumo; refresca la planilla | `nodos/7-Stock/Ajustar stock/`, `index/7-Stock/Ajustar stock.md` |
| Agregar insumo | `8vA87uY3ucUcZoJ7` | Por nodo | Alta de un insumo nuevo; refresca la planilla | `nodos/7-Stock/Agregar insumo/`, `index/7-Stock/Agregar insumo.md` |
| Registrar cierre de día | `fsXcGxrDrZO6IbQS` | Simple (`workflow.md`) | Cierra turnos terminados y descuenta el consumo por receta | `nodos/7-Stock/Registrar cierre de día/workflow.md` |
| Registrar recuento | `dMjF0o2XoLA8Ykgn` | Simple (`workflow.md`) | Fija el stock por conteo físico | `nodos/7-Stock/Registrar recuento/workflow.md` |
| Consultar turnos pendientes de cierre | `JJPA73cGR1wTesUs` | Simple (`workflow.md`) | Lista los turnos terminados sin marcar de un dentista | `nodos/7-Stock/Consultar turnos pendientes de cierre/workflow.md` |
| Sincronizar pantalla de stock | `Cycu3ROINJr965W0` | Por nodo | Reescribe las pestañas `Stock` y `Movimientos <mes> <año>` de la planilla | `nodos/7-Stock/Sincronizar pantalla de stock/`, `index/7-Stock/Sincronizar pantalla de stock.md` |
| Generar lista de compras | `01UuCF3kex78L22W` | Simple (`workflow.md`) | Arma la lista de compra de un consultorio | `nodos/7-Stock/Generar lista de compras/workflow.md` |
| Generar lista de compra (cron) | `Ih33GYNAknuIGfEu` | Por nodo | Borrador sin publicar hasta paso 46: listas, fechas, recordatorio y críticos a las 09:00; reintentos de lista a las 13:00 y 17:00 | `nodos/7-Stock/Generar lista de compra/`, `index/7-Stock/Generar lista de compra.md` |
| Actualizar planilla de stock (cron) | `Dr5qi021lbslILWt` | Simple (`workflow.md`) | Cron diario 07:00: refresca la planilla | `nodos/7-Stock/Actualizar planilla de stock/workflow.md` |
| Enviar cierre de día (cron) | `1nqFcnLYryrgBMPw` | Por nodo | Cron diario 20:00: pregunta al dentista por los turnos sin marcar | `nodos/7-Stock/Enviar cierre de día/`, `index/7-Stock/Enviar cierre de día.md` |
| Barrido de turnos sin confirmar (cron) | `E4G8z2LvH7jl2XnI` | Por nodo | Cron diario 06:00: cierra en silencio los turnos sin marcar, con descuento sin confirmar | `nodos/7-Stock/Barrido de turnos sin confirmar/`, `index/7-Stock/Barrido de turnos sin confirmar.md` |
| Preguntar por turno terminado (cron) | `anwvewnEPNwMX41E` | Por nodo | Cron cada 15 min (8-21 h, salvo 20:00): pregunta 15 min después de que termina un turno | `nodos/7-Stock/Preguntar por turno terminado/`, `index/7-Stock/Preguntar por turno terminado.md` |
| Enviar recuento (cron) | `edqoK2zhxq12Gl84` | Por nodo | Cron diario 07:00: pide el recuento cuando está vencido | `nodos/7-Stock/Enviar recuento/`, `index/7-Stock/Enviar recuento.md` |
| Avisar a dentistas del consultorio | `otYrSWpO3WHdnBSQ` | Por nodo | Envía un aviso de stock a los dentistas del consultorio y devuelve cuántos lo recibieron. | `nodos/7-Stock/Avisar a dentistas del consultorio/`, `index/7-Stock/Avisar a dentistas del consultorio.md` |
| Consultar listas de compra | `27GBsHNEeRAzJe98` | Simple (`workflow.md`) | Consulta las listas pendientes y las compras recientes del consultorio del dentista. | `nodos/7-Stock/Consultar listas de compra/`, `index/7-Stock/Consultar listas de compra.md` |
| Registrar compra | `nYSR0XPXOvnZEz0b` | Por nodo | Confirma listas de compra una sola vez, actualiza el stock y avisa al resto del consultorio. | `nodos/7-Stock/Registrar compra/`, `index/7-Stock/Registrar compra.md` |
| Avisar críticos | `GQnLCLDo45VTzuBd` | Por nodo | Avisa los insumos críticos por consultorio y permite reintentar cuando nadie recibe el mensaje. | `nodos/7-Stock/Avisar críticos/`, `index/7-Stock/Avisar críticos.md` |

## Cómo se llaman entre sí y con otros grupos

| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|
| Asesor dentista (`3-Dentista`) → `Call 'Stock'` | Stock (`p3z8kXAtFMURi26C`) | Derivar consultas/avisos de insumos y asistencia (Execute Workflow) |
| Stock → `Call 'Consultar stock'` | Consultar stock (`BcSkTYcF7NFZAuyK`) | Leer insumos del consultorio (toolWorkflow) |
| Stock → `Call 'Ajustar stock'` | Ajustar stock (`EDgQdsBlFBtw5kWW`) | Ajuste manual con signo (toolWorkflow) |
| Stock → `Call 'Consultar turnos pendientes de cierre'` | Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`) | Turnos terminados sin marcar (toolWorkflow) |
| Stock → `Call 'Registrar cierre de día'` | Registrar cierre de día (`fsXcGxrDrZO6IbQS`) | Cerrar turnos y descontar por receta (toolWorkflow) |
| Stock → `Call 'Registrar recuento'` | Registrar recuento (`dMjF0o2XoLA8Ykgn`) | Fijar stock por conteo físico (toolWorkflow) |
| Stock → `Call 'Agregar insumo'` | Agregar insumo (`8vA87uY3ucUcZoJ7`) | Alta de insumo nuevo (toolWorkflow) |
| Ajustar stock → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Refrescar la planilla (Execute Workflow) |
| Registrar cierre de día → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Refrescar la planilla (Execute Workflow) |
| Registrar recuento → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Refrescar la planilla (Execute Workflow) |
| Agregar insumo → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Refrescar la planilla (Execute Workflow) |
| Actualizar planilla de stock → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Refresco diario de las 07:00 (Execute Workflow) |
| Generar lista de compra (borrador sin publicar, paso 46) → `Call 'Generar lista de compras'` | Generar lista de compras (`01UuCF3kex78L22W`) | Armar la lista de cada consultorio con compra mañana (Execute Workflow) |
| Enviar cierre de día → `Call 'Consultar turnos pendientes de cierre'` | Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`) | Traer los turnos sin marcar de cada dentista (Execute Workflow) |
| Preguntar por turno terminado → `Call 'Consultar turnos pendientes de cierre'` | Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`) | Traer los turnos sin marcar, con la marca de los ya preguntados (Execute Workflow) |
| Barrido de turnos sin confirmar → `Call 'Registrar cierre de día'` | Registrar cierre de día (`fsXcGxrDrZO6IbQS`) | Cerrar en silencio con `confirmado: false` (Execute Workflow) |
| Stock → `Call 'Consultar listas de compra'` | Consultar listas de compra (`27GBsHNEeRAzJe98`) | toolWorkflow |
| Stock → `Call 'Registrar compra'` | Registrar compra (`nYSR0XPXOvnZEz0b`) | toolWorkflow |
| Sincronizar pantalla de stock → `Call 'Avisar críticos'` | Avisar críticos (`GQnLCLDo45VTzuBd`) | Execute Workflow |
| Registrar compra → `Call 'Sincronizar pantalla de stock'` | Sincronizar pantalla de stock (`Cycu3ROINJr965W0`) | Execute Workflow |
| Registrar compra → `Call 'Avisar a dentistas del consultorio'` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | Execute Workflow |
| Avisar críticos → `Call 'Avisar a dentistas del consultorio'` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | Execute Workflow |
| Generar lista de compra (borrador sin publicar, paso 46) → `Call 'Avisar a dentistas del consultorio'` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | Execute Workflow |
| Generar lista de compra (borrador sin publicar, paso 46) → `Call 'Avisar a dentistas del consultorio'1` | Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`) | Execute Workflow |
| Generar lista de compra (borrador sin publicar, paso 46) → `Call 'Avisar críticos'` | Avisar críticos (`GQnLCLDo45VTzuBd`) | Execute Workflow |
| Enviar recuento (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Enviar cierre de día (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Preguntar por turno terminado (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Barrido de turnos sin confirmar (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Actualizar planilla de stock (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Generar lista de compra (borrador apagado, paso 46) → `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |

Enviar recuento no llama a ningún workflow: sus respuestas las procesa el
agente Stock (`Registrar recuento`) cuando el dentista contesta por WhatsApp.
Ningún cron llama a "Sincronizar pantalla de stock" salvo "Actualizar planilla
de stock".

## Historial de cambios

- 2026-09-28 (L10c): creado con los 15 workflows de `7-Stock` documentados en
  L10a, L10b y L10c y las 15 llamadas del grupo (más `Asesor dentista →
  Call 'Stock'`, del grupo `3-Dentista`), leídas de las notas, los
  `workflow.md` y los index; los 4 crons del L10c se leyeron contra n8n. Los 6
  crons siguen apagados (`active: false`) hasta el paso 46.
- 2026-10-01: Stock revisado contra n8n (prompt v11, credencial nueva, `promptCacheKey`); "Asesor dentista" llama a Stock desde dos nodos (`Call 'Stock'2` y `Call 'Stock'`).

- 2026-10-15: stock-lista-y-criticos: 4 workflows nuevos, 9 llamadas nuevas (2 tools de Stock, 1 de Sincronizar, 2 de Registrar compra, 1 de Avisar críticos y 3 del cron en borrador); 3 errorWorkflow propios nuevos. Generar lista de compra sigue sin publicar hasta paso 46.

- 2026-11-03: tanda 4; los seis crons en borrador apagado tienen `settings.errorWorkflow = GauPCQRT2vpzfG9C`, verificado en n8n-nativo. Hasta el paso 46 no se publican ni ejecutan automáticamente.
