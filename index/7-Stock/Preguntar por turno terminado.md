# Índice del flujo: Preguntar por turno terminado

## Visión global

Cron que corre cada 15 minutos entre las 8 y las 21 horas (hora de {{CIUDAD}})
y le pregunta al dentista por WhatsApp, 15 minutos después de que termina un
turno, si estuvo todo en orden (decisión 32, paso 34c de
`today's plan/control-de-stock.md`). Si el dentista contesta, el agente Stock
cierra los turnos preguntados. Es un duplicado de `Enviar cierre de día` con
otro disparador y otra consulta de dentistas. Apagado a propósito hasta el
paso 46; sin `errorWorkflow`.

## Nodos principales

**Selección de dentistas**
- `01-schedule-trigger1.md` → cron `*/15 8-21 * * *`.
- `02-dentistas-a-revisar.md` → dentistas con un turno que terminó hace entre 0 y 15 minutos (más los 15 de espera).
- `03-loop-over-items.md` → los recorre de a uno.

**Pendientes**
- `04-call-consultar-turnos-pendientes-de-cierre.md` → trae todos los turnos sin marcar.
- `05-tiene-pendientes.md` → si no hay, pasa al siguiente.
- `06-tiene-conversacion.md` → si no tiene conversación, avisa por Telegram.

**Mensaje**
- `07-armar-pregunta.md` → texto para un turno o para varios.
- `08-enviar-pregunta-al-dentista.md` → lo manda por Chatwoot.
- `09-guardar-pregunta-en-el-historial.md` → lo guarda en `mensajes_historial`.

**Avisos por Telegram**
- `10-avisar-gap-por-telegram.md` → dentista sin conversación.
- `11-avisar-falla-de-envio-por-telegram.md` → falló el envío por Chatwoot.

## Conexiones y lógica

### Selección de dentistas

- **`Schedule Trigger1` → `Dentistas a revisar`** (Output 0)
  - **Razón**: arrancar la corrida cada 15 minutos.
  - **Lógica**: el ítem vacío no se usa.

- **`Dentistas a revisar` → `Loop Over Items`** (Output 0)
  - **Razón**: procesar un dentista por vez.
  - **Lógica**: un ítem por dentista con un turno recién terminado. La mayoría de las corridas devuelve 0 filas y el flujo termina acá (sin `alwaysOutputData`).

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `Loop Over Items` Output 0 (`done`) | ya no quedan dentistas | ninguno (fin) |
| `Loop Over Items` Output 1 (`loop`) | hay un dentista | `Call 'Consultar turnos pendientes de cierre'` |

### Pendientes

- **`Loop Over Items` → `Call 'Consultar turnos pendientes de cierre'`** (Output 1)
  - **Razón**: traer la lista completa de pendientes, no solo el turno que acaba de terminar.
  - **Lógica**: `dentista_id` como número; siempre devuelve un ítem.

- **`Call 'Consultar turnos pendientes de cierre'` → `¿Tiene pendientes?`** (Output 0)
  - **Razón**: no preguntar si ya se marcó todo.
  - **Lógica**: `$json.cantidad > 0`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `¿Tiene pendientes?` Output 0 (true) | `cantidad > 0` | `¿Tiene conversación?` |
| `¿Tiene pendientes?` Output 1 (false) | sin pendientes | `Loop Over Items` |

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `¿Tiene conversación?` Output 0 (true) | `conversation_id` no vacío | `Armar pregunta` |
| `¿Tiene conversación?` Output 1 (false) | sin conversación registrada | `Avisar gap por telegram` |

### Mensaje

- **`Armar pregunta` → `Enviar pregunta al dentista`** (Output 0)
  - **Razón**: mandar el texto.
  - **Lógica**: `mensajePregunta` va como `content` del POST a Chatwoot.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `Enviar pregunta al dentista` Output 0 | envío correcto | `Guardar pregunta en el historial` |
| `Enviar pregunta al dentista` Output 1 (error, `continueErrorOutput`) | falló el POST | `Avisar falla de envío por telegram` |

- **`Guardar pregunta en el historial` → `Loop Over Items`** (Output 0)
  - **Razón**: que el agente Stock vea la pregunta cuando el dentista conteste.
  - **Lógica**: `INSERT` en `mensajes_historial` (`rol = 'assistant'`), `onError: continueRegularOutput`. Vuelve al loop.

### Avisos por Telegram

- **`Avisar gap por telegram` → `Loop Over Items`** (Output 0)
  - **Razón**: avisar a Dueño y seguir.
  - **Lógica**: "no pude mandar la pregunta del turno terminado… no tiene una conversación registrada".

- **`Avisar falla de envío por telegram` → `Loop Over Items`** (Output 0)
  - **Razón**: igual, para la falla de Chatwoot.
  - **Lógica**: "… falló el envío por Chatwoot".

## Notas del canvas

Sin sticky notes.

## Estado actual del flujo

- **Implementados**: los 11 nodos; probado 5/5 por WhatsApp el 2026-09-23 (paso 34c).
- **En desarrollo**: ninguno.
- **Pendientes**: activarlo en el paso 46; `errorWorkflow` al activarlo; el nodo del trigger se llama `Schedule Trigger1` por venir de un duplicado.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Consultar turnos pendientes de cierre'` | Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`) | Traer los turnos terminados y sin marcar (con la marca de cuáles ya se preguntaron) |

## Historial de cambios

- 2026-09-23 (paso 34c): workflow creado como duplicado de `Enviar cierre de día`; se corrigió a mano `settings.timezone`.
- 2026-09-28 (L10c): índice nuevo, escrito contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
