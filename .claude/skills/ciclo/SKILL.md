---
name: ciclo
description: "Procedimiento paso a paso del ciclo de trabajo de 7 etapas del proyecto (Planificar → Construir → Validar → Probar → Monitorear → Corregir → Cerrar y aprender): cómo clasificar S/M/L, cómo lanzar a Codex, al revisor y al monitor, topes de vueltas y rondas, y qué actualizar al cambiar de etapa. Usar SIEMPRE antes de cambiar un workflow de n8n, un prompt de agente o la base: feature nueva, mejora, bug, arreglo de un hallazgo, cambio de prompt. Triggers: '/ciclo', 'arrancá el ciclo', 'seguí el plan', 'arreglá el tema N', 'construí', 'validá', 'probalo', 'cerralo'."
argument-hint: "[tema o plan a trabajar, ej. 'tema 23 de hallazgos' o 'today's plan/x.md']"
---

# /ciclo — ejecutar el ciclo de trabajo

Sos quien conduce un trabajo sobre el sistema por las 7 etapas, sin rediseñar
el proceso. Las **reglas** están en AGENTS.md, "Ciclo de trabajo" (ya cargado).
El **porqué** de cada regla está en `today's plan/ciclo-de-trabajo.md`, y solo
se lee si Dueño pregunta. Acá está el **cómo**, etapa por etapa.

Material de apoyo, que se lee cuando la etapa lo pide:
- Plantillas del plan (encabezado, encargo, casos, rondas, medición):
  `guías de escritura/3. plans/readme-plans.md`, sección
  `## Secciones del ciclo de trabajo`.
- Textos para lanzar a Codex y a los subagentes: `.claude/skills/ciclo/encargos.md`.

## Paso 0 — Ubicarse (siempre, antes de nada)

1. ¿Ya hay un plan? Buscarlo por el handoff o por el pedido (`$ARGUMENTS`).
   Si tiene encabezado de estado, **seguir desde la etapa que dice**. No volver
   a discutir decisiones ya tomadas salvo con un dato nuevo.
2. Si no hay plan:
   - **Feature o mejora** → etapa 1.
   - **Bug** (de Dueño, de Monitorear, de la auditoría nocturna o un tema de
     hallazgos sin diagnosticar) → etapa 6, a diagnosticar. Si el tema ya tiene
     la causa verificada con una ejecución, se salta el diagnóstico y va directo
     a escribir el plan con su encargo (etapa 1, con el tamaño que corresponda).
3. **Tamaño** (si hay duda, el más grande):
   - **S:** 1 nodo, sin cambiar conexiones ni prompt.
   - **M:** varios nodos de 1-2 workflows, o un cambio de prompt.
   - **L:** feature nueva, 3 o más workflows, o cambios en la base.

## Etapa 1 — Planificar (Claude Opus, con Dueño)

1. Leer el workflow real por MCP (`n8n-mcp` o `n8n-nativo`, en lectura) y las
   notas de `nodos/` del workflow. Nunca planificar contra un plan viejo.
2. Skills según el tema: `n8n-workflow-patterns`, `n8n-agents`,
   `n8n-subworkflows`, `n8n-error-handling`; si toca la base, `supabase` y
   `supabase-postgres-best-practices`. Mirar si `auditoria nocturna/patrones.md`
   ya tiene el patrón: si lo tiene, el arreglo estándar va primero.
3. Escribir el plan en `today's plan/<tema>.md` (o la Ronda N, si viene de la
   etapa 6) con la plantilla de `readme-plans.md`:
   - el **encabezado de estado**, con el `updatedAt` de cada workflow del encargo;
   - las decisiones con su porqué, y la investigación en `<tema>-proceso.md`;
   - el **encargo**: cada nodo, cada parámetro con su valor y cada conexión
     escrita una por una; qué no tocar; cuándo terminó. Con marcadores, nunca
     datos reales;
   - los **casos de prueba**: los nuevos más los de `pruebas/casos.md` del
     agente tocado ("no romper").
   - **S:** alcanzan 5 líneas en el plan del tema o en el handoff (qué nodo, qué
     cambio, qué caso).
4. Si hay un trade-off de preferencias: `council` primero y después
   `AskUserQuestion` con el trade-off de cada opción. Lo técnico con una
   respuesta mejor se decide sin preguntar.
5. **M y L:** Codex revisa el plan en solo lectura (texto en `encargos.md`,
   "Revisión del plan"). Lo que encuentre se incorpora antes de pedir el OK.
6. **Pasa con el OK de Dueño.** Marcar `[x] 1 Planificar (OK Dueño AAAA-MM-DD)`.

## Etapa 2 — Construir

**Antes, siempre Claude:**
0. **Aviso de tanda abierta**: decirle a Dueño qué workflows se van a tocar,
   para que no los edite en la pantalla de n8n hasta que se publiquen (hay un
   solo borrador por workflow).
1. Volver a listar los workflows y comparar el `updatedAt` con el del
   encabezado. Si cambió, **frenar y avisarle a Dueño** (puede estar tocándolo él).
2. `python scripts/respaldar_n8n.py <id> [...]` → respaldo en `respaldos-n8n/`.

**S (construye Claude):** `n8n-nativo` → `update_workflow`, cambios chicos por
operación sobre el borrador. Rutas con números: `updateNodeParameters` con el
nodo entero.

**M y L (construye Codex; piloto cerrado el 2026-10-03, decisión 7):**
1. Armar el encargo con el texto de `encargos.md`, "Construir (Codex)".
2. Lanzarlo en segundo plano y anotar la hora, con la línea de
   `encargos.md`, "Cómo se lanza a Codex" (`medium`, `read-only`).
3. Recibir el workflow cambiado y la lista de "Decisiones fuera del encargo".
   Copiar esa lista al plan.

**Prompts (M):** `python scripts/armar-prompt.py "<prompt>.md"`, reemplazar el
`systemMessage` en el borrador y actualizar la copia en `prompt de agentes/`.
El script también reemplaza "Dentista A-D" y "Dueño" (resuelto el 26/10).
Revisar el texto armado antes de pegarlo.

Marcar `[x] 2 Construir`. **Nadie publica todavía.**

## Etapa 3 — Validar (sin ejecutar)

1. `n8n_validate_workflow` sobre cada workflow tocado. Leer el resultado con la
   skill `n8n-validation-expert` para descartar falsos positivos (por ejemplo,
   el de `typeVersion`).
2. **Revisor que no construyó**, con el texto de `encargos.md`, "Validar
   (revisor)": si construyó Codex, subagente `Explore` con `model: "sonnet"`;
   si construyó Claude (S de más de un parámetro, prompts), Codex (`high`,
   `read-only`). En S de un solo parámetro se saltea.
3. Claude Opus clasifica cada diferencia: **gravedad** (grave / menor) y
   **origen** (hueco del encargo / error de lectura). Va a la tabla de
   diferencias del plan si construyó Codex. Un error de lectura grave que
   llegue a Probar → ese tipo de trabajo vuelve a construirlo Claude (avisar
   a Dueño).
4. Si hay diferencias graves, vuelve al constructor con la lista. **Tope: 2
   vueltas.** A la tercera, Claude revisa en persona y corrige.
5. "Coincide" → marcar `[x] 3 Validar (vuelta N)`.

## Etapa 4 — Probar (Claude, ejecutando)

1. **Anotar la hora de inicio en UTC** (`date -u`) en el plan.
2. El borrador se prueba antes de publicar:
   - una pieza suelta → `n8n-nativo` `execute_workflow` en modo `manual`;
   - un sub-workflow o agente ("When Executed by Another Workflow") →
     `execute_workflow` `manual` de `ZZ Probar sub-workflow` con
     `{workflowId, inputs}` (corre el borrador; uso en AGENTS.md, "Escribir
     en n8n");
   - workflows con Webhook, Form o Chat Trigger → también `n8n_test_workflow`.
3. Conversación completa: el bot que contesta por la bandeja es la versión
   **publicada**. Si el caso depende del borrador, pedirle a Dueño el OK para
   publicar primero (si sale mal, se vuelve con `restore_workflow_version` o
   con el respaldo). Después:
   `python scripts/probar.py <rol> "mensaje" ["otro"]`.
4. Correr los casos del plan y la regresión de `pruebas/casos.md`
   (preparación, casos y **limpieza**, siempre, aunque algo falle):
   - en S, el bloque del agente tocado;
   - en M y L, o si se tocó más de un workflow, **`casos.md` entero**;
   - los críticos (sacar, cancelar y reagendar turno) **2-3 veces**: si falla
     1 de 3, cuenta como falla.
5. Revisar en Supabase (lectura o `db.py`) lo que quedó guardado.
6. Publicar (`publish_workflow`) **solo con el OK de Dueño**, si no se publicó
   en el punto 3. Si son varios workflows: primero los de abajo
   (sub-workflows, Asesor) y al final el Cerebro, en la misma sentada. Antes
   de publicar el Cerebro, una pasada por la bandeja con todo lo demás ya
   publicado.
7. Marcar `[x] 4 Probar (inicio HH:MM UTC)`.

## Etapa 5 — Monitorear (Codex, en segundo plano)

1. Lanzar a Codex (`medium`, `read-only`) con el texto de `encargos.md`,
   "Monitorear": recibe la hora de inicio, los IDs de los workflows tocados y
   la lista de casos. Si Codex no está disponible, el mismo texto va a un
   subagente `Explore` con `model: "haiku"` (tarea mecánica: no juzga, solo
   reporta).
2. Devuelve un parte de una línea por caso. Copiarlo al plan con la plantilla
   "Parte de monitoreo".
3. Todo ✅ → etapa 7. Algún ❌ → etapa 6. Marcar `[x] 5 Monitorear`.

## Etapa 6 — Corregir (Claude Opus)

1. **Ejecuciones reales antes de teorizar:** `n8n_executions` `list` →
   `get` en modo `error` o `filtered`. Si son muchas, las lee un subagente
   Sonnet y devuelve un resumen.
2. Confirmar la causa contra el workflow real (`get_node`, `validate_node`),
   no contra un plan.
3. Explicarle la causa a Dueño en palabras simples, con la ejecución que la
   muestra.
4. Escribir la **Ronda N** en el mismo plan (plantilla de `readme-plans.md`):
   causa, encargo y pruebas a repetir. Vuelve a la etapa 2.
5. **Tope: 3 rondas por la misma falla.** A la tercera, es de diseño: vuelve a
   la etapa 1.

## Etapa 7 — Cerrar y aprender (solo con todo en ✅)

1. **Aprender (Claude Opus):** cada falla de esta vuelta termina en uno de dos
   lugares:
   - si se ve leyendo el workflow → patrón en `auditoria nocturna/patrones.md`;
   - si solo se ve ejecutando → caso nuevo en `pruebas/casos.md`.
2. **Documentar (Codex, `medium`, `workspace-write`):** con el texto de
   `encargos.md`, "Documentar": notas en `nodos/`, `index/` si cambian las
   conexiones, y la fila en `project status/node-list-sistema.md` con el
   `updatedAt`. Claude revisa el `git diff`, también buscando texto perdido
   (rol, notas, historial), y corre `check_datos.py` antes de seguir. Si Codex no está disponible: subagente `general-purpose` con
   `model: "sonnet"`.
3. **Archivar el plan**, solo con el punto 2 completo: plan y `-proceso.md` a
   `Archivo/<flujo>/planes/<AAAA-MM-DD>[-N].md`. Recién ahí se sacan de
   `today's plan/`.
4. **Hallazgos:** si el trabajo arreglaba un tema de
   `hallazgos-documentacion.md` (u otro registro), marcarlo ✅ con la fecha y el
   plan archivado.
5. **Handoff y memoria.** Avisarle a Dueño qué se tocó y pedirle **1 mensaje
   real por WhatsApp** (y los audios, si aplica).
6. Marcar `[x] 7 Cerrar y aprender`.

## Reglas que no se negocian

1. No se rediseña el ciclo dentro de una tarea: se anota y se discute aparte.
2. Quien construye no valida su propio trabajo.
3. Codex no publica ni ejecuta. Nadie publica sin el OK de Dueño.
4. Antes de escribir: `updatedAt` re-listado + respaldo. Si cambió, frenar.
5. Solo `n8n-nativo` escribe en n8n. `n8n-mcp` es para leer, validar y testear.
6. Validar nunca ejecuta. Probar siempre deja anotada la hora de inicio.
7. Limpieza de `pruebas/casos.md` al final de toda prueba. Una renegociación
   `pendiente` olvidada secuestra mensajes.
8. Topes: 2 vueltas de validación; 3 rondas de corrección por la misma falla.
9. El encabezado de estado se actualiza **en el mismo momento** en que se
   cambia de etapa, no al final de la sesión.
10. Nada real en el repo: los encargos y los casos van con marcadores.
