# Plan maestro de mejora — 3. Info que necesito de Dueño (y de los dentistas)

> **Estado al 29/10:** superado por `today's plan/cuestionario-clinica.md`
> (12/10), que es lo que se les manda a los dentistas; la sección 6 de acá ya
> decía que nunca se mandó. La lista de stock ya llegó (punto 1 y 2 de la
> tabla de stock). Lo demás sigue sin contestar y se pide con el cuestionario.
> Se conserva como historia.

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

> **Reemplazada (2026-09-26)** por la sección 6, "Versión final para mandar". Queda como historial.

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

> **Reemplazada (2026-09-26)** por la sección 6, "Versión final para mandar". Queda como historial.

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

## 6. Versión final para mandar (2026-09-26) — reemplaza a las secciones 3 y 5

> **⚠ (2026-10-12) Reemplazada por `today's plan/cuestionario-clinica.md`.**
> Esta sección nunca se mandó y quedó atrasada frente a lo construido después
> del 26/09. El cuestionario nuevo sirve para cualquier clínica, va precargado
> para la actual y tiene una tabla de equivalencias con cada id de acá (S1-S14,
> C1-C8, P1-P4). Lo de abajo queda como historial: **no mandar esto.**

**Esto es lo que se manda.** Las secciones 3 ("Segunda vuelta") y 5 quedan
como historial. Dueño la manda el 26 o el 27/09 para tener las respuestas la
semana del 28/09 y, con ellas, pensar el pase a producción
(`today's plan/pase-a-produccion.md`).

**Acá está todo lo que hay que preguntarles o pedirles a los dentistas**
(decisión de Dueño, 2026-09-26: un solo lugar, este). Son **tres mensajes el
mismo día**: stock; la clínica y las preguntas frecuentes; y lo que tienen que
hacer o darnos para el pase a producción. Siguen siendo "todo de una vez" (no
se los vuelve a molestar), pero partido en tres para que no llegue un solo
mensaje enorme. **Otra opción** es mandarles un cuestionario armado a partir
del anexo del final de esta sección.

**Qué cambió respecto de la versión del 22/09, y por qué:**

- **Nueva pregunta 12 (lo que compran "para tener")**: sale de la decisión 36
  de `control-de-stock.md` (mínimo a tener, pensado para implantes y cosas de
  uso esporádico). Si lo contestan ahora, se carga en el corte y no hace falta
  que lo agreguen uno por uno por WhatsApp.
- **Se sacó "con cuánta anticipación quieren enterarse"** (vieja 9): desde la
  decisión 33, esa ventana solo se usa cuando no hay fecha de próxima compra.
  Con la pregunta 7 contestada, no se usa. Queda en 14 días.
- **La hora de la noche (pregunta 10) ahora es un repaso**: por la decisión
  32, el bot pregunta por cada turno 15 minutos después de que termina, y a la
  noche solo repasa lo que quedó sin contestar.
- **"Cómo va a funcionar" se actualizó** con lo construido del 23/09 en
  adelante: la pregunta después de cada turno, los colores de la planilla, la
  hoja por mes y agregar un insumo por WhatsApp.
- **Las preguntas frecuentes van escritas en el mensaje** (antes decía "les
  paso la tabla de la sección 2", que no se puede mandar así). Cada una trae
  lo que el bot contestaría hoy, para que corrijan en vez de escribir desde
  cero.
- **Nueva pregunta de los emails** de cada dentista: la pide el kit de la
  clínica del pase a producción (se usan para compartirles el calendario y
  las cuentas).
- **Nueva pregunta de las cirugías** (mensaje 2, pregunta 7): la regla de
  darlas a primera hora quedó anotada en `llenar-datos-consultorio.md` el
  13/08 y nunca se preguntó si es obligatoria o solo preferible. Sin eso no se
  puede meter en el bot.
- **Mensaje 3 nuevo (pase a producción)**: la línea nueva, la llamada de 15
  minutos para crear su cuenta de WhatsApp oficial y conectar el número, el
  contrato de datos y la app de Chatwoot de cada dentista (decisión 5 de
  `pase-a-produccion.md`). Los trámites de Meta del "Kit de la clínica" se
  sacaron (Dueño, 2026-09-26): WhatsApp va por un integrador que pagamos
  nosotros. Solo queda la llamada, porque Twilio y 360dialog piden que la
  cuenta de Meta sea de la clínica.
- **Anexo para el cuestionario**: una fila por pregunta, con el tipo de
  respuesta, para armar un formulario más fácil de contestar que el mensaje
  de texto.
- **Marcadores**: donde dice Dentista A/B/C/D, `{{HORARIO}}` y
  `{{DIRECCION}}`, Dueño pone los valores reales al copiar (están en
  `config/datos-clinica.local.md`).

### Mensaje 1 — stock

> Gracias por la lista de insumos, ya la estoy cargando. Para que el sistema
> haga las cuentas solo me faltan estas cosas. Pueden contestar de a partes, y
> si en alguna la respuesta es "depende" o "no sé", díganmelo así, no pasa
> nada.
>
> **A. Lo que se cuenta por unidad**
>
> 1. **¿Cuántas unidades trae cada envase?** De: guantes (¿100 pares o 100
>    unidades por caja?), agujas cortas, agujas largas, anestubos, barbijos,
>    suctores, baberos, algodón (bolsa), algodón en rollo, gasa, microbrush,
>    bisturí, papel de articular, y las cajas de ortodoncia (¿qué trae cada
>    una?). Sin esto el sistema sabe cuánto les queda pero no puede decirles
>    cuántas cajas comprar.
>
> **B. Lo que no se cuenta por unidad** (líquidos, pomadas, cementos,
> siliconas, etc.)
>
> 2. **¿Para cuántos pacientes les rinde un envase, más o menos, y en qué
>    tratamientos lo usan?** Díganlo como les salga: "un frasco me da para
>    10 pacientes". No hace falta que sea exacto. De: adhesivo, silano, cemento
>    dual, hidróxido de calcio, detector de caries, pasta para pulir,
>    composite, flow, acrílico rosa, monómero, acrílico P corona, silicona
>    pesada, silicona liviana, endoice, gel de blanqueamiento, IRM, ionómero,
>    provicol, fosfato de zinc, yeso, alginato, alcohol, alcohol en gel,
>    hipoclorito, jabón enzimático, tiras para pulir composite y tiras
>    metálicas.
>
> **C. Lo que ya tienen abierto**
>
> 3. De lo que anotaron como "abierto/a" (bolsas, cajas, frascos), **¿cómo
>    está cada uno: casi lleno, por la mitad o casi vacío?** Es para arrancar
>    con un número razonable.
>
> **D. Cómo se gasta**
>
> 4. **Qué se gasta en cualquier turno**, sea el tratamiento que sea (guantes,
>    barbijo, baberos, suctores...), y **qué suma cada tratamiento** por encima
>    de eso (ej: anestesia y aguja en una extracción, gel en un
>    blanqueamiento). Con esto el sistema descuenta solo.
> 5. **¿Qué cosas, si faltan, no les dejan atender?** Esas avisan en el
>    momento, sin esperar al día de compras.
> 6. **¿Cuántos turnos de cada tratamiento hacen por semana entre los dos, más o
>    menos?** Limpiezas, arreglos, blanqueamientos, extracciones, muelas de
>    juicio, coronas e incrustaciones, prótesis, conductos y placas de
>    bruxismo. Con eso y lo de la pregunta 4 el sistema calcula cuánto se gasta
>    de cada cosa. Es para arrancar; después se ajusta con lo que atienden de
>    verdad. Si algo lo usan **por fuera de los turnos**, díganme cuánto les
>    dura a ojo ("una caja nos dura como tres semanas").
>
> **E. Compras**
>
> 7. **¿Dónde compran cada cosa**: todo en un lugar o en varios? **¿Cada
>    cuánto salen a comprar** (cada semana, cada 15 días, una vez por mes) **y
>    cuándo van la próxima vez?** Y Dentista A y Dentista B, **¿van a comprar
>    juntos** o uno compra por los dos?
> 8. Cuando compran, **¿prefieren llevar justo lo que dura hasta la próxima
>    compra, o un poco de más** por las dudas? Si es de más, ¿cuántos días de
>    margen? Si no me dicen nada, dejo una semana.
>
> **F. Ritmo del bot**
>
> 9. **¿Prefieren contar el stock a mano una vez por mes o una vez por
>    semana?** Es para corregir la diferencia entre lo que calcula el sistema
>    y lo que hay de verdad en el armario. En lo que no se cuenta por unidad no
>    hace falta un número: alcanza con "lleno / mitad / casi vacío".
> 10. **¿A qué hora de la noche les queda cómodo un repaso del día?** Durante el
>     día el bot les pregunta por cada turno un ratito después de que termina.
>     A la noche, siempre a la misma hora, les repasa solo lo que quedó sin
>     contestar. Si contestaron todo, no les llega nada.
>
> **G. Aclaraciones sobre su lista**
>
> 11. **¿Qué es "rolisex"?** Y confirmen: ¿los **baberos** son lo que
>     llamábamos "campos descartables", y los **suctores** son los "eyectores"?
> 12. **Lo que compran "para tener"** (implantes u otras cosas que no se usan
>     todas las semanas): ¿qué es, y **cuántos quieren tener siempre como
>     mínimo** de cada uno? Si quedan por debajo, el sistema lo pone en la
>     lista de compra.
> 13. **Composite:** lo voy a llevar como un solo insumo, sin separar por
>     color. El sistema descuenta por tratamiento y no puede saber qué color
>     usó con cada paciente, así que separarlo se desajustaría desde el primer
>     día. ¿Les sirve así?
> 14. Los que anotaron en cero (agujas largas, flow, jeringas de
>     blanqueamiento, IRM, ionómero, provicol, fosfato de zinc) **los cargo
>     como "hay que comprar"**. Si alguno ya no lo usan, avísenme y lo saco.
>
> **Cómo va a funcionar** (no hace falta contestar, es para que sepan qué
> esperar)
>
> - Un rato después de cada turno, el bot les pregunta si estuvo todo en
>   orden. Con "sí" o "todo bien" alcanza. Si el paciente faltó o usaron algo
>   de más, lo aclaran ahí. Si no contestan, en la próxima pregunta junta
>   todos los pendientes.
> - Si algo que usaron ya se estaba por acabar, les pregunta si lo agrega a
>   la lista de compra. Solo en ese caso, no todos los días.
> - Antes de cada compra les llega la lista de lo que hay que comprar,
>   separada por lugar. Les escribe a los dos del consultorio, pero la compra
>   se registra una sola vez: el primero que confirma cierra la lista.
> - Tienen una planilla con el stock al día, en colores: rojo es "comprar
>   ya" y naranja es "sumar a la próxima compra". Además tienen una hoja por
>   mes con cada movimiento y quién lo hizo, por si alguna cuenta no da.
> - Si compran algo que no está cargado, se lo dicen al bot ("compré 3
>   implantes") y lo agrega.
> - **El sistema arranca justo después de una compra**, así el stock
>   empieza bien contado. El primer mes las cuentas salen de lo que me digan
>   en la pregunta 6, así que puede sugerir de más o de menos. Después se
>   ajusta solo. Si ven algo raro en la lista, díganmelo.

### Mensaje 2 — la clínica y las preguntas de los pacientes

> Y esto es para lo que el bot les contesta a los pacientes:
>
> **H. La clínica**
>
> 1. **Horario real de cada uno** (qué días y en qué horario). Hoy uso el de
>    Dentista A (martes a jueves, {{HORARIO}}) para los cuatro, pero es una
>    aproximación.
> 2. **Teléfono:** ¿hay uno de la clínica o cada uno tiene el suyo? ¿Cuál
>    puede dar el bot?
> 3. **¿A qué se dedica cada uno?** ¿Hay especialistas? (Hoy el bot dice
>    odontología general para todos y conductos solo Dentista C y Dentista D.)
> 4. **Obra social:**
>    - ¿Se la piden a todos los pacientes o solo para algunos tratamientos?
>    - ¿Para qué la usan: facturación, autorización previa, derivar a una
>      cartilla?
>    - ¿Es obligatoria para dar el turno o el turno se da igual?
>    - ¿Con qué obras sociales trabajan? (así el bot puede decir "sí,
>      atendemos esa" o "esa no")
>    - ¿Cambia según el dentista?
> 5. **El email de cada uno**, para compartirles el calendario y el acceso al
>    sistema.
>
> **I. Preguntas frecuentes de los pacientes**
>
> 6. Abajo está lo que el bot contestaría hoy. **Corrijan lo que esté mal,
>    completen lo que dice "no sé"** y díganme **qué es lo que más les
>    preguntan** los pacientes, por si falta algo.
>
>    - ¿Qué días y en qué horario atienden? → *Martes, miércoles y jueves, de
>      {{HORARIO}}.*
>    - ¿Atienden lunes, viernes o sábado? → *No.*
>    - ¿Dónde quedan? ¿Cómo llego? → *{{DIRECCION}}.* ¿Conviene agregar
>      entre qué calles, colectivos o alguna referencia?
>    - ¿Hay estacionamiento? ¿Se puede entrar con silla de ruedas, hay
>      ascensor? → *No sé.*
>    - ¿Qué tratamientos hacen? → *Limpieza, arreglos, blanqueamiento,
>      extracciones, muelas de juicio, coronas e incrustaciones, prótesis,
>      conductos y placas de bruxismo.* ¿Falta alguno?
>    - ¿Cuánto dura cada uno? → *Lo que está cargado (30, 60 o 120 minutos
>      según el tratamiento).* ¿Está bien?
>    - ¿Cuánto sale? → *No sé.* ¿Se pueden dar precios por WhatsApp? ¿Hay una
>      lista? ¿Cambia según el dentista?
>    - ¿Hacen presupuestos? → *No sé.*
>    - ¿Qué formas de pago aceptan (efectivo, débito, crédito, transferencia,
>      cuotas)? → *No sé.*
>    - ¿Qué llevo a la primera consulta (DNI, credencial, estudios)? → *No
>      sé.*
>    - ¿Qué pasa si no puedo ir o llego tarde? → *No sé.* ¿Hay algún aviso
>      mínimo para cancelar?
>    - Tengo dolor, ¿me pueden ver hoy? → *No sé.* ¿Hay lugar para urgencias,
>      o el bot le avisa a alguno de ustedes?
>    - ¿Atienden chicos? → *No sé.* ¿Desde qué edad?
>
> 7. **Cirugías:** en agosto me dijeron que las extracciones (incluidas las
>    muelas de juicio) conviene darlas a primera hora de la mañana o, si no, a
>    primera hora de la tarde. Hoy el bot no lo tiene en cuenta. ¿Tiene que ser
>    **siempre** así (si no hay lugar a esa hora, busca otro día), o es **una
>    preferencia** (ofrece primero esos horarios y, si no le sirven al
>    paciente, cualquier otro)?
>
> **J. Para cerrar**
>
> 8. ¿Hay algo que esperan que el bot haga y no hace? Y de lo que sí hace,
>    ¿hay algo que no les sirve o que harían distinto?

### Mensaje 3 — lo que necesitamos que hagan (pase a producción)

**Nota para Dueño** (2026-09-26): los trámites de Meta **no se les piden** y
no pagan nada: WhatsApp va por un integrador que pagamos nosotros
(`today's plan/integrador-whatsapp.md`, "Primero, dos cosas que cambian la
cuenta", punto 2). Lo único de Meta es que la cuenta tiene que ser de la
clínica (así lo piden Twilio y 360dialog), y se crea en la llamada del punto
2, guiada por nosotros. En el mensaje no se habla de costos de mensajes: el
abono es "todo incluido".

**Nota (2026-10-12):** la versión general de este mensaje, para cualquier
clínica, es `today's plan/guia-instalacion-cliente.md` (pasos C1-C7). Este
mensaje queda como está porque es el de la clínica actual y todavía no se
mandó. Si se manda la guía en su lugar, sirve igual.

> Para que el bot empiece a atender pacientes de verdad (la idea es a
> mediados de octubre), necesitamos esto de ustedes:
>
> **K. Lo que tienen que hacer**
>
> 1. **Sacar una línea nueva** (un chip que no esté usando WhatsApp, ni en
>    un celular ni en WhatsApp Business). Va a ser el número del bot.
> 2. **Una llamada de unos 15 minutos conmigo**, con el chip a mano y alguien
>    de la clínica que tenga Facebook. En la llamada creamos la cuenta de la
>    clínica en WhatsApp oficial y conectamos el número con un código que
>    llega por SMS. No hay que pagar nada ni cargar tarjeta: del resto de
>    WhatsApp nos ocupamos nosotros.
> 3. **Firmar el contrato de datos** (cómo cuidamos los datos de los
>    pacientes). Se los paso cuando esté listo.
> 4. **Cada uno, instalar la app de Chatwoot en el celular** con el usuario
>    que le creo (con el email de la pregunta 5 del mensaje 2). Es para
>    contestarle al paciente cuando el bot les pase una conversación.

### Lo que tiene Dueño (no se manda)

Recordatorio: esto no se les pregunta a los dentistas. Está en la sección 1,
con el detalle de qué bloquea cada cosa: los WhatsApp de Dentista B, Dentista C
y Dentista D (`clientes.numero`), el `consultorio_id` de Dentista C y qué pasa
con la 5ª dentista ("Camila").

### Anexo — para armar el cuestionario

Una fila por pregunta de los mensajes 1 a 3, para pasarla a un formulario (por
ejemplo con Claude Design) sin tener que interpretar el texto. En el
formulario, cada pregunta lleva el texto del mensaje y una casilla opcional de
"no sé / depende". Tipos de respuesta:
- **tabla por insumo**: una fila por insumo, con el campo que se indica;
- **opción**: se elige una;
- **texto**: respuesta libre;
- **corregir**: se muestra lo que contesta el bot hoy y se edita;
- **pedido**: casilla de "hecho" y un campo de notas.

| Id | Mensaje / bloque | Tema | Tipo | Opciones o campos |
|---|---|---|---|---|
| S1 | 1 / A | Unidades por envase | tabla por insumo | insumo (los 14 de la pregunta) → número de unidades y qué unidad (pares, unidades, etc.) |
| S2 | 1 / B | Rendimiento por envase | tabla por insumo | insumo (los 27 de la pregunta) → pacientes por envase + tratamientos en que se usa |
| S3 | 1 / C | Lo que está abierto | tabla por insumo | insumos "abierto/a" → casi lleno / mitad / casi vacío |
| S4 | 1 / D | Consumo por turno y por tratamiento | texto | una parte "en cualquier turno" y otra por cada uno de los 9 tratamientos |
| S5 | 1 / D | Insumos críticos | texto | lista libre (o elegir de la lista de insumos) |
| S6 | 1 / D | Turnos por semana | tabla por tratamiento | los 9 tratamientos → número por semana; aparte, texto libre para lo que se usa fuera de los turnos |
| S7 | 1 / E | Dónde y cada cuánto compran | texto + opción + fecha | lugares (texto); frecuencia: cada semana / cada 15 días / una vez por mes / otra; fecha de la próxima compra; Dentista A y B: compran juntos / uno compra por los dos |
| S8 | 1 / E | Margen al comprar | opción + número | justo hasta la próxima compra / un poco de más → días de margen (si no dicen nada, 7) |
| S9 | 1 / F | Recuento a mano | opción | una vez por mes / una vez por semana |
| S10 | 1 / F | Hora del repaso de la noche | hora | — |
| S11 | 1 / G | Rolisex, baberos, suctores | texto + opción | qué es rolisex (texto); baberos = campos descartables: sí / no; suctores = eyectores: sí / no |
| S12 | 1 / G | Lo que compran "para tener" | tabla libre | insumo → cantidad mínima |
| S13 | 1 / G | Composite sin separar por color | opción | sí, sirve / no (texto de por qué) |
| S14 | 1 / G | Insumos en cero | tabla por insumo | los 7 de la pregunta → cargar como "hay que comprar" / ya no lo usamos |
| C1 | 2 / H | Horario de cada dentista | tabla por dentista | dentista → días + desde / hasta |
| C2 | 2 / H | Teléfono | opción + texto | uno de la clínica / cada uno el suyo → cuál da el bot |
| C3 | 2 / H | A qué se dedica cada uno | tabla por dentista | dentista → especialidad (texto) |
| C4 | 2 / H | Obra social | varias | ¿a todos? (a todos / a algunos tratamientos); ¿para qué? (facturación / autorización previa / cartilla / otro); ¿obligatoria para el turno? (sí / no); ¿con cuáles trabajan? (lista); ¿cambia según el dentista? (sí / no) |
| C5 | 2 / H | Email de cada dentista | tabla por dentista | dentista → email |
| C6 | 2 / I | Preguntas frecuentes | corregir | las 13 preguntas de la lista, cada una con lo que contesta el bot hoy; al final, "qué más les preguntan" (texto) |
| C7 | 2 / I | Cirugías a primera hora | opción | siempre (si no hay lugar, otro día) / preferencia (se ofrece primero, si no cualquier horario) / no hace falta |
| C8 | 2 / J | Para cerrar | texto | qué falta que haga el bot / qué no les sirve |
| P1 | 3 / K | Línea nueva | pedido | — |
| P2 | 3 / K | Llamada de 15 minutos para conectar WhatsApp | pedido + opción | días y horarios en que pueden; quién de la clínica tiene Facebook (texto) |
| P3 | 3 / K | Contrato de datos | pedido | — |
| P4 | 3 / K | App de Chatwoot | pedido, uno por dentista | — |

## Próximos pasos

0. **(2026-09-26) Dueño manda los tres mensajes de la sección 6** el 26 o el
   27/09, o un cuestionario armado a partir del anexo de esa sección. El
   mensaje 3 (línea nueva, llamada de 15 minutos, contrato, Chatwoot) no lleva trámites de Meta. Lo que sigue
   de esta lista (1 y 2) queda reemplazado por esto.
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
