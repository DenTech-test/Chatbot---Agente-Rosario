# Avisar el plazo de vencimiento en el mensaje de apertura de la renegociación — pendiente

Este archivo es solo referencia. No forma parte de ningún plan activo. Nació
al desglosar el item K del plan maestro de mejora
(`today's plan/plan maestro de mejora/2-revision-de-sistema.md`) y su plan
`today's plan/renegociacion-vencida.md`.

## Qué quedó pendiente

El plan `renegociacion-vencida.md` agrega un barrido (`Schedule Trigger` cada
hora) que **vence** las renegociaciones abandonadas: si el paciente no cierra
el reagendo dentro de las 72 h desde que se creó la renegociación (o si el
turno ya pasó), el sistema marca la fila `vencida`, cancela el turno y le
manda un WhatsApp de cierre al paciente. Ese mecanismo se implementa igual
para Dentech.

Lo que **no** se implementó para Dentech es un agregado que estaba en el paso
3 del plan (Decisión 6): sumarle una frase al **mensaje de apertura** de la
cascada (el que se manda con `es_inicio = true`, ver el párrafo "[SISTEMA]"
de `## Identidad y rol` en
`prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`)
avisándole al paciente, desde el arranque, que tiene ~3 días para coordinar
un horario nuevo o el turno queda cancelado y va a tener que sacar otro.

## Por qué se dejó afuera para Dentech

Dentech **no trabaja con seña**. Perder el turno por no responder no tiene
ningún costo concreto para el paciente: no pierde plata, no hay penalización.
En ese contexto, avisarle el plazo de entrada suena a presión innecesaria y
un poco fría, sin que aporte nada — el vencimiento igual ocurre en silencio a
las 72 h y ahí recién el paciente recibe la notificación de cierre, que para
una clínica sin seña alcanza.

## Cuándo debería aplicarse

En una clínica que **sí trabaje con seña** (o con una política de cancelación
estricta / penalización por ausencia). Ahí el paciente tiene plata en juego:
si la renegociación vence, pierde la seña o queda con una deuda/penalización.
En ese caso el aviso del plazo en el mensaje de apertura deja de ser presión
gratuita y pasa a ser información que el paciente necesita sí o sí, para que
el vencimiento no lo agarre por sorpresa con una consecuencia económica.

También puede tener sentido en una clínica con demanda muy alta y turnos
escasos, donde dejar un turno "reservado" 72 h sin confirmar tiene un costo
de oportunidad real.

## Próximo paso cuando se retome

1. En `prompt-renegociacion-turno.md`, en el párrafo "[SISTEMA]" de
   `## Identidad y rol` (el que gobierna el mensaje de apertura, no cada
   respuesta), sumar una frase natural: si no se coordina un horario nuevo en
   unos días (~3), el turno queda cancelado automáticamente y hay que sacar
   uno nuevo. Redactarla en el mismo tono cálido del resto del prompt, sin
   sonar a amenaza. Subir la versión del prompt y pegar en n8n (Testing
   primero).
2. Si para esa clínica hay seña de por medio, ajustar el texto para nombrar
   la consecuencia real (ej. "si no llegamos a coordinar, se pierde la seña").
3. Revertir la nota de "diferido" de la Decisión 6 y del paso 3 de
   `renegociacion-vencida.md` (si ese plan todavía está abierto) o dejar
   registrado el cambio donde corresponda.
4. Retest: el mensaje de apertura incluye la aclaración del plazo; las
   respuestas siguientes del bot **no** la repiten en cada turno.
