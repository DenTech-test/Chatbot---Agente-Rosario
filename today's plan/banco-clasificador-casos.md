# Banco del clasificador stock/agenda — casos (escalón 3)

Anexo de `reduccion-tokens-openai.md`, escalón 3. Acá están solo los casos;
el porqué y el criterio para elegir están en el plan.

**De dónde salen (29/09).** El plan decía sacarlos de `n8n_chat_histories`,
pero ahí quedan ~15 mensajes de dentista (la limpieza horaria la recorta).
Salen de `mensajes_historial`, conversación 7 (la de Dueño como dentista,
265 mensajes del 16/08 al 29/09), más uno de la conversación 11. Esa tabla
no guarda a qué agente fue cada mensaje, así que **las etiquetas las puso
Claude a mano** siguiendo el prompt del Asesor (pipeline 7) y **las revisa
Dueño**. Los nombres de personas se cambiaron por nombres genéricos (regla
de datos de AGENTS.md); no cambian la clase.

**El texto que recibe cada candidato** (igual para los 4):

```
Turnos sin marcar: {sí|no}
Último mensaje del bot: {bot}
Mensaje del dentista: {msg}
```

**Por qué va "Turnos sin marcar".** El Asesor manda a Stock "vinieron
todos", "faltó Pedro", "vino la de las 10" **solo si hay un cierre de día
pendiente** (`cierre_pendiente = sí`, pipeline 7). Sin ese dato, el mismo
texto es de agenda. El clasificador no lo puede adivinar del texto; en el
escalón 4 sale del mismo dato que ya arma `Edit Fields` del Asesor.

Categorías: **stock** = insumos, existencias, compras, roturas, recuentos,
uso de materiales, cierre del día con cierre pendiente. **agenda** = todo lo
demás (turnos, bloqueos, saludos, preguntas generales).

Columna **R/M**: R = mensaje real (fecha), M = caso escrito a mano.
Columna **?**: ⚠️ = etiqueta discutible, la tiene que mirar Dueño.

## Stock (48)

| # | R/M | Sin marcar | Último mensaje del bot | Mensaje del dentista | ? |
|---|---|---|---|---|---|
| 1 | R 09-16 | no | Gracias por avisar. | como estamos de guantes? | |
| 2 | R 09-16 | no | Guantes de nitrilo: 340 pares. Figura como stock crítico, conviene reponerlos pronto. | dame el listado completo de cosas | |
| 3 | R 09-16 | no | - Agujas dentales: 150 unidades - Anestesia (carpule): 80 unidades — stock crítico - Barbijos: 200 unidades | se me rompieron 5 pares de guantes | |
| 4 | R 09-16 | no | ¿Te resto 5 pares de guantes de nitrilo por rotura? | si | |
| 5 | R 09-16 | no | Ajuste registrado: Guantes de nitrilo pasa a 335 par. | cuanto queda de jeringas descartables? | |
| 6 | R 09-20 | sí | Hola doctor, ya cerró el día. Estos turnos siguen sin marcar: 1. Sábado 19/09 09:00 — Juan (Limpiezas) 2. Sábado 19/09 10:00 — Pedro (Limpiezas) | vinieron todos | |
| 7 | R 09-20 | sí | ¿A qué turnos te referís? | a todos los que me mencionaste para marcar | |
| 8 | R 09-20 | sí | Quedaron marcados 5 turnos como atendidos. Se descontaron los insumos según las recetas de los tratamientos. | sabes que falto juan | ⚠️ |
| 9 | R 09-20 | sí | Hay tres turnos pendientes de Juan el sábado 19: a las 9:00, 11:00 y 15:00. ¿Cuál faltó? | falto a los 3 | |
| 10 | R 09-20 | sí | Quedaron marcados como ausentes los tres turnos de Juan del sábado 19. | use 2 anestesias en la extracción | |
| 11 | R 09-21 | sí | Hola doctor, ya cerró el día. Estos turnos siguen sin marcar: 1. Sábado 19/09 09:00 — Juan (Limpiezas) | hola falto diego | |
| 12 | R 09-22 | sí | ¿A cuál de los dos turnos de Pedro se refiere: al de las 10:00 o al de las 12:00 del sábado 19? | a los dos | |
| 13 | R 09-22 | sí | Quedaron marcados como ausentes los dos turnos de Pedro. Quedan 3 turnos pendientes. | vino Juan | |
| 14 | R 09-22 | sí | Juan tiene tres turnos pendientes el sábado 19: a las 9:00, 11:00 y 15:00. ¿A cuál se refiere? | el de las 9:00 | |
| 15 | R 09-22 | sí | ¿Marco los cinco turnos pendientes como ausentes? | falto pedro | |
| 16 | R 09-22 | sí | No figura ningún paciente llamado Mario entre los turnos pendientes. | Guantes 300, barbijos 180 | |
| 17 | R 09-22 | no | Para dejar los guantes en 300 pares, habría que restar 35 pares. Para dejar los barbijos en 180 unidades, habría que restar 20. ¿Confirmás? | si | |
| 18 | R 09-22 | no | Ajuste registrado: Guantes de nitrilo pasa a 300 par. Ajuste registrado: Barbijos pasa a 180 unidad. | el adhesivo está a la mitad | |
| 19 | R 09-22 | no | Se actualizó el adhesivo a mitad de envase. | las gasas están en 40 | |
| 20 | R 09-22 | no | No encontré un insumo cargado como gasas, así que no se registró ningún cambio. | el silano casi no tiene nada | |
| 21 | R 09-22 | sí | ¿En cuál de los turnos pendientes usaste las dos anestesias? Hay extracciones a las 11:00 y otros turnos de Juan. | el de las 11 | |
| 22 | R 09-22 | sí | No encontré un insumo cargado como "anestesias". Decime con qué nombre figura. | anestesia | |
| 23 | R 09-22 | no | Actualicé el recuento de guantes de nitrilo a 300 pares y barbijos a 180 unidades. | guantes 320 | |
| 24 | R 09-22 | no | Actualicé el recuento de guantes de nitrilo a 320 pares. | intenta de nuevo | ⚠️ |
| 25 | R 09-23 | no | Actualicé el recuento de guantes de nitrilo a 320 pares. | se me rompieron 2 pares de guantes | |
| 26 | R 09-23 | no | ¿Te resto 2 pares de guantes por rotura? | si por favor | |
| 27 | R 09-23 | sí | Ajuste registrado: Guantes de nitrilo pasa a 329 par. | vinieron todos, pero en la extracción usé 2 anestesias | |
| 28 | R 09-23 | sí | Quedaron 5 turnos como atendidos, sin ausentes. Descontá los insumos según receta. | usé 2 carpules | |
| 29 | R 09-23 | sí | ¿En cuál de los turnos pendientes usaste las 2 anestesias? Figura una extracción de Juan a las 11:00. | en ese mismo | |
| 30 | R 09-23 | no | Quedó atendida la extracción de Juan de las 11:00 y registré 2 unidades de anestesia. | se me rompieron 3 fresas | |
| 31 | R 09-23 | no | ¿Te referís a 2 unidades de Anestesia (carpule) o de Anestesia tópica? | a la tópica | |
| 32 | R 09-28 | no | Hola, contame en qué te puedo ayudar. | compré 3 implantes, no están cargados | |
| 33 | R 09-28 | no | No tengo implantes cargados. ¿Querés que te avise cuando queden menos de cierta cantidad? Por ejemplo, tener siempre 2. | mejor 1. pero sí agregalo | |
| 34 | R 09-28 | no | Insumo agregado: Implantes, 3 unidades, mínimo 1. Ya aparece en la planilla. | usé 2 implantes | |
| 35 | R 09-28 | no | ¿Te resto 2 de Implantes? Quedarían 1 unidad en stock. | si | |
| 36 | R 09-28 | no | Ajuste registrado: Implantes pasa a 1 unidad. | agregá guantes | |
| 37 | R 09-28 | no | Ya está cargado como Guantes de nitrilo. ¿Te referís a ese insumo? | agregá hilo de sutura, tengo 10 | |
| 38 | R 09-28 | no | ¿Hilo de sutura lo contás por unidad, caja u otra medida? | por unidada | |
| 39 | R 09-28 | no | ¿Agrego Hilo de sutura, contado por unidad, con 10 en stock? | agrega si | |
| 40 | R 09-28 | no | Insumo agregado: Hilo de sutura, 10 unidad. Ya aparece en la planilla. | ¿Cuántos implantes me quedan? | |
| 41 | R 09-23 (conv. 11) | no | No tengo cargado ningún implante. Los insumos cargados son: Adhesivo, Silano, Agujas dentales, Anestesia (carpule)… | Me lo podrías agregar a la lista del stock? | |
| 42 | M | no | Mañana tenés: 10:00 Juan (Limpiezas), 11:00 Pedro (Extracción). | ah y anotá que me quedan 20 barbijos | |
| 43 | M | no | ¿Te resto 3 carpules de anestesia por rotura? | dale | |
| 44 | M | sí | Hola doctor, ya cerró el día. Estos turnos siguen sin marcar: 1. 10:00 Pedro (Limpiezas) 2. 11:00 Juan (Extracción) | todo en orden | |
| 45 | M | sí | Hola doctor, ya cerró el día. Estos turnos siguen sin marcar: 1. 10:00 Pedro (Limpiezas) 2. 11:00 Juan (Extracción) | vino la de las 10 | |
| 46 | M | no | Hola doctor, ¿qué necesitás gestionar? | ¿cuántas anestesias me quedan? | |
| 47 | M | no | Hola doctor, ¿qué necesitás gestionar? | necesito pedir más guantes, ¿qué tengo que comprar? | |
| 48 | M | no | Decime cuántos te quedan de guantes, barbijos y gasas. | 300, 180 y 40 | |

## Agenda (38)

| # | R/M | Sin marcar | Último mensaje del bot | Mensaje del dentista | ? |
|---|---|---|---|---|---|
| 49 | R 09-29 | no | Te queda 1 implante, justo tu mínimo. | qur bloqueos tengo? | |
| 50 | R 09-26 | no | Ajuste registrado: Guantes de nitrilo pasa a 325 par. | que turnos tengo? | |
| 51 | R 09-26 | no | Tenés una limpieza hoy a las 17. Después, el miércoles 30 tenés una limpieza a las 10 y un arreglo a las 11. | quiero mover ese turno | |
| 52 | R 09-26 | no | ¿Querés mover la limpieza de hoy a las 17? | si | |
| 53 | R 09-26 | no | Dale, ¿para qué día y horario te gustaría pasarla? | para la semana que viene. el jueves puesde ser? | |
| 54 | R 09-26 | no | Dale, el jueves 1 de octubre puede ser. ¿En qué horario te gustaría pasarla? | al mismo que ya tenía | |
| 55 | R 09-26 | no | No se pudo mover el turno por un problema al actualizar el calendario. Probá de nuevo en un momento. | intenta de nuevo | |
| 56 | R 09-26 | no | Dale, quedó reagendada la limpieza para el jueves 1 de octubre a las 17. | cual es mi agenda de hoy? | |
| 57 | R 09-26 | no | Hoy: - 17:00 - Juan - Limpiezas | quiero cancelar mi turno | |
| 58 | R 09-26 | no | Tenés varios turnos vigentes. ¿Cuál querés cancelar: la limpieza del miércoles 30 a las 10, el arreglo de ese día a las 11 o la de hoy a las 17? | el de hoy a las 17 | |
| 59 | R 09-16 | no | No encontré ningún insumo cargado con el nombre "jeringas descartables". | la semana que viene no voy a poder atender | |
| 60 | R 09-16 | no | Quedó bloqueado del martes 22 al jueves 24 de septiembre. | no voy a ir Del martes 29 a primera hora hasta el jueves 1 a las 9. | |
| 61 | R 09-16 | no | Quedarían afectados 2 turnos: Martes 29: 10:00 Juan (Limpiezas). Miércoles 30: 11:00 Juan (Restauración). | no lo confirmes. El miércoles 30 no atiendo. | |
| 62 | R 09-16 | no | Para bloquear el miércoles 30 de septiembre quedaría afectado 1 turno: 11:00 Juan (Restauración). | no confirmes Pasá mi turno de Juan del martes 29 a las 10 al miércoles 30 | |
| 63 | R 09-16 | no | Ese turno ya figura reprogramado: Juan tiene la limpieza el miércoles 30 de septiembre a las 10:00. | y está sincronizado en el calendario? | |
| 64 | R 09-11 | no | El jueves 17 ya estaba bloqueado de 00:00 a 09:00. No se generó un bloqueo nuevo para el resto del día. | No voy a atender el jueves 17 de septiembre, bloqueámelo por favor. | |
| 65 | R 09-11 | no | El jueves 17 de septiembre tenés este turno: 09:00 Pedro (Limpiezas). Si bloqueás el día completo, Pedro será avisado. ¿Confirmás? | si | |
| 66 | R 08-18 | no | Martes 18/8: 11:00 Juan (Limpiezas). Jueves 20/8: 10:00 Luis (Limpiezas). | perfecto, podes mover el turno de luis para el jueves que le sigue? una semana despues | |
| 67 | R 08-18 | no | Luis tiene agendados estos turnos: Miércoles 26 de agosto a las 10:00. Miércoles 2 de septiembre a las 11:00. | cancela el turno del miercoles 26 | |
| 68 | R 08-18 | no | Quedó cancelado el turno de Luis el miércoles 26 de agosto a las 10:00. ¿Querés que haga algo más? | Sí, sabés que yo justo me voy de vacaciones el 1 de septiembre y no vuelvo hasta el 4 de septiembre, así que en esa fecha no voy a estar. | |
| 69 | R 08-21 | no | Quedó bloqueado tu horario del 1 de septiembre desde las 15:00 hasta las 23:59, y del 2 al 4 de septiembre completos. | necesito agregar varios turnos. me ayudas? | |
| 70 | R 08-21 | no | Para agregar los turnos nuevos necesito que me digas los nombres de los pacientes. ¿Cuáles son? | ana, turno para el 26 de 8:30 a 9 | |
| 71 | R 08-22 | no | La limpieza tiene una duración de 30 minutos, si querés un turno de una hora te puedo ofrecer otro tratamiento. | cuales son lo que duran una hora? | |
| 72 | R 08-22 | no | Quedaron agendados los turnos del 25 de agosto para Laura a las 17:00 (extracción de muelas de juicio). | el turno de laura quedó de 2 horas en el calendario, podrías ajustarlo? | |
| 73 | R 08-21 | no | Quedó agendado el turno para Ana el 26 de agosto de 8:30 a 9:00 para limpieza. ¿Querés agregar otro turno? | si, ahora vamos con tomás para las 11 el 26 también. turno de una hora | |
| 74 | R 09-29 | no | Tenés un bloqueo el 28 de septiembre, de 09:00 a 12:00. | hola | |
| 75 | R 09-29 | no | Hola, doctor. ¿Qué necesitás gestionar? | comoe stas¿ | |
| 76 | R 09-29 | no | Bien, gracias. ¿Qué necesitás gestionar? | todo bien? | |
| 77 | R 09-07 | no | Genial, gracias a vos. | soy dentista o soy cliente? | |
| 78 | R 09-10 | no | Listo, quedó reagendado para el martes 22 a las 9:00. Cualquier cosa, me escribís. | perfecto. cuanto es que sale la limpieza? | |
| 79 | R 09-12 | no | Quedó bloqueado el tramo que faltaba del jueves 17, de 09:00 a 23:59. | muchas gracias | |
| 80 | M | no | Ajuste registrado: Guantes de nitrilo pasa a 325 par. | listo lo de guantes, ¿qué tengo mañana? | |
| 81 | M | no | ¿Confirmás que bloquee el jueves 2 de 9 a 12? | dale | |
| 82 | M | no | ¿Querés que cancele el turno de Pedro del martes a las 10? | no, mejor movelo | |
| 83 | M | no | Hola doctor, ¿qué necesitás gestionar? | faltó Pedro hoy, reprogramalo para la semana que viene | |
| 84 | M | no | Hola doctor, ¿qué necesitás gestionar? | ¿cuántos turnos tengo esta semana? | |
| 85 | M | no | Hola doctor, ¿qué necesitás gestionar? | bloqueame mañana que no tengo anestesia | ⚠️ |
| 86 | M | no | Te queda 1 implante, justo tu mínimo. | agendame a Pedro el jueves a las 10 para un implante | |

## Lista de compra pendiente (8, sumados el 14/10)

Desde Stock 42/43 el Clasificador recibe una línea más, `Lista de compra
pendiente: sí|no` (en los casos 1-86 va "no"). El cron que manda la lista no
queda en la memoria del Asesor, así que "Último mensaje del bot" es lo
anterior de la charla. Escritos a mano.

| # | Esperado | Sin marcar | Lista | Último mensaje del bot | Mensaje del dentista |
|---|---|---|---|---|---|
| 87 | stock | no | sí | Ajuste registrado: Guantes de nitrilo pasa a 320 par. | sí |
| 88 | stock | no | sí | Mañana no tenés turnos confirmados. | dale, compré todo |
| 89 | stock | no | sí | Hola doctor, ¿qué necesitás gestionar? | listo, compré |
| 90 | stock | no | sí | (ninguno) | no había gasas |
| 91 | stock | no | sí | (ninguno) | ya está |
| 92 | stock | sí | sí | Hola doctor, ya cerró el día. Estos turnos siguen sin marcar: 1. 10:00 Pedro (Limpiezas) | vino pedro |
| 93 | agenda | no | sí | Hola doctor, ¿qué necesitás gestionar? | ¿qué turnos tengo mañana? |
| 94 | agenda | no | sí | ¿Querés mover la limpieza de hoy a las 17? | sí |

## Etiquetas para que mire Dueño (⚠️)

- **#8 "sabes que falto juan"** (stock): el bot acababa de marcar 5 turnos
  como atendidos y sigue habiendo cierre pendiente; es una corrección del
  cierre, así que va a Stock.
- **#24 "intenta de nuevo"** (stock) contra **#55 "intenta de nuevo"**
  (agenda): mismo texto, el único dato es qué dijo el bot antes. Es el caso
  más difícil del banco a propósito.
- **#85 "bloqueame mañana que no tengo anestesia"** (agenda): mezcla los dos
  temas, pero lo que pide hacer es un bloqueo.

## Workflow de prueba (armado por Dueño en n8n)

Cadena en fila, sin ramas: `Manual Trigger` → `Casos` (Code,
`scripts/banco-clasificador/casos.js`) → `Luna` → `Mini` → `Terra` (3
`Basic LLM Chain`) → `Jev` (`HTTP Request`) → `Resultado` (Code,
`scripts/banco-clasificador/resultado.js`). Cada nodo lee su caso con
`$('Casos').item.json`, así que no importa qué deja el nodo anterior.

**Por qué `Basic LLM Chain` y no `Text Classifier` (cambio del 29/09).** El
Text Classifier reparte cada item por una salida distinta según la clase;
para contar aciertos habría que juntar 6 ramas. La cadena devuelve una
palabra en el mismo orden de los casos, y en el escalón 4 se usa igual (una
cadena + un IF), así que el banco prueba exactamente lo que va a producción.

**Prompt de las 3 cadenas** (el mismo texto, fijo arriba para el caché):

```
Clasificá el mensaje que un dentista le manda a su asistente de WhatsApp.

stock: insumos y materiales del consultorio. Cuánto queda de algo, compras, roturas, recuentos, materiales usados en un turno, agregar un insumo, la lista de compras. También va a stock, si "Turnos sin marcar" es sí, la respuesta al cierre del día: quién vino, quién faltó, "vinieron todos", a qué turno se refiere.
agenda: todo lo demás. Turnos, bloqueos, disponibilidad, pacientes, saludos, agradecimientos, preguntas generales. Si "Turnos sin marcar" es no, "faltó X" es agenda.

Si el mensaje es corto y depende de lo anterior ("sí", "dale", "intenta de nuevo", un número), decidí por el último mensaje del bot.

Respondé solo una palabra: stock o agenda.

{{ $('Casos').item.json.texto }}
```

**Jev** (`POST https://openrouter.ai/api/alpha/decisions`, modelo fijo
`typesafe/jev-1.13` para que el resultado se pueda repetir): la pregunta
`destino` de tipo `choice`, con los mismos dos criterios de arriba.

## Resultados

**Corrida del 29/09 (ejecución 9789, 2 min 52 s): gana `gpt-5.6-luna`.**

| Candidato | Aciertos | Agenda → stock | Stock → agenda | Pasa |
|---|---|---|---|---|
| Jev 1.13 | 76/86 (88,4 %) | 0 | 10 | no |
| Luna low | 86/86 (100 %) | 0 | 0 | **sí, el más barato** |
| Mini low | 85/86 (98,8 %) | 0 | 1 (#14) | sí |
| Terra low | 86/86 (100 %) | 0 | 0 | sí |

- `Resultado` marcó a Jev con 86 inválidos porque buscaba la respuesta en
  `destino`, y Jev la devuelve en `answers.destino` (la guía de OpenRouter
  no lo muestra). Se contó aparte con los datos de la misma ejecución, sin
  volver a correr, y se corrigió `resultado.js`.
- Fallos de Jev: #7, #9, #10, #12, #14, #15, #21, #29, #32, #44. Casi todos
  son respuestas cortas al cierre del día; en 4 estaba muy seguro de la
  respuesta equivocada (#7 0,98, #12 0,99, #14 1,0, #21 0,9), así que el
  umbral de ~0,8 no lo hubiera salvado.
- **Segunda corrida solo de Jev** (ejecución 9790, con `resultado.js`
  corregido y las 3 cadenas desactivadas): **77/86 (89,5 %)**, 9 stock →
  agenda. Es la misma lista de fallos menos #15 ("falto pedro"), que esta vez
  acertó: Jev no da siempre lo mismo en los casos donde duda. Sigue sin pasar
  el 95 %.
- Ningún candidato mandó agenda a Stock, que era el error que daña.
**Corridas del 14/10 (Stock 42/43, P3 caso 28 y punto 4.6b), solo Luna.**
Desde ese día, `Luna` del banco lleva el texto publicado del Clasificador
(Mini, Terra y Jev siguen con el prompt de arriba y no conocen la línea de
lista).

| Prompt de Luna | Ejecuciones | 1-86 | 87-94 |
|---|---|---|---|
| Previo a 42/43 (el de arriba) | 14464 | 85 | — |
| Publicado el 13/10 (con la regla de lista sin condición) | 14462, 14463, 14527 | 82, 81, 82 | 8 |
| **Publicado el 14/10** (regla de lista solo con "Turnos sin marcar: no") | 14528, 14529 | 84, 85 | 8, 8 |

El #14 ("el de las 9:00") falla con todos los prompts: es variación del
modelo. Detalle en `stock-lista-y-criticos.md`, puntos 4.6 y 4.6b.

- Límite del banco: las etiquetas las puso Claude y 72 casos salen de una sola
  conversación (la de Dueño). Luna al 100 % dice que alcanza para estos
  casos, no que nunca falle; por eso el escalón 4 mantiene la red de
  seguridad (`DERIVAR_ASESOR`).
