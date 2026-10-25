# Operación: documentar todos los flujos de n8n

> **Para quién es este archivo**: para Sonnet, que escribe la documentación,
> lote por lote. Lo planificó Opus (jefe de obra) el 2026-09-24 con Dueño.
> Acá está todo decidido: **no hay que decidir nada de diseño**. Si algo no está
> cubierto por estas instrucciones, se para y se le pregunta a Dueño.
>
> **Frase de arranque de cada sesión** (Dueño la pega):
> "Leé `today's plan/documentacion-flujos.md` y hacé el próximo lote pendiente
> según `project status/node-list-sistema.md`. Un solo lote, y al terminar
> parás."
>
> Ejecuta la Parte 1 y la Parte 3 de `registro-y-archivo.md` y la Fase 4 de
> `plan-omega.md`. La Parte 2 de `registro-y-archivo.md` (archivar planes) **no**
> es parte de esta operación.

## Para Dueño: cómo correrlo

- **¿Todo en una sola corrida?** No. Son unos 300 nodos, así que Sonnet
  llenaría el contexto, Claude Code lo resumiría y en ese resumen se pierden los
  valores exactos (IDs, queries, expresiones). A partir de ahí inventa, y no se
  nota. Además, si entiende mal el formato en el L1, repetiría el error en los
  26 workflows. Por eso va **una conversación nueva por lote**, siempre con la
  misma frase de arranque.
- **Los lotes van uno después del otro, nunca en paralelo.** Todos escriben en
  el mismo registro (`node-list-sistema.md`) y hacen commit, así que dos al
  mismo tiempo se pisan.
- **Antes del L0**: hacer commit de este archivo y de su `-proceso.md`.
- **Correrlo de fondo (por ejemplo, durante una clase)**:
  - **Permisos**: Sonnet va a pedir permiso para escribir archivos, para
    `git mv` y `git commit`, y para las lecturas del MCP de n8n. Si nadie los
    acepta, la sesión queda frenada esperando. Antes de irte, arrancá el lote,
    aceptá los primeros pedidos con "no volver a preguntar" (o usá el modo auto
    si lo tenés configurado) y recién ahí dejalo solo.
  - **Cuánto tarda**: un lote tarda más o menos entre 20 y 45 minutos. En una
    mañana entran unos 4 o 5 lotes.
  - **Orden sugerido para una mañana**: L0 → L1 → auditoría de Opus (5 a
    10 minutos; se puede hacer en el recreo) → L2 → L3 → L4. Si no llegás a
    auditar el L1, podés seguir igual. El riesgo es que, si el L1 tenía un
    error de formato, haya que corregir también los lotes que vinieron después.
- **Cuando termina un lote**: Sonnet dice qué quedó hecho y si toca
  auditoría. Para seguir, se abre una conversación nueva y se pega la misma
  frase.
- **Si un lote quedó a medias** (🟡 en el node-list, lo más probable en el L2
  del Cerebro): no pasa nada. Se pega la misma frase y sigue desde donde quedó.

## Contexto

La documentación de n8n quedó atrás. Al 2026-09-24:
- Hay 34 workflows activos o en construcción, y notas de solo ~6.
- Varias de esas notas quedaron viejas: Asesor pasó de 12 a 18 nodos, Cancelar
  (dentista) de 9 a 14 y Reagendar (dentista) de 17 a 22.
- La estructura vieja agrupaba por "iniciativa": `nodos-Asesor dentista/` mezcla
  7 workflows distintos. Así, no hay un lugar obvio para "los nodos de Agendar
  turno".

**Objetivo**:
- Cada workflow vivo documentado, en una estructura agrupada por función.
- Un único registro de avance.
- AGENTS.md actualizado, para que de acá en adelante solo haga falta
  mantenimiento.

## Decisiones (con el porqué)

1. **Agrupar por función, no copiando las carpetas de n8n** (Dueño, 24/09). El
   MCP no ve las carpetas de n8n. Agrupar por función se arma solo con lo que
   ya se ve y no depende de un dato manual.
2. **Stock se documenta al final (L10), recién cuando cierren los pasos 42 y 47**
   (Dueño, 24/09). Stock todavía cambia todos los días; documentarlo ahora
   obligaría a escribirlo dos veces.
3. **Grupo extra `4-Compartidas`** para `Consultar disponibilidad` y
   `Derivar a dentista`. Los usan el Cerebro, el Asesor y Renegociación, así que
   ponerlos "del paciente" o "del dentista" confundiría.
4. **Documentación escalonada** (viene de `registro-y-archivo.md`, 1.2):
   - Un workflow **simple** (4 nodos o menos, sin If/Switch/Filter) lleva una
     sola nota, `workflow.md`.
   - Los demás llevan una nota por nodo más su index.
   - Excepción: si un workflow simple **ya tiene** notas por nodo, se queda por
     nodo. Pasarlo a una sola nota sería trabajo sin ganancia.
5. **Un lote por sesión, y cada sesión arranca de cero.** Un workflow grande
   leído por MCP ocupa decenas de miles de tokens. Si se encadenan lotes, se
   compacta el contexto, el resumen pierde los valores exactos y empiezan los
   parámetros inventados. El avance vive en `node-list-sistema.md`, no en la
   memoria de la sesión.
6. **Un commit de git por lote.** Si un lote sale mal, se revierte ese commit
   solo, sin perder nada de lo anterior.
7. **n8n es la única fuente de verdad** para parámetros, IDs, expresiones,
   queries y conexiones. Los planes y las notas viejas solo aportan el
   "por qué" (Rol en el sistema, Notas / gotchas, Historial).

---

## 1. Barandas (leer antes de cada lote)

1. **El MCP de n8n se usa solo para leer**: `n8n_list_workflows`,
   `n8n_get_workflow`, `validate_workflow`. Nunca se crea, actualiza, activa ni
   ejecuta nada.
2. **Dónde se puede escribir**: solo en `nodos/<grupo>/…`, en `index/…` y en
   `project status/node-list-sistema.md`. Hay dos excepciones:
   - en el L0, además, la plantilla nueva de la sección 6;
   - en el L9, AGENTS.md, `registro-y-archivo.md`, `plan-omega.md` y el handoff,
     **solo con los textos que da este archivo**.
3. **Qué no se toca nunca**: `flows/`, `prompt de agentes/`, `Archivo/`,
   `resultados esperados/`, los otros planes de `today's plan/`,
   `REFERENCES.md`, `CONTEXT.md`. Todos se pueden **leer**, pero no editar.
4. **Mover o borrar archivos**: siempre con `git mv` y `git rm`, nunca con `mv`
   ni `rm` sueltos, para que el historial siga la nota.
5. **Datos que no aparecen**: si un dato no está en n8n ni en las fuentes del
   lote, **no se inventa**. En el campo se escribe `⚠️ a confirmar con Dueño`, y
   se agrega una fila en la sección "A confirmar con Dueño" del node-list.
6. **Secretos**: los tokens de header (Chatwoot `api_access_token`, bot de
   Telegram), las API keys, las contraseñas y los números de teléfono o chat IDs
   reales se escriben como `<redactado>`. Los IDs de credencial de n8n (ej.
   `BxgCJtUlvqAcshZQ`) **sí** se copian: no son secretos.
   **Datos de la clínica (regla de Dueño, 2026-09-24)**: ningún dato real de
   personas, de la clínica o de la instalación queda en la documentación. Se
   usan los marcadores de la sección "Datos de la clínica" de AGENTS.md
   (`Dueño`, `Dentista A`-`D`, `Paciente Pn`, `{{NOMBRE_CLINICA}}`,
   `<N8N_HOST>`, `<tel-redactado>`, etc.). Lo que se lee de n8n (sobre todo el
   `pinData` y los `systemMessage`) trae valores reales: se escriben como
   marcador. La comparación de prompts se hace después de reemplazar los
   marcadores (o con `scripts/armar-prompt.py`). Los valores reales están en
   `config/datos-clinica.local.md` (fuera de git) y el hook de pre-commit
   rechaza el commit si alguno se coló.
10. **Formato (sale de la auditoría del L1)**:
   - las expresiones se copian enteras, nunca abreviadas con `...`;
   - al terminar el lote, la numeración queda corrida (`01`…`NN`, sin huecos
     ni sufijos como `19b`), renumerando con `git mv` y actualizando el título
     `# Nodo NN:` y las referencias "nodo NN" dentro de las notas y del index;
     las ramas laterales van a continuación de la rama principal;
   - se citan solo archivos del repo (nunca memorias de Claude como
     `project_*` o `feedback_*`);
   - la fila del lote en la tabla "Lotes" del node-list se completa antes del
     commit (el hash se pone en un segundo commit chico o se deja "ver git log").
7. **Un solo lote por sesión.**
   - Al terminarlo: commit y **parar**. No se arranca el siguiente, aunque sobre
     contexto.
   - Si el node-list tiene algo raro (un 🟡 sin explicación, un lote marcado ✅
     con workflows en ⬜, archivos que no coinciden con la tabla del L0), se para
     y se pregunta.
8. **Corte seguro**: si el contexto se está llenando (por ejemplo, ya hubo una
   compactación), se sigue así:
   - se termina la nota que se está escribiendo y **el bloque del flujo** en el
     que se está;
   - se marca el workflow 🟡 en el node-list con "hecho hasta la nota NN
     (bloque X)";
   - se hace commit con el mensaje `Docs L<n> (parcial): …` y se para.

   La sesión siguiente retoma desde esa nota. Nunca se completa un campo "de
   memoria" después de una compactación: si hace falta, se vuelve a leer el
   workflow.
9. **Si el MCP de n8n no responde**, se para. No se documenta con lo que diga
   un plan.
11. **Chequeo fino (sale de la auditoría del L5, 2026-09-24)**:
   - las conexiones se comparan **una por una** (origen → destino, con índice
     de salida) contra la lista de n8n, no por total. En el L2 el total daba
     35/35 con una conexión equivocada;
   - en cada Postgres o `Execute Workflow` seguido de un If "¿existe?/¿hay
     algo?", se mira `alwaysOutputData`. Si no está, la nota dice "con 0 filas
     el flujo se corta acá y el If no corre" y se anota el gotcha de
     sub-workflow sin respuesta (sección 5) en "A confirmar";
   - "se copia completo" es completo: ni cuerpos de funciones como
     `{ /* … */ }` ni `$fromAI(...)` abreviados (cada `$fromAI` con sus tres
     argumentos literales);
   - un gotcha que compara con otro workflow ("el Cerebro usa otra
     credencial") se verifica en n8n, nunca en `Archivo/`.

---

## Para el orquestador (sesión de Opus que lanza los lotes)

Desde el 2026-09-24 los lotes no los arranca el dueño a mano: una sesión de
Opus hace de orquestador y lanza un subagente Sonnet por lote (herramienta
`Agent`, `model: "sonnet"`, en segundo plano), **uno por vez**. Frase del
dueño para arrancar: *"leé el handoff y seguí con la documentación como
orquestador"*.

**Ciclo por lote**:
1. Lanzar el Sonnet con el encargo de abajo.
2. Al terminar: control liviano sin releer workflows (`git show --name-only`
   del commit: solo `nodos/`, `index/` y el node-list; `git status` sin
   restos; la fila del lote en el node-list). Si la fila quedó "ver git log",
   completar el hash con un commit chico.
3. ✅ → siguiente lote. 🟡 → relanzar el mismo encargo (sigue desde donde
   quedó). ⛔ → resolver la duda técnica y relanzar, o llevarle la pregunta al
   dueño si es de gusto/prioridad.
4. **Después del L9**: auditoría final con un subagente Opus de solo lectura
   (mismo formato que las del L1 y L5: 3-4 notas al azar campo por campo contra
   n8n, conexiones una por una, formato, datos reales, hallazgos para el dueño
   por urgencia). Hallazgos del sistema → `today's plan/hallazgos-documentacion.md`.

**Cosas que ya pasaron y cómo se manejan**:
- **Modo plan**: si el dueño activa el modo plan, los subagentes que están
  corriendo quedan en solo lectura y paran. Se retoma lo que dejaron en disco.
- **Límite de uso de la cuenta**: el Sonnet se corta a mitad de lote. Revisar
  `git status`: si las notas están escritas, lanzar un Sonnet que solo haga el
  chequeo, el node-list y el commit.
- **Reescribir el historial de git** (`filter-repo`): el modo automático lo
  bloquea; lo corre el dueño con `!`.

**Ahorro de tokens en workflows grandes (decidido 2026-09-25, se usa en el L10)**:
los lotes L5b a L7 gastaron entre 270 y 430 mil tokens cada uno y el L8 se
cortó por el límite de uso de la cuenta. El gasto viene de que en cada paso el
subagente recibe de nuevo todo lo que ya leyó, y el JSON completo del workflow
queda cargado durante todo el lote. Para workflows de **más de ~20 nodos**, en
este lote o en cualquiera que venga después, se aplican estas 3 cosas. En los
workflows chicos no, porque ahí costaría más de lo que ahorra:

1. **Estructura primero, detalle por nodo**: `n8n_get_workflow` en modo
   `structure` para la lista de nodos y el chequeo de conexiones; el detalle de
   cada nodo, en modo `filtered`, recién al escribir su nota. Cuando una nota
   depende de otro nodo (una expresión `$('Otro nodo')`, un Postgres sin
   `alwaysOutputData` seguido de un If), se piden los dos nodos juntos. Se
   compara el `updatedAt` al empezar y al cerrar: si cambió, se vuelve a leer lo
   que haga falta.
   *Por qué*: el chequeo sale igual de completo y el contexto se llena menos, lo
   que baja el riesgo de compactación y de datos inventados.
2. **Un subagente por workflow grande**, uno por vez. Los workflows chicos del
   mismo lote van juntos en un solo subagente. El `_grupo.md` lo escribe el
   último subagente, leyendo las notas que ya están escritas.
   *Por qué*: con un subagente por lote, lo que se lee se reenvía en cada paso.
   Con un workflow chico, en cambio, la lectura inicial (AGENTS.md, guía,
   marcadores) pesa más que el trabajo, y juntar dos workflows ayuda a ver los
   problemas que se repiten entre ellos.
3. **Guía por secciones, con una lista fija**: el encargo manda a leer solo
   `## 1. Barandas`, `## 3. Cómo se trabaja cada workflow`, `## 5. Gotchas`,
   `## 6. Plantilla nueva` y la sección del lote. No se lee el resto: L0, los
   lotes ya hechos, la sección 8 ni esta sección del orquestador.
   *Por qué*: las reglas que hacen falta están repartidas en esas secciones. Si
   se recortara a mano en cada lote, se podría perder una regla sin que nadie lo
   note.

En el encargo de abajo, para un workflow grande: "hacé el lote `<lote>`, **solo
el workflow `<nombre>` (`<ID>`)**", más un párrafo con los 3 puntos de arriba.
La auditoría final de Opus sirve para ver si esto bajó la calidad.

**Encargo para cada Sonnet** (completar `<lote>`; no poner nombres reales acá):

```
Trabajás en el repo del proyecto (tu carpeta de trabajo actual; Windows,
Bash es Git Bash, rutas con comillas). Primero leé `AGENTS.md`, en
especial "Datos de la clínica (nunca valores reales en el repo)".

Tarea: Leé `today's plan/documentacion-flujos.md` y hacé el próximo lote
pendiente según `project status/node-list-sistema.md` (debería ser el <lote>).
Un solo lote, y al terminar parás. Barandas clave: 6 (marcadores), 10
(formato) y 11 (chequeo fino).

Marcadores: cuando leas en n8n un valor real (pinData, systemMessage, queries,
mensajes), escribilo con su marcador. La tabla marcador ↔ valor real está en
`config/datos-clinica.local.md` (fuera de git): leela antes de empezar.
Dentistas siempre con la misma letra (`Dentista A`…`D`), pacientes reales
`Paciente Pn`. IDs de workflow/nodo/credencial y nombres literales de
credenciales de n8n se copian tal cual.

Hay un hook de pre-commit que rechaza datos reales: si rechaza, reemplazá por
el marcador y reintentá. NUNCA `--no-verify`. No cambies el autor de git.

Sos un subagente orquestado por Opus y NO podés hablar con el dueño: donde el
plan dice "se para y se pregunta", parás y lo explicás en el informe; los
"⚠️ a confirmar" se anotan en el node-list y se sigue. Si el contexto se llena,
corte seguro (baranda 8) y reportás 🟡. No arranques el lote siguiente. No
hagas push. Nunca `git add -A` ni `git add .`: solo `nodos/`, `index/` y
`project status/node-list-sistema.md` (más las extras del lote). MCP de n8n
solo lectura.

Informe final (solo esto): Lote / Estado (✅/🟡/⛔) / Commit / Chequeo por
workflow / Comparación del prompt (si el lote tiene agente) / Discrepancias y
"A confirmar" (una línea c/u) / ¿Hook rechazó algo? / Dudas.
```

---

## 2. Estructura destino

```
nodos/<grupo>/<workflow>/            ← el nombre exacto del workflow en n8n (con tildes y paréntesis)
    NN-<slug>.md                     ← una nota por nodo, en el orden del flujo
    workflow.md                      ← solo los workflows simples
    _eliminados/                     ← notas de nodos que ya no existen en n8n (se conservan)
index/_sistema.md                    ← mapa de grupos + todas las llamadas entre workflows
index/<grupo>/_grupo.md              ← qué workflows tiene el grupo y cómo se llaman entre sí
index/<grupo>/<workflow>.md          ← solo los workflows por nodo (plantilla readme-index)
project status/node-list-sistema.md  ← el registro de avance (lo primero que se lee)
```

Cómo se nombra cada nota: `NN-<slug>.md`.
- `NN` es el orden del nodo en el flujo, con dos dígitos, empezando por el
  trigger en `01`.
- `<slug>` es el nombre visible del nodo en minúsculas, sin tildes, con
  guiones.
- Si dos nodos del mismo workflow se llaman igual (ej. dos `Edit Fields`), se
  agrega al slug de qué rama es cada uno (ej. `07-edit-fields-turno-no-encontrado.md`).

### Grupos y workflows (foto del 2026-09-24)

`Simple?` es tentativo. Se confirma al leer el workflow: si tiene un
If/Switch/Filter, pasa a "por nodo".

| Grupo | Workflow (nombre exacto) | ID | Nodos | `updatedAt` al 24/09 | ¿Simple? | Lote |
|---|---|---|---|---|---|---|
| `1-Entrada` | Recepción anterior | `v0AU0ExcDt4flZK9` | 32 | 2026-08-17T16:28:05 | no | L1 |
| `2-Paciente` | Cerebro del agente | `5ap95dap1xBGUVTw` | 40 | 2026-09-10T02:21:58 | no | L2 |
| `2-Paciente` | Agendar turno | `mzjO31ZGj9opz0d4` | 17 | 2026-08-23T17:03:30 | no | L3 |
| `2-Paciente` | Reagendar turno | `ffX2QZ5G98mx0J4U` | 18 | 2026-08-16T21:06:56 | no | L3 |
| `2-Paciente` | Cancelar turno | `PG4C3sSwatVgIMjx` | 9 | 2026-08-15T23:20:09 | no | L3 |
| `2-Paciente` | Consultar mis turnos | `SuvpnwCy2yUryDpF` | 2 | 2026-08-07T15:52:41 | sí | L3 |
| `2-Paciente` | Guardar nombre completo | `2aHYnB21hGXWIoKQ` | 2 | 2026-09-06T20:00:54 | sí | L3 |
| `3-Dentista` | Asesor dentista | `ATCmt3cnHKezcwZw` | 18 | 2026-09-23T15:05:14 | no | L5 |
| `3-Dentista` | Bloquear horario | `pysarHA4RAN2DVit` | 11 | 2026-09-11T23:19:35 | no | L5 |
| `3-Dentista` | Consultar agenda propia | `OiYh8KSPIoyxcnIX` | 3 | 2026-09-06T20:12:26 | sí | L5 |
| `3-Dentista` | Consultar bloqueos propios | `939oGHOgnuYil45K` | 3 | 2026-09-07T02:10:30 | sí | L5 |
| `3-Dentista` | Buscar paciente por nombre | `Tg36zktXWXiLjkjT` | 3 | 2026-09-07T02:29:16 | sí | L5 |
| `3-Dentista` | Consultar turnos afectados por bloqueo | `PNAjDFEmBDfemoZP` | 3 | 2026-09-16T15:35:45 | sí | L5 |
| `3-Dentista` | Agendar turno (dentista) | `2LPXRyLlHfLdU4lH` | 23 | 2026-09-16T22:56:46 | no | L6 |
| `3-Dentista` | Cancelar turno (dentista) | `dOYqA4iAM1OVenKT` | 14 | 2026-09-16T22:57:50 | no | L6 |
| `3-Dentista` | Reagendar turno (dentista) | `lY33QUWMDnhzyZMX` | 22 | 2026-09-16T22:54:36 | no | L6 |
| `4-Compartidas` | Consultar disponibilidad | `O0HPAy2gzbT3uveh` | 5 | 2026-08-23T17:02:46 | no | L4 |
| `4-Compartidas` | Derivar a dentista | `z976901fyjbuhaBy` | 4 | 2026-09-06T20:01:03 | no (ya tiene notas por nodo) | L4 |
| `6-Calendar` | Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | 17 | 2026-09-06T20:49:08 | no | L4 |
| `5-Renegociación` | Detectar turnos afectados | `QQNHlE4sFH5Lt74l` | 8 | 2026-09-08T13:19:57 | no | L7 |
| `5-Renegociación` | Renegociación de turno | `qaIjHARdOqVI2nIt` | 16 | 2026-09-17T01:14:49 | no | L7 |
| `5-Renegociación` | Cancelar turno (renegociación) | `D13joDImr3hO0bnL` | 4 | 2026-09-09T16:01:02 | sí | L7 |
| `5-Renegociación` | Vencer renegociaciones | `Lrwhqj6rgUkI7zDc` | 10 | 2026-09-10T04:23:16 | no | L7 |
| `8-Programados` | Limpieza - Resumir y purgar mensajes_historial | `JdPyPr0gZHzYdD3z` | 8 | 2026-08-07T15:53:11 | no | L8 |
| `8-Programados` | Limpieza - Purgar memoria n8n_chat_histories | `JEBhk4uylKdWfKNZ` | 6 | 2026-08-29T15:13:21 | no | L8 |
| `8-Programados` | Notificación de error | `GauPCQRT2vpzfG9C` | 2 | 2026-07-25T03:34:49 | sí | L8 |
| `7-Stock` | *(la lista se arma en el L10, ver ahí)* | | | | | L10 |

**Excluidos a propósito** (no se documentan; se listan en el node-list como
"fuera de alcance"):
- Todo lo inactivo y viejo: `Chatbot v0`, `Chatbot v0.1`, los `[DEV] …`, los
  `Tool: …`, `Agente …`, `Video Tutorial …`, `Clinica`, `Prueba postgres`,
  `Webhook Prueba DenTech`, `AI - Newsletter …` y
  `Recordatorios de Turnos (Polling 24h y 2h)`.
- `Recepción de mensajes` (`kkESFCiI0YLgirxD`): está archivado en n8n; el vivo
  es "Recepción anterior".
- `Limpieza manual - n8n_chat_histories` (`8dHSBzC4XaFsocvg`) y
  `Limpieza de turnos sin calendario` (`o7DqMpzd02H9Fklp`): inactivos.

Si aparece un workflow **activo** que no está en esta tabla (Dueño puede haber
creado uno), no se documenta: se anota en "A confirmar con Dueño", con qué grupo
parece corresponderle.

---

## 3. Cómo se trabaja cada workflow (el mismo procedimiento en todos los lotes)

1. **Ver si cambió.** Con `n8n_list_workflows`, comparar su `updatedAt` con el
   del node-list. Si es distinto, se documenta lo que hay ahora y se anota el
   `updatedAt` nuevo.
2. **Leer el workflow una sola vez**, con `n8n_get_workflow` en modo completo.
   Anotar la lista de nodos (ID, nombre, tipo) y la lista de conexiones. Eso es
   lo que se usa en el chequeo del paso 7.
3. **Leer las fuentes de contexto del lote** (sección 7). Solo sirven para el
   "por qué": Rol en el sistema, Notas / gotchas e Historial de cambios.
   - Si una fuente contradice a n8n, se escribe lo que dice n8n.
   - La contradicción se anota en "Discrepancias" del node-list, con este
     formato: archivo fuente, qué dice, qué hay en n8n.
4. **Escribir las notas**, en el orden del flujo:
   - **El nodo ya tenía nota** (la movió el L0):
     - se revisa **cada campo** contra n8n y se corrige lo que cambió;
     - se agrega al "Historial de cambios" una línea
       `- 2026-MM-DD: nota revisada contra n8n (updatedAt <x>); <qué cambió o "sin cambios">`;
     - se renumera con `git mv` al número que le toca en el orden del flujo.
   - **El nodo no tenía nota**: se escribe con
     `guías de escritura/1. nodes/readme-nodes-2.md`, bloque base completo más
     el bloque condicional que corresponda. En los campos que no aplican va
     `N/A`, sin borrar el campo.
   - **Una nota vieja cuyo nodo ya no existe en n8n**:
     - se mueve con `git mv` a `_eliminados/`;
     - se agrega al historial `- 2026-MM-DD: el nodo ya no existe en n8n (updatedAt <x>)`.
   - **Workflow simple**: una sola nota, `workflow.md`, con la plantilla de la
     sección 6.
   - **Sticky notes**: no llevan nota. Su texto se resume en el index del
     workflow, en una sección "Notas del canvas".
5. **Detalles obligatorios de cada nota** (además de lo que pide la plantilla):
   - **ID en n8n**: el `id` real del nodo (un UUID). Las notas viejas
     cumplen esto.
   - **Workflow / archivo**: `"<nombre exacto>" (\`<ID del workflow>\`)`.
   - **Credenciales**: el nombre en n8n más `(id \`…\`)`.
   - **Queries SQL, expresiones y condiciones de If/Switch**: se copian
     **literales**, en bloque de código. Un Code node se resume salvo que tenga
     menos de ~30 líneas o sea crítico: en ese caso, se copia entero.
   - **Manejo de errores**: se registra el `onError` (continueRegularOutput /
     continueErrorOutput / stopWorkflow), `retryOnFail`, `alwaysOutputData` y
     `executeOnce` si están puestos. Hay dos bugs recurrentes del proyecto
     ligados a esto (ver sección 5).
   - **Nodos AI Agent**:
     - en "System prompt" va un puntero al archivo de `prompt de agentes/`, no
       se copia el prompt;
     - se compara el `systemMessage` real con esa copia: primeras y últimas ~10
       líneas, más la versión si el prompt la declara;
     - si no coinciden, va a "Discrepancias".
   - **Nodos que llaman a otro workflow** (`Execute Workflow` / `toolWorkflow`):
     - el bloque condicional "Sub-workflow invocado", con el nombre **y el ID**
       del workflow llamado;
     - en toolWorkflow, cada `$fromAI(...)` literal con su tipo.
6. **Escribir el index del workflow** (`index/<grupo>/<workflow>.md`, plantilla
   `guías de escritura/2. index/readme-index.md`):
   - los bloques van en el orden real del flujo;
   - los nombres de archivo citados tienen que existir;
   - al final, una sección **"Llamadas a otros workflows"**, con una tabla
     `nodo | workflow llamado (ID) | para qué`. Es lo que después arma
     `index/_sistema.md`.

   Los workflows simples no llevan index propio: su `workflow.md` ya cubre eso,
   y aparecen en el `_grupo.md`.
7. **Chequeo mecánico.** Se hace contra la lista del paso 2 y se escribe en la
   columna "Chequeo" del node-list, ej. `18/18 nodos · 21/21 conexiones`:
   - cada ID de nodo (sin contar los sticky notes) aparece en **exactamente
     una** nota. Se verifica buscando cada ID con grep dentro de la carpeta del
     workflow;
   - cada conexión aparece en el index (en los simples, en `workflow.md`);
   - cada nombre de archivo que cita el index existe (con `ls`).

   Si algo no cierra, se arregla antes de marcar ✅.
8. **Actualizar el node-list**: estado ✅, fecha, `updatedAt` documentado,
   tipo de documentación y resultado del chequeo.

**Al cerrar el lote**:
1. Volver a correr `n8n_list_workflows`. Si el `updatedAt` de algún workflow
   del lote cambió durante la sesión (Dueño arma en n8n en paralelo), se lo
   vuelve a leer y se corrige la diferencia.
2. Si el lote lo indica, escribir o actualizar el `_grupo.md` (sección 4).
3. Commit **solo de los archivos de la operación** (hay otros cambios sin
   commitear en el repo que no son de esta operación: no se agregan con
   `git add -A`). Formato del mensaje:

   ```
   Docs L<n>: <grupo> — <workflows>

   Co-Authored-By: Claude Sonnet 5 <noreply@anthropic.com>
   ```

   Se usa `git add` con las rutas `nodos/`, `index/` y
   `project status/node-list-sistema.md` (más las extras del lote, si las hay).
4. Decirle a Dueño, en 3 a 5 líneas:
   - qué quedó ✅;
   - cuántas discrepancias y cuántos "a confirmar" se agregaron;
   - si toca una auditoría de Opus (después del L1, del L5 y del L9);
   - cuál es el próximo lote.

   Y **parar**.

---

## 4. Formato de `index/<grupo>/_grupo.md` e `index/_sistema.md`

`_grupo.md`:
```
# Grupo: <N-Nombre>

## Qué hace este grupo
2-4 frases.

## Workflows
| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|

## Cómo se llaman entre sí y con otros grupos
| Desde (workflow → nodo) | Llama a (workflow, ID) | Para qué |
|---|---|---|

## Historial de cambios
```

`_sistema.md` (se escribe en el L9; mientras tanto no existe):
```
# Mapa del sistema

## Recorrido de un mensaje
Un párrafo: WhatsApp → Recepción anterior → Cerebro (paciente) / Asesor (dentista) → tools → respuesta.

## Grupos
| Grupo | Qué hace | Índice |

## Todas las llamadas entre workflows
| Desde (workflow → nodo) | Llama a (workflow, ID) | Tipo (Execute Workflow / toolWorkflow / errorWorkflow) |
(sale de juntar las tablas "Llamadas a otros workflows" de cada index y las de cada workflow.md)

## Historial de cambios
```

---

## 5. Gotchas del proyecto que conviene reconocer al documentar

Cuando un nodo coincide con alguno de estos casos, se menciona en su
"Notas / gotchas". No son bugs a arreglar: solo se describen.

- **Buffer Redis con LPUSH en "Recepción anterior"**: es **intencional** y es
  lo que hace funcionar el debounce. El orden se resuelve por timestamp al unir
  los mensajes. No se marca como error.
- **Postgres con `alwaysOutputData` y 0 filas**: manda `{}` al nodo siguiente.
  Un Code que hace `new Date($json.fecha)` sin guarda revienta ("Invalid time
  value"). Si se ve ese patrón sin `if (!$json.campo)`, se anota.
- **Sub-workflow que devuelve 0 ítems**: produce "The workflow did not return a
  response", y el agente contesta "error del sistema". El fix estándar es
  `alwaysOutputData` más un Code con ítem explícito. Se anota qué workflows lo
  tienen y cuáles no.
- **Cadenas de aviso o historial en paralelo a la respuesta de éxito** (flujos
  "(dentista)"): si fallan sin `onError: continue`, tiran todo el workflow y el
  bot dice "no se pudo" aunque sí se hizo. El plan
  `aviso-al-paciente-no-rompe-respuesta.md` **todavía no está aplicado**: se
  documenta lo que hay en n8n.
- **`$fromAI(..., 'json')` no acepta listas vacías**: se pide un string y se
  hace `JSON.parse(... || '[]')` en el nodo.
- **Columna `modificado_por` en `turnos`**: hay un trigger `BEFORE` que escribe
  `turnos_eventos`. Todo nodo que escribe en `turnos` debería completar
  `modificado_por`. Si no lo hace, se anota en gotchas: "no completa
  `modificado_por` (pendiente de `historial-de-turnos.md`)".
- **Zona horaria**: n8n corre en hora de Nueva York y Supabase en UTC. Si una
  consulta compara contra `now()`/`CURRENT_DATE`, o una expresión usa `$now`,
  sin pasar a hora de {{CIUDAD}}, se anota con un puntero a
  `Archivo/Reagendar turno/planes/2026-09-28.md`.
- **Cerebro**: `AI Agent(reintento)` y `Verificar grounding` pueden estar
  desconectados a propósito. Se documentan igual, con Estado "Deprecado" o
  "Pendiente de implementar" según lo que diga
  `futuras mejoras/plan-verificar-grounding.md`.

---

## 6. Plantilla nueva: `guías de escritura/1. nodes/readme-workflow-simple.md` (se crea en el L0, textual)

````markdown
# Template para workflows simples (una sola nota)

## Qué es esto
Plantilla para documentar un workflow chico entero en una sola nota, en vez de
una nota por nodo. Se usa cuando el workflow tiene **4 nodos o menos y ninguna
rama** (If / Switch / Filter). Si un workflow simple crece y suma una rama o
pasa de 4 nodos, se pasa a una nota por nodo con `readme-nodes-2.md`.

Se guarda como `nodos/<grupo>/<workflow>/workflow.md`. Si un campo no aplica,
se escribe `N/A`, sin borrarlo.

---

## PLANTILLA

# Workflow: [nombre exacto en n8n]

- **ID del workflow**: `…`
- **Grupo**: `N-Nombre`
- **Estado**: Productivo / En pruebas / Deprecado
- **`updatedAt` documentado**: fecha de n8n de la versión que describe esta nota

## Propósito
Qué resuelve, en 1-3 frases, y qué pasaría si no existiera.

## Quién lo llama
| Workflow que lo llama (ID) | Nodo que lo llama | Tipo (Execute Workflow / toolWorkflow) |
|---|---|---|

## Entrada (trigger)
- Inputs que espera (nombre, tipo y ejemplo real).
- Si lo llama un AI Agent: la descripción de la tool y los `$fromAI(...)` literales.

## Nodos, en orden
Por cada nodo:

### N. [Nombre visible] — `[tipo n8n]` — ID `…`
- **Qué hace**: 1-2 frases.
- **Parámetros / query / expresiones**: literales, en bloque de código.
- **Credencial**: nombre (id `…`), o N/A.
- **Manejo de errores**: `onError`, `retryOnFail`, `alwaysOutputData`, o N/A.

## Conexiones
`Nodo A` → `Nodo B` → … (una línea por conexión).

## Salida
Qué devuelve al que lo llamó (shape o ejemplo real). Qué pasa si no hay
resultados (0 filas).

## Notas / gotchas
Configuraciones críticas o cosas que ya rompieron antes.

## Historial de cambios
- AAAA-MM-DD: descripción.
````

---

## 7. Lotes

Estado de cada lote: se ve en `project status/node-list-sistema.md`. Siempre
se hace **el primer lote que no esté ✅**.

### L0 — Preparación (sin MCP de lectura de workflows, salvo `n8n_list_workflows`)

1. Crear la plantilla de la sección 6, tal cual.
2. Crear `project status/node-list-sistema.md` con este formato:

   ```
   # Registro de documentación del sistema

   > Registro de avance de la operación `today's plan/documentacion-flujos.md` y,
   > después, registro permanente: cada workflow con el `updatedAt` de n8n que
   > está documentado. Si n8n muestra un `updatedAt` más nuevo, la doc quedó vieja.

   ## Lotes
   | Lote | Contenido | Estado | Fecha | Commit |
   (una fila por L0…L10; estados ⬜ / 🟡 / ✅)

   ## Workflows
   | Grupo | Workflow | ID | Nodos | Tipo de doc | Estado | `updatedAt` documentado | Fecha | Chequeo | Lote |
   (una fila por cada workflow de la tabla de la sección 2, todas en ⬜, con el
   `updatedAt` vacío hasta que se documenten; Stock queda como una sola fila
   "7-Stock — ver L10")

   ## Fuera de alcance
   (la lista de excluidos de la sección 2)

   ## Discrepancias (fuente vs n8n)
   | Fecha | Workflow / nodo | Fuente | Qué dice la fuente | Qué hay en n8n |

   ## A confirmar con Dueño
   | Fecha | Workflow / nodo | Qué falta saber |

   ## Historial de cambios
   ```
3. Crear las carpetas de grupo y de workflow que correspondan (git no guarda
   carpetas vacías, así que las que no reciban notas en este paso se crean en
   su lote).
4. Mover con `git mv` las notas existentes según esta tabla. **Solo se
   mueven: sin renombrar ni editar el contenido.** La renumeración se hace en el
   lote de cada workflow.

   | Origen | Destino |
   |---|---|
   | `nodos/nodos-Asesor dentista/01…09-*.md` | `nodos/3-Dentista/Asesor dentista/` |
   | `nodos/nodos-Asesor dentista/10…14-*.md` | `nodos/3-Dentista/Bloquear horario/` |
   | `nodos/nodos-Asesor dentista/15…20-*.md` | `nodos/3-Dentista/Cancelar turno (dentista)/` |
   | `nodos/nodos-Asesor dentista/21…31-*.md` | `nodos/3-Dentista/Reagendar turno (dentista)/` |
   | `nodos/nodos-Asesor dentista/32…35-*.md` | `nodos/4-Compartidas/Derivar a dentista/` |
   | `nodos/nodos-Asesor dentista/36…39-*.md` | `nodos/2-Paciente/Cerebro del agente/` |
   | `nodos/nodos-Asesor dentista/40…41-*.md` | `nodos/4-Compartidas/Consultar disponibilidad/` |
   | `nodos/nodos-Cerebro del agente/01-filtrar-cierre.md` | `nodos/2-Paciente/Cerebro del agente/` |
   | `nodos/nodos-Renegociación de turno/01-call-detectar-turnos-afectados.md` | `nodos/3-Dentista/Bloquear horario/` |
   | `nodos/nodos-Renegociación de turno/02…08-*.md` | `nodos/5-Renegociación/Detectar turnos afectados/` |
   | `nodos/nodos-Renegociación de turno/09…22-*.md` | `nodos/5-Renegociación/Renegociación de turno/` |
   | `nodos/nodos-Renegociación de turno/23…25-*.md` | `nodos/2-Paciente/Cerebro del agente/` |
   | `nodos/nodos-Renegociación de turno/26-cerrar-renegociacion-si-corresponde.md` | `nodos/2-Paciente/Reagendar turno/` |
   | `nodos/nodos-Renegociación de turno/27-marcar-renegociacion-como-notificada-eliminado.md` | `nodos/2-Paciente/Cerebro del agente/_eliminados/` |
   | `nodos/nodos-Limpieza de historial/01…08-*.md` | `nodos/8-Programados/Limpieza - Resumir y purgar mensajes_historial/` |

   La tabla sale del campo "Workflow / archivo" de cada nota. Antes de mover,
   se verifica ese campo con grep. Si alguna nota no coincide con la tabla, se
   para y se pregunta.
5. Después del paso 4 tienen que quedar vacías `nodos/nodos-Asesor dentista/`,
   `nodos-Cerebro del agente/`, `nodos-Renegociación de turno/` y
   `nodos-Limpieza de historial/`. `nodos-Calendario/` ya estaba vacía. Se
   borran esas 5 carpetas vacías con `rmdir`.
6. **No** se tocan todavía los `index/index-*.md` ni los
   `project status/node-list-*.md` viejos: son fuentes de los lotes siguientes y
   se borran en el L9.
7. Chequeo: `git status` muestra solo renombres (R), la plantilla nueva y el
   node-list nuevo. Son 77 notas movidas (41 de Asesor + 1 de Cerebro + 27 de
   Renegociación + 8 de Limpieza). Se cuentan con
   `find nodos -name "*.md" | wc -l` y tiene que dar 77.
8. Commit: `Docs L0: estructura por grupos, notas existentes movidas sin cambios`.

### L1 — `1-Entrada`: Recepción anterior (32 nodos)

- **Fuentes de contexto**:
  - `Archivo/recepción de mensajes/`: `index.md`, `node-list.md`, `nodes/` y
    `planes/`. **Cuidado**: ahí se mezclan "Recepción anterior" y "Recepción de
    mensajes" (el archivado). Solo se usa lo que coincida con los nodos reales
    de Recepción anterior.
  - `REFERENCES.md`, las secciones de buffer/Redis.
  - La sección 5 de este archivo (LPUSH).
- **Entregables**: 32 notas (menos los sticky notes) e
  `index/1-Entrada/Recepción anterior.md`. Un `_grupo.md` de un solo workflow
  no aporta, así que el `index/1-Entrada/_grupo.md` se escribe breve, solo con
  la tabla.
- **Después del L1, pedirle a Dueño la auditoría de Opus antes de seguir**:
  calibra el nivel de detalle antes de repetirlo 8 lotes.

### L2 — `2-Paciente`: Cerebro del agente (40 nodos)

- **Notas existentes a revisar**: las 8 que movió el L0 (36-39, 01, 23-25).
  La 27 ya está en `_eliminados/`.
- **Fuentes de contexto**:
  - `index/index-Cerebro del agente.md` (se usa como borrador del index nuevo;
    en el L9 se borra con `git rm`);
  - `project status/node-list-Cerebro del agente.md`;
  - `Archivo/cerebro del agente/` (`index.md`, `nodes/`, `planes/`);
  - `today's plan/cambio-prompt-agente.md` (grounding y reintento);
  - `today's plan/fix-enrutamiento-renegociacion.md`;
  - `Archivo/Renegociación de turno/planes/2026-09-10.md` (ruteo multiturno);
  - `today's plan/modelo-por-agente.md` (modelo y effort);
  - `futuras mejoras/plan-verificar-grounding.md`.
- **Prompt**: se compara con `prompt de agentes/cerebro/prompt-cerebro.md`
  (sección 3, paso 5). Esta comparación también cierra la verificación 0.1 del
  Omega: el resultado va en "Discrepancias" aunque coincida, como
  `coincide: vNN`.
- **Es el lote con más riesgo de llenar el contexto.** Si pasa, se aplica el
  corte seguro y se divide en L2a / L2b.
- **Entregables**: 40 notas (menos los sticky notes) e
  `index/2-Paciente/Cerebro del agente.md`.

### L3 — `2-Paciente`: las 5 tools del paciente

- **Workflows**:
  - Agendar turno;
  - Reagendar turno (incluye la nota 26 movida por el L0);
  - Cancelar turno;
  - Consultar mis turnos (simple);
  - Guardar nombre completo (simple).
- **Fuentes de contexto**:
  - `Archivo/Agendar turno/`, `Archivo/Reagendar turno/`,
    `Archivo/Cancelar turno/` y `Archivo/Consultar mis turnos/` (index, nodes,
    planes). Son fotos viejas: sirven de borrador, pero **n8n manda**;
  - `today's plan/corrección de duplicados en db.md`;
  - `today's plan/historial-de-turnos.md` (`modificado_por`);
  - `today's plan/fix-fechas-dia-semana.md`;
  - `Archivo/Reagendar turno/planes/2026-09-28.md`.
- **Entregables**:
  - notas o `workflow.md` de cada uno;
  - un index por cada uno de los 3 que van por nodo;
  - `index/2-Paciente/_grupo.md` (incluye el Cerebro del L2).

### L4 — `4-Compartidas` + `6-Calendar`

- **Workflows**:
  - Consultar disponibilidad (revisar las notas 40-41 movidas);
  - Derivar a dentista (revisar las notas 32-35 movidas);
  - Sincronizar turno con Calendar.
- **Fuentes de contexto**:
  - `Archivo/Consultar disponibilidad/`;
  - `Archivo/Integridad Calendar-DB/planes/`;
  - `Archivo/Consultorios y calendarios/planes/`;
  - `index/index-Asesor dentista.md` (lo que habla de Consultar disponibilidad
    y Derivar);
  - `today's plan/fix-fechas-dia-semana.md`;
  - `today's plan/corrección de duplicados en db.md`.
- **Entregables**:
  - notas e index de los 3;
  - `index/4-Compartidas/_grupo.md`;
  - `index/6-Calendar/_grupo.md`, breve.

### L5 — `3-Dentista` (parte A): Asesor, Bloquear horario y las 4 tools simples

- **Workflows**:
  - Asesor dentista (revisar las notas 01-09; pasó de 12 a 18 nodos, así que
    hay nodos nuevos de agenda y de stock);
  - Bloquear horario (revisar las notas 10-14 y la 01 de Renegociación; pasó de
    9 a 11 nodos);
  - Consultar agenda propia, Consultar bloqueos propios, Buscar paciente por
    nombre y Consultar turnos afectados por bloqueo (simples).
- **Fuentes de contexto**:
  - `index/index-Asesor dentista.md`;
  - `project status/node-list-Asesor dentista.md`;
  - `Archivo/asesor dentista/planes/`;
  - `today's plan/agenda-dentista-y-preview-afectados.md` (`## Próximos pasos`,
    paso 7);
  - `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` (`## Próximos pasos`, paso 7);
  - `today's plan/plan maestro de mejora/cobertura-parcial-bloqueo.md`
    (`## Próximos pasos`, paso 6);
  - `today's plan/modelo-por-agente.md`;
  - `today's plan/control-de-stock.md`, **solo** para los nodos del Asesor que
    derivan a Stock (`If: ¿deriva a stock?`, `Call 'Stock'`). Se busca con
    grep por esos nombres; el plan no se lee entero, que es enorme.
- **Prompt**: se compara con `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`.
- **Después del L5, pedirle a Dueño la segunda auditoría de Opus.**

### L5b — Corrección post-auditoría (2026-09-24)

La segunda auditoría de Opus (después del L5) dio FALLA por formato y
comportamiento mal descrito, sin datos inventados. Se corrige solo esto, contra
n8n (leer cada workflow una vez), aplicando la baranda 11:

- **Cerebro del agente** (`5ap95dap1xBGUVTw`): la cadena de grounding está
  **desconectada** (verificado el 2026-09-24: `AI Agent → Filtrar cierre`
  directo; nada alimenta `Verificar grounding`). Corregir
  `index/2-Paciente/Cerebro del agente.md` (conexión `AI Agent →`), las notas
  15 y 25-31 (Estado "Deprecado"/"Pendiente de implementar" según
  `futuras mejoras/plan-verificar-grounding.md`, y sus conexiones), la fila de
  "Discrepancias" que dice "reconectada y en producción" y la de "A confirmar"
  sobre lo mismo (pasa a apuntar a `today's plan/hallazgos-documentacion.md`,
  tema 3). Rehacer el chequeo de conexiones del Cerebro una por una.
- **Asesor dentista**: nota 05, sacar el gotcha de "el Cerebro usa otra
  credencial OpenAI" (en n8n usan la misma); notas 08, 09, 11, 14 y 15, copiar
  cada `$fromAI(...)` literal; en la 11, sacar el "ver A confirmar" que no
  tiene fila.
- **Bloquear horario**, nota 03 (`Calcular tramos sin cubrir`): código completo,
  sin cuerpos abreviados.
- **Reagendar turno** 02/03 y **Cancelar turno** 02/03: con 0 filas el flujo se
  corta en `Traer turno` (no tiene `alwaysOutputData`) y el If no corre. Se
  corrige la descripción y se agrega el gotcha, apuntando a
  `hallazgos-documentacion.md`, tema 1.
- Historial del node-list del L2: sacar la cita a un archivo de planes de Claude
  que no está en el repo.
- Commit: `Docs L5b: correcciones de la auditoría del L5`. Fila L5b en la
  tabla de lotes.

### L6 — `3-Dentista` (parte B): Agendar, Cancelar y Reagendar (dentista)

- **Workflows**:
  - Agendar turno (dentista), 23 nodos, todo nuevo;
  - Cancelar turno (dentista): revisar las notas 15-20, pasó de 9 a 14 nodos;
  - Reagendar turno (dentista): revisar las notas 21-31, pasó de 17 a 22 nodos.
- **Fuentes de contexto**:
  - `today's plan/notificacion-acciones-dentista.md` (`## Próximos pasos`,
    paso 7: la cadena de aviso al paciente);
  - `today's plan/aviso-al-paciente-no-rompe-respuesta.md` (**no aplicado**:
    solo para reconocer el gotcha);
  - `today's plan/historial-de-turnos.md`;
  - `index/index-Asesor dentista.md`.
- **Entregables**:
  - notas e index de los 3;
  - `index/3-Dentista/_grupo.md` (incluye lo del L5).
- Si el contexto se llena, se aplica el corte seguro: se cierra el workflow en
  curso y los que faltan pasan a la sesión siguiente.

### L7 — `5-Renegociación` (los 4)

- **Workflows**:
  - Detectar turnos afectados (revisar las notas 02-08);
  - Renegociación de turno (revisar las notas 09-22; las 12 y 13 están
    desactualizadas según `retest-renegociacion-pendientes.md`);
  - Cancelar turno (renegociación) (simple);
  - Vencer renegociaciones.
- **Fuentes de contexto**:
  - `index/index-Renegociación de turno.md`;
  - `project status/node-list-Renegociación de turno.md`;
  - `Archivo/Renegociación de turno/planes/`;
  - `today's plan/plan maestro de mejora/4-cancelar-desde-renegociacion.md`;
  - `today's plan/plan maestro de mejora/renegociacion-vencida.md`;
  - `today's plan/plan maestro de mejora/retest-renegociacion-pendientes.md`
    (`## 1. Estado actual del sistema`, `## 2. Bugs y cosas a revisar ANTES de seguir`
    y `## Al terminar …`). El "Bug 2" del IF `¿Tiene conversación?` se anota
    como gotcha abierto.
- **Prompt**: se compara con `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`.
- **Entregables**: notas, index y `index/5-Renegociación/_grupo.md`.

### L8 — `8-Programados` (los 3)

- **Workflows**:
  - Limpieza - Resumir y purgar mensajes_historial (revisar las notas 01-08);
  - Limpieza - Purgar memoria n8n_chat_histories;
  - Notificación de error (simple).
- **Fuentes de contexto**:
  - `index/index-Limpieza de historial.md`: cubre un solo workflow, así que se
    mueve con `git mv` a
    `index/8-Programados/Limpieza - Resumir y purgar mensajes_historial.md` y se
    actualiza;
  - `Archivo/Limpieza de historial/planes/`, `Archivo/Limpieza de memoria/` y
    `Archivo/notificación de errores/`;
  - `today's plan/investigacion-n8n-chat-histories.md`.
- **Qué registrar**: en Notificación de error, qué workflows lo tienen como
  `errorWorkflow`. Se mira en `settings.errorWorkflow` de cada workflow ya
  leído, o se anota "a confirmar".
- **Entregables**: notas, index y `index/8-Programados/_grupo.md`.

### L9 — Cierre

1. Escribir `index/_sistema.md` (formato de la sección 4), juntando las tablas
   "Llamadas a otros workflows" y "Quién lo llama" de todo lo escrito. **Sin
   MCP**: solo con lo que ya está documentado.
2. Confirmar que el contenido de cada archivo viejo ya está en la estructura
   nueva (cada fila de los node-list viejos tiene su nota en `nodos/<grupo>/`) y
   recién ahí borrarlos con `git rm`:
   - `project status/node-list-Asesor dentista.md`,
     `node-list-Cerebro del agente.md`, `node-list-Limpieza de historial.md`,
     `node-list-Renegociación de turno.md`;
   - `project status/node-list.md` (la plantilla vieja, reemplazada por el
     registro maestro);
   - `index/index-Asesor dentista.md`, `index/index-Cerebro del agente.md`,
     `index/index-Renegociación de turno.md`.

   `project status/inventario-flujos-2026-09-06.md` se deja: es historia.
3. Actualizar AGENTS.md con los textos de la sección 8.
4. Agregar arriba de `today's plan/registro-y-archivo.md` una línea:
   `> 2026-MM-DD: Partes 1 y 3 ejecutadas por documentacion-flujos.md (L0-L9). Stock pendiente en el L10. Parte 2 sigue abierta en plan-omega.md.`
5. En `today's plan/plan-omega.md`, cambiar el estado de la fila
   `registro-y-archivo.md` y agregar al principio de `## Fase 4` una línea:
   `> ✅ 2026-MM-DD (salvo Stock): hecha con documentacion-flujos.md.`
6. Handoff: reemplazar la fila de esta operación en "RETOMAR AQUÍ" por "hecho
   hasta el L9; L10 (Stock) espera los pasos 42 y 47".
7. Commit `Docs L9: mapa del sistema, borrado de estructura vieja, AGENTS.md`.
   **Pedirle a Dueño la auditoría final de Opus.**

### L9b — Corrección post-auditoría final (2026-09-25)

La auditoría final de Opus dio **PASA CON CORRECCIONES**: de 5 notas revisadas
campo por campo, ninguna falló en algo que obligue a rehacer un lote, y las
conexiones de "Cancelar turno (dentista)" dieron 14/14. El único dato real (la
ciudad, en `Vencer renegociaciones/02`) ya lo tapó el orquestador. Se corrige
esto, releyendo en n8n solo lo necesario:

1. `nodos/5-Renegociación/Renegociación de turno/07-call-reagendar-turno-renegociacion.md`:
   agregar en "Parámetros técnicos" el `description` literal de la tool (leerlo
   en n8n); pasar los dos `$fromAI` a un bloque de código con la expresión
   completa; y anotar en "Notas / gotchas" que ese `description` manda a usar
   "Consultar mis turnos", una tool que este agente no tiene
   (`hallazgos-auditoria-final.md`, tema 11).
2. `index/3-Dentista/Cancelar turno (dentista).md` (línea ~82): poner el texto
   literal del `mensaje`, sin `"..."`. En la lógica `Traer turno → If`, cambiar
   "0 filas = vacío" por "con 0 filas el If no corre (sin `alwaysOutputData`)".
3. `nodos/3-Dentista/Cancelar turno (dentista)/03-if.md`,
   `nodos/3-Dentista/Reagendar turno (dentista)/03-if-turno-existe.md` e
   `index/3-Dentista/Reagendar turno (dentista).md` (líneas ~53-54): aplicar la
   misma corrección que el L5b hizo en las versiones del paciente. Con 0 filas
   `Traer turno` no emite ítem, el If no corre y en la práctica la rama false no
   se usa.
4. `nodos/2-Paciente/Cancelar turno/03-if.md`: en "Entradas", sacar
   "(o item vacío)" y agregar `id`.
5. `index/2-Paciente/Cerebro del agente.md` (línea ~149): copiar completa la
   query de `Buscar renegociación activa`.
6. `nodos/8-Programados/Limpieza - Purgar memoria n8n_chat_histories/06-purgar-mensajes-viejos.md`
   (Entradas) y su index (líneas ~74-75): corregir. Si `Calcular corte seguro`
   no devuelve ítem, el flujo no vuelve a `Loop sesiones` y la corrida termina
   ahí, no sigue con la sesión siguiente.
7. `nodos/5-Renegociación/Vencer renegociaciones/04-marcar-renegociacion-vencida.md`
   (línea ~34) y su index (líneas ~46-49): aclarar que con 0 ítems termina toda
   la corrida, no solo esa rama, y que pasa lo mismo si `Call 'Cancelar turno'`
   no devuelve nada (`hallazgos-auditoria-final.md`, tema 10).
8. `index/_sistema.md`: marcar la fila `Cerebro del agente → Avisar dentista
   (verificación)` como "desconectada (cadena de grounding apagada,
   `hallazgos-documentacion.md` tema 3)".

`AGENTS.md:279` (remitía a una sección borrada): **resuelto** por el
orquestador el 2026-09-25 con OK de Dueño. No es parte del lote.

Commit: `Docs L9b: correcciones de la auditoría final`. Fila L9b en la tabla de
lotes. Son workflows chicos o correcciones puntuales: no hace falta el ahorro de
tokens de workflows grandes.

### L10 — `7-Stock` (dividido en L10a / L10b / L10c)

**Decisión de Dueño (2026-09-28)**: Stock se documenta ya, aunque el paso 42
(mandar la lista de compra) no esté diseñado. El paso 47 está probado. Lo que
agregue el 42 se documenta después como mantenimiento normal. No hace falta
confirmar nada con Dueño antes de arrancar.

Lista cerrada por el orquestador con `n8n_list_workflows` del 2026-09-28: 15
workflows, ~90 nodos, **ninguno de más de 20** (no se usa el ahorro de tokens
de workflows grandes; cada lote va en un solo subagente). Carpeta
`nodos/7-Stock/<workflow>/`, índices en `index/7-Stock/`.

Comunes a los tres:
- Los dos "Generar lista" valen los dos: `Generar lista de compras`
  (`01UuCF3kex78L22W`) es el sub-workflow que arma la lista; `Generar lista de
  compra` (`Ih33GYNAknuIGfEu`) es el cron que lo llama.
- Los crons inactivos (`active: false`) están apagados **a propósito** hasta
  el paso a datos reales (paso 46 de `control-de-stock.md`): se documentan tal
  como están y el Estado de la nota lo dice.
- Fuentes de contexto (solo para el "por qué"): `today's plan/control-de-stock.md`
  — buscar con grep el paso del workflow ("paso 32", "paso 34", "34b", "34c",
  "34d", "paso 35", "paso 36", "38", "39c", "40b", "paso 41", "paso 47") y leer
  solo ese tramo. Nunca el archivo entero (más de 3000 líneas).
- En cada nodo Postgres, mirar zona horaria (sección 5) y el `::int` /
  `::float8` en los `SELECT` (regla de tipos del paso 32).

#### L10a — agente Stock y sus tools de conversación (~36 nodos)

- Stock `p3z8kXAtFMURi26C` (10, por nodo, con index). **Prompt**: se compara
  con `prompt de agentes/stock/prompt-stock.md` (v10).
- Consultar stock `BcSkTYcF7NFZAuyK`, Ajustar stock `EDgQdsBlFBtw5kWW`, Agregar
  insumo `8vA87uY3ucUcZoJ7`, Registrar cierre de día `fsXcGxrDrZO6IbQS`,
  Registrar recuento `dMjF0o2XoLA8Ykgn`, Consultar turnos pendientes de cierre
  `JJPA73cGR1wTesUs`.
- Commit: `Docs L10a: 7-Stock — agente Stock y tools`.

#### L10b — planilla y lista de compra (~18 nodos)

- Sincronizar pantalla de stock `Cycu3ROINJr965W0` (11, por nodo, con index;
  lo llaman `Ajustar stock`, `Registrar cierre de día`, `Registrar recuento` y
  `Agregar insumo` si corresponde: verificar en n8n quién lo llama).
- Generar lista de compras `01UuCF3kex78L22W`, Generar lista de compra
  `Ih33GYNAknuIGfEu`, Actualizar planilla de stock `Dr5qi021lbslILWt`.
- Commit: `Docs L10b: 7-Stock — planilla y lista de compra`.

#### L10c — crons y cierre del grupo (~36 nodos)

- Enviar cierre de día `1nqFcnLYryrgBMPw`, Barrido de turnos sin confirmar
  `E4G8z2LvH7jl2XnI`, Preguntar por turno terminado `anwvewnEPNwMX41E`, Enviar
  recuento `edqoK2zhxq12Gl84`.
- Anotar en "A confirmar" que los crons de Stock, cuando se activen, llevan
  "Notificación de error" como `errorWorkflow` (`hallazgos-auditoria-final.md`,
  decisión 2), si hoy no lo tienen.
- Después de los 4: escribir `index/7-Stock/_grupo.md` (sección 4) leyendo las
  notas y los index ya escritos de L10a y L10b (no se vuelven a leer esos
  workflows en n8n), y actualizar `index/_sistema.md` con todas las llamadas
  de Stock, incluida `Asesor dentista → Call 'Stock'`.
- Marcar la Fase 4 del Omega como completa (buscar "Fase 4" en `plan-omega.md`;
  es una extra permitida de este lote).
- Commit: `Docs L10c: 7-Stock — crons, _grupo y _sistema`.

### L11 — Puesta al día de workflows que cambiaron después de documentarse

Al 2026-09-28, 6 workflows ya documentados tienen un `updatedAt` más nuevo que
el del node-list (marcados `🟡 desactualizado → L11`):
- Asesor dentista `ATCmt3cnHKezcwZw` (pasos 34c y 47 de stock: prompt y quizás
  nodos). **Prompt**: se compara con `prompt de agentes/asesor de dentista/`.
- Consultar agenda propia `OiYh8KSPIoyxcnIX`, Consultar bloqueos propios
  `939oGHOgnuYil45K`, Consultar mis turnos `SuvpnwCy2yUryDpF`, Reagendar turno
  `ffX2QZ5G98mx0J4U`, Reagendar turno (dentista) `lY33QUWMDnhzyZMX`
  (probablemente la corrección de zona horaria del 09-26; contexto en
  `Archivo/Reagendar turno/planes/2026-09-28.md`).

Cómo se trabaja (en vez de reescribir todo):
1. Leer cada workflow en modo `structure` y comparar la lista de nodos y
   conexiones con las notas y el index que ya existen.
2. Leer en modo `filtered` los nodos que haya que revisar (en los que tienen
   Postgres o Code, todos los Postgres/Code: el cambio suele estar en una query
   y `structure` no lo muestra) y comparar campo por campo con su nota.
3. Reescribir solo lo que cambió. Nodo nuevo → nota nueva (y renumerar con
   `git mv`); nodo borrado → `_eliminados/`. En cada nota revisada, una línea en
   "Historial de cambios": `- 2026-09-28: revisada contra n8n (updatedAt <x>);
   <qué cambió o "sin cambios">`.
4. Si cambiaron conexiones o llamadas: index del workflow, `_grupo.md` y
   `_sistema.md`.
5. Node-list: estado ✅, `updatedAt` nuevo, fecha, chequeo, lote `L11`.

Commit: `Docs L11: puesta al día de 6 workflows`.

---

## 8. Textos exactos para AGENTS.md (se aplican en el L9)

Hay que hacer 6 reemplazos. Antes de cada uno, se busca el texto de origen con
grep. Si no aparece exacto (AGENTS.md pudo cambiar), se para y se le pregunta a
Dueño. No se improvisa.

**8.1 — Tabla "Mapa de carpetas"**: reemplazar las 4 filas que empiezan con
`` | `nodos/nodos-<nombre-del-flujo>/` ``, `` | `index/index-<nombre-del-flujo>.md` ``,
`` | `project status/node-list.md` `` y
`` | `project status/node-list-<nombre-del-flujo-activo>.md` `` por estas 4:

```
| `nodos/<grupo>/<workflow>/` | Documentación de cada workflow vivo de n8n, agrupada por función (`1-Entrada`, `2-Paciente`, `3-Dentista`, `4-Compartidas`, `5-Renegociación`, `6-Calendar`, `7-Stock`, `8-Programados`). Workflow grande: una nota por nodo (`NN-<slug>.md`, plantilla `guías de escritura/1. nodes/readme-nodes-2.md`). Workflow simple (≤4 nodos, sin ramas): una sola `workflow.md` (plantilla `readme-workflow-simple.md`). Notas de nodos borrados en `_eliminados/` | Entender o modificar un workflow sin abrir n8n; actualizar después de cualquier cambio en ese workflow |
| `index/_sistema.md` e `index/<grupo>/` | `_sistema.md`: mapa de grupos y todas las llamadas entre workflows. `<grupo>/_grupo.md`: qué workflows tiene el grupo y cómo se llaman. `<grupo>/<workflow>.md`: conexiones y porqué de un workflow grande (plantilla `guías de escritura/2. index/readme-index.md`) | Visión global del sistema o de un grupo; saber quién llama a quién antes de cambiar un workflow |
| `project status/node-list-sistema.md` | Registro único de documentación: cada workflow con su estado (✅/🟡/⬜), el `updatedAt` de n8n que está documentado, discrepancias encontradas y datos a confirmar | Saber qué está documentado y si quedó viejo (comparando `updatedAt` con `n8n_list_workflows`), sin abrir n8n |
| `today's plan/documentacion-flujos.md` | Guía de la operación que armó la estructura de documentación (lotes L0-L10) | Solo mientras quede algún lote abierto (hoy: L10, Stock) |
```

**8.2 — Paso 6 del "Flujo de trabajo: construir una feature nueva"**:
reemplazar los tres primeros sub-bullets del paso 6 (desde `- Escribir una nota
nueva por cada nodo agregado` hasta `usando la plantilla de
\`guías de escritura/2. index/readme-index.md\`.`, inclusive) por:

```
   - Escribir o actualizar la documentación del workflow tocado en
     `nodos/<grupo>/<workflow>/`: una nota por nodo nuevo o cambiado
     (plantilla `guías de escritura/1. nodes/readme-nodes-2.md`) o, si el
     workflow es simple, su `workflow.md` (plantilla
     `readme-workflow-simple.md`). Si un nodo se borró, mover su nota a
     `_eliminados/` con `git mv`. Si la feature creó un workflow nuevo, ubicarlo
     en el grupo que corresponda por función.
   - Si cambiaron conexiones, actualizar `index/<grupo>/<workflow>.md`; si
     cambió quién llama a quién, también `index/<grupo>/_grupo.md` e
     `index/_sistema.md`.
   - Actualizar la fila del workflow en `project status/node-list-sistema.md`
     con el `updatedAt` de n8n que quedó documentado.
```

**8.3 — Paso 5 del "Flujo de trabajo: debugging"**: reemplazar
`` actualizar la nota de ese nodo en `nodos/nodos-<nombre-del-flujo>/`. `` por
`` actualizar la nota de ese nodo en `nodos/<grupo>/<workflow>/` y el `updatedAt` en `project status/node-list-sistema.md`. ``

**8.4 — Secciones "## Flujos activos en paralelo" y "## Registro de nodos por
flujo (plantilla + instancia)"**: reemplazar las dos secciones enteras (desde
el título `## Flujos activos en paralelo` hasta justo antes de
`## Archivar un flujo`) por:

```
## Documentación de workflows

Cada workflow de n8n es un **workflow separado con su propio JSON** (patrón de
sub-agentes de `REFERENCES.md`), conectados vía "Execute Workflow" o
`toolWorkflow`. La documentación sigue esa misma unidad: **una carpeta por
workflow**, agrupada por función en `nodos/<grupo>/<workflow>/`, con su índice
en `index/<grupo>/` y su fila en `project status/node-list-sistema.md`. El
nombre de la carpeta es el nombre exacto del workflow en n8n.

**Regla de mantenimiento**: después de cualquier cambio en un workflow (nodo
nuevo, parámetro cambiado, recableado, workflow nuevo), actualizar su carpeta en
`nodos/`, su índice si cambiaron conexiones, `index/_sistema.md` si cambió
quién llama a quién, y el `updatedAt` en `node-list-sistema.md`. Si
`n8n_list_workflows` muestra un `updatedAt` más nuevo que el documentado, la
documentación de ese workflow está vieja: revisarla contra n8n antes de
confiar en ella.

Lo que **no** va por workflow (queda a nivel proyecto, compartido):
`REFERENCES.md`, `CONTEXT.md`, `guías de escritura/`, `inspiración flujos/`,
`resultados esperados/`, `pickup/handoff/`, `today's plan/`, `scripts/`.
```

**8.5 — "## Archivar un flujo"**: reemplazar los sub-bullets del paso 2 que
empiezan con `` - `index/index-<nombre-del-flujo>.md` ``,
`` - `project status/node-list-<nombre-del-flujo>.md` `` (incluidas sus líneas de
continuación) y `` - `nodos/nodos-<nombre-del-flujo>/` `` por:

```
   - `nodos/<grupo>/<workflow>/` → `Archivo/<workflow>/nodes/` (con `git mv`)
   - `index/<grupo>/<workflow>.md` (si existe) → `Archivo/<workflow>/index.md`
   - La fila del workflow en `project status/node-list-sistema.md` se marca
     "archivado → `Archivo/<workflow>/`" (no se borra)
```

y, en el paso 3, reemplazar la frase que empieza con `Una vez confirmada la
copia, borrar` hasta el final de ese paso por:

```
3. Una vez confirmada la copia, borrar `flows/<nombre-del-flujo>/` si existe,
   y sacar el workflow de `index/<grupo>/_grupo.md` y de `index/_sistema.md`.
```

**8.6 — Agregar al "Historial de cambios" de AGENTS.md**, o al final del
archivo si no tiene historial:
`- 2026-MM-DD: estructura de documentación por grupos (nodos/<grupo>/<workflow>/, index/_sistema.md, node-list-sistema.md). Operación en today's plan/documentacion-flujos.md.`

---

## Próximos pasos

1. Sonnet, sesión 1: L0.
2. Sonnet, sesión 2: L1 → **auditoría de Opus**.
3. Sonnet, sesiones 3 a 6: L2 a L5 → **auditoría de Opus**.
4. Sonnet, sesiones 7 a 10: L6 a L9 → **auditoría final de Opus**.
5. L10 cuando stock cierre los pasos 42 y 47.

## Verificación

- Todos los workflows de la tabla de la sección 2 tienen su carpeta en
  `nodos/<grupo>/` y una fila ✅ en `node-list-sistema.md`, con el chequeo
  mecánico completo (N/N nodos · M/M conexiones).
- `index/_sistema.md` lista todas las llamadas entre workflows. Al contarlas,
  coinciden con los nodos `Execute Workflow` / `toolWorkflow` documentados.
- No quedan `nodos/nodos-*`, `index/index-*.md` ni
  `project status/node-list-<iniciativa>.md` (salvo `inventario-flujos-2026-09-06.md`).
- En cada auditoría (L1, L5, L9), Opus elige 3 notas al azar y las compara
  campo por campo con `n8n_get_workflow`. Si falla más de una, el lote se
  rehace.
- AGENTS.md describe la estructura nueva y la regla de mantenimiento.
