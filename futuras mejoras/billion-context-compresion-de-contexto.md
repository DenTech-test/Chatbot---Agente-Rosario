# billion-context: comprimir el contexto de Claude Code (idea, para más adelante)

> **Estado (2026-10-25):** evaluada por Claude con Dueño, leyendo el repo en
> GitHub sin descargar nada. **No se instala por ahora.** Se reabre con el
> panel web, si se cumplen las condiciones de `## Cuándo sí conviene`.

## La idea

Repo: https://github.com/ranxianglei/billion-context (licencia MIT con un
término extra de atribución). Promete sesiones de semanas o meses con un
contexto chico y hasta 5 veces menos tokens: a medida que la charla crece,
el modelo resume tramos viejos (`compress`) y los recupera si hace falta
(`decompress`, `search_context`).

## Cómo funciona de verdad

- **No es una skill:** es un programa (`bili`, Node 22 o más) que se pone en
  el medio de **todo** el tráfico entre Claude Code o Codex y la API del
  modelo (un proxy local en el puerto 8787).
- Con Claude Code agrega un hook `SessionStart`, un MCP y un bloque de
  configuración, y apaga la compactación propia (`DISABLE_AUTO_COMPACT=1`).
  Con Codex escribe un bloque en `~/.codex/config.toml`.
- **Se actualiza solo:** revisa npm al arrancar y cada 3 minutos, y un "aviso
  crítico" del autor puede forzar la instalación de cualquier versión. Las dos
  cosas se pueden apagar (`ACP_AUTO_UPDATE=0`, `BILI_ADVISORY_CHECK=0`).
- No anda en claude.ai ni en la app de escritorio, porque esas hablan directo
  con Anthropic.

## Por qué no ahora

Dos motivos. El primero alcanza solo.

1. **El diseño es riesgoso** (independiente de cómo trabajemos):
   - Por el proxy pasa todo lo que Claude lee, incluidos datos de pacientes
     de n8n y Supabase, y las credenciales.
   - Es de un solo autor, que puede empujar versiones solas a la PC.
   - Es muy nuevo: creado el 2026-08-06, unos 6.500 commits en menos de 3
     meses. El README dice "Early, expect rough edges", que `master` "puede
     estar roto en cualquier momento" y que la prueba con modelos reales
     todavía está pendiente (los 500 tests son simulados).
2. **Hoy casi no ahorraría:** trabajamos con una conversación por tarea
   (`/cerrar`, commit, `/clear`) y el handoff guarda la continuidad, así que
   no hay sesiones largas que comprimir. Además, resumir pierde detalle (no
   garantiza recuperar el texto exacto), y acá dependemos de ids,
   parámetros de nodos y `updatedAt` exactos. Tampoco está confirmado que
   funcione con la suscripción de Claude (los ejemplos usan clave de API).

## Cuándo sí conviene

Al arrancar el **panel web** (`futuras mejoras/panel-central.md`), donde
puede haber sesiones largas de código. Se reevalúa solo si se cumplen
**las tres** condiciones:

1. Hay sesiones largas de verdad, de las que se pagan releyendo el contexto
   (medirlo con `npx ccusage@latest blocks` antes de decidir).
2. El proyecto maduró: versión estable, auto-actualización apagable y
   apagada, y alguien de afuera midió el ahorro con modelos reales.
3. Funciona con la suscripción de Claude y con Codex logueado con ChatGPT
   sin tocar la configuración que ya tenemos.

## Qué revisar al reabrirlo

- Pasarlo antes por SkillSpector (`skills.md`), aunque no sea una skill: el
  hook y el MCP que agrega sí se pueden escanear.
- Que la Web UI y los endpoints de gestión (que no tienen contraseña) queden
  solo en `127.0.0.1`.
- Probarlo primero en una sesión sin datos reales (por ejemplo, la del panel
  web con datos de prueba) y comparar el consumo con y sin él.
