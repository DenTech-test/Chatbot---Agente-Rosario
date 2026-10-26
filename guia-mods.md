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
| Candado entre sesiones | Una pregunta si una sesión quiere editar un archivo que otra tiene sin commitear (ahora con el nombre de `/rename`); siempre pregunta antes de publicar en n8n | "No" salvo que sepas que la otra sesión ya terminó con ese archivo. Publicar: "Sí, y lo que siga" vale como el OK por tanda |
| Registro de costos | Nada en pantalla: anota el costo de cada respuesta (mía y de los subagentes) en `~/.claude/mods/.costos/` | Nada. Para ver el total, `/costos` |
| Subagentes `lector` y `revisor` | A veces te digo "lo mando al lector/revisor" | Nada. Los lanzo yo cuando hay mucha lectura (revisar ejecuciones, comparar documentación con n8n); controlo lo que traen |
| Freno de `/clear` | Si hacés `/clear` con archivos sin commitear de esta conversación, se frena una vez y te avisa | Hacer `/cerrar` primero, o repetir `/clear` si no te importa |

## Los comandos (los escribís vos)

| Comando | Cuándo |
|---|---|
| `/seguir [tema]` | Después de cada `/clear` o al abrir una sesión nueva. Con tema si ya sabés qué querés ("con stock") |
| `/cerrar [nota]` | Al terminar una tarea, antes del `/clear`: actualizo el handoff y te pido el OK para commitear |
| `/revisa [nota]` | Después de mandarle mensajes de prueba al bot: me pasa los ids de las ejecuciones nuevas y voy directo a esas |
| `/ejecuciones` | Panel con las últimas ejecuciones de n8n (✅/❌). Abrilo mientras probás el bot |
| `/rename <nombre>` | **Al abrir cada sesión cuando vas a tener varias** ("stock", "seguridad"). Así el candado, `/standup` y `/equipo` las muestran por nombre |
| `/standup [nota]` | Con 2 o más sesiones abiertas, para saber en qué anda cada una sin ir ventana por ventana. Cada una contesta en una línea |
| `/equipo` | Panel con lo que se mandaron las sesiones (lo nuevo arriba). Abrilo antes o después de un `/standup` |
| `/candados` | Si el candado te frenó y querés ver qué sesión tiene qué archivo |
| `/costos` | Al cerrar una sesión larga, o para comparar una tarea hecha conmigo solo contra una con subagente |
| `/tablero-logo` | Cambia los dibujitos del tablero. Opcional |

## Un día normal

1. Abrís Claude Code → `/seguir` (y `/rename` si vas a abrir otra sesión).
2. Trabajamos. Si te vas mientras hago algo largo, te llega el aviso de Windows.
3. Probás el bot → `/revisa`.
4. Con varias sesiones: `/standup` y miramos `/equipo`.
5. Terminamos → `/cerrar` → `/clear` → `/seguir` para lo siguiente.

Yo no puedo escribir ninguno de estos comandos por vos. Si en algún momento
conviene uno, te lo digo.
