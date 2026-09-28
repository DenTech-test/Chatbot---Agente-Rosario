# Skills del proyecto

Catálogo de las skills que usamos: qué hace cada una, en qué momento de
nuestro flujo de trabajo (AGENTS.md) se usa y qué funciones todavía no
aprovechamos. AGENTS.md solo nombra la skill en el paso donde va; el detalle
vive acá. Plan que armó este catálogo: `today's plan/skills-del-proyecto.md`.

**Regla para sumar una skill**: evaluar → auditar (decisión 5 del plan:
leerla entera antes de instalar) → instalar en `.claude/skills/` del repo →
fila en este archivo → nombrarla en el paso de AGENTS.md donde se usa.

## Instaladas en el proyecto (`.claude/`)

| Skill | Qué hace | Cuándo se usa en nuestro flujo | Qué no usamos todavía |
|---|---|---|---|
| `council` (Council of High Intelligence) | Somete una decisión a varias "personalidades" (18 disponibles, en `.claude/agents/council-*.md`), una de ellas puede ser Codex (GPT-5.5), y un presidente resume el veredicto | Paso 3 del flujo de feature nueva, cuando hay una decisión con trade-off, **antes** de presentarle las opciones a Dueño. También cuando Dueño dice "council this" o "pasalo por el consejo". Nunca en tareas mecánicas ni en preguntas con una sola respuesta. **Qué modo**: `--quick` para decisiones medianas; `--duo` si ya sospechamos la respuesta y queremos que alguien la ataque; 3 miembros sin `--quick` (`--triad <tema>` o `--members`) para decisiones caras de revertir; `--full` nunca. El porqué, en la decisión 6 del plan | Deliberación completa con 3 miembros y `--duo` (solo se probó `--quick`) |

## Instaladas a nivel usuario (sirven en todos los proyectos)

### Trabajo general

| Skill | Qué hace | Cuándo se usa en nuestro flujo | Qué no usamos todavía |
|---|---|---|---|
| `prompt-improver` | Hook que evalúa cada pedido; si es vago, investiga y hace preguntas antes de actuar | Paso 1 de "Prompt Handling" (AGENTS.md): se dispara solo | — |
| `think` (comando `/think`) | Obliga a pensar el problema entero (opciones, riesgos, plan, "¿es demasiado?") y frena hasta que Dueño confirme el plan | Cuando Dueño la pide con `/think`, antes de una tarea de diseño | — |
| `researcher` | Investigación con varias fuentes web y síntesis | Paso 2 del flujo de feature nueva, cuando hace falta algo fuera de la documentación de n8n (ej. comparar integradores de WhatsApp) | — |
| `self-healing` | Guarda memoria, crea skills y ajusta el contexto del proyecto cuando nota patrones repetidos | Al cerrar una sesión con un aprendizaje nuevo, o cuando Dueño pide "acordate de esto" | Crear skills propias a partir de tareas repetidas |
| `create-skill` | Arma una skill o comando nuevo con buena estructura | Si alguna tarea del proyecto se repite igual varias veces (candidata: "leé el handoff y sigamos") | No se usó nunca |
| `scalability` | Guía para consultas, cachés y colas que aguanten carga | Diseño multi-clínica del pase a producción (`today's plan/pase-a-produccion.md`) | No se usó nunca |
| `codex:rescue` y compañía (plugin `codex`) | Le pasa una investigación o un arreglo a Codex (GPT-5.5, por la suscripción de ChatGPT de Dueño) | Segunda opinión en un diagnóstico trabado. El consejo también lo usa como miembro | La "revisión al terminar" (`codex:setup` la prende) |

### n8n (plugin `n8n-mcp-skills` 1.7.0, repo https://github.com/czlonkowski/n8n-skills)

Enseñan a usar bien las herramientas del MCP de n8n (`REFERENCES.md`, "Uso
del MCP de n8n"). Todas van en los pasos 2 y 3 del flujo de feature nueva y
en el paso 3 del flujo de debugging.

| Skill | Qué hace |
|---|---|
| `n8n-mcp-tools-expert` | Qué herramienta de `n8n-mcp` usar para cada tarea, formato correcto de `nodeType`, perfiles de validación. Se lee antes de la primera llamada al MCP de n8n |
| `n8n-workflow-patterns` | Los 5 patrones de arquitectura probados (webhook, API HTTP, base de datos, IA, tareas programadas) |
| `n8n-node-configuration` | Qué campos son obligatorios según la operación elegida de cada nodo |
| `n8n-validation-expert` | Cómo leer los errores y avisos de `validate_node`/`validate_workflow`, y cuáles son falsos positivos |
| `n8n-expression-syntax` | Sintaxis correcta de `{{ }}`, incluido que los datos del webhook viven bajo `$json.body` |
| `n8n-code-javascript` / `n8n-code-python` | Patrones correctos para los nodos Code (JS es la opción por defecto en el 95 % de los casos) |

## Candidatas para evaluar (paso 7 del plan)

| Skill | Por qué interesa | Estado |
|---|---|---|
| `n8n-error-handling` | Hacer que los fallos sean ruidosos y recuperables (salidas de error, `retryOnFail`). Justo el patrón de "error no capturado tira la respuesta" | **No instalada**: el catálogo viejo de `REFERENCES.md` la daba por instalada, pero el plugin 1.7.0 no la trae. Confirmar si existe en el repo del autor |
| `n8n-sub-workflows` | Diseño de sub-workflows reutilizables (el sistema entero es sub-workflows) | Igual que la anterior |
| `n8n-ai-agents` | Diseño de nodos `@n8n/n8n-nodes-langchain.*` (Cerebro, Asesor, Stock, Renegociación) | Igual que la anterior |
| `n8n-binary-data` | Archivos, audio e imágenes (`$binary` vs `$json`) | Igual que la anterior |
| `supabase` / `supabase-postgres-best-practices` (plugin oficial de Supabase) | Buenas prácticas de Postgres y RLS (aviso pendiente de `n8n_chat_histories`) | Descargado en la PC pero no aparece en las sesiones del proyecto |
| Resto de la lista de Dueño | — | Pendiente de que Dueño la pase |

Descartadas: `n8n-code-tool` (no usamos el nodo Custom Code Tool),
`n8n-multi-instance` (hoy hay una sola instancia; revisar cuando exista DEV),
`n8n-self-hosting` (es sobre operar el servidor, no sobre armar flujos).
