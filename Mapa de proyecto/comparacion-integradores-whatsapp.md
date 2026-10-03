# WhatsApp para las clínicas: Twilio o 360dialog, por país y por tamaño

*Armado el 26/09/2026 con precios y tipos de cambio de ese día. Todo lo que
hace falta para decidir está en este archivo.*

---

## 1. Resumen

- **Clínicas de 1 a 3 sillas (la mayoría, incluida la actual): Twilio**, en
  Argentina y en Brasil. Sale entre la mitad y un tercio de lo que sale
  360dialog.
- **Clínicas de 4 a 6 sillas: empate.** Con 4 sillas Twilio todavía sale
  US$7 menos; con 5 y 6, 360dialog sale entre US$6 y US$18 menos, pero solo
  si nos deja pagar por la clínica sin el programa de socios (sin confirmar),
  y hay que programar un conector extra. Por ahora, Twilio.
- **Clínicas de 7 sillas o más: 360dialog.** Ahorra entre US$30 (7 sillas) y
  US$67 (10 sillas) por mes por clínica.
- **Entre países no hay diferencia de precio en los integradores.** Lo que
  cambia es la tarifa de Meta (Brasil es un poco más barato) y los impuestos
  por pagar en moneda extranjera. En lo legal, 360dialog podría tener una
  ventaja en Argentina por ser europeo (a confirmar con el abogado).
- **WhatsApp de la clínica actual:** unos **US$47 por mes en Argentina** (≈
  $72.500 pesos). Sugerimos que el abono cubra **US$95** por este concepto.

---

## 2. Palabras que se usan

| Palabra | Qué quiere decir acá |
|---|---|
| **Integrador** | Empresa autorizada por Meta para vender WhatsApp oficial (Twilio, 360dialog). Hace el alta del número, da soporte y **le paga a Meta por la clínica**. Después nos factura a nosotros. |
| **Meta** | La dueña de WhatsApp. Cobra por mensaje, y la tarifa depende del país del que **recibe** el mensaje. |
| **Silla** | Un sillón de atención. Contamos por silla y no por dentista: en la clínica actual son 4 dentistas en 2 sillas (dos y dos), así que atienden como 2 consultorios. |
| **Respuesta** | Lo que contesta el bot cuando el paciente escribió primero (sacar, cambiar o cancelar un turno, consultas). **Las primeras 1.000 por mes, por número, son gratis.** Desde el 1/10/2026 se cobran las que pasan de ahí. |
| **Aviso** | Un mensaje que manda el bot por su cuenta: recordatorio de turno, pregunta al dentista después del turno, cierre del día. **Se cobra desde el primero.** |
| **Mensaje del paciente** | Lo que escribe el paciente. Meta no lo cobra. Twilio sí le suma su recargo. |
| **"Paga por la clínica"** | El integrador le paga a Meta y nos factura a nosotros. **La clínica no carga ninguna tarjeta** y no ve lo que cuesta. Es lo que necesitamos para cobrar un abono fijo. |
| **Chatwoot** | La bandeja donde se ven todas las charlas y donde el dentista puede contestar a mano. Es parte de nuestro sistema. |
| **Conector** | Un programa que une el integrador con Chatwoot. Twilio ya lo tiene hecho; para 360dialog lo tendríamos que programar nosotros. |

---

## 3. Supuestos de las cuentas

Cuando los dentistas contesten cuántos pacientes atienden de verdad, se
rehacen los números.

| Supuesto | Valor | Por qué |
|---|---|---|
| Turnos por silla por día | 8 | Mezcla de turnos de 30 y 60 minutos |
| Días de atención al mes por silla | 16 (4 por semana) | Si dos dentistas se reparten la silla en días distintos, puede ser más |
| Turnos que pasan por el bot | 100 % | El caso más caro; en la práctica algunos se dan por teléfono |
| Mensajes que manda el bot por turno | 11: 7 de charla con el paciente, 2 recordatorios (24 h y 2 h antes) y 2 con el dentista | Lo que hace hoy el sistema, más los recordatorios |
| Mensajes que recibe por turno | 8 (paciente + dentista) | — |
| Avisos por turno | 3 (2 recordatorios + la pregunta al dentista) | Se cobran siempre |
| Cierre del día | 1 por silla por día | Se cobra siempre |
| Mensajes de stock | 30 por mes por cada silla | Listas de compra, recuentos |
| Tipo de cambio | US$1 = **$1.540** pesos (Banco Nación, vendedor, 25/09/2026) · US$1 = **R$5,18** · €1 = **US$1,14** | Consultado el 26/09/2026 |

---

## 4. Ficha de cada integrador

| | **Twilio** | **360dialog** |
|---|---|---|
| País de la empresa | Estados Unidos | Alemania (Unión Europea) |
| **Moneda en que nos factura** | **Dólares (US$)** | **Euros (€)** el fijo; los mensajes, en euros o dólares (se elige al abrir la cuenta) |
| Fijo mensual por clínica | **No tiene** | **€49** por número (≈ US$56) |
| Recargo por mensaje | **US$0,005 por cada mensaje**, enviado **o** recibido | **Ninguno** (cobra lo mismo que Meta) |
| Tarifa de Meta | Nos la pasa tal cual | Nos la pasa tal cual (+4 % si se paga con tarjeta) |
| ¿Paga por la clínica? | **Sí.** Abrimos una subcuenta por clínica, Meta le cobra a Twilio y Twilio nos factura todo junto | **Sí, pero** en principio solo dentro de su programa de socios: desde **€250/mes** (Starter, 5 clínicas) o **€500/mes** (Growth, 10 clínicas, y ahí el número baja a €25). **A confirmar** si se puede sin el programa |
| Conexión con Chatwoot | **Ya viene hecha** | **Hay que programarla** (Chatwoot dejó de soportar 360dialog) |
| Dónde quedan los datos | Estados Unidos | Europa (a confirmar) |
| Soporte | Por ticket; descuentos por volumen si se negocia | 24/7. El plan Premium (€99) promete verificar el negocio ante Meta en 48 h |
| Alta de una clínica | La clínica entra con su Facebook, crea su cuenta de Meta y conecta el número (unos 15 minutos, en una llamada con nosotros) | Igual |
| **A favor** | Sin fijo: barato para clínicas chicas. Listo para usar. Gasto separado por clínica | Sin recargo: barato para clínicas grandes. Empresa europea (posible ventaja legal en Argentina) |
| **En contra** | El recargo también se cobra sobre los mensajes del paciente, y en clínicas grandes pesa | Fijo alto para clínicas chicas. Conector a programar y mantener. Programa de socios con costo propio |

---

## 5. Lo que cobra Meta, por país

Con cualquiera de los dos integradores se paga lo mismo.

| Tipo de mensaje | **Argentina** (US$) | Argentina ($ pesos) | **Brasil** (US$) | Brasil (R$) | ¿Lo usa el bot? |
|---|---|---|---|---|---|
| Utilidad (avisos y respuestas que pasan de 1.000) | **0,0120** | ≈ $18,5 | **0,0080** | ≈ R$0,041 | **Sí, es casi todo** |
| Autenticación (códigos de verificación) | 0,0220 | ≈ $33,9 | 0,0225 | ≈ R$0,117 | No |
| Marketing (promociones) | 0,0618 | ≈ $95,2 | 0,0625 | ≈ R$0,324 | No |
| Respuestas (las primeras 1.000 del mes, por número) | Gratis | Gratis | Gratis | Gratis | Sí |
| Mensajes del paciente | Gratis | Gratis | Gratis | Gratis | Sí |

Meta ya puede facturar en pesos y en reales, pero **cuando paga el
integrador, a nosotros nos llega en dólares o en euros.**

---

## 6. Cuadro principal: cuánto sale WhatsApp por clínica, por mes

**360dialog (a)**: solo el fijo de €49, si nos deja pagar por la clínica sin
el programa de socios (mejor caso). **360dialog (b)**: con el programa de
socios Growth repartido entre 10 clínicas (≈ US$86 de fijo por clínica).
Todos los montos en **US$**, salvo la columna de moneda local.

### Argentina

| Sillas | Turnos/mes | Manda el bot | Recibe | Mensajes que cobra Meta | Costo Meta | Recargo Twilio | **Total Twilio** | **Total 360dialog (a)** | Total 360dialog (b) | **Conviene** | Diferencia | Total del que conviene, en **pesos** | **Abono sugerido (solo WhatsApp)** |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 128 | 1.438 | 1.024 | 438 | 5,3 | 12,3 | **17,6** | 61,1 | 90,8 | **Twilio** | 43,5 menos | ≈ $27.100 | **US$35** (≈ $54.000) |
| **2 (clínica actual)** | 256 | 2.876 | 2.048 | 1.876 | 22,5 | 24,6 | **47,1** | 78,4 | 108,0 | **Twilio** | 31,3 menos | ≈ $72.500 | **US$95** (≈ $146.000) |
| 3 | 384 | 4.314 | 3.072 | 3.314 | 39,8 | 36,9 | **76,7** | 95,6 | 125,3 | **Twilio** | 18,9 menos | ≈ $118.100 | **US$155** (≈ $239.000) |
| 4 | 512 | 5.752 | 4.096 | 4.752 | 57,0 | 49,2 | **106,3** | 112,9 | 142,5 | **Empate → Twilio** | Twilio sale 6,6 menos | ≈ $163.700 | **US$215** (≈ $331.000) |
| 5 | 640 | 7.190 | 5.120 | 6.190 | 74,3 | 61,6 | **135,8** | 130,1 | 159,8 | **Empate → Twilio** | 360dialog (a) sale 5,7 menos | ≈ $209.100 | **US$270** (≈ $416.000) |
| 6 | 768 | 8.628 | 6.144 | 7.628 | 91,5 | 73,9 | **165,4** | 147,4 | 177,0 | **Empate → Twilio** | 360dialog (a) sale 18,0 menos; (b) sale 11,6 más | ≈ $254.700 | **US$330** (≈ $508.000) |
| 7 | 896 | 10.066 | 7.168 | 9.066 | 108,8 | 86,2 | 195,0 | **164,7** | 194,3 | **360dialog** | 30,3 menos que Twilio | ≈ $253.600 | **US$330** (≈ $508.000) |
| 8 | 1.024 | 11.504 | 8.192 | 10.504 | 126,0 | 98,5 | 224,5 | **181,9** | 211,5 | **360dialog** | 42,6 menos que Twilio | ≈ $280.100 | **US$365** (≈ $562.000) |
| 9 | 1.152 | 12.942 | 9.216 | 11.942 | 143,3 | 110,8 | 254,1 | **199,2** | 228,8 | **360dialog** | 54,9 menos que Twilio | ≈ $306.800 | **US$400** (≈ $616.000) |
| 10 | 1.280 | 14.380 | 10.240 | 13.380 | 160,6 | 123,1 | 283,7 | **216,4** | 246,1 | **360dialog** | 67,3 menos que Twilio | ≈ $333.300 | **US$435** (≈ $670.000) |

### Brasil

| Sillas | Turnos/mes | Manda el bot | Recibe | Mensajes que cobra Meta | Costo Meta | Recargo Twilio | **Total Twilio** | **Total 360dialog (a)** | Total 360dialog (b) | **Conviene** | Diferencia | Total del que conviene, en **reales** | **Abono sugerido (solo WhatsApp)** |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 128 | 1.438 | 1.024 | 438 | 3,5 | 12,3 | **15,8** | 59,4 | 89,0 | **Twilio** | 43,6 menos | ≈ R$82 | **US$32** (≈ R$166) |
| 2 | 256 | 2.876 | 2.048 | 1.876 | 15,0 | 24,6 | **39,6** | 70,9 | 100,5 | **Twilio** | 31,3 menos | ≈ R$205 | **US$80** (≈ R$414) |
| 3 | 384 | 4.314 | 3.072 | 3.314 | 26,5 | 36,9 | **63,4** | 82,4 | 112,0 | **Twilio** | 19,0 menos | ≈ R$328 | **US$127** (≈ R$658) |
| 4 | 512 | 5.752 | 4.096 | 4.752 | 38,0 | 49,2 | **87,3** | 93,9 | 123,5 | **Empate → Twilio** | Twilio sale 6,6 menos | ≈ R$452 | **US$175** (≈ R$907) |
| 5 | 640 | 7.190 | 5.120 | 6.190 | 49,5 | 61,6 | **111,1** | 105,4 | 135,0 | **Empate → Twilio** | 360dialog (a) sale 5,7 menos | ≈ R$575 | **US$222** (≈ R$1.150) |
| 6 | 768 | 8.628 | 6.144 | 7.628 | 61,0 | 73,9 | **134,9** | 116,9 | 146,5 | **Empate → Twilio** | 360dialog (a) sale 18,0 menos; (b) sale 11,6 más | ≈ R$699 | **US$270** (≈ R$1.399) |
| 7 | 896 | 10.066 | 7.168 | 9.066 | 72,5 | 86,2 | 158,7 | **128,4** | 158,0 | **360dialog** | 30,3 menos que Twilio | ≈ R$665 | **US$257** (≈ R$1.331) |
| 8 | 1.024 | 11.504 | 8.192 | 10.504 | 84,0 | 98,5 | 182,5 | **139,9** | 169,5 | **360dialog** | 42,6 menos que Twilio | ≈ R$725 | **US$280** (≈ R$1.450) |
| 9 | 1.152 | 12.942 | 9.216 | 11.942 | 95,5 | 110,8 | 206,3 | **151,4** | 181,0 | **360dialog** | 54,9 menos que Twilio | ≈ R$784 | **US$303** (≈ R$1.570) |
| 10 | 1.280 | 14.380 | 10.240 | 13.380 | 107,0 | 123,1 | 230,1 | **162,9** | 192,5 | **360dialog** | 67,2 menos que Twilio | ≈ R$844 | **US$326** (≈ R$1.689) |

### Cómo leer el cuadro

- **"Mensajes que cobra Meta"** = todos los avisos + las respuestas que pasan
  de 1.000. Ejemplo, clínica actual:
  - avisos: 256 turnos × 3 + 32 cierres = 800;
  - respuestas: 2.876 − 800 = 2.076; de esas, 1.000 son gratis y se cobran
    1.076;
  - total: 800 + 1.076 = **1.876**.
- **"Recargo Twilio"** = (lo que manda + lo que recibe) × US$0,005. Ejemplo,
  clínica actual: (2.876 + 2.048) × 0,005 = **US$24,6**.
- **Dónde se da vuelta la cuenta:**
  - contra 360dialog (a), Twilio deja de convenir cuando la clínica pasa los
    **~11.200 mensajes por mes** (enviados + recibidos), que es entre 4 y 5
    sillas;
  - contra 360dialog (b), recién pasados los **~17.100** (unas 7 sillas).
    Con 7 sillas justas, Twilio y 360dialog (b) salen prácticamente igual
    (US$0,7 de diferencia).
- **"Conviene"** sigue la regla de la sección 7 (1-6 sillas Twilio, 7 o más
  360dialog), no solo el precio más bajo: en 5 y 6 sillas 360dialog (a) es
  más barato, pero ese precio no está confirmado y exige programar el
  conector.
- **Abono sugerido** = el doble del total de la opción que se recomienda,
  para aguantar un mes malo sin perder plata.

---

## 7. Qué hacemos con cada clínica

| Tamaño de la clínica | Argentina | Brasil | Por qué |
|---|---|---|---|
| **1 a 3 sillas** | **Twilio** | **Twilio** | Sin fijo, sale entre un tercio y la mitad de 360dialog. Listo para usar |
| **4 a 6 sillas** | **Twilio** (empate) | **Twilio** (empate) | 360dialog ahorra como mucho US$18 por mes (6 sillas), y solo en el mejor caso (a). Con el programa de socios (b), Twilio sigue siendo más barato. No compensa programar y mantener el conector |
| **7 sillas o más** | **360dialog** | **360dialog** | Ahorra entre US$30 (7 sillas) y US$67 (10 sillas) por mes por clínica. Se suma cuando entre la primera clínica de este tamaño |

**Se pueden usar los dos a la vez**: Twilio para la mayoría y 360dialog para
las clínicas muy grandes. Cada clínica tiene su número, así que no se
mezclan. El costo es mantener dos conexiones. Por eso 360dialog se suma recién
cuando haga falta.

**Qué puede cambiar esta tabla:**
- Si 360dialog nos deja pagar por la clínica **sin** el programa de socios,
  el corte baja a 4-5 sillas.
- Si el abogado dice que en Argentina conviene que los datos vayan a Europa y
  no a Estados Unidos, **360dialog pasa a convenir en todas las clínicas
  argentinas**, aunque sea más caro.
- Si Twilio da descuento por volumen cuando tengamos varias clínicas, el
  corte sube.

---

## 8. Decisiones que tomé para armar esto, y por qué

1. **Contar por silla, no por dentista.** Dos dentistas que comparten silla
   no atienden el doble de pacientes.
2. **Todos los turnos pasan por el bot.** Es el peor caso: si el abono cubre
   esto, cubre cualquier mes real.
3. **La pregunta al dentista después de cada turno cuenta como aviso pago.**
   Si el dentista le escribió al bot en las últimas 24 h sería una respuesta,
   podría entrar en las 1.000 gratis y saldría más barato. Se tomó el caso
   caro.
4. **Se contaron los recordatorios (24 h y 2 h antes)** aunque hoy estén
   apagados, porque en producción van a estar prendidos. Son la mitad de los
   avisos: si se deja uno solo, el costo de Meta baja bastante.
5. **Abono = el doble de lo calculado.** Da margen para un mes con muchos
   más pacientes o avisos, sin cambiar el precio.
6. **Dos precios para 360dialog**, porque todavía no sabemos si nos deja
   pagar por las clínicas sin el programa de socios.
7. **Quedaron afuera:**
   - **Conexión directa con Meta**: la clínica tendría que cargar su propia
     tarjeta, y queremos cobrar un abono fijo.
   - **YCloud**: el más barato (sin fijo y sin recargo) y sí paga por la
     clínica, pero **se descartó por poco confiable** (revisado el
     26/09/2026): en 2026 hay quejas de cuentas bloqueadas con el saldo
     adentro, soporte casi nulo en el plan gratis y un cliente que no pudo
     sacar su cuenta de WhatsApp de la línea de crédito de YCloud para irse a
     otro integrador. Además, no se conecta a Chatwoot y es una empresa chica
     con sede en Singapur.
   - **Zenvia y Blip** (brasileños): cobran entre R$600 y más de R$1.000 por
     mes de fijo, más que todo lo de Twilio. Solo sirven si nuestra empresa
     factura en Brasil y necesita nota fiscal en reales.
   - **Gupshup**: no publica precios claros, tiene fijo y no se conecta a
     Chatwoot.
   - **Zernio** (mirado el 29/09/2026): barato, US$6 por clínica al mes
     desde la tercera y sin recargo por mensaje. Pero no se conecta a
     Chatwoot, y Meta le factura directo a la cuenta de WhatsApp de cada
     clínica. Queda de reserva si Twilio no confirma que paga por la
     clínica.

---

## 9. Argentina y Brasil: qué cambia

| | **Argentina** | **Brasil** |
|---|---|---|
| Tarifa de Meta que usa el bot | US$0,012 por mensaje | US$0,008 por mensaje (un tercio más barata) |
| Moneda en que nos cobran | US$ (Twilio) o € (360dialog) | US$ (Twilio) o € (360dialog) |
| Impuestos por pagar en moneda extranjera | Posibles percepciones al pagar con tarjeta. **A confirmar con el contador** | IOF sobre pagos al exterior. **A confirmar con el contador** |
| Ley de datos de salud | Ley 25.326 (datos sensibles) | LGPD (datos sensibles) |
| Ventaja legal de un integrador | Posible para **360dialog**: la ley argentina considera que Europa protege los datos al mismo nivel que Argentina, y a Estados Unidos no. **A confirmar con el abogado** | Ninguna clara |
| Integradores locales | No se evaluaron | Zenvia y Blip: caros para clínicas chicas |

De los impuestos, lo que se paga depende de **dónde esté registrada nuestra
empresa**, no de dónde esté la clínica.

---

## 10. Qué falta confirmar, y quién lo confirma

| Qué | Quién | Cambia |
|---|---|---|
| ¿360dialog nos deja pagar por las clínicas sin el programa de socios? | 360dialog (ventas) | El corte baja de 7 a 4-5 sillas |
| Las tarifas exactas de Meta para Argentina y Brasil | Tabla oficial de Meta | Todos los totales, un poco |
| ¿En Argentina importa que los datos vayan a Estados Unidos o a Europa? | Abogado | Podría pasar todo Argentina a 360dialog |
| Impuestos de pagar en dólares o euros desde cada país | Contador | El costo real y el abono |
| ¿Twilio da descuento por volumen? | Twilio (ventas) | El corte sube |
| Turnos reales por silla y días de atención | Los dentistas (ya está en las preguntas) | Todos los números |

---

## Fuentes (consultadas el 26/09/2026)

- Cambio del 1/10/2026 (se cobran las respuestas, 1.000 gratis):
  [360dialog](https://360dialog.com/blog/whatsapp-service-message-charging-october-2026/) ·
  [Meta](https://developers.facebook.com/documentation/business-messaging/whatsapp/pricing/non-template-messages)
- Tarifas de Meta:
  [Meta](https://developers.facebook.com/documentation/business-messaging/whatsapp/pricing) ·
  [Argentina (Ominiflow)](https://ominiflow.com/whatsapp-api-pricing/argentina) ·
  [Brasil (Sleekflow)](https://sleekflow.io/en-us/blog/whatsapp-business-price)
- Twilio:
  [precios](https://www.twilio.com/en-us/whatsapp/pricing) ·
  [subcuenta por cliente](https://www.twilio.com/docs/whatsapp/isv/tech-provider-program) ·
  [conexión con Chatwoot](https://www.chatwoot.com/hc/user-guide/articles/1742910590-how-to-set-up-a-whats_app-channel-with-twilio)
- 360dialog:
  [precios y programa de socios](https://360dialog.com/pricing) ·
  [pago por el socio](https://docs.360dialog.com/partner/get-started/billing-models.md) ·
  [Chatwoot deja de soportarlo](https://github.com/chatwoot/chatwoot/issues/12124)
- Brasil (Zenvia, Blip):
  [comparachatbot](https://comparachatbot.com.br/take-blip-zenvia-pequenas-empresas/)
- Tipo de cambio:
  [dólar Banco Nación, El Cronista](https://www.cronista.com/finanzas-mercados/dolar-oficial-asi-abre-la-cotizacion-este-viernes-25-de-septiembre/) ·
  [dólar/real, Investidor10](https://investidor10.com.br/moedas/usd/) ·
  [euro/dólar, BCE](https://www.ecb.europa.eu/stats/policy_and_exchange_rates/euro_reference_exchange_rates/html/eurofxref-graph-usd.pt.html)
