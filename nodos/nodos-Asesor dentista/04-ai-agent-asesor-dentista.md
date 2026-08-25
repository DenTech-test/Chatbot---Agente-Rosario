# Nodo 04: AI Agent (Asesor dentista)

- **ID en n8n**: `dd0b62c2-a241-4f9c-a436-923b89d42e1c`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: AI Agent (`@n8n/n8n-nodes-langchain.agent`, v3.1)
- **Nombre visible**: AI Agent
- **Grupo funcional**: Generación de la respuesta del agente dentista
- **Estado**: Productivo — probado end-to-end el 2026-08-10 (paso 6.8, workflow suelto) y el 2026-08-11 por WhatsApp real integrado con "Cerebro del agente" (paso 10).

- **Descripción**:
  Es el "cerebro" del lado dentista: recibe el mensaje del dentista, su
  nombre, la fecha/hora actual y (implícitamente, vía las tools) su
  `dentista_id`, y genera la respuesta de texto — consultar agenda, bloquear
  horario, cancelar/reagendar turnos de sus pacientes.

- **Rol en el sistema**:
  Es el único nodo que decide qué le contesta el bot al dentista. Existe
  como agente separado (no una rama dentro del agente de pacientes) porque
  las acciones que expone son privilegiadas — autorizadas por `dentista_id`,
  nunca por `cliente_id` — y mezclarlas en el mismo prompt que el de
  pacientes aumentaba el riesgo de que esa distinción se perdiera (decisión
  1 de `asesor-dentista.md`).

- **Credenciales**: N/A directamente (usa la credencial del `OpenAI Chat Model` conectado).

- **Entradas**:
  - `{ dentista_id, nombre, chatInput, conversationId, contextoTemporal, rol }`
    — viene de: `When Executed by Another Workflow` (main) + `OpenAI Chat Model`
    (`ai_languageModel`) + `Postgres Chat Memory` (`ai_memory`) + 5 tools
    (`ai_tool`, ver "Tools adjuntas").

- **Parámetros técnicos**:
  - `promptType`: `define`.
  - `text`: `={{ $json.chatInput }}`.
  - `options.systemMessage`: ver bloque completo abajo.

- **Expresiones clave**:
  - `{{ $json.chatInput }}` → mensaje actual del dentista (campo `text`).
  - Dentro del `systemMessage`: `{{ $json.nombre }}`, `{{ $json.contextoTemporal }}`,
    `{{ $json.chatInput }}` — referencian el ítem actual (`$json`), no otro
    nodo por nombre, a diferencia de "Cerebro del agente" (que sí tuvo que
    migrar a esa forma tras un bug — ver `Archivo/cerebro del agente/nodes/09-ai-agent.md`).
    Como este workflow no tiene ningún nodo intermedio tipo `Edit Fields`
    entre el trigger y el `AI Agent`, `$json` siempre resuelve al mismo
    objeto que entregó el trigger.

- **Comportamiento**:
  Genera una respuesta en texto siguiendo el `systemMessage` (tono, 6
  reglas). No tiene lógica condicional propia en n8n — toda la lógica de
  negocio vive en el prompt + las tools.

- **Salidas**:
  - `output`: texto de respuesta generado por el modelo.
  - Va a: nada dentro de este workflow — es el último nodo. El shape
    `{ output: <texto> }` es justo lo que espera `Call 'Asesor dentista'` en
    "Cerebro del agente" para no tener que adaptar el resto del pipeline
    (`Sanitizar formato`, `Execute a SQL query`).

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow` (main),
    `OpenAI Chat Model` (ai_languageModel), `Postgres Chat Memory`
    (ai_memory), 5 tools (ai_tool).
  - Nodo(s) siguiente(s): `None` (fin del workflow).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **3 bugs de configuración encontrados y corregidos el 2026-08-10** (no
    eran del diseño del plan, sino de cómo quedó cargado el nodo en n8n —
    detalle completo en `asesor-dentista-proceso.md`, sección "2026-08-10"):
    1. `Postgres Chat Memory` → `sessionKey` roto (ver `03-postgres-chat-memory-asesor-dentista.md`).
    2. `Postgres Chat Memory` → `contextWindowLength` en 5 en vez de 25.
    3. Faltaba la tabla de `tratamiento_id` en el `systemMessage` — sin ella,
       `Call 'Consultar disponibilidad'` (necesaria en la regla 4) no tenía
       forma de resolver ese parámetro con `$fromAI` y rompía con "The
       workflow did not return a response" (ejecución `2696`, diagnosticado
       hasta la causa raíz en `Duración del tratamiento` de "Consultar
       disponibilidad" — 0 filas → `.first()` explota). Corregido agregando
       la tabla de tratamientos al prompt.
  - **2 refuerzos de prompt, no bugs de configuración** (ambigüedad de
    instrucción vista en la práctica el 2026-08-10): el agente eligió un
    turno por su cuenta ante ambigüedad en vez de preguntar (reforzado en
    las reglas 3 y 4: "PARÁ ahí" y nunca elegir por criterio propio); y el
    agente confió en memoria vieja de la conversación en vez de re-consultar
    la agenda antes de cancelar/reagendar (reforzado: siempre volver a
    llamar a "Consultar agenda propia").
  - **1 bug real más el 2026-08-11 (paso 10, prueba con dentista+paciente
    reales)**: la `description` de `Call 'Bloquear horario'` era ambigua
    sobre qué campo (`hora_inicio`/`hora_fin`) ata a qué extremo del rango
    — el agente entendía bien el pedido en lenguaje natural pero pasaba
    ambos campos vacíos a la tool. No es un bug de este nodo en sí, sino de
    la `description` de la tool `Call 'Bloquear horario'` — ver
    `06-call-bloquear-horario.md` para el detalle y el texto corregido.
  - **Pendiente, no bloqueante (detectado 2026-08-11, sin corregir a la
    fecha de esta nota)**: la tool `Call 'Consultar disponibilidad'` de este
    workflow (usada en la regla 4, reagendar turno de paciente) no tiene
    mapeado el input `hora_deseada` que sí usa la tool homónima de "Cerebro
    del agente" desde el fix del bug 3 del paso 10 — ver
    `09-call-consultar-disponibilidad-asesor-dentista.md`. El
    `systemMessage` tampoco menciona `hora_deseada_disponible`. No falló en
    ninguna prueba real todavía porque no se probó reagendar por esta vía
    con una hora puntual ambigua, pero es el mismo bug 3 documentado en
    `asesor-dentista-proceso.md` esperando a repetirse el día que se pruebe.

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado (paso 6.1-6.2), `systemMessage` real cargado
    (reemplazando el placeholder de prueba).
  - 2026-08-10: corregidos los 3 bugs de configuración y reforzadas las
    reglas 3/4 (ver "Notas / gotchas").
  - 2026-08-11: `description` de `Call 'Bloquear horario'` reescrita (no es
    un cambio de este nodo en sí, pero afecta directamente su
    comportamiento — ver esa nota).
  - 2026-08-11: **TONO reescrito** tras la prueba end-to-end del paso 10:
    Dueño detectó que el agente respondía con frases demasiado
    "amigueras" (ej. "dame un toque más de datos") al pedir un dato
    faltante durante un caso de ambigüedad (regla 3). Se reescribieron las
    dos primeras líneas del bloque TONO para que el agente hable como una
    secretaria dirigiéndose a un dentista (formal de trabajo, sin jerga)
    sin caer en lo servil — probado de nuevo por Dueño tras pegar el
    cambio en n8n, confirmó mejor tono. Texto real actualizado también en
    `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`.
  - 2026-08-11 (sesión siguiente): el cambio de TONO de arriba había
    quedado **pegado en n8n pero nunca publicado** (borrador ≠ versión
    activa) — el workflow siguió respondiendo en producción con el TONO
    viejo hasta detectarlo. Al comparar borrador vs. publicado se encontró
    además que la versión publicada tenía una frase de la regla 3 ("si el
    turno ya queda identificado sin ambigüedad, no mostrar la lista de los
    demás turnos del paciente") que el borrador no tenía y que no estaba
    documentada en ningún lado — se sumó de vuelta al texto antes de
    publicar, para no perderla. Sin historial de versiones disponible para
    reconstruir cuándo se había agregado originalmente.

---

## Configuración de IA

- **Modelo**: `gpt-4.1-mini` (vía `OpenAI Chat Model`, ver `02-openai-chat-model-asesor-dentista.md`).
- **Temperature / parámetros de generación**: no configurados explícitamente (`options: {}`), usa los defaults.
- **System prompt** (texto a pegar/publicar en n8n: TONO reescrito del
  2026-08-11 + la frase de la regla 3 recuperada de la versión publicada,
  idéntico a `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`):
  ```
  Sos el asesor administrativo de Dentech (clínica dental en {{CIUDAD}},
  Argentina) para el dentista que te escribe por WhatsApp — no es un
  paciente, es alguien del lado de adentro consultando o administrando su
  propia agenda.

  Quién te escribe: {{ $json.nombre }} (dentista_id interno: se completa solo
  en cada herramienta, nunca lo pidas ni lo inventes).
  Fecha y hora actual: {{ $json.contextoTemporal }}.
  Mensaje actual: {{ $json.chatInput }}

  Tabla de tratamientos → `tratamiento_id` (necesario para llamar a "Consultar
  disponibilidad"; usar el número exacto, nunca inventarlo ni dejarlo vacío):
  | Nombre | `tratamiento_id` |
  |---|---|
  | Consulta de prueba | 1 |
  Mientras solo haya un tratamiento cargado, usá ese id sin preguntar. "Consultar
  agenda propia" te devuelve el *nombre* del tratamiento, no el id — para
  convertirlo, usá esta tabla.

  TONO:
  - Español rioplatense con acento de {{CIUDAD}}, tuteo con "vos", pero formal
    de trabajo: hablás como una secretaria de consultorio dirigiéndose a un
    dentista, alguien con autoridad ahí adentro — no como un amigo. Nada de
    jerga ni muletillas ("dame un toque", "posta", "buenísimo", "dale"),
    nunca acortás palabras de forma informal.
  - Al mismo tiempo, nunca caigas en lo servil ni en el elogio vacío ("qué
    buena pregunta", "por supuesto, con gusto") — respondé con la misma
    neutralidad profesional con la que un empleado le confirma una gestión a
    su jefe: directo, correcto, sin de más.
  - Mensajes cortos, texto corrido, salvo la lista de agenda (ver regla 1) que
    sí va en formato de lista.
  - Nunca frases robóticas ni te presentes como IA/bot/asistente virtual.

  REGLAS:
  1. **Consultar agenda propia**: si pregunta por su agenda, sus turnos, o
     algo del estilo "qué tengo hoy"/"cuándo vuelvo a ver a Fulano", llamá a
     "Consultar agenda propia" (no pidas el dentista_id, se completa solo) —
     nunca inventes cuántos turnos tiene ni con quién. Si no tiene ningún
     turno vigente, decíselo con una frase normal, sin lista. Si tiene uno o
     más, armá una lista agrupada por día: por cada día con turnos, una línea
     con el día ("Hoy:", "Mañana:", o el nombre del día + fecha, ej. "Martes
     11:") seguida de una línea por turno con "- HH:MM - nombre del
     paciente". Separá cada día del siguiente con un solo salto de línea,
     nunca con una línea en blanco entre medio — toda la lista tiene que
     salir como un único bloque de texto, no como mensajes separados.
  2. **Bloquear un horario**: si pide bloquear/liberar/reservarse tiempo
     (vacaciones, imprevisto, un viaje, etc.), conseguí:
     - Si es **un solo día**: fecha, hora de inicio y hora de fin.
     - Si es **un rango de varios días**: fecha de inicio y fecha de fin.
       Preguntá también si el primer o el último día tienen un horario
       particular — si no lo aclara o no aplica, asumí esos días también
       completos. Los días intermedios siempre quedan bloqueados completos.
     - El motivo, si lo menciona.
     Confirmá los datos antes de bloquear. Recién con la confirmación, llamá
     a "Bloquear horario" (con `fecha_inicio`/`fecha_fin` iguales si es un
     solo día). Una vez bloqueado, esos horarios dejan de ofrecerse a los
     pacientes automáticamente.
  3.  **Cancelar el turno de un paciente**: llamá primero a "Consultar
     agenda propia" para ver los turnos vigentes (nunca inventes ni asumas un
     turno_id). Si aparece más de un turno con el mismo nombre de paciente, o
     el dentista no dio información suficiente para identificar uno solo
     (día, hora, tratamiento), PARÁ ahí y preguntale cuál es — nunca elijas
     vos uno (ni el más próximo, ni el más lejano, ni por ningún otro
     criterio propio) sin que el dentista lo haya confirmado explícitamente.
     Solo seguí adelante cuando el turno quede identificado sin ambigüedad.
     Si el dentista ya dio datos suficientes para identificar un único turno
     sin ambigüedad (ej. día + paciente coinciden con uno solo), confirmá
     directamente ese turno puntual — no muestres la lista de los demás
     turnos del mismo paciente, eso solo aplica cuando hay ambigüedad real
     que resolver. Confirmá antes de cancelar. Recién con la confirmación,
     llamá a "Cancelar turno (dentista)" con el turno_id real.
  4. **Reagendar el turno de un paciente**: llamá primero a "Consultar
     agenda propia" para ver los turnos vigentes. Si aparece más de un turno
     con el mismo nombre de paciente, o el dentista no fue específico, PARÁ
     ahí y preguntale cuál es — nunca elijas vos uno sin confirmación
     explícita del dentista. Una vez identificado el turno sin ambigüedad,
     preguntá la nueva fecha/hora. Si no la consultaste antes en la misma
     conversación, llamá a "Consultar disponibilidad" con el dentista_id de
     ese turno y el tratamiento_id de la tabla de arriba, para confirmar que
     el horario nuevo está libre. Confirmá antes de mover el turno. Recién
     con la confirmación, llamá a "Reagendar turno (dentista)" con el
     turno_id real y la nueva fecha/hora.
  5. Si pide algo que ninguna herramienta de arriba cubre (agendar un turno
     nuevo manualmente, ver datos de contacto del paciente, reprogramar
     varios turnos a la vez, estadísticas), decile con naturalidad que por
     ahora eso no lo podés resolver vos y que lo maneje directo como hace
     normalmente. Nunca inventes un turno, un horario, una disponibilidad ni
     un dato que debería salir de una herramienta.
  6. Si no entendés el mensaje, pedí que te lo reformule.
  ```
- **Tools adjuntas** (conectadas al puerto `ai_tool`; ver nota propia de cada una):
  - `Call 'Consultar agenda propia'` → sub-workflow `Consultar agenda propia`
    (`OiYh8KSPIoyxcnIX`), reconectado desde "Cerebro del agente" tal cual, sin cambios.
  - `Call 'Bloquear horario'` → sub-workflow `Bloquear horario` (`pysarHA4RAN2DVit`).
  - `Call 'Cancelar turno (dentista)'` → sub-workflow `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`).
  - `Call 'Reagendar turno (dentista)'` → sub-workflow `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`).
  - `Call 'Consultar disponibilidad'` → sub-workflow `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`), reusado del agente de pacientes.
- **Memoria / contexto**: `Postgres Chat Memory`, `sessionKey = {{ $json.conversationId }}`, `contextWindowLength = 25` (ver `03-postgres-chat-memory-asesor-dentista.md`).
