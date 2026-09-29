# Índice del flujo: Enviar cierre de día

## Visión global

Cron que todas las noches a las 20:00 (hora de {{CIUDAD}}) le pregunta a cada
dentista por los turnos terminados que quedaron sin marcar, con un mensaje de
WhatsApp por Chatwoot (decisión 8 y paso 34 de `today's plan/control-de-stock.md`).
La respuesta del dentista la procesa el agente Stock. Empieza en `Schedule
Trigger` y termina cuando el loop recorrió a todos los dentistas. Está
apagado a propósito (`active: false`) hasta el paso 46; no tiene
`errorWorkflow`.

## Nodos principales

**Selección de dentistas**
- `01-schedule-trigger.md` → reloj de las 20:00.
- `02-dentistas-a-revisar.md` → dentistas de consultorios con `hora_cierre_dia`.
- `03-loop-over-items.md` → los recorre de a uno.

**Pendientes**
- `04-call-consultar-turnos-pendientes-de-cierre.md` → trae los turnos sin marcar.
- `05-tiene-pendientes.md` → si no hay, pasa al siguiente dentista.
- `06-tiene-conversacion.md` → si no tiene conversación, avisa por Telegram.

**Mensaje**
- `07-armar-mensaje-de-cierre.md` → arma el texto con la lista de turnos.
- `08-enviar-cierre-al-dentista.md` → lo manda por Chatwoot.
- `09-guardar-cierre-en-el-historial.md` → lo guarda en `mensajes_historial`.

**Avisos por Telegram**
- `10-avisar-gap-por-telegram.md` → dentista sin conversación.
- `11-avisar-falla-de-envio-por-telegram.md` → falló el envío por Chatwoot.

## Conexiones y lógica

### Selección de dentistas

- **`Schedule Trigger` → `Dentistas a revisar`** (Output 0)
  - **Razón**: arrancar la corrida con la lista de destinatarios.
  - **Lógica**: sin transformación; el ítem vacío no se usa.

- **`Dentistas a revisar` → `Loop Over Items`** (Output 0)
  - **Razón**: procesar un dentista por vez.
  - **Lógica**: un ítem por dentista `{ dentista_id, dentista_nombre, telefono, conversation_id }`. Con 0 filas (sin `alwaysOutputData`) el flujo termina acá, sin hacer nada.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `Loop Over Items` Output 0 (`done`) | ya no quedan dentistas | ninguno (fin) |
| `Loop Over Items` Output 1 (`loop`) | hay un dentista | `Call 'Consultar turnos pendientes de cierre'` |

### Pendientes

- **`Loop Over Items` → `Call 'Consultar turnos pendientes de cierre'`** (Output 1)
  - **Razón**: saber qué turnos siguen sin marcar.
  - **Lógica**: manda `dentista_id` como número; el sub-workflow siempre devuelve un ítem (`cantidad: 0` si no hay nada).

- **`Call 'Consultar turnos pendientes de cierre'` → `¿Tiene pendientes?`** (Output 0)
  - **Razón**: no molestar al dentista si no hay nada.
  - **Lógica**: evalúa `$json.cantidad > 0`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `¿Tiene pendientes?` Output 0 (true) | `cantidad > 0` | `¿Tiene conversación?` |
| `¿Tiene pendientes?` Output 1 (false) | sin pendientes | `Loop Over Items` |

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `¿Tiene conversación?` Output 0 (true) | `conversation_id` no vacío | `Armar mensaje de cierre` |
| `¿Tiene conversación?` Output 1 (false) | sin conversación registrada | `Avisar gap por telegram` |

### Mensaje

- **`Armar mensaje de cierre` → `Enviar cierre al dentista`** (Output 0)
  - **Razón**: mandar el texto armado.
  - **Lógica**: `mensajeCierre` viaja como `content` del POST a la API de Chatwoot.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `Enviar cierre al dentista` Output 0 | envío correcto | `Guardar cierre en el historial` |
| `Enviar cierre al dentista` Output 1 (error, `continueErrorOutput`) | falló el POST | `Avisar falla de envío por telegram` |

- **`Guardar cierre en el historial` → `Loop Over Items`** (Output 0)
  - **Razón**: que el agente vea la pregunta cuando el dentista conteste.
  - **Lógica**: `INSERT` en `mensajes_historial` con `rol = 'assistant'`; `onError: continueRegularOutput`, así que un fallo no frena la corrida. Vuelve al loop.

### Avisos por Telegram

- **`Avisar gap por telegram` → `Loop Over Items`** (Output 0)
  - **Razón**: avisar a Dueño y seguir con el dentista siguiente.
  - **Lógica**: texto con el nombre del dentista y "no tiene una conversación registrada".

- **`Avisar falla de envío por telegram` → `Loop Over Items`** (Output 0)
  - **Razón**: igual, para la falla de Chatwoot.
  - **Lógica**: texto "falló el envío por Chatwoot".

## Notas del canvas

Sin sticky notes.

## Estado actual del flujo

- **Implementados**: los 11 nodos.
- **En desarrollo**: ninguno.
- **Pendientes**: activarlo en el paso 46; agregarle `errorWorkflow` ("Notificación de error") al activarlo; los nodos de Telegram y `Call 'Consultar turnos pendientes de cierre'` no tienen `onError`, así que un fallo ahí corta la corrida.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Consultar turnos pendientes de cierre'` | Consultar turnos pendientes de cierre (`JJPA73cGR1wTesUs`) | Traer los turnos terminados y sin marcar de cada dentista |

## Historial de cambios

- 2026-09-20 (paso 34): workflow creado. 2026-09-20/21: estuvo activo por error y mandó dos WhatsApp reales; se apagó. 2026-09-22: guarda `hora_cierre_dia IS NOT NULL`.
- 2026-09-28 (L10c): índice nuevo, escrito contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
