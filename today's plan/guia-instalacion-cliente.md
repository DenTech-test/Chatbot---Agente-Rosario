<!--
Guía para la CLÍNICA. Va en pareja con `manual-instalacion.md` (guía del
técnico): cada paso de acá (C1-C7) es el que nombra la línea "Espera al
cliente" de ese manual. Si cambia un paso de un lado, se cambia del otro.

Cómo se usa: Dueño la copia, completa los marcadores y la manda a la clínica
el día 0 del alta (paso 2.0 del manual). Marcadores de esta guía:
- {{NOMBRE_CLINICA}}: nombre de la clínica.
- {{CONTACTO_SOPORTE}}: a quién escribirle (nombre + WhatsApp).
- {{FECHA_SALIDA}}: el día estimado en que el asistente empieza a atender.
Los valores reales nunca van en este archivo (regla de marcadores, AGENTS.md).

Escrita para alguien que no sabe nada de sistemas: sin palabras técnicas.
La única herramienta que se nombra es "la app de Chatwoot", porque la
instalan ellos.

Historial:
- 2026-10-12: primera versión (decisiones de Dueño: el conteo de stock lo hace
  la clínica, el aviso a pacientes lo publica la clínica con nuestro texto,
  los emails de los dentistas son de Google).
- 2026-10-12: el paso 3 suma lo del cuestionario nuevo
  (`cuestionario-clinica.md`): nombre en WhatsApp, sillones, precios y
  recordatorios.
-->

# Cómo ponemos en marcha el asistente de WhatsApp en {{NOMBRE_CLINICA}}

El asistente atiende a sus pacientes por WhatsApp: da turnos, los cambia, los
cancela, manda recordatorios y les avisa a ustedes cuando un paciente necesita
hablar con una persona. Además lleva la cuenta de los insumos del consultorio.

**De qué nos ocupamos nosotros:** de todo lo técnico. Armamos el sistema,
conectamos WhatsApp oficial, hacemos los trámites con WhatsApp y pagamos los
mensajes (está incluido en el abono). Ustedes no cargan tarjetas ni reciben
facturas de nadie más.

**Qué necesitamos de ustedes:** 7 cosas, casi todas cortas. En total son unas
**2 a 3 semanas**, contadas desde que tenemos la línea, la llamada y el
cuestionario contestado, hasta que el asistente atiende pacientes (fecha estimada: {{FECHA_SALIDA}}). Lo que más demora son los pasos
1 a 4: si los hacen en los primeros días, no se atrasa nada.

## Calendario

| Cuándo | Qué hacen ustedes |
|---|---|
| Días 1 y 2 | Paso 1 (línea nueva), paso 2 (llamada de 15 minutos), y arrancar los pasos 3 (datos) y 4 (contrato) |
| Días 2 a 5 | Terminar el paso 3. Cuando les llegue el aviso, paso 5 (cada dentista acepta las invitaciones e instala la app) |
| Días 7 a 10 | Paso 6: unos días de prueba, solo entre ustedes y nosotros |
| El día de la salida | Paso 7: avisarles a los pacientes del número nuevo |

Mientras tanto, nosotros armamos todo y esperamos que WhatsApp apruebe el
nombre que van a ver los pacientes (tarda de 2 a 5 días y no depende de
ustedes).

---

## Paso 1 — Sacar una línea nueva

- **Qué**: comprar un chip nuevo, de cualquier compañía. Ese va a ser el
  número del asistente: el que los pacientes guardan y al que escriben.
- **Quién**: cualquier persona de la clínica.
- **Cuánto lleva**: lo que tarde ir a comprarlo.
- **Por qué**: WhatsApp oficial pide un número que no se use en ningún
  celular. Si usan uno que ya tiene WhatsApp, se pierde todo lo de esa cuenta.
- **Listo cuando**: tienen el chip y saben el número.
- ⚠ **Importante**:
  - No instalen WhatsApp con ese número, ni en un celular ni en WhatsApp
    Business. Si lo hacen, el asistente deja de funcionar.
  - **La línea tiene que estar siempre activa y paga.** Si la compañía la da
    de baja, el número se pierde y los pacientes no pueden volver a escribir.
    Les conviene un plan con débito automático.
  - Guarden el chip en la clínica, en un lugar seguro. Se usa una vez (paso 2)
    y en algún caso raro puede volver a hacer falta.

## Paso 2 — Llamada de 15 minutos con nosotros

- **Qué**: una videollamada corta donde creamos la cuenta de WhatsApp oficial
  de la clínica y conectamos el número. Nosotros les vamos diciendo qué tocar.
- **Quién**: una persona de la clínica que tenga **Facebook** (lo pide
  WhatsApp para crear la cuenta) y que tenga **el chip a mano**, puesto en un
  celular, porque llega un código por mensaje de texto.
- **Cuánto lleva**: unos 15 minutos.
- **Por qué**: WhatsApp pide que la cuenta sea de la clínica. Al final de la
  llamada nos dejan como administradores y del resto nos ocupamos nosotros.
- **Listo cuando**: terminamos la llamada y les confirmamos que el número
  quedó conectado.
- 💡 Para agendarla, pásennos dos o tres días y horarios en que puedan.

## Paso 3 — Pasarnos los datos de la clínica

Les mandamos un cuestionario. Pueden contestarlo de a partes y, si en algo la
respuesta es "depende" o "no sé", pónganlo así: no pasa nada.

- **Qué tienen que contestar**:
  - **De cada dentista**: nombre, WhatsApp, días y horarios en que atiende,
    a qué se dedica, qué tratamientos hace y **un email de Google** (Gmail o
    de una cuenta de Google). Lo usamos para mostrarle sus turnos en el
    Google Calendar del celular.
  - **De la clínica**: el nombre que ven los pacientes en WhatsApp, la
    dirección, el teléfono que el asistente da a los pacientes, cuántos
    sillones tienen y quién atiende en cada uno, los tratamientos con su
    duración y su **precio**, y si trabajan con obras sociales y cómo.
  - **Cómo atiende el asistente**: cuántos recordatorios le manda al paciente
    antes del turno y cuándo, qué hace con una urgencia, y las preguntas
    frecuentes (les mostramos lo que contestaría hoy y ustedes lo corrigen).
  - **Insumos**: la lista de lo que usan, dónde y cada cuánto compran y
    **cuánto tienen hoy de cada uno** (un conteo del día). Con ese conteo el
    asistente arranca sabiendo qué hay y les avisa cuando algo se termina.
- **Quién**: los dentistas. El conteo de insumos lo puede hacer cualquiera de
  la clínica.
- **Cuánto lleva**: una a dos horas en total, repartidas como quieran. El
  conteo de insumos es lo más largo.
- **Por qué**: el asistente solo sabe lo que le contamos. Si un horario está
  mal, da turnos mal.
- **Listo cuando**: el cuestionario está completo y nosotros les confirmamos
  que no falta nada.

## Paso 4 — Firmar el contrato de datos

- **Qué**: un contrato corto que dice cómo cuidamos los datos de sus
  pacientes (quién los ve, dónde se guardan, qué pasa si dejan el servicio).
- **Quién**: quien firme por la clínica.
- **Cuánto lleva**: leerlo y firmarlo.
- **Por qué**: son datos de salud. **Hasta que no esté firmado no cargamos
  ningún dato real de pacientes** y el asistente no empieza a atender.
- **Listo cuando**: nos devuelven el contrato firmado.

## Paso 5 — Cada dentista: aceptar las invitaciones e instalar la app

Cuando tengamos todo armado (alrededor del día 5), a cada dentista le llegan
dos mails al email del paso 3:

1. **Un Google Calendar compartido**: lo aceptan desde el mail. Ahí van a ver
   los turnos que da el asistente.
2. **Una invitación a Chatwoot**: entran al link y eligen una contraseña.
   Después instalan **la app de Chatwoot** en el celular (está en la tienda de
   aplicaciones, es gratis) y entran con ese email y esa contraseña. Cuando
   un paciente pregunta algo que el asistente no puede contestar, la charla
   les aparece ahí, a su nombre, y además les llega un aviso por WhatsApp.
   Contestan desde la app y, cuando terminan, tocan **"Resolver"** para que
   el asistente siga con esa charla.

Además, cada dentista **le manda un "hola" al número del asistente** (el del
paso 1) desde su propio WhatsApp. Es una sola vez: así el asistente tiene un
chat abierto con cada uno y les puede mandar la lista de compras y los avisos
de insumos que se están por terminar. Si un dentista nunca le escribió, esos
mensajes no le llegan (nos enteramos nosotros y les avisamos).

- **Para qué es la app**: cuando un paciente necesita hablar con una persona
  (un reclamo, una consulta que el asistente no sabe contestar), el asistente
  se la pasa al dentista y le llega un aviso. El dentista le contesta al
  paciente desde la app, y el paciente lo ve en el mismo chat de siempre.
- **Quién**: cada dentista, en su celular.
- **Cuánto lleva**: 10 minutos.
- **Listo cuando**: cada dentista ve el calendario, entró a la app y le
  escribió "hola" al asistente.
- 💡 Si un mail no llega, revisen la carpeta de spam y avísennos.

## Paso 6 — Días de prueba

- **Qué**: antes de que escriban los pacientes, probamos el asistente entre
  ustedes y nosotros. Les vamos a pedir que le escriban como si fueran
  pacientes (pedir un turno, cambiarlo, cancelarlo) y que **cada dentista
  conteste desde la app una conversación que le pase el asistente**.
- **Quién**: los dentistas.
- **Cuánto lleva**: unos minutos por día, durante 2 o 3 días.
- **Por qué**: es la última revisión. Si algo no les gusta (cómo habla, qué
  contesta), es el momento de decirlo.
- **Listo cuando**: cada dentista contestó una conversación de prueba y
  ustedes nos dicen que pueden salir.

## Paso 7 — Avisarles a los pacientes

- **Qué**: contarles a sus pacientes que tienen un número nuevo para pedir
  turnos. **Ustedes eligen cuándo**: el asistente ya está listo.
- **Dónde**: donde les quede cómodo: Instagram, el estado de WhatsApp de la
  clínica, un cartel en la recepción o un mensaje a sus pacientes.
- **Quién**: quien maneje las redes o la recepción.
- **Texto modelo** (pueden cambiarlo):

  > ¡Novedad en {{NOMBRE_CLINICA}}! Ahora pueden pedir, cambiar o cancelar su
  > turno por WhatsApp, a cualquier hora, escribiendo a este número:
  > [número del paso 1]. Les contesta nuestro asistente y, si hace falta, los
  > pasa con nosotros.

- **Listo cuando**: el aviso está publicado.

---

## Después de la salida: avísennos si…

Escríbanle a {{CONTACTO_SOPORTE}} cuando:

- **cambia un horario** o alguien se toma vacaciones (también se lo pueden
  decir al asistente por WhatsApp, desde el número de un dentista: les
  explicamos cómo en los días de prueba);
- **entra o se va un dentista**. Si entra uno, mándennos lo mismo que del
  resto en el paso 3: su nombre, su WhatsApp, su email de Google, qué días y
  en qué horario atiende, a qué se dedica, qué tratamientos hace, si cobra
  distinto que los demás y en qué consultorio atiende. Después él hace lo
  del paso 5. Si se va uno, avísennos antes de su último día, así acordamos
  qué hacemos con sus turnos;
- **se pierde el chip**, o la compañía avisa que va a dar de baja la línea:
  ese mismo día, para no perder el número;
- **el asistente no contesta** o contesta algo raro: mándennos una captura.

## Lista para tachar

- [ ] 1. Línea nueva, sin WhatsApp instalado y con el pago al día
- [ ] 2. Llamada de 15 minutos hecha (con Facebook y el chip a mano)
- [ ] 3. Cuestionario completo, con el conteo de insumos
- [ ] 4. Contrato de datos firmado
- [ ] 5. Cada dentista: calendario aceptado, app de Chatwoot instalada y
  "hola" mandado al asistente
- [ ] 6. Días de prueba hechos
- [ ] 7. Aviso a los pacientes publicado
