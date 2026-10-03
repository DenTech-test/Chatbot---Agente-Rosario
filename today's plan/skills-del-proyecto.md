# Skills del proyecto (arranca con el Council)

## Contexto
Dueño quiere sumar varias skills al proyecto para trabajar mejor. La primera
es un "council": una skill que somete una idea o una decisión a varias
perspectivas (a favor, en contra, desde cero, "¿y el lunes qué hago?") antes
de decidir. Sirve para las decisiones caras de revertir que hoy se toman con
una sola opinión, la de Claude.

Instalar no alcanza: cada skill tiene que tener un momento claro dentro del
flujo de trabajo de AGENTS.md, para que se use cuando corresponde y no se
pise con otra. Además, las skills y plugins que ya están instalados
(n8n-skills, prompt-improver, codex, researcher, think, self-healing…) se usan
a medias; el objetivo es aprovechar todas sus funciones.

Dueño va a pasar una lista con el resto de las skills. Se evalúan de a una,
con el mismo ciclo que el Council.

## Alcance

**Incluido:**
- Elegir, auditar, instalar y probar el Council.
- Crear `skills.md` (catálogo: qué hace cada skill y cuándo se usa en nuestro
  flujo), empezando por las ya instaladas.
- Nombrar cada skill en el paso del flujo de AGENTS.md donde se usa.
- El resto de la lista de Dueño, una por una.

**Explícitamente fuera de esta etapa:**
- Skills a nivel usuario (para todos los proyectos): este plan instala solo
  en el proyecto.
- El ciclo automático Claude + Codex (`Archivo/forma de trabajo/planes/2026-10-02-ciclo-automatico-de-trabajo.md`):
  es otra decisión, aunque el Council use Codex.

## Decisiones (con el porqué)

### 1. Dónde vive este plan
En `today's plan/skills-del-proyecto.md`, con un puntero en el handoff.

**Por qué**: el handoff es solo un índice; los planes viven en
`today's plan/`. Así "leé el handoff y sigamos" sigue llegando acá.

### 2. Instalación en el proyecto
Las skills van en `.claude/skills/` del repo.

**Por qué**: quedan versionadas en git (se ve qué cambió y se puede volver
atrás) y las tienen también las sesiones en la nube. No aparecen en otros
proyectos, que es lo que Dueño eligió.

### 3. Catálogo aparte: `skills.md`
Un archivo en la raíz con una tabla por skill: qué hace, cuándo usarla en
nuestro flujo y qué funciones no estamos usando. AGENTS.md lo nombra en el
"Mapa de carpetas" y, en cada paso del flujo, solo dice qué skill se usa ahí.
El catálogo de n8n-skills que hoy está en `REFERENCES.md` se mueve a
`skills.md` y en REFERENCES queda un puntero.

**Por qué**: AGENTS.md ya es largo y se carga en cada sesión; una tabla de
todas las skills lo haría crecer sin necesidad. Y tener el catálogo de
n8n-skills en dos lugares haría que uno quede viejo.

### 4. Qué Council: Council of High Intelligence
Se evaluaron 5 opciones:

| Opción | Qué es | Veredicto |
|---|---|---|
| **Council of High Intelligence** (0xNyk) — 4.5k ⭐, MIT, actualizado 28/09 | Skill con 18 personalidades y 3 modos (completo, rápido, duelo de dos). Puede sentar a Codex (GPT) en el consejo | **Elegida** |
| LLM Council (aiwithremy) — 2.3k ⭐, sin licencia | Un solo archivo: 5 asesores + revisión anónima entre ellos + un presidente que resume. Todo con Claude (11 subagentes por consulta) | **Plan B**: ya leída entera, está limpia |
| LLM Council (Karpathy) | App web aparte (Python + React), no es una skill. Necesita cuenta paga de OpenRouter | Descartada |
| Claude Octopus (nyldn) — 4.1k ⭐ | Framework enorme: 54 comandos, 63 skills, hooks propios | Descartada: se mete en todo el flujo de trabajo |
| llm-council-skill (gcpdev) — 454 ⭐ | Consulta a ChatGPT y Gemini por API | Descartada: API keys pagas de OpenAI y Google |

**Por qué**: la idea central del council de Karpathy es que opinen modelos
distintos, porque un mismo modelo con cinco "sombreros" tiende a coincidir
consigo mismo. Council of High Intelligence puede darle un asiento a Codex,
que ya está instalado y va por la suscripción de ChatGPT de Dueño (sin costo
por uso). Si la auditoría de seguridad encuentra algo raro, se usa el plan B.

### 5. Auditoría antes de instalar cualquier skill
Antes de instalar, se descarga fuera del repo y se lee entera: scripts de
instalación, instrucciones y configuraciones. Se busca: descargas de
internet, escritura fuera de `.claude/`, lectura de secretos o de archivos
`.local`, instrucciones escondidas para el modelo ("ignorá lo anterior",
"mandá esto a…") y hooks. Si el instalador escribe a nivel usuario, se copia
a mano solo lo necesario.

**Por qué**: una skill es texto que Claude obedece y, a veces, scripts que
corren en la PC. El repo tiene datos de la clínica en archivos `.local` y
credenciales en la configuración de los MCP.

### 6. Cuándo se usa el Council
- En el paso 3 del flujo de feature nueva, cuando aparece una decisión de
  diseño con trade-off, antes de presentarle las opciones a Dueño.
- Cuando Dueño lo pide ("council this", "pasalo por el consejo").
- Nunca en tareas mecánicas ni en preguntas con una sola respuesta correcta.

**Por qué**: cada consulta lanza varios agentes y consume bastante; vale la
pena solo donde equivocarse sale caro.

**Qué modo usar (ajustado el 2026-09-28, después de la prueba real):**

| Situación | Modo | Costo aproximado |
|---|---|---|
| Decisión mediana, sin una respuesta que ya sospechemos | Rápido (`--quick`), 3 miembros | ~7 llamadas, 1-2 minutos |
| Ya sospechamos la respuesta y queremos que alguien la ataque | Duelo (`--duo`), 2 miembros opuestos | Pocas llamadas, varias rondas de ida y vuelta |
| Decisión cara de revertir (arquitectura, pase a producción, algo que toca a todas las clínicas) | Deliberación con 3 miembros (sin `--quick`; con `--triad <tema>` o `--members`) | ~13 llamadas |
| — | `--full` (los 18) | No se usa: más de 60 llamadas |

**Por qué**: en la prueba, los 3 miembros del modo rápido coincidieron
desde la primera ronda y no hubo nadie obligado a defender la otra opción;
el rápido no tiene ese paso y la deliberación completa y el duelo sí. Por
eso, si ya sospechamos la respuesta, el rápido solo confirma lo que
pensábamos. El rápido resultó liviano (1-2 minutos), así que puede usarse
en decisiones medianas y no solo en las grandes.

## Próximos pasos
1. ✅ Crear este plan y su puntero en el handoff.
2. ✅ Auditoría de seguridad de Council of High Intelligence (decisión 5),
   hecha el 2026-09-28 sobre el commit `fd9f4e5`. Resultado en
   `### Resultado de la auditoría (2026-09-28)`, abajo.
3. ✅ Instalado el 2026-09-28 con los 4 ajustes: `.claude/skills/council/`
   (coordinador, `LICENSE`, script de detección, config de modelos) y las 18
   personalidades en `.claude/agents/`. El script de detección encuentra 2
   proveedores: Claude y Codex. Lo que apareció al probar Codex está en
   `### Hallazgos al instalar (2026-09-28)`, abajo.
   - ✅ Modelo de Codex cambiado a `gpt-5.5` (hallazgo 4).
   - ✅ Prueba en modo rápido hecha (ver `### Prueba real del consejo (2026-09-28)`).
4. ✅ Prueba real en modo rápido (2026-09-28) con la decisión del ciclo
   automático: funcionó con Codex; Dueño adoptó el veredicto (manual hasta
   tener DEV). El modo completo no se probó todavía: se prueba la próxima
   vez que haya una decisión grande, no hace falta forzarla.
5. ✅ Decisión 6 ajustada (2026-09-28): tabla de qué modo usar en cada caso.
6. ✅ `skills.md` creado (2026-09-28); el catálogo de n8n-skills salió de
   `REFERENCES.md` (queda un puntero); fila en el "Mapa de carpetas", en el
   historial y una línea en el paso 3 del flujo de feature nueva de
   AGENTS.md. **Hallazgo**: el catálogo viejo daba por instaladas 4 skills
   de n8n que no están (`n8n-error-handling`, `n8n-sub-workflows`,
   `n8n-ai-agents`, `n8n-binary-data`): el plugin 1.7.0 trae solo 7. Quedaron
   como candidatas en `skills.md`, `## Candidatas para evaluar (paso 7 del plan)`.
7. Resto de las skills, de a una: evaluar → auditar → instalar → integrar →
   fila en `skills.md`.
   - ✅ 2026-09-28: `n8n-error-handling`, `n8n-subworkflows`, `n8n-agents`,
     `n8n-binary-and-data` (repo del autor, commit `19cd793`) y `supabase` +
     `supabase-postgres-best-practices` (plugin oficial 0.1.15), leídas
     enteras y copiadas a `.claude/skills/`. Sin nada malicioso. **No** se
     instalaron los hooks ni los MCP que traen los dos plugins (el de n8n
     suma un MCP alojado en internet; el de Supabase, uno con el mismo nombre
     que el nuestro). Qué partes no aplican (escritura por MCP, CLI de
     Supabase, renombrar workflows): `skills.md`,
     `### Lo que no se aplica de estas skills (manda el proyecto)`.
   - ✅ 2026-09-28, primera lista de Dueño (4): **Claude Code Setup**
     instalada (`.claude/skills/claude-automation-recommender/`, oficial de
     Anthropic, solo lectura, leída entera); **claude-mem** y **Task
     Observer** descartadas; **Headroom** pasa a la tanda de consumo. Motivos
     en `skills.md`, al final de `## Candidatas para evaluar (paso 7 del plan)`.
     Criterio de Dueño desde acá: se instala solo lo que tenga un beneficio
     real para este sistema.
   - ✅ 2026-09-28, lista de consumo de Dueño (20): ninguna instalada; ver
     `### Etapa A — tanda de consumo evaluada (2026-09-28)`, abajo.
   - ✅ 2026-09-28: mejoras 1, 3, 4, 5 y 6 aplicadas; la 2 queda pendiente
     (ver la etapa A, abajo).
   - ✅ 2026-09-29, seguridad de la etapa A: Dueño trajo **Strix**. No se
     instala: queda en espera hasta DEV y el panel web. Motivos en
     `skills.md`, "Strix: por qué en espera". De ahí salió el pedido de un
     **plan de seguridad del sistema entero**, anotado en
     `today's plan/defensa-de-seguridad.md`,
     `## Ampliación pedida (2026-09-29): plan de seguridad del sistema entero`.
   - **👉 Próximo (retomar acá):** etapa B. Pendiente suelto: mejora 2.
8. Un commit por escalón.

### Hoja de ruta del resto del plan (Dueño, 2026-09-28)

Dueño definió el orden. Se hace de a una etapa:

- **A. Tanda de seguridad y reducción de tokens.** Dueño la propone. Entra
  **Headroom**, que se evalúa como **servicio** de reducción de tokens (un
  programa que se pone entre Claude Code y Anthropic), no como skill. Lo que
  ya se sabe de Headroom está en `skills.md`, `## Candidatas para evaluar
  (paso 7 del plan)`. Antes de evaluar la tanda se puede correr
  `claude-automation-recommender` sobre el proyecto para sumar candidatas.
> **B, C y D resueltas el 2026-10-02** en `today's plan/ciclo-de-trabajo.md`
> (etapas, quién hace cada una con qué modelo y con qué skills, y por qué).
> Lo que sigue abajo de B a D queda como historia.

- **B. Flujo de trabajo de Dueño.** Dueño cuenta cómo trabaja; los pasos ya
  los tiene definidos. Se escriben tal cual él los cuenta.
- **C. Quién hace cada paso y por qué.** Para cada paso de B: Claude o Codex,
  con qué modelo y el porqué. Cruzar con lo ya decidido en
  `Archivo/forma de trabajo/planes/2026-10-02-ciclo-automatico-de-trabajo.md` (manual hasta tener DEV).
  Idea a evaluar acá (2026-10-01, de Gentle AI): el modelo caro planifica y
  subagentes con modelo más barato (campo `model:` del subagente) hacen lo
  mecánico (documentar nodos, auditorías, recorrer ejecuciones). Gentle AI
  no se instala: AGENTS.md, handoff y memoria ya cubren lo mismo. Medir con
  `ccusage` antes y después. Evaluación completa en
  `reduccion-tokens-openai.md`, `## Evaluación de Gentle AI (2026-10-01)`.
- **D. Qué skill va en cada paso.** Con la lista de `skills.md`, ubicar cada
  skill en el paso de B donde se usa (y actualizar AGENTS.md donde haga falta).
- **E. Cómo se integra "jev" al flujo.** ✅ Aclarado el 2026-09-29: Jev
  (TypeSafe AI) no es una skill ni una herramienta de trabajo, es un modelo
  clasificador para el **sistema** (n8n). Se evaluó en el plan de OpenAI:
  `reduccion-tokens-openai.md`, `## Jev como clasificador (evaluado 2026-09-29)`.
  Esta etapa queda sin contenido propio.

### Etapa A — tanda de consumo evaluada (2026-09-28)

Dueño trajo una lista de 20 repos ("20 Claude repos to never hit your
limit"). Veredicto: **no se instala ninguno**. `ccusage` se usa sin
instalar y TOON pasa al plan de OpenAI. El motivo de cada uno está en
`skills.md`, "Descartadas de la tanda de consumo". No pasó por el consejo:
con la medición de abajo, ninguna tiene un trade-off real.

**Medición** (registros locales de Claude Code de este proyecto, 181
sesiones y subagentes, hasta el 28/09):

| Qué | Tokens | Peso |
|---|---|---|
| Releer el contexto en cada turno (lectura de caché) | 2.221 M | ~96 % |
| Escribir contexto nuevo en caché | 86 M | ~4 % |
| Salida de Claude | 14,5 M | <1 % |

De lo que entra por herramientas (~8,7 M, que después se relee en cada
turno): Read 54 %, `n8n_get_workflow` 18 %, Bash 8 %, `n8n_executions` 8 %,
`n8n_list_workflows` 3,5 %, Supabase 2 %.

**Conclusión**: el consumo no se va en lo que Claude escribe ni en la
terminal, sino en **conversaciones largas con archivos grandes adentro**.
Todo lo que entra se vuelve a leer en cada respuesta siguiente. Por eso las
herramientas que recortan la salida o la terminal mueven poco acá.

**Mejoras sin instalar nada** (propuestas, esperan el OK de Dueño):
1. **Leer los planes por sección, no enteros.** `control-de-stock.md` pesa
   230 KB (~57 mil tokens): leerlo entero una vez lo arrastra toda la
   sesión. Buscar el encabezado y leer solo ese tramo. Mismo criterio con el
   handoff (64 KB) y `documentacion-flujos.md` (58 KB).
2. **Archivar lo cerrado de `control-de-stock.md`** (pasos ya probados) en
   `Archivo/`, como se hizo con el handoff viejo.
3. **`n8n_get_workflow` en modo liviano** (`structure` o `minimal`) salvo
   cuando hace falta el detalle de un nodo, y `n8n_executions` con filtros.
4. **Una conversación por tarea** (`/clear` al cambiar de tema) y lecturas
   pesadas en subagentes, que devuelven solo el resumen.
5. **AGENTS.md** (37 KB, ~9 mil tokens) se carga en cada sesión: ver si
   secciones que se usan poco (archivar un flujo, cambios de estructura)
   pueden pasar a un archivo aparte que se lea solo cuando toca.
6. **Medir antes y después** con `npx ccusage blocks` (consumo por ventana
   de 5 horas).

**Aplicado (2026-09-28, OK de Dueño): 1, 3, 4, 5 y 6.**
- 1, 3, 4 y 6 son reglas nuevas en AGENTS.md, sección `## Ahorro de
  contexto`. El detalle de la 3 (qué modo usar en cada herramienta del MCP
  de n8n) está en `REFERENCES.md`, bullet "Leer liviano" de "Buenas
  prácticas de uso".
- 5: "Cómo documentar bien un workflow" pasó a
  `guías de escritura/1. nodes/como-documentar-workflows.md` y el
  procedimiento de "Archivar un flujo", a
  `guías de escritura/4. archivo/archivar-un-flujo.md`. AGENTS.md quedó en
  35,4 KB (antes 37,2 KB). Bajó poco porque la sección nueva de ahorro suma
  ~1,7 KB. Lo que más pesa ahora es la tabla del "Mapa de carpetas"; si hace
  falta seguir achicando, empezar por sus filas más largas (la de
  `plan maestro de mejora/` y la de `today's plan/latest.md`).
- **⏸️ Pendiente, para después (decisión de Dueño): mejora 2**, archivar lo
  cerrado de `control-de-stock.md`. Se posterga porque rehacer el archivo
  entero gastaría muchos tokens. Mientras tanto, la mejora 1 (leerlo por
  sección) evita lo peor.

**Medición de base** (`npx ccusage daily`, todos los proyectos de la PC,
precio de API como referencia aunque se use suscripción):

| Día | Tokens | Lectura de caché | Costo de referencia |
|---|---|---|---|
| 22/09 | 124,5 M | 98 % | US$ 39 |
| 23/09 | 125,6 M | 96 % | US$ 59 |
| 24/09 | 239,7 M | 98 % | US$ 78 |
| 25/09 | 56,9 M | 97 % | US$ 21 |
| 26/09 | 31,7 M | 97 % | US$ 17 |
| 28/09 | 71,3 M | 97 % | US$ 29 |

Para comparar: correr lo mismo en una o dos semanas y mirar tokens por día
de trabajo parecido (el 24/09 fue la operación de documentación, con muchos
subagentes; no es un día típico).

### Resultado de la auditoría (2026-09-28)

**Sin nada malicioso.** Sin descargas escondidas, sin caracteres invisibles,
sin instrucciones para mandar datos afuera ni para leer secretos. La única
llamada a internet es a NVIDIA, y solo si existe la variable
`NVIDIA_API_KEY` (no la tenemos). El instalador solo copia archivos.

Qué trae: el coordinador (`SKILL.md`), 18 personalidades (`agents/`), un
script que detecta qué modelos hay en la PC (`detect-providers.sh`: Codex,
Gemini, Ollama…) y configuraciones de modelos.

**4 ajustes al instalarlo en el proyecto:**
1. **Rutas**: todo apunta a `~/.claude/` (nivel usuario). Se copia a
   `.claude/skills/council/` y `.claude/agents/`, y se cambian las rutas del
   coordinador a las del proyecto.
2. **Codex en solo lectura**: el coordinador llama a Codex con
   `-c auto_approve=true`, que no es una opción real de la versión instalada
   (0.125.0). Se cambia a `codex exec --sandbox read-only --ephemeral`: Codex
   puede leer el repo para opinar, pero no puede tocar ni ejecutar nada.
3. **Modelo de Codex**: viene fijo en `gpt-5.4`. Se saca, para que use el
   modelo que Codex ya tiene configurado con la suscripción.
4. **Personalidades sin terminal**: las 18 traen permiso para correr
   comandos (`Bash`). Opinar no lo necesita; se deja solo leer y buscar
   (`Read`, `Grep`, `Glob`, `WebSearch`, `WebFetch`).

**Costo de uso** (para la decisión 6): el modo completo con 3 miembros son
~4 rondas × 3 + presidente ≈ 13 llamadas, más las de control si hay
demasiado acuerdo; con 18 miembros, más de 60. El modo rápido son 2 rondas
(≈ 7 llamadas con 3 miembros). Además, las 18 personalidades aparecen en la
lista de agentes de cada sesión (una línea cada una).

### Hallazgos al instalar (2026-09-28)

1. **El modelo configurado en Codex ya no anda.** `~/.codex/config.toml`
   dice `model = "gpt-5.4"`, y con la suscripción de ChatGPT hoy responde
   "The 'gpt-5.4' model is not supported when using Codex with a ChatGPT
   account". Probados: `gpt-5.5` ✅; `gpt-5.6`, `gpt-5.6-codex` y
   `gpt-5.5-codex` ❌. Esto rompe cualquier uso de Codex, no solo el
   Council (también `/codex:rescue`). Arreglo: cambiar esa línea a
   `model = "gpt-5.5"`. Es configuración de la PC, fuera del repo: la cambia
   Dueño o la cambio yo con su OK. El Council no fija modelo (ajuste 3), así
   que toma el cambio solo.
2. **La "í" de "clínica" en la ruta del repo.** Codex no puede mandar la
   ruta por su conexión rápida (websocket) y reintenta 5 veces antes de pasar
   a la normal. Funciona igual, pero cada llamada tarda unos segundos más.
   No se arregla desde acá (es un bug de Codex 0.125.0); se revisa si una
   versión nueva lo corrige. En el consejo se evita corriendo Codex desde una
   carpeta temporal (los miembros no necesitan el repo: reciben todo en el
   texto).
3. **Codex se colgaba esperando entrada.** Llamado desde Claude Code,
   `codex exec` se queda esperando más texto por la entrada estándar y no
   termina nunca (2 intentos de 4 y 3 minutos). Con `< /dev/null` responde
   en ~12 segundos. Corregido en el coordinador del consejo.
4. **Modelo de Codex**: cambiado a `gpt-5.5` en `~/.codex/config.toml` el
   2026-09-28, con el OK de Dueño.

### Prueba real del consejo (2026-09-28)

Decisión probada: adoptar ya el ciclo automático o esperar al pase a
producción. Modo rápido, terna `shipping`: Torvalds (vía Codex, GPT-5.5),
Musashi (peso 1.5×, porque la pregunta es de momento) y Feynman (Claude
Sonnet). Presidente: Claude Opus.

- **Resultado**: los 3 votaron "manual hasta producción" con confianza alta
  (3.5 de 3.5). Veredicto completo en la respuesta de esa sesión; si Dueño lo
  adopta, se pasa a `Archivo/forma de trabajo/planes/2026-10-02-ciclo-automatico-de-trabajo.md`.
- **Costo**: 6 llamadas de miembros (2 de Codex, 4 de Sonnet de ~15 mil
  tokens cada una) + 1 del presidente. Sin contar los reintentos por el
  cuelgue de Codex, tarda 1-2 minutos.
- **Adoptado por Dueño** (2026-09-28): manual hasta tener DEV. Quedó en
  `Archivo/forma de trabajo/planes/2026-10-02-ciclo-automatico-de-trabajo.md`, `## Decisión de Dueño (2026-09-28)`.
- **Abierto**: el consejo sugirió armar antes del 30/09 una planilla de
  tiempo y cuota por nodo armado a mano, para medir el beneficio del ciclo
  con números. Dueño todavía no dijo si la quiere.
- **Aprendizaje**: con los 3 de acuerdo desde la ronda 1, el modo rápido no
  tiene un paso que fuerce a alguien a defender la otra opción (el modo
  completo sí). Para decisiones donde ya sospechamos la respuesta, conviene
  el modo completo o el duelo (`--duo`).

## Verificación
- En una sesión nueva, la skill aparece en la lista y se dispara al pedir
  "council this".
- La prueba del paso 4 devuelve un veredicto con al menos una opinión de Codex.
- Ningún archivo nombra la sección de skills de `REFERENCES.md` que se movió
  (grep).
- El puntero del handoff encuentra el encabezado exacto de este plan.
