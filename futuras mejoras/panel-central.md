# Panel central — el objetivo final del producto

Este archivo es solo referencia. No forma parte de ningún plan activo. Es un
**registro de idea**: fija cómo se ve el resultado final y cuáles son los
eslabones de la cadena, no los pasos para construirlo. Recoge la visión que
Dueño describió el 2026-09-21 y la amplía con la conversación del 2026-10-05
(alta por cuestionario, agenda propia, quién ve qué, asistente de cobros).

## 1. La idea en una frase

Una clínica entra a nuestra web, contesta un cuestionario corto y en pocos días
tiene su asistente de WhatsApp y su panel funcionando con sus datos. Lo demás
(stock, historial clínico, obras sociales, cobros) lo completa cuando quiera,
con el panel guiándola.

El panel es una aplicación web donde vive todo lo del consultorio:

- **Agenda**: el calendario de cada dentista con sus turnos (sección 5).
- **Chat con los pacientes**: al estilo de la bandeja de Chatwoot, pero dentro
  de la aplicación.
- **Stock**: lo que hoy va a la planilla espejo de Google Sheets.
- **Historial clínico** de cada paciente.
- **Cobros**: un asistente que sugiere cuánto cobrar (sección 6).
- **Estadísticas**: turnos agendados, cancelados, reprogramados y ausentismo.
- **El asistente en una ventanita**, para hablar con el sistema sin pasar por
  WhatsApp (sección 5.6).

**WhatsApp no se reemplaza.** Los dentistas y los pacientes piensan y se
comunican por WhatsApp, y eso sigue igual. El panel es el lugar donde el
dentista *puede* ver todo junto si quiere, no un lugar al que se lo obliga a
mudarse.

## 2. Cómo se ve el resultado final (el recorrido de una clínica)

1. **Web con cuestionario, en autoservicio.** La clínica lo llena sola, sin
   pasar antes por nosotros. Pregunta solo lo mínimo para arrancar:
   - nombre, dirección y ciudad;
   - horarios de atención;
   - dentistas: nombre, email y días y horas de cada uno;
   - sillas;
   - tratamientos básicos;
   - obras sociales con las que trabaja (las marca de una lista nuestra,
     sección 6);
   - cómo trabaja la clínica: compartida o independiente (sección 5.4);
   - reglas fijas de agenda ("Dentista B no atiende los martes de 14 a 16").

   No se preguntan excepciones puntuales: un curso en un día concreto es un
   bloqueo de agenda y lo maneja "no atiendo ese día".
2. **Agenda una llamada** al terminar el cuestionario (estilo Calendly).
3. **Antes de la llamada, revisamos sus datos.** En la llamada le contamos
   cómo va a funcionar el sistema.
4. **Lo armamos.** En la práctica lleva horas; a la clínica se le promete
   "hasta 3 días hábiles". No es mentirle: es un plazo máximo realista, porque
   el alta del número con Meta sí tarda días. Prometer menos y entregar antes.
5. **Le avisamos por correo** cuando está listo.
6. **Entra al panel con su cuenta de Google** y ya tiene la agenda, el
   asistente en una ventanita y un tutorial con lo que falta ("completá tu
   stock", "cargá tus aranceles").
7. **WhatsApp se conecta** cuando el número está aprobado. Mientras tanto, el
   asistente ya funciona desde el panel.

**Descartado: "listo en un minuto, sin humanos".** Con la llamada en el medio
no hace falta, y evita armar una infraestructura de pruebas instantáneas (cada
instalación cuesta plata por mes aunque la clínica solo esté probando).

## 3. Los eslabones de la cadena

| # | Eslabón | Qué existe hoy |
|---|---|---|
| 1 | Web con el cuestionario | Nada. Es un proyecto aparte, no este repo |
| 2 | Agenda de la llamada | Nada (herramienta tipo Calendly) |
| 3 | Ficha de la clínica: lo que llena el cuestionario | `config/datos-clinica.example.md` ya es, en la práctica, la lista de preguntas |
| 4 | Los datos de la clínica viven en tablas de la base, no escritos en prompts ni en nodos | Parcial: `horarios_atencion` (una fila por franja, desde el 18/10), `precios_tratamientos`, `tratamientos`. Todavía escrito a mano: datos dentro de los prompts (la lista de dentistas del Cerebro) |
| 5 | Plantillas iguales para todas las clínicas (prompts y workflows) | Marcadores `{{…}}` + `scripts/armar-prompt.py` |
| 6 | Alta automática: un script toma la ficha y arma la instalación; una persona revisa | Manual: `today's plan/manual-instalacion.md`, parte 2 |
| 7 | Panel: login con Google + quién ve qué | Nada |
| 8 | Agenda del panel: primero vista, después arrastrar | Las reglas ya existen en los sub-workflows de n8n |
| 9 | Asistente dentro del panel (ventanita) | El agente del dentista ya existe; falta la puerta de entrada |
| 10 | Módulos que se prenden de a uno + tutorial | Nada |
| 11 | Catálogos compartidos nuestros (obras sociales, aranceles oficiales) | Nada |
| 12 | Módulos: stock, historial clínico, cobros, estadísticas | Stock por WhatsApp ✅; historial de turnos ✅; el resto en `futuras mejoras/` |
| 13 | WhatsApp por integrador | Decidido en `today's plan/pase-a-produccion.md` |

**Qué depende de qué** (no es el orden de trabajo, eso se define al retomar):
- 4 → 5 → 6 → 1. El cuestionario es lo más fácil una vez que existen la base
  única y el alta automática: es solo una pantalla que llena la ficha.
- 7 va antes que 8, 9 y 10.
- Cobros depende de historial clínico + aranceles + obras sociales (11).
- Los módulos que se prenden (10) dependen de la decisión abierta sobre
  módulos pagos (sección 7).

## 4. Principios de diseño

- **Un solo lugar para los datos: la base.** El bot y el panel leen las mismas
  tablas. Si la clínica pasa a abrir los sábados, cambia una fila y nadie toca
  n8n. Así no hay una copia de cada prompt por clínica: con 10 clínicas, cada
  mejora al Cerebro sería 10 prompts para regenerar y subir.
- **El panel y n8n son dos clientes de la misma base** (regla de
  `historial-clinico-dashboard-y-asesor.md`). Excepción a decidir: el
  arrastre de la agenda (sección 7).
- **La IA no edita nodos.** Los datos con forma fija (horarios, nombres,
  sillas) los carga un script, que hace siempre lo mismo y no inventa. La IA
  solo ordena los textos libres, siempre con revisión humana antes de aplicar.
- **El cuestionario pregunta lo mínimo.** Lo específico se completa después,
  guiado por el panel. Pedir todo de entrada ahuyenta al que está probando.
- **Varios caminos para la misma tarea.** Mover un turno arrastrándolo o
  pidiéndoselo al asistente: cada persona elige el que prefiera.
- **Módulos que se prenden de a uno.** Cada clínica tiene su lista de módulos
  activos (agenda sí, stock no, cobros no) y el bot y el panel se adaptan. Si
  la clínica no cargó el stock, el bot no ofrece descontar insumos.

## 5. La agenda del panel

### 5.1 Calendario nuevo: la regla del minuto cero

Igual que con el número nuevo de WhatsApp, a la clínica se le crea un
calendario nuevo y arranca desde ahí. Es coherente y no mezcla los eventos
personales del dentista con los turnos.

Los turnos que ya tenían agendados se importan una sola vez, al dar de alta,
**como horario ocupado** y no como turno completo. Un evento viejo exportado de
Google dice "Juan, limpieza, martes 10hs", pero no trae teléfono ni paciente
registrado. Como ocupado, el bot no da ese horario a otra persona, se ve en el
calendario nuevo y no hay que inventar datos de pacientes.

### 5.2 Google Calendar queda como espejo

Hoy ya funciona así: el turno se guarda primero en Supabase (`turnos`) y
después se copia a Google (`Guardar google_event_id`). Lo que manda es la base.
Google se mantiene porque los dentistas ven sus turnos en el celular sin
instalar nada.

**Descartado: meter Google Calendar adentro del panel (embed).** Es lo más
rápido, pero:
- el calendario tiene nombres de pacientes, así que no puede ser público. Solo
  se ve si el navegador tiene abierta la cuenta de Google correcta; en la
  compu de la clínica, con varias cuentas abiertas, puede salir vacío;
- solo sirve para mirar: no se puede agendar con nuestras reglas;
- invita a editar en Google, y si un dentista mueve un turno ahí, la base no
  se entera y el bot sigue creyendo que está en el horario viejo.

La credencial de Google se resuelve con la cuenta de servicio
(`today's plan/pase-a-produccion.md`, decisión 4): no vence y no necesita la
verificación de Google. La página web con políticas de privacidad no alcanza
por sí sola, porque Calendar es un permiso "sensible" que pide verificación de
2 a 6 semanas.

### 5.3 Login con Google

Se entra al panel con la cuenta de Google. Ventajas:
- **No guardamos contraseñas**: la clave la cuida Google. Supabase trae el
  "Iniciar sesión con Google" de fábrica.
- Solo se le pide a Google el email y el nombre. Eso **no requiere la
  verificación** de 2 a 6 semanas, que solo aplica si se pide acceso al
  calendario.

Lo que Google no resuelve: a qué clínica pertenece cada persona y qué rol
tiene. Google dice "esta persona es tal email" y nada más. Para eso hace
falta una tabla nuestra: email → clínica → rol. Es poco trabajo, pero tiene que
existir. Es el mismo problema de varias clínicas que plantea
`google-oauth-produccion.md`.

### 5.4 Quién ve qué: depende de cómo trabaja la clínica

No hay un modelo para todas. Se pregunta en el cuestionario: "¿cómo trabajan
en tu clínica?".

| | **Compartida** (familiar) | **Independiente** (alquilan el lugar) |
|---|---|---|
| Agenda | Todos ven la de todos | Cada uno ve la suya |
| Pacientes e historial clínico | Son de la clínica: todos los ven | Son de cada dentista |
| Plata (cobros, facturación) | Cada uno ve lo suyo; el dueño ve todo | Cada uno ve lo suyo; nadie ve lo de otro |
| Estadísticas | El dueño ve todo | Cada uno ve las suyas |

**Por qué:** en una clínica familiar trabajan todos para la clínica y se
cubren entre ellos. Si Dentista A no puede atender y Dentista C la cubre, C
necesita ver la agenda **y la historia clínica** de ese paciente. En una
clínica donde cada dentista alquila el lugar y trabaja para sí mismo, no hace
falta que vean lo del otro. La plata, en los dos modelos, la ve cada uno la
suya y solo el dueño ve todo: ver cuánto factura el otro queda incómodo
incluso en una familia.

Coincide con lo decidido el 2026-08-10 para la clínica actual (todos ven los
calendarios de todos, `compartir-calendarios-con-dentistas.md`): es una
clínica compartida.

### 5.5 Calendario propio con arrastrar y crear (FullCalendar)

El panel dibuja el calendario **leyendo de la base**, con una librería que ya
resuelve la parte visual: FullCalendar. No hay que copiar Google Calendar a
mano: la librería ya trae arrastrar para crear, arrastrar para mover, estirar
para cambiar la duración y una columna por dentista. Se siente como Google
Calendar, que es lo que buscamos: interactivo y sin fricción.

**Lo importante: un arrastre nunca escribe directo en la base.** Si el
dentista arrastra el turno de Juan del martes al jueves:
- hay que verificar que el jueves haya silla libre y que el dentista atienda
  ese día;
- hay que avisarle a Juan, y quizás pedirle que confirme (eso ya existe en la
  renegociación);
- hay que actualizar la copia en Google Calendar.

Todas esas reglas **ya existen** en los sub-workflows de n8n que usa el bot:
la parte difícil está hecha. Cada arrastre llama al mismo sub-workflow. Si lo
acepta, el turno queda en el lugar nuevo; si lo rechaza (por ejemplo, porque la
silla está ocupada), el turno vuelve a su lugar con el motivo. Así el bot y el
panel nunca se contradicen. Como todo escritor de `turnos`, el panel completa
`turnos.modificado_por = 'panel'`.

**El cambio de dentista también se resuelve así.** Cuando Dentista A pregunta
"¿alguien me cubre este paciente?" y Dentista C puede, pasar el turno es
arrastrarlo de la columna de A a la de C. Pasa por las mismas comprobaciones
(que C atienda ese día, que la silla esté libre) y se le puede avisar al
paciente: "te atiende Dentista C".

Va en dos escalones, sin tirar nada:
1. Calendario solo para ver + el asistente en la ventanita para hacer cambios.
   Ya da cero fricción.
2. Arrastrar y crear, llamando a los mismos sub-workflows.

### 5.6 El asistente en una ventanita

Es el mismo agente del dentista que ya existe, con otra puerta de entrada
(Chatwoot tiene un chat para insertar en una web). Se le escribe o se le manda
un audio.

Queda aunque exista el arrastre, porque da libertad: hay quien prefiere
arrastrar y quien prefiere decir "moveme el turno de Juan al jueves" sin entrar
al calendario. Además es el lugar natural para consultar stock e historial
clínico desde el panel.

## 6. Asistente de cobros

Idea que surgió en la reunión del socio con una clínica.

**El problema.** El paciente vino por una caries y, en la consulta, el
dentista encuentra dos o tres más y hace trabajos que no son tratamientos
completos (un retoque, un relleno parcial). Le cuesta saber cuánto cobrar.
Existe un programa del colegio o escuela de odontólogos que da los precios
oficiales de cada trabajo, pero en la práctica se cobra bastante menos (se
recorta, por ejemplo, el pago por tiempo de trabajo), así que nunca refleja lo
que de verdad se cobra.

**Cómo se ve:**
1. El dentista cuenta qué hizo, por WhatsApp o en la ventanita, con texto o
   audio: "le arreglé dos caries y le retoqué un poco el otro diente".
2. El asistente parte del arancel oficial (a investigar: probablemente el
   nomenclador o arancel mínimo que publica el colegio de odontólogos, y si se
   puede cargar).
3. Lo ajusta a cómo cobra de verdad esa clínica: "cobramos un 30% menos que la
   tabla", "un retoque parcial vale la mitad de un tratamiento completo", y lo
   que cubre la obra social del paciente.
4. **Sugiere un monto desglosado y con el porqué**, no solo un total. Ejemplo:
   "son $10.000: caries 1 $4.000 (tratamiento completo) + retoque $6.000…; la
   obra social cubre $7.000, el paciente paga $3.000".
5. El dentista lo confirma o lo cambia, las veces que quiera. **La última
   palabra es siempre suya**: si quiere cobrar $5.000 más, cobra $5.000 más.
6. Al confirmar, se cobra como cobre esa clínica: link de Mercado Pago, datos
   para transferir o efectivo.

**Ideas que salieron:**
- **Un solo relato sirve para dos cosas.** Lo que el dentista cuenta para
  cobrar es lo mismo que va al historial clínico. Habla una vez y quedan las
  dos cosas cargadas.
- **Aprende los precios reales de cada clínica.** Si el asistente sugiere
  $10.000 y el dentista siempre lo baja a $8.000, después de varias veces
  empieza a sugerir $8.000. Ataca de raíz el problema de que la tabla oficial
  no refleja lo que se cobra.

**Obras sociales: un catálogo nuestro.** En Argentina hay muchas obras
sociales, cada una con su cobertura (como distintos bancos con distintas
tasas). Las investigamos una vez, las tenemos en una base, y en el cuestionario
la clínica solo marca con cuáles trabaja. El sistema ya sabe qué cubre cada
una. Dos cuidados, a investigar:
- Probablemente no todo sea público. Lo que una obra social tiene que cubrir sí
  suele serlo (existe un mínimo obligatorio), pero cuánto le paga al dentista
  por cada trabajo muchas veces sale de un convenio con el colegio de
  odontólogos o con la clínica. La lista y la cobertura la cargamos nosotros;
  los montos quizás los tenga que confirmar la clínica.
- Con la inflación, los montos cambian seguido. Mantener el catálogo al día es
  trabajo nuestro permanente, no de una sola vez.

Relacionado: `precio-tratamientos.md` (hoy `tratamientos` no tiene precio) y
`historial-clinico-dashboard-y-asesor.md`.

## 7. Decisiones abiertas

- **Módulos: ¿todo incluido en el abono fijo o base + extras pagos?** Dueño
  todavía no lo sabe. El diseño deja las dos puertas abiertas con la lista de
  módulos activos por clínica. Cambia el tutorial: "completá tu stock" o
  "activá stock".
- **Deudas: ¿el sistema lleva la cuenta de quién pagó y quién debe?** Por
  ejemplo, "Juan pagó la mitad, debe $5.000". Dueño todavía no lo sabe.
- **Montos de las obras sociales:** ¿públicos o de convenio? A investigar.
- **Panel independiente de n8n vs arrastre de la agenda.** La regla dice que el
  panel no depende de n8n, pero el arrastre usa los sub-workflows de n8n para
  validar. Recomendación: las reglas de turnos se quedan en n8n y el panel las
  llama; si algún día se quiere independencia total, se pasan a funciones de
  Supabase. Decisión técnica, al retomar.
- **Dónde viven los catálogos compartidos** (obras sociales, aranceles
  oficiales). Cada clínica tiene su propio Supabase, así que es el primer dato
  compartido entre clínicas: hace falta un lugar central nuestro desde donde se
  copia a cada una.
- **Sincronización opcional con el calendario personal del dentista**, para
  quien no quiera dejar el suyo.
- **WordPress (anotado 2026-10-05).** Un compañero de Dueño armó su página web
  con WordPress + Claude y lo recomienda. Pendiente: **agregar un conector de
  WordPress** para que Claude pueda trabajar sobre el sitio. Dónde encaja, a
  confirmar al retomar: sirve bien para la web pública (presentación, políticas
  de privacidad, el cuestionario y el link para agendar la llamada, eslabones 1
  y 2). Para el panel (login, agenda con arrastre, permisos por clínica)
  probablemente no alcance y haga falta una aplicación propia sobre Supabase.

## 8. Qué respetar desde ya (antes del pase a producción del 15/10)

- **Ningún dato nuevo de la clínica se escribe dentro de un nodo o un prompt.**
  Va a la base o queda como marcador. Cada dato escrito a mano hoy es trabajo
  extra mañana (eslabón 4).
- **Historial de turnos** (`today's plan/historial-de-turnos.md`, 2026-09-21):
  la base ya registra cada cambio de un turno y quién lo hizo. Es la materia
  prima de las estadísticas; se hizo antes que el panel porque lo que no se
  registra hoy no se puede reconstruir después. Todo escritor de `turnos`
  completa `modificado_por`.

## 9. Cuándo retomarlo

Después del pase a producción del 15/10. Dueño quiere arrancar pronto, para
salir con el sistema lo antes posible y tener clientes desde el comienzo. Al
retomar, lo primero es definir los escalones (por capa de dependencia, sección
3) para que funcione cada eslabón. El primero probablemente sea el inventario
de dónde está escrito cada dato de la clínica (eslabón 4).

Señal que sigue valiendo (`inventario-completo-y-dashboard.md`): si los
dentistas abren la planilla espejo de stock, ya se sabe que usan una vista
aparte de WhatsApp y qué miran en ella.

## 10. Archivos relacionados

- `inventario-completo-y-dashboard.md`, punto 2: el dashboard de stock. Ya
  anticipaba que, si mostraba agenda y pacientes, "pasa a ser el frente de
  producto del SaaS". Este archivo es ese frente de producto.
- `historial-clinico-dashboard-y-asesor.md`: dashboard de historias clínicas
  y la regla de que el panel y n8n son clientes independientes.
- `precio-tratamientos.md`: falta el precio en `tratamientos` (base del
  asistente de cobros).
- `horario-de-atencion-configurable.md`: el horario escrito a mano en
  "Calcular slots libres" (ejemplo del eslabón 4).
- `compartir-calendarios-con-dentistas.md`: todos ven los calendarios de
  todos en la clínica actual.
- `google-oauth-produccion.md`: autenticación por clínica.
- `today's plan/pase-a-produccion.md` y `today's plan/manual-instalacion.md`:
  una instalación por clínica y el alta paso a paso (eslabón 6).
- `config/datos-clinica.example.md` y `scripts/armar-prompt.py`: la ficha y
  las plantillas de hoy (eslabones 3 y 5).

Herramientas que quedaron en espera hasta el panel web (reevaluar al
arrancar, porque ahí hay código nuestro y sesiones más largas):
- `ramas-y-worktrees-de-git.md`: ramas, worktrees y pull requests.
- `billion-context-compresion-de-contexto.md`: comprimir el contexto de
  Claude Code, con tres condiciones para reabrirlo.
- `skills.md`, "Strix: por qué en espera": pentesting del panel contra DEV.
