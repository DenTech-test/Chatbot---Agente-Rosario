# Plan maestro de mejora — 3. Info que necesito de Dueño (y de los dentistas)

## Contexto

Tercer documento del plan maestro de mejora (ver `_LEEME.md`). Los documentos 1
y 2 dejaron varios items que no se pueden ni diseñar ni terminar sin datos o
decisiones que Claude no tiene: parte los tiene Dueño, parte hay que
consultárselos a los dentistas.

Este documento **no** es un plan de ejecución — es la **lista de lo que falta
conseguir**, ordenada para que Dueño la use como guion cuando hable con los
dentistas. A medida que cada dato llega, se marca acá y se desbloquea el item
correspondiente del documento 2.

## 1. Datos duros pendientes

Hoy dispersos en `today's plan/llenar-datos-consultorio.md`, la metadata de los
3 prompts y `futuras mejoras/horario-de-atencion-configurable.md`. Consolidados:

| Dato | Estado hoy | Bloquea | Quién lo tiene |
|---|---|---|---|
| **Horario real por dentista** (días + franja horaria de cada uno) | Los 4 usan el de Dentista A (martes/miércoles/jueves 8:30–19:30) como aproximación de prueba | Item **I** (slots libres reales) y la respuesta "qué horario tiene X los jueves" del Cerebro | Dueño / dentistas |
| **Teléfono(s) de la clínica** | `[PENDIENTE]` en el prompt — "no hay uno único, cada dentista tiene el suyo" | Que el bot pueda dar un teléfono si lo piden (FAQ) | Dueño / dentistas |
| **`numero` de WhatsApp real de Dentista B, Dentista C y Dentista D** en Supabase (`clientes`) | Falta cargar | Items **F** y **G** (para poder escribirle al paciente / al dentista) | Dueño |
| **Especialidad / perfil de cada dentista** ("¿a qué se dedica Dentista A?") | El prompt responde genérico (odontología general; conducto solo Dentista C y Dentista D) | La parte de "qué dentistas hay" del pipeline 6 y la FAQ | Dentistas |
| **Obra social — cómo la maneja la clínica** | No hay nada. La spec dice "el bot debería preguntarla y registrarla" | Item **E** entero (no se puede diseñar sin esto) | Dentistas — ver preguntas abajo |
| **5º dentista ("Camila")** | Dueño pasó 5 nombres, hay 4 slots; "Camila" quedó afuera | Nada urgente; definir si se da de alta | Dueño |
| **`consultorio_id` de Dentista C** en Supabase (`clientes` id 11) | En `NULL`. Dentista A y Dentista B están en el 1, Dentista D en el 2 | El plan de stock entero (el stock cuelga del consultorio; sin esto ella no tiene stock asociado) | Dueño |

### Preguntas concretas para los dentistas — obra social (item E)

- ¿Le piden la obra social a todos los pacientes, o solo a algunos tratamientos?
- ¿Para qué usan ese dato — facturación, autorización previa, derivar a una
  cartilla?
- ¿Es obligatorio tenerla cargada para poder agendar, o el turno se saca igual?
- ¿Con qué obras sociales trabajan? (lista para que el bot pueda confirmar
  "sí, atendemos esa" / "esa no")
- ¿Cambia según el dentista?

## 2. Lista tentativa de FAQ (borrador — cerrar con los dentistas)

Punto de partida armado con lo que ya está en los prompts. Dueño la lleva a los
dentistas para **completar, corregir y priorizar**, y para **preguntarles qué
les consultan más** los pacientes (puede haber algo que no se nos ocurra).

| # | Pregunta del paciente | Qué podría contestar el bot hoy | Qué falta definir |
|---|---|---|---|
| 1 | ¿Qué días y en qué horario atienden? | Martes, miércoles y jueves de {{HORARIO}} | Confirmar que es el real para los 4; horario por dentista |
| 2 | ¿Atienden lunes / viernes / sábado? | No, solo martes a jueves | Confirmar |
| 3 | ¿Dónde quedan? ¿Cómo llego? | {{DIRECCION}} | Referencias, colectivos, si conviene aclarar entre qué calles |
| 4 | ¿Tienen estacionamiento? ¿Es accesible (silla de ruedas, ascensor)? | — | Dato nuevo |
| 5 | ¿Quiénes son los dentistas? | Dentista A, Dentista B, Dentista C, Dentista D | — |
| 6 | ¿A qué se dedica cada uno? ¿Hay especialistas? | Genérico: todos odontología general; conducto solo Dentista C y Dentista D | Perfil real por dentista |
| 7 | ¿Qué tratamientos hacen? | Lista de la tabla de tratamientos | Confirmar que la lista está completa |
| 8 | ¿Cuánto dura una limpieza / un blanqueamiento / etc.? | Duración de la tabla (30 / 60 / 120 min) | Confirmar |
| 9 | ¿Cuánto sale una consulta / un tratamiento? | — | ¿Se dan precios por WhatsApp? ¿Lista? ¿Varía por dentista? |
| 10 | ¿Trabajan con obras sociales? ¿Cuáles? | — | Ver sección obra social |
| 11 | ¿Cómo saco un turno? | Por acá mismo, en la conversación | — |
| 12 | ¿Qué llevo a la primera consulta? (DNI, credencial, estudios previos) | — | Dato nuevo |
| 13 | ¿Qué pasa si no puedo ir o llego tarde? (política de cancelación) | — | Dato nuevo — define también reglas de negocio |
| 14 | Tengo dolor / una urgencia, ¿me pueden ver hoy? | — | ¿Hay hueco de urgencias? ¿El bot deriva al dentista? |
| 15 | ¿Atienden niños? | — | Dato nuevo |
| 16 | ¿Hacen presupuestos? | — | Dato nuevo |
| 17 | Formas de pago (efectivo, débito, crédito, transferencia, cuotas) | — | Dato nuevo |

**Nota de mecanismo (no bloquea la lista):** cómo se implementa el "banco de
FAQ" (bloque en el prompt / tabla en Supabase + tool / match por keywords antes
del `AI Agent`) se decide en el plan del item **J**, después de tener la lista
cerrada. Si la lista queda corta y estable, puede terminar siendo casi pura
prompt.

## 3. Control de stock — datos para arrancar (2026-09-12)

**Estado (2026-09-20)**: el escalón 1 ya está cerrado — se construyó y se probó
end-to-end contra una semilla ficticia, así que estos datos dejaron de
bloquearlo. Los dentistas ya pasaron **la lista de stock** (punto 1 y 2 de la
tabla) y ya está volcada y cruzada (48 insumos; ver `control-de-stock.md`,
sección "Lista real de los dentistas"). La lista trae nombres y cantidades, pero
no unidades por envase, críticos ni consumo. Lo que sigue abierto bloquea
ahora la **Etapa 2** de `today's plan/control-de-stock.md`: el reemplazo de la
semilla, el descuento automático y las listas de compra.

Prioridad de lo que falta, de más a menos urgente:

1. **Unidad de compra y cuántas unidades de consumo trae cada paquete**
   (punto 1). Es lo que más se olvida al pasar una lista de stock y sin eso la
   lista de compras no puede decir cuántas cajas comprar.
2. **Kit base y extras por tratamiento** (puntos 3 y 4). Sin recetas no hay
   descuento automático: es literalmente lo que se descuenta.
3. **Hora del cierre del día** — pregunta nueva, no estaba en la lista
   original. A qué hora les conviene que el bot les escriba para confirmar
   quiénes vinieron (ej. 20:00). Va en `consultorios.hora_cierre_dia`; mientras
   esté vacía, el cron no le escribe a ese consultorio.
4. **Días de colchón sobre la próxima compra** — pregunta nueva. Cuánto margen
   quieren por encima de lo que dura hasta la compra siguiente. Default 7 días,
   en `consultorios.dias_colchon_compra`.
5. El resto de la tabla de abajo (críticos, duración a ojo, proveedores, día de
   compras, frecuencia de recuento, anticipación del aviso).

Es el cuello de botella real de esa feature: no depende del desarrollo, depende
de que los dentistas contesten.

| # | Qué preguntar | Para qué se usa |
|---|---|---|
| 1 | Lista de consumibles que quieren controlar, con unidad de consumo (par, unidad, ml), unidad de compra (caja, sachet) y cuántas unidades de consumo trae cada paquete | Poblar `insumos`. Sin las tres cosas juntas el sistema no puede traducir entre lo que se gasta y lo que se compra |
| 2 | Cuánto tienen hoy de cada uno | Stock inicial (`insumos.stock_actual`) |
| 3 | El **kit base**: qué se gasta en cualquier turno, sin importar el tratamiento (guantes, barbijo, campo, eyector…) | Recetas con `tratamiento_id` en `NULL` |
| 4 | Los **extras por tratamiento**: qué suma cada uno de los 9 tratamientos por encima del kit base | Recetas por tratamiento. Son 9 líneas cortas, no 9 listas completas |
| 5 | Dónde compran cada cosa: ¿un solo proveedor o varios? | `proveedores` + `insumos.proveedor_id`. Define si la lista de compras es una sola o una por lugar — agrupar cosas de lugares distintos no ahorra viajes |
| 6 | Qué día de la semana salen a comprar | `consultorios.dia_compras`. La lista sale el día anterior |
| 7 | Recuento físico: ¿mensual o semanal? ¿Qué les resulta más cómodo? | `consultorios.frecuencia_recuento`. Es lo que corrige el desvío entre stock teórico y real |
| 8 | Cuáles insumos son **críticos** (si faltan, no pueden atender) | `insumos.es_critico`. Son los únicos que avisan fuera del día fijo de compras |
| 9 | Cuánto les dura cada insumo, a ojo ("una caja de guantes me dura como 3 semanas") | Semilla de `consumo_diario_estimado`, hasta que haya historial real para afinarlo |
| 10 | Confirmar que Dentista A y Dentista B efectivamente salen a comprar juntos (o que compra uno por los dos) | Confirma la decisión 11 del plan: la lista le llega a los dos pero es una sola, y el primero que confirma la cierra |
| 11 | ¿Con cuánta anticipación les gusta enterarse de que algo se va a acabar? | `insumos.dias_alerta` (hoy el default son 14 días) |
| 12 | *(nuevo, 2026-09-20)* ¿A qué hora les conviene que el bot les escriba al final del día para confirmar quiénes vinieron? | `consultorios.hora_cierre_dia`. El cierre de día solo funciona si es a la misma hora siempre; mientras esté vacía el cron no escribe |
| 13 | *(nuevo, 2026-09-20)* Cuando salen a comprar, ¿quieren llevarse justo lo que dura hasta la compra siguiente o un poco de más? ¿Cuántos días de más? | `consultorios.dias_colchon_compra` (default 7). Es el margen que evita volver a salir antes de tiempo si consumen más de lo previsto |

**Aviso a darles al presentar la feature**: cuando el bot avise que hay que
comprar, le va a escribir a los dos dentistas del consultorio. Es a propósito
—si a uno se le queda el celular, el otro tiene la lista— pero **la compra es
una sola**, no una por cada uno. El sistema lo sabe: el primero que confirma
cierra la lista para el otro.

### Mensaje para mandarles (borrador, copiar/pegar)

> Che, les cuento algo que estamos armando: un sistema para llevar el control
> del stock de insumos (guantes, anestesia, gasas, ese tipo de cosas) de forma
> automática, para que no se enteren que algo se acabó cuando ya se acabó, y
> para juntar las compras en vez de salir cada dos por tres.
>
> Para arrancar necesito que me pasen esta info. No hace falta que la
> contesten toda junta, pueden ir mandando de a partes:
>
> 1. **Lista de insumos que quieren controlar** — de cada uno: en qué unidad
>    se gasta (par, unidad, ml), en qué unidad lo compran (caja, sachet) y
>    cuántas unidades "de gasto" trae cada paquete (ej: "guantes: se gastan de
>    a par, se compran por caja, cada caja trae 100 pares").
> 2. **Cuánto tienen hoy** de cada uno de esos insumos.
> 3. **El kit base**: qué se gasta en cualquier turno, no importa el
>    tratamiento (guantes, barbijo, campo, eyector...).
> 4. **Los extras de cada tratamiento**: qué usan de más en cada uno de los 9
>    tratamientos, por encima del kit base (ej: anestesia y aguja en
>    extracción, gel en blanqueamiento).
> 5. **Dónde compran cada cosa** — ¿un solo lugar para todo o varios
>    proveedores según el insumo?
> 6. **Qué día de la semana salen a comprar.**
> 7. **Recuento físico** — ¿prefieren contar el stock a mano una vez por mes o
>    una vez por semana?
> 8. **Cuáles son críticos** — los que si faltan, directamente no pueden
>    atender (para esos el aviso no espera al día de compras, salta al toque).
> 9. **Cuánto les dura cada insumo**, a ojo (ej: "una caja de guantes nos dura
>    tres semanas más o menos") — es para arrancar con una estimación, después
>    el sistema la va afinando solo.
> 10. Confirmar: **Dentista A y Dentista B, ¿salen a comprar juntos** o hay uno que
>     compra por los dos?
> 11. **¿Con cuánta anticipación quieren enterarse** de que algo se está por
>     terminar? Por default lo dejamos en 14 días antes.
>
> Una aclaración: cuando el sistema detecte que hay que comprar, les va a
> escribir a los dos del consultorio (por si a uno se le queda el celular),
> pero la compra queda registrada una sola vez — el primero que confirma
> cierra la lista para el otro.

### Segunda vuelta (2026-09-20, reescrita con la lista real) — mensaje para mandarles

Reemplaza el borrador anterior. Se armó cruzando la lista real (48 insumos)
contra lo que el sistema necesita; el cruce está en la sección "Lista real de
los dentistas" de `today's plan/control-de-stock.md`. Incluye las decisiones 26
y 27 de ese plan (insumos medidos en usos, y el chequeo puntual del cierre de
día). **Sale junto con el bloque de la sección 5 (Tanda única), no por
separado.**

**Actualizado el 2026-09-22 (decisión 31 de `control-de-stock.md`)**:

- La pregunta 6 pasa de "cuánto dura cada insumo" a "cuántos de cada
  tratamiento hacen por semana".
- La pregunta 7 pasa de "qué día de la semana compran" a "cada cuánto y
  cuándo es la próxima".
- Se agrega un aviso al final: el sistema arranca después de una compra, y el
  primer mes puede equivocarse.

Dueño la manda **esta semana**.

> Gracias por la lista, ya la estoy cargando. Para que el sistema pueda hacer
> las cuentas solo me faltan estas cosas. Si en alguna la respuesta es
> "depende" o "no sé", decímelo así, no pasa nada.
>
> **A. Lo que se cuenta por unidad**
>
> 1. **¿Cuántas unidades trae cada envase?** De: guantes (¿100 pares o 100
>    unidades por caja?), agujas cortas, agujas largas, anestubos, barbijos,
>    suctores, baberos, algodón (bolsa), algodón en rollo, gasa, microbrush,
>    bisturí, papel de articular, y las cajas de ortodoncia (¿qué trae cada
>    una?). Sin esto el sistema sabe cuánto les queda pero no sabe decirles
>    cuántas cajas comprar.
>
> **B. Lo que no se cuenta por unidad** (líquidos, pomadas, cementos,
> siliconas, etc.)
>
> 2. **¿Un envase les rinde para cuántos pacientes, más o menos, y en qué
>    tratamientos lo usan?** Tal como lo dirían ustedes: "un frasco me da para
>    10 pacientes". No hace falta que sea exacto. De: adhesivo, silano, cemento
>    dual, hidróxido de calcio, detector de caries, pasta para pulir,
>    composite, flow, acrílico rosa, monómero, acrílico P corona, silicona
>    pesada, silicona liviana, endoice, gel de blanqueamiento, IRM, ionómero,
>    provicol, fosfato de zinc, yeso, alginato, alcohol, alcohol en gel,
>    hipoclorito, jabón enzimático, tiras para pulir composite y tiras
>    metálicas. Si de alguno dicen "depende", lo manejamos de otra forma.
>
> **C. Lo que ya tienen abierto**
>
> 3. De lo que anotaron como "abierto/a" (bolsas, cajas, frascos), **¿cómo
>    está: casi lleno, a la mitad o casi vacío?** Es para arrancar con un
>    número razonable.
>
> **D. Cómo se gasta**
>
> 4. **Qué se gasta en cualquier turno**, no importa el tratamiento (guantes,
>    barbijo, baberos, suctores...), y **qué suma de más cada tratamiento** por
>    encima de eso (ej: anestesia y aguja en una extracción, gel en un
>    blanqueamiento). Esto es lo que le permite al sistema descontar solo.
> 5. **¿Cuáles son los que si faltan no pueden atender?** Esos avisan al toque,
>    sin esperar al día de compras.
> 6. **¿Cuántos de cada tratamiento hacen por semana, más o menos, entre los
>    dos?** Limpiezas, arreglos, blanqueamientos, extracciones, muelas de
>    juicio, coronas e incrustaciones, prótesis, conductos y placas de
>    bruxismo. Con eso y lo de la pregunta 4 el sistema calcula solo cuánto se
>    gasta de cada cosa. Es para arrancar: después se va ajustando con lo que
>    atienden de verdad. Si hay algo que usan **por fuera de los turnos** (que
>    no entra en ningún tratamiento), díganme cuánto les dura a ojo ("una
>    caja nos dura como tres semanas").
>
> **E. Compras**
>
> 7. **¿Dónde compran cada cosa** — un solo lugar o varios? **¿Cada cuánto
>    salen a comprar** (cada semana, cada 15 días, una vez por mes) **y cuándo
>    es la próxima vez?** Y **Dentista A y Dentista B, ¿salen a comprar juntos** o
>    hay uno que compra por los dos?
> 8. Cuando salen a comprar, **¿prefieren llevarse justo lo que dura hasta la
>    compra siguiente, o un poco de más** por las dudas? Si es de más,
>    ¿cuántos días de margen? Por default lo dejamos en una semana.
> 9. **¿Con cuánta anticipación quieren enterarse** de que algo se va a
>    acabar? Por default, 14 días antes.
>
> **F. Ritmo del bot**
>
> 10. **¿A qué hora les queda cómodo** que les escriba al final del día para
>     confirmar quiénes vinieron? Va a ser siempre a la misma hora, así se hace
>     costumbre. Se contesta en un mensaje: si vinieron todos, con decirme eso
>     alcanza; si faltó alguien o usaron algo de más, me lo aclaran ahí.
> 11. **¿Prefieren contar el stock a mano una vez por mes o una vez por
>     semana?** Es para corregir la diferencia entre lo que el sistema calcula
>     y lo que hay de verdad en el armario. En lo que no se cuenta por unidad
>     no hace falta un número: alcanza con "lleno / mitad / casi vacío".
>
> **G. Aclaraciones sobre su lista**
>
> 12. **¿Qué es "rolisex"?** Y confirmen: ¿los **baberos** son lo que
>     llamábamos "campos descartables", y los **suctores** son los "eyectores"?
> 13. **Composite:** lo voy a llevar como un solo insumo, sin distinguir por
>     color. El sistema descuenta por tratamiento y no puede saber qué color
>     necesita cada paciente, así que llevar cada color por separado se
>     desajustaría desde el primer día. ¿Les sirve así?
> 14. Los que anotaron en cero (agujas largas, flow, jeringas de
>     blanqueamiento, IRM, ionómero, provicol, fosfato de zinc) **los cargo
>     como "hay que comprar"**. Si alguno ya no lo usan, avísenme y lo saco.
>
> **Cómo va a funcionar** (no es una pregunta, para que sepan qué esperar)
>
> - Al final del día les llega la lista de turnos. Con "vinieron todos" el
>   sistema descuenta lo que corresponde; si faltó alguien o usaron algo de
>   más, lo aclaran.
> - Si algo que usaron ese día ya estaba por acabarse, al final del mismo
>   mensaje les va a preguntar si lo agrega a la lista de compra. Solo en ese
>   caso, no todos los días. Pueden contestar "sí", "no lo usé", "usé poco" o
>   "me pasé, lo necesito ya".
> - Cuando haya que comprar les escribe a los dos del consultorio, pero la
>   compra se registra una sola vez: el primero que confirma cierra la lista.
> - **El sistema arranca justo después de una compra de ustedes**, así el
>   stock empieza bien contado. El primer mes las cuentas se basan en lo que
>   me digan en la pregunta 6, así que puede equivocarse un poco (sugerir de
>   más o de menos). Después se ajusta solo con lo que atienden de verdad. Si
>   ven algo raro en la lista, díganmelo.

## 4. Confirmación de completitud de la spec

`resultados esperados/Comportamiento esperado del bot.md` es la base de todo el
plan maestro. Antes de cerrar los 3 documentos, conviene que Dueño pregunte a
los dentistas:

- ¿Hay algo que esperan que el bot haga y que no está en esa lista?
- De lo que sí está, ¿hay algo que en la práctica no les sirve o lo harían
  distinto?

Si aparece algo nuevo, se agrega a la spec y, si corresponde, un item al
documento 2.

## 5. Tanda única — todo lo que hay que preguntarles, de una sola vez (2026-09-20)

Decisión de Dueño: no hacer tandas separadas. Un solo mensaje a los dentistas
con todo lo pendiente, para no volver a molestarlos. Se manda **el mensaje de
la sección 3 ("Segunda vuelta") más el bloque de abajo**, juntos.

Lo de la sección 1 que **no** es para los dentistas y no va en el mensaje: los
`numero` de WhatsApp de Dentista B, Dentista C y Dentista D, el 5º dentista
("Camila") y el `consultorio_id` de Dentista C. Los tiene Dueño.

> Y para cerrar lo del bot con los pacientes, necesito confirmar esto:
>
> **H. La clínica**
>
> 15. **Horario real de cada uno** (qué días y en qué franja). Hoy uso el de
>     Dentista A (martes a jueves, {{HORARIO}}) para los cuatro, pero es una
>     aproximación.
> 16. **Teléfono:** ¿hay uno de la clínica o cada uno tiene el suyo?
> 17. **¿A qué se dedica cada uno?** ¿Hay especialistas? (Hoy el bot dice
>     odontología general para todos y conducto solo para Dentista C y
>     Dentista D.)
> 18. **Obra social:**
>     - ¿Se la piden a todos los pacientes o solo en algunos tratamientos?
>     - ¿Para qué usan ese dato: facturación, autorización previa, derivar a
>       una cartilla?
>     - ¿Es obligatoria para agendar o el turno se saca igual?
>     - ¿Con qué obras sociales trabajan? (para que el bot pueda confirmar "sí,
>       atendemos esa" o "esa no")
>     - ¿Cambia según el dentista?
> 19. **Preguntas frecuentes:** les paso la lista de lo que el bot podría
>     contestar (la tabla de la sección 2 de este documento). Necesito que la
>     **corrijan, completen y prioricen**, y que me digan **qué es lo que más
>     les preguntan los pacientes** por si hay algo que no se me ocurrió. En
>     particular no tengo: estacionamiento y accesibilidad, qué llevar a la
>     primera consulta, política de cancelación, urgencias, si atienden niños,
>     presupuestos, formas de pago y precios.
> 20. **Cierre:** ¿hay algo que esperan que el bot haga y no está en lo que
>     hablamos? Y de lo que sí hace, ¿hay algo que en la práctica no les sirve
>     o harían distinto?

**Nota práctica para Dueño**: son 20 preguntas y varias llevan una lista. Los
bloques A a G son de stock y pueden contestar por partes; el bloque H es lo
que bloquea las FAQ y la obra social. Si se prefiere mandarlo en dos mensajes
para que no se vea tan largo, el corte natural es entre G y H, pero el criterio
acordado es que las preguntas se hagan todas juntas.

## Próximos pasos

1. Dueño confirma este documento 3 (o ajusta la lista de FAQ / las preguntas).
2. Dueño manda **la tanda única** (sección 3 "Segunda vuelta" + sección 5) a
   los dentistas y trae las respuestas.
3. **Sección 3 (stock):** se puede disparar en paralelo, no espera a los demás
   items del plan maestro. Ya no bloquea el escalón 1 —que se cerró contra una
   semilla ficticia el 2026-09-16— pero sí bloquea la **Etapa 2** de
   `today's plan/control-de-stock.md`. La lista de stock ya llegó y está
   cruzada; lo que falta está en el mensaje de "Segunda vuelta".
4. Cargar los datos que lleguen (Supabase / prompts) y marcar acá qué se
   desbloqueó.
5. Con los 3 documentos cerrados, Dueño prioriza el primer item de sistema del
   documento 2 y se abre su plan.

## Verificación

- Cada item del documento 2 marcado "bloqueado" o "greenfield + producto" tiene
  su dato/decisión faltante listado acá.
- La lista de FAQ cubre, como mínimo, las categorías que la spec nombra
  (horarios, dentistas, tratamientos, duración) más las que el bot hoy no
  podría responder.
