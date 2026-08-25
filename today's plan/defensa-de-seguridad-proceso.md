# Proceso de investigación — 2026-08-22

### 1. Agregar guardrail anti-jailbreak a los 3 prompts, en un lugar fijo del índice
Fuente: lectura de `prompt de agentes/cerebro/prompt-cerebro.md` (v23),
`prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` (v5) y
`prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`
(v2) — confirmado que ninguno de los 3 tenía sección de hardening/seguridad
en el índice ni en el cuerpo.

### 2. Mismo contenido base en los 3 prompts, adaptado solo en el trato y el tono
Fuente: comparación de la sección "Tono" de los 3 prompts — Cerebro y
Renegociación usan rioplatense informal-cálido ("vos", sin acartonar);
Asesor Dentista usa el mismo tuteo pero registro formal de trabajo
("nada de jerga ni muletillas"). El guardrail nuevo sigue el mismo patrón
de registro que el resto de cada prompt para no meter una sección que
desentone.

### 3. No tocar las tools ni las queries SQL
Fuente: `mcp__n8n-mcp__n8n_get_workflow` (modo `full`/`filtered`, solo
lectura) sobre 3 workflows:
- `Consultar mis turnos` (id `SuvpnwCy2yUryDpF`): trigger recibe
  `cliente_id` (number) como único input; query
  `WHERE t.cliente_id = $1 AND t.estado = 'confirmado' AND (t.fecha +
  t.hora_inicio) > now()`.
- `Cancelar turno` (id `PG4C3sSwatVgIMjx`): trigger recibe `turno_id` y
  `cliente_id`; nodo "Traer turno" ejecuta
  `WHERE t.id = $1 AND t.cliente_id = $2 AND t.estado = 'confirmado'`
  (`queryReplacement: [$json.turno_id, $json.cliente_id]`).
- `Cerebro del agente` (id `5ap95dap1xBGUVTw`), nodos tipo
  `@n8n/n8n-nodes-langchain.toolWorkflow` que exponen las tools al AI Agent:
  en `Call 'Agendar turno'`, `Call 'Consultar mis turnos'`,
  `Call 'Cancelar turno'` y `Call 'Reagendar turno'`, el campo
  `workflowInputs.value.cliente_id` está fijo a
  `={{ $('Preparar entrada').item.json.clienteId }}` en los 4 — nunca
  `$fromAI('cliente_id', ...)`. Los únicos campos mapeados con `$fromAI` son
  `turno_id`, `dentista_id`, `tratamiento_id`, `fecha`/`hora_inicio` —
  ninguno identifica "de quién" es el dato.

### 4. Regla dura a futuro sobre tools nuevas
Fuente: misma evidencia del punto 3, generalizada como regla — no se
consultó nada adicional.

### 5. Hallazgo — prefijo `[SISTEMA]` en Renegociación de turno
Fuente: lectura completa de
`prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`,
párrafo bajo "Quién te escribe": "Si el mensaje actual empieza con
'[SISTEMA]': sos vos quien arranca la conversación, el paciente todavía no
escribió nada. Ese texto es una instrucción para vos (...)". No se revisó
el workflow real en n8n (`Renegociación de turno`, id `qaIjHARdOqVI2nIt`,
ni el workflow que lo dispara) para confirmar si el campo `content` tiene
alguna sanitización previa — quedó fuera de esta ronda porque el plan no
aplica el fix, solo lo documenta. Si se decide aplicar el fix de datos, hay
que revisar ese workflow primero para ver dónde agregar el input
`esInicioSistema` y quién lo tendría que setear.
