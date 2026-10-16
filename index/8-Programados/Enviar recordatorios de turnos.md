# Índice del flujo: Enviar recordatorios de turnos

## Visión global

Consulta cada 15 minutos los recordatorios configurados, reserva cada aviso y llama a Avisar al paciente. Registra el resultado y continúa el lote ante fallas. Se documenta exclusivamente el borrador: active=false, activeVersionId=null. El cron está APAGADO a propósito hasta la salida; publicarlo lo prende.

- **ID**: `I8WHgH3sbXWp5EE8`.
- **updatedAt**: `2026-10-16T02:09:43.952Z` (verificado también con search_workflows).
- **Versión documentada**: `2209ba75-643b-4b1e-99f9-75d1b96c6035`.
- **Configuración del workflow**: `{"executionOrder":"v1","availableInMCP":true,"errorWorkflow":"GauPCQRT2vpzfG9C","timezone":"America/Argentina/Buenos_Aires"}`.
- **Ubicación**: 8-Programados; cron, junto a los barridos programados.

## Nodos principales

- [01 Schedule Trigger](<../../nodos/8-Programados/Enviar recordatorios de turnos/01-schedule-trigger.md>) — Programa una corrida cada 15 minutos.
- [02 Avisos que tocan](<../../nodos/8-Programados/Enviar recordatorios de turnos/02-avisos-que-tocan.md>) — Consulta los avisos activos que tocan para turnos confirmados.
- [03 Loop Over Items](<../../nodos/8-Programados/Enviar recordatorios de turnos/03-loop-over-items.md>) — Procesa los candidatos de a uno con batchSize=1.
- [04 Reservar aviso](<../../nodos/8-Programados/Enviar recordatorios de turnos/04-reservar-aviso.md>) — Reserva una fila de recordatorios_enviados antes de enviar y solo si el turno sigue vigente.
- [05 ¿Se reservó?](<../../nodos/8-Programados/Enviar recordatorios de turnos/05-se-reservo.md>) — Envía solo si la reserva devolvió id.
- [06 Armar recordatorio](<../../nodos/8-Programados/Enviar recordatorios de turnos/06-armar-recordatorio.md>) — Arma el recordatorio con nombre opcional, día, hora y dentista.
- [07 Call 'Avisar al paciente'](<../../nodos/8-Programados/Enviar recordatorios de turnos/07-call-avisar-al-paciente.md>) — Llama a Avisar al paciente y espera su resultado.
- [08 Marcar resultado](<../../nodos/8-Programados/Enviar recordatorios de turnos/08-marcar-resultado.md>) — Marca enviado, sin_conversacion o fallido en la fila ya reservada.
- [09 Avisar falla al reservar por Telegram](<../../nodos/8-Programados/Enviar recordatorios de turnos/09-avisar-falla-al-reservar-por-telegram.md>) — Avisa que falló reservar el aviso y que no se mandó.
- [10 Avisar falla al marcar por Telegram](<../../nodos/8-Programados/Enviar recordatorios de turnos/10-avisar-falla-al-marcar-por-telegram.md>) — Avisa que no se pudo guardar el resultado y quedó reservado.

## Conexiones y lógica

### Schedule Trigger

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Schedule Trigger` | `main` / 0 | `Avisos que tocan` / 0 | Consulta los avisos activos que tocan para turnos confirmados. |

### Avisos que tocan

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Avisos que tocan` | `main` / 0 | `Loop Over Items` / 0 | Procesa los candidatos de a uno con batchSize=1. |

### Loop Over Items

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Loop Over Items` | `main` / 1 | `Reservar aviso` / 0 | Reserva una fila de recordatorios_enviados antes de enviar y solo si el turno sigue vigente. |

### Reservar aviso

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Reservar aviso` | `main` / 0 | `¿Se reservó?` / 0 | Salida normal (con alwaysOutputData puede emitir vacío). Envía solo si la reserva devolvió id. |
| `Reservar aviso` | `main` / 1 | `Avisar falla al reservar por Telegram` / 0 | Salida de error. Avisa que falló reservar el aviso y que no se mandó. |

### ¿Se reservó?

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `¿Se reservó?` | `main` / 0 | `Armar recordatorio` / 0 | Rama true de la condición documentada en la nota del nodo. Arma el recordatorio con nombre opcional, día, hora y dentista. |
| `¿Se reservó?` | `main` / 1 | `Loop Over Items` / 0 | Rama false de la condición documentada en la nota del nodo. Procesa los candidatos de a uno con batchSize=1. |

### Armar recordatorio

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Armar recordatorio` | `main` / 0 | `Call 'Avisar al paciente'` / 0 | Llama a Avisar al paciente y espera su resultado. |

### Call 'Avisar al paciente'

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Call 'Avisar al paciente'` | `main` / 0 | `Marcar resultado` / 0 | Marca enviado, sin_conversacion o fallido en la fila ya reservada. |

### Marcar resultado

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Marcar resultado` | `main` / 0 | `Loop Over Items` / 0 | Salida normal (con alwaysOutputData puede emitir vacío). Procesa los candidatos de a uno con batchSize=1. |
| `Marcar resultado` | `main` / 1 | `Avisar falla al marcar por Telegram` / 0 | Salida de error. Avisa que no se pudo guardar el resultado y quedó reservado. |

### Avisar falla al reservar por Telegram

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Avisar falla al reservar por Telegram` | `main` / 0 | `Loop Over Items` / 0 | Procesa los candidatos de a uno con batchSize=1. |

### Avisar falla al marcar por Telegram

| Origen | Tipo / output | Destino / input | Razón y lógica |
|---|---|---|---|
| `Avisar falla al marcar por Telegram` | `main` / 0 | `Loop Over Items` / 0 | Procesa los candidatos de a uno con batchSize=1. |

Output 0 (done) de Loop Over Items queda sin conectar. Todos los retornos del lote se listan arriba; no hay otras conexiones.

## Decisiones y porqué

- Reserva antes del envío con UNIQUE(turno_id,aviso_orden,turno_inicio): evita mensajes y cobros duplicados en corridas repetidas o simultáneas; un horario nuevo puede volver a tener sus avisos (decisión 5).
- Sin reintento, incluso si falla: ante entrega incierta se conserva la reserva para evitar otro mensaje o cobro y se avisa por Telegram (decisión 5).
- Silencio en la hora prevista y en la hora de selección/envío ($1): la tolerancia de una hora no debe trasladar un aviso nocturno a la mañana ni hacer que uno diurno salga de noche (decisiones 2 y 6). La consulta mide ambas horas al seleccionar; no hay una nueva guarda de hora por ítem.
- Releer el turno al reservar: durante el lote puede haberse cancelado, movido o entrado en renegociación; el INSERT comprueba estado, horario y ausencia de negociación pendiente (decisión 10).
- Guardar también en la memoria del chat mediante Avisar al paciente: el Cerebro ve a qué turno responde el paciente (decisión 4).
- Último alta/cambio anterior al momento del aviso: evita recordar inmediatamente un turno recién reservado; se usa turnos_eventos porque turnos.updated_at no se mueve (decisión 6).
- Cron sin publicar hasta la salida: faltan la plantilla Meta y los valores D1; publicarlo activa el disparador (decisión 7 y Resultados de Probar).

## Estado actual del flujo

- **Implementados**: 10 nodos y 13 conexiones del BORRADOR; Schedule Trigger cada 15 minutos. No existe versión publicada.
- **En desarrollo**: N/A en la construcción de este encargo.
- **Pendientes**: cargar D1, preparar plantilla Meta y publicar/activar como parte de la salida; prueba con turno de Dueño. Ninguna corrida automática habilitada.
- **Reemplazo**: junto con Avisar al paciente reemplaza Recordatorios de Turnos (Polling 24h y 2h) (`UOo3hU205nVtblCs`); el viejo figura inactivo en search_workflows, pero su estado de archivo no es verificable por get_workflow_details porque no tiene MCP access.
- **Pruebas del plan**: casos 1-19 ✅ y 16 corridas manuales, ninguna por trigger. Regresión A7 ❌ preexistente: tema 48, a resolver antes de salir. Esta documentación no ejecuta pruebas.
- **Observación (a)**: Observación (a) de «Resultados de Probar»: con `alwaysOutputData: true` y `onError: continueErrorOutput`, un fallo sale por las dos salidas: error y un ítem vacío por la normal. En Reservar aviso, la normal pasa por ¿Se reservó? → false; en Marcar resultado vuelve directo al loop. En la ejecución 14634 hubo 4 vueltas al loop para 2 ítems: no repitió ni salteó ítems, pero los Telegram llegaron cruzados. Se documenta lo observado, sin cambiar el cableado.

## Historial de cambios

- 2026-10-16: documentación inicial leída del workflow real con n8n-nativo; cada nodo y conexión documentado, y updatedAt confirmado con search_workflows. Motivos tomados de [recordatorios-configurables.md](<../../Archivo/Recordatorios/planes/2026-10-16.md>), decisiones y Resultados de Probar.

