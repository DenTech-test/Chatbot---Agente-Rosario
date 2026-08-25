# Índice del flujo: Notificación de errores

## Visión global

Mini-flujo reusable que avisa por Telegram cuando "Recepción anterior" o "Cerebro del agente" fallan en producción. Empieza en `Error Trigger` (disparado por n8n cuando otro workflow que lo referencia como Error Workflow falla) y termina en `Send a text message`, que manda el aviso al chat privado de Dueño.

Fuente de verdad: workflow "Notificación de error" en n8n (id `GauPCQRT2vpzfG9C`).

## Nodos principales

- `01-error-trigger.md` → recibe los datos del error cuando otro workflow falla.
- `02-send-a-text-message.md` → arma y envía el aviso a Telegram.

## Conexiones y lógica

### Aviso de error

- **`Error Trigger` → `Send a text message`**
  - **Razón**: en cuanto llega el error, se arma el mensaje y se manda — sin pasos intermedios ni lógica condicional.
  - **Lógica**: el mensaje de Telegram usa `{{ $json.workflow.name }}`, `{{ $json.execution.lastNodeExecuted }}`, `{{ $json.execution.error.message }}` y `{{ $json.execution.url }}`, todos expuestos directamente por `Error Trigger`.

## Configuración en los flujos que usan este mini-flujo (no son nodos de este workflow)

- **"Recepción anterior"** → Settings → Error Workflow → "Notificación de error".
- **"Cerebro del agente"** → Settings → Error Workflow → "Notificación de error".

Sin lógica condicional agregada: cualquier error de cualquiera de los dos flujos activos genera el mismo aviso. Si en el futuro hace falta distinguir errores críticos de menores, se revisa entonces.

## Estado actual del flujo

- **Implementados**: `Error Trigger` → Telegram, referenciado como Error Workflow en los dos flujos activos. Probado con un error real de producción (no solo prueba manual): 3 avisos entregados correctamente el 2026-07-25 por un bug de INSERT en "Cerebro del agente" (ver `nodos/nodos-cerebro-del-agente/16-guardar-respuesta-del-agente.md`).
- **En desarrollo**: N/A.
- **Pendientes**: ninguno — flujo completo y confirmado.

## Historial de cambios

- 2026-07-25: Creación del archivo siguiendo la plantilla de `guías de escritura/2. index/readme-index.md`, a partir del workflow "Notificación de error" en n8n. Cierra el único pendiente que quedaba del plan de "Recepción de mensajes" del 2026-07-16.
