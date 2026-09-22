# Ruteo de preguntas de información general (Cerebro)

## Contexto

Dueño le preguntó al bot "qué horario tenés determinado día" y el agente
respondió que primero necesita saber el tratamiento/turno. La idea del bot no
es solo hacer de secretaria para turnos: también tiene que poder contestar las
preguntas normales de un cliente nuevo — horario de atención de un día,
ubicación, qué dentistas hay, qué tratamientos ofrecen, cuánto dura un
tratamiento — y recién después pasar a "qué turno saco".

El prompt del Cerebro (v28) ya tiene el **pipeline 6 "Info general sin
herramienta"** que cubre esa categoría. El problema no es de capacidad, es de
**ruteo**: "qué horario / qué turnos tenés el jueves" matchea con "mostrame
horarios libres para sacar turno" (pipeline 2, que exige tratamiento → dentista
→ fecha antes de responder), y no hay ninguna regla que mande la consulta de
información general al pipeline 6 primero.

## Alcance

**Incluido:**
- Subsección nueva "### 0. Ruteo" al inicio de "Pipelines de acción": una
  pregunta de información general va directo al pipeline 6 aunque nombre un día
  puntual; solo se entra al pipeline 2 cuando el paciente pide explícitamente
  sacar/reservar/cambiar un turno o da una hora concreta para reservar.
- Pipeline 6 ampliado: paso nuevo para el horario de atención por día ("qué
  horario los jueves"), y paso nuevo "qué dentistas hay" con guarda de no
  inventar especialidades.
- Un ejemplo nuevo en "Ejemplos de estilo" con el caso exacto que falló.
- Línea del "### 0" agregada al Índice.
- Solo el prompt del **Cerebro** (`5ap95dap1xBGUVTw`). Sin cambios de nodos ni
  de otros workflows.

**Explícitamente fuera de esta etapa:**
- Bio / especialidad real por dentista ("a qué se dedica cada uno"). Ese dato
  nunca llegó (ver `today's plan/llenar-datos-consultorio.md`, sección "Datos
  de dentistas"). Decisión de Dueño: se deja para después. Mientras tanto el
  prompt nombra a los 4 dentistas y, si preguntan por la especialidad de uno,
  responde genérico (odontología general; conducto solo Dentista C y
  Dentista D) sin inventar nada.
- Horario real por dentista. Hoy los 4 comparten el horario de Dentista A
  (martes/miércoles/jueves 8:30–19:30) como aproximación de prueba — "qué
  horario tiene Dentista A los jueves" y "qué horario tiene Dentista C los
  jueves" devuelven lo mismo. Migrar esto a Supabase es otro pendiente
  (`futuras mejoras/horario-de-atencion-configurable.md`).
- El flujo del Asesor Dentista: es dentist-facing, no aplica ("un dentista no
  pregunta quiénes son los dentistas").

## Decisiones (con el porqué)

### 1. Regla de ruteo explícita arriba, no un parche mínimo en pipeline 2

Se agrega una subsección "### 0. Ruteo" al inicio de "Pipelines de acción" que
separa "pregunta de información general" de "pedido de turno" antes de entrar a
cualquier pipeline, en vez de solo agregar una línea defensiva dentro del
pipeline 2.

**Por qué**: el síntoma que reportó Dueño (horario) es un caso de una familia
más amplia — ubicación, tratamientos, duración, dentistas pueden fallar por el
mismo motivo si el mensaje "suena a" agendar. Una regla de ruteo cubre toda la
familia de una; un parche solo en pipeline 2 tapa el caso puntual y deja los
demás expuestos. Dueño eligió esta opción sabiendo que cuesta ~+240 tokens
sobre v28 (la otra opción, ~+40 tokens, cubría solo "horario + día").

### 2. "Horario / hora / turnos" + un día NO es por sí solo un pedido de turno

El ruteo trata esa combinación como consulta del horario de atención (pipeline
6) salvo que el paciente además pida sacar, reservar o cambiar un turno, o dé
una hora concreta para reservar.

**Por qué**: es la forma natural en que un cliente nuevo pregunta el horario
("¿qué horario tenés los jueves?"). Forzarlo a declarar tratamiento y dentista
antes de saber siquiera si la clínica abre ese día invierte el orden real de
una conversación y es justo lo que molestó a Dueño. El pipeline 2 sigue
disparándose apenas el pedido de turno es explícito, incluido el caso de "te
pregunté el horario y ahora sí quiero sacar turno".

### 3. Pipeline 6 responde el horario por día, no solo el rango completo

Paso nuevo: ante "qué horario tenés los jueves" / "atienden los martes",
contestar el horario de ese día (martes/miércoles/jueves 8:30–19:30; el resto
no se atiende), sin llamar ninguna herramienta.

**Por qué**: es la respuesta que Dueño espera ver primero. El dato ya está en
"Datos de la clínica"; solo faltaba decirle al modelo que un día puntual en la
pregunta no cambia que esto es información fija, no una consulta de
disponibilidad.

### 4. "Qué dentistas hay" se responde con los nombres; nada de especialidades inventadas

Paso nuevo en pipeline 6: nombrar a Dentista A, Dentista B, Dentista C y Dentista D.
Guarda explícita de no inventar especialidad ni biografía de cada uno; si
preguntan a qué se dedica uno en particular, respuesta genérica (odontología
general; conducto solo Dentista C y Dentista D).

**Por qué**: "quiénes son los dentistas" se puede contestar hoy (los nombres
ya están cargados). "A qué se dedica cada uno" no — ese dato no existe en el
proyecto, y el prompt entero está construido alrededor de no inventar datos.
Dueño confirmó dejar la parte de especialidades para más adelante; la guarda
evita que el modelo la rellene solo mientras tanto.

## Próximos pasos

1. **Dueño pega el System Message v29** completo en el nodo `AI Agent` de
   "Cerebro del agente" (`5ap95dap1xBGUVTw`) — Testing primero. Esta pegada
   arrastra también v27 (bloque variable al final para el prompt caching) y
   v28 (recorte de contenido, palanca 4), que todavía no estaban en n8n, más
   las palancas 1-3 del plan de optimización de tokens si se pegan en la misma
   tanda.
2. **Dueño corre las pruebas** de la sección Verificación en Testing y cruza
   con `n8n_executions` sobre `5ap95dap1xBGUVTw`.
3. Con el retest OK: nota de nodo del `AI Agent` del Cerebro (si se documenta),
   actualizar `index/index-Cerebro del agente.md` si corresponde, y archivar
   este plan en `Archivo/cerebro del agente/planes/`.

## Verificación

- "qué horario tenés los jueves" (cliente nuevo, sin decir tratamiento) → el
  bot contesta "los jueves atendemos de {{HORARIO}}" y ofrece buscar un turno,
  **sin** pedir tratamiento/dentista como requisito para responder.
- "atienden los lunes?" / "atienden los sábados?" → dice que esos días no se
  atiende (martes/miércoles/jueves), sin llamar a "Consultar disponibilidad".
- "dónde están" / "qué dirección tienen" → "{{DIRECCION}}", directo.
- "qué tratamientos hacen" → lista solo los nombres, en texto corrido, sin
  duraciones.
- "cuánto dura un blanqueamiento" → "30 minutos" (duración puntual sí se dice).
- "quiénes son los dentistas" → nombra a los 4. "¿en qué se especializa
  Dentista A?" → respuesta genérica (odontología general; conducto lo hacen María
  Emilia y Dentista D), sin inventar una especialidad.
- Regresión — pedido de turno real: "quiero sacar un turno para una limpieza"
  → entra al pipeline 2 normal (pide dentista, después fecha, llama a
  "Consultar disponibilidad").
- Regresión — horario y después turno: "qué horario tenés el jueves" →
  responde el horario; "dale, quiero sacar un turno" → recién ahí entra al
  pipeline 2.
- Cruce con `n8n_executions`: en los casos de información general no debe
  aparecer ninguna ejecución de "Consultar disponibilidad" en esa ventana.
