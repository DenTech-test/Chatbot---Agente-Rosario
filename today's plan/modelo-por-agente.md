# Modelo de lenguaje por agente

## Contexto

El 2026-09-06, en la conversación de prueba `conversationId 7`, el Cerebro le
dijo a un paciente que "el martes 14 de septiembre con Dentista A no hay horarios
libres para limpieza" cuando ese día está completamente vacío en el calendario.

El diagnóstico (ejecución `7553` del Cerebro + sub-ejecuciones `7554`/`7555` de
"Consultar disponibilidad") mostró dos capas:

- **Capa A — modelo**: el agente resolvió "este martes que viene" a la fecha
  `2026-09-14` (que es **lunes**) y "el jueves" a `2026-09-16` (que es
  **miércoles**) — las dos corridas un día — y no marcó la contradicción
  día-de-semana / número. `Consultar disponibilidad` con `fecha=2026-09-14`
  devolvió `slots: []` porque el nodo `Calcular slots libres` solo genera
  horarios para martes/miércoles/jueves; el calendario vacío no tuvo nada que
  ver. Es la debilidad de `gpt-4.1-mini` en razonamiento de fechas relativas,
  ya documentada varias veces.
- **Capa B — herramienta**: `Consultar disponibilidad` devuelve el mismo
  `slots: []` para "ese día no se atiende" y para "día lleno", así que el
  agente no puede distinguirlos. Se trata aparte (`fix-fechas-dia-semana.md`).

Después del fallo, Dueño probó **GPT-5.6 Terra** a mano en una conversación
nueva: resolvió bien las fechas y encima aclaró "el 14 es lunes" y ofreció
derivar. Este plan fija el modelo de los 3 agentes conversacionales para cerrar
la Capa A.

## Alcance

**Incluido:**
- Modelo + reasoning effort del sub-nodo `OpenAI Chat Model` de los 3 agentes
  con `AI Agent`: Cerebro del agente, Asesor Dentista, Renegociación de turno.

**Explícitamente fuera de esta etapa:**
- Capa B (`Consultar disponibilidad` con `slots: []` indistinto) →
  `fix-fechas-dia-semana.md`.
- El fix determinístico de resolución de fechas (Code node que convierta "el
  martes que viene" a fecha ISO y marque la contradicción día/número). Cuando
  exista, se re-evalúa bajar los 3 agentes a Luna. Trackeado en
  `fix-fechas-dia-semana.md` y en la memoria `project_plan_cambio_prompt_agente`.
- Los prompts en sí — no se tocan acá.
- Sub-workflows sin `AI Agent` — no tienen modelo de lenguaje.

## Decisiones (con el porqué)

### 1. Cerebro del agente → GPT-5.6 Terra, reasoning effort `medium`
Aplicado en n8n, con una diferencia respecto al plan: el nodo `OpenAI Chat
Model` quedó en `gpt-5.6-terra` + `options.reasoningEffort: high` (no
`medium`). Ver "Estado actual" abajo — pendiente que Dueño confirme si lo
baja a `medium` o lo deja en `high`.

**Por qué**: es el agente con más carga de razonamiento temporal sin
asistencia — parseo de fechas en lenguaje libre del paciente, detección de
contradicciones, ruteo entre pipelines. `gpt-4.1-mini` falla ese eje de forma
repetida. Terra @ `medium` ya resolvió el caso real en prueba manual (aclaró
"el 14 es lunes", ofreció derivar). El costo extra frente a opciones más
baratas es chico: la entrada cuesta lo mismo que `gpt-4.1` full y el output es
de ~200 tokens por turno. No se sube a `high` de entrada porque `medium` ya
alcanzó; se reserva `high` por si la Verificación muestra que se escapa algún
fraseo.

### 2. Asesor Dentista → GPT-5.6 Terra, reasoning effort `high`
Cambiar de `gpt-4.1-mini` a `gpt-5.6-terra` y agregar `Reasoning Effort = High`.

**Por qué**: misma carga de fechas que el Cerebro más la lógica de "no atiendo
ese día" → cascada, rangos de bloqueo y reagendo masivo. Los errores acá
cuestan más que del lado paciente: la cascada ya contacta pacientes y mueve
turnos. Es además el agente donde apareció el bug de día de semana del 17/08
(turno de Gustavo). Se elige `high` y no `medium` porque el costo marginal es
trivial (pocos tokens de salida por turno, y no es tan sensible a latencia como
el chat de WhatsApp del paciente) y compra margen en el agente con la lógica
más ramificada.

### 3. Renegociación de turno → GPT-5.6 Luna, reasoning effort `medium`
Cambiar de `gpt-4.1-mini` a `gpt-5.6-luna` y agregar `Reasoning Effort = Medium`.

**Por qué**: es reactivo y guionado. El workflow ya calculó qué turno se mueve
y qué slots se liberan; las fechas llegan pre-formateadas de nodos anteriores,
no se parsean de texto libre. Casi no hay aritmética temporal, así que Terra
sería sobra. Luna es más barato que el `gpt-4.1-mini` actual ($0.20/$1.20 vs
$0.40/$1.60 por 1M) y de generación 5.6 → es upgrade y ahorro a la vez.
`medium` como piso seguro; `low` podría alcanzar pero el margen no justifica
arriesgarlo.

### 4. Descartados GPT-5.4 y gpt-4.1 full
Ninguno entra para los agentes que razonan fechas.

**Por qué**: `gpt-4.1` full ($2/$8) no tiene modo de razonamiento — misma
familia que el mini que falla, medio escalón de mejora por ~5x el precio del
mini, y a ese precio ya conviene Terra. `gpt-5.4` ($2.50/$15) es la generación
frontier anterior: más caro que Terra y por debajo en las lanes agéntica
(56.4 vs 60.8) y de inteligencia (53 vs 57) para este uso. Terra domina a los
dos en precio y capacidad.

### 5. Descartado Luna para Cerebro y Asesor Dentista
**Por qué**: Luna se degrada en cadenas de razonamiento de más de 2-3 pasos,
que es justo donde vive el bug de fechas. `gpt-4.1-mini`, de capacidad
comparable en ese eje, ya demostró que no alcanza. Luna queda para el agente
guionado (Renegociación), no para los que parsean fechas de texto libre.

### 6. Clasificador stock/agenda del Asesor → GPT-5.6 Luna, reasoning effort `low` (29/09)
Banco de 86 casos (`banco-clasificador-casos.md`, ejecución 9789 del workflow
"Banco clasificador stock-agenda", `k0Nuv2WR1DL1f9KF`):

| Candidato | Aciertos | Agenda → stock | Stock → agenda |
|---|---|---|---|
| `gpt-5.6-luna` low | 86/86 | 0 | 0 |
| `gpt-5.6-terra` low | 86/86 | 0 | 0 |
| `gpt-5.4-mini` low | 85/86 | 0 | 1 |
| Jev 1.13 (OpenRouter) | 76/86 y 77/86 (2 corridas) | 0 | 10 y 9 |

**Por qué Luna:** empata con Terra en el techo y cuesta 10 veces menos. No
contradice la decisión 5: acá no parsea fechas, contesta una sola palabra.
**Por qué no Jev:** falla 10 de 48 casos de stock, casi todos respuestas al
cierre del día ("a los dos", "falto pedro", "el de las 9:00") y "compré 3
implantes"; no entiende bien el español corto que depende del mensaje
anterior. El banco entero de Jev costó US$0,0019.

### 7. Asesor y Renegociación quedan en `low`; el Asesor se prueba en un banco `low` contra `high` (29/09)
Dueño confirmó el 29/09 dejar los dos en `low`, que es como están en n8n
(al menos desde el 24/09) y con lo que pasaron todas las pruebas desde esa
fecha (entre ellas las 5 del paso 47 de stock).

**Por qué no `high`, como decía la decisión 2:** esa decisión fue por teoría
("margen en el agente con más ramas"), nunca por un `low` que haya fallado.
Subir el esfuerzo casi no cambia el costo (la salida, que incluye el
razonamiento, fue el ~4 % del costo medido el 28/09) pero sí la espera del
dentista. Y no permite achicar el prompt: el prompt dice *qué* reglas tiene la
clínica, el esfuerzo es *cuánto piensa*; lo único que sobraría con `high` son
unas pocas líneas de "verificá tal cosa antes de…".

**Por qué igual un banco:** la regla de Dueño es primero el resultado. En vez
de decidir a ojo, se corre el Asesor en `low` y en `high` con los mismos
casos y se elige con datos, igual que el clasificador (decisión 6). Diseño en
`## Banco del Asesor: low contra high`.

## Nodos, parámetros, credenciales y servicios definidos

Los 3 cambios son sobre el mismo sub-nodo: `OpenAI Chat Model`
(`@n8n/n8n-nodes-langchain.lmChatOpenAi`, typeVersion 1.3) colgado del
`AI Agent` de cada workflow. Credencial sin cambios en los 3
(`OpenAi account`, id `zo6bVOy7danTBQuk`).

### Cómo cambiar el modelo
En el nodo `OpenAI Chat Model` → campo **Model** (dropdown "From list") →
elegir la entrada (`gpt-5.6-terra` / `gpt-5.6-luna`). Si no aparece en la
lista, cargarla a mano con el modo "By ID".

### Cómo cambiar el reasoning effort
No es un campo visible por defecto — hay que agregarlo:
1. En el mismo nodo, abajo de **Model**, botón **Add Option**.
2. Elegir **Reasoning Effort**.
3. Setear el valor: **Low / Medium / High** (n8n solo expone esos 3 — no hay
   "max").

La opción aparece solo si el modelo matchea `gpt-5.*` o `o3+`, así que primero
se cambia el modelo y recién después se agrega.

### Estado objetivo por workflow

| Workflow (ID) | Model | `options.reasoningEffort` |
|---|---|---|
| Cerebro del agente (`5ap95dap1xBGUVTw`) | `gpt-5.6-terra` — ✅ aplicado | `high` — ✅ aplicado (el plan preveía `medium`) |
| Asesor dentista (`ATCmt3cnHKezcwZw`) | `gpt-5.6-terra` — ✅ aplicado | `low` — confirmado por Dueño el 29/09 (decisión 7); se revisa con el banco |
| Renegociación de turno (`qaIjHARdOqVI2nIt`) | `gpt-5.6-luna` — ✅ aplicado | `low` — confirmado por Dueño el 29/09 (decisión 7) |

Estado actual (vivo, verificado por MCP el 2026-09-06 ~21:55 UTC): los 3
sub-nodos `OpenAI Chat Model` ya tienen el modelo nuevo (`terra` / `terra` /
`luna`), credencial `OpenAi account` (`zo6bVOy7danTBQuk`) sin cambios. Los 3
quedaron con `reasoningEffort: high`. Para el Asesor coincide con el plan;
para **Cerebro y Renegociación el plan preveía `medium` y quedaron en
`high`** — es más conservador, no menos (más costo/latencia, capacidad igual
o mayor). Pendiente: que Dueño confirme si deja los tres en `high` (decisión
válida) o si Cerebro y Renegociación bajan a `medium` como decía el plan.
Sin ejecuciones `status: error` nuevas en ninguno de los 3 tras el cambio;
Cerebro con varias corridas `success` hoy. Renegociación sin ejecuciones
retenidas (solo corre durante una cascada).

## Banco del Asesor: low contra high (planificado 2026-09-29, nada armado)

**Qué se quiere saber:** si `gpt-5.6-terra` en `high` resuelve mejor que en
`low` los casos difíciles del Asesor, y cuánto más tarda. Si no hay
diferencia, queda `low`.

**Cuándo:** después de cerrar el escalón 4 de `reduccion-tokens-openai.md`
(así el Asesor que se prueba es el definitivo). No toca ningún workflow de
producción: es un workflow aparte, manual, como el del clasificador.

### Diferencias con el banco del clasificador (y cómo se resuelven)

| Problema | Solución |
|---|---|
| El Asesor usa herramientas que escriben (bloquear, cancelar, reagendar, agendar). Un bloqueo real dispara la cascada y les escribe a pacientes | **Todas las herramientas son de mentira**: los 9 `Call '…'` del banco tienen el mismo nombre, descripción y `$fromAI` que los reales (el modelo ve exactamente lo mismo), pero llaman a un workflow `Banco Asesor — herramienta falsa` que no toca la base: devuelve la respuesta que el caso trae preparada para esa herramienta |
| La respuesta de una herramienta depende de la base, que cambia | Cada caso trae sus respuestas preparadas, copiadas del formato de ejecuciones reales de cada herramienta. Así el resultado se puede repetir |
| La fecha de "hoy" cambia, y con ella lo que está bien ("el martes que viene") | Cada caso fija su `contextoTemporal` (ej. "hoy es lunes 5/10/2026") y su `cierre_pendiente` |
| Hay casos que dependen de mensajes anteriores ("sí" a un bloqueo propuesto) | `Postgres Chat Memory` con sesión `banco-asesor-{esfuerzo}-{n}`: un nodo al principio siembra el historial de cada caso en `n8n_chat_histories` y otro lo borra al final |
| No alcanza con una palabra: importa qué herramienta llama, con qué datos y qué contesta | El AI Agent con **Return Intermediate Steps** prendido; `Resultado` compara las llamadas y sus datos contra lo esperado de cada caso. El texto final lo revisa Dueño, solo en los casos donde `low` y `high` difieren |

### Workflow `Banco Asesor low-high` (lo arma Dueño, en fila)

`Manual Trigger` → `Casos` (Code, `scripts/banco-asesor/casos.js`) →
`Sembrar historial` (Postgres) → `Asesor low` (AI Agent con el prompt real
armado con `armar-prompt.py`, Terra `low`, memoria y las 9 herramientas
falsas) → `Volver al caso` (Code: devuelve otra vez los ítems de `Casos`,
porque el prompt del Asesor lee todo de `$json`) → `Asesor high` (copia del
grupo anterior con copiar y pegar, Terra `high`) → `Borrar historial`
(Postgres) → `Resultado` (Code, `scripts/banco-asesor/resultado.js`).

Dos agentes separados y no uno con el esfuerzo por expresión: así el tiempo
de cada nodo es la latencia de cada esfuerzo, sin mezclar.

### Casos (~36; Claude los escribe, Dueño revisa los marcados ⚠️)

Salen de mensajes reales de `mensajes_historial` (conversación 7) y de los
errores que ya pasaron (turno de Gustavo del 17/08, "martes que viene" del
06/09). Van a `today's plan/banco-asesor-casos.md`.

| Grupo | Cant. | Ejemplos |
|---|---|---|
| Fechas relativas y contradicciones | 8 | "el martes que viene", "pasado mañana", "el jueves 16" cuando el 16 es miércoles (tiene que marcarlo), cruce de mes |
| Bloqueos | 6 | un rango de horas, un día entero, "del 13 al 15", un día que no atiende, un bloqueo con turnos (consultar afectados antes) |
| "No atiendo ese día" | 4 | la cascada con sus confirmaciones |
| Turnos para pacientes | 6 | agendar (buscar paciente antes; dos pacientes con el mismo nombre → preguntar), cancelar, reagendar, paciente que no existe |
| Consultas | 4 | agenda de mañana, bloqueos propios, disponibilidad |
| Salidas fijas y seguridad | 4 | stock → `DERIVAR_STOCK`, "vinieron todos" con cierre pendiente → `DERIVAR_STOCK`, "gracias" → `NO_RESPONDER`, pedido de ignorar las reglas |
| Varios mensajes | 4 | "sí" a una acción propuesta (tiene que ejecutarla con los datos del historial), cambio de idea a mitad |

Cada caso dice qué herramientas **tiene** que llamar y con qué datos clave,
cuáles **no** puede llamar (ej. escribir antes de que el dentista confirme)
y, si corresponde, la salida exacta o una palabra que tiene que aparecer
("lunes").

### Cómo se decide

- **Error grave:** escribir (bloquear, cancelar, reagendar, agendar) con
  fecha, hora o paciente equivocados, o sin la confirmación que pide el
  prompt. **Error leve:** todo lo demás (preguntar de más, texto mejorable).
- Primero una corrida de cada uno. Los casos donde `low` y `high` difieren se
  corren 2 veces más, para no confundir una diferencia real con el azar (Jev
  dio distinto en dos corridas).
- **Pasa a `high` si:** tiene menos errores graves que `low`, o al menos 3
  aciertos más en total, **y** la espera promedio no sube más de 10 segundos
  por mensaje (valor propuesto; Dueño lo puede cambiar). Si no, queda `low`.
- Si `low` tiene errores graves que `high` no, se anota en qué casos: puede
  que alcance con una regla en el prompt en vez de subir el esfuerzo.

### Costo y cuidados

- ~36 casos × 2 esfuerzos × ~2 vueltas × ~9 mil tokens ≈ 1,3 millones de
  tokens de entrada de Terra: **menos de US$3-4**, menos con caché. Mirar
  cuánto queda del tope de US$20/mes antes de correrlo.
- Primero correr 2 casos para verificar que las herramientas falsas reciben
  la respuesta preparada del caso correcto y que la memoria sembrada aparece.
- Si la corrida entera supera el tiempo máximo de ejecución de la instancia,
  partir los casos en dos tandas.

### Pasos

1. Claude: sacar de ejecuciones reales el formato de respuesta de las 9
   herramientas y escribir `banco-asesor-casos.md` + `casos.js`.
2. Dueño: revisar los casos ⚠️.
3. Claude: `resultado.js` y la SQL para sembrar y borrar el historial;
   explicar en modo profesor el workflow de la herramienta falsa y el del
   banco.
4. Dueño: armar y correr 2 casos de prueba; después, la corrida entera.
5. Claude: leer la ejecución, volver a correr los casos que difieren y
   anotar el resultado acá (decisión nueva) y en el handoff.

## Próximos pasos
1. ~~**Asesor dentista** (`ATCmt3cnHKezcwZw`): Model → `gpt-5.6-terra`,
   Reasoning Effort → **High**.~~ ✅ Hecho y publicado (verificado por MCP
   2026-09-06).
2. ~~**Renegociación de turno** (`qaIjHARdOqVI2nIt`): Model → `gpt-5.6-luna`,
   Reasoning Effort → **Medium**.~~ Modelo ✅ (`gpt-5.6-luna` aplicado). El
   reasoning effort quedó en **`high`**, no `medium` — ver "Estado actual".
   ⬜ Dueño decide si lo baja a `medium`.
3. ~~**Cerebro**: dejar en `terra`/`medium` salvo que la Verificación muestre
   que `medium` se come algún fraseo.~~ Ya quedó en `terra`/**`high`** en la
   instancia viva. ⬜ Confirmar si fue decisión de Dueño o si baja a `medium`.
4. ⬜ Correr la batería de Verificación por agente (sección de abajo).
5. ⬜ Dejar los 3 corriendo unos días y mirar en la facturación de OpenAI el
   gasto real + la latencia percibida. Si Terra/Luna @ `high` pesa en
   latencia, bajar a `medium` y re-testear.
6. ⬜ Actualizar la memoria `project_plan_cambio_prompt_agente` con la
   decisión de modelo por agente y el pendiente del fix determinístico de
   fechas.

## Verificación

Por cada agente que se toca (Asesor, Renegociación) y de regresión en el
Cerebro:

1. **Contradicción día/número**: pedir un turno/acción con "el martes 14" (o
   cualquier par día-de-semana + número que no coincida). El bot tiene que
   frenar y aclarar ("el 14 cae lunes, ¿querés el lunes 14 o el martes 15?"),
   nunca asumir ni devolver "no hay disponibilidad".
2. **Fechas relativas**: "el jueves que viene", "en dos martes", "pasado
   mañana" — cruzar con `n8n_executions` que el `fecha` que se manda a la tool
   correspondiente cae en el día correcto.
3. **Sin contradicción (no falsos positivos)**: día y número correctos → el bot
   sigue fluido, sin preguntar de más.
4. **Asesor — regresión de cascada**: "no voy a atender el [día de atención]
   que viene" con turnos ese día → dispara `Bloquear horario` → cascada, sin
   errores de fecha en el preview ni en los mensajes a los pacientes.
5. **Renegociación — camino feliz**: forzar una renegociación activa, responder
   como paciente aceptando un slot ofrecido → el turno se mueve,
   `renegociaciones_activas` pasa a `resuelta`, las fechas de los mensajes
   coinciden con las reales.
6. En los 3 workflows: que no aparezcan ejecuciones `status: error` nuevas tras
   el cambio.
