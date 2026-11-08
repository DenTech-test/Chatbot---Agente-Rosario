# Guía corta de los mods de Claude Code

> Para Dueño: qué hace cada mod, si se dispara solo o lo usás vos, y cuándo.
> Detalle técnico y estado: `plan-mods.md`. Los mods viven en `~/.claude/mods/`
> y cargan al abrir Claude Code.

## Los que andan solos (no hacés nada)

| Mod | Qué vas a ver | Qué hacer |
|---|---|---|
| Tablero (arriba del prompt) | Qué estamos haciendo yo y Codex, el caché del bot y el de Claude | Nada. Si dice "conviene Sonnet/Opus", cambiá con `/model` si querés |
| Aviso de turno | Notificación de Windows "Terminó (X min): …" cuando una respuesta mía tardó más de 2 min | Volver a la ventana. Sirve con varias sesiones abiertas o si te vas a hacer otra cosa |
| Blast Radius | Una pregunta "Cancelar / Seguir" antes de un `rm -rf`, `Remove-Item -Recurse`, `git reset --hard`, `git clean`, `git checkout -- .` o `push --force`, con la lista de lo que se perdería | Leer la lista. Si no esperabas ese comando o borra algo que no querés, **Cancelar** |
| Candado entre sesiones | Si una sesión quiere editar un archivo que otra está editando en este momento, **ya no te pregunta**: queda en espera, la otra ve un aviso en pantalla, y cuando termina su turno, commitea o se cierra, la que esperaba recibe un mensaje y edita sola. Sigue preguntando antes de publicar en n8n | Nada. Si una sesión espera de más, `/candados` te muestra qué espera y `/candados forzar` la suelta. Publicar: "Sí, y lo que siga" vale como el OK por tanda |
| Registro de costos | Nada en pantalla: anota el costo de cada respuesta (mía y de los subagentes) en `~/.claude/mods/.costos/` | Nada. Para ver el total, `/costos` |
| Subagentes `lector` y `revisor` | A veces te digo "lo mando al lector/revisor" | Nada. Los lanzo yo cuando hay mucha lectura (revisar ejecuciones, comparar documentación con n8n); controlo lo que traen |
| Freno de `/clear` | Si hacés `/clear` con archivos sin commitear de esta conversación, se frena una vez y te avisa | Hacer `/cerrar` primero, o repetir `/clear` si no te importa |

## Los comandos (los escribís vos)

| Comando | Cuándo |
|---|---|
| `/estado` | Al abrir una sesión para ver el panorama sin escribir la pregunta: dónde estamos, qué traba, qué se puede delegar y qué necesita tu atención (agrupado). Solo informa y recomienda, no hace nada. Para leerlo, conviene una sesión barata (Sonnet) |
| `/seguir [tema]` | Para ponerse a trabajar, después de cada `/clear` o en una sesión nueva. **Con tema** ("con stock", "🟠 4"): carga el contexto de esa tarea, avisa si otra sesión toca lo mismo, dice en una línea qué va a hacer y arranca. **Sin tema**: te sugiere las 3 cosas más importantes y lo delegable, y te pregunta con cuál seguir |
| `/cerrar [nota]` | Al terminar una tarea, antes del `/clear`: actualizo el handoff y te pido el OK para commitear |
| `/revisa [nota]` | Después de mandarle mensajes de prueba al bot: me pasa los ids de las ejecuciones nuevas y voy directo a esas |
| `/ejecuciones` | Panel con las últimas ejecuciones de n8n (✅/❌). Abrilo mientras probás el bot |
| `/rename <nombre>` | **Al abrir cada sesión cuando vas a tener varias** ("stock", "seguridad"). Así el candado, `/standup` y `/equipo` las muestran por nombre |
| `/standup [nota]` | Con 2 o más sesiones abiertas, para saber en qué anda cada una sin ir ventana por ventana. Cada una contesta en una línea. Si una está en pleno trabajo (ej. esperando a Codex), contesta su mod al instante con una línea ⏳ (hace cuánto está ocupada, qué dice su tablero, qué comando corre) y su Claude no se entera |
| `/pasar @<sesión> <tema>` · `/pasar @todas <mensaje>` | Cuando en una sesión elegiste una tarea y conviene trabajarla en otra, limpia. Ej.: `/pasar @stock tema 42`. Al escribir `@` aparece la lista de sesiones abiertas para elegir sin errar el nombre (sin `@` también anda). `@todas` manda tu mensaje tal cual a todas las demás sesiones abiertas (sin punteros ni espera de OK; si les pide avisar, contestan a esta sesión). Para la sesión sola: el nombre es el del `/rename` (puede llevar espacios; con dos iguales, escribí `stock [aaaaaa]`). Yo armo el encargo con punteros (archivo y sección, decisiones tomadas, qué no tocar) y se lo mando; la otra sesión lo lee, te dice en 2-3 líneas qué entendió y **espera tu OK**. Esta sesión deja ese tema |
| `/equipo` | Panel con lo que se mandaron las sesiones (lo nuevo arriba). Abrilo antes o después de un `/standup` |
| `/candados` · `/candados forzar [archivo]` | Para ver qué sesión tiene qué archivo y qué espera cada una (⏳). `forzar` suelta lo que *esta* sesión espera (sin archivo: todo) cuando sabés que la otra ya no lo necesita; después decile a Claude que lo vuelva a intentar |
| `/costos` | Al cerrar una sesión larga, o para comparar una tarea hecha conmigo solo contra una con subagente |
| `/tablero-logo` | Cambia los dibujitos del tablero. Opcional |

## Un día normal

1. Abrís Claude Code → `/estado` si querés el panorama, o `/seguir` (con tema si ya sabés) para trabajar (y `/rename` si vas a abrir otra sesión).
2. Trabajamos. Si te vas mientras hago algo largo, te llega el aviso de Windows.
3. Probás el bot → `/revisa`.
4. Con varias sesiones: `/standup` y miramos `/equipo`.
5. Terminamos → `/cerrar` → `/clear` → `/seguir` para lo siguiente.

## Sesiones que se pasan tareas (no es un mod)

`/standup` y `/equipo` **no hacen que las sesiones trabajen juntas**: solo piden
estados y muestran lo que se mandaron. Lo que sí hace que se pasen trabajo viene
de fábrica en Claude Code y no hay que construir nada:

- Cada sesión con su `/rename`. Desde otra la nombrás con `@nombre` y el
  mensaje le llega (lo uso yo; vos solo me lo pedís).
- Ejemplo: a la sesión "stock" le decís "cuando publiques, avisale a
  @seguridad que ya puede revisar el workflow". Al terminar le escribo y la
  otra arranca sola cuando termina lo que estaba haciendo (no la corta).
- Los mensajes llevan texto, no archivos: lo que haya que pasar va en el repo
  (misma carpeta).
- Un mensaje de otra sesión **no aprueba nada**: los permisos y los OK para
  publicar te siguen llegando a vos en cada ventana.

Úsalo puntual, para avisar "ya terminé, seguí vos". No como una cadena fija de
roles (el ejemplo prospector → outreach → manager del PDF de OpusJake): acá
casi cada etapa necesita tu OK, Codex y los subagentes ya hacen de "segundo
trabajador" más barato, y dos sesiones sobre lo mismo chocan con el candado.

Yo no puedo escribir ninguno de estos comandos por vos. Si en algún momento
conviene uno, te lo digo.
