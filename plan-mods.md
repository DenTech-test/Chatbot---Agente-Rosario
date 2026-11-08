# Plan: mods de Claude Code para el flujo de trabajo de Dueño

> Abierto el 2026-10-10. Vive en la raíz a pedido de Dueño; se archiva cuando
> estén hechos. No pasa por la skill `ciclo`: no toca n8n, prompts ni la base.
> Construye Claude.

## Por qué

El 10/10 revisé 139 sesiones (~1.000 mensajes de Dueño) y los handoffs.
Patrones que salieron:

| Patrón | Veces |
|---|---|
| `/clear` | 71 |
| "lee el handoff y decime con qué seguimos" (y variantes) | ~60 |
| "ya mandé, revisá las ejecuciones" (y variantes) | decenas |
| "registrá en el handoff y sigo en otra conversación" + "commiteá" | casi toda sesión |
| `/model` / `/effort` | 24 / 8 |
| "en otra conversación" (sesiones en paralelo) | 28 |

Además: leer el handoff gasta ~10 % de la sesión (Dueño, 09/10), y para
responder "revisá las ejecuciones" hice ~900 llamadas a `n8n_executions` y
`get_workflow` buscando a ciegas.

## Los mods y su estado

| # | Mod | Qué resuelve | Estado |
|---|---|---|---|
| 1 | `retomar-handoff` (`/seguir`, `/estado`) | `/estado`: panorama del proyecto; `/seguir`: retomar y trabajar con lo justo, sin intermediarios | `/seguir` v1 ✅ (10/10); v0.3.0 con `/estado` 🟡 falta prueba real (08/11, paso 17) |
| 2 | `ejecuciones-n8n` (panel + `/revisa`) | "Ya mandé, revisá las ejecuciones" con los ids exactos | ✅ prueba real OK (10/10) |
| 4a | Reloj del caché de OpenAI | Saber si conviene probar ya o esperar (el caché dura 30 min) | ✅ prueba real OK (11/10) |
| 4b | Medidor de gasto + modelo sugerido | Ver el costo de la sesión; menos `/model` a mano | 🟡 probado en pantalla (22/10); falta ver el aviso de caché por vencer |
| 3 | `cerrar-sesion` (`/cerrar`) | Cierre de sesión en un comando | ✅ prueba real OK (11/10) |
| 5 | Candado entre sesiones + reglas fijas | Que dos sesiones no pisen el mismo archivo | 🟡 construido, falta prueba real (11/10) |
| 6 | `aviso-turno` | Enterarse cuando termina un turno de más de 2 min en otra ventana | ✅ prueba real OK (26/10) |
| 7 | `blast-radius` (rearmado propio sobre el de Anthropic) | Frenar `rm -rf`, `push --force`, `reset --hard` mostrando qué cambiarían | ✅ prueba real OK (26/10) |
| 8 | `sala-equipo` (Team Room: `/equipo` + `/standup`) | Que las sesiones en paralelo se avisen y se distingan por nombre | ✅ prueba real OK (26/10) |
| 9 | Registro de costos por turno (en `tablero-modelos`) | Medir el costo de cada turno, principal y subagentes | 🟡 principal OK (26/10); la parte de subagentes se ve en el piloto del 10 |
| 10 | Subagentes de lectura `lector` (Haiku) y `revisor` (Sonnet) | Tareas de mucha lectura sin arrastrar la conversación (en vez del Saver) | 🟡 escritos (25/10), falta el piloto medido |
| 11 | `pasar` (`/pasar`, en `sala-equipo`) | Mandar a otra sesión el contexto de UNA tarea elegida para que la cargue y espere el OK; y avisar "terminé, commiteá vos" cuando dos comparten un archivo | 🟡 uso 1 (`/pasar`) construido 28/10, falta prueba real; uso 2 ("terminé") sin construir |
| 12 | Candado con espera automática (cambio al mod 5) | Que B no le pregunte a Dueño: queda en espera y se despierta sola cuando A termina su turno, commitea o se cierra | 🟡 construido 31/10 (v0.2.0), falta prueba real con 2 terminales (ver `### Mod 12`) |

Orden acordado con Dueño (10/10): 1 y 2 → 4a → 4b → 3 → 5.

Ya existe un mod, `tablero-modelos` (franja Claude/Codex arriba del prompt), en
`~/.claude/mods/tablero-modelos/` (todos los mods viven en `~/.claude/mods/`). Es
el modelo a copiar: estructura, `atom`, contrato en `types/index.d.ts`, tests.

## Mod 1 — `retomar-handoff` (`/seguir`)

- `/seguir [texto opcional, ej. "con stock"]`.
- **Sin Haiku (decidido 10/10, opción C).** El mod junta por código el
  handoff entero + la sección `## Próximos pasos` de hasta 8 planes que nombra
  (cada una cortada a 5.000 caracteres), **sin resumir**, y me lo pasa como
  contexto oculto del comando. Después manda un mensaje corto ("Retomamos…" +
  el texto opcional o "decime con qué seguimos").
- Por qué sin Haiku: un resumen hecho por otro modelo puede omitir o
  reordenar pendientes y yo no me entero (la misma razón por la que se
  descartó un modelo que clasifique tareas). El paquete pesa ~13 mil tokens
  contra ~30 mil de cuando yo leía el handoff y abría planes enteros (medido
  en 10 sesiones); Haiku ahorraba ~12 mil más, <2 % de una sesión. No vale el
  riesgo.
- Envío: el mensaje sale 300 ms después de que termina el comando y se espera
  la respuesta; si no entra, queda en la caja de texto + aviso ("apretá
  Enter"). El paquete ya quedó en la conversación igual. (La v1 mandaba desde
  adentro del comando sin esperar y se perdía sin aviso: falló las 2 veces.)
- Después de un `/clear`: aviso "escribí /seguir para retomar". **No se dispara
  solo** (a veces el `/clear` es para otra cosa).

## Mod 2 — `ejecuciones-n8n` (panel + `/revisá`)

- **Datos:** `scripts/n8n_ejecuciones.py`, solo lectura, reutiliza
  `credenciales()` y `get()` de `scripts/n8n_foto.py` (la llave sale de
  `~/.claude.json`, no se copia). Devuelve JSON con las últimas ejecuciones
  (id, workflow, nombre, estado, inicio, fin); `--desde <hora>`. Solo
  metadatos, sin datos de pacientes.
- `/ejecuciones` abre un panel lateral con las últimas ejecuciones (✅/❌, hora
  local, flujo). Se refresca cada 15 s **solo mientras está abierto**.
- Ejecución nueva con error ⇒ aviso en pantalla (antes que el Telegram).
- `/revisá [texto opcional]`: me manda "Ya probé lo que me dijiste, revisá
  estas ejecuciones: ids …" con las de desde el último `/revisá` o desde que
  empezó la sesión (cada sesión y cada `/clear` arrancan de cero), **nunca más
  de 2 h atrás**. Sin los crons que salieron bien; los sub-workflows sí, porque
  el Cerebro es uno. Voy directo por id, sin buscar.
  (10/10: la primera prueba mandó 154 ejecuciones porque la marca solo se
  ponía si no había una y había quedado de ~24 h antes; arreglado.)
  (11/10: en esa misma lista las horas no traían fecha y la 13576 de hoy
  parecía caer en medio de las de ayer. Arreglado el 11/10: el script antepone
  `dd/mm` a toda hora que no es de hoy, en las horas y en el "desde", con la
  misma zona horaria local para los dos.)

## Mod 4a — Reloj del caché de OpenAI (próxima conversación)

Fila nueva en `tablero-modelos`: cuenta regresiva de 30 min desde el último
mensaje de prueba al bot (la hora sale de la última ejecución del flujo de
entrada, con el script del mod 2). Verde con más de 10 min, amarillo con menos,
rojo vencido. Base: el ~90 % del gasto de las pruebas es volver a escribir el
caché (`today's plan/reduccion-tokens-openai.md`); probar dentro de la ventana
lo abarata.

## Mods 4b, 3 y 5 (después)

- **4b Medidor de gasto + modelo sugerido:** costo y % de contexto de la sesión
  (`session.measure`); según la etapa del tablero sugiere el modelo
  (Planeando → Opus, Probando/Monitoreando → Sonnet).
- **3 `/cerrar`:** actualiza el handoff como índice/bitácora, muestra lo que
  quedó sin commit y pide un OK para commitear; avisa si se hace `/clear` con
  cambios sin registrar.
- **5 Candado entre sesiones:** antes de editar, se fija si otra sesión abierta
  está tocando ese archivo y pregunta; frena siempre editar `flows/*.json` y
  publicar en n8n sin OK. Construido el 11/10 (ver paso 10 de "Próximos pasos").

## Tanda 2 (25/10): mods 6-10

Origen: pack "Claude Code Mods" de OpusJake (página + `claude-mods.pdf`), evaluado
el 25/10 contra los mods 1-5, el tablero y ccstatusline.

- **Entran:** 6 a 10 (tabla de arriba).
- **No entran:** Saver, Dashboard, barras de contexto/uso, token-weather (repiten
  ccstatusline), rama de git, `/recap`, replay-theater.
- **Por qué no el Saver:** manda los mensajes "fáciles" a Haiku en la sesión
  principal. Con la sesión en 80 mil tokens, Opus relee el caché por US$ 0,016 y
  Haiku tiene que guardarlo por US$ 0,016: ahorra ~1 centavo por mensaje. Además,
  Haiku tendría que respetar las reglas de AGENTS.md. Su tabla de 100 a 1 supone
  tareas sin caché.
- **Por qué sí subagentes (mod 10):** el ahorro grande no sale del modelo más barato.
  Sale de que el subagente no arrastra nuestra conversación. "Revisá 20 ejecuciones"
  con la sesión en 80 mil tokens: ~US$ 0,90 solo con Opus, ~US$ 0,08 con un
  subagente Haiku, ~US$ 0,50 con Sonnet (relee el caché al mismo precio que Opus).
  Sirve solo para mucha lectura con resultado controlable. Decidir, editar n8n o
  prompts y commitear siguen en Opus. Era la idea de "subagentes baratos" de la
  etapa C del plan de skills (01/10).
- **Precios** (por millón, 10/2026): Opus 5.5 4 / 20, caché leído 0,20, escrito 1 h 8;
  Sonnet 5.5 2 / 10, 0,20, 4; Haiku 5.5 0,10 / 0,50 (caché a confirmar).

Convenciones: las de los mods 1-5 (`~/.claude/mods/<mod>/`, `CLAUDE_CODE_PLUGIN_DIRS`,
modelo `candado-sesiones/`: `register.ts` + `logica.ts` pura + tests; todo hook con
`.catch` que deja pasar). Para iterar: skill `plugin-authoring` y su carpeta
`dev-mods`; al terminar, mover a `~/.claude/mods/`. Cada mod: `claude plugin validate`,
`tsc -p`, `claude plugin test`.

### Mod 6 — `aviso-turno`

- `turn.complete` en la sesión principal (`e.agentId` vacío), `reason === 'answer'` y
  `durationMs > 120 000` ⇒ `$.ui.notify("Terminó (X min): <primeras palabras>")`.
- Respaldo para la terminal de VS Code, que puede no mostrar la notificación común:
  notificación de Windows por PowerShell (sin instalar nada); si falla, `$.ui.toast`.
- No avisa en turnos cortados ni en los de subagentes. Umbral como constante.
- Prueba: algo que tarde > 2 min avisa; uno corto no.

### Mod 7 — `blast-radius`

- Bajar **solo** `claude-code/mods/blast-radius/` de `anthropics/claude-code-playground`
  (README, `hooks/blast-radius.mjs`, `hooks/hooks.json`, `.claude-plugin/plugin.json`)
  a una carpeta nueva y vacía del scratchpad. Leer todo el código y pasar
  `claude plugin validate` (líneas `hooks:` y `calls:`) antes de activarlo.
- Limpio ⇒ a `~/.claude/mods/blast-radius/`. Si algo no cierra (red, llamadas a
  modelos, aprobaciones solas) ⇒ rearmarlo propio: `tool.call` de Bash/PowerShell que
  detecta `rm -rf`, `Remove-Item -Recurse`, `git push --force`, `git reset --hard`,
  `git clean -fd`, `git checkout -- .`, muestra qué cambiaría y pregunta "Seguir / Cancelar".
- Chequear que no choque con el candado (los dos miran Bash).
- Prueba: `git reset --hard` en un repo de prueba del scratchpad ⇒ pregunta; "Cancelar" lo niega.

### Mod 8 — `sala-equipo` (Team Room)

- `/equipo`: panel con cada mensaje que esta sesión manda o recibe de otras (quién,
  primera línea, hora; lo nuevo arriba). Historial en `$.state` (no se pierde al recargar).
  Captura con `session.send` (salida) y `session.receive` con origen `peer` /
  `peer-send-message` (entrada).
- `/standup`: toma las sesiones vivas de `~/.claude/mods/.candados/*.json` (misma
  carpeta, no cerradas, latido < 3 min, no la propia) y le manda a cada una
  `$.session.send({ to: { sessionId } })` pidiendo una línea (qué terminó, qué sigue).
  Las respuestas aparecen en el panel. Solo a pedido, sin `/loop`.
- Nombres: ver si el API da el título de `/rename`. Si lo da, el panel y el candado lo
  usan (arregla el hallazgo del paso 10). Si no, el primer mensaje escrito por Dueño
  (`origin.kind === 'composer'`) que no sea el texto de `/seguir`.
- Prueba: dos sesiones con `/rename`, `/standup` desde una ⇒ la otra responde y se ve en `/equipo`.

### Mod 9 — Registro de costos por turno (en `tablero-modelos`)

- `turn.complete` ⇒ una fila en `~/.claude/mods/.costos/` (fuera del repo; un archivo por
  sesión si `$.fs` no tiene append): fecha-hora, sesión, `principal` o id del subagente,
  modelo, tokens (entrada, caché leído, caché escrito, salida), costo con los precios de
  arriba, duración.
- Prueba: después de 2-3 turnos, una fila por turno y el total parecido a "Gasto sesión"
  de ccstatusline.

### Mod 10 — Subagentes de lectura

- `.claude/agents/lector.md` (Haiku): extrae sin opinar (ejecuciones con
  `scripts/n8n_ejecuciones.py` / `n8n_executions`, búsquedas, conteos). Devuelve listas
  completas con evidencia (ids, `archivo:línea`, texto literal) y el total revisado.
- `.claude/agents/revisor.md` (Sonnet): compara (documentación contra n8n, plan contra lo
  construido) y devuelve diferencias con evidencia.
- Los dos **solo leen** (Read/Grep/Glob y MCP de lectura; nada de Edit/Write ni escritura
  en n8n/Supabase). Formato de salida fijo.
- Regla corta en AGENTS.md (vale como permiso por escrito de Dueño): cuándo delegar
  (mucha lectura y resultado controlable) y cuándo no (decidir, editar n8n o prompts,
  commitear, tareas chicas). Al recibir el informe controlo una muestra y cotejo el total.
- **Piloto medido con el mod 9:** 3 tareas reales (revisar ejecuciones después de una
  prueba, una auditoría de documentación contra n8n, una búsqueda en el repo), con y sin
  subagente. Criterio: encuentra lo mismo que Opus solo y cuesta menos. Si Haiku falla,
  `lector` con Sonnet; si fallan los dos, se descarta y se anota el porqué.

Orden: 6 → 9 → 7 → 8 → 10 (el piloto necesita el 9).

### Mod 11 — `/pasar` (encargo de contexto)

- **Por qué:** Dueño pide "qué falta" en una sesión y después elige una tarea. Si la
  trabaja ahí, arrastra todo el relevamiento en cada mensaje (más costo, menos foco). La
  tarea elegida conviene llevarla a una sesión limpia. El 28/10 se hizo con `/standup`,
  pero `/standup` es para estado, no para encargos: queda solo para eso.
- **Qué manda:** punteros, no copias. Archivo + sección del detalle, decisiones ya
  tomadas, temas relacionados y qué no tocar (misma regla que el handoff).
- **Quien recibe:** lee solo esos punteros, contesta en 2-3 líneas qué entendió y espera
  el OK de Dueño. No arranca sola.
- **Quien manda:** deja ese tema (que no lo trabajen dos sesiones).
- **Cómo:** comando en `sala-equipo`. Reusa `$.session.send({ to: { sessionId } })` y la
  lista de sesiones vivas de `/standup`; destino por el nombre de `/rename`; se ve en `/equipo`.
- **Alternativa sin mod:** puntero en el handoff + "leé el handoff, tema X". El mod solo
  ahorra ese paso; vale si se usa seguido. **Decisión de Dueño (28/10): comando slash**,
  porque con varias tareas a la vez habría que aclarar a qué marcador se refiere cada una.
- **Construido (28/10, uso 1)** en `~/.claude/mods/sala-equipo/` v0.2.0 (respaldo de la
  v0.1 en el scratchpad de la sesión). `/pasar <sesión> <tema>`: el mod resuelve el
  destino con `ListAgents` (nombre de `/rename`, puede llevar espacios; gana el más largo;
  dos iguales piden `nombre [ref]`; solo sesiones `interactive`) y le da a **Claude de la
  sesión que manda** un contexto oculto + el mensaje "Pasá a la sesión X el tema: …". Claude
  arma el encargo (punteros, decisiones, temas relacionados, qué no tocar), lo manda con
  `SendMessage` empezando por "Encargo de Dueño desde la sesión "yo": <tema>" y termina con
  las reglas fijas del receptor (leer solo los punteros, contestar 2-3 líneas en su
  conversación, esperar el OK, no editar). Por qué no lo manda el mod directo: los
  punteros solo los sabe la conversación. El receptor no necesita hook: las reglas viajan
  en el texto. Se ve en `/equipo` por el registro que ya existía. 8 tests ✅,
  `claude plugin validate` ✅, `tsc` ✅ (con `npx -y -p typescript@5 tsc -p`; `tsc` no está
  en el PATH). **Falta la prueba real** (carga al reiniciar o con la recarga del próximo
  turno): dos sesiones con `/rename`, `/pasar <nombre> tema X` ⇒ la otra resume y espera.
- **Agregado 31/10 (v0.3.0, 11 tests ✅, `plugin validate` ✅, `tsc` ✅):** (1) `@` con
  lista: hook `prompt.autocomplete` que, con el borrador `/pasar @…`, suma filas con las
  sesiones abiertas (prefijo del nombre, o una palabra suelta en cualquier parte; nombres
  con espacios; duplicados con `[ref]`) y la fila `@todas`; lista cacheada 5 s. El `@` es
  opcional al ejecutar. (2) `/pasar @todas <mensaje>`: el mod manda el mensaje tal cual a
  todas las sesiones abiertas (sobre "Mensaje de Dueño desde la sesión X" + "si te pide
  avisar, contestá con SendMessage a X"); sin Claude de por medio, sin punteros ni OK previo.
  Motivo: sesión repartidora (Sonnet) → varias de Opus, "cuando terminen avisenme; el commit
  único lo hago yo". El uso 2 ("terminé, commiteá vos") sigue sin comando propio: por ahora
  va en el texto. **Falta probar en real:** que el motor dispare `prompt.autocomplete`
  dentro de un `/comando` y que las filas no queden tapadas por las del `@archivo`.
- **Prueba:** dos sesiones con `/rename`, `/pasar <nombre> tema X` ⇒ la otra resume y
  espera, sin editar nada. Nueva: `/pasar @op` ⇒ lista; `/pasar @todas …` ⇒ llega a todas.
- **Segundo uso, "terminé" (agregado 28/10):** dos sesiones trabajan partes del mismo
  archivo y una sola commitea. La otra, al terminar, manda "terminé mi parte de
  `archivo`, commiteá vos"; la que recibe revisa el diff y hace un único commit con las
  dos partes. Por qué: git commitea archivos enteros, no partes; si commitean las dos,
  una se lleva lo de la otra o sube algo a medias (pasó con `plan-mods.md` el 28/10).
  - Roce con el candado (mod 5): la que commitea tiene que poder marcar el archivo como
    compartido con la otra sesión; si no, el candado frena a la segunda. Se libera al commitear.
  - Roce con `/cerrar` (mod 3): la que no commitea cierra sin commit; en la que
    commitea, `/cerrar` espera el "terminé" de la otra o pregunta antes de commitear.
  - Preferir repartir por archivos; mismo archivo solo con secciones bien separadas
    (cada edición de una obliga a la otra a releer: no rompe, pero es fricción).
  - Prueba: dos sesiones editan secciones distintas de un archivo del scratchpad; la
    segunda manda "terminé" ⇒ la primera hace un solo commit con las dos partes.

### Mod 12 — Candado con espera automática (31/10, planificado con Dueño)

**Construido el 31/10 (v0.2.0)** en `~/.claude/mods/candado-sesiones/` (respaldo de la v0.1 en
el scratchpad de la sesión, `respaldo-candado-v0.1/`). `tsc` ✅, `claude plugin validate` ✅,
17 tests ✅ (9 nuevos). Carga al reiniciar Claude Code. **Falta la prueba real** (lista abajo).
Cómo quedó, con lo que se decidió construyendo:
- **Ya no pregunta nunca.** Se sacó la pregunta "¿lo edito igual?". La salida manual es
  `/candados forzar [archivo]` (sin archivo, suelta todo lo que esa sesión espera; vale hasta el `/clear`).
- **"Tomado" ahora exige que el dueño esté en medio de un turno** (`ocupada` en su archivo de
  `.candados/`, `turn.start`/`turn.complete`). Consecuencia directa de la decisión "A terminó =
  termina su turno": si A está quieta entre turnos, B edita sin esperar (antes preguntaba). Sesiones
  de la versión anterior sin el campo cuentan como ocupadas.
- **Mensajes con marca:** `[candado:espera]` (a A; su mod lo consume y muestra un toast, no
  despierta a su Claude) y `[candado:libre]` (a B; despierta a su Claude y saca la espera de su
  lista; si ya se había despertado por el respaldo, lo consume). Dos avisos de "libre" no despiertan dos veces.
- **Avisa en 3 momentos:** `turn.complete`, un Bash que dejó limpio algo (commit) y `session.end`
  (incluye `/clear`). Solo avisa de archivos que A había tomado y que no tiene tomados nadie más.
- **Respaldo:** el latido de B (60 s) revisa cada 3 min solo si tiene esperas; al pasar los 30 min
  se despierta con "sigue tomado, avisale a Dueño".
- **Espera cruzada: no se construyó detección.** Se resuelve sola porque cada negativa le dice a
  Claude que termine su respuesta, y al terminar el turno se libera lo suyo. Solo se trabaría si las
  dos siguen en turnos largos con otro trabajo; ahí manda el tope de 30 min.
- **Lo que no cubre (igual que antes):** Bash no se frena de antemano.
- **Pruebas reales pendientes** (2 terminales, archivo de prueba en el scratchpad, sin commitear):
  (1) A edita; B lo intenta ⇒ B no pregunta, queda anotada y A ve el toast. (2) A termina el turno ⇒
  B se despierta sola con el aviso. (3) Ídem con un commit de A en medio del turno. (4) Cerrar A ⇒
  B se despierta. (5) Ctrl+C a A ⇒ B se libera por el respaldo (≤ 3 min tras el latido muerto).
  (6) `/candados` muestra `⏳ espera …` y `/candados forzar` la suelta. (7) El latido sigue
  corriendo con la sesión quieta.

#### Diseño original (planificado)

- **Por qué:** hoy, si la sesión B quiere un archivo que A tiene sin commitear, el candado
  frena a B con una pregunta a Dueño ("¿lo edito igual?"). Dueño tiene que decidir cada vez.
  Idea de Dueño: mantener el aviso, pero que B le diga a A "avisame cuando termines", y
  que cuando A termine B reciba el aviso y edite sola.
- **Qué cambia en el candado (mod 5):** al detectar el choque ya **no pregunta**. B queda
  en lista de espera y Claude recibe la negativa con instrucciones. El resto del mod 5
  (reglas fijas de `flows/`, pregunta de publicar en n8n, `/candados`, Bash antes/después)
  queda como está.
- **Flujo:**
  1. Choque: el mod de B escribe en su archivo de `~/.claude/mods/.candados/<id>.json` un
     campo `esperando: [{ruta, de: <id de A>, desde}]` y niega el Edit/Write con: "Lo tiene
     la sesión A (nombre de `/rename`). Quedaste anotada: te aviso cuando termine. Terminá
     tu turno o seguí con otra cosa; no esperes con `sleep` ni lo cambies por Bash."
  2. Aviso a A: el mod de B manda `$.session.send({to:{sessionId:A}})` "B espera `<ruta>`
     (desde las HH:MM)". Se ve en `/equipo`. El mod de A lo **consume** (`session.receive`
     con `consumed`, como el truco del standup ocupada) y muestra un `toast`: no despierta a
     su Claude ni le gasta un turno. La liberación no depende de que A conteste.
  3. Detección, **primario = mensaje de A (corregido 31/10):** cuando A termina su turno
     (`turn.complete`) o su Bash commitea, el mod de A lee `.candados/`, busca las sesiones
     con un `esperando` apuntando a A y a cada una le manda `$.session.send` "`<ruta>`
     quedó libre". El mod de B lo recibe (`session.receive`) y despierta a su Claude con
     `$.prompt.submit`: "Releelo antes de editar: cambió." Instantáneo, sin revisar nada.
     **Respaldo = revisión de B**, solo mientras tenga `esperando` (sin esperas no hace
     nada) y cada 3 min, no cada 60 s: cubre lo que el mensaje no puede (A se cuelga o se
     cierra con Ctrl+C, otra sesión commitea el archivo, o el mensaje se pierde). 3 min =
     el plazo en que el latido de A se da por muerto, así que revisar más seguido no gana nada.
  4. B edita. Si A vuelve a tocar el archivo, el mismo candado frena a A y A queda en espera.
- **Cuándo "A terminó" (decisión de Dueño 31/10):** lo primero que pase entre (a) A
  termina su turno (`turn.complete` del principal; el mod de A lo anota en su archivo de
  `.candados/`, p. ej. `ocupada: false`), (b) A commitea el archivo, (c) A se cierra o su
  latido lleva más de 3 min apagado. Por qué no solo el commit: puede tardar horas con B
  parada. Consecuencia aceptada: el archivo queda con lo de las dos partes sin commitear y
  quien commitee se lleva todo; lo cubre el uso 2 del mod 11 ("terminé, commiteá vos") y
  que Dueño suele commitear una sola sesión.
- **Casos borde (resolver al construir):**
  - **Espera cruzada** (A espera algo de B y B algo de A): el mod lo detecta mirando los
    `esperando` de las dos; no despierta a nadie y le avisa a Dueño con `$.ui.notify`.
  - **Tope de espera:** 30 min (constante). Pasado el tope despierta a B con "sigue
    ocupado" para que se lo cuente a Dueño.
  - **Fila:** si esperan varias, se despierta primero la que esperaba desde antes; las
    otras siguen esperando hasta que la primera termine su turno.
  - **Salida manual:** `/candados forzar <archivo>` agrega el archivo a `permitidos` (lo que
    hoy hace "Sí, editar igual"), para cuando Dueño sepa que A ya no lo necesita.
  - **Archivos fuera del repo** (memoria, mods): hoy cuentan 15 min desde la última edición;
    la espera se libera igual por (a)-(c) o por esos 15 min.
  - **Limitaciones heredadas:** Bash sigue sin poder frenarse de antemano; el cambio no las
    empeora.
- **Cómo:** modificar `~/.claude/mods/candado-sesiones/` (`logica.ts` pura + `register.ts`,
  con tests). Sumar `turn.complete` y el campo `esperando`/`ocupada` al formato de la sesión
  (`leerSesion` tiene que aceptar archivos viejos sin esos campos). Respaldar la versión
  actual antes. Sala-equipo no se toca: solo se aprovecha que ya registra los envíos.
- **Pruebas:** tests de `logica.ts` (cola, FIFO, ciclo, tope, archivo viejo sin campos),
  `claude plugin validate`, `tsc -p`, `claude plugin test`. **Prueba real, dos terminales:**
  (1) A edita un archivo de prueba del scratchpad sin commitear; B lo intenta ⇒ B queda
  en espera sin preguntar y A ve el toast. (2) A termina su turno ⇒ en ≤60 s B se despierta
  sola y edita. (3) A commitea ⇒ ídem. (4) Cerrar A con Ctrl+C ⇒ B se libera a los 3 min.
  (5) Cruce: A espera algo de B y B de A ⇒ nadie se despierta y avisa a Dueño. (6) Confirmar
  que el temporizador del latido sigue corriendo con la sesión quieta (hoy se vio andar, no
  medido).
- **Tamaño:** M (toca el formato compartido entre sesiones y tiene casos borde); conviene
  esfuerzo alto. Entra al orden del uso diario junto con el paso 15 (sin sesión dedicada
  solo para esto, salvo que Dueño la pida).

## Verificación

- `python scripts/n8n_ejecuciones.py --desde <hora>` coincide con lo que
  muestra n8n.
- Por mod: `claude plugin validate`, `tsc -p`, `claude plugin test` (al menos
  un test del comportamiento pedido).
- Prueba real: `/seguir` después de un `/clear` (que arranque solo y que mi
  respuesta use el orden del handoff); Dueño manda un mensaje al bot, el panel lo muestra en ≤15 s
  y `/revisá` me pasa los ids correctos.

## Próximos pasos

1. ✅ Mod 2 construido (10/10): `scripts/n8n_ejecuciones.py` probado contra
   n8n (2 s); mod en `ejecuciones-n8n/` con `/ejecuciones` y `/revisa` (sin
   tilde: los nombres de comando no llevan). 10/10: `/revisa` con el mismo
   arreglo de envío que `/seguir`; 10/10 noche: marca por sesión + tope 2 h +
   texto nuevo (5 tests ✅). Prueba real en el paso 4. Queda abierto lo de la
   fecha y la zona horaria en la lista (ver "Mod 2" arriba).
2. ✅ Mod 1 rearmado (10/10, v0.2 sin Haiku, ver arriba): la primera prueba
   real falló (el mensaje no llegaba nunca); arreglado el envío. Prueba real
   en el paso 4.
3. ✅ (10/10) Los tres mods (`tablero-modelos` incluido) viven ahora en
   `~/.claude/mods/<mod>/` y cargan en cualquier sesión por
   `CLAUDE_CODE_PLUGIN_DIRS` en el `env` de `~/.claude/settings.json`
   (separados por `;`). Antes cargaban solo porque el proceso de la terminal
   los tenía habilitados: al cerrarla se perdían. Probado con una sesión nueva
   en otro proceso: aparece la herramienta del tablero y ningún mod dio error de
   carga. **Desde ahora se editan en `~/.claude/mods/`.** Las copias viejas de
   `~/.claude/dev-mods/` se borraron el 11/10.
4. ✅ Prueba real (10/10): `/seguir` ✅, panel `/ejecuciones` ✅ y `/revisa` ✅
   (20:38: pasó solo 13579, 13580 y 13581, sin crons OK; los ids y los
   workflows coincidieron con n8n).
5. ✅ Mod 4a construido (10/10) dentro de `tablero-modelos`: fila "Caché del
   bot" debajo de los dos rectángulos, solo en este proyecto (donde está el
   script). Mide desde la última corrida del **Cerebro del agente** y no
   desde la Recepción, como decía el plan: la Recepción también corre con
   mensajes que filtra y no llegan al modelo; el Cerebro corre solo cuando se
   llama a OpenAI (sus sub-agentes cuelgan de él). Mira n8n cada 60 s
   (`n8n_ejecuciones.py --limite 1 --workflow-nombre "Cerebro del agente"`,
   opción nueva, ~0,5 s). Validación, tipos y 7 tests ✅. Límite: cada agente
   (Cerebro, Asesor, Stock) tiene su propio caché; un mensaje de paciente
   no renueva el del Asesor ni el de Stock. Prueba real ✅ (11/10, Dueño):
   mandó un mensaje al bot (Cerebro #13628, 18:43) y la fila pasó a
   "quedan 30 min".
6. ✅ Mod 3 construido (11/10) en `~/.claude/mods/cerrar-sesion/`, sumado a
   `CLAUDE_CODE_PLUGIN_DIRS`. Cómo funciona:
   - Anota cada archivo que edito o escribo (Edit/Write) en la conversación.
     Lo que cambio por Bash o en n8n/Supabase no queda anotado: el pedido me
     recuerda sumarlo.
   - `/cerrar [nota]`: corre `git status` y separa los archivos de esta
     conversación de los de otras sesiones (que **no** van al commit: las
     sesiones en paralelo comparten la carpeta). Me los pasa como contexto
     oculto con los pasos (handoff según AGENTS.md, "Próximos pasos" del
     plan, memoria, lista exacta del commit, OK de Dueño, `git add` archivo
     por archivo) y manda un mensaje corto con el mismo envío que `/seguir`.
   - `/clear` o `/exit` con archivos de esta conversación sin commitear: **el
     primero se frena** y avisa cuáles son; otro dentro de 1 min pasa igual.
     Si git falla, deja pasar (no traba nunca). Ctrl+C no se puede frenar.
   - Cada `/clear` borra la lista de archivos anotados.
   Validación, tipos y 5 tests ✅. Prueba real ✅ (11/10, hecha por Dueño):
   el commit `6ca1617` llevó solo los 3 archivos de esa conversación y dejó
   afuera `plan-mods.md`, que era de otra sesión; el handoff quedó como
   índice que apunta al plan.
7. ✅ (11/10) Fecha en las horas de `/revisa` y del panel (ver "Mod 2"):
   probado contra n8n, las de ayer salen con `10/10`.
8. 🟡 Mod 4b construido (11/10) dentro de `tablero-modelos` (`hooks/gasto.ts`).
   Es de **esta sesión de Claude Code**, no del bot (lo del bot es la fila
   "Caché del bot"). Fila debajo de la del bot:
   `Claude Code: US$ 3,46 · límite 5 h: 2 h 13 min restantes · caché 42 min (si vence +US$ 0,85)`
   ("Claude Code:" en naranja para no confundirla con la del bot; el
   contexto no se muestra porque ya está en la línea de estado, ccstatusline,
   que lo mide un poco distinto: 15,9 % contra 13 %. Cambios visuales del 11/10.)
   - Gasto, contexto y (con suscripción) cuándo se renueva la ventana de 5 h
     salen de `session.measure`, que el motor manda después de cada turno; el
     tiempo restante del límite se recalcula con el tic de 30 s.
   - **Caché de Claude (sumado el 11/10, idea "Cache Keeper" de un video):**
     dura 1 h desde el último pedido del hilo principal (5 min si la cuenta
     pasa a excedente: el mod no lo detecta). "Si vence" = tokens × (escribir
     1 h − leer): Opus 5.5 US$ 8 − 0,20 por millón; Sonnet 5.5 4 − 0,20; Fable
     5.1 20 − 0,25 (precios de la skill claude-api, 10/2026). Faltando 5 min,
     **un solo aviso** en pantalla ("si seguís, mandá algo; si no, /cerrar").
     Dueño eligió **solo avisar**: nada de renovarlo solo, porque gasta aunque
     no vuelva y suma mensajes a la conversación.
   - En vez del botón del video: con el contexto ≥ 70 % o el caché vencido
     suma "conviene /cerrar y /clear" (ya existen `/cerrar` y `/seguir`).
   - Si la etapa del rectángulo de Claude pide otro modelo, suma "para
     <etapa> conviene <modelo> (/model)": Planeando/Validando/Corrigiendo →
     Opus; Probando/Monitoreando/Documentando → Sonnet; Construyendo y el
     resto, nada (Claude construye solo lo S). Solo aviso: no cambia el modelo.
   Validación, tipos y 11 tests ✅. Prueba real: ✅ (22/10, lo confirmó
   Dueño) la fila aparece al abrir sesión con el caché, el tiempo y "si vence
   +US$ X", y en la etapa de pruebas sugiere Sonnet. **Falta solo:** dejarla
   quieta ~55 min y ver el aviso único antes de que venza el caché.
   **Cambio 11/10 (tarde): uso y límites pasan a la línea de estado.** Dueño
   pidió verlos en ccstatusline. Segunda línea de
   `~/.config/ccstatusline/settings.json` (respaldo de antes:
   `settings.backup-2026-10-11.json`), con widgets propios de ccstatusline que
   leen `rate_limits` de Claude Code:
   `Límite 5 h: queda 63% · se renueva en 2hr 12m | Semana: queda 88% · se renueva en 4d 15hr | Gasto sesión: $3.46`
   ("queda" = `invert` en `session-usage`/`weekly-usage`; el `session-usage`
   que estaba en la 1ª línea mostrando lo usado se movió acá). Del tablero se
   sacaron el gasto y el límite de 5 h para no repetir; la fila "Claude Code:"
   queda solo con el caché de Claude y las sugerencias. Tests (11) ✅.
9. Pendiente (11/10): Dueño ve en pantalla un "caché: none" que no sale del
   mod ni de ccstatusline (sus widgets: modelo, esfuerzo, contexto, uso de la
   sesión, tokens, estilo de salida, skills). Quedó en mandar captura.
   Además, `/cerrar` solo anota lo que edito con Edit/Write: lo que cambio
   con Bash (python, sed) le aparece como "de otra sesión" (pasó con
   `plan-mods.md` y `scripts/n8n_ejecuciones.py`).
10. 🟡 Mod 5 construido (11/10) en `~/.claude/mods/candado-sesiones/`, sumado
    a `CLAUDE_CODE_PLUGIN_DIRS` (carga al reiniciar Claude Code). Cómo funciona:
    - Cada sesión escribe su propio archivo en `~/.claude/mods/.candados/<id>.json`
      (no `$.store`: es un archivo por mod y dos procesos escribiéndolo a la vez se
      pisarían): qué archivos editó, cuándo, el primer mensaje de la conversación
      (para reconocerla) y un latido cada 60 s. Sin latido en 3 min se da por
      cerrada (Ctrl+C, cuelgue). Al terminar o con `/clear` suelta todo. Los
      archivos de más de 2 días se borran al arrancar.
    - **Cuándo un archivo está tomado:** otra sesión viva lo editó y sigue sin
      commitear (lo dice `git status`). Commiteado, queda libre. Fuera del repo
      (memoria, mods): tomado 15 min desde la última edición.
    - **Edit/Write/NotebookEdit sobre algo tomado:** te pregunta en pantalla
      ("lo está editando la sesión que arrancó 14:02 ("vamos con stock") desde las
      14:10 … ¿Lo edito igual?"). "No" (o cerrar la pregunta) ⇒ lo niega y me dice
      que no reintente ni lo cambie por Bash. "Sí" vale para ese archivo hasta el
      `/clear`.
    - **Bash:** no se puede saber antes qué toca. Compara `git status` antes y
      después: lo que quedó sucio se anota como de esta sesión, y si choca con
      otra sesión me lo avisa para que te lo diga.
    - **Reglas fijas:** `flows/*.json` se niega siempre (Edit/Write; por Bash no se
      puede frenar). `publish_workflow` de n8n-nativo pregunta siempre: "Sí,
      este", "Sí, y lo que siga (30 min)" (el OK por tanda) o "No".
    - `/candados`: lista las sesiones abiertas y sus archivos.
    - Si el mod falla por un error suyo, deja pasar (nunca traba).
    Validación, tipos y 7 tests ✅. **Falta la prueba real** (después de reiniciar):
    (a) en dos terminales, editar el mismo archivo sin commitear desde las dos ⇒
    la segunda pregunta; (b) `/candados` en las dos; (c) pedirme editar
    `flows/` ⇒ negado; (d) en la próxima tanda, la pregunta de publicar.
    Idea suelta: `/cerrar` podría leer este archivo de sesión para sumar lo que
    cambio por Bash (el problema del paso 9).
    **Falso positivo visto (25/10):** con dos sesiones abiertas, un Bash mío que
    no escribía en el repo (`probar.py`, ~45 s) disparó "este comando cambió
    archivos que otra sesión tiene sin commitear" por `actualizar-clinicas.md`
    y `-proceso.md`, que la otra sesión creó mientras mi comando corría. El
    mod le atribuye al Bash todo lo que cambia en el repo durante su duración;
    habría que descontar lo que ya figura como tomado por otra sesión.
    **(a) ✅ en uso real (25/10, ~00:00 UTC del 26):** con dos sesiones abiertas,
    un Edit mío sobre `firma-webhook-entrada.md` (sin commitear, editado por
    la otra) preguntó, Dueño dijo "No" y el Edit se negó con el mensaje de no
    reintentar ni pasar por Bash. **Hallazgo:** las dos sesiones arrancaron con
    el mismo texto de `/seguir` ("Retomamos. Arriba tenés el handoff…"), así
    que el "primer mensaje" no sirve para saber cuál es cuál. Mejor usar el
    primer mensaje que no venga de un mod, o el último pedido de Dueño.
11. Sigue: prueba real del 4b y del 5; con las dos, se archiva el plan.
12. ✅ (11/10) Fila "Claude Code:" fija en el tablero: ya no desaparece; antes del
    primer mensaje dice "caché: se arma con tu primer mensaje". La fila "Caché
    del bot" se apaga sola si hace más de 2 h que el Cerebro no corre. Tests (11) ✅.
    Carga al reiniciar Claude Code. Los rectángulos a veces no salen porque el
    tablero se oculta cuando Claude Code muestra una encuesta (`hasSurvey`); no
    depende del mod.
13. ✅ (25/10; `claude-mods.pdf` borrado por pedido de Dueño) Tanda 2 planificada con OK de Dueño (ver `## Tanda 2 (25/10): mods 6-10`).
    Se construye en una sesión nueva, en el orden 6 → 9 → 7 → 8 → 10. Antes de
    arrancar: preguntar a Dueño qué hacer con `claude-mods.pdf` (raíz, sin
    commitear, material de otra persona): moverlo fuera del repo o borrarlo; no
    commitearlo.
14. 🟡 (25/10, noche) Tanda 2 construida. Todo con `claude plugin validate`,
    `tsc -p` y `claude plugin test` en verde. Ninguno probado en uso real
    todavía.
    - **Mod 6 `aviso-turno`** (3 tests). La notificación común de Dueño es
      `terminal_bell` (solo la campana), así que el aviso que se ve es el de
      Windows: PowerShell con WinRT y el id de app de PowerShell, el texto por
      variable de entorno; si falla, `$.ui.toast`. Probado suelto el 25/10
      (salió sin error; falta que Dueño confirme que la vio).
    - **Mod 9** en `tablero-modelos` (`hooks/costos.ts`, 3 tests nuevos, 14 en
      total). Un CSV por sesión en `~/.claude/mods/.costos/`
      (`AAAA-MM-DD-<sesión>.csv`, `;` y coma decimal para Excel). Comando
      `/costos` con el total de la sesión (principal y subagentes). El caché
      escrito se cobra al precio de 1 h; si un subagente usa el de 5 min, el
      costo sale un poco alto. Precio de Haiku 5.5 del caché, supuesto.
    - **Mod 7 `blast-radius`: rearmado propio** (4 tests). El de Anthropic se
      leyó entero y está limpio (sin red, sin modelos, sin aprobar solo; si
      falla, niega). Pero en esta PC no anda: espera con `sleep`, que en
      Windows no existe, y mide con `bash`, que acá es el de WSL. Así negaría
      todo sin preguntar. El propio reusa su lógica (con la nota de Apache-2.0):
      pregunta con `$.ui.ask` "Cancelar / Seguir" (como el candado), mide con
      el bash de Git (`pwd -W` para rutas de Windows) y suma la herramienta
      PowerShell (`Remove-Item -Recurse` y sus alias, git). Sin migraciones
      (acá van por MCP). A propósito, **sin** `.catch` que deje pasar: si algo
      falla, niega. Scripts de medición probados a mano en un repo del
      scratchpad. Con el candado no choca: los dos envuelven el Bash y el
      candado ya trata el `deny`.
    - **Mod 8 `sala-equipo`** (3 tests). **Cambio de diseño:** `/standup` no lee
      `.candados/`. Usa `ListAgents` (`$.tool.call`), que da las sesiones vivas
      con el nombre de `/rename` y la dirección para escribirles. Le escribe solo
      a las `interactive` (no a las de la nube ni a las desconectadas). `[ref]`
      solo si el nombre se repite. `/equipo` es un panel con lo que sale
      (`session.send`) y lo que entra (`session.receive` de `peer`); al
      entrar, toast. El remitente sale del sobre (`from="…"`) si lo trae; sin
      probar cómo llega de verdad.
    - **Candado (hallazgo del paso 10):** guarda `nombre` (el de `/rename`, por
      `ListAgents`, como mucho cada 5 min, sin frenar el mensaje) y lo muestra
      en la pregunta y en `/candados`. El texto de `/seguir` ya no cuenta como
      tema. 8 tests.
    - **Mod 10:** `.claude/agents/lector.md` (Haiku) y `revisor.md` (Sonnet).
      Solo Read/Grep/Glob y MCP de lectura (n8n y el `supabase` de solo
      lectura; **sin Bash**, así que `lector` lee ejecuciones por
      `n8n_executions`, no por el script). Regla 3b en AGENTS.md, "Ahorro de
      contexto". El piloto queda pendiente: necesita el mod 9 andando.
    - **Falta para que carguen:** los mods 6-8 están en
      `~/.claude/dev-mods/a7ede505-0571-4663-ba48-39fe28d7f1bb/` (cargan en
      esta sesión solo si Dueño aceptó "Turn on the mods…"). El cambio del
      tablero y del candado está en `~/.claude/mods/` y carga al reiniciar.
      Para que los 3 nuevos carguen siempre: moverlos a `~/.claude/mods/` y
      sumarlos a `CLAUDE_CODE_PLUGIN_DIRS` en `~/.claude/settings.json`. El
      modo automático frenó esa edición (25/10). ✅ Hecho con OK de Dueño
      (25/10): los 3 en `~/.claude/mods/`, 8 mods en `CLAUDE_CODE_PLUGIN_DIRS`.
      Cargan al reiniciar. Guía de uso para Dueño: `guia-mods.md` (raíz).
    - **Pruebas reales** (después de reiniciar): (6) un turno de más de 2 min
      ⇒ notificación de Windows; uno corto no. (9) 2-3 turnos ⇒ una fila por
      turno en `.costos/` y `/costos` parecido a "Gasto sesión". (7)
      `git reset --hard` en `scratchpad/repo-prueba` ⇒ pregunta; "Cancelar" lo
      niega. (8) dos sesiones con `/rename`, `/standup` desde una ⇒ la otra
      contesta y se ve en `/equipo`. (Candado) la pregunta muestra el nombre.
      (10) piloto con 3 tareas reales, con y sin subagente.
    - **Pruebas reales (25/10, noche; Dueño activó los mods en esta sesión):**
      - Mod 7 ✅ a medias: `git reset --hard` en `repo-prueba` preguntó y con
        "Cancelar" se negó. Defecto: con `cd "$TEMP/…"` el mod no reemplazaba
        las variables y decía "no encontré la carpeta". Arreglado: el cd del
        bash de Git reemplaza solo `$VAR`/`${VAR}` (sin ejecutar `$(…)`;
        probado a mano). Falta verlo con la lista de lo que se pierde
        (`M a.md`): el mod se recarga recién al terminar el turno.
      - Mod 8 ✅: `/standup` llegó a las 2 sesiones abiertas
        (`agente-cl-nica-rosaio-89` y "conversación de prueba"), y las dos
        contestaron. Defecto: el sobre trae `from="uds:\\.\pipe\…"` y
        `from-name="<nombre>"`; el panel tomaba el `from`. Arreglado: primero
        `from-name` (test con el sobre real). Falta mirar `/equipo`.
    - **Pruebas reales (26/10):**
      - Mod 7 ✅: `reset --hard` en un repo con `M a.md` frenado; "Cancelar"
        lo negó ("tira los cambios sin commitear de 1 archivo").
      - Mod 6 ✅: llegó la notificación de Windows al terminar ese turno (largo
        porque esperó la respuesta de Dueño a la pregunta del 7).
      - Mod 9 ✅ (principal): `/costos` ⇒ "US$ 0,73 en 2 turnos". El CSV queda
        en `~/.claude/mods/.costos/<fecha>-<sesión>.csv` (no en `~/.claude/`).
        Subagentes sin probar: sale con el piloto del 10.
      - Mod 8: `/equipo` abre el panel, vacío ("sin mensajes entre sesiones
        todavía"). El panel no busca nada solo: muestra lo que entra después de
        un `/standup`. Mod 8 ✅: `/standup` desde la otra sesión ⇒ esta
        contestó, y el panel de la que pidió mostró `→ agente-cl-nica-rosaio-c5`
        y `← agente-cl-nica-rosaio-c5` (nombres, no el `uds:`). Para mirar: el
        pedido llegó firmado `…-1d` y después `ListAgents` mostró esa sesión
        como `plan-reunion-dentistas-salida`; si el `/rename` fue antes del
        `/standup`, el mod manda un nombre viejo (sin confirmar).
15. Sigue (26/10, decisión de Dueño: no se le dedican más sesiones; se cierra
    en el uso diario): (a) aviso de caché por vencer del 4b, cuando se dé;
    (b) casos (b)-(d) del candado (5), cuando se den; (c) piloto del 10 con 3
    tareas reales de mucha lectura (p. ej. revisar ejecuciones de n8n después
    de una prueba), cada una con y sin subagente, comparando con `/costos`;
    de paso se ve la parte de subagentes del 9; (d) confirmar con Dueño si el
    `/rename` fue antes o después del `/standup` (nombre viejo, paso 14). Con
    (a)-(c) hecho, se archiva el plan; `guia-mods.md` queda como referencia
    de Dueño.
    - Visto en el uso diario (26/10): `/standup` **no interrumpe** a una sesión
      en pleno turno. El mod solo manda el mensaje (`session.send`), sin
      cancelar nada. Con una sesión esperando a Codex en un `sleep` de Bash
      (8 min), el pedido apareció en su `/equipo` y el comando siguió; contestó
      recién al terminar esa espera. El standup tarda lo que tarde la tarea
      larga de la otra sesión; `✓ <nombre>` solo dice "entregado", no
      "contestó". Cierra la duda de si corta una ejecución.
    - Aclarado con Dueño (26/10): el mod 8 es solo el "escritorio del
      manager" del PDF (panel + pedir estados). Que las sesiones se pasen
      tareas viene de fábrica (`/rename` + `@nombre`, herramienta de
      mensajes) y no se construye. **La cadena fija de roles del PDF
      (prospector → outreach → manager) no entra:** casi cada etapa necesita
      el OK de Dueño, Codex y los subagentes ya hacen de segundo trabajador
      más barato, y dos sesiones sobre lo mismo chocan con el candado. Se usa
      puntual ("ya terminé, seguí vos"). Explicado en `guia-mods.md`,
      "Sesiones que se pasan tareas". Probado: un mensaje mandado con la
      herramienta (no con `/standup`) a la sesión "prueba" ⇒ contestó, y
      `/equipo` mostró `→ prueba` y `← prueba`. El panel ya ve esos envíos;
      no hay que tocar el mod.
    - **Standup con la sesión ocupada (26/10, pedido de Dueño):** antes
      contestaba recién al terminar el turno (hoy, ~7 min esperando a una
      sesión con Codex). Ahora el mod de la sesión que recibe anota en
      `$.state` (`ocupada`) cuándo empezó el turno (`turn.start`/`turn.complete`
      del principal) y qué herramienta corre (`tool.call`, con "esperando a
      Codex" si el comando lo lanza). Si llega un pedido de standup con la
      sesión ocupada, el mod contesta al instante con una línea ⏳ (tiempo
      ocupada, tablero de esa sesión, herramienta en curso) y lo consume
      (`consumed`: su Claude no lo ve, no contesta dos veces). Si el envío
      falla, el pedido pasa al Claude como antes. Libre: igual que antes.
      Validación, tipos y 6 tests OK; respaldo de la versión anterior en el
      scratchpad de la sesión. Prueba real: "prueba" corriendo un `ping` de
      90 s ⇒ en segundos llegó `⏳ ocupada hace menos de 1 min · ahora: Bash:
      Comando largo de prueba del standup …` firmado `from-plugin="sala-equipo"`.
      Sin probar: la parte del tablero (la sesión de prueba no lo había usado)
      y que el Claude de esa sesión no conteste después; salen en el uso diario.
      Nota: un `sleep`/`Start-Sleep` en primer plano lo frena el sistema y lo
      manda a segundo plano; ahí la sesión queda libre y contesta su Claude.
16. 🟡 (28/10) Mod 11, uso 1 `/pasar` construido (ver `### Mod 11`). **Falta:** prueba
    real con dos sesiones con `/rename` (carga al reiniciar). El uso 2 ("terminé,
    commiteá vos", con los roces del candado y de `/cerrar`) sigue sin construir: se
    hace solo si `/pasar` anda y se usa seguido. Agente elegido para construir: Sonnet
    5.5, esfuerzo medio (alcanza porque el diseño estaba decidido y se copió el patrón
    de `/standup`); el uso 2 pediría esfuerzo alto por tocar dos mods que ya andan.
17. 🟡 (08/11) Mod 1 rehecho (v0.3.0) y mod nuevo `/estado`, los dos en
    `~/.claude/mods/retomar-handoff/`. Pedido de Dueño: el panorama completo y el
    "ponerse a trabajar" estaban mezclados en `/seguir`; se separan. Validación y 9
    tests ✅; **falta la prueba real** (abrir una sesión y correr los tres usos).
    - `/estado`: solo lectura. Pasa el handoff entero y pide el resumen en 5 bloques
      (dónde estamos, qué traba, qué se delega, qué necesita atención de Dueño agrupado
      por Seguridad / Decisiones y OKs / Gestiones externas / Plata y servidor / lo
      demás, y recomendación de por dónde arrancar). El mod cuenta los pendientes de
      "De Dueño" y le pide a Claude cubrirlos todos (en el primer intento a mano
      faltaron seguridad y plata y servidor). Pasa la fecha de hoy y el próximo día
      hábil (lunes a viernes, no conoce feriados) para los pendientes con horario.
    - `/seguir` sin tema: pasa el handoff y pide solo las 3 cosas más importantes que
      Claude puede trabajar ya + lo delegable, y pregunta con cuál sigue. No repite
      el panorama.
    - `/seguir <tema>`: el mod busca el tema en los pendientes del handoff (frase
      completa, número o palabra), pasa los "Próximos pasos" de los planes de esos
      pendientes (tope 4; antes eran 8 planes siempre) y le pide a Claude abrir la
      sección indicada, correr `git status --short` para ver si otra sesión toca lo
      mismo, decir en una línea qué va a hacer y arrancar. Lo que necesita OK de
      Dueño lo sigue pidiendo.
    - Decisiones de Dueño (08/11): `/estado` y `/seguir` separados; arranque con una
      línea (no confirma antes); aviso de sesión en paralelo; el chequeo de MCPs de
      AGENTS.md queda aparte, no va en ninguno de los dos.
