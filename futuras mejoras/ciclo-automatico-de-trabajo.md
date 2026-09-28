# Ciclo de trabajo automático: de armar a mano a que lo arme Codex

> **Ámbito: forma de trabajo del proyecto — no es una feature de n8n.**
> Este archivo es solo referencia. No forma parte del plan activo. Recoge la
> idea que Dueño planteó el 2026-09-25 para evaluarla con calma antes de
> decidir. **Nada de esto está aplicado**: el MCP de n8n sigue en solo
> lectura y el modo profesor sigue siendo la regla hasta que Dueño diga lo
> contrario.
>
> El detalle de investigación (fuentes, versiones, qué se consultó) está en
> `ciclo-automatico-de-trabajo-proceso.md`, al lado de este archivo. No hace
> falta leerlo para decidir.

## Decisión de Dueño (2026-09-28)

**Se sigue en modo manual hasta que exista el entorno DEV**
(`estrategia-entornos-dev-prod.md`). Recién ahí se hace E1 a E3, con el
piloto sobre DEV y nunca escribiendo en PROD.

**Por qué**: a 17 días del pase a producción (~15/10), armar el ciclo cae en
la semana más cargada, el beneficio todavía es una estimación, y Codex
escribiría sobre la única instancia, que va a atender pacientes reales. Lo
evaluó el consejo (3 de 3 a favor de esperar); el veredicto completo está en
`today's plan/skills-del-proyecto.md`, `### Prueba real del consejo (2026-09-28)`.

**Ideas del consejo para cuando se retome:**
- Medir desde ahora tiempo y cuota por nodo armado a mano, para comparar
  contra el piloto con números y no con estimaciones.
- Evaluar un camino intermedio: Codex arma el cambio y Dueño lo revisa y lo
  aplica a mano (sin permiso de escritura).
- Si DEV se sigue postergando después del 15/10, replantear dónde se hace el
  piloto.

## La idea en una frase

Hoy Claude planifica y explica, y Dueño arma cada nodo a mano en n8n, prueba
por WhatsApp y le pasa los errores a Claude. La propuesta es que **Claude
organice todo, Codex arme los cambios en n8n y Dueño solo haga las pruebas por
WhatsApp**. Claude lee las ejecuciones y corrige sin que Dueño tenga que
copiar errores.

El trabajo pasa a ser un círculo de seis etapas que se repite hasta que todo
funciona:

```
      ┌────────────────────────────────────────────────────────┐
      ▼                                                        │
 1. Planificación → 2. Construcción → 3. Validación → 4. Pruebas → 5. Monitoreo
   (Claude Opus)       (Codex)        (Codex + un        (Claude +      (Sonnet)
                                       revisor aparte)     Dueño)          │
                                                                           ▼
                                                            6. Corrección (Claude Opus)
                                                               ↳ es un plan chico,
                                                                 así que vuelve a 1
```

Cuando una vuelta termina sin errores, se sale del círculo. Después se
documenta y se archiva el plan (pasos 6 y 7 de AGENTS.md).

## Por qué conviene (y cuánto)

- **Tu tiempo.** La mayor ganancia es que no tenés que armar nodos ni copiar
  errores. Tu parte queda en aprobar el plan, mandar los mensajes de prueba
  por WhatsApp y aprobar el cierre.
- **La cuota de Claude.** Codex gasta la cuota de tu plan de ChatGPT, no la
  de Claude. Claude se queda con lo que hace mejor (pensar el plan y
  diagnosticar), y el trabajo pesado de leer ejecuciones largas se lo pasa a
  un Claude más barato (Sonnet). Ejemplo en números para dimensionarlo: si
  hoy un cambio mediano te lleva ~25% de la sesión entre explicaciones y
  vueltas de errores, la expectativa es bajar a algo como 10-15%. **Es una
  estimación, no un dato**: se mide en el piloto (escalón E3).
- **Trabajo mientras no estás.** Con un plan ya aprobado, Claude y Codex
  pueden construir y dejar las pruebas listas. Vos solo aparecés para las
  pruebas por WhatsApp.

## Qué cambia y qué no

**Cambia:**
- Quién arma los nodos en n8n: **Codex**, no Dueño.
- Quién revisa las ejecuciones después de una prueba: **Claude**, sin que
  Dueño pegue nada.
- El plan suma dos secciones: el **encargo para el constructor** y la
  **lista de pruebas** (ver etapa 1).

**No cambia nada más de AGENTS.md:**
- Pasos 2 a 4 del flujo de feature nueva: investigar, definir nodos y
  escribir el plan en `today's plan/` con su `-proceso.md`.
- La regla de cuándo decidir sola y cuándo preguntarle a Dueño.
- Paso 6 (documentar en `nodos/`, `index/` y node-list) y paso 7 (archivar).
- El flujo de debugging con ejecuciones.
- Los marcadores de datos, el hook de pre-commit, el chequeo de MCPs al
  empezar y el handoff como índice.

**El modo manual no desaparece.** Cada plan dice arriba de todo
`Construye: Codex` o `Construye: Dueño`. Recomendación: dejar en manual los
cambios de prompt del Cerebro y cualquier cosa delicada donde quieras ver
cada nodo con tus ojos. Si algún día elegís todo manual, el resto del ciclo
(pruebas, monitoreo, corrección) sigue sirviendo igual.

## Las seis etapas

Cada etapa dice quién trabaja, cómo, con qué herramientas, qué entrega y
cuándo pasa a la siguiente.

### 1. Planificación

- **Quién:** Claude Opus, en la sesión principal con vos.
- **Cómo:** igual que hoy (pasos 2 a 4 de AGENTS.md): investigar buenas
  prácticas, mirar el workflow real en modo lectura, decidir y escribir el
  plan. Se suman dos secciones al plan:
  - **Encargo para el constructor.** La lista exacta de cambios, workflow
    por workflow: qué nodo se agrega o modifica, tipo, cada parámetro con su
    valor explícito (nunca "el que viene por defecto") y cada conexión
    escrita una por una ("de `Nodo A`, salida 0, a `Nodo B`"). Es lo que
    Codex ejecuta sin tener que pensar el diseño.
  - **Pruebas.** Los casos a probar, cada uno con el mensaje a mandar y el
    resultado esperado (qué responde el bot y qué tiene que quedar en la
    base). Salen de `resultados esperados/Comportamiento esperado del bot.md`
    y siempre incluyen algún caso de "lo que no se tiene que romper".
- **Revisión cruzada (solo features grandes):** antes de que lo apruebes,
  Codex lee el plan en modo solo-lectura y busca huecos: supuestos flojos o
  casos que no se probarían. Claude decide qué objeciones valen. Sirve
  porque dos modelos distintos se equivocan en cosas distintas.
- **Herramientas:** skills de n8n (`n8n-workflow-patterns`,
  `n8n-node-configuration`, `n8n-mcp-tools-expert`), MCP de n8n en lectura,
  Context7, y el plugin de Codex para la revisión cruzada.
- **Entrega:** el plan aprobado por Dueño.
- **Pasa a la siguiente cuando:** Dueño aprueba.

### 2. Construcción

- **Quién:** Codex, lanzado por Claude con el plugin oficial de Codex que ya
  está instalado (`codex@openai-codex`).
- **Cómo:**
  1. Antes de escribir, Claude vuelve a listar los workflows y compara la
     fecha de última modificación. Si alguno del plan cambió desde que se
     planificó, frena: puede que lo estés tocando vos.
  2. Codex recibe **un encargo por workflow**, con instrucciones cortas y
     estructuradas: qué hacer, qué no tocar, cómo saber que terminó.
  3. Codex aplica **solo cambios parciales**: modifica los nodos del encargo
     y no reescribe el workflow entero. Antes de cada cambio queda una copia
     del estado anterior para poder volver atrás.
  4. Los valores reales (teléfonos, host, IDs de calendario) Codex los lee
     de `config/datos-clinica.local.md`, que no está en git. El encargo
     escrito en el repo lleva siempre marcadores.
- **Si Codex no está disponible** (sin cuota o caído): lo construye un
  subagente Claude Sonnet con el mismo encargo.
- **Herramientas:** Codex con su propio MCP de n8n configurado, con permiso
  de escritura acotado (ver "Barandas").
- **Entrega:** el workflow modificado en n8n y un resumen de qué hizo.
- **Pasa a la siguiente cuando:** Codex termina el encargo.

### 3. Validación

Principio: **quien construye no se califica a sí mismo.**

- **Primera pasada: Codex**, al final de su propia corrida. Corre la
  validación técnica de n8n sobre el workflow (errores de configuración,
  conexiones rotas, expresiones mal escritas) y compara lo que hizo contra
  el encargo.
- **Segunda pasada: un revisor aparte**, un subagente Claude Sonnet de solo
  lectura que no participó en la construcción. Lee el workflow real y lo
  compara contra el encargo **nodo por nodo y conexión por conexión**, no
  "por total" (en una auditoría ya pasó que el total dio bien con una
  conexión equivocada). Además revisa los casos típicos del proyecto:
  consultas que pueden devolver 0 filas, nodos de aviso que tienen que
  seguir aunque fallen y fechas vacías.
- **Entrega:** "coincide" o una lista de diferencias.
- **Pasa a la siguiente cuando:** no hay diferencias. Si las hay, vuelve a
  Codex con la lista (máximo 2 veces). Si a la segunda sigue mal, Claude lo
  revisa en persona antes de seguir.

### 4. Pruebas

Tres niveles, de lo más chico a lo más grande:

- **a) Piezas sueltas (Claude, solo).** Las herramientas del bot (Agendar
  turno, Cancelar turno, Consultar disponibilidad, etc.) se pueden disparar
  directo desde el MCP de n8n, sin pasar por WhatsApp, con datos de prueba.
  Así se comprueba cada pieza antes de probar la conversación entera. Ejemplo:
  "agendar para el paciente de prueba el martes a las 10" y verificar que
  quedó el turno en la base y en el calendario. Requiere habilitar una
  opción por workflow en n8n (ver escalón E1).
- **b) Conversación completa (Dueño, por WhatsApp).** Lo que no se puede
  simular bien: el agente conversando, audios, el lado dentista con su
  número. Claude te da la lista de mensajes a mandar, en orden, y vos solo
  los mandás. A evaluar en el piloto: que Claude dispare también algunas
  conversaciones simulando un mensaje entrante con **tu** contacto de
  prueba. Tiene un riesgo: si se usa otro número, el bot le escribe de
  verdad a esa persona.
- **c) Regresión (el set fijo).** Una lista estable de casos que se corre
  después de cualquier cambio, para ver que nada viejo se rompió. Vive en
  `tests/`, que hoy está vacía. Más adelante se puede apoyar en las
  "evaluaciones" que trae n8n, que corren una lista de mensajes contra el
  agente y guardan las respuestas para compararlas. La versión simple es
  gratis en tu plan.
- **Entrega:** las pruebas corridas, con la hora de inicio anotada (el
  monitoreo mira desde ahí).

### 5. Monitoreo

- **Quién:** un subagente Claude Sonnet trabajando en segundo plano. Las
  ejecuciones de n8n son muy largas, así que leerlas en la sesión principal
  gastaría mucha cuota de Opus. El Sonnet las lee y devuelve solo el
  resumen.
- **Cómo:** mira las ejecuciones de los workflows del plan desde la hora de
  inicio de las pruebas:
  - Las que fallaron las abre en el modo "error", que muestra solo el nodo
    que falló y lo que recibió.
  - Las exitosas las abre en modo "filtrado" (solo los nodos clave).
  - Compara con la base en modo lectura: ¿quedó el turno como debía?
  - Tiene en cuenta los avisos de Telegram del workflow `Notificación de
    error`, que ya existe.
  - Si vos estás probando en vivo, puede revisar cada pocos minutos
    mientras mandás mensajes.
- **Entrega:** un parte corto, una línea por caso de prueba:
  `✅ caso 3 — ejecución 7012` o
  `❌ caso 4 — ejecución 7015, nodo "Buscar turno", devolvió 0 filas y el agente dijo "error del sistema"`.

### 6. Corrección

- **Quién:** Claude Opus.
- **Cómo:** con el parte en la mano sigue el flujo de debugging de
  AGENTS.md: mira la ejecución real antes de teorizar, confirma contra el
  workflow real y encuentra la causa. Escribe la corrección como un
  **plan chico** dentro del mismo plan (sección "Ronda 2", "Ronda 3"…),
  con su propio encargo y las pruebas a repetir. Eso reinicia el círculo:
  Codex construye → validación → pruebas → monitoreo.
- **Tope:** 3 rondas por la misma falla. Si a la tercera sigue fallando, se
  frena y Claude te lo presenta con el diagnóstico, porque probablemente es
  un problema de diseño y no de construcción.
- **Cuándo se sale del círculo:** todas las pruebas del plan en ✅,
  incluidas las de "lo que no se tiene que romper". Ahí sigue el paso 6 de
  AGENTS.md (documentación, que puede hacer un subagente Sonnet como en la
  operación de documentar flujos) y el paso 7 (archivar el plan).

## Qué hace Dueño en todo esto

1. Aprueba el plan (etapa 1), igual que hoy.
2. Manda los mensajes de prueba por WhatsApp de la lista que le da Claude
   (etapa 4b).
3. Decide cuando hay un trade-off de gustos o prioridades (igual que hoy).
4. Aprueba el cierre.
5. Avisa si está tocando algún workflow a mano, para que Claude y Codex no
   lo toquen al mismo tiempo.

## Barandas de seguridad

- **Permisos mínimos.** Del MCP de n8n se habilitan solo tres cosas:
  modificar partes de un workflow, crear un workflow nuevo y disparar
  pruebas. Además, para Claude, "volver a la versión anterior". Todo lo
  demás sigue bloqueado: borrar workflows, reemplazar un workflow entero de
  una, el "autoarreglo" (aplica cambios sin mostrarlos antes), tocar
  credenciales y borrar ejecuciones.
- **Solo lo que dice el plan.** Codex toca únicamente los workflows listados
  en el encargo aprobado.
- **Un workflow, un solo escritor.** Si vos y Codex guardan el mismo
  workflow a la vez, el último que guarda borra lo del otro. Por eso Claude
  compara la fecha de modificación antes de escribir, y vos avisás qué
  estás tocando.
- **Siempre hay vuelta atrás.** Antes de cada cambio queda una copia del
  estado anterior, y n8n guarda su propio historial.
- **Hoy, sobre la única instancia; mañana, solo sobre DEV.** Mientras todos
  los turnos sean de prueba, trabajar sobre la única instancia es aceptable.
  **El día que entre una clínica real, la escritura va solo a la instancia
  DEV** (`estrategia-entornos-dev-prod.md`) y se promueve a mano. El propio
  autor del MCP de n8n advierte que nunca hay que editar producción con IA
  sin copia y sin probar antes.
- **Interruptor de apagado.** Volver a bloquear las herramientas de
  escritura en `.mcp.json` (y en la config de Codex) deja todo como hoy en
  un minuto.
- **La base sigue en solo lectura.** Supabase no se toca desde este ciclo.
  Limpiar datos de prueba sigue siendo algo que se decide aparte.
- **Codex lee AGENTS.md.** Codex usa AGENTS.md como sus instrucciones, igual
  que Claude. Hoy AGENTS.md dice "no se edita el workflow directamente", así
  que hace falta una sección para el constructor que diga cuándo sí (escalón
  E2).
- **A comprobar en el piloto:**
  - si un cambio hecho por API sobre un workflow activo queda publicado
    solo o necesita un paso extra en n8n 2.x;
  - si Codex, corriendo en segundo plano, se frena a pedir permiso para
    usar el MCP.

## Quién gasta qué (tokens)

| Quién | Qué hace | De qué cuota sale |
|---|---|---|
| Claude Opus | Planificar, diagnosticar, decidir | Claude (lo caro, pero poco) |
| Codex | Construir, primera validación, revisión cruzada de planes grandes | ChatGPT |
| Claude Sonnet (subagentes) | Revisor aparte, monitoreo, documentación, reserva si Codex no está | Claude (más barato que Opus) |

Hábitos que ahorran:
- Leer los workflows en modo "estructura" y no enteros.
- Abrir las ejecuciones en modo "error" o "filtrado", nunca completas.
- Un encargo por workflow en cada corrida de Codex.
- En las correcciones, mandarle a Codex **solo lo que cambia** (retoma su
  sesión anterior) en vez de repetir todo.
- Medir en el piloto el % de sesión usado contra un cambio parecido hecho
  en modo manual.

## Skills, plugins y conexiones

**Ya instalado, alcanza para arrancar:**
- MCP de n8n y los 7 skills de n8n.
- Plugin oficial de Codex. Trae el "rescate" (le pasa una tarea a Codex),
  la revisión común, la revisión "adversaria" (cuestiona el enfoque, no
  solo errores), una guía para escribirle buenos encargos a Codex y un
  control opcional que revisa cada cambio antes de dar algo por terminado.
- Context7 (documentación actualizada), prompt-improver y el creador de
  skills.

**Hay que configurar (sin instalar nada de terceros):**
- El MCP de n8n dentro de Codex: un bloque en la config de Codex, con los
  mismos bloqueos que el de Claude.
- Los skills de n8n para Codex: el mismo autor explica cómo.
- Un token de acceso de n8n para disparar pruebas de piezas sueltas, y
  marcar en n8n qué workflows se pueden disparar así.
- Actualizar el MCP de n8n de la versión 2.65.1 a la 2.89.0 (revisar antes
  qué cambió).
- Confirmar la versión de n8n de la instancia, porque algunas funciones de
  prueba y evaluación piden una versión mínima.

**Encontrados en internet, NO instalar sin revisar el código primero:**
- **claudex-loop**: una skill que hace justo este ida y vuelta entre Claude
  y Codex (uno construye, el otro inspecciona). Buena idea, pero aparece en
  GitHub copiada muchas veces por cuentas sin historial y con la misma
  descripción, que es una señal típica de copias con código malicioso. Si
  se usa, solo el original (`chaseai-yt/claudex-loop`) y después de leerlo.
  Sirve más como inspiración que para instalar.
- **claude-review-loop**: automatiza la revisión de Codex al final de cada
  tarea, pero viene configurado para correr Codex sin ningún control de
  permisos. **Descartado** tal como viene.
- **context-mode**: ya está descargado en tu máquina, sin activar. Ahorra
  tokens procesando datos grandes fuera de la conversación, pero obliga a
  un estilo de respuesta telegráfico que choca con cómo trabajamos (vos
  pedís el porqué de las cosas). No por ahora.

**Recomendación: una skill propia, `ciclo-n8n`.** En lugar de instalar una
de terceros, se arma una con el creador de skills que ya está instalado.
Adentro van:
- este ciclo;
- la plantilla del encargo para Codex;
- la plantilla del parte de monitoreo;
- los topes (2 intentos de validación, 3 rondas de corrección).

Es más segura (el código lo escribimos nosotros) y respeta AGENTS.md desde
el arranque. La idea de "quien construye no califica" se toma de
claudex-loop.

## Escalones de adopción

Si Dueño decide adoptarlo, se hace en escalones que se encadenan sin pausa,
con un control corto entre uno y otro:

- **E0 — Decisión de Dueño.** Aprobar o no el ciclo y contestar las
  preguntas de la sección siguiente.
- **E1 — Conexiones.**
  - Actualizar el MCP de n8n.
  - Habilitar la escritura acotada en `.mcp.json`.
  - Configurar el MCP de n8n y los skills en Codex.
  - Generar el token de n8n y marcar qué workflows se pueden disparar.
  - Confirmar la versión de n8n.
  - Control: una lectura y una prueba de pieza suelta funcionan desde
    Claude y desde Codex.
- **E2 — Reglas.**
  - Sección nueva en AGENTS.md, "Ciclo automático", con este ciclo y la
    parte para el constructor.
  - Actualizar en REFERENCES.md el nivel de acceso del MCP.
  - Actualizar las memorias del modo profesor (pasa a ser "opción por
    plan").
  - Sumar a la plantilla de planes las secciones "Encargo para el
    constructor" y "Pruebas".
- **E3 — Piloto.** Un pendiente real y chico hecho de punta a punta con el
  ciclo. Candidato: el hallazgo urgente de
  `today's plan/hallazgos-documentacion.md`, tema 1 (cancelar o reagendar
  un turno que no existe contesta "error del sistema"). Es acotado, está
  bien diagnosticado y se prueba fácil. Se mide la cuota usada y se anota
  qué falló del ciclo.
- **E4 — Skill `ciclo-n8n`.** Escribirla con lo aprendido en el piloto.
- **E5 (opcional) — Regresión.** Armar el set fijo de casos en `tests/` y,
  si conviene, las evaluaciones de n8n.

## Decisiones que quedan para Dueño

Son preferencias, no hay una respuesta técnica correcta. En cada una va la
opción que recomiendo y por qué:

1. **¿Qué queda siempre en manual?**
   - Opción A: nada fijo, se decide plan por plan.
   - Opción B: los prompts del Cerebro y del Asesor siempre en manual.
   - **Recomiendo B**: los prompts son donde un cambio chico cambia mucho
     el comportamiento, y ahí te conviene leer cada línea igual.
2. **¿Pruebas de conversación simuladas o solo por WhatsApp?**
   - Opción A: solo vos por WhatsApp (más seguro, más de tu tiempo).
   - Opción B: Claude simula algunas conversaciones con tu contacto de
     prueba, y vos probás solo lo que no se puede simular (audios, lado
     dentista).
   - **Recomiendo decidirlo después del piloto**: primero hay que ver si
     simular pasa bien por Chatwoot sin efectos raros.
3. **¿Control de Codex al final de cada tarea?**
   - Opción A: sin control automático; la validación de la etapa 3
     alcanza.
   - Opción B: activar el control que revisa cada cambio antes de dar algo
     por terminado (más seguro, gasta más cuota de ChatGPT).
   - **Recomiendo A** para empezar: la etapa 3 ya tiene un revisor aparte,
     y el control extra duplica ese trabajo.
