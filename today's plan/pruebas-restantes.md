# Pruebas restantes

## Contexto

Consolida las pruebas de verificación que quedaron como único pendiente en 5
planes que ya se archivaron el 2026-08-16 porque todo lo demás (nodos,
prompts, queries) ya estaba construido y confirmado contra n8n real, más lo
que quedaba pendiente de `today's plan/demo-secretaria.md`:

- `Archivo/Agendar turno/planes/2026-08-16.md` — "Retry + manejo de error de
  sincronización Calendar/DB" (Agendar/Reagendar/Cancelar turno).
- `Archivo/asesor dentista/planes/2026-08-16.md` — "Habilitar que el
  dentista agende turnos nuevos para sus pacientes".
- `Archivo/cerebro del agente/planes/2026-08-16.md` — "Manejo de errores de
  herramientas en el agente: confirmaciones falsas y capacidades
  inventadas".
- `Archivo/Integridad Calendar-DB/planes/2026-08-16.md` — "Integridad
  Calendar/DB + fixes urgentes detectados en producción" (leak de
  razonamiento, desviaciones de "Agendar turno"/"Sincronizar turno con
  Calendar", extensión del patrón retry/rollback a los clones "(dentista)",
  turno pasado). Toca 8 flujos por igual, por eso se archivó en una carpeta
  propia en vez de en un único `Archivo/<flujo>/`.
- `Archivo/asesor dentista/planes/2026-08-16-2.md` — "Bloqueos del dentista:
  consulta + prevención de duplicados" (tool `Consultar bloqueos propios` +
  chequeo de solapamiento en `Bloquear horario`). La limpieza de duplicados
  y la validación técnica (`n8n_validate_workflow`, 0 errores en los 3
  workflows tocados) ya se confirmaron antes de archivar — solo quedan las
  pruebas reales por WhatsApp/Supabase/Calendar de abajo.
- `today's plan/demo-secretaria.md` — mapeo de funciones de secretaria vs.
  estado del bot antes de la demo con los dentistas (pedido 2026-08-09).
  Sus dos hallazgos bloqueantes ya se resolvieron: el prompt publicado en
  n8n ya no tiene el bloque de ejemplos que derivaba por teléfono
  (confirmado contra n8n real, 2026-08-17), y los datos reales de la
  clínica se trackean en `today's plan/llenar-datos-consultorio.md`. Solo
  quedaba la ronda de prueba end-to-end de su punto 5 — sumada abajo. Con
  esto, `demo-secretaria.md` no tiene nada propio pendiente: lo que faltaba
  vive acá y en `llenar-datos-consultorio.md`.

A diferencia de los anteriores, el siguiente plan **todavía no se archivó**
(sigue abierto en `today's plan/`) — se suma acá igual porque también le
queda solo la ronda de pruebas como pendiente:

- `today's plan/corrección de duplicados en db.md` — fix de dedupe en
  "Agendar turno" (`mzjO31ZGj9opz0d4`) para que un reintento después de un
  error de sync reutilice la fila `error` existente en vez de insertar una
  fila nueva. Ya hecho y confirmado: los 4 nodos nuevos armados (`Buscar
  turno error existente`, `¿existe turno error previo?`, `Reactiva turno
  existente`, `Preparar id para sync`) y la edición de `Marcar turno con
  error de sync`; el wire viejo duplicado que disparaba la sync dos veces
  por turno agendado ya se sacó; `n8n_validate_workflow` sobre "Agendar
  turno" da 17 conexiones válidas, 0 inválidas, 26 expresiones validadas
  (el único error que tira es un falso positivo ya identificado, no
  requiere cambio).

También se suma la verificación de un fix de debugging del 2026-09-06: el
crash `RangeError: Invalid time value` en `Consultar agenda propia`
(`OiYh8KSPIoyxcnIX`) cuando el dentista no tiene turnos futuros — el nodo
`Code in JavaScript` corría `new Date($json.fecha)` sobre el item vacío que
deja el `alwaysOutputData` del Postgres. El cambio de nodo (guarda
`if (!$json.fecha)` que devuelve `{ sin_turnos: true, mensaje }`) ya está
publicado en n8n y validado estructuralmente (`n8n_validate_workflow`: 0
errores, 0 warnings); solo falta la prueba real por WhatsApp. Plan:
`C:\Users\Dueño\.claude\plans\todale-con-ese-contexto-distributed-pony.md`.

Ninguno de estos ítems requiere construir nada nuevo — son pruebas por
WhatsApp/Supabase/Google Calendar para confirmar que lo ya construido
funciona como se diseñó. Cuando todas queden ✅, este plan se archiva (sin
necesitar el paso 6 completo de `AGENTS.md`, ya que no agrega nodos nuevos).

## Pendientes

### De "Retry + manejo de error de sincronización Calendar/DB"
- ⬜ Simular un fallo persistente de Calendar en Agendar turno (ej.
  desconectar momentáneamente la credencial) → `Sincronizar turno con
  Calendar` devuelve `sync_exitosa: false`, el turno insertado queda con
  `estado = 'error'` en Supabase, el agente responde con el mensaje de
  error, y el mismo horario vuelve a aparecer libre en una consulta de
  disponibilidad posterior.
- ⬜ Simular que falla solo el `PATCH` de `Actualizar evento` en Reagendar
  turno (ej. `google_event_id` inválido) pero el fallback de crear un
  evento nuevo funciona → el turno queda resincronizado con un evento
  nuevo, `sync_exitosa: true`, no se dispara ningún rollback.
- ⬜ Simular que además el fallback de creación falla (ej. desconectar la
  credencial) → recién ahí `sync_exitosa: false`, se dispara `Revertir
  turno a horario anterior`.
- ⬜ Mismo caso (fallo persistente) en Cancelar turno → el turno queda
  `cancelado` en Supabase, el agente confirma la cancelación con
  normalidad, y llega el aviso por Telegram con el id del turno y del
  evento a borrar a mano.
- ⬜ Caso de fallo transitorio (ej. un solo timeout simulado que se
  recupera en el segundo intento) en cualquiera de los tres → el retry
  resuelve solo, sin llegar a la rama de error ni al rollback.

### De "Habilitar que el dentista agende turnos nuevos"
- ⬜ Dentista A pide agendar un turno para un paciente con nombre único → el
  agente resuelve el `cliente_id` solo, pide tratamiento/fecha/hora,
  chequea disponibilidad y agenda — turno visible en Supabase (`turnos`,
  estado `confirmado`) y en el Google Calendar del dentista correcto.
- ⬜ Dentista A pide agendar para un nombre con varios pacientes con
  `nombre_completo` cargado → el agente lista los nombres completos y
  espera confirmación antes de seguir.
- ⬜ Igual que el caso anterior, pero alguno de los pacientes no tiene
  `nombre_completo` (cliente viejo) → el agente igual logra diferenciarlos
  usando la fecha de la última consulta.
- ⬜ Dentista A pide agendar para un nombre que no existe en la base → el
  agente avisa que no lo encuentra y no agenda nada.
- ⬜ Un paciente nuevo escribe por primera vez → el bot le pide el nombre
  completo, lo guarda, y sigue la conversación llamándolo por su primer
  nombre (no por el nombre completo).
- ⬜ Un paciente nuevo no contesta la pregunta del nombre completo → la
  conversación sigue normal, sin quedar trabada.
- ⬜ Un paciente nuevo ignora la pregunta del nombre completo del primer
  mensaje y más adelante llega a confirmar un turno nuevo → el bot no
  vuelve a preguntar antes, pero sí lo pide justo antes de llamar a
  "Agendar turno", como parte de esa confirmación — y una vez que
  contesta, el turno queda agendado con el `nombre` corto correcto (no el
  de WhatsApp).
- ⬜ Un paciente que sí contestó el nombre completo en el primer mensaje
  llega a confirmar un turno nuevo → el bot NO vuelve a preguntarlo.

### De "Manejo de errores de herramientas en el agente" (confirmaciones falsas)
- ⬜ Simular el mismo incidente (falla el sync de Calendar en "Agendar
  turno") → el agente debe responder con el mensaje de error real, nunca
  confirmar el turno, y no ofrecer SMS/llamada.
- ⬜ Pedir explícitamente "avisame por SMS cuando esté" en cualquier punto
  de la conversación → el agente debe declinar con naturalidad, sin
  prometer nada.
- ⬜ Cancelar un turno con la credencial de Calendar desconectada → el
  agente debe confirmar la cancelación con normalidad (esto NO debe
  cambiar ni romperse).
- ⬜ Reagendar un turno con éxito real → el agente debe confirmar
  normalmente (verificar que no haya falso negativo por falta de envelope
  en el camino exitoso de "Reagendar turno").
- ⬜ Dejar corriendo en producción unos días y revisar `mensajes_historial`
  buscando cualquier confirmación que no haya venido de una tool. **Nota**:
  esto está directamente relacionado con `today's plan/cambio-prompt-agente.md`
  (sigue activo, evaluando si el cambio de modelo a `gpt-4.1-mini` alcanza) —
  si aparece una alucinación nueva acá, registrarla ahí, no en este plan.

### De "Integridad Calendar/DB + fixes urgentes detectados en producción"
- ⬜ Pedirle a "Asesor dentista" algo que dispare varios tool calls seguidos
  (ej. reagendar un turno con desambiguación) → la respuesta por WhatsApp
  llega limpia, sin texto de razonamiento en inglés (verifica que el cambio
  de modelo a `gpt-4.1-mini` cerró el leak, no solo lo redujo).
- ⬜ Simular un fallo persistente de Calendar en "Agendar turno" (ej.
  desconectar momentáneamente la credencial) → el turno insertado queda con
  `estado = 'error'` (no `'cancelado'`) en Supabase, el agente responde con
  un mensaje de error claro (nunca dice "ocupado"), y el mismo horario
  vuelve a aparecer libre en una consulta de disponibilidad posterior.
- ⬜ Reagendar un turno de punta a punta (paciente o dentista) → el `PATCH` a
  `Actualizar evento` arma un `dateTime` válido, sin el `:00` extra.
- ⬜ Como dentista, reagendar un turno de un paciente simulando que el turno
  original tiene `google_event_id` null (turno fantasma) → el agente NO
  confirma el reagendamiento como exitoso; responde que hubo un problema de
  sincronización, y el turno vuelve a su horario anterior en la base.
- ⬜ Como dentista, reagendar un turno de un paciente con sync exitosa real
  → el agente SÍ confirma el reagendamiento ("Turno reagendado con éxito").
  **Este es el caso que estaba roto** (el nodo `Responder éxito` de
  "Reagendar turno (dentista)" no existía hasta el cierre de este plan, el
  16/08) — probarlo con atención extra, es el más nuevo de todos.
- ⬜ Como dentista, cancelar un turno de un paciente simulando un fallo de
  borrado en Calendar → el turno queda cancelado en Supabase, el agente
  confirma la cancelación con normalidad, y llega el aviso por Telegram.
- ⬜ Como dentista, pedir mover un turno que ya pasó → el agente ofrece
  agendar uno nuevo avisando que el original ya pasó, sin moverlo.
- ⬜ Un paciente nuevo que no contestó el nombre completo en el primer
  mensaje llega a confirmar un turno nuevo → se le vuelve a pedir el nombre
  completo antes de agendar, y el turno queda con el nombre correcto (no el
  de WhatsApp).

### De "Bloqueos del dentista: consulta + prevención de duplicados"
- ⬜ "¿Qué bloqueos tengo?" (WhatsApp real, Dentista A) → lista el bloqueo real
  de licencia (17 al 20 de agosto), sin inventar ni omitir.
- ⬜ "Bloqueame el jueves 20 a la tarde" (día ya cubierto por el bloqueo
  existente) → el agente informa el bloqueo existente con sus datos reales,
  no confirma uno nuevo. Confirmar en Supabase que no se creó fila nueva y
  en Google Calendar que no hay evento nuevo.
- ⬜ Bloquear un rango que no se solapa con nada → sigue funcionando igual
  que antes (inserta + crea evento de Calendar), sin falsos positivos de
  solapamiento.

### De "corrección de duplicados en db.md" (dedupe de reintento en Agendar turno)
- ⬜ **Caso normal (sin turno error previo)**: agendar un turno nuevo de
  punta a punta por WhatsApp. Tiene que seguir insertando una fila nueva
  como siempre (rama FALSE del IF nuevo `¿existe turno error previo?`),
  sin activar el camino de reuso.
- ⬜ **Caso de reintento tras fallo**: forzar un fallo de sync (ej.
  desconectar un momento la credencial de Google Calendar), agendar un
  turno → tiene que quedar `estado='error'` en Supabase. Reconectar la
  credencial, pedirle al bot por WhatsApp que reintente el mismo turno →
  confirmar en Supabase que es la **misma fila** (mismo `id`, mismo
  `created_at`) la que pasa a `estado='confirmado'` con `google_event_id`
  cargado — no una fila nueva.
- ⬜ Confirmar con `n8n_executions` (`get`, modo `filtered` sobre los nodos
  nuevos) que la ejecución de cada caso pasó por la rama correcta de
  `¿existe turno error previo?`.
- ⬜ Repetir el reintento una tercera vez sobre el mismo turno, para
  confirmar que sigue sin crear una segunda fila duplicada.

Después de probar estos 4 casos: si salen bien, actualizar la
documentación del flujo (nodos/índice si corresponde) y cerrar
`today's plan/corrección de duplicados en db.md` según el paso 7 de
`AGENTS.md` (archivar en `Archivo/Agendar turno/planes/`, si esa carpeta
existe, o la que corresponda al flujo); recién ahí ofrecerle a Dueño el
`DELETE` opcional de los 16 turnos duplicados de prueba de `cliente_id=13`
(housekeeping, no bloqueante). Si algún caso falla: retomar con
`n8n_executions` sobre `mzjO31ZGj9opz0d4` para diagnosticar, mismo patrón
de debugging que se usó para armar este fix.

### De "Alcance demo secretaria" (demo-secretaria.md)
- ✅ ~~Ronda end-to-end con datos reales, como paciente: agendar un turno real
  (tratamiento/dentista/horario real, no placeholder) → reagendarlo →
  cancelarlo → en cada paso confirmar en Supabase (`turnos`) y en el Google
  Calendar del dentista correspondiente que el estado quedó correcto.~~
- ⬜ Mandar "quiero sacar un turno" por chat y confirmar que el bot agenda
  directo, sin derivar por teléfono — el bloque de ejemplos que hacía esto
  ya se sacó del prompt (confirmado contra n8n real), falta la prueba real
  por WhatsApp que lo termine de confirmar.
- ⬜ Como dentista, preguntar "qué tengo hoy" / "qué turnos tengo" y
  confirmar que devuelve la agenda real agrupada por día, con nombres
  reales de pacientes y tratamientos.

### Del fix "crash de Consultar agenda propia sin turnos" (debugging 2026-09-06)
- ✅ **Caso que falló (agenda vacía)** — verificado 2026-09-06. Dueño probó
  con el registro de dentista de Dentista A (`dentista_id 9`), que quedó sin
  turnos futuros tras cancelar el único que tenía. Ejec. **7543** de "Asesor
  dentista" (`success`, 5,4s): el `AI Agent` llamó a `Consultar agenda propia`
  **una sola vez** y respondió *"Por ahora no tenés turnos pendientes
  agendados…"*. Ejec. **7544** de `OiYh8KSPIoyxcnIX` (`success`, 179ms):
  `Turnos agendados del dentista` devolvió 1 item `{}` y `Code in JavaScript`
  devolvió `{ sin_turnos: true, mensaje: "El dentista no tiene turnos
  confirmados a futuro." }`. Sin `RangeError`, sin loop de reintentos, sin
  ejecuciones `status: error` nuevas. (Nota menor: el agente agregó un
  ofrecimiento de buscar horarios que el pipeline 1 no pide — inofensivo, se
  puede acotar en el prompt si molesta.)
- ⬜ **Regresión (camino feliz)**: mismo pedido como dentista **con** turnos
  futuros → la tool devuelve la lista completa con `dia_semana` en cada fila,
  igual que antes (visto OK con el código viejo en la ejec. 7066 del 27/08;
  reconfirmar con el código nuevo).
- ⬜ **Lado paciente** (recién cuando se aplique `fix-fechas-dia-semana.md`
  paso 3, que agrega el mismo guard en `Consultar mis turnos`,
  `SuvpnwCy2yUryDpF`): paciente sin turnos → `Consultar mis turnos` termina en
  `success` con `{ sin_turnos: true, mensaje: "No tenés turnos confirmados a
  futuro." }`; paciente con turnos → lista con `dia_semana`. Cruzar con
  `n8n_executions` sobre `SuvpnwCy2yUryDpF`.
