# Índice del flujo: Renegociación de turno

## Visión global

Negocia reagendar o cancelar un turno afectado, con prompt v13 y tres tools. Filtra el cierre, guarda la respuesta y envía sus fragmentos en serie: loop, espera, HTTP y vuelta al loop.

ID `qaIjHARdOqVI2nIt` · `updatedAt` `2026-10-18T19:24:55.129Z` · versión publicada = borrador, verificado con n8n-nativo.

## Nodos principales

- [17-traer-horario-del-dentista.md](<../../nodos/5-Renegociación/Renegociación de turno/17-traer-horario-del-dentista.md>) → horario propio desde horarios_atencion_texto, entre trigger y Contexto temporal.

- [01-when-executed-by-another-workflow-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/01-when-executed-by-another-workflow-renegociacion.md>) → When Executed by Another Workflow.
- [02-contexto-temporal.md](<../../nodos/5-Renegociación/Renegociación de turno/02-contexto-temporal.md>) → Contexto temporal.
- [03-postgres-chat-memory-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/03-postgres-chat-memory-renegociacion.md>) → Postgres Chat Memory.
- [04-openai-chat-model-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/04-openai-chat-model-renegociacion.md>) → OpenAI Chat Model.
- [05-ai-agent-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/05-ai-agent-renegociacion.md>) → AI Agent.
- [06-call-consultar-disponibilidad-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/06-call-consultar-disponibilidad-renegociacion.md>) → Call 'Consultar disponibilidad'.
- [07-call-reagendar-turno-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/07-call-reagendar-turno-renegociacion.md>) → Call 'Reagendar turno'.
- [08-call-cancelar-turno-renegociacion-tool.md](<../../nodos/5-Renegociación/Renegociación de turno/08-call-cancelar-turno-renegociacion-tool.md>) → Call 'Cancelar turno (renegociación)'.
- [09-filtrar-cierre-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/09-filtrar-cierre-renegociacion.md>) → Filtrar cierre.
- [10-sanitizar-formato-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/10-sanitizar-formato-renegociacion.md>) → Sanitizar formato.
- [11-insertar-mensaje-assistant-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/11-insertar-mensaje-assistant-renegociacion.md>) → Insertar mensaje assistant.
- [12-dividir-respuestas-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/12-dividir-respuestas-renegociacion.md>) → Dividir respuestas.
- [13-limpiar-mensajes-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/13-limpiar-mensajes-renegociacion.md>) → Limpiar mensajes.
- [14-loop-over-items-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/14-loop-over-items-renegociacion.md>) → Loop Over Items.
- [15-esperar-2-segundos-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/15-esperar-2-segundos-renegociacion.md>) → Esperar 2 segundos.
- [16-http-request-renegociacion.md](<../../nodos/5-Renegociación/Renegociación de turno/16-http-request-renegociacion.md>) → HTTP Request.

## Conexiones y lógica

### When Executed by Another Workflow

- **`When Executed by Another Workflow` → `Traer horario del dentista`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Traer horario del dentista

- **`Traer horario del dentista` → `Contexto temporal`** (`main`, output 0 → input 0).
  - **Razón**: incorporar el horario sin perder los campos del pedido.
  - **Lógica**: devuelve una fila horario_atencion, o 'sin horario cargado'; Contexto temporal recupera el trigger por nombre y suma este campo y contextoTemporal. El agente v13 interpola el horario en el bloque variable final, sin {{HORARIO}}.

### Contexto temporal

- **`Contexto temporal` → `AI Agent`** (`main`, output 0 → input 0).
  - **Razón**: Negocia reagendar o cancelar el turno identificado. Prompt v13: apertura sin afirmar que el turno ya se movió, motivo general y datos fijos de la clínica; no promete averiguar datos en un rato.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Postgres Chat Memory

- **`Postgres Chat Memory` → `AI Agent`** (`ai_memory`, output 0 → input 0).
  - **Razón**: Adjunta el modelo, memoria o herramienta al agente mediante el puerto de IA correspondiente.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### OpenAI Chat Model

- **`OpenAI Chat Model` → `AI Agent`** (`ai_languageModel`, output 0 → input 0).
  - **Razón**: Adjunta el modelo, memoria o herramienta al agente mediante el puerto de IA correspondiente.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### AI Agent

- **`AI Agent` → `Filtrar cierre`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Negocia reagendar o cancelar el turno identificado. Prompt v13: apertura sin afirmar que el turno ya se movió, motivo general y datos fijos de la clínica; no promete averiguar datos en un rato.

### Call 'Consultar disponibilidad'

- **`Call 'Consultar disponibilidad'` → `AI Agent`** (`ai_tool`, output 0 → input 0).
  - **Razón**: Adjunta el modelo, memoria o herramienta al agente mediante el puerto de IA correspondiente.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Call 'Reagendar turno'

- **`Call 'Reagendar turno'` → `AI Agent`** (`ai_tool`, output 0 → input 0).
  - **Razón**: Adjunta el modelo, memoria o herramienta al agente mediante el puerto de IA correspondiente.
  - **Lógica**: Mueve el turno fijo tras consultar disponibilidad y confirmar fecha y hora; el modelo solo propone nueva_fecha y nueva_hora_inicio, no ids.

### Call 'Cancelar turno (renegociación)'

- **`Call 'Cancelar turno (renegociación)'` → `AI Agent`** (`ai_tool`, output 0 → input 0).
  - **Razón**: Adjunta el modelo, memoria o herramienta al agente mediante el puerto de IA correspondiente.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Filtrar cierre

- **`Filtrar cierre` → `Sanitizar formato`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.
- **`Filtrar cierre` → `Insertar mensaje assistant`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Sanitizar formato

- **`Sanitizar formato` → `Dividir respuestas`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Dividir respuestas

- **`Dividir respuestas` → `Limpiar mensajes`** (`main`, output 0 → input 0).
  - **Razón**: Entrega el resultado al siguiente paso del recorrido; su nota detalla el contrato y las expresiones.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Limpiar mensajes

- **`Limpiar mensajes` → `Loop Over Items`** (`main`, output 0 → input 0).
  - **Razón**: Termina el procesamiento de este ítem y habilita el siguiente; no deja el loop sin retorno.
  - **Lógica**: Aplica los parámetros documentados en su nota y entrega el ítem al destino indicado.

### Loop Over Items

- **`Loop Over Items` → `Esperar 2 segundos`** (`main`, output 1 → input 0).
  - **Razón**: Salida loop (1): procesa el próximo ítem. La salida done (0) no tiene destino.
  - **Lógica**: Entrega un mensaje por vuelta. Solo avanza cuando HTTP Request terminó el envío anterior.

### Esperar 2 segundos

- **`Esperar 2 segundos` → `HTTP Request`** (`main`, output 0 → input 0).
  - **Razón**: Envía después de la espera; no hay retorno paralelo al loop que invierta el orden.
  - **Lógica**: Espera antes de enviar cada fragmento; su única salida alimenta HTTP Request.

### HTTP Request

- **`HTTP Request` → `Loop Over Items`** (`main`, output 0 → input 0).
  - **Razón**: Termina el procesamiento de este ítem y habilita el siguiente; no deja el loop sin retorno.
  - **Lógica**: Envía el fragmento a Chatwoot y luego vuelve al loop, conservando el orden de los mensajes.

## Estado actual del flujo

- **Implementados**: 16 nodos publicados.
- **En desarrollo**: N/A para esta tanda.
- **Pendientes / límites**: N/A para esta tanda; este mantenimiento documenta la configuración publicada y no ejecuta pruebas.

## Historial de cambios
  - 2026-10-20: 17 nodos reales. Horario del dentista antes de Contexto temporal; prompt v13 y restauración del trigger para memoria y tools.

- 2026-08-11: diseño y construcción completa (plan
  `today's plan/renegociacion-turnos.md`, archivado).
- 2026-08-11 (regla 7): `Filtrar cierre` agregado y cableado.
- 2026-09-07 (v4): estructura híbrida del prompt.
- 2026-09-08 (v5, `1-fixes-de-prompt.md`): negociación más proactiva.
- 2026-09-09 (v6, doc 4 `4-cancelar-desde-renegociacion.md`): tool nueva
  `Call 'Cancelar turno (renegociación)'` + regla 8 + guardrail de
  seguridad.
- 2026-09-09 (v7, `ruteo-renegociacion-multiturno.md`): regla 9.
- 2026-09-16 (v8): regla 10 + modelo `gpt-5.6-luna`/high →
  `gpt-5.6-terra`/low.
- 2026-09-16 (v9): `contextoTemporal` interpolado + "Resolución de fechas
  ambiguas".
- 2026-09-16 (v10): cruce contra `prompt-cerebro.md`/`prompt-asesor-dentista.md`
  — `## Seguridad` ampliado, regla 10 ajustada.
- 2026-09-24: índice reescrito en `index/5-Renegociación/` (estructura
  nueva del L7). El índice viejo combinado (`index/index-Renegociación de
  turno.md`) cubría los 5 workflows de la Fase 3 en un solo archivo; este
  cubre solo este workflow. Notas renumeradas de `09-22` a `01-16` (el L0
  las había movido sin renumerar), agregadas las notas 08 (tool de
  cancelar, existía en n8n desde el 2026-09-09 sin nota) y 09 (`Filtrar
  cierre`, existía desde el 2026-08-11 sin nota — la nota vieja del `AI
  Agent` decía por error que no estaba armado).
- 2026-10-12: tanda-renegociacion; conexiones contrastadas una por una contra la versión publicada. Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente.
