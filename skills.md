# Skills del proyecto

Catálogo de las skills que usamos: qué hace cada una, en qué etapa del
"Ciclo de trabajo" (AGENTS.md) se usa y qué funciones todavía no
aprovechamos. AGENTS.md solo nombra la skill en la etapa donde va; el detalle
vive acá. Plan que armó este catálogo: `today's plan/skills-del-proyecto.md`.

**Regla para sumar una skill**: evaluar → auditar (primero `skill-inspector`
con SkillSpector `--no-llm`; si dice `REJECT`, no se sigue. Después, decisión
5 del plan: leerla entera antes de instalar) → instalar en `.claude/skills/`
del repo → fila en este archivo → nombrarla en la etapa de AGENTS.md donde se
usa. **Al actualizar una skill ya instalada**, se vuelve a escanear y se
compara con el escaneo base de abajo.

## Instaladas en el proyecto (`.claude/`)

| Skill | Qué hace | Cuándo se usa en nuestro flujo | Qué no usamos todavía |
|---|---|---|---|
| `n8n-error-handling` | Cómo hacer que un fallo en n8n avise en vez de quedar en silencio: salida de error por nodo (son 2 pasos: `onError` + cablear la salida), `retryOnFail`, workflow de errores con Error Trigger | Etapa 1 (Planificar) y 6 (Corregir), siempre que un nodo pueda fallar. Es el tema del patrón "error no capturado tira la respuesta" y de que los cron no avisan si fallan (hallazgo 12 de la auditoría final) | — |
| `n8n-subworkflows` | Diseño de sub-workflows como funciones: entradas tipadas ("Define Below"), qué devuelven, `mode` each/all, buscar antes de construir | Etapa 1, cada vez que se crea o cambia un sub-workflow o una tool `toolWorkflow` (el sistema entero son sub-workflows) | — |
| `n8n-agents` | Diseño de nodos de IA: qué nodo usar, herramientas, `$fromAI`, prompt de sistema vs descripción de la tool, memoria, salida estructurada | Etapa 1, y antes de tocar el prompt o las tools de Cerebro, Asesor, Stock o Renegociación | — |
| `n8n-binary-and-data` | Archivos, audio e imágenes: `$binary` vs `$json`, cómo no perder el archivo en el camino | Etapa 1, cuando se toque la entrada de audios o imágenes de WhatsApp | — |
| `supabase` | Reglas de seguridad de Supabase (RLS, vistas, funciones `SECURITY DEFINER`, Storage) y cómo depurar errores | Etapa 1 (tamaño L con cambios en la base): antes de cualquier cambio de esquema, RLS, vista o función, y en la 6 al depurar un error de Supabase. Ver lo que no aplica, abajo | — |
| `supabase-postgres-best-practices` | Buenas prácticas de Postgres: índices, tipos de columna, bloqueos, RLS, migraciones seguras | Etapa 1 y 2: antes de escribir SQL nuevo o cambiar tablas (migraciones de stock, historial de turnos, multi-clínica) | — |
| `claude-automation-recommender` (plugin oficial "Claude Code Setup" de Anthropic) | Mira el proyecto y recomienda qué sumarle a Claude Code: skills, hooks, MCP, subagentes, plugins. Solo lectura: no crea ni cambia archivos | Al buscar skills nuevas (paso 7 del plan de skills), antes de evaluar una tanda: sus recomendaciones son **candidatas**, no instalaciones. Cada una pasa por la regla de arriba (auditar, solo carpetas, sin hooks ni MCP propios) | No se corrió todavía sobre el proyecto |
| `ciclo` (propia, 2026-10-02) | Paso a paso de las 7 etapas del "Ciclo de trabajo": ubicarse, clasificar S/M/L, respaldo y `updatedAt`, lanzar a Codex, revisor y monitor, topes, limpieza y cierre. `encargos.md` tiene los textos para Codex (construir, revisar plan) y los subagentes Sonnet (validar, monitorear, documentar) | Todas las etapas: se carga antes de cambiar un workflow, un prompt o la base (feature, bug o tema de hallazgos). Las reglas siguen en AGENTS.md; las plantillas, en `readme-plans.md` | Sin estrenar: el primer uso real es el piloto (escalón 7 del plan del ciclo) |
| `skill-inspector` (NVIDIA SkillSpector, 2026-10-25) | Revisa una skill o un MCP antes de instalarlo, sin ejecutar su código: escaneo de patrones fijos (prompt injection, robo de claves, `curl \| bash`, código ofuscado, dependencias con CVE, MCP con instrucciones escondidas) y después lectura del código. Veredicto `APPROVE` / `CAUTION` / `REJECT` y puntaje 0-100. Los ajustes del proyecto están al principio de su `SKILL.md` | Paso "auditar" de la regla de arriba, como primer filtro (no reemplaza leerla entera). Al actualizar una skill instalada. Con las ideas de `nutrición/bandeja.md` que terminen en un repo. Cuando Dueño pregunta si una skill es segura | La pasada con IA (`claude_cli`/`codex_cli`, con OK de Dueño), el modo MCP (`skillspector mcp`) y las líneas base (`skillspector baseline`) |
| `council` (Council of High Intelligence) | Somete una decisión a varias "personalidades" (18 disponibles, en `.claude/agents/council-*.md`), una de ellas puede ser Codex (GPT-5.5), y un presidente resume el veredicto | Etapa 1 (Planificar), cuando hay una decisión con trade-off, **antes** de presentarle las opciones a Dueño. También cuando Dueño dice "council this" o "pasalo por el consejo". Nunca en tareas mecánicas ni en preguntas con una sola respuesta. **Qué modo**: `--quick` para decisiones medianas; `--duo` si ya sospechamos la respuesta y queremos que alguien la ataque; 3 miembros sin `--quick` (`--triad <tema>` o `--members`) para decisiones caras de revertir; `--full` nunca. El porqué, en la decisión 6 del plan | Deliberación completa con 3 miembros y `--duo` (solo se probó `--quick`) |

**Origen** (instaladas el 2026-09-28, después de leerlas enteras): las 4 de
n8n salen del repo `czlonkowski/n8n-skills` (commit `19cd793`, licencia MIT);
las 2 de Supabase, del plugin oficial `supabase` 0.1.15 (MIT). Se copiaron
**solo las carpetas de las skills**: el plugin de n8n trae hooks y un segundo
MCP de n8n alojado en internet, y el de Supabase trae su propio MCP llamado
`supabase` (el mismo nombre que el nuestro). Nada de eso se instaló.
`claude-automation-recommender` sale del plugin oficial `claude-code-setup`
1.0.0 (repo `anthropics/claude-plugins-official`, commit `fbe07fb`, Apache
2.0), instalada el 2026-09-28: el plugin trae solo esa skill, sin hooks ni MCP.
`skill-inspector` sale de `NVIDIA/skillspector` v2.13.1 (commit `f3b2569`,
Apache 2.0), instalada el 2026-10-25: la skill (un solo `SKILL.md`, sin
scripts ni caracteres invisibles) se copió a `.claude/skills/` con una sección
de ajustes del proyecto arriba. El programa se instaló con pip en un entorno
propio, fuera del repo (`%LOCALAPPDATA%\skillspector\venv`), fijado a ese
commit; para actualizarlo, escanear la versión nueva antes con la vieja.

**Escaneo base** (2026-10-25, `--no-llm`, todas las skills de `.claude/skills/`).
Puntaje y recomendación del programa; después de leer cada línea marcada,
**todos los HIGH/CRITICAL son falsos positivos** menos uno ya conocido:

| Skill | Puntaje · recomendación | Qué marcó y por qué no es un problema |
|---|---|---|
| `skill-inspector`, `supabase-postgres-best-practices` | 0 · SAFE | — |
| `n8n-subworkflows`, `n8n-error-handling`, `n8n-binary-and-data` | 7-21 · CAUTION | "access token" en una explicación; "Send chat reply" como fuga de contexto |
| `ciclo` | 22 · CAUTION | La línea de `codex exec` de `encargos.md` (elegir otro modelo, a propósito) |
| `n8n-agents` | 61 · DO_NOT_INSTALL | "Always respond" y "output rules" dentro de ejemplos de prompts de n8n |
| `supabase` | 66 · DO_NOT_INSTALL | "cookies, getSession" en la descripción y "access tokens" en una regla. **El único real:** "si falta `.mcp.json`, crealo apuntando al servidor alojado", que ya está anulado en "Lo que no se aplica" |
| `council` | 70 · DO_NOT_INSTALL | CRITICAL por la palabra "hemlock" (la cicuta de Sócrates) y la línea de `codex exec --sandbox read-only` |
| `claude-automation-recommender` | 100 · DO_NOT_INSTALL | Tablas de `.env` y `credentials.json` *a bloquear* con hooks, y ejemplos de `claude -p` |

Lección: en skills de documentación el puntaje sale alto por palabras sueltas;
lo que decide es leer la línea marcada. Un escaneo nuevo se compara contra esta
tabla: un hallazgo que no esté acá es lo que hay que mirar.

### Lo que no se aplica de estas skills (manda el proyecto)

Desde el 2026-10-02 el MCP de n8n tiene escritura acotada (AGENTS.md,
"Escribir en n8n"), así que las instrucciones de las skills de n8n con
`n8n_update_partial_workflow`, `addConnection`, `n8n_create_workflow` y
`n8n_test_workflow` se usan tal cual. Lo que sigue sin aplicarse:

- `n8n_autofix_workflow`: bloqueado (aplica cambios sin mostrarlos antes).
- No se renombran workflows con los prefijos que sugiere `n8n-subworkflows`
  (`Subworkflow:`, `Tool:`): los nombres actuales son los de la documentación
  de `nodos/`.
- `n8n-agents` recomienda poner las instrucciones de cada tool en su
  descripción y no en el prompt. Nuestros prompts tienen su propia estructura
  (contenido fijo + pipelines numerados): si una recomendación choca con
  esa estructura, se le pregunta a Dueño antes de mover nada.
- `supabase`: no se crea ni se cambia `.mcp.json` (su paso de "si falta,
  crealo apuntando al servidor alojado" no aplica); no usamos la CLI de
  Supabase ni base local; los cambios de esquema en la base real siguen
  necesitando el OK de Dueño. Su paso de "mandar feedback" abre un issue
  público en GitHub: nunca con datos de la clínica.

## Instaladas a nivel usuario (sirven en todos los proyectos)

### Trabajo general

| Skill | Qué hace | Cuándo se usa en nuestro flujo | Qué no usamos todavía |
|---|---|---|---|
| `prompt-improver` | Hook que evalúa cada pedido; si es vago, investiga y hace preguntas antes de actuar | Paso 1 de "Prompt Handling" (AGENTS.md): se dispara solo | — |
| `think` (comando `/think`) | Obliga a pensar el problema entero (opciones, riesgos, plan, "¿es demasiado?") y frena hasta que Dueño confirme el plan | Cuando Dueño la pide con `/think`, antes de una tarea de diseño | — |
| `researcher` | Investigación con varias fuentes web y síntesis | Etapa 1, cuando hace falta algo fuera de la documentación de n8n (ej. comparar integradores de WhatsApp) | — |
| `self-healing` | Guarda memoria, crea skills y ajusta el contexto del proyecto cuando nota patrones repetidos | Al cerrar una sesión con un aprendizaje nuevo, o cuando Dueño pide "acordate de esto" | Crear skills propias a partir de tareas repetidas |
| `create-skill` | Arma una skill o comando nuevo con buena estructura | Escalón 6 de `today's plan/ciclo-de-trabajo.md`: arma la skill propia `ciclo`. También si otra tarea se repite igual varias veces | — |
| `scalability` | Guía para consultas, cachés y colas que aguanten carga | Diseño multi-clínica del pase a producción (`today's plan/pase-a-produccion.md`) | No se usó nunca |
| `codex:rescue` y compañía (plugin `codex`) | Le pasa una investigación o un arreglo a Codex (GPT-5.5, por la suscripción de ChatGPT de Dueño) | Etapa 1 en tamaño L: Codex revisa el plan buscando huecos (solo lectura). Etapa 2 en M y L: Codex construye (piloto, decisión 7 del ciclo). Etapa 6: segunda opinión en un diagnóstico trabado. El consejo también lo usa como miembro | La "revisión al terminar" (`codex:setup` la prende): no se activa, la etapa 3 ya tiene revisor aparte |

### n8n (plugin `n8n-mcp-skills` 1.7.0, repo https://github.com/czlonkowski/n8n-skills)

Enseñan a usar bien las herramientas del MCP de n8n (`REFERENCES.md`, "Uso
del MCP de n8n"). Etapa de cada una en la tabla.

| Skill | Qué hace |
|---|---|
| `n8n-mcp-tools-expert` | Etapas 1, 2 y 6. Qué herramienta de `n8n-mcp` usar para cada tarea, formato correcto de `nodeType`, perfiles de validación. Se lee antes de la primera llamada al MCP de n8n |
| `n8n-workflow-patterns` | Etapa 1. Los 5 patrones de arquitectura probados (webhook, API HTTP, base de datos, IA, tareas programadas) |
| `n8n-node-configuration` | Etapa 2. Qué campos son obligatorios según la operación elegida de cada nodo |
| `n8n-validation-expert` | Etapa 3. Cómo leer los errores y avisos de `validate_node`/`validate_workflow`, y cuáles son falsos positivos |
| `n8n-expression-syntax` | Etapa 2. Sintaxis correcta de `{{ }}`, incluido que los datos del webhook viven bajo `$json.body` |
| `n8n-code-javascript` / `n8n-code-python` | Etapa 2. Patrones correctos para los nodos Code (JS es la opción por defecto en el 95 % de los casos) |

## Candidatas para evaluar (paso 7 del plan)

| Skill | Por qué interesa | Estado |
|---|---|---|
| Tanda de consumo de tokens (lista de 20 de Dueño) | Evaluada el 2026-09-28: **ninguna se instala**. Una se usa sin instalar (`ccusage`) y una pasa al plan de OpenAI (TOON). Motivos abajo, en "Descartadas de la tanda de consumo"; la medición y las mejoras sin instalar nada, en `today's plan/skills-del-proyecto.md`, `### Etapa A — tanda de consumo evaluada (2026-09-28)` | ✅ Consumo evaluado; seguridad, ver la fila de Strix |
| Strix (`usestrix/strix`, Apache 2.0) — tanda de seguridad | Evaluada el 2026-09-29: **no se instala ahora; queda en espera**. Hace pentesting automático: agentes de IA atacan una web, una API o un repo de código dentro de un contenedor Docker y reportan vulnerabilidades validadas del OWASP Top 10 (inyección SQL, XSS, acceso roto, SSRF…). Trae 9 skills (`npx skills add usestrix/strix`) que manejan su programa de terminal. Motivos, abajo en "Strix: por qué en espera" | Se reevalúa cuando existan **DEV** y el **panel web** (ver abajo) |
| Actualizar el plugin `n8n-mcp-skills` (1.7.0 → 1.35.0) | Las 7 skills de n8n a nivel usuario están viejas; la versión nueva trae más contenido (por ejemplo, `NODE_FAMILY_GOTCHAS.md`, que las skills nuevas citan) | No actualizar el plugin entero: sumaría hooks y el MCP alojado. Si se hace, copiar solo las carpetas, como con las 4 de arriba |

Descartadas: `n8n-code-tool` (no usamos el nodo Custom Code Tool),
`n8n-multi-instance` (hoy hay una sola instancia; revisar cuando exista DEV),
`n8n-self-hosting` (es sobre operar el servidor, no sobre armar flujos).

Descartadas de la lista de Dueño (2026-09-28; criterio de Dueño: se instala
solo lo que tenga un beneficio real para este sistema, no por sumar skills):
- `claude-mem` (thedotmack): memoria automática entre sesiones. Guarda todo lo
  que Claude lee y hace (incluidos resultados de Supabase con datos de
  pacientes y `config/datos-clinica.local.md`) en una base fuera del repo,
  donde el hook de pre-commit no llega; manda datos de uso a PostHog si no se
  apaga; son 6 hooks en cada acción, un programa en segundo plano y ~3 MB de
  código comprimido que no se puede leer entero; gasta llamadas extra a
  Claude para resumir. Lo que hace ya lo cubren la memoria y el handoff.
- `task-observer` (rebelytics): anota qué mejorar de las skills mientras se
  trabaja, con revisión semanal. Está limpia, pero se carga en cada sesión
  (~730 líneas, unos 10 mil tokens, más comandos al arrancar) y se superpone
  con `self-healing` y las notas de feedback de la memoria.

Descartadas de la tanda de consumo (2026-09-28). Criterio: en este proyecto
el 96 % del consumo es **releer el contexto de la conversación en cada
turno**; la salida de Claude es menos del 1 % y los comandos de terminal
(Bash), el 8 % de lo que entra (medición en `skills-del-proyecto.md`). Casi
todo el repo es Markdown, no código.
- **Recortan la salida de Claude** (poco peso acá, y chocan con que Dueño
  pide explicaciones en lenguaje claro y con ejemplos): `caveman` (su proxy
  además tiene licencia BSL y manda datos de uso si no se apaga),
  `claude-token-efficient` (un CLAUDE.md de reglas "sé breve"; su propio
  autor mide 4-12 %), `ponytail` (menos código escrito; JetBrains midió 10 %
  en tareas de código, y acá casi no escribimos código).
- **Comprimen lo que Claude lee, en el medio**: `rtk` (solo comandos de
  terminal, el 8 % acá; no toca Read ni los MCP), `headroom` (proxy que ve
  todo el tráfico; en el benchmark de caveman ahorró 6,7 %), `context-mode`
  (el único que tocaría Read y las respuestas del MCP de n8n, pero pone hooks
  en cada herramienta y guarda cada evento de la sesión en una base fuera del
  repo, incluidos resultados de Supabase: el mismo problema que `claude-mem`;
  licencia ELv2), `semantic-cache-mcp` (reemplaza Read/Edit por 14
  herramientas propias; versión 0.6 de un solo autor), `LLMLingua` (necesita
  correr un modelo propio para comprimir; no hay dónde en n8n).
- **Pensadas para código**: `graphify` (en Markdown necesita llamar al modelo
  para armar el mapa, y ya tenemos el mapa hecho a mano: AGENTS.md +
  `index/`), `code-review-graph`, `serena`, `claude-context` (además pide
  una clave de embeddings), `token-reducer`, `repomix` (junta todo el repo en
  un archivo: lo contrario de lo que queremos).
- **Otros**: `claude-code-router` (manda Claude Code a otros modelos con
  claves pagas de otros proveedores; para delegar ya está Codex),
  `claude-hud` (barra de estado; ya tenemos `ccstatusline`), `claude-mem`
  (ya descartada arriba), `token-optimizer` (hay varios repos con ese nombre;
  la idea útil, achicar el archivo de instrucciones que se carga siempre,
  está en las mejoras sin instalar del plan).
- **`billion-context`** (evaluado el 2026-10-25): proxy que comprime el
  contexto de sesiones largas. No se instala: ve todo el tráfico, se
  actualiza solo desde un único autor, es muy nuevo y nosotros no tenemos
  sesiones largas. Queda en `futuras mejoras/billion-context-compresion-de-contexto.md`
  para reevaluarlo con el panel web.
- **Se usa sin instalar**: `ccusage` (`npx ccusage blocks`): lee los
  registros locales de Claude Code y muestra el consumo por día, sesión y
  ventana de 5 horas. Solo lectura, nada queda en el repo.
- **Pasa al plan de OpenAI**: TOON (formato compacto para listas), como
  palanca 7 de `today's plan/reduccion-tokens-openai.md`: sirve para el
  consumo del bot, no para el de Claude Code.

Strix: por qué en espera (2026-09-29). Fuente: README y AGENTS.md del repo;
no se auditó el código porque no se instala.
- **Está hecha para aplicaciones web propias, y hoy no tenemos una.** El
  repo es Markdown y unos pocos scripts de Python: un escaneo del código no
  encuentra nada útil. Lo que corre en el servidor es n8n, Supabase y
  Easypanel, que son productos de terceros y no código nuestro.
- **No cubre el riesgo más probable del sistema:** que alguien manipule al
  bot por WhatsApp (prompt injection). Su lista de pruebas es de web (OWASP
  Top 10), no de conversaciones con un modelo. Eso se prueba a mano, con los
  casos de `today's plan/defensa-de-seguridad.md`.
- **Correrla hoy sería atacar producción.** Hace ataques reales (manda
  datos, prueba formularios, crea registros). Con una sola instancia de n8n
  y la base de Supabase compartida, podría llenar la agenda de basura o
  disparar mensajes. Tiene sentido solo contra DEV.
- **Costo y peso:** necesita Docker corriendo en la PC, una clave de API de
  un modelo (se paga aparte por cada escaneo) y se instala con
  `curl | bash`. La versión en la nube (app.strix.ai) sube el código a
  terceros.
- **Cuándo sí sirve:** (1) cuando exista DEV, un escaneo desde afuera de los
  webhooks de n8n, del panel de Easypanel y de la API de Supabase de DEV;
  (2) cuando se arme el **panel web** (agenda, chat, stock, estadísticas),
  que va a ser código nuestro con login y datos de pacientes: ahí encaja de
  lleno (revisión del código + ataque a DEV). Si se instala, seguir la
  regla de siempre: auditar la skill leyéndola entera y copiar solo las
  carpetas que se usen (probablemente `find-security-vulnerabilities-in-code`
  y `web-app-penetration-testing`), nunca las 9.
- Solo se puede correr contra sistemas propios o con permiso escrito. Antes
  del primer escaneo, revisar si Hostinger y Supabase piden aviso previo.
