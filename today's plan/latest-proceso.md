# Proceso de investigación — 2026-08-22

Un ítem por cada decisión de la sección "Decisiones" de `latest.md`, mismo
orden y título corto.

### 1. Fix del bug de grounding: versión mínima

- `mcp__n8n-mcp__n8n_list_workflows` confirmó los IDs reales de todos los
  workflows del proyecto (48 workflows), entre ellos "Asesor dentista"
  (`ATCmt3cnHKezcwZw`), "Agendar turno" (`mzjO31ZGj9opz0d4`), "Reagendar
  turno (dentista)" (`lY33QUWMDnhzyZMX`), "Sincronizar turno con Calendar"
  (`EiYAShjmkhLNSSpj`).
- `mcp__n8n-mcp__n8n_executions` (`action:list`, `workflowId:
  ATCmt3cnHKezcwZw`, `limit:15`) trajo las ejecuciones del 2026-08-22, entre
  ellas `5951`, `5960`, `5968`, `5973` — la secuencia completa del caso real
  reportado por Dueño.
- `n8n_executions` (`action:get`, `id:5951`, `mode:summary`): mensaje del
  dentista pidiendo 2 turnos, uno con "1 hora y media y no de 2 horas". El
  `AI Agent` respondió correctamente en texto ("duración de 1 hora y media")
  después de llamar a `Consultar disponibilidad`.
- `n8n_executions` (`id:5960`, `mode:filtered`, `nodeNames: ["Call
  'Agendar turno'"]`, `includeInputData:true`): el nodo se ejecutó sin
  input/output visible en el resumen (propio de `toolWorkflow`), pero el
  turno resultante en Supabase (`id=81`) quedó en 2 horas — confirmando que
  la tool ignoró el override en silencio (no había campo para pasarlo).
- SQL directo (`mcp__supabase__execute_sql`) sobre `turnos` (últimos 15,
  orden descendente) confirmó la fila `id=81`: `tratamiento_id=5`, `fecha=
  2026-08-25`, `hora_inicio=17:00:00`, `hora_fin=19:00:00`,
  `created_at = updated_at = 2026-08-22 14:43:25` — nunca se tocó después,
  contradiciendo la respuesta del bot en la ejecución `5973` ("Quedó
  ajustado...").
- SQL sobre `tratamientos` confirmó `id=5` "Extracciones muela de juicio" =
  120 min estándar (de ahí las 2 horas).
- `n8n_executions` (`id:5968`, `mode:summary`): el dentista pidió el ajuste
  ("el turno de gisela quedó de 2 horas... podrías ajustarlo?"), el agente
  preguntó confirmación.
- `n8n_executions` (`id:5973`, `mode:summary`): el dentista confirmó ("si").
  El nodo `Call 'Reagendar turno (dentista)'` quedó con `status: "error"`,
  `error: "Received tool input did not match expected schema\n\n✖ Expected
  number, received string\n  → at turno_id"`. El nodo `AI Agent` igual
  devolvió "Quedó ajustado el turno de Gisela Morello... con duración de 1
  hora y media como pediste."
- `n8n_get_workflow` (`id: ATCmt3cnHKezcwZw`, `mode: filtered`, `nodeNames:
  ["Call 'Agendar turno'", "Call 'Reagendar turno (dentista)'"]`) trajo el
  JSON completo de ambos tool nodes: `Call 'Reagendar turno (dentista)'`
  tiene `workflowInputs.value.turno_id:
  "={{ $fromAI('turno_id', \`\`, 'number') }}"` y
  `attemptToConvertTypes: false` en el mismo bloque — la causa técnica
  confirmada del error de schema (el fromAI pide tipo `number` pero, sin
  conversión de tipos activada, un string devuelto por el modelo no se
  coacciona antes de validar contra el schema Zod generado).
- Referencia cruzada con `prompt-cerebro.md` / handoff `2026-08-17` (leído de
  `pickup/handoff/latest.md`, sección "cuarto síntoma de grounding"): el
  mecanismo "Verificar grounding" con reintento (7 nodos) ya existe parcial
  en "Cerebro del agente" pero tiene un bug propio (filtra razonamiento
  interno del modelo al paciente) y está desconectado en producción — usado
  como base para descartar, por ahora, extender ese mismo mecanismo completo
  a "Asesor dentista".

### 2. Disparo de la Función B: automático

Decisión de producto, resuelta directo con Dueño vía `AskUserQuestion`
(pregunta 2 de la ronda inicial) — sin investigación técnica adicional.

### 3. La reducción nunca dispara la Función B

Decisión de producto — Dueño la validó con su socio (comentado en el chat,
sin volcarlo en un documento aparte) antes de confirmarla en esta sesión.
Sin investigación técnica: es una decisión de alcance/UX, no depende del
estado del código.

### 4. Mecanismo de resolución de la cascada: pendiente

- Discusión iterativa con Dueño sobre 4 ejes de decisión (profundidad de la
  cascada, qué se ofrece primero, cómo se aplica el cambio, priorización por
  tratamiento) — sin resolver, documentados como opciones válidas en
  `latest.md` para que Dueño los contraste con los dentistas reales.
- Referencia técnica consultada como precedente reutilizable para el eje
  "negociación conversacional secuencial": `index/index-Renegociación de
  turno.md` — describe el workflow ya construido y probado en producción
  "Renegociación de turno" (`qaIjHARdOqVI2nIt`) y la tabla
  `renegociaciones_activas`, que resuelven un problema estructuralmente
  similar (negociar un reagendo con un paciente afectado) para el caso de
  bloqueos de franja completos (Fase 3). No se investigó más a fondo el
  "cómo" de la adaptación porque la decisión de qué eje elegir sigue
  abierta.

### 5. Validación de solapamiento distinta según la operación

- `n8n_get_workflow` (`id: mzjO31ZGj9opz0d4`, `mode: filtered`, `nodeNames:
  ["Revalidar slot libre", ...]`): query real de "Agendar turno":
  ```sql
  SELECT EXISTS (
    SELECT 1 FROM turnos
    WHERE dentista_id = $1 AND fecha = $2 AND estado = 'confirmado'
      AND hora_inicio = $3
  ) AS ocupado
  ```
  Solo compara `hora_inicio` exacta — nunca detecta un solapamiento por
  rango (relevante en cuanto se permite una duración custom).
- `n8n_get_workflow` (`id: lY33QUWMDnhzyZMX`, `mode: filtered`, `nodeNames:
  ["Revalidar slot libre", ...]`): mismo patrón en "Reagendar turno
  (dentista)", con `AND id <> $4` de más para excluirse a sí mismo. Mismo
  gap — nunca detecta solapamiento por rango contra el turno siguiente.
- `n8n_get_workflow` (`id: EiYAShjmkhLNSSpj`, `mode: structure`)
  ("Sincronizar turno con Calendar"): confirmó que el nodo `Traer turno
  completo` siempre relee `hora_inicio`/`hora_fin` de la fila real de
  `turnos` antes de crear/actualizar el evento de Google Calendar — por eso
  no hace falta ningún cambio en ese workflow para que la duración custom se
  refleje en Calendar, alcanza con que la fila en Supabase tenga el dato
  correcto.
- `mcp__supabase__list_tables` (`schemas:["public"]`, `verbose:true`)
  confirmó el esquema completo de `turnos`, `tratamientos`, `clientes`,
  `bloqueos_agenda`, `renegociaciones_activas` — usado para escribir las
  queries nuevas (`Revalidar solapamiento (duración custom)` y `Próximo
  turno` de "Detectar próximo turno en riesgo") con los nombres de columna
  reales.
