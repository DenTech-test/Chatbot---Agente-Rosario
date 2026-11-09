# Índice del flujo: Vencer renegociaciones

## Visión global

Cada hora procesa renegociaciones pendientes de más de 72 horas o con turno pasado. Marca con guarda, cancela y comprueba el resultado antes de avisar; un error de cancelación intenta devolver pendiente. Todas las ramas de procesamiento vuelven al loop.

ID `Lrwhqj6rgUkI7zDc` · `updatedAt` `2026-11-09T17:36:08.407Z` · versión publicada = borrador, verificado con n8n-nativo.

## Nodos principales

- [01-schedule-trigger.md](<../../nodos/5-Renegociación/Vencer renegociaciones/01-schedule-trigger.md>) → Schedule Trigger.
- [02-renegociaciones-a-vencer.md](<../../nodos/5-Renegociación/Vencer renegociaciones/02-renegociaciones-a-vencer.md>) → Renegociaciones a vencer.
- [03-loop-over-items.md](<../../nodos/5-Renegociación/Vencer renegociaciones/03-loop-over-items.md>) → Loop Over Items.
- [04-marcar-renegociacion-vencida.md](<../../nodos/5-Renegociación/Vencer renegociaciones/04-marcar-renegociacion-vencida.md>) → Marcar renegociación vencida.
- [05-call-cancelar-turno.md](<../../nodos/5-Renegociación/Vencer renegociaciones/05-call-cancelar-turno.md>) → Call 'Cancelar turno'.
- [06-tiene-conversacion.md](<../../nodos/5-Renegociación/Vencer renegociaciones/06-tiene-conversacion.md>) → ¿Tiene conversación?.
- [07-preparar-mensaje-de-cierre.md](<../../nodos/5-Renegociación/Vencer renegociaciones/07-preparar-mensaje-de-cierre.md>) → Preparar mensaje de cierre.
- [08-avisar-al-paciente.md](<../../nodos/5-Renegociación/Vencer renegociaciones/08-avisar-al-paciente.md>) → Avisar al paciente.
- [09-guardar-aviso-en-el-historial.md](<../../nodos/5-Renegociación/Vencer renegociaciones/09-guardar-aviso-en-el-historial.md>) → Guardar aviso en el historial.
- [10-avisar-gap-por-telegram.md](<../../nodos/5-Renegociación/Vencer renegociaciones/10-avisar-gap-por-telegram.md>) → Avisar gap por telegram.
- [11-se-marco.md](<../../nodos/5-Renegociación/Vencer renegociaciones/11-se-marco.md>) → ¿Se marcó?.
- [12-se-cancelo.md](<../../nodos/5-Renegociación/Vencer renegociaciones/12-se-cancelo.md>) → ¿Se canceló?.
- [13-volver-a-pendiente.md](<../../nodos/5-Renegociación/Vencer renegociaciones/13-volver-a-pendiente.md>) → Volver a pendiente.
- [14-avisar-falla-de-cancelacion-por-telegram.md](<../../nodos/5-Renegociación/Vencer renegociaciones/14-avisar-falla-de-cancelacion-por-telegram.md>) → Avisar falla de cancelación por telegram.
- [15-avisar-turno-no-vigente-por-telegram.md](<../../nodos/5-Renegociación/Vencer renegociaciones/15-avisar-turno-no-vigente-por-telegram.md>) → Avisar turno no vigente por telegram.
- [16-avisar-falla-de-aviso-por-telegram.md](<../../nodos/5-Renegociación/Vencer renegociaciones/16-avisar-falla-de-aviso-por-telegram.md>) → Avisar falla de aviso por telegram.

- [17-mensaje-por-idioma.md](<../../nodos/5-Renegociación/Vencer renegociaciones/17-mensaje-por-idioma.md>) → Mensaje por idioma: prepara el idioma sin perder los campos del pedido.

## Conexiones y lógica

### Schedule Trigger

- **`Schedule Trigger` → `Renegociaciones a vencer`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Renegociaciones a vencer

- **`Renegociaciones a vencer` → `Loop Over Items`** (`main`, output 0 → input 0).
  - **Razón**: Termina el procesamiento de este ítem y habilita el siguiente; no deja el loop sin retorno.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Loop Over Items

- **`Loop Over Items` → `Marcar renegociación vencida`** (`main`, output 1 → input 0).
  - **Razón**: Salida loop (1): procesa el próximo ítem. La salida done (0) no tiene destino.
  - **Lógica**: Procesa las renegociaciones una por una. Las ramas de guarda, cancelación, recuperación y aviso regresan al loop para continuar la tanda.

### Marcar renegociación vencida

- **`Marcar renegociación vencida` → `¿Se marcó?`** (`main`, output 0 → input 0).
  - **Razón**: Comprueba Boolean($json.id). True cancela el turno; false vuelve al loop sin cancelar ni avisar.
  - **Lógica**: Marca vencida solo si sigue pendiente y devuelve id. Con cero filas emite un ítem vacío para que ¿Se marcó? saltee solo esta renegociación.

### ¿Se marcó?

- **`¿Se marcó?` → `Call 'Cancelar turno'`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `¿Se marcó?`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{ Boolean($json.id) }}` / `boolean.true` / ``.
- **`¿Se marcó?` → `Loop Over Items`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `¿Se marcó?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ Boolean($json.id) }}` / `boolean.true` / ``.

### Call 'Cancelar turno'

- **`Call 'Cancelar turno'` → `¿Se canceló?`** (`main`, output 0 → input 0).
  - **Razón**: Solo continúa al aviso al paciente cuando cancelado === true. Si no, avisa por Telegram que el turno no estaba vigente y conserva vencida.
  - **Lógica**: Cancela el turno con origen sistema. La salida regular comprueba cancelado; la salida de error intenta restaurar pendiente.
- **`Call 'Cancelar turno'` → `Volver a pendiente`** (`main`, output 1 → input 0).
  - **Razón**: Captura el error en el destino indicado para continuar sin perder la contención.
  - **Lógica**: Cancela el turno con origen sistema. La salida regular comprueba cancelado; la salida de error intenta restaurar pendiente.

### ¿Se canceló?

- **`¿Se canceló?` → `¿Tiene conversación?`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `¿Se canceló?`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{ $json.cancelado === true }}` / `boolean.true` / ``.
- **`¿Se canceló?` → `Avisar turno no vigente por telegram`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `¿Se canceló?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ $json.cancelado === true }}` / `boolean.true` / ``.

### ¿Tiene conversación?

- **`¿Tiene conversación?` → `Preparar mensaje de cierre`** (`main`, output 0 → input 0).
  - **Razón**: Sigue la rama verdadera de las condiciones literales de la nota de `¿Tiene conversación?`.
  - **Lógica**: Output 0: true; combinador `and`. Condiciones: `={{ Number($('Renegociaciones a vencer').item.json.conversation_id) > 0 }}` / `boolean.true` / ``.
- **`¿Tiene conversación?` → `Avisar gap por telegram`** (`main`, output 1 → input 0).
  - **Razón**: Sigue la rama falsa de las condiciones literales de la nota de `¿Tiene conversación?`.
  - **Lógica**: Output 1: false; combinador `and`. Condiciones: `={{ Number($('Renegociaciones a vencer').item.json.conversation_id) > 0 }}` / `boolean.true` / ``.

### Preparar mensaje de cierre

- **`Preparar mensaje de cierre` → `Mensaje por idioma`** (`main`, output 0 → input 0).
  - **Razón**: elegir el idioma antes de generar o enviar la respuesta.
  - **Lógica**: el nodo previo conserva su preparación en español; el siguiente selecciona portugués solo con `pt-BR`.

### Mensaje por idioma

- **`Mensaje por idioma` → `Avisar al paciente`** (`main`, output 0 → input 0).
  - **Razón**: entregar el texto y los campos necesarios al siguiente nodo.
  - **Lógica**: conserva los demás campos; usa el mensaje español de entrada como respaldo.

### Avisar al paciente

- **`Avisar al paciente` → `Guardar aviso en el historial`** (`main`, output 0 → input 0).
  - **Razón**: Guarda el mismo mensaje enviado, con rol assistant, y vuelve al loop incluso si falla el registro.
  - **Lógica**: Envía el cierre por Chatwoot. Si falla va a Telegram; solo el envío exitoso se registra en el historial.
- **`Avisar al paciente` → `Avisar falla de aviso por telegram`** (`main`, output 1 → input 0).
  - **Razón**: Captura el error en el destino indicado para continuar sin perder la contención.
  - **Lógica**: Envía el cierre por Chatwoot. Si falla va a Telegram; solo el envío exitoso se registra en el historial.

### Guardar aviso en el historial

- **`Guardar aviso en el historial` → `Loop Over Items`** (`main`, output 0 → input 0).
  - **Razón**: Termina el procesamiento de este ítem y habilita el siguiente; no deja el loop sin retorno.
  - **Lógica**: Guarda el mismo mensaje enviado, con rol assistant, y vuelve al loop incluso si falla el registro.

### Avisar gap por telegram

- **`Avisar gap por telegram` → `Loop Over Items`** (`main`, output 0 → input 0).
  - **Razón**: Termina el procesamiento de este ítem y habilita el siguiente; no deja el loop sin retorno.
  - **Lógica**: Informa que se canceló el turno pero faltó conversation_id y hay que contactar al paciente a mano; su falla no corta el loop.

### Avisar falla de aviso por telegram

- **`Avisar falla de aviso por telegram` → `Loop Over Items`** (`main`, output 0 → input 0).
  - **Razón**: Termina el procesamiento de este ítem y habilita el siguiente; no deja el loop sin retorno.
  - **Lógica**: Informa que el turno fue cancelado pero falló el aviso al paciente; vuelve al loop aun si Telegram falla.

### Avisar turno no vigente por telegram

- **`Avisar turno no vigente por telegram` → `Loop Over Items`** (`main`, output 0 → input 0).
  - **Razón**: Termina el procesamiento de este ítem y habilita el siguiente; no deja el loop sin retorno.
  - **Lógica**: Informa que no se canceló porque el turno ya no estaba confirmado; pide revisar un posible aviso previo perdido y vuelve al loop.

### Volver a pendiente

- **`Volver a pendiente` → `Avisar falla de cancelación por telegram`** (`main`, output 0 → input 0).
  - **Razón**: Informa si volvió a pendiente o si quedó vencida con el turno confirmado y requiere revisión manual; después vuelve al loop.
  - **Lógica**: Revierte vencida a pendiente con guarda y RETURNING id, para que la corrida siguiente reintente. También continúa si falla esta escritura.

### Avisar falla de cancelación por telegram

- **`Avisar falla de cancelación por telegram` → `Loop Over Items`** (`main`, output 0 → input 0).
  - **Razón**: Termina el procesamiento de este ítem y habilita el siguiente; no deja el loop sin retorno.
  - **Lógica**: Informa si volvió a pendiente o si quedó vencida con el turno confirmado y requiere revisión manual; después vuelve al loop.

## Estado actual del flujo

- **Implementados**: 17 nodos publicados; 22 conexiones contrastadas una por una. Publicado = borrador; `updatedAt: 2026-11-09T17:36:08.407Z`.
- **En desarrollo**: N/A para esta tanda.
- **Pendientes / límites**: riesgo de carrera con un reagendo en curso aceptado en el plan; recuperación de una falla real dentro de Cancelar turno no reproducida en T5c. No se presenta esa rama como probada.
- **Manejo de errores del workflow**: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (`Notificación de error`).

## Historial de cambios

- 2026-09-08 (`today's plan/plan maestro de mejora/renegociacion-vencida.md`,
  Parte A): workflow creado (10 nodos: los 9 del plan original + `Preparar
  mensaje de cierre`, agregado en modo profesor).
- 2026-09-08/09 (`retest-renegociacion-pendientes.md`): Bug 1 (`turno_id`/
  `cliente_id` llegaban string a "Cancelar turno") corregido con
  `Number(...)` en `Call 'Cancelar turno'`. Bug 2 (`¿Tiene conversación?`
  con tipo `boolean` sobre un string) corregido a `Number(...)` +
  `number`/`notEmpty` — parcialmente, el caso `NULL` queda sin confirmar
  (ver nota 06).
- 2026-09-10: retest V1 (vencimiento por 72 h) corrido, camino completo
  confirmado salvo el borrado de Calendar (bug recurrente aparte, no de
  este workflow).
- 2026-09-24: primera documentación completa (L7) — este workflow nunca
  había tenido notas ni índice en el repo.
- 2026-09-25 (L9b): aclarado que con 0 ítems en `Marcar renegociación
  vencida` o `Call 'Cancelar turno'` termina toda la corrida, no solo la
  rama de esa renegociación.
- 2026-10-08: llamada a Cancelar turno con `origen = 'sistema'`; `errorWorkflow` configurado como Notificación de error. Conexiones sin cambios.
- 2026-10-12: tanda-renegociacion; conexiones contrastadas una por una contra la versión publicada. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).
- 2026-11-09: idioma portugués (4a/4a-2): `Preparar mensaje de cierre` salida 0 → `Mensaje por idioma` entrada 0; `Mensaje por idioma` salida 0 → `Avisar al paciente` entrada 0. Llamadas a otros workflows sin cambios.
