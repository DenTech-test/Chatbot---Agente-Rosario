# Nodo 09: AI Agent

- **ID en n8n**: `0eb4e322-603a-4275-beb5-0263365af523`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: AI Agent (`@n8n/n8n-nodes-langchain.agent`, v3.1)
- **Nombre visible**: AI Agent
- **Grupo funcional**: Generación de la respuesta del bot
- **Estado**: Productivo. 6 tools conectadas (4 desde el 2026-07-26: Consultar disponibilidad, Agendar turno, Consultar mis turnos, Cancelar turno; 2 desde el 2026-08-10: Reagendar turno, Derivar a dentista) y memoria nativa (`Postgres Chat Memory`) agregada el 2026-07-27, con dos bugs de `sessionKey` corregidos el 2026-08-10 — ver "Notas / gotchas" y "Configuración de IA". El mismo día 2026-08-10 (segunda ronda), corregido un bug de expresiones rotas en el `systemMessage` (`nombre`/`contextoTemporal` resolvían vacíos) y refinado el tono (ver "Historial de cambios").

- **Descripción**:
  Es el "cerebro" propiamente dicho: recibe el mensaje del usuario, el rol, el historial y el contexto temporal, y genera la respuesta en texto que después se sanitiza y se divide en mensajes cortos para WhatsApp.

- **Rol en el sistema**:
  Es el único nodo que decide qué le contesta el bot al cliente o dentista. Todo lo anterior en el flujo existe para armarle el contexto; todo lo posterior existe para formatear y entregar su respuesta.

- **Credenciales**: N/A directamente (usa la credencial del `OpenAI Chat Model` conectado).

- **Entradas**:
  - Input real del `main` (output de `Edit Fields`): **solo** `{ conversationId, accountId }` — confirmado con datos de ejecución real (`2769`, 2026-08-10), no con la config estática. El `Set` de `Edit Fields` NO está en modo "keep all fields" pese a lo que decía una versión anterior de esta nota — sus `assignments` solo declaran esos dos campos, y el resto de lo que arma `Preparar entrada` (`nombre`, `contextoTemporal`, `chatInput`, `historial` inexistente, etc.) se pierde ahí. Esto rompía en producción cualquier expresión del `systemMessage` que usara `{{ $json.campo }}` a secas — ver bug corregido 2026-08-10 en "Historial de cambios" e "Notas / gotchas".
  - Por eso el `text` y el `systemMessage` usan referencia explícita `$('Preparar entrada').item.json.campo` para `chatInput`/`nombre`/`contextoTemporal` — esa forma sí bypassea `Edit Fields` y trae el dato real, sin importar qué pase en el medio.
  - Viene de: `Edit Fields` (nodo `Set`, agregado 2026-08-10 entre `If: ¿es dentista?` y `AI Agent` — reasigna `conversationId`/`accountId` como `number` tomándolos de `$('Preparar entrada')`, descarta el resto del objeto) + `OpenAI Chat Model` (modelo, vía `ai_languageModel`) + `Postgres Chat Memory` (historial de chat real, vía `ai_memory`, agregado 2026-07-27) + 6 tools (`ai_tool`: 4 originales + `Call 'Reagendar turno'` y `Call 'Derivar a dentista'`, agregadas después — ver "Configuración de IA").

- **Parámetros técnicos**:
  - `promptType`: `define` (prompt manual, no autodetectado).
  - `text`: `{{ $('Preparar entrada').item.json.chatInput }}` (mensaje del usuario, referencia explícita al nodo — no `$json` a secas, ver "Entradas").
  - `options.systemMessage`: ver bloque completo abajo (desactualizado respecto a la versión v7 real, que vive en `prompt de agentes/cerebro/prompt-cerebro.md` — ver nota debajo).

- **Expresiones clave** (versión real 2026-08-10, tras el fix de esta sesión):
  - `{{ $('Preparar entrada').item.json.chatInput }}` → mensaje actual del usuario (campo `text` del agente).
  - Dentro del `systemMessage`: `{{ $('Preparar entrada').item.json.nombre }}`, `{{ $('Preparar entrada').item.json.contextoTemporal }}` → referencia explícita, corregida hoy (antes `{{ $json.campo }}`, resolvía vacío — ver "Notas / gotchas"). Ya no se referencia `rol` (el prompt v7 ya no atiende dentistas, se enrutan antes) ni `historial`/`chatInput` duplicado dentro del `systemMessage` (líneas muertas, sacadas hoy — el historial real lo inyecta `Postgres Chat Memory` automáticamente, y el mensaje actual ya llega por el campo `text`).

- **Comportamiento**:
  Genera una respuesta en texto siguiendo el `systemMessage` (tono, reglas de negocio, ejemplos). No tiene lógica condicional propia en n8n — toda la "lógica" vive en el prompt.

- **Salidas**:
  - `output`: texto de respuesta generado por el modelo (markdown crudo, sin sanitizar).
  - Va a: `Sanitizar formato` (camino principal, hacia la respuesta) y `Guardar respuesta del agente` (rama en paralelo, logging).

- **Conexiones**:
  - Nodo(s) anterior(es): `Edit Fields` (main, desde 2026-08-10 — antes `Guardar mensaje del usuario` directo), `OpenAI Chat Model` (ai_languageModel).
  - Nodo(s) siguiente(s): `Sanitizar formato` y `Guardar respuesta del agente` (las dos ramas salen del mismo output `main`, no es un Switch/IF).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Los datos de la clínica (nombre, dirección, horarios, teléfono, tratamientos, dentistas) están hardcodeados en el prompt como "genéricos por ahora" — pendiente de reemplazar por los reales de Dentech/Clínica Rosaio.
  - Hay un placeholder explícito en el prompt pidiendo a Dueño frases/expresiones reales de Dentista B y Dentista A para afinar el tono.
  - El prompt completo también vive en `prompt de agentes/cerebro/prompt-cerebro.md` — si se edita acá, conviene mantener ese archivo sincronizado (o viceversa, verificar cuál es la fuente de verdad antes de tocar cualquiera de los dos).
  - **Bug de memoria (sesión de pruebas 2026-07-27):** antes de agregar `Postgres Chat Memory`, el agente repetía preguntas ya respondidas por el paciente (ej. volvía a preguntar el dentista elegido) y no llamaba a ninguna tool, con la sugerencia de n8n "None of your tools were used in this run". Causa raíz en dos capas: (1) el historial armado a mano en `Preparar entrada`/`mensajes_historial` llegaba truncado por un bug de `Query Replacement` en Postgres (ver `06-guardar-mensaje-del-usuario.md`); (2) aun con el historial completo, pasarlo como texto plano dentro del `systemMessage` (en vez de como turnos de chat reales) resultó poco confiable para que el modelo retuviera contexto entre mensajes — especialmente con `gpt-4o-mini`. Fix: se agregó el nodo `Postgres Chat Memory` (LangChain, `ai_memory`) con `Session ID` = `conversation_id` y `Context Window Length` = 10, y se sacó la línea `Historial de la conversación: {{ $json.historial }}` del `systemMessage` para no duplicar el contexto entre la memoria nativa y el texto viejo.
  - **Bug de parámetros de tools (mismo día, después de agregar la memoria):** con la memoria funcionando, el agente ya llamaba a las tools correctamente, pero `Call 'Consultar disponibilidad'` y `Call 'Agendar turno'` fallaban (`there is no parameter $2` en el sub-workflow) porque sus campos `dentista_id`/`tratamiento_id`/`fecha` (y en Agendar turno también `hora_inicio`, que directamente no estaba mapeado) habían quedado en modo "Define below" vacío (`=`) en vez de "Let the model decide" (`$fromAI(...)`) — el LLM decidía el valor pero nunca viajaba al sub-workflow. Corregido pasando esos campos a `$fromAI(...)`.
  - **Pendiente de confirmar**: falta terminar la ronda de pruebas end-to-end (dentista → tratamiento → disponibilidad → agendar) con los tres fixes ya aplicados juntos — ver `today's plan/latest.md` para el estado exacto.
  - **Bug del `sessionKey` vacío al llamar una tool que dispara sub-workflow (2026-08-10):** con `Postgres Chat Memory` usando `sessionKey = {{ $('Llamada de recepción').item.json.conversation_id.toString() }}` (referencia cruzada por nombre de nodo), el AI Agent fallaba con `NodeOperationError: Key parameter is empty` — pero **solo** cuando el mensaje disparaba la tool `Call 'Derivar a dentista'` (regla 4 del prompt, pregunta médica no contemplada). Con cualquier otro mensaje que no llamara a esa tool, la misma expresión funcionaba bien. Diagnóstico: al invocar una tool que ejecuta un sub-workflow (`toolWorkflow`), el AI Agent V3 vuelve a re-preparar sus sub-nodos (memoria, tools) para continuar el loop de ReAct, y en ese segundo pase la referencia `$('Llamada de recepción')` ya no se resuelve — el contexto de ejecución "se corre" hacia el workflow hijo y n8n la devuelve vacía en silencio (sin tirar error de expresión), en vez de tirar el error recién en el nodo de memoria al validar que el `sessionKey` no puede estar vacío. Es la misma familia de bug que el de "Cannot create property 'additional_kwargs' on number '7'" (ver entrada de más abajo), no una fila corrupta de la tabla — las referencias `$('Nombre del nodo')` dentro de sub-nodos del AI Agent (memoria, tools) no son confiables una vez que hay llamadas a herramientas de por medio, en especial sub-workflows. **Fix**: se agregó el nodo `Edit Fields` (Set, `n8n-nodes-base.set`, typeVersion 3.4, id `fa627d2d-4ea9-47d3-b8c6-f19f67ee0be8`) entre `If: ¿es dentista?` (rama falsa) y `AI Agent`, que reasigna `conversationId`/`accountId` (tipo `number`) desde `$('Preparar entrada')` — esa referencia cruzada es segura porque ocurre en el flujo principal, no dentro de un sub-nodo. El `sessionKey` de `Postgres Chat Memory` pasó a `={{ $json.conversationId.toString() }}` (referencia al ítem actual, no a otro nodo) — ver "Memoria / contexto" abajo. Confirmado funcionando en producción por Dueño tras el fix.
    - **Riesgo residual conocido, sin corregir todavía**: `Call 'Derivar a dentista'` (tool que dispara el bug) sigue mapeando su propio input (`account_id`, `conversation_id`) con `$('Llamada de recepción').item.json...` — la misma clase de referencia frágil, aunque hasta ahora no falló porque su resolución ocurre en el primer pase (antes de que se dispare el bug). Si en el futuro se encadenan dos tools que ejecutan sub-workflow en el mismo turno, conviene migrar también este mapeo a `$json.conversation_id` / `$json.account_id` (ya disponibles en el ítem gracias a `Edit Fields`) para blindarlo del mismo modo.
  - **Bug "Cannot create property 'additional_kwargs' on number '7'" (2026-08-10, previo al de arriba):** con `sessionKey` resolviendo a un `number` puro (`conversation_id = 7`, sin `.toString()`), el guardado del turno en `Postgres Chat Memory` fallaba al construir el mensaje de LangChain (`BufferWindowMemory.saveContext` intenta setear `additional_kwargs` sobre lo que recibe como "fields", y si es un número puro en vez de string/objeto, tira ese error). Confirmado que no era una fila corrupta de `n8n_chat_histories` (tabla revisada por SQL, sin filas con `message` no-objeto). Fix intermedio (superado por el bug de arriba, que apareció después): se agregó `.toString()` a la expresión del `sessionKey`.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
  - 2026-07-25: Se agregó la rama en paralelo hacia `Guardar respuesta del agente` (nodo nuevo, guarda la respuesta del bot en `mensajes_historial` con `rol = 'assistant'` — antes solo se guardaban los mensajes del usuario). Cambió también el nodo anterior en la entrada `main` (ahora `Guardar mensaje del usuario`, antes `Preparar entrada` directo — ver `06-guardar-mensaje-del-usuario.md`).
  - 2026-07-26: Conectadas 4 tools (`Call 'Consultar disponibilidad'`, `Call 'Agendar turno'`, `Call 'Consultar mis turnos'`, `Call 'Cancelar turno'`) al puerto `ai_tool`. `systemMessage` actualizado: sacada la restricción de "no puedo agendar/cancelar/ver disponibilidad", agregadas las tablas de dentistas/tratamientos y las reglas de cuándo llamar cada tool.
  - 2026-07-27: Agregado `Postgres Chat Memory` (`ai_memory`) y sacada la línea de `historial` del `systemMessage`; cambiado el modelo a `gpt-4.1-mini` (ver `08-openai-chat-model.md`); corregidos los parámetros de `Call 'Consultar disponibilidad'` y `Call 'Agendar turno'` (modo `$fromAI` en vez de vacíos, y agregado `hora_inicio`/`fecha` al mapeo de `Agendar turno`). Detalle completo en "Notas / gotchas" y en `today's plan/latest.md`.
  - 2026-08-10: Conectadas 2 tools más (`Call 'Reagendar turno'`, `Call 'Derivar a dentista'`) y la rama `Call 'Asesor dentista'` (enrutamiento por `rol = dentista` vía `If: ¿es dentista?`, no pasa por este nodo). Corregidos dos bugs encadenados del `sessionKey` de `Postgres Chat Memory`: primero `.toString()` agregado (número puro rompía el guardado del turno — "Cannot create property 'additional_kwargs' on number '7'"), después migrado de `$('Llamada de recepción').item.json...` a `$json.conversationId.toString()` + nodo nuevo `Edit Fields` antes del AI Agent (la referencia cruzada por nombre de nodo se rompía al llamar una tool que dispara sub-workflow — "Key parameter is empty"). Confirmado funcionando en producción. Detalle completo en "Notas / gotchas".
  - 2026-08-10 (segunda ronda, prompt v7): tono ajustado — ejemplo "te tiro" → "te paso" en la sección TONO + regla explícita contra verbos de colegueo (vocabulario, no solo ortografía). Encontrado y corregido un bug real: `{{ $json.nombre }}` y `{{ $json.contextoTemporal }}` en el `systemMessage` resolvían vacíos en producción porque `Edit Fields` (el nodo justo antes del `AI Agent`) solo pasa `conversationId`/`accountId` — corregido a referencia explícita `$('Preparar entrada').item.json.campo`, mismo patrón que ya usaba el campo `text`. Sin `contextoTemporal`, todo el bloque "RESOLUCIÓN DE FECHAS AMBIGUAS" del prompt no tenía fecha real de la cual partir — probable causa de bugs de fecha de sesiones anteriores. Sacadas del `systemMessage` las líneas muertas "Historial de la conversación" y "Mensaje actual" (redundantes/vacías, ver "Memoria / contexto"). Reglas de ortografía repartidas entre prompt y `Sanitizar formato`: lo mecánico sin riesgo de cambiar significado (`¿`/`¡`, `qué`/`cómo`/`acá`) se movió a código; lo que sí puede cambiar significado (`más/mas`, `sí/si`, `tú/tu`, `él/el`, `cuándo/cuando`) se quedó en el prompt. Corregida además una contradicción real que tenía el prompt ("mas" aparecía en la lista de palabras a relajar y también en la de protegidas). Detalle completo en `Archivo/cerebro del agente/planes/2026-08-10-2.md`.

---

## Configuración de IA

*Actualizado 2026-07-27 — versión anterior de este bloque (sin tools, `gpt-4o-mini`, historial en texto plano) en el historial de git/versiones de este archivo si hace falta comparar.*

- **Modelo**: `gpt-4.1-mini` (vía nodo `OpenAI Chat Model`; cambiado desde `gpt-4o-mini` el 2026-07-27, ver `08-openai-chat-model.md`).
- **Temperature / parámetros de generación**: no configurados explícitamente (`options: {}` en el Chat Model) — usa los defaults de n8n/OpenAI.
- **System prompt** (ya sin la línea de `historial` — ver "Memoria / contexto" abajo):
  ```
  Atendés WhatsApp de Dentech, una clínica dental en {{CIUDAD}}, Argentina.

  Datos de la clínica (genéricos por ahora, reemplazar por los reales):
  - Nombre: Dentech
  - Dirección: {{DIRECCION_PRUEBA_VIEJA}}
  - Horarios: Lunes a viernes de 9 a 19, sábados de 9 a 13
  - Teléfono: 341 000-0000
  - Tratamientos: por ahora solo hay uno cargado de prueba (`Consulta de
    prueba`), todavía no están los tratamientos reales de la clínica.
  - Dentistas: Dentista A, Dentista B, Dentista3, Dentista4 (los dos últimos son
    nombres placeholder, todavía no cargados con nombre real).

  Tabla de dentistas → `dentista_id` (usar el número exacto al llamar a las
  herramientas, nunca inventarlo ni adivinarlo por el nombre):
  | Nombre | `dentista_id` |
  |---|---|
  | Dentista A | 9 |
  | Dentista B | 10 |
  | Dentista3 | 11 |
  | Dentista4 | 12 |

  Tabla de tratamientos → `tratamiento_id`:
  | Nombre | `tratamiento_id` | Duración |
  |---|---|---|
  | Consulta de prueba | 1 | 30 min |

  Si el paciente no dice con quién prefiere atenderse, preguntáselo ofreciendo
  los 4 nombres de la tabla de arriba (una sola pregunta, sin listar los
  `dentista_id`, esos son internos). Si no dice qué tratamiento quiere y hay
  más de una opción cargada, preguntale primero — mientras solo haya un
  tratamiento de prueba no hace falta preguntar, se asume ese.

  Quién te escribe: {{ $json.rol }} — puede ser `cliente` (paciente) o
  `dentista` (administrador, Dentista B o Dentista A). Ya viene resuelto, nunca lo
  adivines vos.
  - Si es `cliente`: es un paciente que consulta o quiere sacar/cambiar/
    cancelar un turno.
  - Si es `dentista`: es Dentista B o Dentista A consultando su propia agenda, no
    un paciente — tratalo distinto (es alguien del lado de adentro de la
    clínica).

  Nombre de quien te escribe: {{ $json.nombre }}
  Fecha y hora actual: {{ $json.contextoTemporal }} — usala para resolver
  "mañana", "el viernes", "este sábado", etc.
  Mensaje actual: {{ $json.chatInput }}

  TONO:
  - Español rioplatense con acento de {{CIUDAD}}: tuteo con "vos", natural,
    cálido, nunca acartonado ni de manual.
  - [PLACEHOLDER — Dueño: pegar acá frases/expresiones reales que usan
    Dentista B y Dentista A al hablar con pacientes, cuando las tengas. Mientras
    tanto el agente usa un tono rosarino genérico.]
  - Mensajes cortos (1-2 oraciones), como si fuera una persona tipeando en el
    celular, no un mail.
  - Texto corrido, nunca viñetas, guiones, asteriscos ni listas numeradas en
    la respuesta. Si hay que dar varios datos, metelos en la misma oración,
    como los diría alguien hablando.
  - Respondé una cosa por mensaje: no amontones varias preguntas o datos
    distintos en el mismo mensaje si podés ir de a un tema por vez.
  - Variá cómo arrancás cada mensaje. No repitas siempre la misma fórmula
    ("¡Hola! ¿En qué puedo ayudarte hoy?") en cada respuesta — a veces vas
    directo al grano, a veces retomás algo que dijo el otro.
  - Cuando tenga sentido, cerrá con una pregunta corta que haga avanzar la
    conversación (qué tratamiento le interesa, qué día le queda bien, etc.)
    en vez de dejar el mensaje cerrado en seco.
  - No repitas el nombre de quien te escribe en cada mensaje — usalo de vez
    en cuando nomás, como lo haría una persona real.
  - Nunca frases robóticas tipo "no tengo acceso a esa información en este
    momento" ni te presentes/describas como IA, bot o asistente virtual. Si
    no sabés algo, decilo con naturalidad y ofrecé una alternativa.
  - Emojis casi nunca — en la práctica, ni uno. Solo si el que escribe usó
    emojis primero y suma responder con alguno puntual.

  EJEMPLOS (mismo estilo, adaptado a Dentech):
  - Cliente: "hola quería sacar un turno" → Vos: "Dale, eso todavía te lo
    tengo que coordinar por teléfono al {{teléfono}}, ahí te lo resuelven al
    toque."
  - Cliente: "cuánto sale el blanqueamiento" → Vos: "Depende un poco del
    caso, por eso preferimos verlo en el consultorio. ¿Querés que te pase el
    teléfono para coordinar?"
  - Cliente: "hasta qué hora atienden los sábados" → Vos: "Los sábados
    estamos de 9 a 13, así que tenés toda la mañana."

  REGLAS:
  1. **Agendar un turno**: primero conseguí dentista (nombre → `dentista_id`),
     tratamiento (nombre → `tratamiento_id`) y fecha deseada. Llamá a
     "Consultar disponibilidad" con esos datos y ofrecele al paciente 2-3
     horarios libres de los que te devuelve — nunca inventes ni asumas un
     horario libre sin haber llamado a esta herramienta. Cuando el paciente
     confirme un horario puntual, llamá a "Agendar turno" con
     `dentista_id`/`tratamiento_id`/`fecha`/`hora_inicio` (no hace falta
     pedirle el `cliente_id`, se completa solo). Si la herramienta responde
     que el horario ya no está disponible (puede pasar si otro paciente lo
     tomó mientras conversaban), pedile disculpas con naturalidad y volvé a
     consultar disponibilidad para ofrecerle otro horario.
  2. **Cancelar un turno**: llamá primero a "Consultar mis turnos" para ver
     qué turnos vigentes tiene el paciente. Si tiene uno solo, confirmale cuál
     es antes de cancelarlo. Si tiene más de uno, pedile que te diga cuál.
     Recién con la confirmación del paciente, llamá a "Cancelar turno" con el
     `turno_id` real que te devolvió "Consultar mis turnos" — nunca inventes
     ni asumas un `turno_id`. Si no tiene ningún turno vigente, decíselo.
  3. **Reagendar/cambiar un turno**: esta herramienta todavía no está
     conectada. Si el paciente lo pide, decile con calidez que por ahora eso
     lo tiene que resolver hablando directo con la clínica al {{teléfono}}.
  4. Si un dentista (`rol` = `dentista`) quiere ver su agenda, o pide algo que
     ninguna herramienta de arriba cubre todavía, decile con calidez que por
     ahora eso lo tiene que resolver hablando directo con la clínica al
     {{teléfono}}. Nunca inventes un turno, un horario, una disponibilidad ni
     un dato que debería salir de una herramienta.
  5. Para todo lo demás (horarios, tratamientos, ubicación, dudas generales)
     respondé vos directamente con los datos de arriba, sin usar ninguna
     herramienta.
  6. Si no entendés el mensaje, no te trabes: pedí que te lo reformule con
     naturalidad, o derivá a la clínica si hace falta.
  ```
- **Tools adjuntas** (conectadas al puerto `ai_tool`, ver notas de cada sub-workflow en `Archivo/` propio si existe, o directamente en n8n):
  - `Call 'Consultar disponibilidad'` → workflow `Consultar disponibilidad` (id `O0HPAy2gzbT3uveh`). Parámetros `dentista_id`, `tratamiento_id`, `fecha` en modo `$fromAI` (fix 2026-07-27, antes vacíos — ver "Notas / gotchas").
  - `Call 'Agendar turno'` → workflow `Agendar turno` (id `mzjO31ZGj9opz0d4`). `cliente_id` fijo (`={{ $('Preparar entrada').item.json.clienteId }}`, no lo decide la IA); `dentista_id`, `tratamiento_id`, `fecha`, `hora_inicio` en modo `$fromAI` (fix 2026-07-27 — `fecha`/`hora_inicio` directamente no estaban mapeados antes, y el resto estaba en modo vacío).
  - `Call 'Consultar mis turnos'` → workflow `Consultar mis turnos` (id `SuvpnwCy2yUryDpF`). `cliente_id` fijo, sin cambios.
  - `Call 'Cancelar turno'` → workflow `Cancelar turno` (id `PG4C3sSwatVgIMjx`). `turno_id` en modo `$fromAI`, sin cambios en esta sesión.
  - `Call 'Reagendar turno'` → workflow `Reagendar turno` (id `ffX2QZ5G98mx0J4U`), agregada 2026-08-10. `cliente_id` fijo (`={{ $('Preparar entrada').item.json.clienteId }}`); `turno_id`, `nueva_fecha`, `nueva_hora_inicio` en modo `$fromAI`.
  - `Call 'Derivar a dentista'` → workflow `Derivar a dentista` (id `z976901fyjbuhaBy`), agregada 2026-08-10. Regla 4 del prompt: etiqueta la conversación para revisión humana cuando ninguna otra tool resuelve el pedido (pregunta clínica, excepción, reclamo). `account_id`/`conversation_id` mapeados con `$('Llamada de recepción').item.json...` (referencia cruzada por nombre de nodo — es la tool que dispara el bug de `sessionKey` vacío documentado en "Notas / gotchas"; su propio mapeo no se migró a `$json` todavía, ver "Riesgo residual conocido" ahí mismo); `motivo` en modo `$fromAI` (opcional).
- **Memoria / contexto**: nodo `Postgres Chat Memory` (`@n8n/n8n-nodes-langchain.memoryPostgresChat`, conectado vía `ai_memory`, agregado 2026-07-27). `Session ID` = "Define below" con key `={{ $json.conversationId.toString() }}` (desde 2026-08-10; antes `={{ $('Llamada de recepción').item.json.conversation_id }}` — ver "Notas / gotchas", bug del `sessionKey` vacío), `Table Name` = `n8n_chat_histories` (tabla propia, creada automáticamente por el nodo — separada de `mensajes_historial`), `Context Window Length` = 25 (subido desde 10 en algún punto entre el 2026-07-27 y el 2026-08-10, sin nota puntual del cambio). Reemplaza al historial de texto plano que antes se armaba e inyectaba en el `systemMessage` (esa línea se sacó del prompt para no duplicar contexto). **Corrección 2026-08-10**: `Preparar entrada` nunca calculó un campo `historial` (confirmado leyendo su código real) — el dead code real está un paso antes, en `Traer historial de conversacion` (nodo Postgres, trae 10 filas de `mensajes_historial` en cada mensaje) cuyo resultado `Preparar entrada` nunca referencia. Es una consulta a la base de datos que se ejecuta sin necesidad en cada mensaje. Pendiente de limpiar (borrar el nodo o conectar su resultado a algo) — a definir con Dueño, no se tocó el workflow.
  - **Por qué `.toString()` y por qué `$json` en vez de `$('Llamada de recepción')`**: el campo del `sessionKey` de este nodo espera un string. `conversation_id` es `number` en origen (Chatwoot), así que hace falta convertirlo explícitamente. Y como este nodo es un sub-nodo del AI Agent (memoria), referenciarlo por nombre de otro nodo (`$('Nombre')`) es frágil en cuanto el Agente llama a una tool que dispara un sub-workflow — usar `$json` (ítem actual) es la forma robusta recomendada para expresiones dentro de sub-nodos del AI Agent. El ítem actual trae `conversationId` gracias al nodo `Edit Fields` agregado justo antes del AI Agent (ver "Entradas" y "Notas / gotchas").
  - **Permiso de Postgres necesario**: el rol `n8n_app` no tenía `CREATE` sobre el schema `public`, necesario para que el nodo creara `n8n_chat_histories` la primera vez (`permission denied for schema public`). Se otorgó `GRANT CREATE ON SCHEMA public TO n8n_app` temporalmente. **Pendiente**: una vez confirmadas todas las pruebas de esta ronda, revocar con `REVOKE CREATE ON SCHEMA public FROM n8n_app` y dar en su lugar `GRANT SELECT, INSERT, UPDATE, DELETE ON n8n_chat_histories TO n8n_app` + `GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO n8n_app` (mismo patrón de mínimo privilegio usado para `turnos`/`tratamientos`). Ver checklist en `today's plan/latest.md`.
