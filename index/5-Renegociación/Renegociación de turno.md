# Índice del flujo: Renegociación de turno

## Visión global

Agente dedicado que negocia conversacionalmente el reagendo de un turno
puntual — tanto el mensaje que arranca la charla (`[SISTEMA]`, disparado
por "Detectar turnos afectados") como cada respuesta real del paciente
mientras la negociación siga `pendiente` (derivado desde "Cerebro del
agente"). Alcance mucho más chico que "Cerebro del agente": solo ofrece
horarios reales, confirma el reagendo, o cancela el turno si el paciente
lo pide explícitamente — nunca agenda un turno nuevo ni deriva a la
clínica. Tiene su propia cola de salida completa (no reusa la de "Cerebro
del agente"), porque cuando arranca la charla no hay ningún "Cerebro del
agente" en el medio que se haga cargo del envío.

## Nodos principales

- `01-when-executed-by-another-workflow-renegociacion.md` → punto de
  entrada (arranque o respuesta del paciente).
- `02-contexto-temporal.md` → fecha/hora actual para el agente.
- `03-postgres-chat-memory-renegociacion.md` → memoria de la negociación.
- `04-openai-chat-model-renegociacion.md` → modelo de lenguaje.
- `05-ai-agent-renegociacion.md` → genera la negociación (systemMessage
  completo; prompt v10, 10 reglas).
- `06-call-consultar-disponibilidad-renegociacion.md` → tool: horarios
  reales.
- `07-call-reagendar-turno-renegociacion.md` → tool: confirma el reagendo.
- `08-call-cancelar-turno-renegociacion-tool.md` → tool: cancela el turno
  si el paciente lo pide.
- `09-filtrar-cierre-renegociacion.md` → corta el envío si el modelo
  respondió `NO_RESPONDER`.
- `10-sanitizar-formato-renegociacion.md` → cola de salida propia (1/6).
- `12-dividir-respuestas-renegociacion.md` → cola de salida propia (2/6).
- `13-limpiar-mensajes-renegociacion.md` → cola de salida propia (3/6).
- `14-loop-over-items-renegociacion.md` → cola de salida propia (4/6).
- `15-esperar-2-segundos-renegociacion.md` → cola de salida propia (5/6).
- `16-http-request-renegociacion.md` → cola de salida propia (6/6, envío
  real).
- `11-insertar-mensaje-assistant-renegociacion.md` → guarda el historial
  completo.

## Conexiones y lógica

### Entrada y generación de la respuesta

- **`When Executed by Another Workflow` → `Contexto temporal` → `AI Agent`**
  - **Razón**: el agente necesita saber la fecha/hora actual antes de poder
    resolver cualquier fecha relativa que mencione el paciente.
  - **Lógica**: `Contexto temporal` calcula el string de fecha/hora y lo
    agrega al ítem.

- **`OpenAI Chat Model` / `Postgres Chat Memory` / `Call 'Consultar disponibilidad'` / `Call 'Reagendar turno'` / `Call 'Cancelar turno (renegociación)'` → `AI Agent`** (vía `ai_languageModel`/`ai_memory`/`ai_tool`)
  - **Razón**: motor, memoria y las 3 acciones que este agente puede tomar
    — nunca agenda un turno nuevo, ni deriva a la clínica.
  - **Lógica**: `dentista_id`/`tratamiento_id`/`turno_id`/`cliente_id` van
    **fijos** en las tres tools (nunca los decide el modelo); el resto
    (`fecha`, `hora_deseada`, `nueva_fecha`, `nueva_hora_inicio`) en modo
    IA.

### Cierre y cola de salida

- **`AI Agent` → `Filtrar cierre`**
  - **Razón**: corta el envío cuando el modelo responde exactamente
    `NO_RESPONDER` (regla 7 del prompt) — mismo patrón que "Cerebro del
    agente" y "Asesor Dentista".
  - **Lógica**: `Filter` con condición `output !== 'NO_RESPONDER'`; si es
    `NO_RESPONDER`, el ítem se descarta y el workflow termina sin mandar
    nada.

- **`Filtrar cierre` → `Sanitizar formato` + `Insertar mensaje assistant`** (fan-out en paralelo)
  - **Razón**: cola de salida propia (decisión 5 del plan original) — este
    workflow no reusa el pipeline de "Cerebro del agente".
  - **Lógica**: `Sanitizar formato` alimenta la cadena de envío (mensajes
    cortos por WhatsApp); `Insertar mensaje assistant` guarda el texto
    completo en `mensajes_historial`, en paralelo, sin pasar por el resto
    de la cadena.

- **`Sanitizar formato` → `Dividir respuestas` → `Limpiar mensajes` → `Loop Over Items` ⇄ `Esperar 2 segundos` → `HTTP Request`**
  - **Razón**: clon exacto del tramo final de "Cerebro del agente" — mismo
    formato WhatsApp, mismo split en mensajes cortos, mismo ritmo de envío.
  - **Lógica**: divide por doble salto de línea, filtra vacíos, y manda
    cada mensaje con una pausa de 2 segundos entre uno y otro, con la
    credencial de Agent Bot.

## Estado actual del flujo

- **Implementados**: los 16 nodos, activo y en producción en n8n (id
  `qaIjHARdOqVI2nIt`). Camino feliz (negociación → reagendo) probado de
  punta a punta el 2026-08-11 (turno `38`); cancelación explícita probada
  el 2026-09-10 (ejecuciones `7833`/`7834`); ruteo multi-turno retesteado
  el 2026-09-10 (8 escenarios, `Archivo/Renegociación de turno/planes/2026-09-10.md`).
- **En desarrollo**: ninguno.
- **Pendientes**:
  - Guardrail de cancelación ("no afirma sin ejecutar", bloque 2.C de
    `retest-renegociacion-pendientes.md`) — camino feliz confirmado, falta
    correr formalmente el caso de fallo forzado.
  - Ver "A confirmar con Dueño" del node-list-sistema.md para el resto
    (modelo/`reasoningEffort` sin registrar en `modelo-por-agente.md`, y el
    riesgo del bug 2 de "Vencer renegociaciones" que depende de este
    workflow indirectamente).

## Historial de cambios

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
