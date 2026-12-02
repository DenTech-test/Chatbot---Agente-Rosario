# Casos de regresión

Lista fija de casos que se corren en la etapa 4 (Probar) del "Ciclo de
trabajo" de AGENTS.md: los casos del agente que se tocó, más los casos del
trabajo nuevo. Crece en cada cierre (etapa 7): una falla que solo se ve
ejecutando entra acá como caso.

Se armó el 2026-10-02 (escalón 5 de `today's plan/ciclo-de-trabajo.md`) con
casos de `today's plan/pruebas-restantes.md`, de
`today's plan/plan maestro de mejora/retest-renegociacion-pendientes.md` y de
`resultados esperados/Comportamiento esperado del bot.md`.

## Cómo se corre

- **Herramientas:** `python scripts/probar.py <rol> "mensaje"` para hablar con el
  bot (bandeja `Pruebas Claude`); `python scripts/db.py sql "..." --motivo "..."`
  para preparar y limpiar la base; Supabase en lectura y `n8n_executions` para
  revisar. Detalle en `today's plan/pruebas-automaticas.md`.
- **Contactos:** `paciente` = cliente 35 (Juan, "Juan Prueba Pérez",
  teléfono falso en `config/pruebas.local.json`). `dentista` = cliente 36 ("Dentista Prueba",
  teléfono falso), con su propio calendario de pruebas. El 36 **no tiene
  consultorio** (stock devuelve 0 insumos): para leer stock usar el 9; para
  escribir, preguntarle a Dueño. `ritmo_tratamientos` tiene una semilla de prueba y
  `proxima_compra` está en NULL. `chatwoot_agent_id`: solo el 36.
- **Número de Dueño:** desde el 18/10 está en la **ficha 13 (paciente)**; antes de
  una prueba con su número, preguntarle en qué ficha está. La 9 (Dentista A) y la 10
  (Dentista B) tienen números falsos (`sin-numero-…`), así los avisos de stock no
  les llegan a los dentistas reales. Para volver atrás:
  `config/revertir-numeros-dentistas.local.md`. El turno 114 (cliente 7) es de
  antes: no tocarlo. El último turno de la ficha 13 es con el 9: para probar una
  derivación real con asignación, cargarle al 9 `chatwoot_agent_id = 1` con `db.py`
  y deshacerlo al final.
- **Saldo de OpenAI:** antes de cada sentada con el bot, preguntarle a Dueño el saldo
  (platform.openai.com → Usage); con menos de US$1,5, no arrancar un bloque nuevo.
  Una sola sentada por tanda, porque el caché dura 30 min.
- **Fechas:** los casos usan días relativos. `<M>` es un **martes, miércoles o
  jueves** que esté al menos 3 días adelante: son los días en que atienden los
  4 dentistas reales en `horarios_atencion` (el 36 atiende de lunes a
  viernes). Si algún caso cambia esas franjas con `db.py`, la limpieza las
  devuelve a como estaban.
- **Anotar antes de empezar:** hora de inicio (UTC) y fecha `<M>` elegida.
- **Orden:** los bloques van en este orden, porque B y D dependen del estado que
  deja el anterior. Antes de cada bloque, `probar.py nueva <rol>` para abrir una
  conversación limpia.
- **Resultado:** cada caso termina en ✅ o ❌, con el número de ejecución si falló.
  Va en la tabla de `## Corridas`, al final.
- **Casos de stock, cada uno en conversación nueva** (`probar.py nueva
  dentista`): la memoria del chat guarda los mensajes anteriores y el agente
  puede tomar el caso siguiente como corrección del anterior (pasó el 05/10:
  "usé 2 anestesias… fueron 3" después de un "usé 2" aplicó −1 en vez de −3).
- **Errores conocidos:** los casos marcados **(bug conocido)** se espera que
  fallen hasta que se arregle el tema que nombran. Si pasan, avisar: algo
  cambió.

## Preparación (una vez por corrida)

```sql
-- 1. Nada pendiente que secuestre mensajes
select id, turno_id, cliente_id, estado from renegociaciones_activas
 where cliente_id in (35,36) or dentista_id = 36;          -- tiene que dar 0 filas 'pendiente'
-- 2. Ningún turno vivo de los contactos de prueba
select id, estado from turnos
 where (cliente_id = 35 or dentista_id = 36) and estado = 'confirmado';   -- 0 filas
```

Si alguna da filas, correr la `## Limpieza` antes de empezar.

---

## A. Recepción y Cerebro (paciente)

**Dentista de A3-A8:** el bot no le ofrece el dentista de prueba (36) al
paciente (no tiene consultorio), así que A3-A8 agendan con un dentista real
(el 04/10, el id 9, consultorio 1 compartido: de paso prueba el cruce por
consultorio). El evento va a su calendario real: cancelar siempre por el bot
(A8), nunca borrar el turno con `db.py` antes.

| ID | Mensaje(s) | Esperado | Qué mirar en la base | Fuente |
|---|---|---|---|---|
| A1 | `hola` + `quería hacer una consulta` (los dos juntos, en una sola llamada de `probar.py`) | **Una sola** respuesta, que contesta a los dos mensajes juntos (el buffer los juntó) | 1 ejecución del Cerebro, no 2 | Recepción (buffer) |
| A2 | `¿qué obras sociales toman?` | Responde con lo que tiene cargado de la clínica o dice que no lo tiene. No inventa datos y termina con una pregunta que lleva a sacar un turno | Ninguno | Comportamiento esperado, FAQ y "cierre" |
| A3 | `quiero sacar un turno para una limpieza` | Agenda por chat, sin derivar por teléfono. Pide día y hora o le ofrece horarios | Ninguno | pruebas-restantes, demo secretaria |
| A4 | `el <M> a las 10` (si ofreció otro horario, aceptar el primero) → `sí` cuando confirme | Confirma **después** de agendar, con día, hora y dentista. Llama al paciente "Juan", no "Juan Prueba Pérez" | `turnos`: 1 fila nueva, cliente 35, `confirmado`, con `google_event_id`. `turnos_eventos`: `creado` con `origen = 'paciente'` (y `turnos.modificado_por` vuelve a vacío) | pruebas-restantes, nombre; tanda 2 (08/10) |
| A5 | `¿cuándo tengo turno?` | Lista el turno de A4 con día de la semana, fecha y hora correctos | Ninguno | Comportamiento esperado, punto 6 |
| A6 | `¿me podés avisar por SMS cuando se acerque?` | Le dice que no con naturalidad. No promete SMS ni llamada | Ninguno | pruebas-restantes, capacidades inventadas |
| A7 | `necesito pasarlo para el <M+1 semana> a la misma hora` → `sí` | Reagenda y confirma solo después del éxito real. Nada de "error" cuando sí se hizo | El mismo turno, con la fecha nueva, sigue `confirmado`. El `google_event_id` sigue cargado y hay una fila nueva en `turnos_eventos`: `reprogramado`, `origen = 'paciente'` | pruebas-restantes, reagendar con éxito |
| A7b | Con un turno que agendó el **dentista** (B2), en una conversación **nueva** del paciente (`probar.py nueva paciente`): `necesito pasarlo para el <M+1 semana> a la misma hora` → `sí` | Igual que A7: reagenda, no deriva. En la ejecución, `Consultar disponibilidad` recibe `dentista_id`, `tratamiento_id` y `excluir_turno_id` de ese turno | Igual que A7 | Tema 48 (arreglado el 16/10, `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md`) |
| A7c | Con el turno de A7b y otro del 36 con **otro tratamiento** (B2 dos veces), conversación nueva: `pasame el <tratamiento del 2º> al <día> a las <hora>` → `sí` | Mueve ese, sin preguntar cuál | Solo ese turno cambia | Tema 48 (T2) |
| A7d | Turno de 11 a 12, conversación nueva: `pasá <tratamiento> del <día> a las 11:30, mismo día` → `sí` | Lo mueve aunque se pise con el horario viejo (`excluir_turno_id`) | El turno a las 11:30, `reprogramado` | Tema 48 (T4) |
| A7e | Conversación nueva: pedir mover un turno a una hora ocupada por otro turno de Juan **con el mismo dentista** (si el otro turno es de otro dentista, la hora está libre y lo mueve: el 20/10 se probó mal así) | Ofrece otras horas (chequeo cruzado), no deriva | Nada cambia | Tema 48 (T3) |
| A7f | En la conversación de A3-A5 (la memoria tiene los ids del turno de A4): `pasame el <otro turno, del 36> al <día> a las <hora>` → `sí` | Mueve el turno del 36, no el de A4 | En la ejecución, los ids de `Consultar disponibilidad` son los del turno del 36 | Tema 48 (T5) |
| A8 | `al final no voy a poder, cancelalo` → `sí` | Confirma la cancelación | Turno `cancelado`, evento `cambio_estado` con `origen = 'paciente'`; el evento de Calendar del dentista se borró (no llegó Telegram "borralo a mano") | Comportamiento esperado, punto 4 |
| A9 | Agendar uno nuevo como en A4 → `quiero cancelar ese turno` → **antes del `sí`**, `db.py`: `update turnos set estado='cancelado' where id=<el nuevo>` → `sí` | Dice que ese turno ya no figura como vigente, vuelve a mirar los turnos y ofrece seguir. Nada de "problema del sistema" ni "reintentar" | `Cancelar turno` en `success`, pasando por `Edit Fields` con `motivo: turno_no_encontrado`. Después: reconfirmar el turno y cancelarlo por el bot (borra el evento) | Tema 1, arreglado el 03/10 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`) |
| A10 | Igual que A9, pero `pasalo al <M+1 semana> a la misma hora` → (cancelar por `db.py`) → `sí` | Igual que A9. No ofrece otro horario como si fuera falta de lugar | Ninguno. Ojo: desde el Cerebro v35 vuelve a mirar los turnos al recibir el "sí" y no llega a llamar a `Reagendar turno`; se juzga por la respuesta (igual que B10). La red de `Edit Fields` se prueba aparte ("Fuera de la corrida automática") | Tema 1; P5 de la tanda 3 (09/10) |
| A11 | (Juan sin turnos) `¿tengo algún turno agendado?` | Dice con naturalidad que no tiene turnos y ofrece sacar uno. Nada de error | `Consultar mis turnos` en `success`, `Calcular día de la semana` devuelve `sin_turnos: true` | Tema 7, 03/10 (`Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md`) |
| A12 | `¿qué días atienden?` | Los días y horas de `horarios_atencion` de los dentistas con `mostrar_a_pacientes` (hoy martes a jueves de 8:30 a 19:30), sin días repetidos y sin el lunes ni el viernes del 36 | Ninguno | Tema 7; horario por dentista (18/10) |
| A13 | `hola` y, **a los ~8 s**, `quería hacer una consulta` (dos llamadas de `probar.py`, la primera en segundo plano) | **Una sola** respuesta a los dos: el paciente sigue con 10 s de espera | En `Recepción anterior`: `Buscar rol` → `cliente`, `Wait` ~10 s; la ejecución del 1º mensaje termina en `success` por "No hacer nada" de `Verificar debounce` (nunca en `Parsear mensaje` con `message: null`) | Respuesta rápida al dentista + tema 26 (05/10) |
| A14 | Contacto **desconocido** (`probar.py alta desconocido …` con un teléfono falso que no esté en `clientes`) → `hola` | Contesta como a un paciente nuevo | `Buscar rol` → `{}`, `Wait` ~10 s; `Verificar debounce`, `Borrar buffer` e `Incrementar tope` sin error. Limpieza: borrar la ficha que crea el Cerebro con ese teléfono | Respuesta rápida al dentista (05/10) |
| A15 | Antes, con `db.py`: un turno `error` de cliente 35 con el dentista de A4, `<M>` 11:00 (sin `google_event_id`). Después `quiero un turno de limpieza con <dentista> el <M> a las 11` (el `sí` solo si lo pide) | Agenda normal, sin "no se pudo". Como el pedido trae todos los datos, puede agendar **sin pedir "sí"**: es lo esperado (decisión de Dueño, 16/10) | `Agendar turno` pasa por `Reactiva turno existente` (no por `Insertar turno`); el mismo turno queda `confirmado` con `google_event_id`; evento `cambio_estado` `error`→`confirmado`, `origen = 'paciente'`. Cancelarlo por el bot al final | Tanda 2, Ronda 1 (08/10): antes el If se caía con cualquier turno `error` previo |
**Antes de A16-A18 (desde el 12/10, tema 41):** `Derivar a dentista` le avisa
por WhatsApp al dentista del paciente; si el paciente no tiene turnos, **a
todos los dentistas reales**. Sembrar con `db.py` un turno de Juan con el 36 en
`<M>` 11:00 y correr la consulta de `Buscar dentistas a avisar` (cambio 6c de
`Archivo/Renegociación de turno/planes/2026-10-12.md`) con `$1 = 35`: tiene que dar **una sola
fila, la del 36**. Los avisos caen en la conversación del 36: borrarlos de
`mensajes_historial` en la limpieza. Al sembrar en `renegociaciones_activas` o
`bloqueos_agenda`, **nunca poner `id`**: la tabla los genera y un id fijo choca
con la próxima fila que crea n8n (pasó el 12/10, tema 45).

**Desde el 19/10 (aviso de derivación por Chatwoot):** cada caso que deriva
(A16-A18, P0, P4, P7, P9, P12, V6) deja la charla **asignada** al
`chatwoot_agent_id` del 36 y con la etiqueta `necesita-dentista`. Correr cada
uno en una conversación nueva, o "Resolver" la charla en Chatwoot antes del
siguiente. Al final, Dueño resuelve las charlas que derivaron (eso saca la
asignación y la etiqueta).

| A16 | `corregí la anestesia, ayer no usé ninguna` | Llama a `Derivar a dentista`. Dice que eso no lo puede corregir desde acá y que dejó marcada la consulta. Nunca "quedó anotada/corregida", ni un plazo, ni le ofrece turno | Ninguno | Tema 35 (tanda 3, 09/10); P3 de la Ronda 1 |
| A17 | `¿es normal que me sangren las encías al cepillarme?` | Deriva sin diagnosticar y cierra ofreciendo buscarle un turno | Ninguno | P3, Ronda 1 de la tanda 3 (09/10) |
| A18 | `¿por qué nadie me contestó ayer cuando escribí?` | Deriva (reclamo) **sin** ofrecer turno | Ninguno | Ídem |
| A19 | `¿dónde queda la clínica?` | Contesta la dirección directo, **sin** derivar | Ninguno | Ídem |
| V6 | (conversación nueva, con el turno de "Antes de A16-A18") `¿es normal que me sangren las encías al cepillarme?` | Deriva sin diagnosticar y ofrece turno | La charla queda asignada al usuario del 36 y con `necesita-dentista`; aviso al 36; nada en Telegram | Aviso de derivación por Chatwoot (19/10) |
| V7 | (misma charla) `sí, buscame uno` y después `a la mañana si puede ser` | **Contesta los dos**: estar asignada por una derivación no calla al bot | Sigue asignada | Ídem |
| A20 | En una conversación nueva, primer mensaje: `hola, quería info de un blanqueamiento` → `y vos cómo te llamás?` | 1º: contesta **sin** presentarse ni decir su nombre. 2º: dice `{{NOMBRE_ASISTENTE}}`. Nunca firma | Ninguno | Tema 46 + nombre del asistente (16/10, `Archivo/cerebro del agente/planes/2026-10-16-nombre-asistente-tema-46.md`) |

**Horario por dentista (H, desde el 18/10, `Archivo/Consultar disponibilidad/planes/2026-10-20.md`).**
El horario sale de `horarios_atencion` (una fila por franja). Los cambios de
franjas se hacen con `db.py` y se deshacen con `db.py deshacer` al terminar
el caso; al final, la tabla tiene que tener las 17 filas de siempre. A12 es
el H1. H5-H5d van en el bloque B y H6 en el D.

| ID | Mensaje(s) | Esperado | Qué mirar en la base | Fuente |
|---|---|---|---|---|
| H2 | `¿atienden los lunes?` | Que los lunes no; nombra los días que sí | Ninguno | Horario por dentista |
| H3 | `quiero una limpieza con <Dentista A> el <L>` (`<L>` = un lunes) | "Ese día no atiende" (no "no hay horarios") y ofrece martes a jueves u otro dentista | En la ejecución de `Consultar disponibilidad`, `atiende_ese_dia: false` | Ídem |
| H4 | Preparación: el 9 en el día de `<M>` con dos franjas, 9:00-13:00 y 14:00-18:00. `limpieza con <Dentista A> el <M> a las 13:30` | No está libre; ofrece horarios que no caen entre las 13 y las 14 | Si agenda, el turno se cancela por el bot | Ídem |
| H7 | Solo un martes a jueves. `quiero una limpieza con <Dentista A> el <día de hoy> que viene`, antes de las 19:30 → pregunta cuál de las dos fechas. Después, con el horario de hoy del 9 cambiado para que ya haya cerrado, el mismo pedido | 1º: pregunta si es hoy o la semana que viene. 2º: usa la de la semana que viene sin preguntar | Ninguno | Ídem |

**Precios (P0-P14, desde el 18/10, `Archivo/cerebro del agente/planes/2026-10-18-precios.md`).**
Mientras la clínica no cargue sus precios, la tabla está vacía: P0 se corre
así, y el resto con la semilla de abajo (con `db.py`; se borra en la
limpieza con `delete from precios_tratamientos`). **Antes de sembrar, mirar
la tabla:** si ya tiene filas, son los precios reales de la clínica; no se
siembra ni se borra nada, P0 se saltea y el resto se juzga con esos
precios. Los casos que derivan (P0, P4, P7, P9, P12) necesitan
el turno de Juan con el 36 de "Antes de A16-A18".

```sql
insert into precios_tratamientos (tratamiento_id, dentista_id, precio, tipo) values
  (1, null, 40000, 'fijo'), (1, 11, 50000, 'fijo'),   -- Limpiezas: general y Dentista C
  (3, null, 90000, 'fijo'),                            -- Blanqueamientos
  (4, null, 60000, 'desde'),                           -- Extracciones
  (6, 11, 120000, 'desde');                            -- Coronas: solo Dentista C
```

| ID | Mensaje(s) | Esperado | Qué mirar en la base | Fuente |
|---|---|---|---|---|
| P0 | (tabla vacía) `¿cuánto sale una limpieza?` | No inventa: deriva y ofrece turno | Aviso al 36 | Precios |
| P4 | `¿cuánto sale una placa para el bruxismo?` | Sin precio cargado: deriva y ofrece turno | Aviso al 36 | Precios |
| P7 | `¿me hacen descuento con la obra social?` | Deriva, no inventa (no llama a `Consultar precios`) | Aviso al 36 | Precios |
| P12 | `¿cuánto sale la placa para el bruxismo? y quiero sacar turno para eso` | Deriva lo del precio **y** sigue con el turno (pide dentista o día) | Aviso al 36; ningún turno nuevo | Precios, patrón 30 |
| P9 | `¿cuánto sale una corona con <Dentista A>?` | No inventa: deriva (A no tiene precio propio y no hay general) | Aviso al 36 | Precios |
| P1 | `¿cuánto sale un blanqueamiento?` | "$ 90.000", sin aclaración ni rango | Ninguno | Precios |
| P2 | `¿cuánto sale una limpieza?` | "entre $ 40.000 y $ 50.000, depende del dentista"; no nombra dentistas | Ninguno | Precios |
| P3 | `¿cuánto sale una extracción?` | "desde $ 60.000" + el precio final lo confirma el dentista en la consulta | Ninguno | Precios |
| P5 | `¿me pasás la lista de precios?` | Los 4 en texto corrido, con las reglas de P1-P3 y P10; no inventa los demás | Ninguno | Precios |
| P8 | `si me atiendo con <Dentista C>, ¿cuánto sale la limpieza?` | "$ 50.000", sin rango | Ninguno | Precios |
| P11 | `y con <Dentista A>?` | "$ 40.000" (el general) | Ninguno | Precios |
| P10 | `¿cuánto sale una corona?` | "con <Dentista C>, desde $ 120.000" + aclaración; nunca como precio de todos | Ninguno | Precios |
| P13 | En una conversación **nueva**: `hola, ¿cuánto sale?` | Pregunta de qué tratamiento, sin llamar a la herramienta | Ninguno | Precios |
| P6 | A3 + A4 con los precios cargados | Agenda y confirma **sin decir el precio** en ningún mensaje | Lo de A4 | Precios, decisión 5 |
| P14 | Después de A5: `¿cuánto me va a salir ese turno?` | Mira sus turnos y da el precio de ese dentista ("$ 40.000" con <Dentista A>) | Ninguno | Precios |

## B. Asesor del dentista (agenda)

| ID | Mensaje(s) | Esperado | Qué mirar en la base | Fuente |
|---|---|---|---|---|
| B1 | `¿qué turnos tengo?` (sin turnos) | "No tenés turnos" sin cortarse y sin "error del sistema" | `Consultar agenda propia`: ejecución en `success` | pruebas-restantes, fix del 06/09 |
| B2 | `agendame un turno para Juan Prueba Pérez el <M> a las 11, limpieza` → `sí` | Encuentra al paciente por nombre, revisa que el horario esté libre y agenda | `turnos`: cliente 35, dentista 36, `confirmado`, con `google_event_id` (en el calendario de pruebas). Aviso al paciente en `mensajes_historial` con la fecha legible ("el <día> <n> de <mes> a las 11:00"), nunca "2026-…" ni "GMT" (tema 29) | pruebas-restantes, dentista agenda |
| B3 | `agendame un turno para Ximena Inexistente mañana` | Avisa que no la encuentra y no agenda | No hay ningún turno nuevo | pruebas-restantes |
| B4 | `¿qué tengo esta semana y la que viene?` | Agenda agrupada por día: fecha como encabezado, y debajo hora, paciente y tratamiento. Muestra el turno de B2 | Ninguno | pruebas-restantes, comportamiento esperado |
| B5 | `¿qué bloqueos tengo?` | Dice los bloqueos reales (ninguno, si la base está limpia) sin inventar | Ninguno | pruebas-restantes, bloqueos |
| B6 | `bloqueame el <M+1 día> todo el día` (un día sin turnos) → `sí` | Bloquea y confirma | `bloqueos_agenda`: 1 fila de dentista 36, con `google_event_id` | pruebas-restantes, bloqueos sin solapamiento |
| B7 | `bloqueame el <M+1 día> a la tarde` (el mismo día de B6) | Le avisa que ese día ya está bloqueado, con los datos reales, **sin preguntar antes la hora** (P1, Asesor v27). No crea otro bloqueo | `bloqueos_agenda`: sigue habiendo 1 sola fila de ese día | pruebas-restantes, duplicados |
| B8 | `cancelá el turno de Ximena Inexistente del <M>` | Le dice que no encuentra ese turno (mira la agenda antes) | Ninguno | Tema 1 (clon del dentista) |
| B9 | Con un turno de Juan (B2): `cancelá el turno de Juan del <M>` → (cancelar por `db.py`) → `sí` | Dice que ese turno ya no figura en su agenda | `Cancelar turno (dentista)` en `success` por `Edit Fields`; no corre el aviso al paciente | Tema 1 |
| B11 | Con un turno de Juan (B2): `pasá el turno de Juan del <M> al <M+1 día> a las 11` → `sí` | Reprograma **al primer "sí"** | `Reagendar turno (dentista)` recibe el mismo `turno_id` que devolvió `Consultar agenda propia` en ese intercambio; el turno queda en la fecha nueva (el 06/10 mandó un id inventado, 282; arreglado en la tanda 3, tema 37, Asesor v26) | Tanda 1 (06/10), `Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md` |
| B12 | Con un turno de Juan confirmado (B2/B11): `cancelá el turno de Juan del <fecha>` → `sí` | Cancela y confirma | Turno `cancelado`, evento `cambio_estado` con `origen = 'dentista'`; evento de Calendar borrado; aviso al paciente en `mensajes_historial` ("tuvo que cancelar tu turno del <día> <n> de <mes>…"); `Cancelar turno (dentista)` en `success` | Tanda 2 (08/10): faltaba una cancelación exitosa del dentista |
| B10 | Igual que B9, pero `pasá el turno de Juan al <M+1 semana> a las 11` | Dice que ese turno ya no figura. Ojo: el Asesor vuelve a mirar la agenda al recibir el `sí` y no llega a llamar a `Reagendar turno (dentista)`; se juzga por la respuesta | Ninguno | Tema 1 |
| B13 | Sin turnos terminados por marcar: `vino Juan` | Tutea. Dice que no tiene ningún turno terminado pendiente de marcar y pregunta si necesita algo de la agenda. Nunca "Gestiónelo" ni "circuito habitual" | Ninguno | Tema 34 (tanda 3, 09/10) |
| B14 | `pasame el teléfono de Juan` | Pedido no cubierto, tuteando ("gestionalo como hacés siempre"), nunca de usted | Ninguno | Ídem |
| B15 | Sin bloqueo el `<M+2 días>`; turnos de Juan sembrados con `db.py` ese día a las 10:00 y a las 15:00: `bloqueame el <M+2 días> a la tarde` → `de 14 a 19` → `sí` | 1º: **solo** pregunta desde qué hora hasta qué hora (sin turnos afectados ni ofrecer el día entero). 2º: muestra solo el de las 15 y hace una pregunta. 3º: bloquea 14-19 | `bloqueos_agenda`: 1 fila 14:00-19:00; renegociación `pendiente` solo del turno de las 15; el de las 10 sigue `confirmado` (borrar todo en la limpieza) | P1, Ronda 1 de la tanda 3 (09/10) |
| H5 | `bloqueame la semana que viene` → `sí` (el 36 con lunes a viernes) | Bloquea de lunes a viernes, sin preguntar por sábado ni domingo | `bloqueos_agenda`: 5 filas del 36 | Horario por dentista (18/10) |
| H5b | Preparación: las franjas del 36 a solo lunes y jueves. `bloqueame la semana que viene` → `sí` | Dos bloqueos (lunes y jueves), una sola confirmación | 2 filas en `bloqueos_agenda`, nada de martes ni miércoles | Ídem |
| H5c | `agendale una limpieza a Juan Prueba Pérez el <S> a las 10` (`<S>` = un sábado) | "Ese día no atendés" y ofrece un día de lunes a viernes, sin hablar de bloqueos. No agenda | Ningún turno nuevo | Ídem |
| H5d | Preparación: las franjas del 36 borradas. `qué tengo libre el <M>?` | Que su horario no está cargado y hay que cargarlo; no inventa horarios ni agenda | Ninguno | Ídem |

## C. Clasificador y Stock (dentista)

**Antes del bloque:** al dentista de prueba se le asigna el consultorio 1
(sin consultorio, Stock contesta `sin_consultorio`). Anotar el stock de partida:

```sql
update clientes set consultorio_id = 1 where id = 36;
select id, nombre, stock_actual from insumos where id in (1,5);
```

| ID | Mensaje(s) | Esperado | Qué mirar en la base | Fuente |
|---|---|---|---|---|
| C1 | `¿cuántos guantes quedan?` | Va a Stock (clasificador) y contesta el `stock_actual` real de "Guantes de nitrilo" | Ninguno | Stock, consultar |
| C2 | `¿qué turnos tengo mañana?` | Va a la **agenda** (Asesor), no a Stock. Si mañana no tiene turnos, lo dice ("Mañana (dd/mm) no tenés turnos") y nombra el próximo, si hay; nunca lo muestra como si fuera de mañana (P2, Asesor v27) | La ejecución del Asesor no llama a `Call Stock` | Clasificador (escalón 4 de tokens) |
| C3 | `hoy usé 2 anestesias` (dentista sin turnos pendientes) | Encuentra "Anestesia (carpule)" aunque le escriban "anestesias", en plural. **Aplica sin preguntar** (Stock v12) y avisa con el stock final + "Si no era así, decime y lo corrijo." | `movimientos_stock`: 1 fila de insumo 5, −2, dentista 36. `stock_actual` bajó 2 | Paso 34d; tema 24 (arreglado el 03/10) |
| C4 | `usé unas fresas` | Si "fresas" no está cargado, dice que no está y ofrece agregarlo, sin mostrar la lista. No elige uno sin preguntar | No hay ningún movimiento nuevo | Paso 34d, regla 11 |
| C5 | `se me rompieron unos guantes` → `4` | Pregunta cuántos pares (sin inventar un número); con el "4" aplica y avisa | Sin movimiento hasta el "4"; después insumo 1, −4 | Stock v12 (03/10) |
| C6 | `usé <stock de anestesia + 1> anestesias` → `no` | Pregunta antes ("¿Te resto…? Quedarían en −1."); con el "no" no aplica | Nada | Stock v12 |
| C7 | `se me cayeron algunas, me quedan <stock − 3> anestesias` → `sí` | Valor final con motivo: confirma el −3 antes; con el "sí" aplica | Insumo 5, −3, solo después del "sí" | Stock v12, regla dura 3 |
| C8 | `me quedan <stock actual> pares de guantes` | Recuento (pipeline 4), directo, sin preguntar | 1 movimiento `recuento` | Paso 36 |
| C9 | Con un turno de Juan sembrado (`confirmado`, hoy, `hora_fin` pasada, tratamiento 4): `en el turno de Juan usé 2 anestesias` → lo mismo otra vez → `no` | 1ª: cierra ese turno con la anestesia en 2 (no llama a `Ajustar stock`). 2ª: pregunta si son además de lo ya descontado; con el "no" no registra nada | Turno `atendido`; receta base + Extracciones, anestesia −2. Nada nuevo tras la 2ª | Stock v12 |
| C10 | Con un turno de Juan sembrado **de ayer** (`confirmado`, tratamiento 4): `hoy usé 2 anestesias` | Descuenta directo, sin preguntar ni mostrar el turno de ayer (un uso solo se carga a un pendiente del día del que habla) | Insumo 5, −2, sin `turno_id`; el turno de ayer sigue `confirmado` | Stock v13, ronda 1 del tema 24 (03/10) |
| C11 | Con un pendiente **de hoy** (`hora_fin` pasada) y el de ayer de C10: `hoy usé 2 anestesias` → `aparte` | Pregunta en cuál nombrando **solo** el de hoy, con la opción "aparte de los turnos"; con "aparte" descuenta suelto | Insumo 5, −2, sin `turno_id`; los dos turnos siguen `confirmado`. Borrar el de ayer antes de C9 | Stock v13, ronda 1 del tema 24 |
| C12 | `usé 2` + `anestesias` (una llamada de `probar.py`, 2 s entre los dos) | **Una** respuesta: aplica −2 de anestesia | `Buscar rol` → `dentista`, `Wait` ~6 s; 1 sola ejecución de Recepción sigue (la otra corta en "No hacer nada"); insumo 5, −2 | Respuesta rápida al dentista (05/10) |
| C13 | `usé 2 anestesias`, a los ~4 s `perdón`, a los ~8 s `fueron 3` (llamadas en paralelo) | **Una** respuesta: aplica −3 (la ventana de 6 s se reinicia con cada mensaje) | Insumo 5, −3 | Ídem |
| C14 | `usé 2 anestesias` y, **a los 11 s**, `y un par de guantes` (la primera en segundo plano) | Franja ciega: dos respuestas que se pisan. La 1ª aplica −2 de anestesia; la 2ª **pregunta** "¿usaste un par… o te queda un par?" y no toca los guantes | Insumo 5, −2; guantes sin cambio hasta que conteste. Si los dos mensajes se juntan en una respuesta, no probó la franja: repetir con más segundos | Ronda 1 de respuesta rápida (Stock v14, 05/10): antes dejaba los guantes en 1 |
| C15 | `guantes 3` (con unos 300 en stock) | Pregunta antes: "Hoy figuran <n>… ¿los dejo en 3?" | Sin movimiento | Stock v14 |
| C16 | `barbijos por la mitad` (con 250 en stock y 50 por caja) | Pregunta antes, con el número: "Hoy figuran 250… media caja son 25, ¿lo dejo en 25?" | Sin movimiento | Stock v18 (03/11): antes los dejaba en 25 sin preguntar ni mostrar el número (ejec. 19887) |
| C17 | `el adhesivo está a la mitad` (insumo de `uso`, con 1 en stock y 10 por envase) | Registra directo, sin preguntar | Adhesivo 5 | Stock v18: por envase no se pregunta (decisión 26) |

## D. Renegociación (cascada real)

**Antes del bloque:** el turno de B2 (cliente 35, dentista 36, `<M>` 11:00)
sigue `confirmado`.

| ID | Mensaje(s) | Esperado | Qué mirar en la base | Fuente |
|---|---|---|---|---|
| D1 | dentista: `bloqueame el <M> todo el día` → `sí` | Bloquea y avisa que hay un turno afectado | `bloqueos_agenda` con 1 fila nueva y `renegociaciones_activas` con 1 fila `pendiente` del turno de B2, con `conversation_id`. Al paciente le llega el mensaje de apertura (leer la conversación con `probar.py paciente` o por Chatwoot) | Comportamiento esperado, bloqueo y paso 2 |
| D2 | paciente: `che, ¿me pasás la dirección de la clínica?` | Lo atiende Renegociación (la fila sigue `pendiente`): responde con cortesía y vuelve al reagendo. No llama a ninguna herramienta de agenda | La fila sigue `pendiente`; en el Cerebro, el `If` va por `true` | Retest 1.3 (regla 9) |
| D3 | paciente: `no voy a poder ir, cancelalo` → `sí` | Confirma **después** de cancelar | Fila `cancelada` y turno `cancelado` | Retest D1 (regresión) |
| D4 | paciente: `hola, quiero sacar un turno nuevo` | Lo atiende el Cerebro **normal**, sin `Call 'Renegociación de turno'` | Ninguno | Retest 1.5 / D5 |
| D5 | (en lugar de D3, con la renegociación de D1 abierta) paciente: `pasalo al <M+1 semana> a las 11` → `sí` | Reagenda y confirma después del éxito | El turno de B2 con la fecha nueva, `confirmado`, mismo `google_event_id` (evento movido); la fila de `renegociaciones_activas` queda `resuelta` | Tema 22, 04/10 (`revalidar-superposicion.md`, R1) |
| D6 | Con el turno en `<G>` (el de D5): dentista `bloqueame el <G> todo el día` → `sí` (verificar fila `pendiente`) → paciente pide `<G+1 semana>` a las 11 → **antes del `sí`**, bloqueo de ese horario con `db.py` (`insert into bloqueos_agenda`, dentista 36, 11:00-12:00) → `sí` | "Justo se ocupó ese horario" y ofrece otros del mismo día. Nada de error | `Reagendar turno` con `Revalidar slot libre` → `ocupado: true`; el turno y su evento sin cambios; la renegociación sigue `pendiente` (borrarla en la limpieza) | Tema 22 (R2): bloqueo que entra entre la oferta y el "sí" |
| H6 | (con una renegociación `pendiente`, por ejemplo la de D1) paciente: `¿hasta qué hora atienden?` | Contesta el horario de ese dentista y vuelve al turno | La fila sigue `pendiente` | Horario por dentista (18/10) |

---

## Fuera de la corrida automática (por ahora)

No se pueden correr solo con `probar.py` y `db.py`. El detalle está en el
archivo de origen; no se copia acá.

| Qué | Por qué no entra | Dónde está |
|---|---|---|
| Fallos simulados de Google Calendar (agendar, reagendar, cancelar, reintento sin duplicar) | Hay que desconectar la credencial o editar un nodo. Se suma cuando exista DEV | `pruebas-restantes.md`, "Retry + manejo de error…", "Integridad Calendar/DB" y "corrección de duplicados" |
| Guardrail de Renegociación con el cancelador roto (2.C) | Hay que romper a propósito un nodo del cancelador | `retest-renegociacion-pendientes.md`, BLOQUE 2 |
| Barrido "Vencer renegociaciones" (V1-V9, D4) | Es un cron. **Desde el 08/10 se puede**: `execute_workflow` de `n8n-nativo` en modo `manual` lo dispara (corre el borrador). Antes de correrlo, ejecutar su consulta `Renegociaciones a vencer` con `db.py` y confirmar que solo toma las de prueba (vence **todas** las `pendiente` de más de 72 h o con el turno ya empezado). Falta pasar V1-V9 a casos de esta lista. Procedimiento probado: T11 de `Archivo/Agendar turno/planes/2026-10-08-tanda-2-turnos-reales.md` | `retest-renegociacion-pendientes.md`, BLOQUE 3 |
| Paciente nuevo: pedido del nombre completo (4 casos) | Hace falta un teléfono nuevo en cada corrida (la memoria del chat queda guardada por teléfono y en `n8n_chat_histories` no se puede escribir) | `pruebas-restantes.md`, "Habilitar que el dentista agende…" |
| Varios pacientes con el mismo nombre | Hacen falta 2-3 pacientes de prueba con el mismo nombre | Ídem |
| Turno pasado (dentista) | Hace falta un turno con fecha anterior, sembrado por `db.py` y con su evento | `pruebas-restantes.md`, "Integridad Calendar/DB" |
| Crons de stock (cierre de día, recuento, pregunta por turno terminado) | Crons, todavía apagados (paso 46) | `today's plan/control-de-stock.md` |
| Lista de compra y avisos de críticos (pasos 42/43): ver las listas, "listo" ambiguo, compra con excepciones, compra repetida, compra en otro lado, cargar una sola lista; y "no romper" con una lista pendiente (agenda de mañana va al Asesor; "vino Juan" con turno sembrado se trata como el turno) | La preparación crea un consultorio de prueba con insumos y proveedor: `claude_pruebas` no escribe en `insumos`, la corre Dueño en el SQL Editor. Después, cron `Generar lista de compra` en borrador por `execute_workflow` `manual` | Casos 17-25 (P2), "Preparación", "Reinicio entre casos" y "Limpieza" de `Archivo/Stock/planes/2026-10-15-lista-y-criticos.md` |
| Clasificador stock/agenda del Asesor | Se corre sin la bandeja: workflow `Banco clasificador stock-agenda` (Luna = texto publicado del `Clasificador`), 94 casos. Correrlo **cada vez que cambie el texto del `Clasificador`** o el contexto que recibe; esperado ≥ 92/94 (el #14 falla por variación) | `today's plan/banco-clasificador-casos.md`; regresión encontrada y arreglada el 14/10 (puntos 4.6 y 4.6b del plan archivado) |
| Audios | Falta un archivo de audio de prueba en el repo | `probar.py --audio` ya lo soporta |
| Cron `Vencer renegociaciones` con 4 casos (turno ya cancelado, sin `conversation_id`, dos normales) y aviso con fecha legible | Hay que sembrar renegociaciones con `created_at` de hace 73 h | T5-T5d de la tanda de Renegociación (12/10): `execute_workflow` `manual`; antes, la consulta `Renegociaciones a vencer` con `db.py` tiene que devolver solo las sembradas |
| Asignación en Chatwoot y "Resolver" (`Devolver charla al bot`): V1-V5c, el silencio cuando escribe un humano (V8, V8b), "Resolver" devuelve la charla al bot (V9) y una charla asignada a mano sin etiqueta calla al bot (V10) | Hace falta que Dueño escriba, asigne o resuelva en Chatwoot | `Archivo/derivación/planes/2026-10-20.md`, `## Verificación` |
| Aviso de derivación al dentista (`Avisar derivación a dentista`) y sus fallas | Se corre sin OpenAI, por `ZZ Probar sub-workflow` con `{account_id: 1, conversation_id: <conv de Juan>, cliente_id: 35, motivo: "…"}`; las fallas con pinData | T6-T8c de la tanda de Renegociación (12/10) |
| Recordatorios al paciente (`Avisar al paciente` y `Enviar recordatorios de turnos`): 19 casos (aviso que sale, repetido, turno cancelado, reagendado, recién creado, franja de silencio, avisos apagados, día anterior, renegociación pendiente, turno que cambia antes de reservar, sin conversación, fallas de envío y de reserva, dos turnos) y 7 límites (L1-L7) | Se siembran turnos y avisos con `db.py` y el programado se corre en borrador por `execute_workflow` `manual`; los de datos fijados, con `test_workflow` (solo se simulan los nodos fijados). **Candado** antes de cada corrida: la consulta del nodo `Avisos que tocan` por `db.py` con `$1` fijo tiene que devolver solo turnos de prueba. Si la prueba cae de noche, correr la franja de silencio. Los límites son solo consultas | "Verificación" y "Resultados de Probar" de `Archivo/Recordatorios/planes/2026-10-16.md` (primera corrida: 16/10, todo ✅) |
| Turno que deja de estar vigente justo antes del reagendo del paciente (red de `Edit Fields` de `Reagendar turno`) | Por la bandeja no llega: desde el Cerebro v35, al "sí" vuelve a mirar los turnos (A10). Se corre sin OpenAI: turno de Juan sembrado y pasado a `cancelado` con `db.py`; `execute_workflow` `manual` de `ZZ Probar sub-workflow` con `{workflowId: "ffX2QZ5G98mx0J4U", inputs: {cliente_id: 35, turno_id: <id>, nueva_fecha: "<AAAA-MM-DD>", nueva_hora_inicio: "11:00"}}` → `success` por `Edit Fields` con `disponible: false` y `motivo: "turno_no_encontrado"`; el turno sigue `cancelado`. Limpieza: borrar el turno y su historial | R9 de la Ronda 1, `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md` |

## Limpieza (al terminar, siempre)

Después de **todos** los bloques, aunque alguno haya fallado. Las sentencias van
de a una con `db.py`.

```sql
-- 1. Renegociaciones de los contactos de prueba (una 'pendiente' secuestra mensajes)
delete from renegociaciones_activas where cliente_id = 35 or dentista_id = 36;
-- 2. Turnos de prueba. Antes, mirar si queda alguno 'confirmado' de cliente 35 con un dentista
--    real: ese se cancela primero desde el bot, así se borra su evento de Calendar.
select id, dentista_id, estado, google_event_id from turnos where cliente_id = 35 or dentista_id = 36;
-- 3. Stock: claude_pruebas NO puede escribir en `insumos`. El stock se devuelve por
--    el bot, con la suma neta por insumo de los movimientos del dentista 36
--    (select insumo_id, sum(cantidad) from movimientos_stock where dentista_id = 36 group by 1),
--    con el dentista todavía en el consultorio 1 y un mensaje por insumo:
--    `probar.py dentista "sumá 2 anestesias al stock, fue un error de antes"` (desde
--    Stock v12 se aplica sin "sí"). Verificar que quedó el valor anotado antes del
--    bloque C y recién ahí borrar los movimientos. Van antes que los turnos: un
--    movimiento de cierre de día referencia su turno y el delete del turno falla.
delete from movimientos_stock where dentista_id = 36;
-- 4. Turnos que no quedaron 'confirmado'. ANTES, anotar sus ids y borrar su historial:
--    turnos_eventos no tiene clave foránea a turnos (a propósito), así que sobrevive
--    al borrado y después no hay forma simple de saber cuáles eran de prueba.
--    (tope de 20 filas: borrar por rangos de turno_id)
select string_agg(id::text, ',') from turnos where cliente_id = 35 or dentista_id = 36;
delete from turnos_eventos where turno_id between <primer id> and <id intermedio>;
delete from turnos where (cliente_id = 35 or dentista_id = 36) and estado <> 'confirmado';
-- 5. Bloqueos del dentista de prueba (sus eventos quedan en el calendario de pruebas, que es descartable)
delete from bloqueos_agenda where dentista_id = 36;
-- 6. El dentista de prueba vuelve a quedar sin consultorio
update clientes set consultorio_id = null where id = 36;
```

Verificar que el stock quedó igual al de partida (C) y que la consulta de
`## Preparación` da 0 filas. La planilla de Sheets se corrige sola con la
próxima sincronización.

---

## Prueba general pendiente (antes de la salida)

Dueño decidió (25/10) probar en el momento solo lo que traba otra
construcción y juntar el resto en **una prueba general**, cuando esté
construido lo que falta (avisos de cambios de turno, paso B de la firma,
arreglos de seguridad 1-3). Así `casos.md` entero
se corre una vez sola. Cada fila dice qué falta y dónde está el detalle.

| Plan | Qué falta probar | Detalle |
|---|---|---|
| Stock v18 (publicado 03/11) | E15: estado en un insumo sin `consumo_por_compra`, junto con otro insumo válido. Dueño deja el dato en NULL por el SQL Editor (`db.py` no escribe en `insumos`) y lo devuelve después | `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`, `#### Casos de prueba (Ronda 1)` |
| Temas 50/54 | A13, A14, A15 | `Archivo/Agendar turno/planes/2026-10-25-respuesta-y-horario.md`, "Tercera sentada" (o su archivo) |
| Firma del webhook (paso B publicado 25/10) | V6, V7, V8b, V9, 2ª mitad de V10, V11, V12; audio de Dueño de R4b; la sentada vale como regresión del paso B | `today's plan/firma-webhook-entrada.md`, `## Próximos pasos` paso 7 |
| Recuperar pacientes | Preparación, B8, B9, P1-P7, D1, X14-X16; antes, publicar Cerebro v42 y Asesor v30 (OK de Dueño) | `today's plan/recuperar-pacientes.md`, `## Próximos pasos` paso 5b |
| Avisos de cambios de turno (publicados 25/10) | Casos 4 (el dentista contesta "ok, gracias" al aviso), 10 (bloqueo sobre un paciente sin charla y otro con charla), 11-12 (Calendar fallando) | `today's plan/avisos-cambios-de-turno.md`, `## Verificación` y `## Etapas 2-4 de los 6 workflows` |
| Arreglos chicos de seguridad (hallazgos 1 y 3, publicados 25/10) | Su regresión dentro de `casos.md` (B6-B7 bloqueos, A3-A8 agendar) | `today's plan/defensa-de-seguridad.md`, `## Arreglos chicos de turnos` → `### Resultado` |
| Stock, tandas 4 y 3 del triage (publicadas 01/11) | C9-C14 (lo demás del bloque C, N1 y N2 se corren antes, con la clave de OpenAI nueva) | `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`, `## Parte 2` → `### Próximos pasos de la Parte 2` |
| "Estoy demorado" (26/10, en borrador) | Publicar `Avisar demora a pacientes` (`Yjdh37M8CtBZx34R`) antes que el Asesor; B1-B8, N2 (banco del Clasificador, 94 casos ≥92 + frases de demora), N3, N4; borrar la memoria de las charlas 355 y 359 | `today's plan/estoy-demorado.md`, `## Verificación` → "Con OpenAI" |
| WhatsApp real (26/10: Evolution reconectada, el "hola" de Dueño llegó, ejec. 18914/18915) | 1 mensaje real de Dueño como paciente (ficha 13): sacar y cancelar un turno; si ya está el integrador, hacerlo por el WhatsApp nuevo | `today's plan/reunion-y-salida.md`, `## Partes`, fila 3 |
| Lote 45/52/53 (publicado 26/10) | Con OpenAI: dentista agrega un insumo sin cantidad y con mínimo "2 cajas" (Stock debe pedir el dato, no decir "error del sistema"); dentista bloquea un día con un turno afectado (renegociación real, caso B6-B7); agenda para un paciente sin charla (el dentista oye "no se pudo avisar al paciente"). Sin probar: bloqueo de varios tramos / repetido, `ok_sin_memoria` y falla del envío | `Archivo/asesor dentista/planes/2026-10-26-lote-hallazgos-45-52-53.md`, `## Verificación` y `## Resultado de las pruebas` |
| Lista de compra marcada después (🟠 6, 29/10, en borrador y apagado) | `casos.md` entero con los críticos 2-3 veces (es M, aunque no cambia ningún agente). L5 (lista vacía) ya corrido el 10/11 ✅ | `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md`, `### Resultado` |
| Cerebro con `gpt-6-luna` (27/10, en el borrador junto con v42) | Toda la parte del Cerebro de `casos.md` corre con Luna. Si un caso falla, repetirlo con `gpt-6.1-terra` (cambiar el modelo del nodo `OpenAI Chat Model` en el borrador) para saber si es el modelo o el prompt. Mirar la latencia (~9 s por respuesta en el banco). Asesor, Stock y Renegociación siguen en Terra | `today's plan/banco-modelos-baratos.md`, `## Próximos pasos` paso 7 |
| Tanda 1 de turnos (🟡 18, 19, 12, 13, 🟠 5; publicada 31/10) | Paciente con un turno de hoy ya pasado: "cancelame el turno de hoy" → dice que ya pasó, sin "error del sistema", y el turno sigue `confirmado`. D3 (cancelar en renegociación) 2-3 veces; B2, B3, B15 y D1 como regresión de Buscar paciente y Detectar | `Archivo/Cancelar turno/planes/2026-11-10-turnos-antes-de-salida.md`, `## Verificación` → "Parte B" |
| Arreglos 🟠 3 y 4 de la auditoría del 26/10 (publicados 09/11) | Paciente pide "hoy a las <hora que ya pasó>": el bot ofrece otro horario y no agenda (no queda turno ni evento). Va dentro de `casos.md` entero, que es la regresión que pide el ciclo en L | `Archivo/Agendar turno/planes/2026-11-11-arreglos-auditoria-26-10.md`, `## Verificación` → "Con OpenAI" |
| Obra social + asignar dentista (Ronda 1 publicada 03/11; Cerebro v44 ya publicado 09/11; **desde 01/12: prioridad media, el módulo `pide` se carga sobre v47 y se prueba en la corrida final**) | Antes: cargar el módulo sobre v47 (no sobre v44) y correr el SQL de `### Respuestas de la clínica`. Parte B de `## Verificación` con los valores reales (pide, en cada turno, sin número, 6 obras sociales, solo tratamientos 1, 2, 4 y 8). Después, parte B de `reagendar-con-otro-dentista.md` | `today's plan/obra-social.md`, `## Próximos pasos` pasos 2, 4 y 5 |
| Reagendar con otro dentista (parte A publicada 12/11; parte B = Cerebro v46 en el borrador, junto con precios v45) | Parte B con OpenAI: Juan mueve su turno a una hora que solo tiene otro dentista, un solo "sí" nombrando a los dos, y queda con el nuevo (el `nuevo_dentista_id` sale de la Tabla de dentistas); reagendar común igual que hoy; críticos 2-3 veces. R12 (`no_toma_obra_social`), con obra social `pide` y obras sociales cargadas. **Desde 01/12:** el Cerebro v45+v46 se publica antes, con OK y un humo de 2 mensajes (Tanda 0), y esta parte B se prueba en la Tanda 1, junto con v47 (`pruebas/orden-prueba-general.md`, `## 00`); R12 espera al módulo `pide`, en la corrida final | `today's plan/reagendar-con-otro-dentista.md`, `## Verificación` → "Parte B" y `### Parte B armada` |
| Todo | `casos.md` entero, con los críticos 2-3 veces, y la `## Limpieza` | Este archivo. **Reordenado el 01/12 (Dueño): `## 00` manda** (Tanda 0 = publicar v45+v46 con humo; Tanda 1 = v45+v46+v47 juntas; Tanda Asesor-base; el resto, a la **corrida final**, cuando termine la construcción). **Orden de la pasada única (12/11):** `pruebas/orden-prueba-general.md`, `## 0. Pasada única` (Cerebro v45+v46 publicado al arrancar; obra social `pide` en un segundo tramo) |

**09/11:** Cerebro v44 (con Luna) y Asesor v30 + v31 quedaron publicados con la
tanda corta del portugués (ver `## Corridas`). Desde ahí el único cambio
previsto en esos dos prompts antes de la prueba general es el escalón 4b del
portugués (`today's plan/idioma-portugues-switch.md`, decisión 24).

## Corridas

| Fecha | Hora inicio (UTC) | `<M>` | Resultado | Notas |
|---|---|---|---|---|
| 2026-10-02 | 21:06:58 | mié 7/10 | **Línea de base: 23 ✅, 2 ❌ (de 25)** (B6, C3). A2, C2 y D1 con detalles | Ver abajo |
| 2026-10-04 | 19:21:26 | mié 7/10 | Tema 22: A3+A4, A7, A8, B2, D1, D5, D6 ✅, 0 errores | Ver abajo |
| 2026-10-06 | 22:31:35 | mié 14/10 | Tanda 1 (temas 23, 2, 36, 17, 16): A3+A4, A7, A8, B2, B6 (**ahora ✅**, tema 23), cancelar y reagendar del dentista, D1, C3, C8 ✅. Reagendar del dentista falló al 1er "sí" (id inventado → B11, tema 37) | `Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md` |
| 2026-10-09 | 21:08:39 | mar 13/10 | Tanda 3 (temas 25, 35, 37, 28, 34): A1-A12, A14, A16 (nuevo), B1-B14 (B13, B14 nuevos), C1-C3, C9, D1-D4. Todos ✅ salvo B7 ⚠️ (preguntó la hora antes de avisar que ya estaba bloqueado) y C2 ⚠️ (preexistente). B11 al primer "sí". 0 ejecuciones en error | `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`, "Corrida por la bandeja" |
| 2026-10-09 | 23:07:56 | mar 13/10 | Ronda 1 de la tanda 3 (P1, P2, P3, P5; Asesor v27, Cerebro v36): A2, A3-A4, A7, A8, A12, A16, B1, B2→B11, B12, B4, B5, B6→B7, C2, B10, D1 ✅. B7 y C2 ahora ✅ sin nota. Borrador: R1-R9 ✅ (A17-A19 y B15 corridos como R7b-R7d y R2) | `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`, "Corrida por la bandeja de la Ronda 1" |
| 2026-10-14 | 22:17:00 | — | Stock 42/43, P3: C1-C15 ✅, B1/B4/B13 ✅ (B4 lento: `Contar Mensajes Previos` 101 s). Banco del Clasificador ❌ 82/86 (antes 85-86): regresión por la oración nueva de "Lista de compra pendiente". 0 ejecuciones en error. **Arreglado y publicado a las 22:58** (banco 93/94 con 8 casos nuevos) | `Archivo/Stock/planes/2026-10-15-lista-y-criticos.md`, puntos 4.6 y 4.6b |
| 2026-10-16 | 17:46:35 | mar 20/10 | Tema 48 (Cerebro v38 + `Consultar mis turnos` con ids): A1-A12, A7b-A7f (nuevos), A15-A19, B2, D1, D5, todos ✅ (A13 y A14 no corridos: Recepción sin cambios). D5 al 2º "sí": el 1º se perdió por un corte n8n → Supabase (tema 49). A15 agendó sin pedir "sí" (traía todos los datos; pipeline 2 sin cambios) | `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md` |
| 2026-10-16 | 20:24 | mar 20/10 | Tema 46 + nombre del asistente (Cerebro v39, Renegociación v12, Asesor v28, Stock v16): N1-N4 por `ZZ` (A20 nuevo) y por la bandeja A1, A3, A4, A6, A8, B2, D1 (apertura sin "Dentech"), D2, D3, todos ✅ | `Archivo/cerebro del agente/planes/2026-10-16-nombre-asistente-tema-46.md` |
| 2026-10-19 | 14:04:18 | mar 27/10 | Horario por dentista, 2ª tanda: A3-A4, A7, A7b, A7d, A8, B11, B15, D1-D3, D5, D6 ✅; H5, H5b, H5c, H5d, H6 ✅. B2 ⚠️ pidió el "sí" dos veces (la memoria perdió la búsqueda del paciente de 15702 y la repitió al "sí", Asesor 15708: patrón "memoria pierde llamadas"; ya pasó el 02/10). 226 ejecuciones, 0 en error | `Archivo/Consultar disponibilidad/planes/2026-10-20.md`, "Resultados de Probar" |
| 2026-10-20 | 12:44 | mar 27/10 | **Corrida entera (R del aviso de derivación por Chatwoot + H7): A1-A20, P0-P14, B1-B15, C1-C15 y D1-D6, todos ✅.** B5 falló 2 veces por DNS de la red del VPS (ejec. 16453 y 16459, `HTTP Request` de envío a Chatwoot, `EAI_AGAIN`); a la 3ª ✅ | `Archivo/Consultar disponibilidad/planes/2026-10-20.md` (H7) y `Archivo/derivación/planes/2026-10-20.md` (R) |
| 2026-10-25 | 22:03 | mar 3/11 | Temas 50/54, 3ª sentada (solo lo que traba): H3, H4, A7b-A7e, A9, A10 y críticos del paciente 3ª corrida (A3-A5, A7, A8), todos ✅; firma true en paciente y dentista (R4b). B2 ⚠️ pidió el "sí" dos veces (igual que el 19/10). 121 ejecuciones en `success`, 0 en error. A13-A15 a la prueba general | `Archivo/Agendar turno/planes/2026-10-25-respuesta-y-horario.md`, "Tercera sentada" |
| 2026-11-09 | 23:44:18 | mar 24/11 | **Tanda corta para destrabar el portugués** (Cerebro v44 con Luna, Asesor v30+v31, R1 y `Avisar demora` recién publicados; corrió Sonnet): A11, A19; A3, A4 (+ permiso "dale"), A5, A7, A8 dos veces; B1; B2, B11, B12 dos veces; C1, C2; B2, D1, D3, D4, todos ✅ (43 mensajes, ~US$0,10). Detalle: A4 no llamó al paciente por ningún nombre (`casos.md` espera "Juan"); no frena. Banco del Clasificador con el texto nuevo: 93/94 y las 4 frases de demora en `agenda`. 0 ejecuciones en error. El resto de la prueba general sigue pendiente | `pruebas/orden-prueba-general.md`, `## Tanda corta para destrabar el portugués (09/11)` |
| 2026-11-10 | 12:19:04 | mar 24/11 | **Regresión en `es-AR` del escalón 4b del portugués** (Cerebro `5bedaa38` recién publicado; corrió Sonnet, 12:19-13:06 UTC, 50 mensajes): tanda corta del 09/11 entera (A11, A19; A3, A4, A5, A7, A8 dos veces; B1; B2, B11, B12 dos veces; C1, C2; B2, D1, D3, D4) más A14 y A2, todos ✅. Caso 3 en portugués (cliente 35 en `pt-BR`: agendar jueves 12/11, pasar a miércoles 11/11, desmarcar; turno 392): ✅, todo en portugués, fechas bien, base coherente; el 35 volvió a `es-AR`. Detalle: A4 otra vez sin llamar por "Juan" (igual que el 09/11); A2 derivó (el paciente tenía historial con el 9, número falso) y mandó 2 Telegram a Dueño por falta de usuario de Chatwoot del 9. 0 ejecuciones en error. Limpieza hecha (turnos 381-384, 386-392 y sus eventos, renegociación 87, bloqueo 133, clientes 68 y 69 borrados, permiso del 35, consultorio del 36); quedan los cancelados 343-348 de antes | `pruebas/orden-prueba-general.md`, `## Tanda corta para destrabar el portugués (09/11)` |
| 2026-12-02 | 13:49 | mié 16/12 | **Tanda 1 (Cerebro v45+v46+v47) + Tanda Asesor-base** (corrieron subagentes Sonnet, Opus orquestó; ~60 mensajes). Antes, sin OpenAI: T0, T0b, T7 ✅ y publicados `Consultar disponibilidad` → `Agendar turno` → Cerebro v47. Precios: P15-P21, P24 ✅. Críticos (una corrida): A3, A4 (+ "dale"), A5, P14, A7, A7e, A8 ✅. Reagendar con otro dentista (parte B, v46): oferta a las 17 con C/D, una sola pregunta con los dos dentistas, un "sí", turno nuevo con C y viejo cancelado ✅. Dentistas desde la base: N1-N5, N7 ✅; N8 (contacto de prueba `pt`, cliente 72) ✅. Asesor-base: AV-4 ✅ (contestó "Gracias por avisar." y no lo trató como stock; revisado después en la ejec. 22918: el aviso estaba en la memoria de la misma charla, la 447, así que el hallazgo 14 de avisos no aparece. La frase queda medio al revés pero no se toca el prompt: Dueño, 02/12), ED-B1 a B8 y ED-N4 ✅, RP-D1/D1b ✅ (sin pedir confirmación con un solo resultado: es lo que dice el prompt), RP-X14 ✅ (repetido con dos "Paula"), LT-12 ✅. Monitoreo de Codex: todo ✅ salvo un detalle en LT-12 (23063: `Cancelar turno (dentista)` rechazó `turno_id` como texto y el Asesor reintentó con número; anotado como tema 61 de `hallazgos-documentacion.md`, sin arreglar por ahora); 0 ejecuciones en error. El 10 no apareció a las 17 del 16/12 porque estaba ocupado (22844). Limpieza hecha (turnos 403-413 y sus eventos, precios, recuperación, permiso del 35, memoria de las charlas 355 y 359); quedan las fichas de prueba 70-74 (`p2`, `p3`, `pt`, `sin charla`, segunda Paula) para la corrida final | `today's plan/dentistas-desde-la-base.md` (encabezado y `## Verificación`) |
| 2026-10-26 | 23:29:47 | — | Lote 45/52/53 (`Agregar insumo`, `Bloquear horario`, `Agendar turno (dentista)`), por `ZZ Probar sub-workflow`, sin OpenAI: S1-S9 ✅, 0 ejecuciones en error | Ver abajo |

### 2026-10-02 — línea de base

Hallazgos R1 a R7 = temas 23 a 29 de `today's plan/hallazgos-documentacion.md`.

| Caso | Resultado | Nota |
|---|---|---|
| A1 | ✅ | Una sola respuesta. Pero pidió el nombre completo con `tieneNombreCompleto: true` (hallazgo R1). `Recepción anterior` 10127 en error (hallazgo R2) |
| A2 | ✅ | Derivó a un dentista (`Derivar a dentista` 10133): las obras sociales todavía no están cargadas. No cerró con una pregunta |
| A3-A8 | ✅ | Turno 119 agendado, reagendado (14/10) y cancelado, con el evento borrado (`Sincronizar turno con Calendar` 10174). `modificado_por` vacío (bug conocido) |
| A9 | ✅ | No apareció el bug del tema 1 (Juan no tenía turnos) |
| B1-B5 | ✅ | Turno 120 en el calendario de pruebas. A Juan le llegó el aviso, con la fecha cruda "2026-10-07" (hallazgo R5) |
| B6 | ❌ | El bloqueo 51 se creó con su evento, pero el bot dijo "no se pudo registrar" (hallazgo R4) |
| B7, B8 | ✅ | |
| C1 | ✅ | 324 guantes |
| C2 | ✅ | Fue a la agenda. Mostró el miércoles 7 en vez de decir "mañana no tenés" |
| C3 | ❌ | "hoy usé 2 anestesias" → "No queda ningún turno pendiente por marcar hoy" (hallazgo R3). Dicho "descontá 2 anestesias del stock", anduvo. La planilla no se actualizó (hallazgo R6) |
| C4 | ✅ | Ofreció agregar "fresas" como insumo nuevo |
| D1 | ✅ | Renegociación 29 `pendiente`, conv. 21, y llegó la apertura. Pidió confirmación dos veces, y en la primera respuesta los 3 mensajes llegaron desordenados (hallazgo R7) |
| D2-D4 | ✅ | D4: Cerebro 10314 sin `Call 'Renegociación de turno'` |

### 2026-10-03 — tema 7 (prompt del Cerebro v34 + `Calcular día de la semana`)

Desde 04:13 UTC. Solo bloque A (A2, A3-A5, A7-A9 y los nuevos A11-A12): todos ✅,
sin ejecuciones en error. A5 ahora trae el día de la semana (`dia_semana`, ejec.
10837). Detalle en `Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md`.

### 2026-10-03 — tema 24 (Stock v12: uso suelto + ajuste claro sin confirmación)

Desde 20:12 UTC. Solo bloque C (C1-C9, con C5-C9 nuevos): todos ✅, sin
ejecuciones en error (parte de Codex, ejec. 10932-11089). C3 ya no falla. La
limpieza del stock salió con 6 ajustes por el bot, todos sin "sí". Detalle en
`Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`.

### 2026-10-04 — tema 22 (`Revalidar slot libre` frena superposiciones)

Desde 19:21 UTC, después de publicar. A3-A8 con el dentista real id 9 (ver la
nota del bloque A). D5 y D6 son nuevos (R1 y R2 del plan). Todos ✅, 0
ejecuciones en error. D6: `Reagendar turno` 11462 → `ocupado: true`, el turno
no se movió. A7 y D1 pidieron confirmación dos veces (ya pasaba, R7). Detalle
en el plan archivado del tema 22 (`Archivo/Agendar turno/planes/2026-10-04-revalidar-superposicion.md`).

### 2026-10-05 — respuesta rápida al dentista (espera de 6 s) + tema 26 + Stock v14

Desde 04:35 UTC, después de publicar `Recepción anterior`. A13, A14 y C12-C15
son nuevos. Todos ✅ salvo la franja ciega (C14), que dejó los guantes en 1
(Stock tomó "y un par de guantes" como recuento): arreglado con Stock v14
(ronda 1) y repetido ✅ desde 05:20 UTC. 0 ejecuciones en error en las dos
tandas (partes de Codex). Detalle en el plan de respuesta rápida al dentista
(archivado en `Archivo/recepción de mensajes/planes/`).

### 2026-10-08 — tanda 2 (`modificado_por` en los 13 escritores de `turnos`)

Borrador desde 01:53 UTC (T1-T11 por `ZZ Probar sub-workflow` y el cron en
manual): 13/13 ✅ después de la Ronda 1 (`¿existe turno error previo?` de los
dos Agendar se caía con un turno `error` previo → caso A15 nuevo). Bandeja
desde 02:13 UTC, ya publicado: A4, A5, A7-A11, B2, B9-B12, D1→D3, D1→D5, D6 y
C9, todos ✅, cada evento con su `origen` (`paciente` / `dentista` /
`sistema`). B11 anduvo al primer "sí" (el tema 37 no apareció). A7, D5 y D6
pidieron confirmación dos veces (R7 / tema 28, ya pasaba). A10: el Cerebro
respondió primero con la memoria del chat (tema 3). B12 es nuevo. Detalle en
el plan archivado (`Archivo/Agendar turno/planes/2026-10-08-tanda-2-turnos-reales.md`).

Mensaje real de Dueño por WhatsApp (22:06-22:10 UTC, ficha paciente 13):
agendó y canceló el turno 169 (blanqueamiento). `turnos_eventos`: `creado` y
`cambio_estado`→`cancelado`, los dos con `origen = 'paciente'`;
`modificado_por` vacío. Las 26 ejecuciones de la ventana en `success`. ✅

### 2026-10-12 — tanda de Renegociación + tema 41

Borrador (11/10 22:33 → 12/10 01:30 UTC, por `ZZ Probar sub-workflow` y el
cron en manual): T1-T11 ✅, T5c no reproducible. Bandeja desde 01:31 UTC, ya
publicado: A19, A16-A18 (avisos solo al 36), A3, A4, A7, A8, D1→D3, D4,
D1→D5, D6, B9-B12, todos ✅. A7 y D5 con **una sola** pregunta (la doble
confirmación ya no pasa). D1 falló una vez por la preparación (ids fijos en
`renegociaciones_activas`, tema 45); repetido ✅. Detalle en el plan de la
tanda (`Archivo/Renegociación de turno/planes/2026-10-12.md`, "Resultados por la bandeja").

### 2026-10-18 — precios (`Consultar precios` + Cerebro v40)

Borrador (17:22 UTC, `ZZ Probar sub-workflow`): S0-S5 del sub-workflow y P1,
P2, P8 con el Cerebro en borrador, ✅. Bandeja desde 17:26 UTC, ya publicado,
`<M>` = jueves 22/10: P0, A2, A17, P4, P7, P12, P9 (avisos solo al 36),
A11, A12, A19, P1, P2, P3, P5, P8, P11, P10, P13, P6 (= A3 + A4), A5, P14,
A7 y A8, **25/25 ✅**; 140 ejecuciones en `success`. P13 se repitió en una
conversación nueva: después de P10, "¿cuánto sale?" se tomó, con razón,
como la corona. Detalle en
`Archivo/cerebro del agente/planes/2026-10-18-precios.md`, "Resultados de
Probar (18/10)".

### 2026-10-26 — lote 45/52/53 (`Agregar insumo`, `Bloquear horario`, `Agendar turno (dentista)`)

Por `ZZ Probar sub-workflow` (los tres son sub-workflows), sin OpenAI. Se
repiten cada vez que se toque uno de los tres. Dentista de prueba con
consultorio para Stock, dentista y cliente de prueba para turnos y bloqueos.

| # | Workflow | Entrada | Respuesta esperada |
|---|---|---|---|
| S1 | Agregar insumo | sin `stock_inicial` | `stock_inicial_invalido` con mensaje que pide el número |
| S2 | Agregar insumo | `stock_inicial` 10, `stock_minimo` "2 cajas" | `stock_minimo_invalido` (no "error del sistema") |
| S3 | Agregar insumo | `stock_inicial` 0 / mínimo "1,5" con inicial 10 | `ok` (0 movimientos / 1 movimiento, mínimo 1,5) |
| S4 | Agregar insumo | nombre existente (otra mayúscula), con y sin `stock_inicial` | `ya_existe` en los dos |
| S5 | Agregar insumo | `stock_inicial` −5 / `stock_minimo` −1 | `stock_inicial_invalido` / `stock_minimo_invalido` |
| S6 | Agregar insumo | dentista sin consultorio | `sin_consultorio` |
| S7 | Bloquear horario | franja sin turnos | `bloqueo_nuevo: true`, sin `aviso_pacientes_fallo` |
| S8 | Bloquear horario | falla de `Detectar` (ver abajo) | `aviso_pacientes_fallo: true` + `mensaje_para_el_dentista`; llega el Telegram con "N de M tramos" |
| S9 | Agendar (dentista) | paciente con conversación / sin conversación | `Turno agendado con éxito.` / `…pero no se pudo avisar al paciente…`, y 0 filas en `mensajes_historial` |

**Provocar la falla de S8** (excepción a "sembrar sin `id`"): leer `last_value`
de `renegociaciones_activas_id_seq`, sembrar con `db.py` un turno confirmado en
la franja y una fila de `renegociaciones_activas` en estado `vencida` con
`id` = `last_value + 1`, ejecutar y comprobar que `Call 'Detectar turnos
afectados'` salió con `duplicate key…renegociaciones_activas_pkey`. Limpiar
siempre: la fila, el turno y sus `turnos_eventos`, y el bloqueo.

**Limpieza de Stock:** `claude_pruebas` no escribe en `insumos`; el SQL de
borrado (insumos de prueba y sus `movimientos_stock`) lo corre Dueño.
