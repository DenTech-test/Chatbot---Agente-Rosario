# Telegram para los dentistas (idea, sin decidir)

> **Estado (2026-10-22):** idea de Dueño, evaluada por Claude, **pendiente de
> que Dueño la revise**. Nada construido ni decidido. Antes de construir hacen
> falta las dos respuestas de `## Qué falta decidir`. La idea hermana de
> reservas por web quedó aparte: `futuras mejoras/plan-economico-reservas-web.md`.

## La idea

Los pacientes siguen hablando con la clínica por WhatsApp, como hoy. Todo lo
que es **sistema ↔ dentista** (charla con el Asesor, avisos de cambios de
turno, derivaciones, stock, cierre del día) pasa a **Telegram**, que es
gratis. El motivo original es abaratar: el sistema le va a mandar muchos
avisos al dentista, y en WhatsApp cada uno se paga.

## Respuesta corta

Conviene, pero **no por la plata, que es poca**. Lo que más pesa es que saca
las **plantillas de Meta** y la **regla de las 24 h** de todo el lado del
dentista. Tiene dos riesgos reales: que los dentistas no lo adopten y cómo
lo vea el cliente al comprarlo. La obra es mediana-grande (tamaño L), y
conviene hacerla **antes de la primera clínica real o no hacerla**.

## 1. Costos: ahorra, pero menos de lo que parece

Cuenta con los supuestos de `today's plan/integrador-whatsapp.md`,
`## Cuántos mensajes hace una clínica` (clínica actual, 2 sillas, 256 turnos
por mes):

| Mensajes del bot al dentista por mes | Cantidad |
|---|---|
| Pregunta después del turno + respuesta (2 × 256) | 512 |
| Cierre del día | 32 |
| Stock | 60 |
| Avisos de cambios de turno, derivaciones, críticos (estimado) | ~100 |
| **Total** | **~700** |

- Meta: 700 × US$0,012 ≈ **US$8,4/mes**.
- Twilio cobra un recargo por cada mensaje, mandado o recibido. Con lo que
  contestan los dentistas suma unos **US$5-6** más (aproximado).
- **Ahorro total: ~US$14/mes en la clínica actual** y ~US$35 en una de 5
  sillas. Es más o menos el **15 %** de lo que se reserva para WhatsApp
  (US$95, `integrador-whatsapp.md`, `## Cuánto tiene que cubrir el abono`).

Lo de **OpenAI no cambia**: el Asesor piensa lo mismo le escribas por
WhatsApp o por Telegram. Y ese es el gasto grande (US$60-80/mes,
`today's plan/costo-por-clinica.md`).

## 2. Lo que se gana además de la plata (y pesa más)

- **No hacen falta plantillas para el dentista.** Hoy todo aviso al
  dentista que salga cuando él no escribió en las últimas 24 h tiene que ser
  una plantilla aprobada por Meta (`today's plan/pase-a-produccion.md`,
  decisión 2): derivación, cierre del día, recuento, pregunta por turno
  terminado y avisos de cambios. En Telegram no existe esa regla: el bot le
  escribe cuando quiere y con el texto que quiera. Es una tarea entera del
  pase a producción que desaparece en ese lado, y los textos se pueden
  cambiar sin esperar aprobación.
- **Botones.** Telegram deja poner botones debajo del mensaje (por ejemplo
  "✅ Se usó todo / ✏️ Corregir" en la pregunta de stock). Es más rápido para
  el dentista que escribir.
- **Separa lo personal.** Los avisos del sistema no se mezclan con los chats
  de pacientes y familia en el WhatsApp del dentista.
- Ya usamos Telegram para los avisos de errores (`Notificación de error`),
  así que la herramienta la conocemos.

## 3. Puntos negativos

1. **Adopción, que es el riesgo más grande.** En Argentina casi todos viven
   en WhatsApp; Telegram muchos lo tienen instalado y nunca lo abren. Si el
   dentista silencia la app o no la mira, no se entera de la cancelación de
   las 9, no contesta la pregunta de stock, y el sistema *parece* que anda
   peor. Eso le pega directo al resultado.
2. **Cómo se vende.** "Tu asistente te habla por WhatsApp" suena más simple
   que "bajate Telegram". Esto lo tiene que opinar el socio, porque es una
   cuestión comercial y no técnica.
3. **El dentista igual va a tener 3 apps.** Las derivaciones las contesta
   desde la app de Chatwoot, y eso no cambia. Quedaría con WhatsApp
   (personal), Telegram (el asistente) y Chatwoot (contestar pacientes). El
   tutorial tiene que dejar claro para qué es cada una.
4. **Telegram no identifica por teléfono.** En WhatsApp sabemos quién es el
   dentista por su número. En Telegram el bot recibe un número interno de
   chat, y el bot no le puede escribir a nadie que no haya tocado "Iniciar"
   antes. Hace falta un paso de vinculación: le mandás a cada dentista un
   link personal, lo toca y el sistema guarda su chat. Y una lista cerrada de
   quién puede hablarle, porque cualquiera puede encontrar un bot de Telegram
   y escribirle. Si eso queda mal hecho, un desconocido le habla al Asesor
   del dentista. **Es el punto de seguridad.**
5. **Un bot por clínica.** Se crea gratis en un minuto con BotFather, pero
   es un paso más en `today's plan/manual-instalacion.md` y una credencial
   más por clínica.

## 4. Cómo cambia Chatwoot

**Para los pacientes no cambia nada**: WhatsApp → Chatwoot → bot, y las
derivaciones se siguen contestando desde la app de Chatwoot.

Para el dentista hay dos caminos:

- **A (recomendado): bandeja de Telegram dentro de Chatwoot.** Chatwoot trae
  Telegram como canal. El dentista le escribe al bot de Telegram, el mensaje
  entra a Chatwoot igual que hoy y la recepción de n8n lo procesa casi igual.
  **Por qué:** reutiliza toda la entrada, los avisos que ya salen por
  Chatwoot, `scripts/probar.py` y las pruebas de `pruebas/casos.md`. Además
  se siguen viendo las charlas de los dentistas en un solo lugar.
- **B: Telegram directo en n8n, sin Chatwoot.** Un poco más rápido por
  mensaje, pero hay que armar una segunda entrada, otra forma de mandar y
  otra forma de probar. Más obra y dos caminos que mantener.

## 5. Qué tan difícil es construirlo

Tamaño **L** en el ciclo de trabajo. Esto es lo que se toca:

- **Base:** un campo nuevo con el chat de Telegram de cada dentista, más el
  paso de vinculación.
- **Entrada:** reconocer al dentista por la bandeja de Telegram y no por su
  teléfono, y la llave de la memoria del Asesor.
- **Todo lo que le escribe al dentista por su cuenta:** `Avisar derivación a
  dentista`, `Avisar a dentistas del consultorio` (stock: compras, críticos,
  lista), los crons de stock (cierre del día, pregunta por turno terminado,
  recuento), los avisos de renegociación y los avisos de cambios de turno que
  están por construirse (`today's plan/avisos-cambios-de-turno.md`). Hoy
  buscan "la conversación de WhatsApp del dentista en Chatwoot", así que hay
  que apuntarlos a la de Telegram.
- **Audios:** si los dentistas mandan notas de voz, revisar que la
  transcripción ande con los de Telegram.
- **Pruebas, documentación, manual de instalación y guía para la clínica**
  (`today's plan/guia-instalacion-cliente.md`: sumar "instalar Telegram y
  tocar el link").

**Cuándo hacerlo importa más que el tamaño.** Hoy no hay dentistas reales
usando el sistema. Si se hace después de que la clínica arranque por
WhatsApp, hay que mudar a los dentistas con el sistema andando. Además se
superpone con dos cosas que ya están en la cola: las plantillas del dentista
(que este cambio elimina) y los avisos de cambios de turno (que conviene
construir ya pensando en el canal final).

## Recomendación de Claude

Vale la pena, pero por las plantillas y la regla de las 24 h, no por los
US$14. Si las dos respuestas de abajo dan bien, se arma por el **camino A**,
**antes** de escribir las plantillas del dentista con el integrador.

## Qué falta decidir

1. **OK comercial del socio**: ¿un dentista va a aceptar bajarse Telegram?
2. **Preguntarle a los dentistas de la clínica actual** si usan Telegram o
   si lo instalarían. Si la respuesta es tibia, el ahorro no compensa el
   riesgo de que no lean los avisos.

## A confirmar si se avanza

- Que el canal de Telegram de nuestra versión de Chatwoot le pase los
  mensajes al agent bot igual que la bandeja de WhatsApp, y qué dato trae
  para identificar al contacto (no trae teléfono).
- Recargo real de Twilio por mensaje (el ahorro de arriba usa un valor
  aproximado).
