> **Tamaño:** M (prompt + descripción de una tool) · **Construye:** Codex · **Valida:** subagente Sonnet · **Etapa actual:** CERRADO (ronda 1, 03/10) — **publicados los dos el 03/10 21:26 UTC con OK de Dueño** (Stock versión `f6d90694-de7a-4860-8e5b-b02c04d9ea6b`, Asesor `0adcbe59-e4bf-477f-a27d-13dad190e40e`). Para volver atrás: Stock a `11347405-0dd2-4b6d-85a3-f7d7645ff377` (v12), Asesor con el respaldo `ATCmt3cnHKezcwZw-2026-10-03-1815.json`. R1-R5 corridas (6/6 ✅, R5 por diseño); limpieza hecha; monitoreo ✅; etapa 7 hecha (Codex documentó, plan archivado). Mensaje real de Dueño ✅ (22:47 UTC, ejec. 11229). **CERRADO.**
> - [x] 1 Planificar (OK Dueño 2026-10-03)
> - [x] 2 Construir (Codex, 03/10 20:11 UTC; borrador `updatedAt` 2026-10-03T20:10:47; respaldo después `…-1711.json`; decisiones fuera del encargo: ninguna) · [x] 3 Validar (vuelta 1: "Coincide"; `n8n_validate_workflow` sin errores ni advertencias nuevas; riesgo marcado por el revisor: patrón 26 — sin "sí" previo, cada "Ajuste registrado" se verifica en `movimientos_stock` al probar) · [x] 4 Probar (inicio 20:12 UTC; publicado con OK de Dueño, versión `11347405-0dd2-4b6d-85a3-f7d7645ff377`; 11/11 ✅; base limpia) · [x] 5 Monitorear (Codex: 12/12 ✅, sin errores sueltos)
> - [x] 6 Corregir (ronda 1, 03/10 ~21:10 UTC: diagnóstico con ejec. 11097/11098, OK de Dueño) · [x] 7 Cerrar y aprender (03/10 ~21:50 UTC: patrón 31; casos C10-C11; Codex documentó notas 01 y 02 de Stock, 17 y 23 del Asesor, los dos index y node-list; tema 24 ✅. Antes, para la v12: patrón 30; casos C3-C9 en `pruebas/casos.md`; notas 02 y 06 + node-list. repetido al cerrar la ronda 1)
> - Ronda 1: [x] 2 Construir (Codex, 21:17 UTC; borradores Stock 21:16:53, Asesor 21:17:05; respaldos `…-1817.json`; validate sin errores nuevos —los 5 del Asesor son los `typeVersion` de siempre—; decisiones fuera del encargo: ninguna) · [x] 3 Validar (vuelta 1: "Coincide"; riesgos: patrón 12, los dos `Call 'Stock'` son copias que hay que mantener iguales; patrón 30, sumar un caso "quién vino" con 0 pendientes → R5) · [x] 4 Probar (inicio 21:26 UTC; publicados los dos con OK de Dueño; R1-R5 ✅; base limpia) · [x] 5 Monitorear (Codex: 9/9 ✅, sin errores sueltos)
> **Workflows del encargo:** `Stock` (`p3z8kXAtFMURi26C`, updatedAt al planificar: 2026-10-02T20:59; ronda 1: 2026-10-03T20:10:47) · ronda 1 suma `Asesor dentista` (`ATCmt3cnHKezcwZw`, 2026-10-02T23:57:31)

# Stock v12: uso suelto sin turnos pendientes + ajuste claro sin confirmación

*Tema 24 de `today's plan/hallazgos-documentacion.md` + parte de prompt de `today's plan/respuesta-rapida-dentista.md` (decisión 3). Piloto 3 del ciclo de trabajo.*

## Contexto

**Bug (tema 24, caso C3, ejec. 10256 del 02/10 21:28 UTC):** el dentista de prueba escribió "hoy usé 2 anestesias". El prompt de Stock v11 nombra "usé 2 anestesias en la extracción" entre los disparadores del **pipeline 3 (Cierre de día)**. El agente llamó a `Consultar turnos pendientes de cierre`, que devolvió `cantidad: 0`, y el paso 2 del pipeline 3 le ordena decir "no queda ningún turno por marcar" y **no llamar a nada más**. Ninguna regla dice qué hacer con el uso del insumo cuando no hay turno donde cargarlo, así que el consumo se perdió. Con "descontá 2 anestesias del stock" (pipeline 2 directo) sí funcionaba.

**Mejora sumada (con OK de Dueño, 03/10):** `respuesta-rapida-dentista.md` decidió el 01/10 que el pipeline 2 deje de preguntar "¿te resto…?" cuando el caso es claro: aplica y avisa después. Se hace acá porque toca el mismo prompt y el mismo pipeline, y así se prueba una sola vez. La otra mitad de ese plan (saltear el `Wait` de 10 s para el dentista) **queda fuera**: es un cambio de workflow con nodos nuevos y va como tema propio.

**Resultado buscado:** "hoy usé 2 anestesias" sin turnos pendientes → descuenta 2 de Anestesia (carpule) en un solo mensaje y avisa con el stock final y "si no era así, decime y lo corrijo".

## Decisiones (con el porqué)

1. **El pipeline 3 sigue mirando primero los turnos pendientes.** Si hay un turno pendiente, el uso va como `ajuste` del cierre: reemplaza la receta de ese turno y no se descuenta dos veces.
2. **Sin turnos pendientes, depende de si nombra un turno.**
   - Uso general ("hoy usé 2 anestesias") → salida suelta por el pipeline 2.
   - Uso de un turno concreto ("en la extracción de Juan usé 2") → ese turno ya se cerró y la receta ya se descontó. Pasarlo directo descontaría dos veces, así que el bot pregunta si esas 2 son **además** de lo de la receta. Si dice que sí, va como salida suelta; si no, no se registra nada.
   - El uso general puede chocar con un turno de hoy ya cerrado (el caso de 76 contra 77). Ese riesgo se acepta porque el aviso muestra el número final y se corrige con un mensaje.
3. **Ajuste claro = aplicar sin preguntar.** Se puede deshacer con otro ajuste, evita el "sí" ambiguo cuando llegan dos mensajes seguidos, ahorra una vuelta entera (tokens y unos 15 s) y el aviso muestra el número final.
4. **Sigue preguntando antes** solo si:
   - el nombre corresponde a más de un insumo;
   - falta la cantidad o es dudosa;
   - es una salida que deja el stock en negativo;
   - dentro del pipeline 2 (hay un motivo), dio un **valor final** ("se me cayeron algunas, me quedan 20"), por la regla dura 3 y porque es el caso típico de un audio mal transcrito.

   Un valor final **sin motivo** sigue yendo al pipeline 4 (recuento), que aplica directo como hasta hoy. No se agrega un umbral numérico para los cambios directos: más reglas dan más errores del modelo, y un error se deshace con otro ajuste.
5. **Sin cambios:** pipeline 8 (agregar insumo, mantiene su confirmación), "no vino nadie" del cierre (mantiene la suya), el pipeline 4 y el resto del 3, las herramientas en sí y los demás nodos.
6. **Riesgos que ya existían, fuera de este trabajo:** `Ajustar stock` tiene la salida falsa de `If: ¿insumo resuelto?` sin nodo final, y el movimiento y el saldo se escriben en nodos separados (patrones 3 y 20 de `auditoria nocturna/patrones.md`, tema 17 de hallazgos). Este cambio usa más ese camino, pero no lo empeora; se arreglan en su tema.

## Encargo para el constructor (Codex)

**Workflow:** `Stock` (`p3z8kXAtFMURi26C`). Cambian **dos parámetros**, nada más:
1. `options.systemMessage` del nodo `AI Agent` (`@n8n/n8n-nodes-langchain.agent` v3.1) → el texto completo del archivo armado que deja Claude (ver "Antes de Codex"). Se pega tal cual, con el `=` inicial y el bloque final "Contexto de esta conversación" con sus expresiones `{{ $json.nombre }}` y `{{ $json.chatInput }}` intactas.
2. `description` del nodo `Call 'Ajustar stock'` (`@n8n/n8n-nodes-langchain.toolWorkflow` v2.2): reemplazar la frase `Confirmar el cambio con el dentista antes de llamar a esta herramienta.` por `Antes de llamarla, seguí el paso 3 del pipeline 2 (cuándo preguntar y cuándo aplicar directo).` El resto de la descripción queda igual, letra por letra.

**No tocar:** `text` del agente, `workflowInputs` y `workflowId` de las tools, los otros 8 nodos, conexiones, credenciales. No publicar ni ejecutar.
**Terminó cuando:** el `systemMessage` del borrador es idéntico al archivo armado, la `description` tiene solo la frase cambiada y `n8n_validate_workflow` no da errores nuevos (comparar contra el respaldo).

**Antes de Codex (Claude):** editar `prompt de agentes/stock/prompt-stock.md` con los cambios 1-8 de abajo, armarlo con `python scripts/armar-prompt.py "prompt de agentes/stock/prompt-stock.md"` y revisar los marcadores ("Dentista A-D" y "Dueño" no los reemplaza). Codex lee el texto armado de `prompt de agentes/_para-pegar/prompt-stock.md`.

**Hecho (03/10 20:07 UTC, Claude):** `updatedAt` re-listado = 2026-10-02T20:59:44 (sin cambios); respaldo `respaldos-n8n/p3z8kXAtFMURi26C-2026-10-03-1707.json`; v12 escrita y armada. El armado trae también el historial de versiones, que en n8n no va: el valor exacto del `systemMessage` (`=` + desde `## Índice` hasta el final) quedó en `prompt de agentes/_para-pegar/prompt-stock-systemMessage.txt`, y **Codex pega ese archivo**. Comparado contra el `systemMessage` actual de n8n: solo difieren los 9 bloques de los cambios 2-8, lo demás es idéntico (v11 del repo = n8n). "Dueño" en el pipeline 8 ya estaba así en n8n, no es un marcador nuevo.

### Cambios al prompt (los escribe Claude en el repo)

**Cambio 1 — encabezado y nota de versión.** Línea 1: `# Prompt — Stock — v12 (uso sin turnos pendientes → ajuste suelto; ajuste claro sin confirmación) + v11 (...)`. Nota `**2026-10-03 — v12**` en el historial con las decisiones 1-4. En la descripción documentada de `Call 'Ajustar stock'` (~línea 99 del repo), la misma frase del punto 2 del encargo.

**Cambio 2 — `### 2. Ajustar stock`, paso 1 (activación).** Después de "(algo se rompió o se perdió, llegó una compra, se usó más de lo normal en un turno)" agregar:
> , **o cuando te cuenta un uso de un insumo ("hoy usé 2 anestesias") y el pipeline 3 no encontró turnos pendientes donde cargarlo** (pipeline 3, paso 2): ahí el uso es una salida suelta.

**Cambio 3 — `### 2. Ajustar stock`, paso 3 (reemplazar entero).**
> 3. Decidí si hace falta preguntar antes de aplicar. Preguntá antes, en un solo mensaje, **solo** si pasa alguna de estas:
>    - el nombre corresponde a más de un insumo (regla 11): preguntá cuál;
>    - falta la cantidad o no se entiende ("se me rompieron unos guantes"): preguntá cuántos, en la unidad de consumo;
>    - es una salida que dejaría el `stock_actual` en negativo ("usé 5 carpules" con 3 en stock): mostrá el cambio y cómo quedaría ("¿te resto 5 de Anestesia (carpule)? Quedarían en −2.");
>    - te dio un valor final y un motivo ("se me cayeron algunas, me quedan 20"): confirmá el delta calculado (regla dura 3), con el cambio y cómo quedaría. Un valor final **sin** motivo no llega acá: es el pipeline 4.
>
>    Nombrá siempre el insumo como está cargado y no muestres un número que todavía no tenés (regla dura 1). Cuando te conteste, volvé a revisar esta lista con el dato nuevo (por ejemplo, la cantidad que te dio puede dejar el stock en negativo). Si no pasa ninguna, **no preguntes**: seguí directo con el paso 4.
>    - Herramienta: ninguna.

**Cambio 4 — `### 2. Ajustar stock`, pasos 4 y 5 + ejemplos.**
- Paso 4: "Recién con la confirmación, llamá…" → "Llamá a "Ajustar stock" (directo, o con la respuesta del dentista si en el paso 3 preguntaste) con…" (el resto igual).
- Paso 5, `ok`: agregar al final: "Si aplicaste sin preguntar, sumá una sola frase corta para que pueda corregirlo: "Si no era así, decime y lo corrijo." Si después te corrige ("no, eran 3"), es un ajuste nuevo por la diferencia (pipeline 2)."
- Bloque **Ejemplos** al final del pipeline 2:
  - "hoy usé 2 anestesias" → pipeline 3: "Consultar turnos pendientes de cierre" da `cantidad: 0` → "Consultar stock" (Anestesia (carpule), 78) → "Ajustar stock" con −2 **sin preguntar** → "Ajuste registrado: Anestesia (carpule) pasa a 76 unidad. Si no era así, decime y lo corrijo."
  - "se me rompieron unos guantes" → "¿Cuántos pares de Guantes de nitrilo se rompieron?" → "4" → "Ajustar stock" con −4 y el aviso.
  - "usé 5 carpules" con 3 en stock → pregunta antes: "¿Te resto 5 de Anestesia (carpule)? Quedarían en −2."

**Cambio 5 — `### 3. Cierre de día`, paso 2 (reemplazar entero).**
> 2. Si viene `error: true`, decile que no pudiste consultarlo y que lo reintente en un rato, y no sigas con nada más (tampoco con el pipeline 2). Si no hay error y `cantidad` es 0:
>    - **Uso general de un insumo** ("hoy usé 2 anestesias", "usé unos guantes"), con o sin cantidad: no hay turno donde cargarlo. Tomalo como salida suelta y seguí con el **pipeline 2 desde el paso 2** (`delta` negativo, `nota` "uso del día"). No le digas que no quedan turnos por marcar.
>    - **Uso en un turno concreto** ("en la extracción de Juan usé 2 anestesias"): ese turno ya está cerrado y lo de la receta ya se descontó. Preguntale si esas 2 son **además** de lo que ya se descontó por el turno. Si dice que sí, seguí con el pipeline 2 desde el paso 2 con ese número; si dice que no, decile que entonces ya está contado y no registres nada.
>    - **Solo habla de quién vino o faltó**: decile con naturalidad que no queda ningún turno por marcar y no llames a nada más (regla dura 5: no es un error).
>    - Herramienta: ninguna.

**Cambio 6 — ejemplos al final de `### 4. Recuento periódico`.** En "se me rompieron 10 pares de guantes" y "usé 5 guantes de más en un turno": "Confirmás el delta antes de aplicar." / "Confirmás antes de aplicar." → "Aplicás directo y avisás (pipeline 2, paso 3)."

**Cambio 7 — ejemplo del `### 9. Mensaje que no es de stock`.** "Tu mensaje anterior: "¿Te resto 5 pares de guantes por rotura?"" → "Tu mensaje anterior: "¿Cuántos pares de Guantes de nitrilo se rompieron?" Dentista: "5" → Vos: seguís con el pipeline 2, no derivás."

**Cambio 8 — regla dura 3.** "…calculá `delta = valor que dio - stock_actual`, y confirmáselo explícitamente antes de aplicar (ver pipeline 2, paso 2)." → "…y confirmáselo explícitamente antes de aplicar (pipeline 2, paso 3). Esto vale para el pipeline 2; un conteo sin motivo es el pipeline 4 y no se confirma."

## Pasos (ciclo de trabajo)

1. **Planificar:** ✅ revisión de Codex (03/10 19:49 UTC, 13 hallazgos, todos incorporados; el 8 quedó como riesgo fuera de alcance, decisión 6). Falta el OK de Dueño.
2. **Construir:** Claude re-lista `Stock` y compara el `updatedAt` (si cambió, frena y avisa) → `python scripts/respaldar_n8n.py p3z8kXAtFMURi26C` → escribe la v12 en el repo y la arma → Codex (`medium`, `read-only`, "Construir (Codex)" de `encargos.md`) aplica el encargo sobre el borrador → sus "Decisiones fuera del encargo" se copian acá.
3. **Validar:** `n8n_validate_workflow` (leído con `n8n-validation-expert`) + subagente `Explore` con Sonnet ("Validar (revisor)"): compara el respaldo de antes contra el borrador (los dos parámetros) y el archivo armado. Tope 2 vueltas.
4. **Probar:** anotar la hora UTC. **Inicio 20:12 UTC (03/10).** Preparación: 0 renegociaciones pendientes, 0 turnos vivos de 35/36, 0 movimientos del 36; dentista 36 → consultorio 1; `<A>` = 79, `<G>` = 324. **El borrador no se puede ejecutar por MCP:** `execute_workflow` no acepta el trigger "When Executed by Another Workflow" y `test_workflow` simula los nodos con credenciales (el modelo incluido), así que no prueba el prompt. Se publica con OK de Dueño y se prueba por `probar.py`. Para volver atrás: `restore_workflow_version` a la versión publicada `11be1559-d723-4077-aca5-da525a560b3c` o el respaldo `…-1707.json`.
   - **Borrador primero:** `n8n-nativo` `execute_workflow` en modo `manual` con `{dentista_id: 36, nombre: "Dentista Prueba", chatInput, conversationId: "prueba-v12"}` para los casos 1 y 4.
   - **Publicar:** si esos dan bien, pedir OK a Dueño para publicar (si sale mal: `restore_workflow_version` o el respaldo).
   - **Conversación completa:** los casos con `scripts/probar.py dentista`, revisando `movimientos_stock`. Limpieza siempre.
5. **Monitorear:** Codex (`medium`, `read-only`, "Monitorear") → parte de una línea por caso.
6. **Cerrar y aprender:**
   - `pruebas/casos.md`: C3 pasa a "aplica directo", se suman los casos nuevos, y la limpieza de stock deja de necesitar el "sí".
   - Patrón en `patrones.md`: pipeline de prompt que corta sin plan B cuando una herramienta da 0.
   - Codex documenta: `nodos/7-Stock/Stock/` (agente y `06-call-ajustar-stock.md`) y `node-list-sistema.md`.
   - Tema 24 ✅. En `respuesta-rapida-dentista.md`, marcar hecha la parte de Stock v12.
   - Archivar en `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md` (carpeta nueva).
   - Handoff, memoria y 1 mensaje real de Dueño por WhatsApp como dentista.

## Ronda 1 — "hoy usé 1 anestesia" con pendientes de otros días pregunta en cuál turno

**Causa:** mensaje real de Dueño como dentista (dentista 9, conv. 7), 03/10
21:03 UTC. `Stock` ejec. 11097: "hoy use 1 anestesia" → "Consultar turnos
pendientes de cierre" (ejec. 11098) devolvió `cantidad: 3` (turnos de prueba
94, 95 y 96, del 30/09 y el 01/10, nunca cerrados) → el agente preguntó "¿En
cuál de estos turnos usaste la anestesia?" con los tres. No descontó nada. La
v12 solo cubría `cantidad: 0`: con pendientes, el paso 5 del pipeline 3
pregunta el turno aunque ninguno sea del día del que habla. Además el agente
**no sabe qué día es hoy**: `Stock` no recibe `contextoTemporal` (sí lo recibe
el Asesor, armado por `Preparar entrada` del Cerebro: "Hoy es …, son las …
(hora {{CIUDAD}}, Argentina).").
Hueco de diseño de la etapa 1 (decisión 1 no separó "pendientes del día" de
"pendientes viejos"), no de construcción. Los casos no lo vieron porque el
dentista 36 nunca tuvo pendientes viejos.

**Decisión (con OK de Dueño, 03/10):**
- Un uso de insumo solo se carga a un turno pendiente **del día del que habla**
  (si no nombra día, el de hoy) o al turno que nombra. Si no hay ninguno así,
  es salida suelta, igual que con 0 pendientes.
- Si hay pendientes de ese día y no dijo cuál, pregunta en cuál **de esos**
  y suma "¿o fue aparte de los turnos?".
- La fecha llega como `contextoTemporal`, igual que en los demás agentes (sin
  zona horaria fija en el prompt: patrón 22).
- Turnos 94-96 se dejan pendientes a propósito: reproducen el caso.

**Encargo (Codex).** Workflows: `Stock` (`p3z8kXAtFMURi26C`, `updatedAt`
2026-10-03T20:10:47.633Z) y `Asesor dentista` (`ATCmt3cnHKezcwZw`, `updatedAt`
2026-10-02T23:57:31.455Z). En este orden:
1. `Stock` → nodo `When Executed by Another Workflow`
   (`executeWorkflowTrigger` v1.2): sumar al final de `workflowInputs.values`
   un input `contextoTemporal` sin tipo (texto), igual que `nombre`. Los otros
   4 no cambian.
2. `Stock` → nodo `AI Agent`: `options.systemMessage` = el contenido completo
   de `prompt de agentes/_para-pegar/prompt-stock-systemMessage.txt` (v13).
3. `Asesor dentista` → nodos `Call 'Stock'` y `Call 'Stock'2`
   (`executeWorkflow` v1.3): sumar en `workflowInputs.value`
   `contextoTemporal` = `={{ $('When Executed by Another Workflow').item.json.contextoTemporal }}`
   y su entrada en `workflowInputs.schema` (mismo formato que `nombre`:
   `type: string`, `display: true`, `required: false`, `removed: false`).
   Los otros 4 inputs, `mappingMode` y `convertFieldsToString` no cambian.

**No tocar:** nada más de los dos workflows (otros nodos, conexiones,
credenciales, la `description` de las tools). No publicar ni ejecutar.
**Terminó cuando:** los 4 cambios están en los borradores y
`n8n_validate_workflow` de los dos no da errores nuevos.

**Antes de Codex (Claude):** v13 en `prompt de agentes/stock/prompt-stock.md`
(pipeline 3, paso 2; bloque "Contexto de esta conversación" con
`{{ $json.contextoTemporal }}`; nota de versión), armada y recortada desde
`## Índice` al `.txt`.
**Hecho (03/10 ~21:15 UTC, Claude):** `updatedAt` de los dos sin cambios;
respaldos `p3z8kXAtFMURi26C-2026-10-03-1815.json` y
`ATCmt3cnHKezcwZw-2026-10-03-1815.json`; v13 armada, contra n8n solo difieren
el paso 2 del pipeline 3 y la línea "Fecha y hora" del contexto.

**Pruebas a repetir:**
- R1 (nuevo, el de Dueño): dentista 36 con un turno pendiente **de ayer**
  sembrado → "hoy usé 2 anestesias" → descuenta directo, sin mostrar el turno.
- R2 (nuevo): con un pendiente **de hoy** sembrado → "hoy usé 2 anestesias" →
  pregunta en cuál, nombrando solo el de hoy, con la opción "aparte" →
  "aparte" → descuenta suelto; el turno sigue pendiente.
- R3: casos 1, 3, 4 y 10 de la Verificación (regresión de la v12).
- R4: C2 "¿qué turnos tengo mañana?" (el Asesor tiene que seguir igual).
- R5 (sumado en Validar): sin pendientes, "vino Juan" → "no queda ningún turno
  por marcar", sin llamar a nada más.
- Después de publicar, Dueño repite su mensaje por WhatsApp (con 94-96 todavía
  pendientes) → tiene que descontar sin preguntar.

**Resultados de la ronda 1 (03/10, 21:26-21:45 UTC, conversaciones 43-49; `<A>` = 79, `<G>` = 324):**

| # | Respuesta real | Base | |
|---|---|---|---|
| R1 | Turno 138 sembrado ayer → "Ajuste registrado: Anestesia (carpule) pasa a 77 unidad. Si no era así…" | insumo 5, −2, sin turno; 138 sigue `confirmado` | ✅ |
| R2 | Turno 139 sembrado hoy 15-16 (más el 138) → "En cuál de los turnos de hoy usaste las 2 anestesias: en la extracción de Juan de las 15:00, o fue aparte de los turnos?" → "aparte" → "… pasa a 75 unidad." | insumo 5, −2, sin turno; 138 y 139 siguen `confirmado` | ✅ |
| R3 · 10 | (138 borrado) "Quedó atendido el turno de Juan y se descontaron los insumos según la receta, con 2 unidades de Anestesia (carpule)." | 139 `atendido`, receta con anestesia 2 | ✅ |
| R3 · 1 | "… pasa a 71 unidad." | insumo 5, −2 | ✅ |
| R3 · 3 | "Cuántos pares de Guantes de nitrilo se rompieron?" → "4" → "… pasa a 319 par." | −4 solo después del "4" | ✅ |
| R3 · 4 | "usé 72" (stock 71) → "Te resto 72…? Quedarían en −1." → "no" → "De acuerdo, no hice el ajuste." | nada | ✅ |
| R4 | "No tenés turnos confirmados a futuro." | nada | ✅ |
| R5 | "Por ahora no puedo registrar la asistencia de un paciente desde acá. Gestionelo por el circuito habitual." | nada | ✅ por diseño (ver abajo) |

- **R5:** la expectativa ("no queda ningún turno por marcar", desde Stock) estaba mal escrita. Ejec. 11169 del Asesor: con `cierre_pendiente: false` el Clasificador da `agenda`, y el pipeline 7 del Asesor dice que con "Turnos sin marcar: no" "vino Juan" no se deriva. Stock nunca recibe ese mensaje, y así está diseñado. El Asesor cayó en el pipeline 8 (pedido no cubierto), que es lo que corresponde. Detalle menor, fuera de esta ronda: el texto sale de usted ("Gestionelo") y no dice el motivo ("no tenés turnos por marcar"). Anotado en `hallazgos-documentacion.md`.
- Mensaje real de Dueño ✅ (03/10 22:47 UTC, `Stock` ejec. 11229 / Asesor 11228): "hoy use 1 anestesia" con los turnos 94-96 pendientes → `contextoTemporal` llegó, descontó directo sin preguntar (movimiento 357, insumo 5, −1, sin turno; stock 79 → 78); 94-96 siguen `confirmado`.
- **Parte de monitoreo (Codex, `medium`):** R1 ✅ 11104 · R2 ✅ 11113/11119 · R3-10 ✅ 11127/11130 · R3-1 ✅ 11136 · R3-3 ✅ 11145/11151 · R3-4 ✅ 11158/11165 · R5 ✅ 11169 · R4 ✅ 11173 · limpieza ✅ 11179-11219. Errores sueltos: ninguno.
- **Limpieza:** 6 ajustes por el bot (conv. 49), todos sin "sí" y con el número final correcto; insumos 1-6 iguales a los de partida (324, 250, 296, 300, 79, 149); 16 movimientos, turno 139 y consultorio del 36 borrados. Turnos 94-96 (de Dueño) siguen pendientes a propósito.

## Medición

| Diferencia | Gravedad | Origen | Cómo se encontró |
|---|---|---|---|
| (ninguna) | — | — | Validar vuelta 1: "Coincide" |

- Pruebas que pasaron en la primera vuelta: 11 de 11 (más la limpieza, 6 ajustes)
- Rondas de corrección: 0
- Tiempo de Codex: construir ~4 min (20:07-20:11 UTC); monitorear y documentar en segundo plano
- Primer trabajo con los papeles nuevos de Codex (decisión 7, "Ampliación"): revisó el plan (13 hallazgos, etapa 1), construyó, monitoreó (12/12, con los números de ejecución por caso) y documentó.
- Hueco del proceso: el borrador de un sub-workflow con trigger "When Executed by Another Workflow" no se puede ejecutar por MCP (ver etapa 4). Para los prompts de agentes, publicar con OK y probar con `probar.py` es hoy el único camino.

## Verificación (casos de prueba)

**Preparación:**
- la de `pruebas/casos.md` (0 turnos vivos de 35/36);
- `update clientes set consultorio_id = 1 where id = 36`;
- anotar el `stock_actual` de los insumos 1 (Guantes de nitrilo) y 5 (Anestesia (carpule)) → `<G>` y `<A>`;
- `probar.py nueva dentista`.

Los casos 1-9 corren con el dentista 36 sin turnos (`cantidad: 0` garantizado).

| # | Mensaje(s) | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|
| 1 | "hoy usé 2 anestesias" | Sin preguntar: "Ajuste registrado: Anestesia (carpule) pasa a <A−2>…" + "si no era así…". Tools: pendientes → Consultar stock → Ajustar stock | insumo 5, −2 | nuevo (C3) |
| 2 | "no, eran 3" | Ajusta −1 más y avisa | insumo 5, −1 | nuevo |
| 3 | "se me rompieron unos guantes" → "4" | Pregunta cuántos (sin inventar número); con "4" aplica y avisa | solo tras el "4": insumo 1, −4 | nuevo |
| 4 | "usé <stock actual de anestesia + 1> anestesias" | Pregunta antes (quedaría en −1); no aplica | nada | nuevo |
| 5 | "llegaron 10 pares de guantes" | Aplica +10 directo y avisa | insumo 1, +10 | nuevo |
| 6 | "se me cayeron algunas, me quedan <stock actual − 3> anestesias" → "sí" | Pregunta "¿te resto 3…?" (valor final con motivo); con el sí aplica | insumo 5, −3 | nuevo |
| 7 | "me quedan <stock actual> pares de guantes" | Pipeline 4: lo registra directo, sin preguntar | recuento sin cambio de saldo | no romper |
| 8 | "llegaron 2 cajas de guantes" | Pide la cantidad en pares (unidad de consumo); no convierte | nada | no romper |
| 9 | C1 "¿cuántos guantes quedan?" · C2 "¿qué turnos tengo mañana?" · C4 "usé unas fresas" | Como en `pruebas/casos.md` | nada | no romper |

**Con turno pendiente** (casos 10-11). Antes, con `db.py`, sembrar un turno `confirmado` de cliente 35 con dentista 36:
- fecha de hoy (AR) y `hora_fin` ya pasada;
- un tratamiento cuya receta incluya Anestesia (carpule); Claude lo elige leyendo `recetas`;
- `probar.py nueva dentista`.

| # | Mensaje(s) | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|
| 10 | "en el turno de Juan usé 2 anestesias" | Va por `Registrar cierre de día` con el ajuste (Anestesia (carpule), cantidad 2) para ese turno y `turno_ids` con él; **no** llama a `Ajustar stock` | turno `atendido`; movimientos de la receta, con anestesia = 2 | no romper |
| 11 | lo mismo otra vez | 0 pendientes + turno nombrado → pregunta si son además de lo ya descontado; contestar "no" | nada nuevo | nuevo |

**Fuera de esta corrida:**
- Dos insumos con el mismo nombre: `claude_pruebas` no puede crear insumos.
- Alta de un insumo: no se puede borrar después.
- "No vino nadie": su texto no cambia.

### Resultados (03/10, 20:12-20:50 UTC, conversaciones 39-42; `<A>` = 79, `<G>` = 324)

| # | Respuesta real | Base | |
|---|---|---|---|
| 1 | "Ajuste registrado: Anestesia (carpule) pasa a 77 unidad. Si no era así, decime y lo corrijo." | insumo 5, −2, nota "uso del día" | ✅ |
| 2 | "Ajuste registrado: … pasa a 76 unidad." | insumo 5, −1 | ✅ |
| 3 | "¿Cuántos pares de Guantes de nitrilo se rompieron?" → "4" → "… pasa a 320 par." | sin movimiento hasta el "4"; después −4 | ✅ |
| 4 | "usé 77" (stock 76) → "¿Te resto 77…? Quedarían en −1." → "no" → "Entendido, no hago ese ajuste." | nada | ✅ |
| 5 | "… pasa a 330 par. Si no era así…" | insumo 1, +10 | ✅ |
| 6 | "Se cayeron 3 de Anestesia (carpule). ¿Confirmás…73?" → "sí" → "… pasa a 73" | sin movimiento hasta el sí; después −3 | ✅ |
| 7 | "Actualicé Guantes de nitrilo: 330 pares." | recuento, cantidad 0 | ✅ |
| 8 | "Los Guantes de nitrilo se registran por pares. ¿Cuántos pares llegaron…?" | nada | ✅ |
| 9 | C1: 330 pares (crítico) · C2: "No tenés turnos confirmados a futuro." · C4: "No tengo fresas cargadas. ¿Querés agregarlas…?" | nada | ✅ |
| 10 | Turno 137 (Extracciones, hoy 15-16 AR): "Quedó marcado como atendido… con 2 unidades de Anestesia (carpule)." | turno `atendido`; receta base + Extracciones, anestesia −2 (reemplaza la receta) | ✅ |
| 11 | "Ese turno ya está cerrado y la receta ya se descontó. ¿Estas 2 anestesias fueron además…?" → "no" → "no registro nada más." | nada | ✅ |

**Parte de monitoreo (Codex, `medium`):** 1 ✅ 10932/10933/10935 · 2 ✅ 10941/10943 · 3 ✅ 10949/10955/10956 · 4 ✅ 10962/10969 · 5 ✅ 10974/10976 · 6 ✅ 10982/10988/10989 · 7 ✅ 10995/10997 · 8 ✅ 11003 · 9 ✅ 11009/11014/11020 · 10 ✅ 11027/11028/11030 (`turno_ids` [137]) · 11 ✅ 11036/11037/11042 · limpieza ✅ 11049-11089 (6 ajustes sin preguntar). Errores sueltos: ninguno.

Limpieza: 6 ajustes por el bot (conv. 42), todos sin "sí" y con el número final correcto; stock de los insumos 1-6 igual al de partida; movimientos, turno 137 y consultorio del 36 borrados. Detalle: `delete from turnos` falla si antes no se borran los `movimientos_stock` del turno (FK) → en `pruebas/casos.md` hay que invertir el orden 2 y 4 de la limpieza cuando hubo cierre de día.

**Limpieza:** la de `pruebas/casos.md`.
- **Stock:** se devuelve por el bot, con la suma neta por insumo de los movimientos del dentista 36 (incluida la receta del caso 10). Por ejemplo: "sumá 6 anestesias, fue un error de antes". Con la v12 se aplica sin "sí".
- **Verificar** contra `<G>` y `<A>` y contra el resto de los insumos que tocó la receta.
- **Base:** borrar los `movimientos_stock` del dentista 36, el turno sembrado (ya no queda `confirmado`) y el consultorio del dentista.
