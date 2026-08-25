# Índice del flujo: Asesor dentista

## Visión global

Este flujo le da a los dentistas (`rol = dentista`) su propio agente por
WhatsApp, separado del que atiende a pacientes, para consultar su agenda,
bloquear horarios (con reflejo en Google Calendar), y cancelar/reagendar
turnos de sus pacientes en su nombre — todo autorizado por `dentista_id`
propio, sin excepción. Empieza en "Cerebro del agente" (que resuelve
identidad y decide, por `rol`, si deriva acá) y termina, del lado dentista,
en el mismo pipeline de envío/logueo que ya usan los pacientes. Del lado
"pregunta que nadie puede resolver", termina en una etiqueta de Chatwoot que
un dentista humano revisa. Es la Fase 1 del "plan maestro Asesor Dentista"
(ver `today's plan/asesor-dentista.md`) — consultar agenda propia ya estaba
construido de una sesión previa; bloquear/cancelar/reagendar/derivar son lo
nuevo de esta etapa.

## Nodos principales

**Enrutamiento (dentro de "Cerebro del agente", `5ap95dap1xBGUVTw`)**
- `36-if-es-dentista.md` → decide si el mensaje va al agente de pacientes o al de dentistas.
- `37-call-asesor-dentista.md` → ejecuta "Asesor dentista" cuando corresponde.
- `38-edit-fields-cerebro.md` → prepara `conversationId`/`accountId` para la rama paciente (blindaje de un bug de referencia cruzada).
- `39-call-derivar-a-dentista.md` → tool del agente de pacientes que deriva preguntas sin resolver.

**Agente principal "Asesor dentista" (`ATCmt3cnHKezcwZw`)**
- `01-trigger-asesor-dentista.md` → punto de entrada.
- `02-openai-chat-model-asesor-dentista.md` → modelo de lenguaje.
- `03-postgres-chat-memory-asesor-dentista.md` → memoria de conversación.
- `04-ai-agent-asesor-dentista.md` → genera la respuesta (systemMessage completo, 6 reglas).
- `05-call-consultar-agenda-propia.md` → tool: agenda del dentista.
- `06-call-bloquear-horario.md` → tool: bloquear horario.
- `07-call-cancelar-turno-dentista.md` → tool: cancelar turno de un paciente.
- `08-call-reagendar-turno-dentista.md` → tool: reagendar turno de un paciente.
- `09-call-consultar-disponibilidad-asesor-dentista.md` → tool: chequear disponibilidad antes de reagendar.

**Sub-workflow "Bloquear horario" (`pysarHA4RAN2DVit`)**
- `10-trigger-bloquear-horario.md`
- `11-insertar-bloqueo.md` → escribe `bloqueos_agenda` (soporta rangos multi-día).
- `12-buscar-calendario-del-dentista.md`
- `13-crear-evento-bloque-en-google-calendar.md` → refleja el bloqueo en Google Calendar (1 evento por día).
- `14-guardar-google-event-id-en-bloqueo.md`

**Sub-workflow "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`, clon de "Cancelar turno")**
- `15-trigger-cancelar-turno-dentista.md`
- `16-traer-turno-cancelar-turno-dentista.md` → autoriza por `dentista_id`.
- `17-if-cancelar-turno-dentista.md`
- `18-update-rows-cancelar-turno-dentista.md`
- `19-edit-fields-turno-no-encontrado-cancelar.md`
- `20-borrar-turno-en-google-calendar-cancelar.md`

**Sub-workflow "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`, clon de "Reagendar turno")**
- `21-trigger-reagendar-turno-dentista.md`
- `22-traer-turno-reagendar-turno-dentista.md` → autoriza por `dentista_id`.
- `23-if-turno-existe-reagendar.md`
- `24-edit-fields-turno-no-encontrado-reagendar.md`
- `25-revalidar-slot-libre.md`
- `26-if-slot-libre.md`
- `27-horario-no-disponible.md`
- `28-duracion-del-tratamiento-reagendar.md`
- `29-calcular-nueva-hora-fin.md`
- `30-actualizar-turno.md`
- `31-actualizar-evento.md`

**Sub-workflow "Derivar a dentista" (`z976901fyjbuhaBy`)**
- `32-trigger-derivar-a-dentista.md`
- `33-traer-etiquetas-actuales.md`
- `34-agregar-etiqueta-nueva.md`
- `35-guardar-etiquetas.md`

**Extensión de "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`, workflow compartido)**
- `40-turnos-ocupados-del-dia.md` → suma bloqueos de agenda a los turnos ocupados.
- `41-calcular-slots-libres.md` → agrega comparación determinística de hora puntual (`hora_deseada`/`hora_deseada_disponible`).

## Conexiones y lógica

### Enrutamiento desde Cerebro del agente

- **`Guardar mensaje del usuario` → `If: ¿es dentista?`**
  - **Razón**: apenas se guarda el mensaje entrante, hay que decidir a qué
    agente va, antes de que llegue a ningún `AI Agent`.
  - **Lógica**: evalúa `{{ $('Preparar entrada').item.json.rol }} == "dentista"`.

  | Rama / output | Condición | Nodo destino |
  |---|---|---|
  | true | `rol == "dentista"` | `Call 'Asesor dentista'` |
  | false | `rol != "dentista"` | `Edit Fields` (→ `AI Agent` de pacientes) |

- **`If: ¿es dentista?` (true) → `Call 'Asesor dentista'`**
  - **Razón**: bifurcación completa de qué agente responde, no una tool más.
  - **Lógica**: mapea los 6 inputs del trigger de "Asesor dentista" desde
    `Preparar entrada` (incluye `rol`, reservado para la Fase 2 descartada).

- **`Call 'Asesor dentista'` → `Sanitizar formato` + `Execute a SQL query`**
  - **Razón**: sin importar cuál agente respondió, el resto del pipeline
    (formatear para WhatsApp, guardar historial) es agnóstico de quién
    generó la respuesta — mismo fan-out que ya tenía `AI Agent`/`Filtrar
    cierre` para pacientes.
  - **Lógica**: fan-out simple, ambos nodos reciben el mismo ítem `{ output: <texto> }`.

- **`If: ¿es dentista?` (false) → `Edit Fields` → `AI Agent` (pacientes)**
  - **Razón**: blindar `conversationId`/`accountId` contra el bug de
    referencia cruzada dentro de sub-nodos del `AI Agent` (ver
    `38-edit-fields-cerebro.md`), antes de que la tool `Call 'Derivar a
    dentista'` los necesite.
  - **Lógica**: `Set` que solo declara esos 2 campos como `number`, el resto
    del ítem se descarta — cualquier otro campo (`nombre`, `chatInput`,
    `contextoTemporal`) se sigue leyendo con `$('Preparar entrada')...`
    dentro del `AI Agent`.

- **`AI Agent` (pacientes) → `Call 'Derivar a dentista'` (tool)**
  - **Razón**: regla 4 del `systemMessage` de pacientes — cuando ninguna
    otra tool resuelve el pedido, se etiqueta la conversación en vez de
    decir "llamá a la clínica".
  - **Lógica**: `account_id`/`conversation_id` fijos desde `$json` (poblado
    por `Edit Fields`), `motivo` en modo IA.

### Agente principal y sus tools

- **`When Executed by Another Workflow` → `AI Agent`**
  - **Razón**: entrega los 6 campos recibidos de "Cerebro del agente" al agente.
  - **Lógica**: paso directo, sin transformación.

- **`OpenAI Chat Model` / `Postgres Chat Memory` → `AI Agent`** (vía `ai_languageModel`/`ai_memory`)
  - **Razón**: motor de generación y memoria de 25 mensajes por
    `conversationId`, misma infraestructura que "Cerebro del agente" pero
    instancias propias.

- **5 tools → `AI Agent`** (vía `ai_tool`): `Call 'Consultar agenda propia'`,
  `Call 'Bloquear horario'`, `Call 'Cancelar turno (dentista)'`, `Call
  'Reagendar turno (dentista)'`, `Call 'Consultar disponibilidad'`.
  - **Razón**: cubren las 4 acciones de la Fase 1 (consultar, bloquear,
    cancelar, reagendar) más el chequeo de disponibilidad que usa reagendar.
  - **Lógica**: todas fijan `dentista_id = {{ $json.dentista_id }}` (nunca
    lo decide el modelo); el resto de los parámetros de cada una van en modo
    IA (`$fromAI`).

### Bloquear horario

- **`When Executed by Another Workflow` → `Insertar bloqueo`**
  - **Razón**: persistir el rango pedido como filas de `bloqueos_agenda`.
  - **Lógica**: `generate_series` genera una fila por día del rango, con
    `CASE WHEN` para aplicar `hora_inicio`/`hora_fin` solo en los extremos.

- **`Insertar bloqueo` → `Buscar calendario del dentista` → `Crear evento bloque en google calendar` → `Guardar google_event_id en bloqueo`**
  - **Razón**: reflejar cada fila insertada como un evento en el Google
    Calendar del dentista (decisión 9), evento-por-fila para mantener 1:1 la
    fuente de verdad (Supabase) con su espejo visual (Calendar).
  - **Lógica**: por cada fila (una por día), busca el calendario del
    dentista, crea el evento vía `HTTP Request` (credencial predefinida de
    Google, no el nodo nativo), y guarda el `id` del evento de vuelta en
    `bloqueos_agenda`.

### Cancelar turno (dentista)

- **`When Executed by Another Workflow` → `Traer turno` → `If` → `Update rows in a table` → `Borrar turno en Google Calendar`** (rama turno encontrado)
  - **Razón**: mismo patrón que "Cancelar turno" de pacientes, pero
    autorizando por `dentista_id` en vez de `cliente_id` — único cambio de
    lógica real está en la query de `Traer turno`.
  - **Lógica**: si `Traer turno` matchea (turno `confirmado`, del
    `dentista_id` que pide cancelar), marca `estado = 'cancelado'` y borra
    el evento de Calendar.
- **`If` (rama turno no encontrado) → `Edit Fields`**
  - **Razón**: dar un mensaje claro sin distinguir "no existe" de "es de otro dentista" (no filtrar esa información).

### Reagendar turno (dentista)

- **`Reagendar turno` (trigger) → `Traer turno` → `If: ¿turno existe?` → `Revalidar slot libre` → `If: ¿Slot libre?` → `Duración del tratamiento` → `Calcular nueva_hora_fin` → `Actualizar turno` → `Actualizar evento`**
  - **Razón**: mismo patrón que "Reagendar turno" de pacientes (autorización
    por `dentista_id`), con una revalidación de último momento antes de
    escribir el cambio, por si el horario se ocupó mientras transcurría la
    conversación.
  - **Lógica**: dos puntos de corte posibles — turno no encontrado/no
    autorizado (→ `Edit Fields`) o slot ya ocupado al revalidar (→ `horario
    no disponible`) — antes de calcular la nueva hora de fin y escribir el
    cambio en Supabase + Google Calendar. Desde 2026-08-23, "ya ocupado"
    también cruza contra un turno confirmado de otro dentista que comparta
    `consultorio_id` (Dentista A/Dentista B).

### Derivar a dentista

- **`When Executed by Another Workflow` → `Traer etiquetas actuales` → `Agregar etiqueta nueva` → `Guardar etiquetas`**
  - **Razón**: la API de labels de Chatwoot reemplaza la lista completa de
    etiquetas — hay que traer las actuales antes de escribir, para no
    borrar etiquetas que la conversación ya tuviera.
  - **Lógica**: GET → combinar con `necesita-dentista` (deduplicado) → POST.

### Extensión de Consultar disponibilidad

- **`Consultar disponibilidad` (trigger) → `Turnos ocupados del día` → `Merge` → `Calcular slots libres`**
  - **Razón**: es el único lugar del sistema donde se calculan horarios
    libres — los bloqueos de agenda tienen que restarse acá, no en otro
    lado, para que ningún paciente pueda reservar un horario bloqueado.
  - **Lógica**: `Turnos ocupados del día` ahora hace `UNION ALL` contra
    `bloqueos_agenda`; `Calcular slots libres` además calcula
    `hora_deseada_disponible` en código cuando se manda `hora_deseada`, para
    que el modelo no tenga que inferirlo mirando la lista de `slots`. Desde
    2026-08-23, `Turnos ocupados del día` también cruza contra turnos de
    otro dentista que comparta `consultorio_id` (Dentista A/Dentista B) — el
    `UNION ALL` con `bloqueos_agenda` sigue siendo solo por el propio
    dentista (un bloqueo propio no reserva la sala para el compañero).

## Estado actual del flujo

- **Implementados**: los 5 workflows completos (Asesor dentista, Bloquear
  horario, Cancelar turno (dentista), Reagendar turno (dentista), Derivar a
  dentista), el enrutamiento en Cerebro del agente, y la extensión de
  Consultar disponibilidad — todos activos y probados en producción al
  2026-08-11 (ver `today's plan/asesor-dentista.md`, paso 10 y verificación).
- **En desarrollo**: ninguno.
- **Pendientes**:
  - `Call 'Consultar disponibilidad'` de "Asesor dentista" sin actualizar
    con el patrón `hora_deseada`/`hora_deseada_disponible` (ver
    `09-call-consultar-disponibilidad-asesor-dentista.md`).
  - Fase 3 (reprogramación masiva con renegociación conversacional) y
    "derivación activa" con aviso por canal externo — construcción diferida,
    ver `today's plan/asesor-dentista.md`, sección "Plan maestro".
  - Confirmar con Dueño si se borra el workflow duplicado y viejo "Bloquear
    horario" (`GsDehwDC9UZrV8px`, inactivo).

## Historial de cambios

- 2026-08-07/08: diseño inicial y tabla `bloqueos_agenda`.
- 2026-08-09: "Bloquear horario", "Cancelar turno (dentista)", "Reagendar
  turno (dentista)" construidos y validados; extensión de "Consultar
  disponibilidad" (UNION ALL).
- 2026-08-10: workflow "Asesor dentista" construido, probado suelto (paso
  6.8, 3 bugs de configuración corregidos); integrado a "Cerebro del
  agente" (`If: ¿es dentista?`, `Call 'Asesor dentista'`, `Edit Fields`);
  "Derivar a dentista" construido y probado.
- 2026-08-11: prueba real dentista+paciente por WhatsApp (4 bugs
  encontrados y corregidos: description de `Call 'Bloquear horario'`,
  draft sin publicar de "Consultar disponibilidad", comparación de hora
  puntual, chequeo cruzado inconsistente); bloqueos reflejados en Google
  Calendar (3 nodos nuevos en "Bloquear horario", 2 bugs de configuración
  corregidos en la primera prueba).
- 2026-08-11: documentación final (este índice, notas de nodo, node-list,
  actualización de `Acciones esperadas del agente.md`).
- 2026-08-23: `Turnos ocupados del día` (nodo 40) y `Revalidar slot libre`
  de "Reagendar turno (dentista)" (nodo 25) ahora cruzan también contra
  turnos de otro dentista que comparta `consultorio_id` — Dentista A y Dentista B
  comparten consultorio y camilla físicos, no pueden tener turnos
  confirmados superpuestos entre sí. Columna `clientes.consultorio_id`
  agregada como parte del mismo cambio. Ver
  `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`.
