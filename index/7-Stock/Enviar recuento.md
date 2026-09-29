# Índice del flujo: Enviar recuento

## Visión global

Cron que todos los días a las 07:00 (hora de {{CIUDAD}}) le pide por WhatsApp
a los dentistas de los consultorios con el recuento vencido que cuenten los
insumos (decisiones 21, 25 y 26, paso 36 de `today's plan/control-de-stock.md`).
Vencido = ningún movimiento de tipo `recuento` en los últimos 7 días
(`semanal`) o 30 (el resto). Las respuestas las procesa el agente Stock con
`Registrar recuento`. Apagado a propósito hasta el paso 46; sin
`errorWorkflow`.

## Nodos principales

**Selección**
- `01-schedule-trigger.md` → reloj de las 07:00.
- `02-dentistas-a-revisar.md` → dentistas de consultorios con recuento vencido.
- `03-loop-over-items1.md` → los recorre de a uno.

**Insumos y mensaje**
- `04-insumos-a-recortar.md` → insumos activos del consultorio, con `tipo` `numero` o `estado`.
- `05-tiene-conversacion.md` → si no tiene conversación, avisa por Telegram.
- `06-armar-mensaje-de-recuento.md` → arma la lista en dos partes.
- `07-enviar-recuento-al-dentista1.md` → la manda por Chatwoot.
- `08-guardar-recuento-en-el-historial.md` → la guarda en `mensajes_historial`.

**Avisos por Telegram**
- `09-avisar-gap-por-telegram.md` → dentista sin conversación.
- `10-avisar-falla-de-envio-por-telegram.md` → falló el envío por Chatwoot.

## Conexiones y lógica

### Selección

- **`Schedule Trigger` → `Dentistas a revisar`** (Output 0)
  - **Razón**: arrancar la corrida diaria.
  - **Lógica**: el ítem vacío no se usa.

- **`Dentistas a revisar` → `Loop Over Items1`** (Output 0)
  - **Razón**: procesar un dentista por vez.
  - **Lógica**: un ítem por dentista del consultorio vencido (todos los dentistas del consultorio reciben el mensaje). Con 0 filas (`alwaysOutputData: false`) el flujo termina acá.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `Loop Over Items1` Output 0 (`done`) | ya no quedan dentistas | ninguno (fin) |
| `Loop Over Items1` Output 1 (`loop`) | hay un dentista | `Insumos a recortar` |

### Insumos y mensaje

- **`Loop Over Items1` → `Insumos a recortar`** (Output 1)
  - **Razón**: traer la lista de insumos del consultorio del dentista.
  - **Lógica**: `queryReplacement` `[$json.consultorio_id]`; un ítem por insumo, o un `{}` con 0 insumos (`alwaysOutputData: true`).

- **`Insumos a recortar` → `¿Tiene conversación?`** (Output 0)
  - **Razón**: comprobar que hay adónde mandar el mensaje.
  - **Lógica**: el If corre una vez por ítem (insumo).

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `¿Tiene conversación?` Output 0 (true) | `conversation_id` no vacío | `Armar mensaje de recuento` |
| `¿Tiene conversación?` Output 1 (false) | sin conversación registrada | `Avisar gap por telegram` |

- **`Armar mensaje de recuento` → `Enviar recuento al dentista1`** (Output 0)
  - **Razón**: mandar el texto.
  - **Lógica**: junta todos los insumos en un solo mensaje (`mensajeRecuento`) con los que se cuentan con número y los que se contestan con un estado; va como `content` del POST a Chatwoot.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| `Enviar recuento al dentista1` Output 0 | envío correcto | `Guardar recuento en el historial` |
| `Enviar recuento al dentista1` Output 1 (error, `continueErrorOutput`) | falló el POST | `Avisar falla de envío por telegram` |

- **`Guardar recuento en el historial` → `Loop Over Items1`** (Output 0)
  - **Razón**: que el agente Stock vea la lista cuando el dentista conteste.
  - **Lógica**: `INSERT` en `mensajes_historial` (`rol = 'assistant'`), `onError: continueRegularOutput`. Vuelve al loop.

### Avisos por Telegram

- **`Avisar gap por telegram` → `Loop Over Items1`** (Output 0)
  - **Razón**: avisar a Dueño y seguir.
  - **Lógica**: "no pude mandar el recuento… no tiene una conversación registrada".

- **`Avisar falla de envío por telegram` → `Loop Over Items1`** (Output 0)
  - **Razón**: igual, para la falla de Chatwoot.
  - **Lógica**: "… falló el envío por Chatwoot".

## Notas del canvas

Sin sticky notes.

## Estado actual del flujo

- **Implementados**: los 10 nodos; validado y probado end-to-end el 2026-09-22 (paso 36).
- **En desarrollo**: ninguno.
- **Pendientes**: activarlo en el paso 46; `errorWorkflow` al activarlo; con 0 insumos activos el mensaje sale con las listas vacías; con conversación faltante llegan tantos avisos de Telegram como insumos (ver "A confirmar" del node-list). **Bug real (2026-09-28)**: `Armar mensaje de recuento` lee `$('Loop Over Items')` pero el Loop se llama `Loop Over Items1`, así que el Code falla y ningún dentista recibiría el recuento; corregirlo antes de activar el workflow (ver `nodos/7-Stock/Enviar recuento/06-armar-mensaje-de-recuento.md` y `today's plan/hallazgos-documentacion.md`, tema 21). Este workflow es el único de los crons sin `Call` a otro workflow.

## Llamadas a otros workflows

Este workflow no llama a ningún otro (el procesamiento de las respuestas lo hace el agente Stock, `Registrar recuento`, en otra conversación).

## Historial de cambios

- 2026-09-22 (paso 36): workflow creado copiando `Enviar cierre de día`; 4 bugs de la copia corregidos.
- 2026-09-28 (L10c): índice nuevo, escrito contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
- 2026-09-28 (L11b): corrección post-auditoría: anotado el bug del nombre del Loop en `Armar mensaje de recuento` (tema 21) en "Pendientes".
