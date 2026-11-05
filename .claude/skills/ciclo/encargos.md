# Textos para lanzar a Codex y a los subagentes

Se copian tal cual y se completan los `<...>`. Cada texto se basta solo:
quien lo recibe no tiene la charla con Dueño.

## Cómo se lanza a Codex (todas las etapas)

Siempre desde la raíz del repo (así lee AGENTS.md), en segundo plano, con el
modelo, el esfuerzo y el sandbox escritos en la línea (no depender del
`config.toml`):

```
codex exec --skip-git-repo-check -m gpt-6.1-sol -c model_reasoning_effort="<esfuerzo>" -s <sandbox> -o "<scratchpad>/codex-<etapa>.md" "<texto>" < /dev/null > "<scratchpad>/codex-<etapa>.log" 2>&1
```

| Etapa | Esfuerzo | Sandbox | Por qué |
|---|---|---|---|
| 1 Revisión del plan (M y L) | `high` | `read-only` | Encontrar huecos pide profundidad |
| 2 Construir (M y L) | `medium` | `read-only` | Escribe solo por el MCP `n8n-nativo`, no en archivos. Con `medium` salieron los 3 pilotos sin diferencias |
| 3 Validar lo que construyó Claude (S de más de un parámetro, prompts) | `high` | `read-only` | Comparar nodo por nodo |
| 5 Monitorear | `medium` | `read-only` | Lectura de ejecuciones |
| 7 Documentar | `medium` | `workspace-write` | Escribe notas en el repo |

- **Modelo:** `gpt-6.1-sol` (decidido 2026-10-03; `gpt-5.5` sale de Codex el
  14/10). Si Codex falla un encargo, primero subir el esfuerzo; cambiar de
  modelo (`gpt-6-astra`) solo con un banco de prueba.
- **Sin el `< /dev/null`** se queda esperando entrada y nunca arranca.
- **Leer el resultado:** el archivo de `-o` (solo la respuesta final). El
  log es para cuando algo falla, y se lee con `tail`, nunca entero.
- **Quien construye no valida:** si construyó Codex, valida el subagente
  Sonnet; si construyó Claude, valida Codex.
- **Avance para el tablero de modelos (mod `tablero-modelos`):** al final de
  cada texto agregar `Antes de empezar cada paso, escribí un mensaje corto que
  empiece con PROGRESO k/N (k el paso que arrancás, N el total que estimaste).`
  Escribirla así, con letras: si lleva números, el tablero la toma como
  avance. El `-o` sigue llamándose `codex-<etapa>…`, porque de ahí sale la
  tarea ("Validando", "Construyendo"…).

## Revisión del plan (Codex) — M y L, etapa 1

```
Revisá en solo lectura el plan today's plan/<tema>.md contra los workflows
reales y AGENTS.md. No cambies ningún archivo. Para leer n8n usá el MCP
n8n-nativo (search_workflows, get_workflow_details, get_workflow_version);
n8n-mcp no está disponible en tu sesión. Prohibido llamar update_workflow y
create_workflow_from_code.
Buscá:
1. huecos del encargo: un parámetro sin valor, una conexión sin escribir, una
   rama que nadie dice qué hace;
2. contradicciones con el workflow real (nodos con otro nombre o tipo, o
   updatedAt distinto del encabezado);
3. patrones de auditoria nocturna/patrones.md que el diseño repite;
4. casos de prueba que faltan, sobre todo los de "lo que no se puede romper".
Devolvé una lista numerada: hallazgo, dónde está, por qué importa.
```

## Construir (Codex) — M y L, etapa 2

```
Sos el constructor de la etapa 2 del "Ciclo de trabajo" de AGENTS.md. Leé la
sección "Construir", sobre todo "Si sos Codex (constructor)", y seguila.

Encargo: today's plan/<tema>.md, sección "## Encargo para el constructor"
<o "## Ronda N">. Ejecutalo tal cual, sin rediseñar.

- Escribí solo por el MCP n8n-nativo (update_workflow sobre el borrador). No
  publiques ni ejecutes. n8n-mcp no está en tu sesión.
- Antes de escribir, leé el workflow y comprobá que updatedAt sea <valor del
  encabezado>. Si no coincide, no escribas nada y avisá.
- Rutas con números: setNodeParameter no las acepta; usá updateNodeParameters
  con todos los parámetros del nodo, cambiando solo lo pedido.
- No toques nada fuera del encargo ni credenciales. No borres nodos que el
  encargo no nombre.
- Al terminar, corré validate_workflow (n8n-nativo) sobre <ids> y pegá el
  resultado.

Tu respuesta termina con esta sección (o "Ninguna"):
## Decisiones fuera del encargo
- <qué decidiste> — <por qué: qué faltaba en el encargo>
```

## Validar (revisor) — etapa 3

**Si construyó Codex:** subagente `Explore`, `model: "sonnet"` (solo lectura).
**Si construyó Claude:** Codex, `high`, `read-only` (ver arriba). El texto es
el mismo.

```
Sos el revisor de la etapa 3 (Validar) del "Ciclo de trabajo" de AGENTS.md.
No construiste este cambio y no ejecutás nada: solo leés. No cambies archivos.

1. Leé el encargo en today's plan/<tema>.md, sección "<Encargo para el
   constructor | Ronda N>", y las "Decisiones fuera del encargo" del
   constructor.
2. Leé el BORRADOR actual de <workflow(s)> con n8n-nativo
   (get_workflow_details). Si el workflow es grande, compará en cambio los
   respaldos respaldos-n8n/<antes> y respaldos-n8n/<después> (el de después es
   el borrador). Para un prompt: el systemMessage del nodo <nombre> en esos
   dos respaldos.
3. Compará nodo por nodo (cada parámetro y setting del encargo) y conexión por
   conexión (cada línea de "Conexiones"). Mirá también que no haya cambios
   fuera del encargo.
4. Repasá auditoria nocturna/patrones.md y marcá cualquier patrón que el
   cambio repita.

Devolvé exactamente uno de estos dos:
- "Coincide" (y, si hay, los patrones que viste como riesgo), o
- una lista: | # | Qué dice el encargo | Qué hay en el borrador | Nodo/conexión |
No clasifiques gravedad ni origen: eso lo hace Claude.
```

## Monitorear (Codex) — etapa 5

Codex, `medium`, `read-only`, en segundo plano.

```
Sos el monitor de la etapa 5 del "Ciclo de trabajo" de AGENTS.md. Solo leés:
no cambies archivos ni nada en n8n.

Pruebas corridas desde: <AAAA-MM-DDTHH:MM:SSZ>.
Workflows a mirar: <nombre (id)>, más Cerebro del agente (5ap95dap1xBGUVTw)
y Recepción anterior (v0AU0ExcDt4flZK9). Ojo: el workflow "Cerebro del
agente" también reparte a los dentistas (If: ¿es dentista? → Call 'Asesor
dentista'); mirá por qué rama pasó cada ejecución antes de decir qué agente
contestó.
Casos: <lista: id, mensaje, qué se esperaba>.

Leé n8n por el MCP n8n-nativo; n8n-mcp no está en tu sesión. Citá solo ids
de ejecución que hayas leído.
1. search_workflow_executions de esos workflows desde la hora de inicio, con
   status error y también sin filtro.
2. Por cada caso, encontrá su ejecución y mirala con get_workflow_execution:
   includeData true, nodeNames con los nodos que importan para ese caso y
   truncateData 1. Nunca pidas todos los nodos. Para ver solo el error de una
   ejecución fallida, nodeNames ["__ninguno__"].
3. Lo que tiene que quedar en la base lo verifica Claude: no lo busques.
4. Anotá también las ejecuciones en error que no correspondan a ningún caso.

Devolvé solo el parte, una línea por caso:
- ✅ <caso> — ejec. <id>
- ❌ <caso> — ejec. <id>, nodo `<nombre>`: <qué pasó, con el dato>
y al final "Errores sueltos:" con los que no son de ningún caso (o "ninguno").
```

## Documentar (Codex) — etapa 7

Codex, `medium`, `workspace-write`. Claude revisa el diff (`git diff`) y corre
`python scripts/hooks/check_datos.py <archivos>` antes de seguir. En el diff
busca también texto perdido (rol, notas, historial): comparar contra n8n no lo
detecta, porque el porqué no está en n8n (03/11: 52 notas sin rol ni
advertencias, con los datos técnicos correctos).

```
Documentá los cambios de este trabajo según la regla "Documentación de
workflows" de AGENTS.md y las plantillas de guías de escritura/1. nodes/ y
guías de escritura/2. index/.

Trabajo: today's plan/<tema>.md (encargo y rondas). Workflows tocados:
<nombre (id)>.
1. Leé cada workflow real con n8n-nativo (get_workflow_details), no el plan:
   documentá lo que quedó publicado. Si un workflow es muy grande y solo
   cambió un nodo o el prompt, leé solo ese nodo y el updatedAt (n8n-nativo,
   search_workflows).
2. Notas de nodo en nodos/<grupo>/<workflow>/: las de los nodos cambiados o
   nuevos. Los nodos borrados pasan a _eliminados/ con git mv. En una nota
   que ya existe, cambiá solo lo que cambió: no la reescribas entera y
   conservá el rol, las advertencias y el historial que sigan vigentes.
3. index/ si cambiaron las conexiones o quién llama a quién.
4. project status/node-list-sistema.md: la fila de cada workflow, con el
   updatedAt nuevo.
Nada de datos reales: usá los marcadores de AGENTS.md ("Datos de la
clínica"). No cambies otros archivos (ni prompts, ni planes, ni AGENTS.md).
No hagas commit. Devolvé la lista de archivos tocados con una línea de qué
cambió en cada uno.
```
