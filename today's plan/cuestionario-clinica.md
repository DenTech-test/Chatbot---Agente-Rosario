<!--
Cuestionario de datos para la CLÍNICA (pieza 0.7 de `manual-instalacion.md`).
Es el que nombra el paso 3 de `guia-instalacion-cliente.md`. Plantilla para
cualquier clínica: solo marcadores, nunca valores reales (regla de AGENTS.md).

Cómo se usa:
- La columna "Pregunta" es el texto que ve la clínica, sin jerga. Las columnas
  "Se carga en" y "Bloquea" son para el técnico y NO se muestran.
- Cada pregunta lleva en el formulario una casilla "no sé / depende".
- Para la clínica actual va precargado (decisión de Dueño, 12/10): donde dice
  "Precarga", se muestra lo que el sistema tiene hoy y la clínica corrige. Los
  valores salen de `config/datos-clinica.local.md` y de la base al armar el
  formulario; acá quedan como marcadores.
- La herramienta (Google Forms o página propia) se elige con el contenido
  cerrado (Dueño, 12/10).

Marcas de la columna "Bloquea":
- **Salida**: sin esto el asistente no puede atender pacientes reales.
- **Stock**: solo frena el arranque del control de insumos.
- **Después**: mejora algo, pero se puede salir sin esto.
- ⚙ = lo que usa la respuesta todavía no está construido; el plan está
  anotado en la sección "Lo que falta construir".

Historial:
- 2026-10-12: primera versión. Sale del cuestionario del 26/09 de la clínica
  actual (`plan maestro de mejora/3-info-necesaria-del-dueno.md`, sección 6,
  que nunca se mandó), puesto al día con lo construido después y con las
  decisiones de Dueño del 12/10: formulario precargado; el dentista contesta
  las derivaciones desde Chatwoot; el bot da precios; stock pasos 42 y 43 se
  construyen ya; recordatorios configurables. Principio: lo que la clínica
  elige ya está construido con parámetros, y su respuesta solo cambia valores.
- 2026-10-21: A9 nueva y B7 también alimenta la estimación del gasto de OpenAI
  (`costo-por-clinica.md`, escalón 3).
- 2026-10-22: D10 y D11 nuevas (recuperar pacientes, `recuperar-pacientes.md`).
-->

# Cuestionario de datos de {{NOMBRE_CLINICA}}

> **Texto de entrada para la clínica:**
> Con esto el asistente aprende cómo trabaja la clínica. Pueden contestarlo de
> a partes y entre varios. Si en algo la respuesta es "depende" o "no sé",
> márquenlo así: no pasa nada, lo vemos juntos. Donde ya hay algo escrito, es
> lo que sabemos hoy: corríjanlo si está mal.

## A. La clínica

| Id | Pregunta | Tipo | Se carga en | Bloquea |
|---|---|---|---|---|
| A1 | ¿Con qué nombre quieren que los vean los pacientes en WhatsApp? (WhatsApp lo tiene que aprobar; conviene que sea el nombre de la clínica tal cual lo conocen) | texto | Perfil de WhatsApp oficial (manual 2.9) y `{{NOMBRE_CLINICA}}` de los prompts | Salida |
| A1b | ¿Qué nombre de persona le ponen al asistente? Es el nombre con el que le hablan los dentistas. Con los pacientes no se presenta ni lo dice, salvo que le pregunten cómo se llama | texto | `{{NOMBRE_ASISTENTE}}` de los prompts (construido el 16/10, tema 46) | Salida |
| A2 | Dirección. **Precarga:** {{DIRECCION}}. ¿Cómo se llega? (entre qué calles, colectivos, alguna referencia) | corregir + texto | `{{DIRECCION}}` + FAQ del prompt del Cerebro | Salida |
| A3 | ¿Hay estacionamiento cerca? ¿Se puede entrar con silla de ruedas? ¿Hay ascensor o escaleras? | texto | FAQ del prompt del Cerebro | Después |
| A4 | ¿Qué teléfono puede dar el asistente si un paciente lo pide? ¿Hay uno de la clínica o cada dentista tiene el suyo? | opción (uno de la clínica / cada uno el suyo / ninguno) + texto | Prompt del Cerebro (hoy `[PENDIENTE]`) | Salida |
| A5 | ¿Cuántos sillones (consultorios) tienen, y qué dentistas atienden en cada uno? Si dos dentistas comparten sillón, el asistente nunca les da turno a la misma hora | tabla (sillón → dentistas) | `consultorios` + `clientes.consultorio_id` (el cruce de turnos por consultorio usa esto) | Salida |
| A6 | ¿Hay alguien que no sea dentista (recepción, administración) que tenga que ver la agenda o recibir avisos de pacientes? Nombre y email de Google | opción (sí / no) + tabla (nombre, email) | Invitaciones de Calendar y Chatwoot (manual 2.8 y 2.10); destinatarios de la pregunta D2 | Salida |
| A7 | **Obra social:** ¿trabajan con obras sociales? ¿Con cuáles? ¿Se la piden a todos o solo para algunos tratamientos? ¿Es necesaria para dar el turno? ¿Cambia según el dentista? | opción (sí / no) + lista + opción (a todos / a algunos tratamientos) + opción (necesaria / el turno se da igual) + opción (cambia / no cambia) | ⚙ `obra-social.md` (diseñado 26/10, sin construir): `obra_social_ajustes`, `obras_sociales`, `tratamientos.pide_obra_social` (opciones O1-O4) | Salida |
| A8 | Si piden la obra social, ¿para qué la usan? (facturación, autorización previa, otra cosa) ¿Necesitan el número de afiliado? Si el paciente ya la dio, ¿se la volvemos a confirmar en cada turno o cada tantos meses? | opción múltiple + texto + opción (número sí / no) + opción (cada turno / cada N meses) | ⚙ `obra-social.md`: `obra_social_ajustes.pide_numero` y `reconfirmar_dias` (opciones O5-O6) | Salida |
| A9 | Hoy, de cada 10 pacientes que piden turno, ¿cuántos lo piden por WhatsApp y cuántos por teléfono o en persona, más o menos? | número (de 0 a 10) | Estimación del gasto de OpenAI y del abono (`costo-por-clinica.md`, escalón 4) | Después |

## B. Cada dentista

Una fila por dentista.

| Id | Pregunta | Tipo | Se carga en | Bloquea |
|---|---|---|---|---|
| B1 | Nombre como lo llaman los pacientes. **Precarga:** Dentista A, Dentista B, Dentista C, Dentista D | tabla por dentista | `clientes.nombre` + tabla de dentistas del prompt del Cerebro | Salida |
| B2 | Número de WhatsApp personal (con ese número el asistente lo reconoce como dentista y le manda los avisos) | tabla por dentista | `clientes.numero` + `rol = dentista` | Salida |
| B3 | Email **de Google** (Gmail o una cuenta de Google): ahí le llegan el calendario y el acceso a la app | tabla por dentista | Invitaciones de Calendar y Chatwoot (manual 2.8 y 2.10) | Salida |
| B4 | ¿Qué días y en qué horario atiende? Si corta al mediodía o el horario cambia según el día, escríbanlo así (ej.: "lunes 9 a 13; miércoles 14 a 20"). **Precarga:** {{HORARIO}} (hoy se usa el mismo para todos) | tabla por dentista (día → desde / hasta, con más de una franja por día) | `horarios_atencion`, una fila por franja (manual, paso 2.11). Si un dentista no atiende pacientes, `clientes.mostrar_a_pacientes = false` | Salida |
| B5 | ¿A qué se dedica? ¿Tiene alguna especialidad? **Precarga:** odontología general | tabla por dentista | Tabla de dentistas del prompt del Cerebro | Salida |
| B6 | ¿Qué tratamientos hace de la lista del bloque C? (para que el asistente no le dé, por ejemplo, un conducto a quien no los hace). **Precarga:** todos; conductos solo Dentista C y Dentista D | tabla por dentista × tratamiento (sí / no) | "Quién hace cada tratamiento" del prompt del Cerebro | Salida |
| B7 | ¿Cuántos pacientes atiende en un día normal, más o menos? | tabla por dentista (número) | Cálculo de mensajes de WhatsApp (`integrador-whatsapp.md`), estimación del gasto de OpenAI (`costo-por-clinica.md`, escalón 4) y tamaño de la agenda | Después |

## C. Tratamientos

| Id | Pregunta | Tipo | Se carga en | Bloquea |
|---|---|---|---|---|
| C1 | Esta es la lista de tratamientos y cuánto dura cada turno. Corrijan lo que esté mal y agreguen lo que falte. **Precarga:** Limpiezas 60 min · Restauraciones (arreglos) 60 · Blanqueamientos 30 · Extracciones 60 · Extracciones muela de juicio 120 · Coronas e incrustaciones 60 · Prótesis 30 · Tratamientos de conducto 120 · Placas bruxismo 30 | corregir (tratamiento → minutos) + texto (los que faltan) | `tratamientos` (nombre, `duracion_minutos`) + tablas de tratamientos de los prompts | Salida |
| C2 | **Precio** de cada tratamiento. ¿Es un precio fijo, "desde", "desde…hasta" (por ejemplo, entre $ 300.000 y $ 500.000) o prefieren no decirlo por chat porque hay que evaluarlo en la consulta? ¿Cambia según el dentista? (El asistente se los va a decir a los pacientes que pregunten; con "a evaluar" les ofrece una consulta) | tabla por tratamiento (precio, fijo / desde / desde…hasta / a evaluar) + opción (igual para todos / cambia según el dentista → tabla por dentista; "a evaluar" vale para todos los dentistas) | ⚙ `precios_tratamientos` (construido 18/10, `Archivo/cerebro del agente/planes/2026-10-18-precios.md`; desde…hasta y a evaluar: `today's plan/precios-rango-y-sin-precios.md`, en construcción 12/11) | Salida |
| C2b | ¿El asistente puede decir los **precios por chat**, o prefieren que diga siempre que el precio se define en la consulta? (Algunas clínicas no los dan por chat para evitar reclamos) Si no, C2 no hace falta | sí / no | ⚙ `precios_ajustes.modo` (`mostrar` / `no_mostrar`) + `MODO_PRECIOS` de la ficha (armado del prompt); los dos iguales (`today's plan/precios-rango-y-sin-precios.md`, en construcción 12/11) | Salida |
| C3 | ¿Hacen presupuestos? ¿Cómo se pide uno? | texto | FAQ del prompt del Cerebro | Después |
| C4 | ¿Qué formas de pago aceptan? | opción múltiple (efectivo / débito / crédito / transferencia / cuotas) + texto | FAQ del prompt del Cerebro | Después |
| C5 | **Cirugías** (extracciones y muelas de juicio): ¿tienen que ser a primera hora de la mañana o de la tarde? | opción (siempre: si no hay lugar a esa hora, otro día / preferencia: se ofrece primero, si no cualquier horario / no hace falta) | Regla de agenda ⚙ (no construida) | Después |

## D. El asistente con los pacientes

| Id | Pregunta | Tipo | Se carga en | Bloquea |
|---|---|---|---|---|
| D1 | **Recordatorios:** ¿cuántos avisos quieren que le lleguen al paciente antes de cada turno, y cuánto tiempo antes? (ej.: "uno el día anterior a las 10 y otro 2 horas antes", o "ninguno") | número (0 a 3) + por cada uno: cuánto antes (horas / día anterior a tal hora) | ⚙ Filas de `recordatorios_config` (una por aviso: `horas_antes` o `dia_anterior` + `hora_fija`), con `activo = true`. **Construido y probado (16/10)**: la respuesta solo carga filas (`Archivo/Recordatorios/planes/2026-10-16.md`) | Salida |
| D2 | Cuando un paciente necesita hablar con una persona (un reclamo, algo que el asistente no sabe contestar), el asistente le avisa a su dentista. **Si es un paciente que nunca tuvo turno**, ¿a quién le avisa? | opción (a todos los dentistas / a uno en particular → cuál / a la persona de A6) | Rama "nunca tuvo turno" de `Avisar derivación a dentista` (hoy: a todos) | Salida |
| D3 | **Urgencias:** si un paciente escribe con dolor y quiere que lo vean hoy, ¿qué hace el asistente? | opción (le avisa a un dentista para que lo contacte / le ofrece el primer turno libre / las dos cosas) + texto | Prompt del Cerebro | Salida |
| D4 | ¿Con cuánto tiempo de anticipación tiene que avisar un paciente si no puede ir? ¿Qué pasa si llega tarde? | texto | FAQ del prompt del Cerebro | Después |
| D5 | Cuando un dentista bloquea un día (un congreso, un imprevisto), el asistente avisa a los pacientes afectados y les ofrece otro turno. ¿Puede decirles el motivo general ("por un congreso") o prefieren que no diga ningún motivo? | opción (motivo general / ningún motivo) | Prompt de Renegociación (hoy: motivo general) | Después |
| D6 | ¿Atienden chicos? ¿Desde qué edad? | opción (sí / no) + número | FAQ del prompt del Cerebro | Después |
| D7 | ¿Qué tiene que llevar un paciente a la primera consulta? (documento, credencial, estudios) | texto | FAQ del prompt del Cerebro | Después |
| D8 | Esto es lo que contesta hoy el asistente a lo que más preguntan. Corrijan lo que esté mal. **Precarga:** "¿Qué días y en qué horario atienden?" → {{HORARIO}} · "¿Atienden fuera de esos días?" → No · "¿Dónde quedan?" → {{DIRECCION}} · "¿Qué tratamientos hacen?" → la lista de C1 · "¿Cuánto dura?" → las duraciones de C1 | corregir | FAQ del prompt del Cerebro | Salida |
| D9 | ¿Qué otra cosa les preguntan seguido los pacientes, que no esté acá? | texto | FAQ del prompt del Cerebro | Después |
| D10 | El asistente va a poder escribirle a un paciente que hace tiempo que no viene, para invitarlo a sacar turno (solo a los que aceptaron recibir esos mensajes). Para saber cuándo escribirle: ¿cada cuánto tendría que volver un paciente según lo último que se hizo? (ej.: "limpieza: cada 6 meses · ortodoncia: cada mes · extracción: no hace falta volver") | tabla por tratamiento (meses / no vuelve) | ⚙ `recuperar-pacientes.md` (sin construir) | Después |
| D11 | A esos pacientes, y a los que cancelaron o faltaron, el asistente les puede ofrecer una promoción fija para que vuelvan (el asistente no negocia; dice siempre la misma). ¿Quieren ofrecer alguna? ¿Cuál, para qué tratamiento y hasta cuándo vale? (ej.: "10 % en la próxima limpieza, válido 30 días" o "ninguna") | tabla por tratamiento (promoción, vencimiento) + opción (ninguna) | ⚙ `recuperar-pacientes.md` (sin construir) | Después |
| D12 | Hoy el asistente ofrece turnos cada 15 minutos (10:00, 10:15, 10:30…). ¿Prefieren que solo ofrezca horas en punto y medias (10:00, 10:30…)? Ojo: con un tratamiento de 45 minutos quedan 15 minutos sin usar (una limpieza de 11:00 a 11:45 deja libre recién a las 12:00) | opción (cada 15 / cada 30) | ⚙ Paso de los horarios en `Calcular slots libres` de `Consultar disponibilidad` (hoy fijo en 15; si eligen 30, se vuelve un parámetro por clínica; tema 1 de `ideas-de-reuniones.md`) | Salida |
| D13 | Si un dentista le avisa al asistente que viene atrasado, el asistente les escribe a los pacientes que siguen con la hora aproximada en que los van a atender. ¿A partir de cuántos minutos de atraso les avisa? (ej.: "15 minutos": con 10 de atraso no se le escribe a nadie) | número (minutos; si no contestan, 15) | ⚙ Constante `UMBRAL_MINUTOS` de `Calcular afectados` en `Avisar demora a pacientes` (`estoy-demorado.md`, sin construir) | Salida |
| D14 | Cuando un paciente que ya vino pide turno, ¿con quién se lo damos: con el mismo dentista de siempre, con el primero que tenga lugar, o le preguntamos con quién quiere (como hoy)? Si es "el de siempre": a un paciente nuevo, ¿le preguntamos o le damos el primero libre? Y si el de siempre no tiene lugar ese día, ¿le ofrecemos otro dentista o solo otro día con el suyo? (Siempre: si el paciente pide un dentista, se le da con ese) | opción (mismo / primero libre / preguntar) + opción (nuevos: preguntar / primero libre) + opción (ofrecer otro / solo otro día) | ⚙ `asignar-dentista.md` (diseñado 26/10, sin construir): `asignacion_ajustes` (opciones M1-M3) | Salida |

**Cómo funciona cuando el asistente les pasa un paciente** (no hace falta
contestar):
- Le llega un WhatsApp al dentista con el nombre del paciente y qué necesita.
- El dentista le contesta **desde la app de Chatwoot**, en el mismo chat del
  paciente. Mientras el dentista atiende esa charla, el asistente no se mete.
- Si el dentista le escribe al paciente desde su WhatsApp personal, el
  asistente no se entera y puede contestar algo que ya no corresponde. Por eso
  conviene la app.

## E. Insumos

Este bloque no frena el arranque de los turnos: el control de insumos puede
arrancar unos días después. Lo puede contestar cualquiera de la clínica.

| Id | Pregunta | Tipo | Se carga en | Bloquea |
|---|---|---|---|---|
| E1 | ¿Quieren que el asistente lleve la cuenta de los insumos? ¿Para todos los sillones o solo para algunos? | opción (sí, todos / sí, algunos → cuáles / no) | `consultorios` con stock (si es más de uno: antes, temas 14 y 15 de `hallazgos-documentacion.md`) | Stock |
| E2 | Lista de insumos que usan. De cada uno: cómo lo compran (caja, frasco, bolsa) y **cuántas unidades trae** (ej.: "caja de 100 guantes") | tabla por insumo (nombre, envase, unidades por envase, unidad) | `insumos` (`unidad_compra`, `unidad_consumo`, `consumo_por_compra`) | Stock |
| E3 | Lo que no se cuenta por unidad (líquidos, pomadas, cementos, siliconas): ¿para cuántos pacientes les rinde un envase, más o menos, y en qué tratamientos lo usan? (ej.: "un frasco me da para 10 pacientes") | tabla por insumo (pacientes por envase, tratamientos) | `insumos` (grupo de los que se miden en usos, decisión 26 de `control-de-stock.md`) + `recetas_consumo` | Stock |
| E4 | **¿Cuándo es su próxima compra?** El conteo de E5 conviene hacerlo justo después de esa compra, así se arranca con el armario lleno y bien contado | fecha | `consultorios.proxima_compra` + fecha del corte (`control-de-stock.md`, "Procedimiento de corte") | Stock |
| E5 | **Conteo del día:** cuánto tienen hoy de cada insumo. Lo que se cuenta por unidad, en número; lo abierto que no se cuenta (frascos, pomadas), "lleno / mitad / casi vacío" | tabla por insumo (cantidad o lleno / mitad / casi vacío) + fecha del conteo | `insumos.stock_actual` | Stock |
| E6 | ¿Qué se gasta en cualquier turno, sea el tratamiento que sea (guantes, barbijo, baberos…), y qué suma cada tratamiento por encima de eso? (ej.: anestesia y aguja en una extracción) | tabla: "en todo turno" + por tratamiento de C1 (insumo, cantidad) | `recetas_consumo` | Stock |
| E7 | ¿Qué cosas, si faltan, no les dejan atender? El asistente les avisa en el momento en que se están por terminar, sin esperar al día de compras | lista (elegir de E2) | `insumos.es_critico` (aviso del paso 43) | Stock |
| E8 | ¿Cuántos turnos de cada tratamiento hacen por semana, más o menos, en cada sillón? Si algo lo usan por fuera de los turnos, ¿cuánto les dura? (ej.: "una caja nos dura tres semanas") | tabla por sillón × tratamiento (número) + texto | `ritmo_tratamientos` + `insumos.consumo_diario_estimado` | Stock |
| E9 | ¿Dónde compran cada cosa? ¿Cada cuánto salen a comprar? Si comparten sillón, ¿compran juntos o cada uno lo suyo? | tabla (lugar → insumos) + opción (cada semana / cada 15 días / una vez por mes / otra) + opción (juntos / cada uno) | `proveedores` + `insumos.proveedor_id` + `consultorios.dias_entre_compras` | Stock |
| E10 | Cuando compran, ¿llevan justo lo que dura hasta la próxima compra o un poco de más? ¿Cuántos días de más? | opción (justo / de más → días) | `consultorios.dias_colchon_compra` (si no contestan, 7) | Stock |
| E11 | Lo que compran "para tener" aunque no se use todas las semanas (implantes u otros): ¿qué es y cuántos quieren tener siempre como mínimo? | tabla (insumo → mínimo) | `insumos.stock_minimo` | Stock |
| E12 | ¿Prefieren contar el armario una vez por mes o una vez por semana? Sirve para corregir la diferencia entre la cuenta del sistema y lo que hay de verdad | opción (por mes / por semana) | `consultorios.frecuencia_recuento` | Stock |
| E13 | ¿A qué hora de la noche les queda cómodo un repaso del día? Durante el día el asistente pregunta por cada turno un rato después de que termina; a la noche repasa solo lo que quedó sin contestar | hora | Hora del disparador del cierre del día de esa clínica (tema 19 de `hallazgos-documentacion.md`) | Stock |

**Cómo va a funcionar** (no hace falta contestar):
- Un rato después de cada turno, el asistente le pregunta al dentista si estuvo
  todo en orden. Con "sí" alcanza. Si el paciente faltó o usaron algo de más,
  lo aclaran ahí. Si no contestan, en la próxima pregunta junta los pendientes.
- Si algo de lo que no les deja atender se está por terminar, les avisa en el
  momento.
- Antes de cada compra les llega la lista de lo que hay que comprar, separada
  por lugar. Les llega a todos los del sillón, pero la compra se anota una sola
  vez: el primero que confirma cierra la lista.
- Tienen una planilla con el stock al día, en colores: rojo es "comprar ya" y
  naranja es "sumar a la próxima compra", y una hoja por mes con cada
  movimiento y quién lo hizo.
- Si compran algo que no está cargado, se lo dicen al asistente ("compré 3
  implantes") y lo agrega.
- El primer mes las cuentas salen de lo que contesten en E8, así que puede
  sugerir de más o de menos. Después se ajusta solo con lo que atienden.

## F. Para cerrar

| Id | Pregunta | Tipo | Se carga en | Bloquea |
|---|---|---|---|---|
| F1 | ¿Hay algo que esperan que haga el asistente y no está en este cuestionario? | texto | Ideas para `futuras mejoras/` | Después |

## Solo para la clínica actual

Salen de la lista de insumos que mandaron en septiembre. No van en la plantilla
general.

| Id | Pregunta | Tipo | Se carga en | Bloquea |
|---|---|---|---|---|
| X1 | ¿Qué es "rolisex"? ¿Los **baberos** son lo que llamábamos "campos descartables" y los **suctores** son los "eyectores"? | texto + opción (sí / no) ×2 | Nombres en `insumos` | Stock |
| X2 | El **composite** lo llevamos como un solo insumo, sin separar por color: el sistema descuenta por tratamiento y no sabe qué color se usó. ¿Les sirve así? | opción (sí / no → por qué) | `insumos` | Stock |
| X3 | Estos insumos los anotaron en cero: agujas largas, flow, jeringas de blanqueamiento, IRM, ionómero, provicol, fosfato de zinc. ¿Los cargamos como "hay que comprar" o alguno ya no lo usan? | tabla por insumo (comprar / ya no se usa) | `insumos` | Stock |

En E2 y E3 la clínica actual ve su lista de septiembre precargada
(`control-de-stock.md`, lista real de 48 insumos) para completar lo que falta,
en vez de escribirla de nuevo.

---

## Para el técnico

### Pendiente: versión para otras clínicas (03/12, decisión de Dueño)

El cuestionario se mandó a la clínica actual y no volvió. Se va a mandar a
otras clínicas, y esa versión **todavía no está hecha**. Cambios necesarios
antes de mandarla (los arma Claude, Dueño aprueba):

1. **Sin precarga.** C1, B4 y D8 traen "Precarga:" con los datos de la
   clínica actual. Para una clínica nueva no hay nada cargado: preguntar en
   blanco o precargar una lista modelo de tratamientos y duraciones (lo decide
   Dueño).
2. **Sacar "Solo para la clínica actual"** (X1-X3) y la nota de E2-E3 sobre la
   lista de septiembre.
3. **Sacar el "como hoy" de D14.** Desde el 03/11 elegir dentista es un ajuste
   de cada clínica (`asignar-dentista.md`).
4. **Poner al día las marcas ⚙ y la tabla "Lo que falta construir"** (abajo):
   precios C2/C2b, obra social A7-A8, recuperar pacientes D10-D11, demora D13
   y dentista D14 ya están construidos. Hay que mirar el estado de cada plan
   (algunos esperan la prueba general) y sacar el ⚙ donde corresponda.
5. **"Lo que tiene Dueño"** es de la clínica actual: en la versión general va
   vacío o se saca.
6. **Revisar si falta alguna pregunta** por lo construido después del 12/11:
   dentistas desde la base y baja de un dentista (`dentistas-desde-la-base.md`,
   `baja-de-dentista.md`), idioma (portugués, sin fecha: ¿se pregunta o no?).
7. **El documento para los dentistas** (link en `reunion-y-salida.md`, fila 2)
   también tiene partes de la clínica actual. La pregunta de obra social dice
   "ya tenemos sus respuestas" y el cuestionario resumido menciona "la lista de
   insumos que nos mandaron en septiembre". Para otra clínica hace falta una
   copia sin esas partes.

### Lo que falta construir para usar las respuestas

Principio de Dueño (12/10): lo que la clínica elige tiene que estar construido
y probado antes de preguntar, para que su respuesta solo cambie valores. Los
planes se crean en conversaciones aparte (anotados en el handoff):

| Pregunta | Qué falta | Dónde está anotado |
|---|---|---|
| E7, E9-E10 ("Cómo va a funcionar") | Pasos 42 (lista de compra con confirmación) y 43 (aviso de críticos). **Primero en la cola** | `control-de-stock.md`, lista de pasos 41-43 |
| D1 | ✅ (16/10) Flujo de recordatorios con cantidad y horario como parámetros: construido y probado | `Archivo/Recordatorios/planes/2026-10-16.md` |
| C2 | ✅ (18/10) Tabla `precios_tratamientos` + `Consultar precios` + Cerebro v40: construido, probado y publicado con la tabla vacía (el bot deriva hasta que se carguen los precios) | `Archivo/cerebro del agente/planes/2026-10-18-precios.md` |
| C2, C2b | ⏳ (12/11) desde…hasta, a evaluar y la llave "no dar precios por chat": base hecha; `Consultar precios` y Cerebro en construcción | `today's plan/precios-rango-y-sin-precios.md` |
| B4 | ✅ (20/10) Tabla `horarios_atencion` (varias franjas por día): `Consultar disponibilidad` y los tres agentes leen de ahí; construido, probado y publicado | `Archivo/Consultar disponibilidad/planes/2026-10-20.md` |
| Texto de D ("Cómo funciona…") | ✅ (20/10) El aviso dice "contestale desde la app de Chatwoot" y la charla se le asigna al dentista | `Archivo/derivación/planes/2026-10-20.md` |
| A7-A8, C5 | Obra social (ítem E): diseñada con parámetros el 26/10, sin construir (`obra-social.md`); cirugías a primera hora: sin diseñar. Mientras tanto el bot deriva | `plan maestro de mejora/3-info-necesaria-del-dueno.md`, sección 1 |

### Lo que tiene Dueño (no se le pregunta a la clínica)

- WhatsApp real de Dentista C y Dentista D: en la base siguen los de prueba.
- Sillón de Dentista C: hoy sin asignar (lo resuelve A5).
- "Camila", la quinta dentista: si se da de alta (lo resuelve B1).
- El prompt de Renegociación se presenta como "Dentech" (el nombre del
  producto) en vez de `{{NOMBRE_CLINICA}}`: tema 46 de
  `hallazgos-documentacion.md`. Bloquea la salida.

### Equivalencia con el cuestionario del 26/09

| Viejo | Nuevo | Cambio |
|---|---|---|
| S1 | E2 | — |
| S2 | E3 | — |
| S3 | E5 | Conteo completo del día (Dueño, 12/10), no solo lo abierto |
| S4 | E6 | — |
| S5 | E7 | El aviso inmediato es el paso 43 |
| S6 | E8 | Por sillón, no "entre los dos" |
| S7 | E9 + E4 | La fecha de la próxima compra pasó a E4, para coordinar el conteo |
| S8 | E10 | — |
| S9 | E12 | — |
| S10 | E13 | La hora va en el disparador, no en `hora_cierre_dia` (tema 19) |
| S11 | X1 | — |
| S12 | E11 | — |
| S13 | X2 | — |
| S14 | X3 | — |
| C1 | B4 | Más de una franja por día |
| C2 | A4 | — |
| C3 | B5 + B6 | Suma qué tratamientos hace cada uno |
| C4 | A7 + A8 | — |
| C5 | B3 | Email de Google |
| C6 | C3, C4, D3, D4, D6-D9 | Precios a C2; urgencias reformulada (el aviso de derivación ya existe) |
| C7 | C5 | — |
| C8 | F1 + D9 | — |
| P1-P4 | — | Los cubre `guia-instalacion-cliente.md` (pasos 1, 2, 4 y 5) |
| — | A1, A5, A6, B7, C2, D1, D2, D5, E1, E4 | Nuevas (12/10) |

### Cruce con lo que usa el sistema

Revisado el 12/10 contra los prompts, la base y los nodos. Cada dato que
conoce la clínica tiene su pregunta:

| Dato que usa el sistema | Pregunta |
|---|---|
| `{{NOMBRE_CLINICA}}`, perfil de WhatsApp | A1 |
| `{{DIRECCION}}` y cómo llegar | A2 |
| `horarios_atencion`, `clientes.mostrar_a_pacientes` (`{{HORARIO}}` queda solo como precarga) | B4 |
| Teléfono del prompt del Cerebro | A4 |
| `consultorios`, `clientes.consultorio_id` | A5, E1 |
| `clientes.nombre`, `numero`, `rol` | B1, B2 |
| Email (Chatwoot, Calendar) | B3, A6 |
| Especialidad y quién hace cada tratamiento | B5, B6 |
| `tratamientos` | C1 |
| Precios (`precios_tratamientos`) | C2 |
| Si da precios por chat (`precios_ajustes.modo`, `MODO_PRECIOS`) | C2b |
| Cirugías a primera hora | C5 |
| Obra social | A7, A8 |
| FAQ (pago, presupuestos, cancelación, urgencias, chicos, primera consulta, accesibilidad) | A3, C3, C4, D3, D4, D6, D7, D8, D9 |
| Recordatorios | D1 |
| Destino del aviso de derivación sin turno previo | D2 |
| Motivo del bloqueo en Renegociación | D5 |
| `insumos` (unidades, envases, stock, críticos, mínimos, proveedor) | E2, E3, E5, E7, E9, E11, X1-X3 |
| `recetas_consumo` | E3, E6 |
| `ritmo_tratamientos`, `consumo_diario_estimado` | E8 |
| `consultorios` (`proxima_compra`, `dias_entre_compras`, `dias_colchon_compra`, `frecuencia_recuento`) | E4, E9, E10, E12 |
| Hora del cierre del día | E13 |
| Volumen de mensajes para estimar el gasto de OpenAI (`costo-por-clinica.md`). Lo que escribe cada dentista al bot no se pregunta: sale de la primera semana de producción | B7, A9 |

Quedan afuera porque son del sistema, no de la clínica: zona horaria e idioma
(sección "Instancia" de la ficha), calendarios de Google (los creamos
nosotros), paso entre turnos libres (15 min), plazo de renegociación (72 h) y
las horas de los otros crons de Stock.
