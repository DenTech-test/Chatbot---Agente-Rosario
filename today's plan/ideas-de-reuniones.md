# Ideas de reuniones: clasificación y prioridad

> Abierto 20/10. Índice de los 23 temas anotados en reuniones anteriores.
> Cada tema dice a quién va dirigido, qué hay ya en el repo, en qué cubo de
> prioridad cae y qué falta decidir. Cuando un tema necesita diseño propio,
> se abre un sub-plan (o se amplía el archivo que ya existe) y acá queda solo
> el puntero.

## Contexto

Horizonte (Dueño, 20/10): salir a producción con la clínica actual a fin de
octubre y cerrar 5 o 6 clínicas para poder constituir la SAS. La prioridad se
ordena contra ese horizonte, en tres cubos:

- **Cubo 1, bloquea la salida** (antes de fin de octubre).
- **Cubo 2, bloquea o empuja la venta** (de la 2ª a la 6ª clínica).
- **Cubo 3, suma valor después** (con clínicas andando y datos reales).

Destinatarios: **P** paciente · **D** dentista/clínica · **A** administrador
(Dueño) · **N** negocio (Dueño y socio) · **C** lo decide cada clínica (se
construye con parámetros, la clínica elige el valor).

## Tabla resumen

| # | Tema | Para | Cubo | Ya existe | Estado |
|---|---|---|---|---|---|
| 5 | Seguridad: agente + VPS + credenciales | A | 1 | `defensa-de-seguridad.md` (solo guardrails del agente) | Falta la parte VPS/credenciales |
| 15 | Avisos de todo cambio de agenda | P, D | 1 | `notificacion-acciones-dentista.md`, avisos de cancelar/reagendar | Falta auditar qué cambio no avisa |
| 13 | Base de datos | A | — | Decidido en `pase-a-produccion.md`: un Supabase Pro (São Paulo) por clínica | Cerrado |
| 22 | Actualizar clínicas en producción | A | 2 | `actualizar-clinicas.md` (25/10) | Plan con OK; DEV + ensayo y tanda A antes de la salida, scripts después |
| 14 | Clonar para una clínica nueva | A | 2 | `manual-instalacion.md` | Se corrige en la 1ª instalación real |
| 11 | La clínica contrata un dentista | A, D | 2 | `manual-instalacion.md`, `### 3.1 Entra un dentista nuevo` (25/10) | Procedimiento escrito, sin probar; sacar los dentistas del prompt: plan con OK (15/11, `dentistas-desde-la-base.md`), se construye después de la prueba general; la baja (3.2): abierta, plan con Opus más adelante |
| 19 | Lista de acciones para vender | N | 2 | `resultados esperados/Acciones esperadas del agente.md` (técnica); versión para clientes en `Mapa de proyecto/acciones-para-vender.md` (25/10) | Corregida el 11/11 y el 14/11 y pasada al socio el 11/11; falta que Dueño termine su revisión y el socio elija orden y argumentos |
| 6 | ¿HighLevel? | N | 3 (26/10) | `futuras mejoras/highlevel-y-hostinger-agent.md` | Pospuesto (Dueño, 26/10): no es importante por ahora |
| 16 | ¿"Agent" de Hostinger? | N, A | 3 (26/10) | `futuras mejoras/highlevel-y-hostinger-agent.md` | Pospuesto con el 6 |
| 8 | Obra social guardada una vez | P, C | **1** (26/10) | `obra-social.md` (26/10) | **Dueño (26/10): va en la salida** (`reunion-y-salida.md`, parte 8). Diseñada con opciones; respuestas A7-A8 confirmadas el 04/11 (`obra-social.md`); la parte B ("pide") va en la prueba general |
| 4 | Revivir pacientes perdidos | P, C | 2 | `recuperar-pacientes.md` (22/10) | Construido, workflows apagados; falta publicar y la prueba general con crédito |
| 20 | Seguimiento de consultas sin turno | P | 2 | `recuperar-pacientes.md` (22/10) | Construido junto con el 4 (mismo estado) |
| 23 | Asistente de instalación | D | 3 | `guia-instalacion-cliente.md` (C1-C7) | Primero revisar qué hace la clínica |
| 1 | Turnos cada 30 min | P, C | **1** (26/10) | — | Con pinzas: parámetro por clínica. **Dueño (26/10): va en la salida** (parte 8). **Pospuesto (26/10):** hoy ya son cada 15 y los de 45 min dejarían huecos; se pregunta a los dentistas (D12 del cuestionario) y se construye solo si eligen 30 |
| 2 | "Estoy demorado" | D, P | **1** (26/10) | — | Alcance decidido el 20/10. **Dueño (26/10): va en la salida** (parte 8) |
| 3 | Derivar a otro dentista | P, C | **1** (26/10) | `asignar-dentista.md` (26/10) | **Dueño (26/10): va en la salida** (parte 8). Diseñado con opciones (familiar / comercial / como hoy); espera D14 de la reunión |
| 12 | Preferencias y "mañas" de la clínica | D, C | 3 | Horarios: `Archivo/Consultar disponibilidad/planes/2026-10-20.md` (cerrado 20/10) | Lo de horarios ya está; lo demás, diseñar |
| 9 | Planilla de stock más prolija | D | 3 | Planilla de Google Sheets de stock | Diseñar |
| 10 | PDF mensual de movimientos | D | 3 | — | Diseñar |
| 18 | Confirmación de insumos configurable | D, C | 3 | Pregunta 15 min después del turno siguiente (stock) | Sumar la opción "todo al final del día" |
| 17 + 7 | Estadísticas + recomendaciones | D | 3 | `futuras mejoras/panel-central.md` | Va con el panel web |
| 21 | RAG o herramientas de consulta | A | 3 | `futuras mejoras/precio-tratamientos.md`, `faq-info-general-cerebro.md` | Herramientas antes que RAG |

## Temas

### Cubo 1: bloquea la salida

**5. Seguridad.** El plan existente cubre solo los guardrails del agente
(prompt injection). Falta la mitad del servidor: firewall y puertos del VPS,
acceso SSH, dónde viven las credenciales (variables de entorno de Easypanel,
no en workflows ni en el repo), quién puede entrar a n8n y a Supabase, y
copias de seguridad. Es la única pieza de esta lista que puede costar caro si
sale mal con datos de salud de pacientes. → Sub-plan: ampliar
`defensa-de-seguridad.md` con una sección "Servidor y credenciales".

**15. Avisos de cambios de agenda.** Casi todo existe. Lo que falta es una
pasada que liste cada forma de cambiar un turno (paciente, dentista,
renegociación, bloqueo, cron) y marque quién recibe aviso. Es corta y evita
que la primera queja real sea "me cancelaron y nadie me avisó".

**13. Base de datos.** Cerrado: un proyecto Supabase Pro en São Paulo por
clínica, fuera del VPS. No se reabre salvo que el costo por clínica no cierre
con el abono.

### Cubo 2: bloquea o empuja la venta

**22. Actualizar clínicas en producción.** Con 1 clínica se edita a mano. Con
6, cada cambio es 6 veces el riesgo y 6 veces el trabajo. Hace falta decidir
antes de la 2ª clínica cómo viaja un cambio (exportar workflow → importar en
cada n8n, migraciones de Supabase numeradas, prompts armados por script por
clínica). Es la base del 14.

**14. Clonar.** El manual existe. La 1ª instalación nueva lo pone a prueba;
se corrige ahí.

**11. Dentista nuevo.** Con la tabla de horarios ya armada, el alta es cargar
filas y un calendario. Falta escribir el procedimiento (qué cargamos nosotros,
qué datos pide la clínica) y decidir si más adelante lo puede hacer el bot.

✅ (25/10) **Procedimiento escrito**: `manual-instalacion.md`, `## Parte 3 —
Cambios en una clínica que ya está andando` (3.1 alta, 3.2 baja). Lo que pide
la clínica quedó en `guia-instalacion-cliente.md`, `## Después de la salida:
avísennos si…`. Lo que salió al armarlo:
- **Los workflows ya están listos para un dentista nuevo**: todos lo buscan
  en la base. Lo único escrito a mano es el **prompt del Cerebro** (5
  lugares: lista, tabla de `dentista_id`, quién hace cada tratamiento y dos
  pipelines). Por eso hoy cada alta es un cambio de prompt (M) con prueba de
  OpenAI.
- **Propuesta (sin decidir, para después de la salida):** que el Cerebro
  reciba la lista de dentistas desde la base (id, especialidad, qué
  tratamientos hace), como ya recibe los horarios en "Horarios de atención".
  Ejemplo: hoy, sumar a "Dentista E" es tocar el prompt, probarlo con crédito
  y publicarlo; con el cambio, son 3 filas en la base y listo. Va bien con
  muchas clínicas (cada una tiene sus dentistas) y es lo que hace falta antes
  de que lo pueda hacer el bot o el panel web. Costo: una tabla nueva (qué
  tratamiento hace cada dentista) y un cambio en el Cerebro (M). Mientras
  haya una sola clínica y las altas sean raras, el procedimiento a mano
  alcanza.
- **Decidido (Dueño, 14/11): la propuesta va.** No se construye ahora, pero se
  deja diseñada para poder actuar enseguida cuando entre otra clínica o otro
  dentista. Falta escribir su plan (M, con Opus): tabla de qué tratamiento hace
  cada dentista, cambio del Cerebro y cómo se prueba.
  ✅ (15/11) Plan escrito y con OK: `today's plan/dentistas-desde-la-base.md`
  (quedó L por el cambio en la base; suma un freno por tratamiento en las
  herramientas). Se construye después de la prueba general.
- **La baja tiene un riesgo**: mientras su número siga con `rol =
  'dentista'`, el bot lo trata como dentista (ve y cambia su agenda, recibe
  avisos). Falta decidir cómo se le corta el acceso y qué pasa con sus turnos
  futuros (3.2). **Dueño (14/11): queda abierto; el plan se define más
  adelante, en una sesión con Opus.**
  (18-19/11) Plan escrito: `today's plan/baja-de-dentista.md` (L). Dueño contestó las 4 preguntas el 18/11; encargo escrito y revisado por Codex (19/11); falta el OK.

**19. Acciones para vender.** Barato y suma directo a la venta: tomar la lista
técnica y pasarla a lenguaje de cliente ("el bot agenda, reagenda, avisa…").
Va con el criterio de "documentos por audiencia". Reparto (20/10): el socio
vende y es quien sabe qué argumento pesa, así que él define el enfoque y el
orden; Dueño (con Claude) aporta la lista de lo que el sistema hace de verdad
hoy, para no prometer algo que no está construido.

**6 y 16. HighLevel y Hostinger Agent.** Conviene mirarlos antes de salir a
vender, para saber cómo nos posicionamos: si alguno hace lo mismo más barato,
el argumento de venta cambia. Investigación corta, no un cambio de dirección.

**8. Obra social.** En Argentina casi todas las clínicas la piden, así que es
argumento de venta. Diseño tentativo: se pregunta la primera vez y se guarda
en el paciente; en cada turno nuevo el bot la menciona ("¿seguís con X?") en
vez de volver a preguntarla. Si cambió, se actualiza y queda el cambio en el
historial. Falta definir qué hace la clínica con la obra social (¿cambia
precio, cobertura, qué dentista atiende?).

**4 y 20. Leads perdidos.** Los dos son leads perdidos, por distintas
circunstancias: el 4 es alguien que ya fue paciente (canceló, no vino o no
vuelve hace tiempo) y el 20, alguien que escribió y no agendó. Es el argumento
de venta más fuerte ("el sistema te recupera pacientes"). **Costo a tener en
cuenta:** pasadas 24 h de silencio, WhatsApp solo deja escribir con plantillas
aprobadas por Meta, que se pagan por mensaje (las de marketing son las más
caras). Como el abono es fijo con WhatsApp incluido, ese costo lo pagamos
nosotros: hay que ponerle tope o cobrarlo aparte. El descuento lo decide cada
clínica.

### Cubo 3: suma valor después

**23. Asistente de instalación.** Antes de pensar el asistente hay que cerrar
qué hace la clínica y qué no (sacar la línea, escanear el QR del integrador,
pasar datos). Eso ya está escrito en `guia-instalacion-cliente.md` (C1-C7):
se revisa en la 1ª instalación nueva. El asistente tiene sentido recién si
esa guía genera muchas preguntas.

**1. Turnos cada 30 min (solo cambia la hora de inicio).** Con pinzas: ordena
la agenda, pero ofrece menos horarios y deja huecos. Ejemplo: un turno de 45
min a las 10:00 termina 10:45; el siguiente recién puede empezar 11:00, así
que esos 15 min quedan sin uso. Se hace como parámetro por clínica (15 por
defecto), no como cambio fijo.

**2. "Estoy demorado".** Decidido (20/10): se avisa solo a los pacientes
cuyo turno cae dentro de la demora y el calendario no se mueve. Ejemplo: el
dentista avisa a las 15:30 que va 40 min atrasado → se avisa al de las 16:00
(y al de las 16:30 si la demora llega), no al de las 18:00.

**3. Derivación.** Ya hay un archivo en futuras mejoras. Depende de definir el
tipo de clínica: en una familiar el paciente quiere a "su" dentista; en una
comercial, el primer horario libre. Sería un parámetro por clínica.

**12. Preferencias y "mañas".** Los horarios (la guitarra de los miércoles) ya
los cubre `Archivo/Consultar disponibilidad/planes/2026-10-20.md`. Lo nuevo es que la clínica le pase
costumbres al bot sin que toquemos el sistema. Riesgo: texto libre que entra
al prompt puede contradecir las reglas o servir para prompt injection. Lo más
seguro es un menú de opciones cerradas que crece con lo que pidan las
clínicas, en vez de un campo libre. Se diseña con el panel web.

**9. Planilla de stock.** Mejorar la planilla de Google Sheets que ven las
clínicas: colores para faltantes y críticos, una pestaña de movimientos, filtros.

**10. PDF mensual.** Para el dueño de la clínica y para el contador. Guardado:
lo más simple es mandarlo y que la clínica lo guarde donde quiera; lo más
cómodo, dejarlo además en una carpeta de Drive de la clínica (ya tiene
Workspace).

**18. Confirmación de insumos.** Hoy el bot pregunta 15 min después del turno
siguiente. Sumar una opción por dentista: "de a uno" (como hoy) o "todo junto
al final del día".

**17 + 7. Estadísticas y recomendaciones.** Una cosa en dos capas: primero los
números del mes (con historial de meses anteriores) y encima las sugerencias.
Las recomendaciones necesitan meses de datos reales, así que llegan tarde
igual. Va dentro de `futuras mejoras/panel-central.md`.

**21. RAG.** Para lo que usa hoy el bot (precios, horarios, obra social), las
herramientas de consulta ("consultar precios") alcanzan y salen más baratas:
el dato sale del prompt y se busca solo cuando hace falta. RAG sirve para
documentos largos y sueltos, cosa que hoy no hay.

## Pasada de avisos (#15) — resultado (21/10, solo lectura, nada cambiado)

Se leyeron en n8n (versión publicada) todos los caminos que cambian un turno.
Los turnos de `Barrido de turnos sin confirmar` y `Registrar cierre de día`
(pasan a `atendido`/`ausente` después de la hora) quedan afuera: no cambian
la agenda de nadie.

| Quién cambia el turno | Cómo | ¿Se entera el paciente? | ¿Se entera el dentista? |
|---|---|---|---|
| Paciente | agenda / mueve / cancela por el bot | Sí (es quien habla) | **No**: solo cambia el evento en su Google Calendar, sin notificación (hueco 1) |
| Dentista | agenda / mueve / cancela por el Asesor | Sí: "agendó", "movió", "tuvo que cancelar" por WhatsApp y queda en `mensajes_historial` | Sí (es quien habla) |
| Dentista | bloquea un horario con turnos adentro | Sí: el agente de renegociación le escribe | Sí (el Asesor le dice cuántos turnos pisa) |
| Paciente, dentro de una renegociación | elige otro horario o cancela | Sí (es quien habla) | **No** (hueco 2) |
| Sistema | vence una renegociación sin respuesta (72 h) | Sí: mensaje de cierre; si falla, Telegram | **No** (hueco 2) |
| Falla de Google Calendar | en cualquiera de los anteriores | Según el caso | Telegram al chat fijo "Aviso de errores", no al dentista |
| Secretaria o dentista a mano | mueve el evento en Google Calendar o escribe en Chatwoot | No | — (el sistema no se entera: la sincronización va de la base al calendario, nunca al revés; hueco 5) |

**Huecos:**

1. **El dentista no se entera de lo que hace el paciente.** Ejemplo: a las 8
   un paciente cancela el turno de las 9; el dentista lo descubre cuando no
   llega nadie, o si justo mira el calendario. Para Dueño: hay que elegir
   cuándo avisar (siempre / solo si el turno es en las próximas X horas /
   nunca, que mire el calendario). Es una preferencia de la clínica, así que
   se construye como parámetro (memoria `feedback_clinica_elige_valores`).
2. **El dentista no se entera de cómo terminó una renegociación** (el
   paciente pasó al martes 10:00, canceló o no contestó y venció). Mismo
   aviso que el 1, conviene resolverlos juntos.
3. **Los avisos al paciente fallan en silencio si no tiene conversación en
   Chatwoot.** En los 3 flujos del dentista y en `Detectar turnos afectados`,
   si la búsqueda del contacto o de la conversación vuelve vacía, los nodos
   siguen (`continueRegularOutput`) y el mensaje no sale, sin Telegram. Le
   pasa, por ejemplo, a un paciente que la clínica cargó a mano y nunca
   escribió. `Vencer renegociaciones` ya resuelve esto con `Avisar gap por
   telegram`: copiar ese patrón. Técnico, sin decisión de Dueño; tamaño M
   (4 workflows).
4. **Ventana de 24 h de WhatsApp.** Los avisos "agendó", "movió", "tuvo que
   cancelar" y el cierre por vencimiento salen como texto libre; con la API
   oficial, si el paciente no escribió en las últimas 24 h, no llegan. La
   regla general ya está en `pase-a-produccion.md` (mensajes por su cuenta →
   plantillas); se sumaron estos 4 a la lista.
5. **Cambios hechos fuera del bot** (en Google Calendar o en Chatwoot): ni la
   base ni el paciente se enteran. Es de diseño; se anota para el panel web,
   que sería el único lugar para tocar la agenda a mano.

## Pendientes de la discusión

- [x] **2:** solo los turnos dentro de la demora; el calendario no se mueve (20/10).
- [x] **Orden dentro del cubo 2:** confirmado por Dueño (20/10).
- [ ] **1:** confirmar que va como parámetro por clínica y no como cambio fijo.
- [x] **4/20:** las plantillas se cobran aparte a la clínica (Dueño, 22/10).
  Plan propio: `recuperar-pacientes.md`.
- [x] **6/16:** pospuesto a futuras mejoras (Dueño, 26/10):
  `futuras mejoras/highlevel-y-hostinger-agent.md`.

## Próximos pasos

1. Cubo 1, #5: sumar a `defensa-de-seguridad.md` la sección "Servidor y
   credenciales" (firewall, SSH, credenciales en Easypanel, accesos a n8n y
   Supabase, backups), en una conversación nueva.
2. ✅ (21/10) Cubo 1, #15: pasada de avisos hecha (`## Pasada de avisos`).
   Dueño eligió la opción b (21/10). Huecos 1-3 en
   `avisos-cambios-de-turno.md`.
3. Cubo 2 en el orden de la tabla: 22, 19, 6/16, 4/20, 8, 11/14.
4. ✅ (25/10) #22: plan `actualizar-clinicas.md` con OK de Dueño. De ahí
   sale un requisito nuevo de la salida: armar DEV y la clínica de ensayo
   (decisión 13 de ese plan). Siguen 19, 11 y 6/16.
5. ✅ (25/10) #19: borrador `Mapa de proyecto/acciones-para-vender.md`
   (funciona hoy / se prende en la salida / en prueba / no prometer). Falta:
   Dueño revisa el recuadro de arriba del archivo y se lo pasa al socio, que
   elige el orden y los argumentos. Sigue el #11. (10/11) Puesta al día con el
   estado real (Claude, leyendo planes, sin probar). El 11/11 se la pasó al socio; la revisión
   de Dueño sigue pendiente. (11/11) Corrección tras comparar con n8n y la base
  (stock automático, "Estoy demorado", obra social, precios); ver el recuadro
  del archivo. (14/11) Otra corrección contra planes y n8n (reagendar con otro
  dentista, recordatorios, recuperar pacientes); decisiones de Dueño: costo de
  los mensajes de WhatsApp incluido en el abono, plazo de 2 a 3 semanas.
6. ✅ (25/10) #11: procedimiento de alta escrito (`manual-instalacion.md`,
   `### 3.1 Entra un dentista nuevo`); se prueba con el primer dentista que
   entre. (14/11) Dueño decidió que la propuesta de sacar los dentistas del
   prompt va (plan por escribir, sin construir) y que la baja (3.2) queda
   abierta para un plan aparte con Opus. Sigue el #6/16.
7. ⏸ (26/10) #6/16 pospuesto por Dueño a
   `futuras mejoras/highlevel-y-hostinger-agent.md`. Del cubo 2 quedan 4/20
   (en prueba general) y 8 (parte 8 de `reunion-y-salida.md`).
