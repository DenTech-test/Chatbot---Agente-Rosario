# Índice del flujo: Notificación de error

## Visión global

Mini-flujo reusable que avisa por Telegram cuando otro workflow (que lo
referencia como Error Workflow en Settings) falla en producción. Empieza en
`Error Trigger` (disparado por n8n automáticamente) y termina en `Send a
text message`, que manda el aviso al chat privado de Dueño. Workflow
"Notificación de error" en n8n (id `GauPCQRT2vpzfG9C`).

Se documenta por nodo (no `workflow.md`) aunque tiene solo 2 nodos y ninguna
rama: ya existían notas por nodo bien detalladas en `Archivo/notificación
de errores/nodes/` — se mantiene el formato por la excepción de la sección
"Decisiones" de `documentacion-flujos.md` (pasarlo a una sola nota sería
trabajo sin ganancia).

## Nodos principales

- `01-error-trigger.md` → recibe los datos del error cuando otro workflow falla.
- `02-send-a-text-message.md` → arma y envía el aviso a Telegram.

## Conexiones y lógica

### Aviso de error

- **`Error Trigger` → `Send a text message`**
  - **Razón**: en cuanto llega el error, se arma el mensaje y se manda —
    sin pasos intermedios ni lógica condicional.
  - **Lógica**: el mensaje de Telegram usa `{{ $json.workflow.name }}`,
    `{{ $json.execution.lastNodeExecuted }}`,
    `{{ $json.execution.error.message }}` y `{{ $json.execution.url }}`,
    todos expuestos directamente por `Error Trigger`.

## Quién lo usa como Error Workflow (no son nodos de este workflow)

| Workflow | `settings.errorWorkflow` | Confirmado en |
|---|---|---|
| Recepción anterior | "Notificación de error" (`GauPCQRT2vpzfG9C`) | L1 |
| Cerebro del agente | "Notificación de error" (`GauPCQRT2vpzfG9C`) | L2 |
| Agendar turno | no seteado | L3 |
| Resto de los workflows documentados (L1-L7) | no confirmado en esta operación | — |

Sin lógica condicional agregada en este mini-flujo: cualquier error de
cualquier workflow que lo tenga configurado genera el mismo aviso.

## Estado actual del flujo

- **Implementados**: `Error Trigger` → Telegram, referenciado como Error
  Workflow en al menos "Recepción anterior" y "Cerebro del agente". Probado
  con un error real de producción (no solo prueba manual): 3 avisos
  entregados correctamente el 2026-07-25 por un bug de INSERT en "Cerebro
  del agente".
- **En desarrollo**: ninguno.
- **Pendientes**: ninguno propio de este workflow. Confirmar qué otros
  workflows (de los ~22 restantes ya documentados) lo tienen configurado
  como Error Workflow — ver "A confirmar con Dueño" del node-list.

## Historial de cambios

- 2026-07-25: Creación del workflow y primera documentación (en
  `Archivo/notificación de errores/`), a partir del workflow "Notificación
  de error" en n8n. Cerró el único pendiente que quedaba del plan de
  "Recepción de mensajes" del 2026-07-16.
- 2026-09-24 (L8): documentación movida a `nodos/8-Programados/Notificación
  de error/` y este índice reescrito en `index/8-Programados/`. Releído
  contra n8n (updatedAt 2026-07-25T03:34:49.029Z, sin cambios): los 2 nodos
  coincidían exactos con la versión archivada, salvo el texto literal
  completo del mensaje de Telegram (antes solo expresiones sueltas) y la
  tabla de "quién lo usa como Error Workflow" (antes solo mencionaba
  "Recepción anterior" y "Cerebro del agente" de memoria del plan viejo de
  2026-07-16, ahora confirmada contra lo leído en los lotes L1-L3).
- 2026-09-24 (cierre del lote L8): corregido el texto literal de la nota 02
  (`Send a text message`) — el subagente anterior lo había escrito con los
  cuatro datos en párrafos separados; el valor real en n8n es una sola línea
  física, sin saltos de línea.
