# Ciclo de trabajo del proyecto

> **Estado (2026-10-02):** plan aprobado por Dueño. Escalones 0-6 ✅ (el 5,
> regresión inicial, y el 6, skill `ciclo`, el 02/10 a la noche); sigue el 7
> (piloto: 3 de 3 trabajos cerrados el 03/10 — temas 1, 29 y 7; regla de la
> decisión 7 aplicada el 03/10: Codex sigue y suma etapas, ver decisión 7).
> Reemplaza a `futuras mejoras/ciclo-automatico-de-trabajo.md` (archivado en
> `Archivo/forma de trabajo/planes/`), que quedó frenado en "manual hasta
> tener DEV". Resuelve también las etapas B, C y D de
> `today's plan/skills-del-proyecto.md`.

## Contexto

Dueño quiere una forma de trabajar fija, que cada sesión ejecute igual: qué
etapas hay, quién hace cada una (qué modelo), con qué herramientas y por qué.
El objetivo es que ninguna sesión que llega sin contexto rediseñe el proceso
por su cuenta, y que cada vuelta del círculo deje el sistema mejor que la
anterior.

Lo que destrabó esto: desde el 2026-10-02 Claude puede escribir en n8n por el
MCP (`AGENTS.md`, "Escribir en n8n"). La instancia única hace de DEV hasta el
alta de la clínica real (~15/10); desde ahí, la escritura va solo al DEV del
servidor nuevo.

## Alcance

**Incluido:**
- Las 7 etapas, los tamaños de trabajo, quién hace qué y con qué.
- Codex conectado a n8n como constructor, con su medición.
- La regresión fija, la skill propia `ciclo` y el monitoreo de producción.
- El piloto con un pendiente real.

**Fuera:**
- Jev y OpenRouter en el trabajo diario (decisión 9).
- Instalar Gentle AI o skills de terceros para el ciclo (decisión 9).
- El DEV del servidor nuevo: va con `pase-a-produccion.md`, decisión 7. Este
  ciclo se apoya en él cuando exista.

## Decisiones (con el porqué)

### 1. Las 7 etapas

1. **Planificar**
2. **Construir**
3. **Validar:** revisar el trabajo sin ejecutarlo.
4. **Probar:** ejecutarlo.
5. **Monitorear:** leer las ejecuciones de las pruebas.
6. **Corregir**
7. **Cerrar y aprender**

"Repetir" no es una etapa: es la flecha que vuelve de Corregir a Construir (o
a Planificar si la falla es de diseño).

```
 1 Planificar → 2 Construir → 3 Validar → 4 Probar → 5 Monitorear
                    ▲                                     │
                    │              ❌ falla               ▼
                    └──────────── 6 Corregir ◄────────────┤
                                                          │ ✅ todo en verde
                                                          ▼
                                                 7 Cerrar y aprender
```

**Por qué**: Validar y Probar se pisaban. Separarlos hace que un error de
armado (una conexión mal puesta) se atrape leyendo, que es barato, y no en una
prueba con mensajes. "Cerrar y aprender" es lo que faltaba: sin ese paso cada
falla se arregla una vez y se vuelve a cometer (el "sub-workflow sin respuesta"
pasó 4 veces).

### 2. Cerrar y aprender: toda falla deja una marca

Al cerrar un trabajo, cada falla que apareció en Validar, Probar o Monitorear
termina en uno de dos lugares:
- **Un patrón** en `auditoria nocturna/patrones.md`, si se puede ver leyendo
  el workflow (ej. "consulta sin `alwaysOutputData`").
- **Un caso** en `pruebas/casos.md`, si solo se ve ejecutando (ej. "cancelar
  un turno que no existe").

Además: documentación del workflow (`nodos/`, `index/`, node-list), archivar
el plan, handoff y memoria, como hasta ahora.

**Por qué**: es lo que hace que el círculo mejore solo. Validar lee
`patrones.md` y Probar corre `casos.md`, así que cada lección vuelve a usarse
en todos los trabajos que siguen, sin depender de que una sesión se acuerde.

### 3. Una sola lista de errores: `auditoria nocturna/patrones.md`

Validar usa la misma lista que la auditoría nocturna. No se crea otra.

**Por qué**: ya tiene 26 patrones sacados de fallas reales y se mantiene. Dos
listas terminarían diciendo cosas distintas.

### 4. Tamaños de trabajo

| Tamaño | Criterio | Cómo cambia el ciclo |
|---|---|---|
| **S** | 1 nodo, sin cambiar conexiones ni prompt | Plan de 5 líneas dentro del plan o del handoff. Construye Claude. Validar sin revisor aparte. Probar: 1 caso + regresión del agente afectado |
| **M** | Varios nodos de 1-2 workflows, o un cambio de prompt | Ciclo completo. Construye Codex (mientras dure el piloto) |
| **L** | Feature nueva, 3 o más workflows, o cambios en la base | Ciclo completo + Codex revisa el plan antes de que Dueño lo apruebe |

Si duda entre dos tamaños, se elige el más grande. El tamaño va en el
encabezado del plan.

**Por qué**: sin una regla fija cada sesión decide distinto cuánto rigor
aplicar. Con el criterio escrito, la decisión es mecánica.

### 5. Por dónde entra cada trabajo

- **Feature o mejora:** entra por 1 (Planificar).
- **Bug reportado o encontrado en Monitorear:** entra por 6 (Corregir). El
  diagnóstico sigue el flujo de debugging de AGENTS.md. El arreglo se
  clasifica S, M o L y desde ahí sigue el ciclo.

**Por qué**: un bug sin diagnóstico no se puede planificar. Primero se
encuentra la causa y después se decide el tamaño del arreglo.

### 6. Quién hace cada etapa y con qué

| Etapa | Quién | Herramientas | Entrega · pasa cuando |
|---|---|---|---|
| **1. Planificar** | Claude Opus, con Dueño | Skills `n8n-workflow-patterns`, `n8n-agents`, `n8n-subworkflows`, `n8n-error-handling`; `supabase` y `supabase-postgres-best-practices` si toca la base; Context7; MCP de n8n para leer; `council` solo si hay trade-off; en L, Codex revisa el plan (`codex:rescue` en solo lectura) | Plan con encabezado, encargo y casos de prueba · pasa con el OK de Dueño |
| **2. Construir** | Codex en M y L; Claude en S | MCP de n8n de Codex (mismos bloqueos que el de Claude); skills `n8n-node-configuration`, `n8n-expression-syntax`, `n8n-code-javascript`, `n8n-mcp-tools-expert`. **Antes**, Claude: respaldo en `respaldos-n8n/` y re-listar `updatedAt`. Prompts: `scripts/armar-prompt.py` y se reemplaza el `systemMessage` por el MCP | Workflow cambiado + "decisiones fuera del encargo" · pasa cuando el constructor termina |
| **3. Validar** | 1) `n8n_validate_workflow` + skill `n8n-validation-expert` (descarta falsos avisos). 2) Revisor que no construyó: subagente Sonnet 5.5 en solo lectura, compara contra el encargo nodo por nodo y conexión por conexión, y contra `patrones.md`. 3) Claude Opus clasifica cada diferencia (gravedad y origen) | `auditoria nocturna/patrones.md` | "Coincide" o lista de diferencias · máximo 2 vueltas al constructor; a la tercera, Claude lo revisa en persona |
| **4. Probar** | Claude | `n8n_test_workflow` (piezas sueltas), `scripts/probar.py` (conversación por la bandeja `Pruebas Claude`), `scripts/db.py` y Supabase en lectura (qué quedó guardado), `pruebas/casos.md` (casos del plan + regresión del agente tocado). Dueño: solo audios y 1 mensaje real por WhatsApp al cerrar | Casos corridos, con hora de inicio anotada |
| **5. Monitorear** | Subagente Sonnet 5.5 en segundo plano | MCP de n8n: ejecuciones desde la hora de inicio, en modo `error` (las que fallaron) o `filtered` (las que no); Supabase en lectura | Parte de una línea por caso: `✅ caso 3 — ejec. 7012` o `❌ caso 4 — ejec. 7015, nodo X, qué pasó` |
| **6. Corregir** | Claude Opus | Flujo de debugging de AGENTS.md | "Ronda N" dentro del mismo plan, con su encargo y las pruebas a repetir · tope 3 rondas por la misma falla; a la tercera, vuelve a Planificar (es de diseño) |
| **7. Cerrar y aprender** | Documentación: subagente Sonnet 5.5. Lecciones: Claude Opus | Plantillas de `guías de escritura/`, node-list, `patrones.md`, `pruebas/casos.md`, handoff, memoria | Plan archivado y cada falla convertida en patrón o caso |

**Por qué cada responsable**:
- **Opus planifica, diagnostica y juzga.** Son las tareas donde un error sale
  más caro y hace falta todo el contexto.
- **Codex construye.** Gasta la cuota de ChatGPT y no la de Claude. Además
  obliga a que el encargo sea completo, porque Codex no tiene la charla con
  Dueño. Queda sujeto a la medición (decisión 7).
- **Sonnet lee lo largo.** Ejecuciones, workflows enteros y documentación son
  trabajo de lectura mecánica: gastarlo en Opus no mejora el resultado. Es la
  idea de Gentle AI (modelo caro piensa, barato ejecuta) sin instalar nada.
- **Quien construye no se califica.** El revisor de Validar nunca es el mismo
  que construyó: si construye Claude en S, igual revisa un Sonnet aparte
  cuando hay más de un parámetro.

### 7. Medición del piloto de Codex constructor

Cada trabajo construido por Codex lleva un **registro de medición** en su
plan. Antes de entregar, Codex lista las **decisiones que tomó y que no
estaban en el encargo**. El revisor Sonnet arma la lista de diferencias, y
Claude Opus lee solo esa lista y le pone a cada diferencia:
- **Gravedad:** *grave* si cambia lo que hace el flujo; *menor* si es nombre,
  posición o algo cosmético.
- **Origen:** *hueco del encargo* (el plan no lo decía, la culpa es del plan) o
  *error de lectura* (el plan lo decía y Codex hizo otra cosa: pérdida de
  contexto real).

También se anota:
- cuántas pruebas pasan en la primera vuelta;
- las rondas de corrección, y si cada falla es de construcción o de diseño;
- la cuota de Claude (`ccusage`), la de ChatGPT y el tiempo.

**Regla de decisión, después de 3 trabajos M con Codex:** Codex sigue de
constructor si se cumplen las tres:
1. cero diferencias graves por error de lectura que hayan llegado a Probar;
2. las pruebas en la primera vuelta no son peores que en los trabajos S que
   construyó Claude;
3. la cuota de Claude baja.

Si falla alguna, construye Claude y Codex pasa a revisor de Validar. Los
huecos del encargo no cuentan en contra de Codex: mejoran la plantilla.

**Resultado (2026-10-03, con Dueño): Codex sigue de constructor.** Los 3
trabajos (temas 1, 29 y 7) dieron 0 diferencias en Validar, 0 rondas y todas
las pruebas en la primera vuelta (12/12, 12/12, 7/7), iguales a los S de
Claude (tema 33). La cuota no se pudo medir por trabajo: `ccusage` da totales
por día y >95 % del gasto de Claude es releer la conversación, que no depende
de quién construye. Estimado: Codex le ahorra a Claude ~$0,5-1,5 por trabajo y
gasta ~$1-2 de cuota de ChatGPT. Se cumple con reservas. Límite: los 3
encargos fueron chicos y explícitos; la tabla de diferencias (que se sigue
anotando) es lo que detectaría un problema con encargos más grandes.

**Ampliación (2026-10-03, pedido de Dueño: repartir mejor el uso entre Claude
y Codex).** El 02/10 el gasto fue ~$52 Claude contra ~$4 Codex, y los
subagentes Sonnet también descuentan del plan de Claude (~110 mil tokens cada
uno, monitor y documentador). Codex pasa a hacer, además de construir:
- **revisión del plan también en M** (en el piloto 2 aportó 4 hallazgos útiles);
- **Validar lo que construye Claude** (S de más de un parámetro y prompts); lo
  que construye Codex lo sigue validando Sonnet (nadie valida lo suyo);
- **Monitorear** (lectura mecánica de ejecuciones);
- **Documentar** (escribir notas con plantillas; Claude revisa el diff).
Se quedan en Claude: planificar con Dueño, probar (publica con OK e interpreta
al bot) y diagnosticar (necesita el contexto de la tarea). Sonnet queda de
reemplazo si Codex no está disponible.

**Modelo de Codex (2026-10-03):** `gpt-5.5` sale de Codex el 14/10/2026; el
reemplazo oficial para planes pagos es `gpt-6.1-sol` (probado en el CLI
0.160). Queda como modelo por defecto en `~/.codex/config.toml` y escrito en
cada lanzamiento, con esfuerzo por etapa: `high` para revisión del plan y
Validar, `medium` para construir, monitorear y documentar (tabla en
`.claude/skills/ciclo/encargos.md`). Luna no se usa sin banco de prueba
(resultado antes que costo); Astra no hace falta para encargos cerrados (sí lo
usa la auditoría nocturna). Si Codex falla un encargo, primero se sube el
esfuerzo.

Ejemplo: en 3 trabajos aparecen 4 diferencias; 3 son huecos del encargo y 1
es un error de lectura menor, y las pruebas pasan igual. Codex se queda y se
mejora la plantilla. Si aparece 1 error de lectura grave que llegó a pruebas,
construye Claude.

**Por qué**: la calidad del resultado manda sobre el costo. Separar el origen
de cada diferencia evita culpar a Codex por un plan incompleto (o al revés).

### 8. Monitoreo de producción

A partir del alta de la clínica real, hay un segundo monitoreo, fuera del
ciclo de un trabajo:
- **Al instante:** avisos de Telegram del workflow `Notificación de error`
  (ya existe).
- **Una vez por día:** un subagente Sonnet 5.5 revisa:
  - las ejecuciones fallidas de las últimas 24 h;
  - las conversaciones con señales raras: el bot dijo "error del sistema" o
    "no se pudo", el paciente pidió hablar con un humano, la charla quedó
    trunca.

  Devuelve un parte con la misma forma que el de la etapa 5. Cada problema
  entra a 6 (Corregir) como un bug más.

**Por qué**: con pacientes reales, una falla que nadie ve es un turno perdido.
Telegram solo avisa de lo que rompe una ejecución; las respuestas malas que no
rompen nada solo se ven leyendo las conversaciones.

### 9. Herramientas evaluadas que no entran

- **Jev** (clasificador por OpenRouter): se ofrece como "juez" de respuestas,
  lo que encajaría en Probar. Pero en nuestro banco erró el 12 % de los
  mensajes en español, y en 4 casos estaba casi seguro de la respuesta
  equivocada. En un juez, aprobar algo que está mal es el peor error. Con 20 a
  40 casos por vuelta, que Claude lea las respuestas cuesta poco. Se revisa
  solo si la regresión crece a cientos de casos por vuelta.
- **OpenRouter:** no entra en el trabajo diario, porque sería un proveedor y
  un gasto más. Sí tiene un lugar fijo en Planificar: cuando se decide qué
  modelo usa un agente del bot, el banco de prueba se arma con OpenRouter
  (como `banco-clasificador-casos.md`).
- **Gentle AI:** entra su idea (decisión 6), no la herramienta: AGENTS.md, el
  handoff y la memoria ya cubren lo que ofrece.
- **claudex-loop, claude-review-loop:** descartados (copias sospechosas, y
  Codex corriendo sin permisos). Se toma de ahí la idea de "quien construye no
  se califica". En su lugar va una skill propia (escalón 6).

**Por qué**: cada herramienta suma un proveedor, un costo o una superficie de
riesgo. Entra solo la que mejora el resultado de una etapa concreta.

### 10. El plan lleva su estado arriba

Todo plan de tamaño M o L arranca con este encabezado:

```markdown
> **Tamaño:** M · **Construye:** Codex · **Etapa actual:** 3. Validar (vuelta 1)
> - [x] 1 Planificar (OK Dueño 02/10)  - [x] 2 Construir  - [ ] 3 Validar
> - [ ] 4 Probar  - [ ] 5 Monitorear  - [ ] 6 Corregir (ronda —)  - [ ] 7 Cerrar
```

El handoff apunta al plan, y el plan dice en qué etapa está. Las decisiones ya
tomadas quedan con su porqué y no se vuelven a discutir salvo con un dato
nuevo.

**Por qué**: una sesión nueva sabe dónde seguir leyendo 3 líneas, sin
reconstruir nada ni proponer otra solución por falta de contexto.

### 11. Los prompts los sube Claude

Los cambios de prompt (Cerebro, Asesor, Stock, Renegociación) son tamaño M.
Claude los arma con `scripts/armar-prompt.py`, guarda el respaldo del
workflow, reemplaza el `systemMessage` por el MCP y actualiza la copia de
`prompt de agentes/`. Hasta que exista la regresión, cada cambio de prompt se
prueba con los casos del plan **y** con 3 o 4 casos de "lo que no se puede
romper" de ese agente.

**Por qué**: Dueño lo pidió (2026-10-02). El riesgo de que un cambio chico
cambie mucho el comportamiento se cubre con las pruebas, no con que alguien lo
pegue a mano.

## Próximos pasos (escalones encadenados, control corto entre uno y otro)

0. **Este documento** + su `-proceso.md`.
   - Archivar `futuras mejoras/ciclo-automatico-de-trabajo.md` (+ `-proceso`)
     en `Archivo/forma de trabajo/planes/`.
   - Marcar las etapas B, C y D en `skills-del-proyecto.md`.
1. **Reglas.**
   - AGENTS.md: sección "Ciclo de trabajo" (tabla de la decisión 6, tamaños,
     entradas, parte para el constructor) reemplazando el flujo de feature
     nueva y el de debugging.
   - Mapa de carpetas: `pruebas/`, `respaldos-n8n/` y este plan.
   - `REFERENCES.md`: nivel de acceso del MCP.
   - `skills.md`: etapa de cada skill; sacar "lo que no se aplica (modo
     profesor)".
   - Memorias.
2. **Plantillas** en `guías de escritura/3. plans/readme-plans.md`:
   - encabezado de estado;
   - encargo para el constructor;
   - decisiones fuera del encargo;
   - parte de monitoreo;
   - registro de medición.
3. **Patrones.** Revisar que `auditoria nocturna/patrones.md` sirva como
   lista de Validar (agregar "re-listar `updatedAt` antes de escribir" y lo
   que falte) y anotar en su encabezado que también la usa Validar.
4. **Codex conectado.**
   - Configurar el MCP `n8n-mcp` en `~/.codex/config.toml` con los mismos
     bloqueos, y las skills de n8n en `~/.codex/skills`.
   - Probar una lectura y un cambio chico sobre un workflow descartable.
   - Confirmar si un cambio por API sobre un workflow activo queda publicado
     solo, y qué workflows acepta `n8n_test_workflow`.
   - ✅ **Hecho (02/10).** Workflow de descarte `ZZ Prueba Codex
     (descartable)` (`fDuYI4gQZjHqPFsY`: Webhook → Set → Responder).
     - Skills de n8n copiadas a `~/.agents/skills` (la carpeta actual de
       Codex; `~/.codex/skills` quedó vieja). Son copias: si se actualizan
       las de Claude, recopiar.
     - `codex exec` corre con aprobación "never": rechaza toda herramienta
       MCP que pida permiso. Dueño autorizó en `~/.codex/config.toml` solo
       `n8n_update_partial_workflow` y `n8n_create_workflow`
       (`[mcp_servers.n8n-mcp.tools.<tool>] approval_mode = "approve"`);
       reescribir entero, test y rollback siguen pidiendo permiso.
     - Codex leyó, comprobó `updatedAt`, aplicó un `updateNode` y validó
       (0 errores, 0 advertencias), sin decisiones fuera del encargo:
       36 s. Revisión aparte de Claude: coincide.
     - Primer intento con `patchNodeField` sobre `assignments[0].value`:
       falla; la ruta va con punto (`assignments.assignments.0.value`).
       Regla anotada en AGENTS.md ("Construir").
     - Un cambio por API sobre un workflow activo **queda publicado al
       instante** (`activeVersionId` nuevo con la misma hora que
       `updatedAt`). Anotado en AGENTS.md.
     - `n8n_test_workflow` solo dispara workflows con Webhook, Form o Chat
       Trigger. Los sub-workflows (Execute Workflow Trigger) y los crons no:
       esos se prueban con `probar.py`.
     - Herramienta nueva: `scripts/respaldar_n8n.py <id> [...]` (respaldo +
       `updatedAt`).
   - ✅ **Repetido con borrador (02/10, tarde).** Dueño pidió borrador
     también en esta etapa, así que la escritura pasó al MCP propio de n8n
     (`n8n-nativo`).
     - Codex editó el borrador de `Armar respuesta` ("version 2 (Codex)" →
       "version 3 (borrador)") en 72 s, con unos 56 mil tokens, y validó con
       0 errores.
     - Decisión fuera del encargo: `setNodeParameter` rechaza rutas con
       números; Codex usó `updateNodeParameters` y reenvió el nodo entero
       cambiando solo ese valor. Revisión de Claude: coincide.
     - Antes de publicar: la ejecución en modo `manual` (10121) devolvió la
       versión 3, y el webhook de producción, la 2. Con el OK de Dueño se
       publicó, y producción pasó a la 3.
     - El primer intento se colgó: `codex exec` esperaba entrada. Se lanza
       con `< /dev/null`.
     - Se bloqueó la escritura de `n8n-mcp` (crear, editar, reemplazar,
       rollback) en `.mcp.json`, `~/.claude.json` y `~/.codex/config.toml`,
       y se sacaron los `approve` de `n8n-mcp` en Codex. Reglas en AGENTS.md
       ("Escribir en n8n", "Construir") y REFERENCES.md.
     - Dueño activó "MCP access" en todos los workflows del sistema y borró
       el workflow de descarte. Escalón 4 cerrado.
5. **Regresión inicial:** `pruebas/casos.md`, con casos de
   `pruebas-restantes.md` y los `-pruebas.md` abiertos, más 3-4 casos de "lo
   que no se puede romper" por agente. Correrla una vez como línea de base.
   - ✅ **Hecho (02/10, noche).** 25 casos en 4 bloques (paciente, agenda
     del dentista, clasificador y Stock, renegociación con cascada real),
     más una tabla de lo que todavía no se puede automatizar. Línea de base:
     **23 ✅ y 2 ❌** (B6 y C3), en unos 30 min. Limpieza completa.
     - 7 hallazgos nuevos → temas 23 a 29 de `hallazgos-documentacion.md`.
     - El tema 1 (el piloto del escalón 7) **no apareció**: con un turno
       inexistente, paciente y dentista consultan antes de cancelar. Antes
       del piloto, reproducirlo (probablemente con otro turno vigente).
     - `claude_pruebas` no puede escribir en `insumos`: el stock se devuelve
       por el bot (anotado en la limpieza de `casos.md`).
6. **Skill `ciclo`** en `.claude/skills/ciclo/` (con `create-skill`): el
   procedimiento, los topes, cómo lanzar a Codex y al revisor, y las
   plantillas. AGENTS.md apunta a ella; fila en `skills.md`.
   - ✅ **Hecho (02/10, noche).** `.claude/skills/ciclo/SKILL.md` (paso 0
     para ubicarse, las 7 etapas con comandos y topes, y 10 reglas) y
     `encargos.md` (textos para Codex al construir y al revisar el plan en L,
     y para los subagentes que validan, monitorean y documentan). Las
     plantillas del plan **no se copiaron**: quedan en `readme-plans.md` y la
     skill apunta ahí, para no tener dos versiones. AGENTS.md ("Ciclo de
     trabajo") y `skills.md` apuntan a la skill.
     - Agregado al armarla: en Probar, la bandeja le pega a la versión
       **publicada**. Si un caso depende del borrador, se publica primero con
       el OK de Dueño, y si sale mal se vuelve con `restore_workflow_version`
       o con el respaldo.
7. **Piloto:** tema 1 de `hallazgos-documentacion.md` (cancelar o reagendar un
   turno inexistente → "error del sistema"), tamaño M, construye Codex,
   medición completa. Después, 2 trabajos M más y aplicar la regla de la
   decisión 7.
   - ✅ **Bug reproducido (02/10, 22:04 UTC):** ejecución 10349 (detalle en
     el tema 1 de `hallazgos-documentacion.md`). Causa verificada → sigue la
     etapa 1: plan `Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md` (M) con el OK de Dueño.
   - ✅ **Piloto 1 de 3 cerrado (03/10):** las 7 etapas completas, 0 rondas,
     0 diferencias en Validar, 12/12 pruebas. Plan archivado en
     `Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md` (sección "Medición"). Siguen 2 trabajos M más
     (candidatos: tema 24 de `hallazgos-documentacion.md`, M; o el tema 23, S)
     y después la regla de la decisión 7.
   - ✅ **Piloto 2 de 3 cerrado (03/10):** tema 29 (L, 4 workflows), revisor
     "Coincide" en la vuelta 1, 12/12, 0 rondas. Plan
     `Archivo/asesor dentista/planes/2026-10-03-fecha-en-avisos.md` ("Medición").
   - ✅ **Piloto 3 de 3 cerrado (03/10):** tema 7 (M: 1 nodo de Codex + prompt
     de Claude), revisor "Coincide" en la vuelta 1, 7/7, 0 rondas. Plan
     `Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md` ("Medición").
   - ✅ **Regla de la decisión 7 aplicada (03/10):** Codex sigue construyendo y
     suma revisión del plan en M, Validar lo de Claude, Monitorear y
     Documentar; modelo `gpt-6.1-sol`. Ver "Resultado" y "Ampliación" en la
     decisión 7. **Sigue:** usar los papeles nuevos en el próximo trabajo real
     (candidato tema 24) y comparar monitor y documentación de Codex contra
     los de Sonnet.
8. **Monitoreo de producción:** procedimiento de la revisión diaria (decisión
   8), programado antes del 15/10 (`/schedule` si la nube llega a la API de
   n8n; si no, al iniciar la sesión del día). Paso agregado en
   `pase-a-produccion.md`, semana 3.

## Verificación

- **Escalón 1:** una sesión que solo lee AGENTS.md y el encabezado de un plan
  sabe qué etapa sigue y quién la hace.
- **Escalón 4:** Codex lee un workflow y aplica un cambio parcial; el respaldo
  existía antes; `n8n_validate_workflow` sin errores.
- **Escalón 5:** `pruebas/casos.md` corrida entera con `probar.py`; parte con
  un ✅/❌ por caso; limpieza hecha con `db.py`.
- **Escalón 7:** cancelar un turno inexistente → el bot dice que no lo
  encuentra (no "error del sistema"); regresión en verde; registro de medición
  completo.
- **Escalón 8:** una corrida a mano de la revisión diaria encuentra las
  ejecuciones fallidas reales de las últimas 24 h.
