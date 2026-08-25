# Cambiar idioma a portugués (clon del sistema para Brasil)

## Contexto

Dueño está evaluando con su socio llevar este mismo sistema (bot de WhatsApp
para gestión de turnos de clínicas dentales) a clínicas dentales de Brasil.
La idea **no** es tocar el sistema de {{NOMBRE_CLINICA}}
({{CIUDAD}}, Argentina) — sería un clon completo en un servidor/instancia nuevos,
en portugués de Brasil. Este documento es puramente de investigación: releva
todo lo que depende del idioma/región en el sistema actual, para que Dueño y
su socio puedan dimensionar el esfuerzo real de implementarlo en el correr de
una semana. **No se tocó nada del sistema real.**

## Resumen ejecutivo

**No es solo cambiarle el prompt.** Hay cuatro frentes de trabajo distintos:

1. **Prompts** (el más grande en volumen): reescribir ~1.530 líneas entre los
   3 prompts, no traducir palabra por palabra — el tono, los ejemplos, la
   tabla de resolución de fechas y hasta el registro (voseo) están pensados
   para Argentina y no tienen equivalente directo en portugués.
2. **Código n8n fuera del prompt**: al menos 2 nodos de código tienen el
   idioma/huso horario de Argentina hardcodeado, y es muy probable que haya
   más sin auditar todavía (ver sección 2).
3. **Datos e infraestructura nueva**: nada se migra, todo se da de alta de
   cero (número de WhatsApp brasileño, cuenta de Google Calendar, proyecto de
   Supabase, datos reales de la clínica) — esto depende de terceros (el
   socio, Meta/Evolution API), no es trabajo de código.
4. **Contenido humano**: el tono creíble del bot actual viene de manierismos
   reales de {{CIUDAD}} que Dueño fue cargando con el tiempo. Eso no se puede
   generar solo — hace falta alguien que hable portugués de Brasil (idealmente
   de la región puntual de la clínica) para dar frases reales, igual que se
   hizo acá.

La parte **mecánica** (traducir texto, cambiar 2-3 líneas de código, clonar
los workflows) es viable en pocos días. Lo que históricamente tomó semanas en
este proyecto (ver el changelog de `prompt-cerebro.md`, más de 15 rondas de
ajuste desde el 24/07 hasta hoy) fue el **afinado**: encontrar y corregir
casos de alucinación/fechas mal resueltas con pruebas reales. Ese ciclo hay
que volver a correrlo en portugués — el comportamiento del modelo con fechas,
grounding y tono no está garantizado que sea idéntico en otro idioma. Ver
sección 6.

---

## 1. Prompts de los agentes

Son 3 archivos, la fuente real vive en el campo "System Message" del nodo
`AI Agent` de cada workflow en n8n (las copias en
`prompt de agentes/<agente>/` son solo referencia):

| Prompt | Líneas | Workflow / agente |
|---|---|---|
| `prompt-cerebro.md` | 887 | Cerebro del agente — atiende pacientes |
| `prompt-asesor-dentista.md` | 487 | Asesor Dentista — atiende dentistas (rol admin) |
| `prompt-renegociacion-turno.md` | 157 | Renegociación de turno — reprograma turnos movidos por la clínica |

### Qué hay que sacar (específico de Argentina/{{CIUDAD}}/esta clínica)

- **Identidad de la clínica**: "{{NOMBRE_CLINICA}}", "San
  Juan 2770, {{CIUDAD}}", los 4 nombres de dentistas reales, los `dentista_id`/
  `tratamiento_id` de las tablas de referencia, el horario "martes, miércoles
  y jueves de {{HORARIO}}" — todo esto es dato de negocio de *esta* clínica,
  se reemplaza por completo con los datos de la clínica brasileña (no hay
  nada que "traducir" acá, hay que cargarlo de cero cuando el socio lo pase).
- **Tono "Español rioplatense con vos"** y toda la sección de Tono/Ejemplos de
  estilo de los 3 prompts: son reglas de registro específicas de Argentina
  (uso de "vos", cuáles verbos suenan a colegueo porteño/rosarino como
  "tirar", qué tildes se relajan en la escritura informal, "Buenísimo",
  "Dale", "posta"). Nada de esto tiene traducción literal a portugués — hay
  que reconstruir la sección entera con manierismos reales de Brasil (ver
  sección 5, esto no es un trabajo de traducción sino de contenido nuevo).
- **La tabla "Resolución de fechas ambiguas"** (idéntica en `prompt-cerebro.md`
  y `prompt-asesor-dentista.md`, ~35 líneas cada una): el encabezado dice
  literalmente "Habla así la gente en Argentina, resolvé cada expresión con
  esta tabla". Las expresiones ("pasado mañana", "el jueves que viene", "este
  finde") tienen equivalente en portugués ("depois de amanhã", "próxima
  quinta", "este final de semana") pero hay que rearmar la tabla completa con
  el vocabulario correcto — no es un simple find/replace porque cambia la
  estructura gramatical de las frases, no solo la palabra.
- **La "Regla dura" y los pipelines numerados** (grueso del contenido, ~500
  líneas de `prompt-cerebro.md` y ~350 de `prompt-asesor-dentista.md`): la
  *lógica* de negocio (nunca inventar un turno_id, llamar a la herramienta
  antes de confirmar, chequeo cruzado entre dentistas, etc.) se mantiene
  intacta — es la que costó semanas de ajuste y no depende del idioma. Lo que
  cambia es únicamente el texto en español → portugués de cada instrucción,
  manteniendo la estructura de pasos/herramientas exactamente igual.
- **Todo el changelog histórico** (las entradas fechadas al principio de cada
  archivo, ej. "2026-08-23 — v26..."): es historial de esta clínica, no se
  traduce ni se copia — el clon arranca con un changelog propio en blanco.

### Qué se mantiene igual (no depende del idioma)

- **Formato de fechas numéricas día/mes** ("12/8" = 12 de agosto, nunca
  mes/día): Brasil usa el mismo formato que Argentina, esta regla no cambia.
- **La estructura entera de pipelines/reglas duras**: qué herramienta llamar
  en qué paso, cuándo pedir confirmación, cuándo hacer chequeo cruzado entre
  dentistas — es lógica de producto, no de idioma. Traducir el texto sin
  tocar esta estructura es justamente lo que evita tener que rehacer todo el
  trabajo de diseño de los pipelines.
- **El sentinel `NO_RESPONDER`** (detección de cierre de conversación): es un
  token técnico que interpreta un nodo `Filter` de n8n, no texto que vea el
  paciente — queda igual, sin traducir.
- **Los nombres de campos/variables `{{ }}`** (`contextoTemporal`, `nombre`,
  `chatInput`, `dia_semana`, etc.): son expresiones n8n, no texto de cara al
  usuario — quedan igual.

### Decisión pendiente: voseo → portugués

El español rioplatense de este bot usa "vos" consistentemente. El portugués
de Brasil no tiene un equivalente exacto: lo más natural en un chat de
WhatsApp informal es **"você"** (a menudo elidido: "Quer marcar uma
consulta?" en vez de "Você quer..."). Esta es una decisión de tono que
conviene validar con un hablante nativo antes de fijarla en el prompt — no es
una elección técnica.

---

## 2. Código n8n con idioma/región hardcodeados (fuera del prompt)

Esto es lo que más fácil se pasa por alto si se piensa que "cambiar el
prompt" alcanza — hay lógica en JavaScript, dentro de nodos `Code`, que
también depende del idioma/huso horario:

### Confirmado

- **Nodo `Preparar entrada`** (workflow "Cerebro del agente", Code node):
  genera el campo `contextoTemporal` — la *única* fuente de fecha/hora real
  que usa el LLM para resolver "mañana", "el jueves", etc. — con:
  ```js
  new Date().toLocaleDateString('es-AR', { timeZone: 'America/Argentina/Buenos_Aires' })
  ```
  Hay que cambiar `'es-AR'` → `'pt-BR'` y el `timeZone` al de la ciudad
  brasileña real (ver "Pregunta abierta" abajo — Brasil tiene varios husos
  horarios, no es automático). Si esto queda en español, el dato que recibe
  el modelo llega en español aunque tenga que responder en portugués —
  funciona igual (los modelos son multilingües) pero es una inconsistencia
  innecesaria y una fuente extra de confusión para el modelo justo en la
  parte más sensible del prompt (fechas), que ya generó bugs reales en
  español (ver sección 6).
- **Nodo `Calcular slots libres`** (workflow "Consultar disponibilidad", Code
  node): tiene una constante `TIMEZONE = 'America/Argentina/Buenos_Aires'`
  declarada pero no usada en el cálculo (todo el cálculo de slots es
  aritmética simple sobre strings `HH:MM`, sin conversión real de huso
  horario). Hoy no tiene efecto funcional, pero conviene actualizarla
  igual por prolijidad y porque documentado así ("declarada pero no usada")
  es fácil que alguien la dé por buena en el futuro si se llega a usar. Este
  mismo nodo tiene además `HORARIO_ATENCION` hardcodeado (horario de
  atención de la clínica) — no es un tema de idioma, es dato de negocio que
  de todas formas hay que recargar con los horarios reales de la clínica
  brasileña (mismo problema que ya está anotado en
  `futuras mejoras/horario-de-atencion-configurable.md` para este proyecto).

### Pendiente de auditar (no confirmado, pero probable)

- El prompt de "Asesor Dentista" depende de un campo `dia_semana` que calcula
  un Code node en el workflow "Consultar agenda propia" — por el mismo patrón
  que `Preparar entrada`, es razonable esperar que también use
  `toLocaleDateString('es-AR', ...)` o equivalente. **No se confirmó el
  código exacto de ese nodo en esta investigación** — es el primer lugar a
  revisar al arrancar el clon, junto con cualquier otro Code node del
  sistema. Antes de tocar nada, conviene un grep sistemático de
  `toLocaleDateString`, `toLocaleString`, `Intl.DateTimeFormat` y
  `'es-AR'`/`America/Argentina` sobre los JSON exportados de los 9 workflows,
  para no encontrar estos casos uno por uno en producción como pasó varias
  veces con el bug de horario desactualizado (ver v26 del changelog de
  `prompt-cerebro.md`).

### Transcripción de audio (Whisper)

El nodo `OpenAI` (recurso Audio, operación `transcribe`, workflow "Recepción
de mensajes") **no tiene el idioma fijado** (`options: {}`, detección
automática). Esto significa que ya hoy transcribiría audios en portugués sin
tocar nada — pero fijar explícitamente `language: 'pt'` en el clon es una
mejora recomendada (no bloqueante): reduce el riesgo de que Whisper
mal-detecte el idioma en audios cortos o con ruido, algo más probable que con
español dado que hoy el parámetro nunca se puso a prueba con otro idioma.

### Lo que NO hace falta tocar

- **Notificación de errores** (workflow separado, manda un mensaje de
  Telegram al chat privado de Dueño cuando algo falla): el mensaje está en
  español, pero es 100% interno — nunca lo ve un paciente ni el socio de
  Brasil salvo que sea él quien monitoree errores directamente. No es parte
  del producto, es tooling de desarrollo. Traducirlo es opcional y bajo
  impacto.

---

## 3. Bases de datos (Supabase)

**No hay que traducir la base de datos.** Esto merece explicarse porque es
la pregunta que hiciste explícitamente ("indicá cuáles hay que cambiar y por
qué"):

### Lo que NO cambia (y por qué)

- **Nombres de tablas y columnas** (`clientes`, `turnos`, `tratamientos`,
  `dentista_id`, `hora_inicio`, etc.): son metadata técnica, invisibles para
  el paciente — el LLM nunca las menciona tal cual, siempre las traduce a
  lenguaje natural en su respuesta. Traducirlas obligaría a reescribir cada
  query SQL y cada expresión n8n de los 9 workflows sin ningún beneficio para
  el producto — puro riesgo de romper algo por cero ganancia.
- **Valores de los `check` constraints** (`clientes.rol` ∈ {`cliente`,
  `dentista`}, `turnos.estado` ∈ {`confirmado`, `cancelado`, `reagendado`,
  `error`}): mismo caso — son valores internos que el código compara con
  `=`, nunca se muestran al paciente en crudo.

### Lo que SÍ cambia (y por qué)

- **El contenido de las filas**, no la estructura: nombre de la clínica,
  nombres de los dentistas, nombres de los tratamientos (`tratamientos.nombre`
  hoy tiene "Limpiezas", "Blanqueamientos", etc. en español — estos sí los ve
  el paciente tal cual, vía la respuesta del LLM, así que van en portugués:
  "Limpezas", "Clareamentos", etc.), horarios reales, dirección. Esto no es
  "traducir datos existentes" — es cargar datos nuevos de cero para la
  clínica brasileña, igual que se hizo acá con los datos reales de {{NOMBRE_CLINICA}}
  (ver el changelog "Datos de la clínica" de `prompt-cerebro.md`, 2026-08-13).
- **El proyecto de Supabase en sí**: al ser un servidor nuevo completo, hace
  falta un proyecto de Supabase nuevo (o un schema nuevo si se decide
  compartir instancia — no recomendado por aislamiento de datos entre
  clínicas de países distintos) con las mismas 7 tablas replicadas
  (`clientes`, `turnos`, `tratamientos`, `mensajes_historial`,
  `bloqueos_agenda`, `renegociaciones_activas`, `resumenes_conversaciones`) y
  la tabla `n8n_chat_histories` que crea automáticamente el nodo de memoria.

### Pregunta abierta: huso horario real

Las columnas `fecha`/`hora_inicio`/`hora_fin` de `turnos` y `bloqueos_agenda`
son `date`/`time without time zone` — no llevan huso horario en la columna
misma, todo el manejo de zona horaria pasa por los Code nodes de n8n (sección
2). Hoy Argentina está en UTC-3 sin horario de verano. **Brasil no es
uniforme**: São Paulo/Río de Janeiro también están en UTC-3 (sin horario de
verano desde 2019), pero Manaus es UTC-4 y Río Branco/Acre es UTC-5. El
`timeZone` de `Preparar entrada` tiene que apuntar a la ciudad real de la
clínica — esto depende de en qué ciudad de Brasil arranca el piloto (ver
"Preguntas para el socio" al final).

---

## 4. Infraestructura y servicios externos (nada se migra, todo se da de alta nuevo)

| Servicio | Qué hace falta | Por qué |
|---|---|---|
| **n8n** | Instancia nueva (o espacio aislado en la existente) con los 9 workflows exportados/reimportados: Recepción de mensajes, Cerebro del agente, Asesor Dentista, Renegociación de turno, Agendar/Cancelar/Reagendar turno, Consultar disponibilidad, Consultar mis turnos, Limpieza de memoria, Notificación de errores | Es el motor del sistema completo — clonar cada workflow y recablear sus credenciales a las nuevas (Supabase, Google Calendar, OpenAI, Evolution API) |
| **Supabase** | Proyecto nuevo con el mismo schema (sección 3) | Aislar datos de pacientes de Brasil de los de {{CIUDAD}} — son clínicas y (probablemente) responsables legales distintos |
| **WhatsApp (Evolution API)** | Número de WhatsApp brasileño nuevo, instancia de Evolution API nueva, inbox de Chatwoot nuevo apuntando a ese número | El bot recibe mensajes vía este stack — no se puede compartir número con la clínica argentina |
| **Google Calendar** | Cuenta/credencial OAuth2 nueva de la clínica brasileña (o de cada dentista, según cómo se organice allá) | Cada dentista tiene su propio calendario hoy (ver `REFERENCES.md`); estructura se replica, cuentas son nuevas |
| **OpenAI** | Misma familia de modelo (`gpt-4.1-mini`, multilingüe — no hace falta cambiar de modelo para portugués) pero con una API key/billing propio | La credencial usada hoy es de créditos gratuitos de n8n (`n8n free OpenAI API credits`) — no served para producción de una clínica nueva ni para transcripción de audio a escala |
| **Telegram** (notificación de errores) | Opcional: bot/chat nuevo si el que va a recibir los avisos de error de Brasil es otra persona | Es tooling interno, no bloqueante |

**Nota sobre plantillas de WhatsApp**: como el sistema usa Evolution API (no
la API oficial de WhatsApp Business Cloud de Meta), no hay plantillas HSM
pre-aprobadas por Meta que traducir/re-aprobar — Evolution API no opera bajo
ese esquema. Si en algún momento futuro se migrara a la API oficial de Meta,
ahí sí aplicaría un proceso de aprobación de plantillas por idioma, pero hoy
no es parte de este sistema y no bloquea el clon.

### Evolution API vs. API oficial (Twilio u otro BSP) — evaluar para Brasil

Surgió al hablar de las plantillas: ¿convendría para el clon de Brasil usar
un proveedor como **Twilio** en vez de Evolution API? Vale aclarar dos cosas
antes de decidir:

- **Twilio no es una alternativa que evite las reglas de Meta — las hereda.**
  Twilio es un *BSP* (Business Solution Provider), un revendedor autorizado
  de la misma WhatsApp Business Cloud API de Meta. Da mejor infraestructura y
  soporte, pero el mensaje sale igual por el canal oficial de Meta: la
  ventana de 24hs y las plantillas HSM aplican igual con Twilio, con Meta
  directo, o con cualquier otro BSP (360dialog, Gupshup, etc.).
- **La ventana de 24hs no limita cuántos mensajes se intercambian** —
  mientras el paciente le haya escrito al bot en las últimas 24hs, no hay
  límite de cantidad de mensajes en ninguna dirección. La restricción es
  solo sobre **quién inicia la conversación**: el bot no puede escribirle
  primero a alguien que no le escribió en las últimas 24hs, salvo con una
  plantilla pre-aprobada (una por idioma).

**Dónde pegaría esto en este sistema puntual** — hay exactamente dos flujos
donde el bot inicia la conversación sin que el paciente haya escrito antes:
1. **Renegociación de turno**: cuando la clínica mueve un turno, el bot le
   escribe primero al paciente para avisarle y renegociar.
2. **Recordatorios automáticos** (24h y 2h antes del turno — columnas
   `recordatorio_24h_enviado`/`recordatorio_2h_enviado` ya están en el schema
   de `turnos`, aunque el workflow que los dispara no está implementado
   todavía).

Ambos casos casi siempre caen fuera de la ventana de 24hs (el paciente
agendó hace días, no le escribió al bot desde entonces). Con la API oficial
(Twilio incluido), esos dos mensajes tendrían que ser plantillas fijas
pre-aprobadas por Meta, con espacios para variables, en vez de texto libre
generado por el LLM como es hoy — y una plantilla por idioma, así que acá sí
volvería a aparecer el tema de re-aprobar para portugués. El resto del
flujo (todo lo que arranca porque el paciente escribe primero) no se ve
afectado en ningún escenario.

**El trade-off, para decidir con el socio**:
- **Evolution API** (lo que usa hoy {{CIUDAD}}): sin restricciones de ventana ni
  plantillas, pero corre sobre el protocolo no oficial de WhatsApp Web —
  riesgo real de que Meta banee el número si detecta patrón de bot/spam.
- **Twilio / API oficial**: número protegido oficialmente por Meta (mucho
  más difícil que lo baneen), a cambio de que Renegociación de turno y los
  recordatorios automáticos dejen de ser texto libre del LLM y pasen a ser
  plantillas fijas pre-aprobadas (una por idioma).

No hay una respuesta objetivamente mejor — depende de cuánto pese para el
socio el riesgo de baneo vs. perder la libertad de esos dos mensajes
proactivos. Queda como pregunta abierta, no decidida en este documento.

---

## 5. Tono y contenido regional — el trabajo no técnico

Esta es la parte que Dueño ya intuía en su mensaje ("debería de cargarle
seguramente ejemplos y manierismos") y es, en la práctica, tan importante
como el trabajo técnico. El prompt actual es explícito sobre esto — la nota
en `REFERENCES.md` dice:

> "Critical: el agente representa un negocio en {{CIUDAD}}, Argentina. Tiene que
> imitar el dialecto y las formas de hablar reales de esa zona — no español
> neutro/estándar."

Y el propio prompt trae un placeholder pendiente para expresiones reales de
los dentistas ("[Pendiente: sumar acá frases/expresiones reales de Dentista B
y Dentista A cuando las tengas]"). El equivalente para Brasil necesita lo mismo:

- **Definir la región**: Brasil no es homogéneo — el portugués carioca
  (Río), paulista (San Pablo), nordestino, etc. tienen expresiones y
  entonaciones distintas, igual que "rosarino" no es "español genérico".
  Hace falta saber en qué ciudad/región arranca la clínica piloto para poder
  escribir un prompt creíble, no un "portugués de manual" (el prompt actual
  advierte explícitamente contra esto: "mejor casual genérico y creíble que
  una caricatura de acento" — el mismo criterio aplica en portugués).
- **Conseguir frases reales**: idealmente de la propia secretaria/dentistas
  de la clínica brasileña, tal como se hizo acá. Sin esto, el prompt puede
  arrancar funcional pero sonará genérico hasta que se sumen ejemplos reales
  (mismo camino que siguió este proyecto: arrancó "genérico" y se fue
  afinando con el tiempo).
- Esto **no lo puede resolver Claude solo** — necesita a alguien que hable
  portugués de Brasil nativo, idealmente de la región específica.

---

## 6. Por qué esto no es "traducir y listo" — testing

El changelog de `prompt-cerebro.md` documenta más de 15 rondas de ajuste real
desde el 24/07 hasta hoy (24/08), la mayoría por bugs de **grounding**
(el modelo confirma un turno sin haber llamado a la herramienta, calcula mal
un día de la semana, reutiliza datos de un mensaje anterior como si fueran
reales) encontrados con **pruebas reales en producción/Testing**, no en el
diseño inicial del prompt. Ejemplos concretos ya documentados: el modelo
dijo "ya te dejo reservado el turno" sin haber agendado nada (16/08), calculó
mal el día de la semana de una fecha real (17/08 y 22/08, dos veces
distintas), y no volvió a consultar disponibilidad cuando debía (23/08).

No hay garantía de que estos mismos patrones de falla se comporten igual en
portugués — el modelo es el mismo (`gpt-4.1-mini`), pero su comportamiento de
"grounding" y cálculo de fechas podría variar por idioma. **Recomendación**:
antes de dar por confiable el clon, repetir contra él la misma batería de
casos ya conocidos que rompieron el original (fechas ambiguas tipo "el jueves
26" cuando no es jueves, confirmar una acción sin haber llamado la
herramienta, pedir una hora puntual después de haber preguntado el listado
general, etc. — la lista completa de casos está en el changelog de
`prompt-cerebro.md` y `prompt-asesor-dentista.md`). Repetir esta batería es
más rápido que descubrirla de cero porque ya se sabe qué buscar, pero sigue
siendo trabajo real de prueba, no algo que se garantice solo por traducir
bien el texto.

---

## Preguntas abiertas para el socio (antes de poder arrancar en serio)

1. **¿En qué ciudad/región de Brasil arranca el piloto?** Define el huso
   horario real (sección 3) y, más importante, el registro/acento del prompt
   (sección 5) — sin esto no se puede escribir un prompt creíble, solo uno
   genérico.
2. **¿Ya existe un número de WhatsApp brasileño disponible** para dar de alta
   en Evolution API, o hay que gestionarlo desde cero?
3. **¿Hay alguien (el socio, un dentista de allá, cualquier persona)** que
   pueda dar frases/expresiones reales en portugués de esa región para el
   tono del bot? Sin esto, el prompt arranca "traducido" y no "nativo".
4. **¿Los datos reales de la clínica** (nombres de dentistas, tratamientos
   que ofrecen, horarios, dirección) ya están definidos, o hay que
   armarlos con el socio como se hizo acá con {{NOMBRE_CLINICA}} (proceso que en este
   proyecto tomó varias idas y vueltas, ver changelog "Datos de la clínica"
   del 2026-08-13)?
5. **¿Evolution API o un proveedor oficial (Twilio u otro BSP)?** Ver
   sección 4 — depende de cuánto pese el riesgo de baneo del número (Evolution
   API) contra perder la libertad de texto del bot en Renegociación de turno
   y los recordatorios automáticos (API oficial).

## Estimación honesta para "una semana"

- **Viable en una semana**: clonar los 9 workflows de n8n, crear el proyecto
  de Supabase con el mismo schema, traducir mecánicamente los 3 prompts
  (estructura/pipelines/reglas duras intactos, solo el texto), corregir los
  Code nodes de idioma/huso horario, dar de alta las credenciales nuevas —
  **siempre que las preguntas 2 y 4 de arriba ya tengan respuesta** antes de
  arrancar (número de WhatsApp y datos de la clínica son la dependencia
  externa más lenta, no el trabajo de Claude/Dueño).
- **No viable en una semana**: que el bot quede tan afinado y confiable en
  portugués como el sistema actual en español. Eso tomó un mes de iteración
  real acá (24/07 → hoy) y depende de pruebas con casos reales, no solo de
  escribir bien el prompt. Es razonable esperar una primera versión
  funcional en una semana, con una ronda de ajuste posterior — el mismo
  camino que ya recorrió este proyecto.
