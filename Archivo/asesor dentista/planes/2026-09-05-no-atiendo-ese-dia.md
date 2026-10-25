# Enrutar "no voy a atender ese día" al bloqueo + cascada de renegociación

> Plan con nombre propio (no `latest.md`) porque `today's plan/latest.md` tiene
> abierta la tarea "Duración custom de turnos + gancho de cascada", sin cerrar.
> Este plan es paralelo y no la pisa.

## Contexto

El 27/08 ~20:00 (hora {{CIUDAD}}) Dentista A probó, escribiéndole por audio al **Asesor
Dentista**, el mecanismo de "aviso de ausencia → bloqueo del día → aviso y
reprogramación de los pacientes afectados". No funcionó nada de eso.

Reconstruido con `n8n_executions` y Supabase:

- **Mensaje real (exec 7064/7065, `conversationId 9`):** *"te quería avisar que el
  martes de la semana que viene no voy a atender. Si me podés mover la consulta
  para otros días en otros horarios."*
- **Qué hizo el bot:** lo tomó como el **pipeline 5** (*Reagendar el turno de un
  paciente*) por la parte "movémelas". Llamó a `Consultar agenda propia`, listó
  los turnos del martes 1/09 (turno 88 José 08:30 Limpieza, turno 89 Dueño 10:00
  Limpieza) y preguntó cuál mover. Después (7070/7071) intentó mover el de Dueño
  al 3/09 10:30 → "no hay disponibilidad" (el 3/09 son las vacaciones de Dentista A,
  `bloqueos_agenda id=40`), sin explicar el motivo. Dentista A no siguió.
- **Estado en base:** `bloqueos_agenda` sin filas nuevas del 27/08; turnos 88 y 89
  siguen `confirmado`; `renegociaciones_activas` vacía. Ejecuciones de `Bloquear
  horario`, `Detectar turnos afectados`, `Renegociación de turno`, `Reagendar
  turno (dentista)` el 27/08: **cero**.

**Causa raíz:** la cascada de renegociación (bloquear día → `Detectar turnos
afectados` → `Renegociación de turno`) tiene un **único disparador: la tool
`Bloquear horario`**. Dentista A no pidió "bloquear", el agente lo mandó por el
reagendo manual (que no bloquea, no avisa y no negocia con el paciente), y el
prompt del Asesor Dentista ni siquiera menciona que bloquear un día dispara la
cascada — el agente no sabe que existe.

**Qué se busca:** que un aviso de ausencia del dentista ("el [día] no voy a
atender", con o sin "movémelas") lo lleve a: mostrarle qué turnos de ese día se
verían afectados (hora, paciente, tratamiento) para que evalúe qué día le
conviene no atender; con su OK, bloquear el día vía `Bloquear horario`; y dejar
que la cascada ya construida y probada el 2026-08-11 contacte y renegocie con
cada paciente. Se reutiliza el mecanismo existente, no se construye uno nuevo.

## Alcance

**Incluido:**

- Reescritura del pipeline 3 del prompt del Asesor Dentista: disparo ampliado
  (aviso de ausencia), paso nuevo de preview de turnos afectados, y aviso final
  de que los pacientes ya están siendo contactados.
- Guarda nueva en el pipeline 5: los pedidos de "mover todos los turnos de un
  día" / "no atiendo ese día" se encaminan al pipeline 3.
- Bundle: subir a n8n el fix v8 del mismo System Message (explicar el bloqueo
  propio cuando `Consultar disponibilidad` no trae horarios), que está escrito
  en la copia de referencia pero nunca se subió.
- Dos ajustes de robustez en el workflow `Bloquear horario` (Riesgos A y B).

**Explícitamente fuera de esta etapa:**

- Timeout / derivación si un paciente nunca cierra la renegociación (ya estaba
  fuera de alcance en la Fase 3 del plan maestro).
- Preview exacto para bloqueos **parciales de día**: el preview vía `Consultar
  agenda propia` es por día completo; la detección autoritativa de qué turnos se
  pisan sigue siendo `Detectar turnos afectados`. Un tool dedicado de "preview de
  turnos afectados" (misma query de solapamiento que el nodo `Turnos afectados`,
  sin efectos) queda como mejora futura si aparece la necesidad.
- El plan abierto `fix-enrutamiento-renegociacion.md` no se resuelve acá, pero es
  dependencia del retest (ver Decisión 5).

## Decisiones (con el porqué)

### 1. Reutilizar `Bloquear horario` → cascada, no construir un camino nuevo

El intent "no voy a atender ese día, reprogramá los turnos" se resuelve
bloqueando el día con la tool `Bloquear horario`, que ya encadena `Detectar
turnos afectados` → `Renegociación de turno`. El cambio es de enrutamiento en el
prompt, no de arquitectura.

**Por qué**: la cascada ya está construida, conectada y probada de punta a punta
en producción (2026-08-11). Hacer un segundo disparador o un flujo paralelo sería
duplicar maquinaria que ya existe y funciona, con más superficie para bugs.

### 2. Preview de turnos afectados **antes** de bloquear, con OK explícito

Antes de confirmar el bloqueo, el bot llama a `Consultar agenda propia` y le
muestra al dentista, para el día que quiere no atender, una línea por turno con
`hora – paciente – tratamiento`. Le aclara que si bloquea, esos pacientes se
contactan automáticamente uno por uno para reprogramar. Le ofrece confirmar, o
ver primero cómo queda otro día.

**Por qué**: pedido explícito de Dueño. El dentista muchas veces todavía no
decidió firme qué día no atender — quiere ver a quién afecta cada opción para
elegir (ej. "viendo los turnos, mejor no atiendo el miércoles"). Disparar avisos
a pacientes es una acción visible e irreversible de cara al cliente; que el
dentista vea el impacto y confirme evita mandar mensajes por un día que después
cambia.

### 3. El aviso de ausencia dispara el pipeline 3 aunque diga "movémelas"

El pipeline 3 se activa también cuando el dentista avisa que no va a atender un
día, incluso si en el mismo mensaje agrega "reprogramá / movémelas / pasálas a
otro día". El pipeline 5 (reagendo) queda solo para mover **un** turno puntual ya
identificado; una guarda nueva en su paso 1 redirige al pipeline 3 los pedidos de
día completo.

**Por qué**: es exactamente lo que falló el 27/08 — el modelo se quedó con
"movémelas" y eligió el pipeline equivocado. "No atiendo el día X" y "reprogramá
lo de ese día" son la misma intención; separarlas en dos pipelines según cómo lo
fraseé el dentista es frágil.

### 4. Robustecer `Bloquear horario` contra dos fallos silenciosos

- **Riesgo A — solapamiento parcial aborta sin avisar.** Hoy `Chequear bloqueo
  existente` → `If: ¿Hay bloqueo existente?` deja la rama `true` vacía y sin
  salida: si el rango pedido pisa *cualquier* bloqueo existente, el workflow
  termina sin insertar ni devolver nada. El paso 6 del prompt asume que la tool
  devuelve los datos del bloqueo existente — hoy no lo hace. Conectar esa rama a
  un `Set` que devuelva `{ ya_bloqueado: true, ...datos del bloqueo }`.
- **Riesgo B — el nodo de Google Calendar corta la cascada si falla.** `Crear
  evento bloque en google calendar` (HTTP, sin `onError`) está entre `Insertar
  bloqueo` y `Call 'Detectar turnos afectados'`. Si tira 400 (OAuth en "Testing",
  problema recurrente), el bloqueo se inserta pero la cascada nunca arranca.
  Ponerle `onError: continueRegularOutput`.

**Por qué**: los dos convierten un fallo parcial en "el dentista cree que quedó
resuelto y no se avisó a nadie" — el peor modo de falla para esta función. El
Riesgo A además es el que se cruza justo con el estado real de Dentista A el 1/09
(bloqueo de vacaciones desde las 15:00).

### 5. El retest end-to-end depende de `fix-enrutamiento-renegociacion.md` y de liberar el 1/09

- Antes del retest, aplicar (o al menos tener presente) el fix de
  `fix-enrutamiento-renegociacion.md`: hoy `Buscar renegociación activa` en
  "Cerebro del agente" intercepta *cualquier* mensaje de un cliente con una fila
  `pendiente`. José y Dueño son clientes de prueba; con filas `pendiente` sueltas,
  sus respuestas durante la renegociación se pueden desviar mal.
- Para probar el bloqueo del **día completo** del martes 1/09 sin que aborte por
  el Riesgo A, primero ajustar/borrar `bloqueos_agenda id=38` (1/09
  15:00→23:59:59, "vacaciones").

**Por qué**: sin esto el retest daría un resultado engañoso (una renegociación
que "no anda" por un bug de enrutamiento distinto, o un bloqueo que aborta en
silencio por el solapamiento con las vacaciones ya cargadas).

## Nodos, parámetros, credenciales y servicios definidos

Solo cambios en `Bloquear horario` (`pysarHA4RAN2DVit`). El resto es prompt.

### Nodo nuevo: `Bloqueo ya existente` (`n8n-nodes-base.set`, v3.4)

Cierra la rama `true` de `If: ¿Hay bloqueo existente?`, que hoy está vacía y sin
salida (Riesgo A). Devuelve al llamador (la tool `Bloquear horario` del Asesor
Dentista) los datos del bloqueo que ya cubre el rango, para que el agente pueda
informarlos en vez de recibir una respuesta vacía.

**Ubicación en n8n:** nuevo nodo `Set` colgando de la salida `true` (primera
salida) de `If: ¿Hay bloqueo existente?`. Sin conexión de salida (nodo final de
esa rama, igual que el patrón de `Guardar google_event_id en bloqueo`).

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Mode | Manual Mapping |
| Include Other Input Fields | **On** (pasa `id`, `fecha`, `hora_inicio`, `hora_fin`, `motivo` que ya trae `Chequear bloqueo existente`) |

**Parámetros extensos:**

**Campo: Fields to Set** (ubicación: cuerpo del nodo)

| Name | Type | Value |
|---|---|---|
| `ya_bloqueado` | Boolean | `true` |

*(los datos del bloqueo existente ya vienen de `Chequear bloqueo existente`
—`SELECT id, to_char(b.fecha,'YYYY-MM-DD') AS fecha, b.hora_inicio, b.hora_fin,
b.motivo`—; si devolvió más de una fila, este nodo procesa la primera, alcanza
para avisarle al dentista que ese día ya tiene bloqueo. El paso 6 del pipeline 3
del prompt es el que lee este resultado.)*

**Credencial/servicio:** ninguna.
**Conecta a:** nada (nodo final de la rama `true`).

### Nodo: `Crear evento bloque en google calendar` (`n8n-nodes-base.httpRequest`, v4.4) — ajuste

**Ubicación en n8n:** pestaña "Settings" del nodo.

| Campo (caja en n8n) | Valor |
|---|---|
| On Error | Continue (using regular output) |

**Por qué:** si la API de Google Calendar falla, el flujo tiene que seguir a
`Guardar google_event_id en bloqueo` → `Call 'Detectar turnos afectados'` igual.
El `google_event_id` quedará nulo para ese bloqueo (aceptable; se puede
resincronizar aparte), pero los pacientes afectados se avisan.
**Conecta a:** `Guardar google_event_id en bloqueo` (sin cambios de cableado).

## Próximos pasos

1. **Prompt (copia de referencia):** ✅ hecho. `prompt de agentes/asesor de
   dentista/prompt-asesor-dentista.md` quedó en **v10** (2026-09-05): la v9
   (changelog + pipeline 3 reescrito + guarda en pipeline 5 paso 1 + índice)
   **unificada** con el contenido que estaba vivo solo en n8n y nunca había
   vuelto a la copia — párrafo de duración de turno/tratamiento en "Regla
   dura", columna `Duración` en la tabla de tratamientos, y el ejemplo de
   confirmación de rango del pipeline 3. Además se corrigió `(18hs)` →
   `(19:30hs)` en "Resolución de fechas ambiguas" (horario real 8:30–19:30, ya
   usado por `prompt-cerebro.md` v26). Estructura revalidada: índice ↔
   secciones ok, sin duplicados. Detalle de qué vino de cada lado en el
   changelog v10 del archivo.
2. **Prompt (n8n):** 🟡 parcial. El System Message del `AI Agent` de `Asesor
   dentista` (`ATCmt3cnHKezcwZw`) fue **v10** en vivo hasta el 2026-09-06
   (verificado por MCP, coincidía línea por línea: índice, Regla dura con
   duración, tabla con columna Duración, pipeline 3 con disparo ampliado +
   preview + aviso final, guarda del pipeline 5). **Después se escribieron en
   la copia de referencia, sin pegar todavía en n8n, las versiones v11 → v14:**
   - **v11** — `sin_bloqueos: true` (o lista vacía) de "Consultar bloqueos
     propios" no es un error del sistema: refuerzo en pipeline 2 paso 2 y
     pipeline 3 paso 4. Salió del retest del bloqueo para el martes 15 (ejec.
     n8n `7590`/`7607`), donde el agente se negó a bloquear porque el
     sub-workflow devolvía 0 filas. Sub-workflow `Consultar bloqueos propios`
     (`939oGHOgnuYil45K`) ya corregido aparte.
   - **v12** — `cantidad: 0` de "Buscar paciente por nombre" no es un error del
     sistema: pipeline 6 pasos 1-3 (caso "Jose" sin tilde, ejec. `7615`/`7616`).
     Va con la descripción nueva del nodo tool `Call 'Buscar paciente por
     nombre'` y con los fixes 1-2 del sub-workflow `Tg36zktXWXiLjkjT`.
   - **v13** — bloque `## Contexto de esta conversación` movido al final del
     prompt para habilitar el prompt caching de OpenAI (cambio a
     `gpt-5.6-terra`). No cambia ninguna regla, es sólo reordenar.
   - **v14** — `sin_turnos: true` de "Consultar agenda propia" no es un error
     del sistema: refuerzo en pipeline 1 paso 2 (mismo texto que v11 le dio al
     pipeline 2). Era el pendiente **opcional** del handoff 2026-09-06 ("###
     Opcional (prompt) — mención del caso 'sin turnos'"); Dueño decidió
     aplicarlo igual. Sub-workflow `Consultar agenda propia`
     (`OiYh8KSPIoyxcnIX`) ya devuelve `{ sin_turnos: true, mensaje }` desde el
     06/09 (probado a nivel nodo con el registro de Dentista A, ejec. `7543`/`7544`).

   **✅ Superado (25/10):** las v11-v14 se subieron después con las tandas
   de prompts del Asesor (hoy va por la v30, `prompt-asesor-dentista.md`).
   Lo de abajo queda como historia.

   **Acción pendiente (vieja):** pegar la copia de referencia completa (v11+v12+v13+v14
   juntas, un solo reemplazo del System Message) en `ATCmt3cnHKezcwZw` —
   Testing primero — y pegar también la descripción nueva del nodo tool `Call
   'Buscar paciente por nombre'`. Después, las pruebas: caso "dentista sin
   turnos futuros" + regresión con turnos; caso "Jose" sin tilde + nombre
   inexistente; retest del bloqueo del martes con "Consultar bloqueos propios"
   en 0 filas. Modelo del nodo: `gpt-5.6-terra` (con `reasoningEffort: low` y
   `contextWindowLength` 15 en `Postgres Chat Memory`, ver
   `today's plan/modelo-por-agente.md`). *(Aparte de este plan: pegar
   `prompt-renegociacion-turno.md` v3 en `AI Agent` de "Renegociación de turno"
   `qaIjHARdOqVI2nIt` —vivo en n8n está en v2, le falta el guardrail—; el
   Cerebro va por su lado, ver `prompt-cerebro.md` v27.)*
3. **`Bloquear horario` (`pysarHA4RAN2DVit`), modo profesor:** ✅ hecho
   (2026-09-05).
   a. ✅ Nodo `Set` `Bloqueo ya existente` (`ya_bloqueado: true` + Include Other
      Input Fields) colgado de la salida `true` de `If: ¿Hay bloqueo existente?`,
      sin salida.
   b. ✅ `Crear evento bloque en google calendar` → `On Error: Continue (using
      regular output)` (`onError: continueRegularOutput`). Nota: primero quedó por
      error en `continueErrorOutput` (salida de error sin conectar → mismo Riesgo
      B); corregido.
   c. ✅ `n8n_validate_workflow`: 0 errores, 0 warnings.
4. **Dependencia `fix-enrutamiento-renegociacion.md`: DIFERIDA** (decidido con
   Dueño 2026-09-06). No se aplica antes del retest. Confirmado en Supabase que
   la columna `en_espera_primera_respuesta` no existe (ese fix sigue sin correr)
   y que `renegociaciones_activas` está en **0 filas**. Se corre el retest con la
   tabla limpia: las 2 filas que crea la cascada son las únicas y los mensajes de
   prueba de José/Dueño van sobre esas filas (la derivación que se quiere
   probar). El bug de `fix-enrutamiento` es sobre mensajes NO relacionados de un
   cliente con fila pendiente vieja — no aplica mientras la tabla esté limpia y
   las personas de prueba solo hablen de la renegociación. `fix-enrutamiento` se
   retoma después del retest.
5. **Preparar el escenario — OPCIÓN B, martes 2026-09-15** (decidido 2026-09-06).
   Estado real al 2026-09-06: turnos 88 (José/cliente 7, 08:30 Limpieza) y 89
   (Dueño/cliente 13, 10:00 Limpieza), dentista 9 (Dentista A), siguen `confirmado`
   en `fecha=2026-09-01` (ya pasó) con `google_event_id` real. Único turno futuro
   real del dentista 9: turno 68 (cliente 13, 2026-09-09 11:00). `bloqueos_agenda`
   solo los 4 de vacaciones 1–4/09, todos en el pasado. Nada a futuro.
   **No se tocan los turnos 88/89 viejos.** Se crean 2 turnos de prueba nuevos
   para el dentista 9 (Dentista A) el martes 15/09: Limpieza (trat 1) 08:30 y 10:00,
   pacientes José (cliente 7) y Dueño (cliente 13). Se crean **agendándolos por
   el bot como paciente** (no por SQL directo), para que los eventos de Google
   Calendar queden bien: un `INSERT` a mano deja `google_event_id` nulo y el
   reagendo de la cascada lo trata como turno fantasma y no confirma éxito.
   Números: Dentista A `<tel-redactado>`, José `<tel-redactado>`, Dueño `<tel-redactado>`.
6. **Retest end-to-end** (ver Verificación; ajustar la fecha del escenario a la
   elegida en el paso 5).
   ⚠️ **2026-09-07: un primer retest parcial destapó 2 bugs del preview del
   pipeline 3** (el agente no conocía los días de atención del dentista y
   contaba mal los turnos afectados cuando el último día del rango es parcial).
   Se abrió el plan hermano
   `today's plan/agenda-dentista-y-preview-afectados.md` (columnas de agenda en
   `clientes` + herramienta nueva `Consultar turnos afectados por bloqueo` +
   prompt v15). **El retest end-to-end de este plan se corre recién con ese
   plan hermano aplicado y probado** — si no, el preview sigue mostrando mal a
   quién afecta.
   ✅ Retest end-to-end 6/6 (16/09).
7. ✅ (25/10) Documentación revisada contra n8n (`Bloquear horario`,
   updatedAt `2026-10-16T20:54:55.018Z`, igual al de `node-list-sistema.md`):
   las 11 notas y el índice ya existían desde el L5 (24/09) y se mantuvieron
   en las tandas siguientes. Se corrigieron 4 datos: la nota 11 decía que el
   `Set` venía del diseño original (lo agregó este plan, Riesgo A); la nota 07
   y el índice tenían el `onError` y el `Set` "sin fecha" (fueron el 05/09,
   paso 3); a la nota 08 le faltaba el `RETURNING id`; y quedó contestada por
   lectura la pregunta de `node-list-sistema.md` sobre la guarda si falla
   Calendar (no hay ni hace falta: el `UPDATE` guarda NULL y la cascada
   sigue; el caso 8 de la verificación, opcional, sigue sin correr). La
   única ejecución en error del workflow (13781, 12/10) fue la secuencia de
   `renegociaciones_activas` desfasada por la preparación de una prueba, ya
   anotada en `hallazgos-documentacion.md`. `Acciones esperadas del
   agente.md` no hacía falta tocarlo. Plan archivado.
   Era: Con todo probado: notas de nodo (`nodos/nodos-Renegociación de turno/` — nota
   de `Bloquear horario`, nota nueva del `Set`), `index/index-Renegociación de
   turno.md`, y `Acciones esperadas del agente.md` si corresponde. Recién ahí
   archivar este plan.

## Verificación

Escenario: `bloqueos_agenda id=38` ya liberado; por WhatsApp real como Dentista A.

1. **Aviso de ausencia con "movémelas".** Texto/audio: *"el martes que viene no
   voy a atender, reprogramá los turnos."* → el bot llama a `Consultar agenda
   propia` y responde con la lista `08:30 – José – Limpieza` y `10:00 – Dueño –
   Limpieza`, aclarando que si bloquea el martes esos dos pacientes se contactan
   automáticamente. **No** debe entrar al reagendo manual ni preguntar "¿cuál
   muevo?".
2. **Preview de otro día.** "¿y el miércoles qué tengo?" → el bot re-lista los
   turnos del miércoles sin bloquear nada.
3. **Confirmar el bloqueo del martes.** → una ejecución de `Bloquear horario`;
   fila(s) nueva(s) en `bloqueos_agenda` para el 1/09; **una ejecución de
   `Detectar turnos afectados`**.
4. **Cascada.** `Detectar turnos afectados` devuelve 2 filas (turnos 88 y 89) → 2
   filas en `renegociaciones_activas` (`estado='pendiente'`) → 2 ejecuciones de
   `Renegociación de turno` con `es_inicio=true`; José y Dueño reciben un WhatsApp
   iniciado por el bot.
5. **Cierre.** Respondiendo como cada paciente y negociando: `turnos` 88/89 con
   `fecha`/`hora` nuevas, evento de Calendar actualizado, filas de
   `renegociaciones_activas` en `resuelta`.
6. **Regresión pipeline 5.** "Pasá el turno de Dueño del jueves a las 10 al
   viernes" (un turno puntual) → sigue funcionando por el pipeline 5, sin
   encaminar al bloqueo.
7. **Regresión bloqueo sin turnos.** Bloquear un día sin turnos confirmados →
   `Detectar turnos afectados` devuelve 0 filas, no se manda ningún mensaje, el
   bot no menciona pacientes afectados.
8. **Riesgo B.** (Opcional, si se puede forzar) con el nodo de Calendar fallando,
   confirmar que `Call 'Detectar turnos afectados'` igual se ejecuta.

Cruces: `n8n_executions` sobre `ATCmt3cnHKezcwZw`, `pysarHA4RAN2DVit`,
`QQNHlE4sFH5Lt74l`, `qaIjHARdOqVI2nIt`, `lY33QUWMDnhzyZMX`; SQL sobre
`bloqueos_agenda`, `turnos`, `renegociaciones_activas`.
