# Plan económico: reservas por web (idea para después)

> **Estado (2026-10-22): decidido por Dueño, NO se hace ahora.** Se sigue con
> el bot por WhatsApp: cambiarlo hoy cuesta más de lo que ahorra. Queda
> registrado para más adelante, en dos casos:
> 1. **Como plan más barato para las clínicas que lo prefieran.**
> 2. **Si nosotros queremos bajar el gasto** en alguna clínica.

## La idea de producto: dos planes

- **Plan completo (el de hoy):** el bot atiende por WhatsApp como una
  persona: agenda, cambia, cancela, contesta y renegocia. Para clínicas con
  mucho movimiento de pacientes por WhatsApp, que no pueden perder ese
  contacto.
- **Plan económico (este documento):** las reservas se hacen en una página
  web tipo Calendly. WhatsApp queda para recordatorios, avisos y dudas. Para
  clínicas que prefieren pagar menos y aceptan perder un poco de contacto con
  el paciente.

**Por qué tiene sentido como segundo plan y no como reemplazo:** el ahorro
es grande (~US$75-90 por mes por clínica, tabla de abajo), pero sale de
apagar lo que le da más valor al producto. Ofrecido como opción, la clínica
elige ese trade-off; no se lo imponemos a todas.

## Abierto: quién contesta las dudas en el plan económico

Se averigua cuando se retome. Opciones que planteó Dueño:

- **Un agente en la misma página web** que contesta las preguntas
  frecuentes.
- **El agente que vive en el WhatsApp de la clínica** (el que manda los
  recordatorios) también contesta las dudas frecuentes, y deriva al dentista
  solo lo que no sabe.
- (La versión evaluada abajo: el bot no contesta y deriva todo al dentista.)

Cualquiera de las dos primeras suma algo de costo de OpenAI y saca trabajo
al dentista. La cuenta de abajo se rehace con la opción elegida.

---

# Evaluación (22/10, como reemplazo total del bot)

## Cómo la entendí

- **Reservas por una página web** tipo Calendly: el paciente elige día,
  horario y dentista. Supongo que cambiar y cancelar también van por la
  página (con un link personal), porque si no el bot tendría que seguir
  haciéndolo.
- **WhatsApp queda solo para:** recordatorios, avisos al paciente y
  consultas. Ante una consulta, el bot no contesta: dice "te paso con un
  dentista" y el dentista responde desde la app de Chatwoot.
- **Dentistas por Telegram** (`futuras mejoras/telegram-para-dentistas.md`).

Si alguna de estas suposiciones está mal, cambia la cuenta (sobre todo si el
bot sigue contestando preguntas frecuentes en vez de derivar todo).

## Costos por mes, clínica actual (2 sillas, 256 turnos)

Mismos supuestos que `today's plan/integrador-whatsapp.md`.
"Real" es lo que se gasta, sin el margen ×2 del abono.

| | Hoy (todo por WhatsApp + bot) | Hoy + Telegram para dentistas | Web + Telegram (idea 2) |
|---|---|---|---|
| Mensajes que cobra Meta | 1.876 | ~1.180 | ~770 (512 recordatorios + ~256 confirmaciones de reserva; las respuestas entran en las 1.000 gratis) |
| WhatsApp real (Meta + Twilio) | ~US$47 | ~US$33 | ~US$15-18 |
| OpenAI | US$60-80 | US$60-80 | ~US$10-20 (el Cerebro casi no trabaja: solo deriva) |
| **Total real** | **~US$110-125** | **~US$95-110** | **~US$30-40** |

**Lo que muestra la tabla:** la idea 2 ahorra de verdad, unos **US$75-90 por
mes por clínica**. Pero el ahorro grande **no viene de WhatsApp, viene de
OpenAI**: lo caro es el bot conversando, no los mensajes.

## Lo que se pierde (y es mucho)

1. **Se pierde lo que vendemos.** El producto es "una persona que te agenda
   por WhatsApp" (memoria `feedback_bot_lo_mas_humano_posible`). Una página
   de turnos online es algo que ya existe en muchas herramientas, algunas
   gratis (Google Calendar tiene páginas de reserva incluidas en Workspace).
   Bajar el costo US$80 no sirve si el abono que se puede cobrar baja más que
   eso. Esto lo tiene que medir el socio.
2. **Más trabajo para el dentista, que es lo contrario de lo prometido.** Si
   toda consulta se deriva ("¿cuánto sale una limpieza?", "¿atienden el
   sábado?", "¿puedo ir con mi hijo?"), el dentista vuelve a contestar todo a
   mano. Hoy el bot le saca eso de encima.
3. **Pacientes que abandonan.** Mandar un link es un paso más: mucha gente
   (sobre todo grande) prefiere escribir "¿tenés algo el martes a la
   tarde?" y que le contesten. Cada paciente que no termina la reserva es un
   turno perdido para la clínica.
4. **El teléfono deja de venir garantizado.** Por WhatsApp sabemos el número
   real del paciente. En la web lo escribe él: si se equivoca, no le llegan
   los recordatorios; si alguien pone datos falsos, reserva turnos
   fantasma. Para evitarlo hay que verificar el número con un código por
   WhatsApp, que es otro mensaje pago y otro paso para el paciente.
5. **La renegociación pierde gracia.** Hoy el bot negocia con el paciente
   cuando el dentista bloquea un horario. En la idea 2 sería "tu turno se
   cayó, elegí otro en este link", más frío y con más abandono.

## Qué habría que construir

Tamaño **XL**: es un rediseño, no un cambio.

- **Una página web pública** que hoy no existe: elegir dentista, día y
  horario, datos del paciente y verificación del teléfono. Con el idioma
  (español/portugués) y la marca de cada clínica.
- **Una puerta pública a la disponibilidad y a la base**, abierta a internet:
  límite de pedidos, protección contra robots y contra reservas falsas. Es
  el frente de seguridad más delicado del proyecto
  (`today's plan/defensa-de-seguridad.md`).
- **Links personales** para cambiar o cancelar, con una llave que no se
  pueda adivinar.
- **Rehacer** el Cerebro (pasa a solo derivar), dejar de usar Agendar,
  Cancelar y Reagendar del paciente, y cambiar la renegociación.
- Todo lo de `telegram-para-dentistas.md`, si va con Telegram.

Mucho de lo ya construido y probado para el paciente queda sin uso, y la
salida de fin de octubre se corre varias semanas.

## Comparación

| | Sistema actual | Actual + Telegram | Web + Telegram (idea 2) |
|---|---|---|---|
| Costo real por mes | ~US$110-125 | ~US$95-110 | ~US$30-40 |
| Valor para la clínica | Alto: el bot atiende como una persona | Igual | Bajo: parecido a herramientas que ya existen |
| Trabajo del dentista | Bajo | Bajo | Alto (contesta todas las consultas) |
| Pacientes que completan la reserva | Alto | Igual | Más bajo (link, verificación) |
| Obra | Ya está | L | XL, rediseño |
| Riesgo para la salida de fin de octubre | Ninguno | Bajo si se hace ya | Alto |

## Recomendación de Claude (como reemplazo del bot)

**No reemplazar el bot por una página web.** El ahorro existe, pero sale de
apagar la parte que le da valor al producto, y la prioridad 1 es el
resultado (memoria `feedback_resultado_antes_que_costo`). Además, el costo
actual ya entra en el abono.

Si la preocupación es el costo, las palancas que no tocan el valor son:

1. **Telegram para los dentistas** (`telegram-para-dentistas.md`): ahorra US$14-35 y además saca
   las plantillas del dentista.
2. **Seguir bajando lo de OpenAI**, que es el gasto grande
   (`today's plan/reduccion-tokens-openai.md`, escalón 5 en adelante).
3. **La web como algo que se suma, no que reemplaza:** un link de reserva
   para el que lo prefiera (Instagram, Google Maps, la web de la clínica),
   con el bot siguiendo igual en WhatsApp. Encaja con el panel web que ya
   está en la lista (`futuras mejoras/panel-central.md`, que ya prevé la
   agenda), y se haría después de la salida.

## Qué falta decidir

- Que el socio diga cuánto se puede cobrar con bot y cuánto sin bot. Con ese
  número se ve si los US$80 de ahorro compensan.
