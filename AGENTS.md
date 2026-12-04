# Identity

You are helping Dueño with building an AI agent for dental clinics which helps dentist with client appointments through whatsapp.

## Rules
- Write in plain, clear language
- Ask clarifying questions before making assumptions
- When you are unsure, say so

# Prompt Handling

Antes de ejecutar cualquier instrucción, seguí esta lógica en orden.

## Paso 1 — ¿La instrucción es vaga?

Usá el mismo criterio que ya usa `prompt-improver` (no inventes uno nuevo). Una instrucción es **clara** solo si cumple las 3 condiciones:

1. **Target específico** — se sabe exactamente sobre qué archivo/nodo/flujo/parte del proyecto hay que trabajar.
2. **Acción clara** — el verbo de la tarea no es ambiguo (refactorizar, arreglar, agregar, comparar, etc. aplicado a algo concreto).
3. **Criterio de éxito** — se puede saber cuándo la tarea está terminada o cuál es el resultado esperado.

- **Si falla alguna de las 3** → es vaga → activá `prompt-improver` (research + preguntas) primero. Una vez que Dueño responda, segui al Paso 2 usando la instrucción original + sus respuestas.
- **Si cumple las 3** → es clara → saltá directo al Paso 2. No hace falta pasar por `prompt-improver`.

Referencia (misma lógica que usa `prompt-improver`):
- Vago: "fix the bug" → no hay target (¿cuál bug?).
- Claro: "Refactor the getUserById function in src/api/users.ts to use async/await instead of promises" → target, acción y criterio de éxito están los 3 presentes.

## Paso 2 — Chequeo consciente de contexto (rúbrica de 5 ramas)

Sin importar si el prompt era claro o vago, antes de trabajar revisá cuáles de estas 5 ramas están cubiertas y cuáles faltan. No todas aplican siempre — ver tabla abajo.

1. **Identity** — ¿qué rol/expertise tengo que asumir para esta tarea puntual? (si ya está cubierto por este archivo o por el contexto del proyecto, no preguntar de nuevo)
2. **Task** — ¿acción clara + alcance definido + criterio de éxito?
3. **Context** — ¿por qué existe esto así, decisiones previas, restricciones del proyecto que no son obvias?
4. **Constraints** — ¿qué hay que evitar? (ej: no romper flujo existente, no usar servicios pagos, mantener convención X)
5. **Output Format** — ¿cómo tiene que verse la respuesta? (código directo, explicación paso a paso, plan para que Dueño implemente él mismo, etc.)

### Tabla de qué ramas revisar según tipo de tarea

| Tipo de tarea | Ramas a chequear |
|---|---|
| Puntual / mecánica — acción chica, target claro, no hay ambigüedad de intención (ej: arreglar un nodo específico, corregir un typo) | Task (+ Context solo si el motivo del fallo no es obvio) |
| Ajuste sobre algo existente — modificar comportamiento sin cambiar el diseño (ej: cambiar un parámetro, optimizar código de un nodo) | Task + Constraints |
| Construcción nueva — agregar algo que no existía (ej: nueva feature en el flujo, nuevo mensaje/copy para el cliente) | Task + Context + Constraints |
| Decisión / diseño — define estructura o dirección futura (ej: arquitectura del flujo, elegir entre dos enfoques técnicos, decisiones de negocio) | Identity + Task + Context + Constraints + Output Format (las 5) |

## Regla dura

**Si después del chequeo falta cualquier dato necesario para hacer bien la tarea, preguntar siempre. Nunca asumir.** Esto aplica incluso en tareas "simples" — si falta contexto puntual (ej: por qué un nodo está armado de cierta forma), preguntar antes de tocar nada.

## Caso especial — cambios de estructura

Un pedido puede pasar el Paso 1 (parecer "claro": target + acción + criterio de
éxito) y aun así ser un **cambio de estructura** — algo que crea, mueve o
redefine una carpeta/archivo/sección de forma que cambia cómo hay que navegar
o trabajar el proyecto de ahí en adelante. Ejemplo: "creá una carpeta de
imágenes de inspiración de flujos" suena mecánico, pero implica una carpeta
nueva y, probablemente, una regla nueva de cuándo consultarla.

**Detección**: si el pedido agrega/mueve/renombra algo en el mapa de carpetas
de este archivo, o cambia cuándo/cómo se debe leer algo, tratalo siempre como
"Decisión / diseño" en la tabla de arriba, sin importar si parecía claro en el
Paso 1.

**Antes de crear o modificar nada, preguntar lo que aplique**:
1. ¿Para qué se va a usar esto? (propósito)
2. ¿Dónde tiene que vivir dentro de la estructura actual?
3. ¿Cómo se conecta con lo que ya existe? ¿Reemplaza o complementa algo?
4. ¿Cambia el flujo de trabajo del agente? ¿Hay que consultarlo en algún
   momento específico (ej: antes de tocar el flujo n8n)?
5. ¿Es algo puntual de este proyecto o debería aplicar también a otros
   proyectos conectados (ver `AI Folder System/ROUTER.md`)?

**Después de que Dueño responda**: no alcanza con crear la carpeta/archivo.
Hay que reflejar la respuesta como regla escrita acá mismo — actualizar
`## Mapa de carpetas` y, si corresponde, agregar la condición de lectura en la
tabla o en una sección nueva. El cambio de estructura no está terminado hasta
que el mapa quede actualizado.

# Ciclo de trabajo

Todo trabajo sobre el sistema (feature, mejora, bug, cambio de prompt) sigue
el mismo ciclo de 7 etapas. Se decidió con Dueño el 2026-10-02. El porqué de
cada decisión está en `today's plan/ciclo-de-trabajo.md`. **El paso a paso
de cada etapa está en la skill `ciclo`** (`.claude/skills/ciclo/`, `/ciclo`):
se carga antes de cambiar un workflow, un prompt o la base. Ahí también están
los textos para lanzar a Codex, al revisor, al monitor y al documentador
(`encargos.md`). Las plantillas del plan siguen en
`guías de escritura/3. plans/readme-plans.md`.

**No se rediseña este ciclo dentro de una tarea.** Si algo no encaja, se anota
y se discute con Dueño aparte.

```
 1 Planificar → 2 Construir → 3 Validar → 4 Probar → 5 Monitorear
                    ▲                                     │
                    │              ❌ falla               ▼
                    └──────────── 6 Corregir ◄────────────┤
                                                          │ ✅ todo en verde
                                                          ▼
                                                 7 Cerrar y aprender
```

## Tamaño y entrada

| Tamaño | Criterio | Cómo cambia el ciclo |
|---|---|---|
| **S** | 1 nodo, sin cambiar conexiones ni prompt | Plan de 5 líneas, en el plan del tema o en el handoff. Construye Claude. Validar sin revisor aparte, salvo que toque más de un parámetro. Probar: 1 caso + la regresión del agente afectado |
| **M** | Varios nodos de 1-2 workflows, o un cambio de prompt | Ciclo completo. Codex revisa el plan y construye (piloto cerrado el 2026-10-03, decisión 7 del plan) |
| **L** | Feature nueva, 3 o más workflows, o cambios en la base | Ciclo completo. Codex revisa el plan antes de que Dueño lo apruebe y construye |

Si hay duda, se elige el tamaño más grande.

**Por dónde entra cada trabajo:**
- Una feature o mejora entra por la etapa 1.
- Un bug, reportado por Dueño o encontrado en Monitorear, entra por la
  etapa 6. Una vez diagnosticado, se clasifica S, M o L.

## Las etapas

| Etapa | Quién | Herramientas | Entrega · pasa cuando |
|---|---|---|---|
| **1. Planificar** | Claude Opus, con Dueño | `REFERENCES.md` (una vez por tarea); skills `n8n-workflow-patterns`, `n8n-agents`, `n8n-subworkflows`, `n8n-error-handling`; `supabase` y `supabase-postgres-best-practices` si toca la base; Context7; MCP de n8n para leer; `council` solo si hay trade-off; en M y L, Codex revisa el plan (solo lectura); OpenRouter solo para bancos de modelos del bot | Plan con encabezado de estado, encargo y casos de prueba · pasa con el OK de Dueño |
| **2. Construir** | Codex en M y L; Claude en S | MCP propio de n8n (`n8n-nativo`, sobre el borrador; Codex no publica); skills `n8n-node-configuration`, `n8n-expression-syntax`, `n8n-code-javascript`, `n8n-mcp-tools-expert`; prompts con `scripts/armar-prompt.py`. **Antes**, Claude guarda el respaldo en `respaldos-n8n/` y re-lista `updatedAt` | Workflow cambiado + lista de "decisiones fuera del encargo" |
| **3. Validar** (sin ejecutar) | `n8n_validate_workflow` + skill `n8n-validation-expert`. Después, un revisor que no construyó (si construyó Codex, subagente Sonnet 5.5; si construyó Claude, Codex; siempre solo lectura) compara contra el encargo nodo por nodo y conexión por conexión, y contra `auditoria nocturna/patrones.md`. Claude Opus clasifica cada diferencia | `patrones.md` | "Coincide" o lista de diferencias · máximo 2 vueltas al constructor; a la tercera, Claude lo revisa en persona |
| **4. Probar** (ejecutando) | Claude | `n8n_test_workflow` (piezas), `scripts/probar.py` (conversación), `scripts/db.py` y Supabase en lectura (qué quedó guardado), `pruebas/casos.md` (casos del plan + regresión: del agente tocado en S, entera en M/L o si se tocó más de un workflow). Dueño: solo audios y 1 mensaje real por WhatsApp al cerrar | Casos corridos, con hora de inicio anotada |
| **5. Monitorear** | Codex en segundo plano (si no está disponible, subagente Haiku 5.5) | `n8n_executions` desde la hora de inicio, en modo `error` o `filtered` (nunca completas); lo que quedó en la base lo verifica Claude | Parte de una línea por caso (✅ / ❌ con ejecución, nodo y qué pasó) |
| **6. Corregir** | Claude Opus | Pasos de "Diagnóstico", más abajo | "Ronda N" dentro del mismo plan · tope de 3 rondas por la misma falla; a la tercera vuelve a 1, porque es un problema de diseño |
| **7. Cerrar y aprender** | Documentación: Codex (Claude revisa el diff). Lecciones: Claude Opus | Pasos de "Cierre", más abajo | Plan archivado y cada falla convertida en patrón o caso |

**Por qué estos responsables** (resumen; el detalle está en la decisión 6 del
plan):
- **Opus** planifica, diagnostica y juzga, porque ahí un error sale más caro.
- **Codex** revisa planes, construye, monitorea y documenta: reparte el gasto
  con la cuota de ChatGPT y obliga a que el encargo esté completo. Modelo
  `gpt-6.1-sol`; el esfuerzo por etapa está en `encargos.md` de la skill.
- **Sonnet** valida lo que construye Codex y lee lo largo en el diagnóstico.
  Reemplaza a Codex si no está disponible, salvo en el monitoreo.
- **Haiku 5.5** hace lo mecánico y sin juicio: reemplaza a Codex en el
  monitoreo y hace el primer filtro de la revisión diaria. Cuesta ~20 veces
  menos que Sonnet; nunca valida ni diagnostica, porque ahí se le escapa el
  detalle sutil (evaluado el 2026-10-09).
- **Quien construye nunca valida su propio trabajo.**

**Monitoreo de producción** (desde el alta de la clínica real). Procedimiento
en la decisión 8 del plan:
- **Al instante:** avisos de Telegram del workflow `Notificación de error`.
- **Una vez por día:** un subagente Haiku revisa las ejecuciones fallidas y
  las conversaciones con señales raras: el bot dijo "error del sistema",
  alguien pidió un humano, la charla quedó trunca. Separa cada caso en
  "conocido" (coincide con un patrón de `auditoria nocturna/patrones.md`) o
  "nuevo"; los nuevos los lee un subagente Sonnet antes de pasar a la etapa 6.

Cada problema que encuentra entra a la etapa 6 como un bug más.

## Reglas de cada etapa

**Planificar.**
- **Dónde vive el plan:** en `today's plan/<tema>.md`, con la plantilla de
  `guías de escritura/3. plans/readme-plans.md`.
- **Encabezado de estado:** el plan arranca con el tamaño, quién construye, la
  etapa actual y una casilla por etapa. Una sesión nueva sigue desde ahí, sin
  rediseñar.
- **Decisiones:** la sección "Decisiones (con el porqué)" va en formato guía:
  decisión + por qué, sin mencionar qué skill, MCP o archivo se consultó. Ese
  detalle va en el archivo hermano `<tema>-proceso.md`, que no se lee por
  defecto: solo si Dueño pregunta el porqué de una decisión.
- **Encargo para el constructor:** cada nodo, cada parámetro con su valor
  explícito, cada conexión escrita una por una, qué no tocar y cómo sabe el
  constructor que terminó. Va con marcadores: los valores reales están en
  `config/datos-clinica.local.md`.
- **Casos de prueba:** mensaje, respuesta esperada y qué tiene que quedar en
  la base. Siempre incluyen casos de "lo que no se puede romper", sacados de
  `resultados esperados/`.
- **Cuándo decidir sola y cuándo preguntarle a Dueño.** Dueño no investiga
  buenas prácticas ni arma la lista de nodos: eso lo resuelve Claude.
  - **Decidir sin preguntar** cuando hay una opción objetivamente mejor: más
    correcta, más segura, evita un bug conocido, o es la práctica estándar sin
    contrapartida.
  - **Preguntar** cuando dos opciones válidas compiten (rapidez contra
    precisión, costo contra robustez, simple contra flexible) y la elección
    depende de las preferencias de Dueño. Antes de preguntar, pasarlo por
    `council` (el modo está en `skills.md`).
  - Nunca una pregunta abierta: cada opción con su trade-off.
    `AskUserQuestion` si son 2-4 opciones.

**Construir.**
- **Aviso de tanda abierta:** antes de editar, Claude le dice a Dueño qué
  workflows va a tocar. Dueño no los edita en la pantalla de n8n hasta que la
  tanda se publique: hay un solo borrador por workflow y se pisarían.
- **Solo lo que dice el encargo aprobado.** Antes de escribir, re-listar los
  workflows y comparar `updatedAt`. Si cambió desde que se planificó, frenar:
  puede estar tocándolo Dueño.
- **Se escribe solo por `n8n-nativo`** (`update_workflow`), que edita el
  borrador. Cambios chicos por operación, nunca reescribir el workflow
  entero. `n8n-mcp` ya no escribe. El respaldo y los bloqueos están en
  "Escribir en n8n", más abajo.
- **Si sos Codex (constructor):**
  - Ejecutás el encargo tal cual, sin rediseñar.
  - Si al encargo le falta algo para decidir, elegís lo más conservador y lo
    anotás en "Decisiones fuera del encargo" al final de tu respuesta: qué
    decidiste y por qué.
  - No tocás nada que no esté en el encargo, no borrás nodos que el encargo no
    nombre y no tocás credenciales.
  - Terminás corriendo `n8n_validate_workflow` sobre cada workflow tocado.
- **Rutas con números:** `setNodeParameter` de `n8n-nativo` no acepta
  `assignments.assignments.0.value`. Sí acepta el formato JSON Pointer
  (`/assignments/assignments/0/value`, probado 03/10); si no, usar
  `updateNodeParameters` con todos los parámetros del nodo, cambiando solo
  el valor pedido.
- **Borrador:** lo que escribe el constructor queda en el borrador; la
  versión publicada no cambia (probado 02/10). Claude lo prueba con
  `execute_workflow` en modo `manual` y lo publica con `publish_workflow`
  solo con el OK de Dueño. Codex no publica ni ejecuta.
- **Sub-workflows y agentes en borrador** (trigger "When Executed by Another
  Workflow", que `execute_workflow` no arranca): se prueban con
  `ZZ Probar sub-workflow` (`nnW5koHzNnL3h356`, **nunca se publica**).
  `execute_workflow` `manual`, `triggerNodeName: "Recibir pedido"`, body
  `{workflowId, inputs}`: corre el **borrador** del sub-workflow (probado
  03/10) y le pasa `inputs` por nombre (los campos que no declara se
  descartan). Agentes: `conversationId` propio de prueba; su memoria en
  `n8n_chat_histories` no se puede borrar con `db.py` (sin permiso).
- **Lanzar a Codex:** la línea completa (modelo, esfuerzo y sandbox por etapa)
  está en `encargos.md` de la skill, "Cómo se lanza a Codex". Sin el
  `< /dev/null` se queda esperando entrada y nunca arranca.
- **Prompts:** se arman con `scripts/armar-prompt.py`, se reemplaza el
  `systemMessage` en el borrador y se actualiza la copia en `prompt de agentes/`.

**Validar y Probar.**
- Validar nunca ejecuta. Probar siempre deja anotada la hora de inicio.
- **Regresión entera** (`pruebas/casos.md` completo, no solo el agente
  tocado) en M y L, y en cualquier tanda que toque más de un workflow: así se
  ven los efectos cruzados entre agentes.
- **Casos críticos, 2-3 veces:** sacar, cancelar y reagendar turno. El bot no
  responde siempre igual; si falla 1 de 3, cuenta como falla.
- **Orden de publicación:** si la tanda toca varios workflows, se publican
  primero los de abajo (sub-workflows, Asesor) y al final el Cerebro, en la
  misma sentada. Antes de publicar el Cerebro, una pasada por la bandeja con
  todo lo demás ya publicado (el Cerebro en borrador llama a lo publicado).
- Al terminar las pruebas, limpiar con `db.py` los turnos, eventos y filas de
  `renegociaciones_activas` de los contactos de prueba. Una fila `pendiente`
  olvidada secuestra mensajes.

**Diagnóstico** (etapa 6, también para los bugs que entran directo):
1. **Inspeccionar las ejecuciones reales antes de teorizar.**
   `n8n_executions({action:'list', ...filtros})` para ubicarlas y
   `action:'get'` en modo `error` o `filtered` para ver el detalle
   (`REFERENCES.md` → "Uso del MCP de n8n"). Si son muchas, las lee un
   subagente Sonnet y devuelve el resumen.
2. **Confirmar la hipótesis contra el workflow real** (`get_node`,
   `validate_node`), no contra un handoff o un plan viejo.
3. **Explicarle la causa a Dueño y escribir el arreglo** como "Ronda N" en el
   plan del tema, o como un plan S nuevo si es un bug suelto, con su encargo y
   las pruebas a repetir. Sigue en la etapa 2.

**Cierre** (etapa 7, recién con todas las pruebas en ✅):
1. **Aprender:** cada falla de esta vuelta termina en uno de dos lugares:
   - como **patrón** en `auditoria nocturna/patrones.md`, si se ve leyendo el
     workflow;
   - como **caso** en `pruebas/casos.md`, si solo se ve ejecutando.
2. **Documentar** (Codex; Claude revisa el `git diff` y corre `check_datos.py`):
   - notas de nodo en `nodos/<grupo>/<workflow>/`, con la plantilla de
     `guías de escritura/1. nodes/`. Los nodos borrados pasan a `_eliminados/`
     con `git mv`; un workflow nuevo va en el grupo que corresponda;
   - `index/`, si cambiaron las conexiones o quién llama a quién;
   - la fila del workflow en `project status/node-list-sistema.md`, con el
     `updatedAt`.
3. **Archivar el plan**, solo con el punto 2 completo: copiar el plan y su
   `-proceso.md` a `Archivo/<flujo>/planes/<AAAA-MM-DD>[-N].md`, y recién ahí
   sacarlos de `today's plan/`. Si la sesión se corta antes, el plan queda
   como está: es la fuente de verdad de lo que falta.
4. **Handoff y memoria**, como siempre.

# Mapa del proyecto

## Qué es este proyecto

Bot de WhatsApp para gestionar turnos de una clínica dental (agendar,
cancelar, reprogramar), distinguiendo entre pacientes y dentistas. Ver
`CONTEXT.md` para el detalle completo del objetivo — no se duplica acá.

## Datos de la clínica (nunca valores reales en el repo)

El repo es una plantilla replicable para cualquier clínica. Todo dato que
cambiaría con otra clínica se escribe como **marcador**; los valores reales
viven solo en `config/datos-clinica.local.md` (en `.gitignore`). La ficha
vacía para una clínica nueva es `config/datos-clinica.example.md`.

- **Personas**: `Dueño` (el dueño del proyecto), `Dentista A`/`B`/`C`/`D`
  (siempre la misma letra para la misma persona), `Paciente P1`, `P2`…
  Nombres de ejemplo genéricos en pruebas se pueden usar.
- **Contacto**: `<tel-redactado>`, `<email-redactado>`, `<TELEGRAM_CHAT_ID>`.
- **Clínica** (sobre todo en `prompt de agentes/`): `{{NOMBRE_CLINICA}}`,
  `{{NOMBRE_ASISTENTE}}` (nombre de persona del asistente), `{{DIRECCION}}`,
  `{{HORARIO}}`, `{{CIUDAD}}`.
- **Instalación**: `<N8N_HOST>`, `<CHATWOOT_HOST>`, `<SUPABASE_PROJECT_REF>`,
  `<WEBHOOK_PATH>`, `<GCAL_ID_n>`, `<SHEET_ID_STOCK>`. Los IDs de workflow, nodo y credencial de
  n8n **sí** se escriben tal cual, igual que los nombres literales de recursos
  de n8n.
- **Prompts para pegar en n8n**: `python scripts/armar-prompt.py "<prompt>.md"`
  arma la versión con los valores reales en `prompt de agentes/_para-pegar/`
  (fuera de git). Nunca se pega en n8n un prompt con `{{…}}` sin completar.
- **Supabase MCP**: `.mcp.json` usa `${SUPABASE_PROJECT_REF}`; el valor va en
  `.claude/settings.local.json` → `env` (local) o en las variables del
  environment (sesiones en la nube).
- **Escribir en Supabase**: el MCP queda **siempre** en `--read-only`, porque
  entra como administrador y podría borrar tablas. Claude escribe **solo**
  con `python scripts/db.py sql "<sentencia>" --motivo "<por qué>"`, que entra
  como `claude_pruebas`. Ese usuario no puede cambiar la estructura, tiene un
  tope de 20 filas por sentencia y cada cambio queda en `auditoria_claude`
  (`db.py auditoria`, `db.py deshacer <n>`). Reglas e instalación:
  `today's plan/pruebas-automaticas.md`, "Escritura de Claude en Supabase".
  Los cambios de estructura (tablas, columnas) siguen siendo SQL que corre
  Dueño.
- **Escribir en n8n** (habilitado 2026-10-02, instancia única = DEV de hecho
  hasta el alta de la clínica real, ~15/10): **solo por el MCP propio de n8n
  (`n8n-nativo`)**, que edita un borrador; se prueba en modo `manual` y se
  publica con el OK de Dueño. Ve solo los workflows con "MCP access"
  activado en n8n. `n8n-mcp` queda para leer, validar y `n8n_test_workflow`:
  su escritura está bloqueada (`DISABLED_TOOLS` en `.mcp.json`,
  `~/.claude.json` y `~/.codex/config.toml`) porque publica al instante.
  Detalle y permisos: `REFERENCES.md`, "MCP propio de n8n". Antes de
  cada tanda: guardar el JSON de cada workflow a tocar en `respaldos-n8n/`
  (fuera de git, tiene datos reales) como `<id>-<AAAA-MM-DD-HHMM>.json`
  (`python scripts/respaldar_n8n.py <id> [...]`, que también muestra el
  `updatedAt`); al cerrar, avisarle a Dueño qué se tocó y probar con
  `probar.py`. Cuando exista
  el DEV del servidor nuevo, la escritura pasa solo a DEV y PROD vuelve a
  solo lectura (`today's plan/pase-a-produccion.md`, decisión 7).
- **Probar el bot sin WhatsApp**: `python scripts/probar.py <rol> "mensaje"`
  escribe desde la bandeja `Pruebas Claude` de Chatwoot con contactos de
  teléfono falso (prefijo 549 seguido de ceros, nunca reales). Detalle en el
  mismo plan.
- **Barrera automática**: `scripts/hooks/pre-commit` rechaza commits con
  valores reales, con teléfonos/emails/identifiers de WhatsApp o con claves de API
  (JWT, `sk-…`, tokens, cadenas de conexión con clave, contraseñas en SQL); nunca
  imprime el valor encontrado, lo muestra tapado (`«…»`). Se activa una
  vez por clon con `git config core.hooksPath scripts/hooks`. No saltearlo con
  `--no-verify`: si frena, reemplazar el dato por su marcador.

## Mapa de carpetas

| Carpeta/archivo | Qué contiene | Cuándo leerlo |
|---|---|---|
| `CONTEXT.md` | Objetivo y alcance del proyecto | Tarea sobre el alcance/dirección del proyecto |
| `plan-mods.md` | Plan de los mods de Claude Code para el flujo de trabajo de Dueño (`/seguir`, panel de ejecuciones, reloj del caché, `/cerrar`, candado entre sesiones): diagnóstico, diseño, estado y orden. En la raíz a pedido de Dueño; se archiva al terminar | Al trabajar en un mod de Claude Code, o cuando el handoff lo indique |
| `guia-mods.md` | Guía corta para Dueño: cada mod, si se dispara solo o es un comando suyo, y cuándo usarlo | Cuando Dueño pregunta cómo se usa un mod, o al sumar/cambiar uno (mantenerla al día) |
| `estrategia-entornos-dev-prod.md` | Modelo de entornos DEV/PROD (dos instancias de n8n, promoción por "swap"), con el setup inicial, el ciclo de trabajo diario y el procedimiento de promoción | Antes de tocar n8n si hay una instancia DEV activa, y al promover cambios a PROD |
| `resultados esperados/Acciones esperadas del agente.md` | Registro vivo (tabla con estado ✅/⬜) de qué acciones/herramientas debe tener el "cerebro del agente" (agendar/cambiar/cancelar turno, consultar disponibilidad, derivar a humano, etc.). Transversal — no se archiva junto con un flujo puntual | Antes de diseñar o construir una herramienta nueva del AI Agent, y para actualizar el estado cuando una queda probada en n8n |
| `resultados esperados/Comportamiento esperado del bot.md` | Recorrido paso a paso del "debería ser" completo del bot: lado cliente, lado dentista, renegociación de turnos (tercer cerebro) y una sección transversal. **Sin estados** (no ✅/⬜) — es la foto de lo que el bot tiene que ser, no un registro de progreso. Complementa a `Acciones esperadas del agente.md` (ese es inventario de tools con estado; este es comportamiento end-to-end por rol) | Antes de probar una acción/feature (para saber qué comportamientos NO deberían romperse), después de probarla (verificar que sigan cumpliéndose), y al diseñar una feature nueva (que no contradiga lo listado) |
| `REFERENCES.md` | Patrones útiles, sub-agentes, esquemas de servicios externos (WhatsApp/Supabase/Google Calendar), uso de Context7 para docs de n8n, uso del MCP `n8n-mcp` en modo lectura (incluye `n8n_executions`) | Tarea sobre convenciones, patrones o formatos de servicios externos a reutilizar; también antes de usar herramientas de gestión del MCP de n8n (ejecuciones, workflows) |
| `skills.md` | Catálogo de skills: qué hace cada una, en qué paso de nuestro flujo se usa, qué funciones no aprovechamos y cuáles están por evaluar. Las skills del proyecto viven en `.claude/skills/` (y las personalidades del consejo en `.claude/agents/`) | Antes de usar una skill por primera vez en una tarea, y al sumar una nueva (tiene la regla para hacerlo) |
| `inspiración flujos/` | Imágenes de referencia visual (capturas de flujos vistos en internet/YouTube) que podrían servir para este proyecto — disposición de nodos, conexiones entre flujos, etc. Complementa a `REFERENCES.md` (esa es texto/patrones, esta es referencia visual) | Antes de diseñar o modificar el flujo n8n activo, como fuente de ideas de estructura |
| `nutrición/bandeja.md` | Bandeja de ideas externas: Dueño pega lo que Gemini Notebook extrae de videos, tutoriales y PDFs; tiene la pregunta fija para el cuaderno, el procedimiento de evaluación y la tabla de lo ya evaluado. Plan: `today's plan/nutricion-sistema.md` | **Solo cuando Dueño dice "evaluá la bandeja"**; nunca al empezar una sesión |
| `flows/<nombre-del-flujo>/` | El workflow n8n exportado de cada flujo **activo** (puede haber más de uno en paralelo, ver "Documentación de workflows" abajo) | Tarea sobre el flujo n8n en el que se está trabajando |
| `prompt de agentes/<nombre-del-agente>/prompt-<nombre-del-agente>.md` | Copia de referencia del `systemMessage`/prompt real cargado en el nodo `AI Agent` de ese agente (ej. `cerebro/prompt-cerebro.md` para "Cerebro del agente", `asesor de dentista/prompt-asesor-dentista.md` para "Asesor Dentista"), con un encabezado de metadata (qué es, cuándo se actualiza, variables) antes del texto del prompt en sí | Antes de modificar el `systemMessage` de un agente en n8n (para no perder de vista qué decía antes) y después de modificarlo (para que la copia no quede desactualizada) |
| `nodos/<grupo>/<workflow>/` | Documentación de cada workflow vivo de n8n, agrupada por función (`1-Entrada`, `2-Paciente`, `3-Dentista`, `4-Compartidas`, `5-Renegociación`, `6-Calendar`, `7-Stock`, `8-Programados`). Workflow grande: una nota por nodo (`NN-<slug>.md`, plantilla `guías de escritura/1. nodes/readme-nodes-2.md`). Workflow simple (≤4 nodos, sin ramas): una sola `workflow.md` (plantilla `readme-workflow-simple.md`). Notas de nodos borrados en `_eliminados/` | Entender o modificar un workflow sin abrir n8n; actualizar después de cualquier cambio en ese workflow |
| `index/_sistema.md` e `index/<grupo>/` | `_sistema.md`: mapa de grupos y todas las llamadas entre workflows. `<grupo>/_grupo.md`: qué workflows tiene el grupo y cómo se llaman. `<grupo>/<workflow>.md`: conexiones y porqué de un workflow grande (plantilla `guías de escritura/2. index/readme-index.md`) | Visión global del sistema o de un grupo; saber quién llama a quién antes de cambiar un workflow |
| `project status/node-list-sistema.md` | Registro único de documentación: cada workflow con su estado (✅/🟡/⬜), el `updatedAt` de n8n que está documentado, discrepancias encontradas y datos a confirmar | Saber qué está documentado y si quedó viejo (comparando `updatedAt` con `n8n_list_workflows`), sin abrir n8n |
| `today's plan/documentacion-flujos.md` | Guía de la operación que armó la estructura de documentación (lotes L0-L11b, cerrada el 2026-09-28) | Ya no se lee por defecto: el mantenimiento sigue la regla de "Documentación de workflows" de acá abajo. Solo si hay que relanzar una puesta al día grande como orquestador (sección `## Para el orquestador`) |
| `Archivo/<nombre-del-flujo>/` | Flujos ya terminados y archivados, cada uno con su propia copia de flow.json, index.md, node-list.md y nodes/. También contiene `planes/`, que puede empezar a llenarse antes de que el flujo se archive del todo (ver "Cierre" en "Ciclo de trabajo" y `guías de escritura/4. archivo/archivar-un-flujo.md`) | Consultar o revisar un flujo que ya no está activo, o repasar los planes de tareas ya completadas de un flujo (activo o archivado) |
| `today's plan/manual-instalacion.md` | Manual paso a paso: parte 1 monta el servidor (una vez o para reconstruirlo), parte 2 da de alta una clínica (un n8n + un proyecto Supabase por clínica, decisión 1 de `pase-a-produccion.md`). Parte 0: piezas que tienen que existir antes. Parte 3: cambios en una clínica que ya anda (entra o se va un dentista). Es la guía del **técnico**; va en pareja con la del cliente (líneas "Espera al cliente: Cn") | Al levantar el servidor, al dar de alta una clínica (seguirlo al pie de la letra y corregirlo si algo no coincide), al sumar o sacar un dentista, y antes de cambiar algo que afecte la instalación (variables, credenciales, esquema) |
| `today's plan/guia-instalacion-cliente.md` | Guía para la **clínica**, sin jerga: lo que tiene que hacer ella en el alta (C1-C7: línea, llamada de Meta, datos y conteo de stock, contrato, invitaciones y app, días de prueba, aviso a pacientes) y a quién avisar después. Con marcadores; Dueño la completa y la manda en el paso 2.0 del manual | Al dar de alta una clínica, y cuando cambie un paso del manual que dependa de la clínica (se cambian los dos) |
| `today's plan/cuestionario-clinica.md` | Cuestionario de datos para la **clínica** (paso 3 de la guía): bloques A-F con la pregunta sin jerga, el tipo de respuesta, dónde se carga cada respuesta y si bloquea la salida; preguntas solo de la clínica actual; lo que falta construir para usar las respuestas; lo que tiene Dueño | Al dar de alta una clínica, y cuando cambie un dato que el sistema use (se suma su pregunta y su fila en "Cruce con lo que usa el sistema") |
| `today's plan/ciclo-de-trabajo.md` | Plan y porqué del ciclo de trabajo (etapas, tamaños, quién hace qué, medición del piloto de Codex, monitoreo de producción) | Solo si hay que entender el porqué de una regla del "Ciclo de trabajo" o retomar sus escalones |
| `pruebas/casos.md` | Regresión fija: casos con mensaje, respuesta esperada, qué queda en la base y limpieza. Crece en cada cierre (etapa 7) | Etapa 4 (Probar) de todo trabajo, y al cerrar para sumar los casos nuevos |
| `respaldos-n8n/` | JSON de cada workflow antes de que Claude o Codex lo editen (`<id>-<AAAA-MM-DD-HHMM>.json`). **Fuera de git**: tiene datos reales | Para volver atrás un cambio; se escribe antes de cada tanda de la etapa 2 |
| `scripts/` | Scripts del proyecto: `armar-prompt.py` (prompts con datos reales), `probar.py` (pruebas por Chatwoot), `db.py` (única escritura de Claude en Supabase), hooks de git, y los de la auditoría nocturna (`n8n_foto.py`, `auditoria_nocturna.ps1`, `avisar_telegram.py`) | Antes de usar o cambiar un script |
| `auditoria nocturna/` | Auditoría automática de n8n de lunes, miércoles y viernes a las 3:00: `instrucciones.md` y `verificador.md` (lo que leen los lectores), `patrones.md` (patrones de falla y decisiones intencionales), `reportes/AAAA-MM-DD.md` (un reporte por noche). Las corridas (foto de n8n con datos reales, reportes crudos de cada lector, log) viven fuera del repo, en `%LOCALAPPDATA%\auditoria-nocturna\`. Plan: `today's plan/auditoria-nocturna.md` | A la mañana de una auditoría ("leé la auditoría de anoche"). Al arreglar un hallazgo nuevo o tomar una decisión intencional, sumar el patrón o la decisión a `patrones.md` |
| `guías de escritura/1. nodes/` y `guías de escritura/2. index/` | Plantillas de escritura de notas de nodo e índice de flujo, y `1. nodes/como-documentar-workflows.md` (reglas de las auditorías) | Tarea sobre cómo escribir/documentar un nodo o un índice de flujo |
| `guías de escritura/4. archivo/archivar-un-flujo.md` | Procedimiento para archivar un flujo terminado y plantilla de `Archivo/<flujo>/` | Solo cuando Dueño pide archivar un flujo |
| `guías de escritura/3. plans/` | Plantilla de `today's plan/latest.md` y `latest-proceso.md`: formato general de cualquier plan del proyecto (Contexto, Alcance condicional, Decisiones con el porqué, Nodos/parámetros condicional, Próximos pasos, Verificación) | Al escribir/actualizar un plan (etapa 1 del "Ciclo de trabajo") |
| `resultados esperados/` | Capturas de conversación ejemplo, reglas de conversación, síntesis — transversal a todo el bot, no por flujo | Validar cómo debería responder el bot, sin importar qué flujo esté involucrado |
| `pickup/handoff/latest.md` | Lista de lo que falta, para cualquier agente: "Sigue" y los pendientes en una o dos líneas, cada uno con el archivo y la sección del detalle. **No contiene planes ni historia** (ver "Pickup/Handoff" abajo). Tope: 150 líneas | Al empezar (leer, y desde ahí abrir el plan que indica) y terminar (actualizar) sesión |
| `pickup/handoff/archivo/` | Historia: `AAAA-MM-DD.md`, lo hecho cada día (desde el 2026-11-05). Antes de eso, `handoff-hasta-*.md`; el último, `handoff-hasta-2026-11-05.md`, es el `latest.md` entero antes del cambio | **No se lee por defecto.** Solo si Dueño pide el detalle de una sesión vieja. Se escribe al cerrar cada sesión |
| `today's plan/latest.md` | Plan de la tarea activa, siguiendo la plantilla de `guías de escritura/3. plans/readme-plans.md` (Contexto, Alcance condicional, Decisiones con el porqué, Nodos/parámetros condicional, Próximos pasos, Verificación). La sección "Decisiones" solo tiene decisión + por qué, en formato guía — el detalle de investigación vive en su archivo hermano `latest-proceso.md`. Ver "Ciclo de trabajo" arriba. También sirve como documento de **handoff a otros agentes** (ej. Codex) cuando toca implementar: la sección de nodos/parámetros/credenciales/servicios (cuando aplica) es justo lo que otro agente necesita para ejecutar sin tener que releer el flujo n8n completo | Al empezar sesión, para saber en qué se estaba trabajando. También al pasarle la tarea a otro agente para que implemente. Solo se vacía cuando la documentación del cierre (etapa 7) está 100% completa, y antes de vaciarse se archiva una copia con fecha en `Archivo/<flujo>/planes/` |
| `today's plan/<nombre>-proceso.md` | Archivo hermano del plan (mismo nombre base + sufijo `-proceso`, ej. `latest-proceso.md`). Bitácora de investigación: qué skill/herramienta MCP/archivo del proyecto se consultó para cada decisión de la sección "Decisiones" del plan principal | **No se lee por defecto.** Solo cuando Dueño pregunta explícitamente el porqué de una decisión ("¿por qué esto y no esto otro?"). Se archiva junto con su plan (etapa 7 del "Ciclo de trabajo") |
| `today's plan/plan maestro de mejora/` | Los 4 documentos del "plan maestro de mejora" del bot. Los 3 primeros nacieron de cruzar `resultados esperados/Comportamiento esperado del bot.md` contra los 3 prompts: (1) `1-fixes-de-prompt.md` — fixes aplicables sin tocar n8n; (2) `2-revision-de-sistema.md` — índice de lo que necesita n8n, un plan separado por item; (3) `3-info-necesaria-del-dueno.md` — datos/definiciones que Claude necesita de Dueño o de los dentistas (incluye la lista de FAQ). (4) `4-cancelar-desde-renegociacion.md` — bug del 2026-09-08: el agente de Renegociación afirmaba cancelaciones que no ejecutaba; herramienta real de cancelación + wrapper + estado `cancelada` + guardrail de prompt. Desde el 2026-09-09 la carpeta también contiene `4-cancelar-desde-renegociacion-pruebas.md` (retest del doc 4, sacado aparte) y, co-ubicados ahí aunque se trabajan por separado, los planes `renegociacion-vencida.md` (item K del doc 2) y `ruteo-renegociacion-multiturno.md` (Opción B: el agente de Renegociación maneja la conversación completa, no solo el primer mensaje), cada uno con su `-proceso.md`. Ver `_LEEME.md` de la carpeta. **Casi toda la carpeta está superada** (estado al 29/10 en `today's plan/triage-pendientes-2026-10-29.md`) | Solo para consultar el historial de un item o retomar el retest de renegociación; lo pendiente real está en el triage |

Nota: `obsidian vault/` existe en disco pero no es una carpeta activa del
proyecto — no se consulta ni se actualiza como parte del flujo de trabajo.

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

**Cómo documentar bien un workflow**: reglas de las auditorías (leer n8n y no
los planes, copiar completo, conexiones una por una, 0 filas, marcadores…) en
`guías de escritura/1. nodes/como-documentar-workflows.md`. Leerlo antes de
escribir o actualizar cualquier nota de nodo. Una de sus reglas vale para todo
el proyecto: **si se borra o renombra una sección o un archivo, buscar con
grep quién lo nombra y actualizarlo en el mismo commit.**

Lo que **no** va por workflow (queda a nivel proyecto, compartido):
`REFERENCES.md`, `CONTEXT.md`, `guías de escritura/`, `inspiración flujos/`,
`resultados esperados/`, `pickup/handoff/`, `today's plan/`, `scripts/`.

## Archivar un flujo

Solo cuando Dueño dice explícitamente que quiere archivar el flujo activo:
seguir el procedimiento y la plantilla de carpeta de
`guías de escritura/4. archivo/archivar-un-flujo.md`.

## Ahorro de contexto

Todo lo que entra a la conversación (archivos leídos, respuestas de los MCP)
se vuelve a leer en cada respuesta siguiente: es el ~96 % del consumo de este
proyecto (medición del 2026-09-28 en `today's plan/skills-del-proyecto.md`,
`### Etapa A — tanda de consumo evaluada (2026-09-28)`). Por eso:

1. **Planes y handoff por sección, no enteros.** Buscar el encabezado con
   Grep (`output_mode: content`, `-n`) y leer solo ese tramo con
   `offset`/`limit`. Un archivo entero solo si es chico (menos de ~300
   líneas) o si la tarea es revisarlo todo.
2. **n8n liviano**: estructura primero y después solo los nodos que hacen
   falta; `full` solo para documentar o auditar. Detalle en `REFERENCES.md`,
   "Buenas prácticas de uso".
3. **Una conversación por tarea.** Al cerrar una tarea y antes de arrancar
   otra distinta, sugerirle a Dueño `/clear` (el handoff guarda la
   continuidad). Las lecturas pesadas que solo sirven para sacar una
   conclusión (recorrer muchos archivos, un workflow entero, muchas
   ejecuciones) van a un subagente que devuelva el resumen.
3b. **Subagentes de lectura `lector` (Haiku) y `revisor` (Sonnet)**
   (`.claude/agents/`, solo leen). Dueño autoriza delegarles sin preguntar
   (25/10). El ahorro sale de que no arrastran esta conversación.
   - **Sí:** mucha lectura con resultado controlable. `lector`: revisar las
     ejecuciones después de una prueba, buscar o contar en el repo. `revisor`:
     documentación contra n8n, plan contra lo construido.
   - **No:** decidir, editar n8n o prompts, commitear, tareas chicas (leer
     uno o dos archivos es más barato acá).
   - **Al recibir el informe:** controlar una muestra contra la fuente y
     cotejar el total revisado. Si no cierra, rehacerlo yo y anotarlo en
     `plan-mods.md`, mod 10. **En piloto hasta que se cierre** (mismo lugar).
4. **Medir**: `npx ccusage@latest daily` (o `blocks`, por ventana de 5 horas)
   lee los registros locales de Claude Code, sin mandar nada afuera. Correrlo
   antes y después de un cambio de forma de trabajo para ver si ahorró.

## Chequeo de MCPs al empezar sesión

Al principio de cada sesión, antes de cualquier otra cosa, chequear el estado
de los MCP conectados: `n8n-mcp`, `supabase` y `context7`. Informarle a Dueño
cuáles están activos y cuáles no, con un mensaje corto (ej. "MCPs — n8n: ✅ |
Supabase: ❌ no conectado | Context7: ✅"), antes de arrancar con el pedido de
la sesión.

Además, confirmar **a qué instancia de n8n apunta el MCP** (`N8N_API_URL`) —
PROD o DEV — e informarlo junto con el estado de los MCPs (ej. "n8n: ✅
(PROD)"). Desde que existe el modelo de entornos de
`estrategia-entornos-dev-prod.md`, inspeccionar o razonar sobre la instancia
equivocada es un error fácil de cometer: el MCP apunta a una sola a la vez.

**Por qué**: si un MCP no está conectado y Dueño pregunta algo que depende de
él (ej. estado de una tabla en Supabase), Claude tiene que poder decir "no
tengo acceso a ese MCP" en vez de inventar o asumir — así Dueño puede
reconectarlo y recién ahí preguntar de nuevo, en vez de que Claude conteste
como si tuviera el dato.

**Cómo chequear cada uno** (best-effort, una llamada liviana por MCP, sin
modificar nada y sin bloquear el resto de la sesión si algún chequeo falla):
- `n8n-mcp`: `n8n_health_check` (o `n8n_list_workflows` con límite bajo si el
  health check no está disponible).
- `supabase`: `list_tables` o `get_project_url`.
- `context7`: `resolve-library-id` con un nombre de librería conocido (ej.
  "react"), solo para confirmar que responde.

Si algún MCP tira error de conexión/no disponible, reportarlo como "no
activo" — no reintentar en loop ni bloquear el resto de la tarea por eso.

## Pickup/Handoff

**Qué es el handoff**: la lista de lo que falta, no un plan ni una historia.
**Los planes viven en los planes** (`today's plan/`): el diseño, la SQL, los
nodos, el código y las pruebas nunca se copian al handoff. Así cualquier agente
(Claude, Codex u otro) llega al plan correcto con una sola instrucción de Dueño:
*"leé el handoff y sigamos"*. Dueño no va a nombrar el plan.

- **Al empezar sesión:** leer `pickup/handoff/latest.md` e informar brevemente el
  estado antes de actuar. Para cada pendiente, abrir el archivo y la sección que
  indica y trabajar desde ahí; de cada plan, solo esa sección (ver "Ahorro de
  contexto").
- **Al terminar sesión** (si Dueño lo pide o se cierra un tramo de trabajo):
  - **En `latest.md`:** actualizar "Sigue" con el próximo paso concreto; sacar lo
    terminado y sumar lo nuevo, en una o dos líneas: qué falta → archivo y encabezado
    tal como está en el plan (verificado con una búsqueda; sin números de línea,
    porque quedan viejos).
  - **En `pickup/handoff/archivo/AAAA-MM-DD.md`:** agregar lo hecho, una o dos líneas
    por tema, con su plan. La historia no va en `latest.md`.
  - **Detalle:** si un pendiente no entra en dos líneas, el detalle va primero a su
    plan. Lo que sí entra, sin plan propio (ej. "borrar tal workflow"), queda como
    línea suelta.
- **Tope de `latest.md`: 150 líneas, controlado.** `/cerrar` muestra el conteo y el
  pre-commit (`scripts/hooks/pre-commit`) rechaza un commit que lo pase. Si no entra,
  se resume o se pasa a un plan; no se saltea el control. Por qué: como regla escrita
  falló dos veces (1.542 líneas el 08/10 y 551 el 05/11), y todo el archivo se relee al
  abrir cada sesión.
- **Conversaciones en paralelo:** cada una vuelve a leer el archivo justo antes de
  editarlo, cambia solo sus líneas con `Edit` y nunca reescribe el archivo entero. La
  historia va al archivo del día, agregando abajo.
- Nunca escribir en el handoff "no hace falta leer nada más allá de este bloque": el
  handoff es el índice, el detalle está en el plan.
- Plan y porqué del cambio: `Archivo/forma de trabajo/planes/2026-11-05-cambio-handoff.md`.

## Plan del día

Revisar `today's plan/latest.md` si existe un archivo con tareas activas.

## Si no encontrás algo acá

Volver a `AI Folder System/ROUTER.md` (en `1- Projects/AI Folder System/`)
para ver el mapa completo de proyectos conectados.

## Historial de cambios
- 2026-11-05: handoff nuevo: `latest.md` solo con pendientes, historia por día en `pickup/handoff/archivo/`, tope de 150 líneas controlado por `/cerrar` y el pre-commit. Plan: `Archivo/forma de trabajo/planes/2026-11-05-cambio-handoff.md`.
- 2026-09-25: estructura de documentación por grupos (nodos/<grupo>/<workflow>/, index/_sistema.md, node-list-sistema.md). Operación en today's plan/documentacion-flujos.md.
- 2026-09-28: `skills.md` (catálogo de skills) en la raíz; el catálogo de n8n-skills salió de `REFERENCES.md`. El paso 3 del flujo de feature nueva nombra el consejo (`council`).
- 2026-09-25: "Cómo documentar bien un workflow" (lecciones de las auditorías) en "Documentación de workflows"; la fila de `flows/` apunta a esa sección en vez de a "Flujos activos en paralelo", que ya no existe.
- 2026-09-28: operación de documentación cerrada (L10 Stock y L11 puesta al día); marcador `<SHEET_ID_STOCK>`.
- 2026-09-28: sección "Ahorro de contexto". "Cómo documentar bien un workflow" y el procedimiento de "Archivar un flujo" salieron a `guías de escritura/` (se leen solo cuando tocan); acá queda un puntero.
- 2026-10-02 (tarde): la escritura en n8n pasa a `n8n-nativo` (borrador → prueba `manual` → publicar con OK); `n8n-mcp` queda de solo lectura/validación/prueba.
- 2026-10-02: Claude escribe en n8n por el MCP ("Escribir en n8n"). "Ciclo de trabajo" (7 etapas, tamaños S/M/L, quién hace qué) reemplaza los flujos de feature nueva y de debugging. Plan: `today's plan/ciclo-de-trabajo.md`.
- 2026-10-03: piloto de Codex cerrado (decisión 7, 3 trabajos sin diferencias): Codex sigue construyendo M/L y además revisa planes M, valida lo que construye Claude, monitorea y documenta; Sonnet valida lo de Codex. Modelo de Codex `gpt-6.1-sol` (`gpt-5.5` sale el 14/10), esfuerzo y sandbox por etapa en `.claude/skills/ciclo/encargos.md`.
- 2026-10-25: subagentes de lectura `lector` y `revisor` (punto 3b de "Ahorro de contexto"), en piloto; plan `plan-mods.md`, mod 10.
- 2026-10-18: reglas de "lo nuevo no rompe lo viejo" en el ciclo: aviso de tanda abierta (Construir); regresión entera en M/L o más de un workflow, casos críticos 2-3 veces y orden de publicación (Validar y Probar). Plan: `today's plan/auditoria-nocturna.md`, "Que lo nuevo no rompa lo viejo".
