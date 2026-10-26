# Qué integrador de WhatsApp usar (Argentina y Brasil)

*2026-09-26. Precios consultados ese día. Fuentes y lo que falta confirmar:
`integrador-whatsapp-proceso.md`.*

## Para qué es esto

Dueño y su socio eligieron usar un **integrador** (una empresa que revende
WhatsApp oficial) en lugar de conectarse directo con Meta. Cada clínica paga
**un abono fijo por mes** y nosotros pagamos con eso OpenAI, WhatsApp, el
servidor, etc. Lo que cuesta de verdad el integrador lo sabemos solo
nosotros.

Este documento responde tres cosas:
1. Cuánto sale WhatsApp por clínica, según el tamaño.
2. Qué integrador conviene en Argentina y cuál en Brasil.
3. Cuánto del abono tiene que cubrir WhatsApp.

## Primero, dos cosas que cambian la cuenta

**1. Desde el 1/10/2026, Meta cobra casi todo lo que manda el bot.** Hasta
ahora, contestarle a un paciente que escribió primero era gratis. Desde
octubre:
- las primeras **1.000 respuestas por mes, por número**, son gratis;
- las demás se cobran a la tarifa más barata de Meta ("utilidad"): alrededor
  de **US$0,012 cada una en Argentina** y **US$0,008 en Brasil**;
- los avisos que manda el bot por su cuenta (recordatorio de turno, cierre
  del día, pregunta después del turno) se cobran a esa misma tarifa **desde el
  primero**.

Los mensajes que **manda el paciente** no le cuestan nada a nadie en Meta.
Twilio sí cobra un recargo por ellos.

**2. El integrador no nos saca de Meta: cada clínica tiene su cuenta de
Meta, pero no hace trámites ni paga.** Meta igual tiene que aprobar el número,
el nombre y las plantillas, y cada número cuelga de una cuenta de empresa en
Meta. Con Twilio y con 360dialog, **esa cuenta es de la clínica y la crea la
clínica**. Twilio no deja colgar los números de los clientes de una cuenta
nuestra, y 360dialog dice que "cada cliente crea y es dueño de su propia
cuenta" (revisado el 26/09, fuentes en el `-proceso.md`). Así queda:

- **La clínica**: saca la línea nueva y hace **una llamada de ~15 minutos con
  nosotros**. En la llamada, alguien de la clínica entra con su Facebook, crea
  la cuenta de empresa de la clínica en Meta, pone el número, dicta el código
  que le llega por SMS a ese chip y nos deja como administradores. No hay QR
  ni "vincular dispositivo" (eso es WhatsApp Web, lo de Evolution). Un número
  que se usa en la API no puede estar a la vez en la app de un celular. Por
  eso se usa una línea nueva.
- **Nosotros**: la cuenta de Twilio (una subcuenta por clínica), el nombre
  que ven los pacientes, las plantillas y el soporte. Que la cuenta de Meta
  sea de la clínica ayuda a que Meta apruebe el nombre sin problema. Si lo
  rechaza, el número queda limitado a 250 avisos por día.
- **La factura nos llega a nosotros.** Twilio le paga a Meta y nos cobra todo
  junto (lo de Meta más su recargo), separado por subcuenta. La clínica no
  carga tarjeta ni recibe factura. Nosotros le cobramos el abono fijo (Dueño,
  2026-09-26).
- **Lo que la clínica podría ver**: como es dueña de la cuenta de Meta, tiene
  acceso a un panel de estadísticas con cuántos mensajes se mandaron y **un
  costo aproximado de la parte de Meta** (no del recargo de Twilio ni del
  resto del sistema). No se puede sacar. Tendrían que ir a buscarlo a
  propósito, y para la clínica actual da ~US$22 por mes, muy por debajo del
  abono. Por eso **el abono se presenta como "el servicio del bot, todo
  incluido"** (turnos, recordatorios, stock, WhatsApp oficial y soporte), no
  como WhatsApp más un extra, y el contrato dice que la mensajería está
  incluida. Así, un número de Meta en un panel no se compara con el abono.
- **Verificación del negocio**: no hace falta para arrancar. Si se hace, se
  usan los papeles de la clínica (CUIT), porque la cuenta es suya.

## Cuántos mensajes hace una clínica

La cuenta se hace **por silla, no por dentista**. En la clínica actual son 4
dentistas pero 2 sillas (dos y dos): atienden como si fueran 2 consultorios.

**Supuestos** (cambiarlos cuando lleguen los datos reales de los dentistas):
- **8 turnos por silla por día** (mezcla de turnos de 30 y 60 minutos).
- **16 días de atención al mes por silla** (4 días por semana). Si cada silla
  la usan dos dentistas en días distintos, puede ser más.
- Todos los turnos pasan por el bot. Es el caso más caro.
- **Por cada turno** el bot manda unos **11 mensajes**:
  - 7 en la charla con el paciente (sacar, cambiar o cancelar el turno, y
    preguntas sueltas);
  - 2 recordatorios (24 h y 2 h antes). Hoy el flujo existe pero está
    apagado; lo contamos igual;
  - 2 con el dentista (la pregunta después del turno y su respuesta).
- Además, **1 cierre del día por silla** y unos 30 mensajes de stock al mes por
  silla.

**Ejemplo en números, clínica actual (2 sillas):**
- Turnos al mes: 2 sillas × 8 × 16 días = **256 turnos**.
- Mensajes que manda el bot: 256 × 11 + 60 de stock = **2.876**.
- Mensajes que recibe (pacientes y dentistas): unos **2.050**.
- De los 2.876 que manda el bot:
  - **800 son avisos** (256 × 3 + 32 cierres), que se pagan todos;
  - **2.076 son respuestas**: 1.000 gratis y **1.076 se pagan**.
- **Mensajes que cobra Meta: 1.876 por mes.**

| Tamaño | Turnos/mes | Manda el bot | Recibe | Cobra Meta |
|---|---|---|---|---|
| Consultorio chico (1 silla) | 128 | 1.438 | 1.024 | 438 |
| **Clínica actual (2 sillas)** | 256 | 2.876 | 2.048 | 1.876 |
| Clínica grande (5 sillas) | 640 | 7.190 | 5.120 | 6.190 |
| Clínica muy grande (8 sillas) | 1.024 | 11.504 | 8.192 | 10.504 |

## Los integradores que miramos

| | Fijo por mes | Recargo por mensaje | ¿Paga por la clínica? | ¿Se conecta a Chatwoot? |
|---|---|---|---|---|
| **Twilio** | No tiene | US$0,005 por mensaje, **enviado o recibido** | **Sí** (una subcuenta por clínica; Twilio nos factura todo a nosotros) | **Sí, directo** |
| **360dialog** | €49 por número (unos US$57) | Ninguno | Sí, pero solo con el programa de socios, que tiene un fijo propio desde €250/mes | **No**: Chatwoot lo sacó. Habría que armar un puente en n8n |
| **YCloud** | No tiene | Ninguno | A confirmar | No, directo no |
| **Zernio** (agregado 2026-09-29) | 2 cuentas gratis; de 3 a 10, US$6 por cuenta; de 11 a 100, US$3 | Ninguno | A confirmar: Meta le factura directo a la cuenta de WhatsApp de la clínica | No, directo no |
| **Gupshup** | Planes desde ~US$80 | Recargo chico, +6 % en marketing | A confirmar | No, directo no |
| **Zenvia / Blip** (Brasil) | R$600 a R$1.000+ | Según contrato | Sí, facturan en reales | No, directo no |

## ¿Hay ventaja de uno sobre otro según el país?

**En precio y facturación, no.** Los dos cobran desde afuera: Twilio en
dólares y 360dialog en euros. Ninguno factura en pesos ni en reales. Los dos
tienen gente en Brasil (Twilio, un equipo local; 360dialog, un responsable de
clientes para Latinoamérica), pero eso no cambia cómo cobran. Lo único que
cambia por país es la tarifa de Meta, y es la misma con cualquiera de los dos.

**En lo legal, 360dialog tiene una ventaja en Argentina (a confirmar con el
abogado).** 360dialog es europeo y guarda los datos en Europa; Twilio es de
Estados Unidos. La ley argentina de datos personales considera que la Unión
Europea protege los datos al mismo nivel que Argentina, y Estados Unidos no.
Mandar datos de salud a Europa es más simple que mandarlos a Estados Unidos,
donde hace falta un contrato con cláusulas especiales. En Brasil no hay una
diferencia clara.

**Esa ventaja pesa poco hoy**: OpenAI y Supabase ya están en Estados Unidos,
así que el contrato con cláusulas especiales hace falta igual. Pasaría a
importar si algún día se mueve todo a Europa.

## Los dos integradores, tamaño por tamaño

Meta + integrador, en dólares por mes. Con 360dialog hay dos precios, porque
todavía no sabemos si nos deja pagar por las clínicas sin entrar a su
programa de socios:
- **360dialog (a)**: sin programa de socios, solo €49 por número (~US$57).
  Es el mejor caso.
- **360dialog (b)**: con el programa de socios (Growth, €500/mes + €25 por
  número) repartido entre 10 clínicas: ~US$87 por clínica.

| Tamaño | País | Twilio | 360dialog (a) | 360dialog (b) |
|---|---|---|---|---|
| Chico (1 silla) | Argentina | **~18** | ~62 | ~92 |
| | Brasil | **~16** | ~61 | ~91 |
| Clínica actual (2 sillas) | Argentina | **~47** | ~80 | ~110 |
| | Brasil | **~40** | ~72 | ~102 |
| Grande (5 sillas) | Argentina | ~136 | **~131** | ~161 |
| | Brasil | ~111 | **~107** | ~137 |
| Muy grande (8 sillas) | Argentina | ~225 | **~183** | ~213 |
| | Brasil | ~183 | **~141** | ~171 |

Por qué da así: Twilio no tiene fijo, pero cobra US$0,005 por **cada**
mensaje, también los del paciente. 360dialog tiene un fijo, pero no cobra
nada por mensaje. Cuantos más mensajes hace la clínica, más pesa el recargo
de Twilio.
- **Contra 360dialog (a)**, Twilio deja de convenir a partir de unos 11.000
  mensajes por mes (enviados + recibidos): **4 o 5 sillas**.
- **Contra 360dialog (b)**, deja de convenir a partir de unos 17.000: **7
  sillas**.

### Consultorio chico y clínica actual (1 a 2 sillas): Twilio

- **Twilio**: es entre 3 y 5 veces más barato, porque sin fijo solo se paga lo
  que se usa. Se conecta directo con Chatwoot y paga por la clínica sin
  trámites extra: se abre una subcuenta por clínica y listo.
- **360dialog**: el fijo de €49 es más que todo lo que la clínica gasta en
  mensajes. Además hay que armar un puente en n8n porque Chatwoot ya no lo
  soporta. No compensa.

### Clínica grande (4 a 5 sillas): empate, gana Twilio por comodidad

- La diferencia es de unos pocos dólares a favor de 360dialog (a), y a favor
  de Twilio si hay que pagar el programa de socios (b).
- Twilio no necesita el puente con Chatwoot. Con un empate de precio, eso
  decide.
- **360dialog suma algo que Twilio no tiene**: en el plan Premium (€99)
  promete verificar el negocio ante Meta en 48 h. Sirve si una clínica grande
  quiere salir rápido y mandar muchos avisos desde el primer día.

### Clínica muy grande (7 sillas o más): 360dialog

- Ahorra entre US$40 y US$45 por mes por clínica con el caso (a), y unos
  US$12 con el (b).
- Conviene recién cuando haya una clínica así y el puente con Chatwoot esté
  armado. El puente es trabajo de una vez, pero después hay que mantenerlo.

### ¿Se pueden usar los dos a la vez?

Sí: Twilio para la mayoría y 360dialog para las clínicas muy grandes. Cada
clínica tiene su propio número, así que no se mezclan. El costo es mantener
dos conexiones distintas. Por eso conviene sumar 360dialog **recién cuando
entre la primera clínica de 7 sillas o más**, no antes.

### Los otros integradores

- **YCloud**: el más barato (sin fijo y sin recargo), pero no se conecta a
  Chatwoot y no está confirmado que pague por la clínica. Queda como opción
  para más adelante, si el margen importa.
- **Zernio** (visto el 2026-09-29, es el que usa el repo `whatsapp-agentkit`,
  ver `today's plan/lecciones-agentkit.md`):
  - A favor: barato (US$6 por clínica de la 3.ª a la 10.ª, sin recargo por
    mensaje) y rápido de conectar.
  - En contra, lo mismo que 360dialog: no se conecta a Chatwoot, así que
    habría que armar un puente en n8n.
  - Meta le factura a la cuenta de WhatsApp de cada clínica. Habría que
    confirmar si podemos poner nuestra tarjeta ahí, que es la misma duda que
    con Twilio.
  - No cambia la recomendación. Se reconsidera solo si Twilio no confirma
    que paga por la clínica.
- **Zenvia y Blip** (Brasil): solo el fijo ya cuesta más que todo lo de
  Twilio. Tienen sentido solo si nuestra empresa factura en Brasil y
  necesita nota fiscal en reales.

## Argentina y Brasil: qué cambia

- **Tarifas de Meta**: Brasil es un poco más barato en lo que usa el bot
  (US$0,008 contra US$0,012), con cualquier integrador.
- **Moneda e impuestos**: los dos integradores nos facturan desde afuera
  (dólares o euros). Pagar desde Argentina (percepciones) o desde Brasil
  (IOF) suma impuestos. Cuánto suma depende de **dónde esté registrada
  nuestra empresa**. **Hay que consultarlo con un contador.**
- **Legal**: los datos de salud son datos sensibles en los dos países (Ley
  25.326 en Argentina, LGPD en Brasil). Con cualquiera de los dos hay que:
  - firmar su contrato de tratamiento de datos;
  - mencionarlo en la política de privacidad.

  Lo revisa el abogado junto con el resto (ya está en
  `pase-a-produccion.md`), incluida la ventaja de 360dialog en Argentina.

## Recomendación

| Tamaño | Argentina | Brasil |
|---|---|---|
| 1 a 3 sillas | Twilio | Twilio |
| 4 a 6 sillas | Twilio (empate; decide que no hace falta el puente) | Twilio |
| 7 sillas o más | 360dialog | 360dialog |

**Para arrancar, Twilio.** La clínica actual (2 sillas) y las que buscamos
primero son chicas. 360dialog se suma cuando entre la primera clínica de 7
sillas o más.

**Cuándo revisarlo:**
- Si el abogado dice que en Argentina mandar datos a Estados Unidos es un
  problema, 360dialog pasa a convenir para todas las clínicas argentinas,
  aunque salga más caro.
- Si 360dialog confirma el caso (a) (pagar por la clínica sin el programa de
  socios), el corte baja a 4 o 5 sillas.
- Si Twilio da descuento por volumen cuando tengamos varias clínicas, el
  corte sube.

## Cuánto tiene que cubrir el abono (solo WhatsApp)

El abono tiene que aguantar un mes malo, no el promedio. Propuesta: **el doble
de lo calculado con el integrador recomendado para ese tamaño**, redondeado.

| Tamaño | Argentina | Brasil |
|---|---|---|
| Chico (1 silla) | US$35 | US$32 |
| Clínica actual (2 sillas) | US$95 | US$80 |
| Grande (5 sillas) | US$270 | US$220 |
| Muy grande (8 sillas) | US$370 | US$285 |

Para 8 sillas se usó 360dialog (a). Con el caso (b), la tabla da US$430 y
US$345.

A esto se suman OpenAI, el servidor, Supabase, el Workspace y nuestra
ganancia. El abono completo se arma en otro plan.

## Qué cambia en otros documentos

**Aplicado el 2026-09-26** (Dueño confirmó: integrador, lo pagamos nosotros y
la clínica no hace trámites de Meta):

- `pase-a-produccion.md`, **decisión 2**: dice "WhatsApp oficial a través de
  un integrador que pagamos nosotros" y apunta a la recomendación de este
  documento. También se corrigieron el kit de la clínica, la semana 1, los
  costos y los próximos pasos.
- **Mensaje 3 a la clínica** (sección 6 de
  `plan maestro de mejora/3-info-necesaria-del-dueno.md`): solo pide la línea
  nueva, la llamada de 15 minutos para crear su cuenta de Meta y conectar el
  número, el contrato de datos y la app de Chatwoot.

Sigue pendiente:
- **Plantillas**: con el cobro desde el primer aviso, conviene revisar que
  los recordatorios no se manden dos veces y que el de 2 h realmente sirva.

## Mensajes para pedir las confirmaciones (26/10)

Listos para copiar y mandar (pasos 3 y 4 de abajo). Van en inglés porque es
lo que contesta más rápido y deja la respuesta por escrito. Dónde mandarlos:
el formulario de contacto de ventas de cada web ("Contact sales"), o el chat
de soporte si ya hay cuenta abierta. Al copiarlos, cambiar la firma
"Dueño" por el nombre real. Lo que contesten se anota acá abajo,
con la fecha y el nombre de quien respondió.

**Para Twilio**

> **Subject:** WhatsApp for our clients through Twilio subaccounts: who pays
> Meta's fees, and what the client sees
>
> Hi,
>
> We are a small software company in Argentina. We build a WhatsApp assistant
> for dental clinics, and we want to use Twilio as our WhatsApp provider, with
> one Twilio subaccount per clinic. Each clinic would create and own its Meta
> Business account (through Embedded Signup, in a short call with us) and
> connect a new phone number to our subaccount. We pay for everything; the
> clinic pays us a flat monthly fee.
>
> Before opening the account, we need written confirmation of three points:
>
> 1. **Billing.** When a clinic's own Meta Business account (WABA) is
>    connected to our Twilio subaccount, are all of Meta's message fees
>    billed by Twilio to us, together with Twilio's per-message fee? We need
>    to be sure that Meta will never ask the clinic for a payment method and
>    will never send the clinic an invoice.
> 2. **What the clinic sees.** Since the clinic owns the Meta Business
>    account, what exactly can it see about costs in Meta's tools (WhatsApp
>    Manager / Business Manager)? Does it show Meta's estimated charges, and
>    with what detail (per message, per category, monthly total)? Does it
>    show anything about Twilio's fees?
> 3. **Anything else on the clinic's side.** Besides Embedded Signup, does
>    the clinic have to do anything on Meta's side (business verification,
>    payment method, accepting terms) before we can send utility templates
>    (appointment reminders)?
>
> Thank you,
> Dueño

**Para 360dialog**

> **Subject:** Paying for our clients' WhatsApp numbers without the Partner
> program
>
> Hi,
>
> We are a small software company in Argentina. We build a WhatsApp assistant
> for dental clinics. Each clinic would own its WhatsApp Business account, and
> we would pay for everything (your fee and Meta's fees); the clinic pays us a
> flat monthly fee.
>
> Can we do this with a regular account, paying €49 per number, **without
> joining the Partner program**? In other words: can one company pay for
> numbers whose WhatsApp Business accounts belong to different clients, so
> that the clients are never billed by you or by Meta?
>
> If that is only possible through the Partner program, which is the smallest
> plan that allows it, and how much does it cost per month and per number?
>
> Thank you,
> Dueño

### Respuestas

(Vacío: se completa cuando contesten.)

## Próximos pasos

1. Dueño y el socio leen esto y deciden el reparto por tamaño.
2. Consultar a un contador: dónde está registrada la empresa y cuánto suman
   los impuestos de pagar en dólares desde cada país.
3. Si es Twilio: abrir la cuenta y probar con el número de prueba de Twilio
   conectado a Chatwoot en DEV. Pedirle a Twilio por escrito dos
   confirmaciones (ver "Primero, dos cosas que cambian la cuenta", punto 2):
   - que, cuando la clínica crea su cuenta de Meta y la conecta a nuestra
     subcuenta, **los cargos de Meta van a Twilio y no se le piden a la
     clínica** (ninguna tarjeta ni factura del lado de la clínica);
   - **qué ve exactamente la clínica** en el panel de Meta cuando paga Twilio
     (si aparece el costo, y cuánto detalle).

   ✅ (26/10) Texto listo en `## Mensajes para pedir las confirmaciones`.
   Falta que Dueño lo mande.
3b. Consultar al abogado cómo decir en el contrato que la mensajería está
   incluida en el abono (junto con el punto 5).
4. Preguntarle a 360dialog si nos deja pagar por las clínicas sin el
   programa de socios (el caso a). Mueve el corte de 7 a 4-5 sillas.
   ✅ (26/10) Texto listo, en la misma sección que el de Twilio.
5. Preguntarle al abogado si en Argentina importa que Twilio sea de Estados
   Unidos y 360dialog de Europa.
6. Con los datos reales de los dentistas (turnos por día, días por semana),
   rehacer la tabla de mensajes.
