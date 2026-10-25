# Proceso de investigación — 2026-09-03

Un ítem por cada decisión de la sección "Decisiones" del plan principal
(`Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`), mismo orden y título.

### 1. Reutilizar `Bloquear horario` → cascada, no construir un camino nuevo

Fuente:
- `n8n_executions` (list/get) sobre la instancia real (`<N8N_HOST>`,
  PROD, única activa — chequeo de MCPs de la sesión). Ejecuciones del 27/08:
  Asesor dentista `ATCmt3cnHKezcwZw` execs `7022`→`7071`; Cerebro `5ap95dap1xBGUVTw`
  execs `7021`→`7070`. `Bloquear horario` (`pysarHA4RAN2DVit`) y `Detectar turnos
  afectados` (`QQNHlE4sFH5Lt74l`): lista de ejecuciones **vacía**. `Renegociación
  de turno` (`qaIjHARdOqVI2nIt`): última ejecución `6202` del 23/08. `Reagendar
  turno (dentista)` (`lY33QUWMDnhzyZMX`): última `5974` del 22/08.
- Mensajes clave leídos en los triggers `When Executed by Another Workflow`:
  exec 7065 → *"el martes de la semana que viene no voy a atender. Si me podés
  mover la consulta para otros días en otros horarios."*; exec 7071 → *"el turno
  de Dueño pasarlo del día martes al día jueves por la mañana. Diez y media…"*.
- `index/index-Renegociación de turno.md` y `nodos/nodos-Renegociación de turno/
  01-call-detectar-turnos-afectados.md`, `03-turnos-afectados.md` → la cadena
  `Bloquear horario` (nodo final `Call 'Detectar turnos afectados'`) → workflow
  `QQNHlE4sFH5Lt74l` (query de solapamiento `t.hora_inicio < $4 AND t.hora_fin >
  $3`) → `Renegociación de turno`, toda marcada "Implementada / probada en
  producción 2026-08-11 (turno 38, `renegociaciones_activas.id=12`)".
- `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` v8 → pipeline 3
  actual: se dispara con "bloquear/liberar/reservarse tiempo"; su paso final dice
  "esos horarios dejan de ofrecerse a los pacientes automáticamente — no hace
  falta que hagas nada más" (no menciona aviso ni reprogramación → el agente no
  sabe de la cascada).

### 2. Preview de turnos afectados antes de bloquear, con OK explícito

Fuente:
- Respuesta de Dueño vía `AskUserQuestion` (2026-09-03): eligió "Mostrar afectados
  y pedir OK" y agregó que quiere ver **hora, paciente y tratamiento** para poder
  cambiar qué día no atiende según a quién afecta.
- `prompt-asesor-dentista.md` pipeline 1 paso 3 → "Consultar agenda propia" ya
  devuelve, y el agente ya sabe formatear, `HH:MM - nombre del paciente` agrupado
  por día. Confirmado en exec 7065: el agente respondió "08:30 - José (Limpiezas),
  10:00 - Dueño (Limpiezas)" → la tool también trae el nombre del tratamiento.
- Por eso el preview reutiliza `Consultar agenda propia`, sin tool nueva.

### 3. El aviso de ausencia dispara el pipeline 3 aunque diga "movémelas"

Fuente:
- Diagnóstico de las execs 7064/7065: el `AI Agent` de `Asesor dentista` llamó a
  `Consultar agenda propia` y respondió listando los turnos y preguntando "¿cuál
  o cuáles querés cambiar?" — comportamiento del pipeline 5 (paso 1-2), no del 3.
  Ninguna llamada a `Bloquear horario` en el trace.
- `prompt-asesor-dentista.md` pipelines 3 y 5 actuales → el 5 arranca directo con
  "Consultar agenda propia" sin ninguna guarda de alcance; el 3 no contempla el
  fraseo "no voy a atender / movémelas".
- Handoffs previos del proyecto (`pickup/handoff/latest.md`) muestran el patrón
  ya usado para arreglar enrutamientos así: reforzar el paso 1 del pipeline con
  una condición explícita (ej. pipelines 3/4 de `prompt-cerebro.md` v22/v23).

### 4. Robustecer `Bloquear horario` contra dos fallos silenciosos

Fuente:
- `n8n_get_workflow` (`pysarHA4RAN2DVit`, mode `structure` + `filtered` sobre
  `Chequear bloqueo existente`, `If: ¿Hay bloqueo existente?`, `Insertar bloqueo`,
  `Crear evento bloque en google calendar`):
  - `If: ¿Hay bloqueo existente?` — condición `$json.id !== undefined`; salida 0
    (`true`) **sin nodos conectados**; salida 1 (`false`) → `Insertar bloqueo`.
  - `Chequear bloqueo existente` — query con `generate_series` + chequeo de
    solapamiento `b.hora_inicio < nuevo.hora_fin AND b.hora_fin > nuevo.hora_inicio`,
    `alwaysOutputData: true`, devuelve `id, fecha (to_char YYYY-MM-DD),
    hora_inicio, hora_fin, motivo`.
  - Cadena: `Insertar bloqueo` → `Buscar calendario del dentista` → `Crear evento
    bloque en google calendar` (httpRequest v4.4, sin `onError`) → `Guardar
    google_event_id en bloqueo` → `Call 'Detectar turnos afectados'`.
- `REFERENCES.md` → Google Calendar: bug 400 confirmado con el nodo nativo; se usa
  HTTP Request. Memoria `project_debug_google_calendar_400` + `futuras mejoras/
  google-oauth-produccion.md` → credencial OAuth2 en modo "Testing", 400
  recurrente confirmado 2026-08-26.
- `estrategia-entornos-dev-prod.md` §6 → "Tablas de estado: una prueba puede
  dejar una fila `pendiente` que secuestre un mensaje… es el bug de
  `fix-enrutamiento-renegociacion.md`".
- Skill `n8n-error-handling` (catálogo en `skills.md`; hoy no instalada) → salidas de error por
  nodo / `continueRegularOutput` para fallos ruidosos pero recuperables.

### 5. El retest depende de `fix-enrutamiento-renegociacion.md` y de liberar el 1/09

Fuente:
- `today's plan/fix-enrutamiento-renegociacion.md` → describe el bug de
  intercepción ciega en `Buscar renegociación activa` (Cerebro del agente),
  reportado 23/08 (execs 6189/6190/6194/6195), fix diseñado y sin construir.
- SQL sobre Supabase (`<SUPABASE_PROJECT_REF>`):
  - `bloqueos_agenda` dentista 9: `id=38` 2026-09-01 `15:00:00–23:59:59`
    "vacaciones"; `id=39/40/41` 2/09, 3/09, 4/09 día completo "vacaciones"
    (creados 2026-08-18).
  - `turnos` dentista 9, 1/09: `id=88` cliente 7 "José" 08:30–09:30 tratamiento 1;
    `id=89` cliente 13 "Dueño" 10:00–11:00 tratamiento 1; ambos `confirmado`.
  - `renegociaciones_activas`: vacía.
- Cruzado con el `If: ¿Hay bloqueo existente?` de `Bloquear horario` (decisión 4):
  un bloqueo de día completo del 1/09 solaparía `id=38` → rama `true` vacía →
  aborta.
