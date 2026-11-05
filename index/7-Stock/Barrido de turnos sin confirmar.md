# Índice del flujo: Barrido de turnos sin confirmar

## Visión global

Registra un resultado por dentista y resume todas las fallas al terminar el barrido.

**Fuente**: `n8n-nativo.get_workflow_details`; `updatedAt: 2026-11-01T01:38:43.175Z`. En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).

## Nodos principales

- [01-schedule-trigger.md](<../../nodos/7-Stock/Barrido de turnos sin confirmar/01-schedule-trigger.md>) → `Schedule Trigger`.
- [02-dentistas-a-revisar.md](<../../nodos/7-Stock/Barrido de turnos sin confirmar/02-dentistas-a-revisar.md>) → `Dentistas a revisar`.
- [03-loop-over-items.md](<../../nodos/7-Stock/Barrido de turnos sin confirmar/03-loop-over-items.md>) → `Loop Over Items`.
- [04-call-registrar-cierre-de-dia.md](<../../nodos/7-Stock/Barrido de turnos sin confirmar/04-call-registrar-cierre-de-dia.md>) → `Call 'Registrar cierre de día'`.
- [05-marcar-resultado-del-dentista.md](<../../nodos/7-Stock/Barrido de turnos sin confirmar/05-marcar-resultado-del-dentista.md>) → `Marcar resultado del dentista`.
- [06-resumir-barrido.md](<../../nodos/7-Stock/Barrido de turnos sin confirmar/06-resumir-barrido.md>) → `Resumir barrido`.
- [07-hubo-fallos.md](<../../nodos/7-Stock/Barrido de turnos sin confirmar/07-hubo-fallos.md>) → `¿Hubo fallos?`.
- [08-avisar-fallas-del-barrido-por-telegram.md](<../../nodos/7-Stock/Barrido de turnos sin confirmar/08-avisar-fallas-del-barrido-por-telegram.md>) → `Avisar fallas del barrido por telegram`.

## Conexiones y lógica

- **`Schedule Trigger` → `Dentistas a revisar`** (main, salida 0, entrada 0).
  - **Razón**: Consulta los dentistas habilitados para el proceso. Sin filas, no tiene alwaysOutputData y el flujo se corta antes del loop.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Dentistas a revisar` → `Loop Over Items`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Loop Over Items` → `Resumir barrido`** (main, salida 0, entrada 0).
  - **Razón**: Al terminar el loop agrega total, fallo, fallidos y detalle. Permite emitir un único aviso con todos los dentistas que fallaron.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Resumir barrido` → `¿Hubo fallos?`** (main, salida 0, entrada 0).
  - **Razón**: True manda un resumen por Telegram; false termina sin aviso. No vuelve a ejecutar cierres.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`¿Hubo fallos?` → `Avisar fallas del barrido por telegram`** (main, salida 0, entrada 0).
  - **Razón**: Envía un solo resumen con los IDs fallidos y su detalle. No afirma que sus turnos se cerraron o que se descontó el stock; el nodo termina la rama.
  - **Lógica**: True; los parámetros y condiciones literales están en la nota del nodo.

- **`Loop Over Items` → `Call 'Registrar cierre de día'`** (main, salida 1, entrada 0).
  - **Razón**: Aplica el cierre automático con confirmado false y listas vacías. Captura los errores por la salida regular para marcarlos y seguir con el siguiente dentista.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Call 'Registrar cierre de día'` → `Marcar resultado del dentista`** (main, salida 0, entrada 0).
  - **Razón**: Conserva dentista_id y marca fallo por error o resultado error. Normaliza el mensaje y vuelve al loop para procesar al siguiente dentista.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

- **`Marcar resultado del dentista` → `Loop Over Items`** (main, salida 0, entrada 0).
  - **Razón**: Procesa un dentista por vuelta por la salida 1. En Barrido, done (salida 0) entrega los resultados a Resumir barrido.
  - **Lógica**: salida regular / loop según configuración; los parámetros y condiciones literales están en la nota del nodo.

## Llamadas a otros workflows

| Nodo | Workflow (ID) | Configuración |
|---|---|---|
| `Call 'Registrar cierre de día'` | `fsXcGxrDrZO6IbQS` | options: `{}`; onError: `continueRegularOutput` |
| `settings.errorWorkflow` | Notificación de error (`GauPCQRT2vpzfG9C`) | Errores de producción; no se dispara en pruebas manuales. |

## Estado actual del flujo

- **Implementados**: 8 nodos y 8 conexiones enumeradas individualmente.
- **En desarrollo**: Borrador apagado hasta el paso 46; no hay ejecución automática.
- **Pendientes**: Publicación y activación en el paso 46 con autorización de Dueño.

## Historial de cambios

- 2026-11-03: nodos y conexiones cotejados uno por uno con n8n-nativo; mantenimiento de tanda 4.
