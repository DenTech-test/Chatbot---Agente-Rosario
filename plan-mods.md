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

## Los 5 mods y su estado

| # | Mod | Qué resuelve | Estado |
|---|---|---|---|
| 1 | `retomar-handoff` (`/seguir`) | Retomar después de `/clear` con lo justo, sin intermediarios | ✅ prueba real OK (10/10) |
| 2 | `ejecuciones-n8n` (panel + `/revisa`) | "Ya mandé, revisá las ejecuciones" con los ids exactos | ✅ prueba real OK (10/10) |
| 4a | Reloj del caché de OpenAI | Saber si conviene probar ya o esperar (el caché dura 30 min) | ✅ prueba real OK (11/10) |
| 4b | Medidor de gasto + modelo sugerido | Ver el costo de la sesión; menos `/model` a mano | 🟡 probado en pantalla (22/10); falta ver el aviso de caché por vencer |
| 3 | `cerrar-sesion` (`/cerrar`) | Cierre de sesión en un comando | ✅ prueba real OK (11/10) |
| 5 | Candado entre sesiones + reglas fijas | Que dos sesiones no pisen el mismo archivo | 🟡 construido, falta prueba real (11/10) |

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
