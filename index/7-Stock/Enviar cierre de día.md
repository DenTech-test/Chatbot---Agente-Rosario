# Índice del flujo: Enviar cierre de día

## Visión global

Consulta los turnos pendientes y envía el cierre del día; una falla de consulta avisa y vuelve al loop.

**Fuente**: `n8n-nativo.get_workflow_details`; `updatedAt: 2026-10-22T03:21:42.295Z`. En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).

## Nodos principales

- [01-schedule-trigger.md](<../../nodos/7-Stock/Enviar cierre de día/01-schedule-trigger.md>) → `Schedule Trigger`.
- [02-dentistas-a-revisar.md](<../../nodos/7-Stock/Enviar cierre de día/02-dentistas-a-revisar.md>) → `Dentistas a revisar`.
- [03-loop-over-items.md](<../../nodos/7-Stock/Enviar cierre de día/03-loop-over-items.md>) → `Loop Over Items`.
- [04-call-consultar-turnos-pendientes-de-cierre.md](<../../nodos/7-Stock/Enviar cierre de día/04-call-consultar-turnos-pendientes-de-cierre.md>) → `Call 'Consultar turnos pendientes de cierre'`.
- [05-tiene-pendientes.md](<../../nodos/7-Stock/Enviar cierre de día/05-tiene-pendientes.md>) → `¿Tiene pendientes?`.
- [06-tiene-conversacion.md](<../../nodos/7-Stock/Enviar cierre de día/06-tiene-conversacion.md>) → `¿Tiene conversación?`.
- [07-armar-mensaje-de-cierre.md](<../../nodos/7-Stock/Enviar cierre de día/07-armar-mensaje-de-cierre.md>) → `Armar mensaje de cierre`.
- [08-enviar-cierre-al-dentista.md](<../../nodos/7-Stock/Enviar cierre de día/08-enviar-cierre-al-dentista.md>) → `Enviar cierre al dentista`.
- [09-guardar-cierre-en-el-historial.md](<../../nodos/7-Stock/Enviar cierre de día/09-guardar-cierre-en-el-historial.md>) → `Guardar cierre en el historial`.
- [10-avisar-gap-por-telegram.md](<../../nodos/7-Stock/Enviar cierre de día/10-avisar-gap-por-telegram.md>) → `Avisar gap por telegram`.
- [11-avisar-falla-de-envio-por-telegram.md](<../../nodos/7-Stock/Enviar cierre de día/11-avisar-falla-de-envio-por-telegram.md>) → `Avisar falla de envío por telegram`.
- [12-avisar-falla-de-consulta-por-telegram.md](<../../nodos/7-Stock/Enviar cierre de día/12-avisar-falla-de-consulta-por-telegram.md>) → `Avisar falla de consulta por telegram`.

## Conexiones y lógica

- **`Schedule Trigger` → `Dentistas a revisar`** (main, salida 0, entrada 0).
  - **Razón**: Consulta los dentistas habilitados para el proceso. Sin filas, no tiene alwaysOutputData y el flujo se corta antes del loop.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Dentistas a revisar` → `Loop Over Items`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Loop Over Items` → `Call 'Consultar turnos pendientes de cierre'`** (main, salida 1, entrada 0).
  - **Razón**: Consulta los pendientes del dentista. La salida regular evalúa pendientes; la salida 1 de error avisa por Telegram y vuelve al loop.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Call 'Consultar turnos pendientes de cierre'` → `¿Tiene pendientes?`** (main, salida 0, entrada 0).
  - **Razón**: Requiere cantidad mayor que 0. En Preguntar por turno terminado también rechaza esperando_cierre true desde las 20:00; antes de esa hora no bloquea por el cierre de anoche.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Tiene pendientes?` → `¿Tiene conversación?`** (main, salida 0, entrada 0).
  - **Razón**: Verifica que conversation_id del dentista actual no esté vacío; true arma el mensaje y false avisa por Telegram. En el recuento recibe un solo ítem agrupado por dentista.
  - **Lógica**: True; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Tiene conversación?` → `Armar mensaje de cierre`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: True; los parámetros y condiciones literales están en la nota del nodo.

- **`Armar mensaje de cierre` → `Enviar cierre al dentista`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Enviar cierre al dentista` → `Guardar cierre en el historial`** (main, salida 0, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Guardar cierre en el historial` → `Loop Over Items`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Enviar cierre al dentista` → `Avisar falla de envío por telegram`** (main, salida 1, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: salida de error; los parámetros y condiciones literales están en la nota del nodo.

- **`Avisar falla de envío por telegram` → `Loop Over Items`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Tiene conversación?` → `Avisar gap por telegram`** (main, salida 1, entrada 0).
  - **Razón**: Ejecuta los parámetros literales y entrega su resultado a los destinos enumerados.
  - **Lógica**: False; los parámetros y condiciones literales están en la nota del nodo.

- **`Avisar gap por telegram` → `Loop Over Items`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Tiene pendientes?` → `Loop Over Items`** (main, salida 1, entrada 0).
  - **Razón**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
  - **Lógica**: False; los parámetros y condiciones literales están en la nota del nodo.

- **`Call 'Consultar turnos pendientes de cierre'` → `Avisar falla de consulta por telegram`** (main, salida 1, entrada 0).
  - **Razón**: Informa la falla de la consulta de pendientes del dentista y vuelve al loop. continueRegularOutput evita cortar el lote si falla Telegram.
  - **Lógica**: salida de error; los parámetros y condiciones literales están en la nota del nodo.

- **`Avisar falla de consulta por telegram` → `Loop Over Items`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Configuración |
|---|---|---|
| `Call 'Consultar turnos pendientes de cierre'` | `JJPA73cGR1wTesUs` | options: `{}`; onError: `continueErrorOutput` |
| `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | Errores de producción; no se dispara en pruebas manuales. |

## Estado actual del flujo

- **Implementados**: 12 nodos y 16 conexiones enumeradas individualmente.
- **En desarrollo**: Borrador apagado hasta el paso 46; no hay ejecución automática.
- **Pendientes**: Publicación y activación en el paso 46 con autorización de Dueño.

## Historial de cambios

- 2026-09-20 (paso 34): workflow creado. 2026-09-20/21: estuvo activo por error y mandó dos WhatsApp reales; se apagó. 2026-09-22: guarda `hora_cierre_dia IS NOT NULL`.
- 2026-09-28 (L10c): índice nuevo, escrito contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
- 2026-11-03: nodos y conexiones cotejados uno por uno con n8n-nativo; mantenimiento de tanda 4.
