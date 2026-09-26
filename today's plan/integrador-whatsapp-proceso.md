# Integrador de WhatsApp — bitácora de la investigación

Detalle de `integrador-whatsapp.md`: de dónde sale cada número, qué no se
pudo confirmar y por qué se descartó cada opción. Consultado el 2026-09-26.

## Fuentes

| Dato | Fuente | Confianza |
|---|---|---|
| Cambio del 1/10/2026: se cobran las respuestas del bot y la utilidad dentro de la ventana, 1.000 respuestas gratis por número por mes, a tarifa de utilidad, sin descuento por volumen | [360dialog, blog 08/09/2026](https://360dialog.com/blog/whatsapp-service-message-charging-october-2026/); [Meta, non-template messages](https://developers.facebook.com/documentation/business-messaging/whatsapp/pricing/non-template-messages) | Alta. Ojo: el resumen de la página de Meta decía "no free tier", pero ese resumen lo hizo otro modelo y lo más probable es que hable de los descuentos por volumen. 360dialog, YCloud, Zenvia y otros confirman las 1.000 gratis. **Releer la página de Meta en el navegador** |
| Tarifas Argentina (USD): utilidad 0,0120; autenticación 0,0220; marketing 0,0618 | [Ominiflow, act. 12/09/2026](https://ominiflow.com/whatsapp-api-pricing/argentina) | Media: no es Meta. Confirmar en la tabla oficial ([Meta pricing](https://developers.facebook.com/documentation/business-messaging/whatsapp/pricing)) |
| Tarifas Brasil (USD): utilidad 0,0080 (Meta da de ejemplo 0,0068); autenticación 0,0225; marketing 0,0625 | Varias fuentes ([Sleekflow](https://sleekflow.io/en-us/blog/whatsapp-business-price), [Engagelab](https://www.engagelab.com/blog/whatsapp-business-api-pricing)) y la página de Meta | Media. Se usó 0,008, el valor más caro |
| Meta factura en ARS desde el 1/4/2026 y en BRL desde julio de 2026 (plazo para migrar: 30/6/2027) | [Engagelab](https://www.engagelab.com/blog/whatsapp-business-api-pricing) | Media |
| Twilio: US$0,005 por mensaje, enviado o recibido; sin fijo; pasa la tarifa de Meta; hay descuento por volumen si se negocia con ventas | [Twilio WhatsApp pricing](https://www.twilio.com/en-us/whatsapp/pricing) | Alta. Su página todavía dice "gratis en la ventana" (no está actualizada al 1/10) |
| Twilio: una subcuenta por clínica, cada una con su cuenta de WhatsApp; Meta le cobra a Twilio y Twilio nos cobra a nosotros | [Twilio Tech Provider program](https://www.twilio.com/docs/whatsapp/isv/tech-provider-program), [Self Sign-up](https://www.twilio.com/docs/whatsapp/self-sign-up) | Alta |
| Chatwoot se conecta con Twilio | [Chatwoot, guía Twilio](https://www.chatwoot.com/hc/user-guide/articles/1742910590-how-to-set-up-a-whats_app-channel-with-twilio) | Alta |
| 360dialog: €49 (Regular), €99 (Premium) o €500 (Scale) por número; sin recargo sobre Meta | [360dialog pricing](https://360dialog.com/pricing) | Alta |
| 360dialog, programa de socios: Starter €250/mes + €49 por canal; Growth €500 + €25; Premium €1.000 + €15. En el modelo en que el socio paga todo, 360dialog no le factura a la clínica, se paga por adelantado y factura en EUR o USD | [360dialog pricing](https://360dialog.com/pricing), [Billing models](https://docs.360dialog.com/partner/get-started/billing-models.md) | Alta. No se confirmó si una cuenta común (sin el programa de socios) puede pagar varias cuentas de clínicas distintas |
| Chatwoot sacó 360dialog: desde la versión 3.9 no deja crear bandejas nuevas, y hay una tarea abierta para borrarlo del código | [Discusión #9554](https://github.com/orgs/chatwoot/discussions/9554), [Issue #12124](https://github.com/chatwoot/chatwoot/issues/12124), [Issue #12707](https://github.com/chatwoot/chatwoot/issues/12707) | Alta |
| YCloud: sin fijo y sin recargo | [YCloud blog](https://www.ycloud.com/blog/whatsapp-api-pricing-update) | Media. No se confirmó si paga por la clínica ni cómo se conecta |
| Gupshup: planes desde ~US$80 más un recargo chico por mensaje; +6 % en marketing desde el 1/1/2026 | [Zoko](https://www.zoko.io/post/whatsapp-api-gupshup-pricing-features), [Gupshup changelog](https://partner-docs.gupshup.io/changelog/january-2026) | Baja: no publica una tarifa única |
| Zenvia ~R$600/mes; Blip desde ~R$1.023/mes, con propuesta a medida | [comparachatbot](https://comparachatbot.com.br/take-blip-zenvia-pequenas-empresas/), [Zenvia](https://zenvia.com/blog/novas-regras-de-cobranca-do-whatsapp-business-2026/) | Media |
| Meta Business Agent (US$2 por millón de tokens, ~4-5 centavos por mensaje) | [Meta, non-template messages](https://developers.facebook.com/documentation/business-messaging/whatsapp/pricing/non-template-messages) | No aplica: es el agente de IA de Meta, nosotros usamos el nuestro |

## Diferencias por país (agregado 2026-09-26, segunda pasada)

Dueño pidió evaluar los dos integradores en cada tamaño de clínica y ver si
alguno tiene ventaja en algún país.
- **Precio y facturación**: no apareció ninguna ventaja. Twilio factura en
  USD y 360dialog en EUR. Ninguno factura en ARS ni en BRL. Twilio tiene
  equipo en Brasil ([Exame](https://exame.com/bussola/twilio-aposta-no-brasil-e-apresenta-equipe-local/))
  y 360dialog busca un responsable de clientes para Latinoamérica con base en
  Brasil ([aviso de empleo](https://remoteleaf.com/company/360dialog/client-manager-latam-remote-brazil/)).
  Ninguno de los dos cambia cómo se cobra. No se encontró si Twilio emite
  nota fiscal en Brasil → a confirmar si importa.
- **Legal en Argentina**: la AAIP (Disposición 60/2016) incluye a la Unión
  Europea en la lista de países con protección adecuada, y Estados Unidos no
  está en esa lista. Lo digo de memoria, no lo consulté hoy → **confirmar con
  el abogado**. 360dialog es una empresa alemana. No se confirmó dónde
  aloja los mensajes.
- **Legal en Brasil**: no se encontró una diferencia clara entre los dos.
- **Muy grande (8 sillas)**, cuenta:
  - turnos: 1.024; el bot manda 11.504 y recibe 8.192;
  - avisos: 3.200; respuestas: 8.304, se pagan 7.304;
  - Meta cobra 10.504 mensajes: Argentina US$126, Brasil US$84;
  - recargo de Twilio: 19.696 × 0,005 = US$98,5.
- **360dialog (b)**: programa Growth, €500 + €25 por canal, repartido entre
  10 clínicas → €75 ≈ US$87 por clínica.
- **Puntos de corte** (a partir de dónde 360dialog sale más barato que
  Twilio): 57 / 0,005 ≈ 11.400 mensajes con el caso (a) y 87 / 0,005 ≈
  17.400 con el (b).

## Cómo se contaron los mensajes

Supuestos: 8 turnos por silla por día, 16 días al mes, todos por el bot.

**Por turno:**
- 7 mensajes del bot al paciente (charla);
- 2 recordatorios (flujo `Recordatorios de Turnos (Polling 24h y 2h)`, hoy
  inactivo y fuera de alcance según `project status/node-list-sistema.md`;
  se cuenta igual, por si se activa en producción);
- 2 al dentista (decisión 32 de `control-de-stock.md`: pregunta 15 min
  después del turno, más la confirmación).

**Recibidos:** 8 por turno (paciente + dentista).

**Por mes:**
- 1 cierre del día por silla y por día;
- stock: 30 mensajes por silla (1 silla: 30; 2 sillas: 60; 5 sillas: 150).

**Qué se cobra:**
- Avisos (se pagan todos): 3 por turno (2 recordatorios + la pregunta al
  dentista) + los cierres.
- Respuestas: el resto de lo que manda el bot; se pagan las que pasan de
  1.000.

Cuenta de la clínica actual:
- 256 turnos → el bot manda 256 × 11 + 60 = 2.876;
- avisos: 256 × 3 + 32 = 800;
- respuestas: 2.076, se pagan 1.076;
- total que cobra Meta: 1.876;
- Argentina: × 0,012 = US$22,5. Brasil: × 0,008 = US$15,0.
- Twilio: (2.876 + 2.048) × 0,005 = US$24,6.
- 360dialog: €49 ≈ US$57 (tipo de cambio aproximado, 1 EUR = 1,16 USD).

Punto donde 360dialog empieza a convenir más que Twilio: 57 / 0,005 ≈ 11.400
mensajes al mes (enviados + recibidos).

**Criterio conservador:** la pregunta al dentista después del turno se contó
como aviso pago. Si el dentista le escribió al bot en las últimas 24 h, sería
una respuesta y podría caer en las 1.000 gratis.

## Qué falta confirmar

1. Las tarifas de utilidad de Argentina y Brasil en la tabla oficial de Meta,
   y las 1.000 respuestas gratis.
2. Si Twilio cobra el recargo de US$0,005 también en los mensajes del
   paciente con la cuenta configurada para Argentina/Brasil (su página lo dice
   para todos los países).
3. Impuestos de pagar en dólares con tarjeta: en Argentina (percepciones de
   Ganancias o Bienes Personales, si siguen vigentes) y en Brasil (IOF, que
   subió en 2025). Depende de dónde esté registrada nuestra empresa → contador.
4. Si YCloud paga por la clínica y si tiene alguna forma de conectarse con
   Chatwoot.
5. Si una cuenta común de 360dialog (sin el programa de socios) puede pagar
   las cuentas de varias clínicas.
6. (2026-09-26) Que con la cuenta de Meta de la clínica conectada a nuestra
   subcuenta de Twilio, los cargos de Meta van a Twilio y no a la clínica. La
   página de precios de Twilio dice que "pasa" la tarifa de Meta, pero la guía
   del Tech Provider program no habla de facturación.
7. (2026-09-26) Qué ve la clínica en el panel de estadísticas de Meta. Solo
   hay fuentes secundarias ([respond.io](https://respond.io/help/organization-settings/whatsapp-fees)),
   que dicen que el dueño de la cuenta ve un costo aproximado.

## De quién es la cuenta de Meta (2026-09-26)

| Dato | Fuente | Confianza |
|---|---|---|
| Twilio, programa para empresas que dan WhatsApp a sus clientes: cada cliente crea su propia cuenta de WhatsApp con "Iniciar sesión con Facebook" y crea o elige su cuenta de empresa en Meta; no se permite una cuenta compartida del proveedor; el cliente verifica el número con un código | [Twilio Tech Provider program](https://www.twilio.com/docs/whatsapp/isv/tech-provider-program), [Register senders (ISVs)](https://www.twilio.com/docs/whatsapp/isv/register-senders) | Alta |
| El nombre que ven los pacientes lo revisa Meta; si lo rechaza, el número queda en 250 avisos por día y puede desconectarse | [Twilio Self Sign-up](https://www.twilio.com/docs/whatsapp/self-sign-up) | Alta |
| 360dialog: "cada cliente crea y es dueño de su propia cuenta de Meta y de WhatsApp"; que la cuenta sea del socio existe, pero no se recomienda para un solo cliente | [360dialog, docs de socios](https://docs.360dialog.com/partner/get-started/billing-models.md) (respuesta del buscador de sus docs) | Media-alta |

## Descartados, y por qué

- **Conexión directa con Meta (Cloud API)**: la clínica tendría que cargar su
  tarjeta en Meta, y nosotros no podemos pagar por ella (solo los "Solution
  Partner" pueden). Además, Dueño y el socio no quieren lidiar directo con
  Meta.
- **Zenvia / Blip** para clínicas chicas: el fijo solo (R$600 a R$1.000+) ya
  cuesta más que todo WhatsApp con Twilio. Se reconsideran solo si nuestra
  empresa en Brasil necesita nota fiscal en reales.
- **360dialog para arrancar**: Chatwoot lo sacó (hay que armar un puente) y
  el modelo en que pagamos nosotros exige el programa de socios, desde
  €250/mes. Conviene recién con clínicas grandes o con muchas clínicas.
- **Gupshup**: no publica precios claros, tiene fijo y no se conecta directo
  con Chatwoot. No suma nada que no dé Twilio.
