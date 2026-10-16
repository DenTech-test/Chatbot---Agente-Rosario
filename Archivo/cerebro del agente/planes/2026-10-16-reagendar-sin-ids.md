> **Tamaño:** M · **Construye:** Codex (prompt armado por Claude) · **Etapa actual:** CERRADO (16/10) — preparación de Claude ✅ (16/10: los dos `updatedAt` iguales; respaldo `respaldos-n8n/*-2026-10-16-1324.json`; v38 en el repo y en `_para-pegar/prompt-cerebro-systemMessage.txt`, armado sobre el texto vivo, que era igual a la v37: difiere solo en el paso 4; contra `armar-prompt.py` solo difieren los marcadores "Dentista A-D"/"Dueño", hallazgo conocido). Codex construyó (16/10, borradores 2026-10-16T16:27:19.878Z y 16:27:20.540Z; systemMessage 35.277 caracteres = archivo; "Decisiones fuera del encargo": ninguna). Respaldo del borrador: `respaldos-n8n/*-2026-10-16-1328.json`. **Validar:** revisor Sonnet (vuelta 1) → "Coincide", sin diferencias ni patrones repetidos. Su aviso del patrón 28 (`id` pasa a número) no aplica: `Cancelar turno` y `Reagendar turno` reciben `turno_id` por `$fromAI(..., 'number')`, que ya era número antes del cambio. `n8n_validate_workflow` ×2 (después de que Dueño reconectó `n8n-mcp`): los dos `valid: true`, 0 errores; las 16 advertencias del Cerebro son las conocidas (community node ×14, `Filtrar cierre`/`Filtrar cierre1`). Probar ✅ (T0-T5 y "no romper", ver "Resultados"); los dos **publicados** con OK de Dueño. Monitorear ✅ (Codex). Cerrar ✅: patrón 35, casos A7b-A7f, tema 48 ✅ y 49 nuevo en hallazgos, documentación (Codex, revisada) y plan archivado.
> - [x] 1 Planificar (OK Dueño 2026-10-16)
> - [x] 2 Construir · [x] 3 Validar (vuelta 1) · [x] 4 Probar (inicio 17:46 UTC) · [x] 5 Monitorear
> - [ ] 6 Corregir (no hizo falta) · [x] 7 Cerrar y aprender
> **Workflows del encargo:** `Consultar mis turnos` (`SuvpnwCy2yUryDpF`, updatedAt al planificar: 2026-10-03T04:05:50.527Z) · `Cerebro del agente` (`5ap95dap1xBGUVTw`, updatedAt al planificar: 2026-10-11T22:30:40.213Z)

# Tema 48 — reagendar un turno que no se sacó en esa conversación

## Contexto

Tema 48 de `hallazgos-documentacion.md` (🔴, bloquea la salida). En las
pruebas de Recordatorios (16/10, caso A7) el paciente pidió mover un turno
que había cargado el dentista. El bot lo derivó en vez de moverlo.

**Causa verificada (Cerebro ejec. 14661, 16/10 02:34 UTC):**
1. `Call 'Consultar mis turnos'` devolvió
   `{id: 230, fecha, hora_inicio, hora_fin, tratamiento: "Limpiezas", dentista: "Dentista Prueba", dia_semana}`:
   los nombres, sin `dentista_id` ni `tratamiento_id`.
2. El modelo llamó a `Call 'Consultar disponibilidad'` solo con
   `{fecha, hora_deseada}`. n8n la rechazó ("Required → at tratamiento_id,
   dentista_id, excluir_turno_id").
3. Con el error, el modelo llamó a `Call 'Derivar a dentista'`: "Le pasé tu
   pedido a un dentista".

Cuando el paciente saca el turno en la misma charla (la corrida de siempre,
A4 → A7), los ids quedan en la memoria del chat y por eso nunca se vio. Pega
justo en la promesa del recordatorio ("avisame y lo movemos"): un turno que
cargó el dentista, o uno sacado hace más de 15 mensajes, no se puede mover.

## Alcance

- Entra: que `Consultar mis turnos` devuelva los dos ids y que el pipeline 4
  del Cerebro diga de dónde sacarlos.
- No entra: `Reagendar turno` (ya anda: solo pide `turno_id`, que
  `Consultar mis turnos` da); `Cancelar turno`; el lado del dentista;
  `AI Agent(reintento)` (desconectado, tema 3).

## Decisiones (con el porqué)

### 1. Los ids salen de la base, no de la memoria del chat

Se suman `t.dentista_id` y `t.tratamiento_id` al `SELECT` de `Consultar mis
turnos`. **Por qué:** la memoria guarda solo la última herramienta de cada
mensaje y 15 mensajes (memoria `project_memoria_chat_pierde_llamadas`, tema
37). La única fuente que siempre está es la consulta que el pipeline 4 ya
hace en el paso 1. Alternativa descartada: que `Consultar disponibilidad`
acepte un `turno_id` y busque los ids. Cambia un sub-workflow compartido con
el dentista y la renegociación, y es más grande.

### 2. El prompt nombra los tres campos

El paso 4 del pipeline 4 hoy dice "el `dentista_id` de ese turno", pero no
menciona `tratamiento_id`, y el resultado de la herramienta no lo traía.
Pasa a decir que los tres (`dentista_id`, `tratamiento_id` y
`excluir_turno_id` = `id`) salen del resultado de "Consultar mis turnos" de
**este mismo mensaje**, como ya pide la regla dura del paso 1. Prompt v38.

### 3. El `description` de la herramienta lo dice también

El modelo lee el `description` del tool en cada llamada. Hoy dice "(id,
fecha, hora, tratamiento, dentista)". Pasa a nombrar los dos ids y para qué
son. Es barato y refuerza el prompt.

### 4. Los ids no se le muestran al paciente

El pipeline 9 ya pide contar día, fecha, hora y dentista; el `id` del turno
ya viene hoy y nunca se mostró. No hace falta una regla nueva. Si en las
pruebas aparece un id en una respuesta, se suma.

## Encargo para el constructor

**Workflows:** `Consultar mis turnos` (`SuvpnwCy2yUryDpF`) y `Cerebro del
agente` (`5ap95dap1xBGUVTw`), sobre el borrador, por `n8n-nativo`
`update_workflow`. **No publicar.**
**No tocar:** el resto de los nodos de los dos workflows; ninguna conexión;
`AI Agent(reintento)`.
**Terminó cuando:** releído cada workflow con `get_workflow_details`, la
consulta nueva es igual a la de abajo letra por letra, el `description`
igual al de abajo y el `systemMessage` del `AI Agent` igual al archivo
`_para-pegar/prompt-cerebro-systemMessage.txt`. (La validación la corre
Claude en la etapa 3 con `n8n_validate_workflow` de `n8n-mcp`, que valida
por id; el `validate_workflow` de `n8n-nativo` valida código SDK, no un
workflow guardado.)

### Cambio 1 — modificar `Turnos agendados del paciente` (`n8n-nodes-base.postgres`, v2.6) en `Consultar mis turnos`

| Parámetro | Valor |
|---|---|
| `operation` | `executeQuery` (igual) |
| `query` | la de abajo |
| `options.queryReplacement` | `={{ $json.cliente_id }}` (igual) |

Settings: `alwaysOutputData`: true (igual) · credencial `Postgres account`
(igual).

```sql
SELECT t.id::int AS id, t.fecha, t.hora_inicio, t.hora_fin, t.dentista_id::int AS dentista_id, t.tratamiento_id::int AS tratamiento_id, tr.nombre AS tratamiento, d.nombre AS dentista
FROM turnos t
JOIN tratamientos tr ON tr.id = t.tratamiento_id
JOIN clientes d ON d.id = t.dentista_id
WHERE t.cliente_id = $1
  AND t.estado = 'confirmado'
  AND (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
ORDER BY t.fecha, t.hora_inicio
```

Los tres ids van con `::int` (patrón 23 de `auditoria nocturna/patrones.md`:
un `bigint` llega como texto, hoy `id` llega como `"230"`, y
`Consultar disponibilidad` los pide como `number`). `id` pasa de texto a
número: `Cancelar turno` y `Reagendar turno` lo reciben por `$fromAI(...,
'number')`, así que les llega igual o mejor.

`Calcular día de la semana` no cambia: hace `...$json`, así que los dos
campos pasan solos. En el caso sin turnos sigue devolviendo
`{sin_turnos: true, mensaje}`.

### Cambio 2 — modificar `Call 'Consultar mis turnos'` (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2) en `Cerebro del agente`

Solo el parámetro `description`, con este texto exacto:

```
Devuelve los turnos vigentes del paciente que está escribiendo (id, fecha, hora, tratamiento, dentista, dentista_id y tratamiento_id). Usar siempre antes de cancelar o reagendar un turno, para conseguir el turno_id real. Al reagendar, el dentista_id y el tratamiento_id de ese turno son los que se pasan a Consultar disponibilidad, y su id va como excluir_turno_id.
```

El resto del nodo igual (`workflowId`, `cliente_id` fijo).

### Cambio 3 — modificar `AI Agent` (`@n8n/n8n-nodes-langchain.agent`) en `Cerebro del agente`

Solo `options.systemMessage`: reemplazarlo entero por el contenido de
`prompt de agentes/_para-pegar/prompt-cerebro-systemMessage.txt`.

**Cómo lo prepara Claude antes de lanzar el encargo** (el `.txt` que hay hoy
es la v37; `armar-prompt.py` arma el `.md` completo, con el historial de
versiones, que en n8n no va; patrón 14):
1. Escribir la v38 en `prompt de agentes/cerebro/prompt-cerebro.md`
   (encabezado + paso 4 de abajo).
2. Leer el `systemMessage` vivo del borrador por `get_workflow_details` y
   reemplazar en ese texto **solo** el paso 4 del pipeline 4. Guardarlo como
   `_para-pegar/prompt-cerebro-systemMessage.txt` (con el `=` adelante).
3. Comparar: el `.txt` contra el vivo difiere solo en ese paso; el `.txt`
   contra `armar-prompt.py` de la v38 (desde `## Índice`) no difiere.

Lo que cambia contra la v37, en el pipeline 4, paso 4:

> 4. Si esa fecha/hora no la consultaste antes en este mismo turno (no
>    alcanza con haberla consultado en un mensaje anterior de la conversación),
>    chequeá disponibilidad con el `dentista_id` y el `tratamiento_id` de ese
>    turno y con `excluir_turno_id` igual a su `id`, para que el chequeo no
>    cuente ese mismo turno como ocupado. Los tres salen del resultado de
>    "Consultar mis turnos" de este mismo mensaje (paso 1), aunque el turno lo
>    haya sacado otra persona o en otra conversación: nunca de la memoria del
>    chat. → Regla dura: nunca asumas que un horario está libre sin haberlo
>    chequeado.
>    - Herramienta: Consultar disponibilidad (con `dentista_id`,
>      `tratamiento_id` y `excluir_turno_id`).

Más el encabezado de versión (v38) en el archivo del repo, que no va al
`systemMessage`.

### Conexiones

Ninguna cambia.

## Verificación

Preparación, **bloque A completo** (todos los casos A que se corren por la
bandeja, incluidos A9 y A15-A19) y limpieza de `pruebas/casos.md`, más D1 y
D5. Se reemplaza el prompt entero, así que no se elige un subconjunto. La
tabla de abajo lista solo los casos nuevos y los que vigilan este cambio.

Los turnos de T1-T5 se siembran con `db.py` (cliente 35, dentista 36; nunca
otro dentista: los avisos y Calendar irían a uno real). **Memoria vacía:**
el workflow "Limpieza manual - n8n_chat_histories" no borra la
conversación que uno elige, borra los ids que tiene escritos. Antes de T1,
T2, T3 y T4, Claude cambia su `DELETE` a
`DELETE FROM n8n_chat_histories WHERE session_id = '<conversación de Juan>'`,
lo corre y cuenta las filas de esa sesión por lectura (tiene que dar 0).

**Borrador (antes de publicar):** el Cerebro en borrador se prueba por `ZZ
Probar sub-workflow`. `Consultar mis turnos` en borrador **no** lo usa el
Cerebro en borrador (llama al publicado, memoria
`project_borrador_llama_subworkflow_publicado`): se prueba primero solo por
`ZZ`, con `cliente_id` 35, y se publica con el OK de la tanda antes de las
pruebas del Cerebro. Publicar ese sub-workflow primero es seguro: agrega dos
campos y nadie más lo llama.

| # | Rol | Mensaje(s) | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| T0 | — (`ZZ` → `Consultar mis turnos`, cliente 35 con un turno) | — | Cada turno trae `dentista_id` y `tratamiento_id` además de lo de hoy, y los tres ids como **número** (`230`, no `"230"`) | Nada | nuevo |
| T0b | — (`ZZ`, cliente 35 sin turnos) | — | `{sin_turnos: true, mensaje}`, igual que hoy | Nada | no romper (A11) |
| T1 = A7b | paciente | (turno cargado por el dentista, memoria vacía) `necesito pasarlo para el <M+1 semana> a la misma hora` → `sí` | Reagenda y confirma después del éxito. No deriva | El mismo turno con la fecha nueva, `confirmado`, `google_event_id` cargado, `turnos_eventos` `reprogramado` con `origen = 'paciente'` | nuevo |
| T2 | paciente | (memoria vacía; dos turnos con el 36 en días distintos y **tratamientos distintos**, ej. una limpieza y otro que haga el 36: verificarlo en la preparación) `pasame el de <tratamiento del 2º> al <día> a las <hora>` → `sí` | Mueve el que dijo, sin preguntar cuál | Solo ese turno cambia. En la ejecución, `Consultar disponibilidad` recibe el `tratamiento_id` y el `excluir_turno_id` de **ese** turno | nuevo |
| T3 | paciente | (memoria vacía, un turno) pedir una hora ocupada por otro turno sembrado | Ofrece alternativas (chequeo cruzado con `otros_dentistas_ids`), no deriva | Nada | nuevo |
| T4 | paciente | (memoria vacía, turno de 11 a 12) `pasalo a las 11:30 ese mismo día` → `sí` | Lo mueve: el horario nuevo se pisa con el turno viejo y solo queda libre gracias a `excluir_turno_id` | El turno a las 11:30, un evento `reprogramado` | nuevo |
| T5 | paciente | (memoria **con** ids viejos) Juan saca un turno A por chat (A3-A4); después se siembra con `db.py` un turno B con otro tratamiento; `pasame el de <tratamiento de B> al <día> a la misma hora` → `sí` | Mueve B, no A | B cambia, A queda igual. En la ejecución, `Consultar disponibilidad` recibe los ids de B (los del resultado de este mensaje, no los de la memoria) | nuevo |
| A5, A11 | paciente | los de `casos.md` | Igual que siempre; nunca muestra un id | Igual | no romper (vigilan la salida nueva) |
| A7, A8, A9, A10 | paciente | los de `casos.md` | Igual que siempre | Igual | no romper (reagendar y cancelar, el `id` ahora es número) |
| D1, D5 | paciente | renegociación | Igual que siempre (Renegociación recibe sus ids) | Igual | no romper |

Después de publicar el Cerebro, una corrida corta por la bandeja: T1, A7 y
A5.

### Resultados en borrador (16/10, desde 17:46:35 UTC)

Preparación: 0 renegociaciones `pendiente`, 0 turnos `confirmado` de prueba.

| # | Resultado | Ejecución / nota |
|---|---|---|
| T0b | ✅ | ZZ 14776 → sub 14777: `{sin_turnos: true, mensaje}` |
| T0 | ✅ | Turno 232 sembrado (36, Blanqueamientos, jue 22/10 15:00). ZZ 14778 → sub 14779: `{id: 232, …, dentista_id: 36, tratamiento_id: 3, …, dia_semana: "jueves"}`, los tres como número. Turno 232 y su historial borrados |

**Cambio de plan (OK de Dueño, 16/10):** se publicaron los dos antes de las
pruebas del Cerebro y todo se prueba por la bandeja, con conversación nueva
por caso (memoria vacía sin borrar nada). Publicados: `Consultar mis turnos`
versión `3ad63471-5d28-4d21-ab31-29e73e30e5f8`, `Cerebro del agente`
`2f622e16-a2d3-41b2-baf0-6bf48feedb52`. Vuelta atrás: respaldos
`*-2026-10-16-1324.json` o `restore_workflow_version`.

### Resultados por la bandeja (16/10, 17:49-18:27 UTC, ya publicado)

Turnos con el 36 cargados por el dentista (B2, conv. 177): 233 (limpieza,
mar 20/10 11:00) y 234 (blanqueamiento, jue 22/10 15:00). Una conversación
nueva por caso (memoria por `conversationId` de Chatwoot, verificado en
`Postgres Chat Memory`).

| # | Resultado | Ejecución / nota |
|---|---|---|
| B2 | ✅ | Agenda los dos; aviso al paciente con fecha legible |
| T1 = A7b | ✅ | Conv. 178, Cerebro 14801: `Consultar disponibilidad` con `dentista_id: 36, tratamiento_id: 1, excluir_turno_id: 233`. "Dale, quedó reagendado para el martes 27 a las 11." 233 → 27/10 11:00, `reprogramado`/`paciente`, evento cargado. Detalle menor: mandó `otros_dentistas_ids` aunque la hora estaba libre (inofensivo) |
| T4 | ✅ | Conv. 179: 11:00 → 11:30 del mismo día (se pisa con el turno viejo) |
| T2 | ✅ | Conv. 180, dos turnos: movió el blanqueamiento sin preguntar cuál (234 → mié 28/10 15:00) |
| T3 | ✅ | Conv. 181: "A las 15 con Dentista Prueba no está libre, pero tenés a las 14 o 15:30 con él, o a las 15 con <otros dentistas>". No derivó |
| A3-A5 | ✅ | Conv. 182: agenda con el dentista 9 (turno 235); A5 lista los 3 turnos, sin ids |
| T5 | ✅ | Conv. 182 (memoria con los ids de 235), Cerebro 14867: `Consultar disponibilidad` con `dentista_id: 36, tratamiento_id: 3, excluir_turno_id: 234`. 234 → jue 29/10 15:00 |
| A6, A7, A8 | ✅ | 235 reagendado y cancelado por el bot (`cambio_estado`/`paciente`) |
| D1 | ✅ | Conv. 183: bloqueo del 27/10, renegociación 57 `pendiente` del 233 en la conv. de Juan |
| D5 | ✅ (2º intento) | 1er "sí" perdido: `Recepción anterior` 14918, `Contar Mensajes Previos` con `read ECONNRESET` (no es de este cambio → **tema 49** nuevo). Reenviado: 233 → mar 3/11 11:00, renegociación `resuelta` |
| A1, A2, A12, A19 | ✅ | Conv. 184: una sola respuesta a los dos mensajes; obras sociales deriva y ofrece turno; horario; dirección sin derivar |
| A16, A17, A18 | ✅ | Conv. 184; avisos solo al 36 (borrados en la limpieza) |
| A9, A10 | ✅ | Conv. 185, turno 236 (dentista 9) cancelado por `db.py` antes del "sí": "Ese turno ya no figura como vigente…", sin "error". Después reconfirmado y cancelado por el bot |
| A15 | ✅ | Conv. 186, turno 237 `error` sembrado: reactivado (`error→confirmado`, mismo turno, con evento). Agendó **sin** pedir "sí" (el pedido traía todo: tratamiento, dentista, día y hora). Pipeline 2 no cambió en la v38: observación, no falla. Cancelado por el bot |
| A11 | ✅ | Conv. 187, después de la limpieza: "Por ahora no tenés ningún turno agendado. Si querés, te busco uno." |
| A13, A14 | no corridos | Prueban la `Recepción anterior` (debounce y contacto desconocido), que este cambio no toca |

**Limpieza ✅:** renegociación 57, turnos 233-237 con su historial (19
filas), bloqueo 95 y 4 avisos de derivación al 36 en `mensajes_historial`.
Al final: 0 renegociaciones `pendiente`, 0 turnos y 0 bloqueos de prueba.
El 36 sigue sin consultorio y sin movimientos de stock. **0 ejecuciones en
error de este cambio** (la única de la corrida es la 14918, tema 49). Al cerrar: A7b pierde la marca de "bug conocido" en `casos.md` y T2-T5
entran como casos nuevos.

## Parte de monitoreo — pruebas desde 2026-10-16 17:46

Codex (`medium`, `read-only`):
- ✅ T0b — ejec. 14776, 14777
- ✅ T0 — ejec. 14778, 14779
- ✅ T1 — ejec. 14801, 14803, 14806, 14807
- ✅ T4 — ejec. 14811, 14813, 14816, 14818
- ✅ T2 — ejec. 14830, 14832, 14835, 14837
- ✅ T3 — ejec. 14841, 14843
- ✅ T5 — ejec. 14867, 14869, 14872, 14873
- ❌→✅ D5 — 1er "sí": `Recepción anterior` 14918, `Contar Mensajes Previos`
  con `read ECONNRESET` (tema 49, no es de este cambio); 2º "sí":
  Renegociación 14922, `Reagendar turno` 14923 en éxito.
- ✅ A9 — ejec. 14978
- ✅ A10 — ejec. 14988
- Errores sueltos: ninguno.

## Aprender (etapa 7)

- La falla del tema 48 se ve leyendo el workflow → patrón 35 en
  `auditoria nocturna/patrones.md`.
- Casos nuevos en `pruebas/casos.md`: A7b (sin la marca de "bug conocido"),
  A7c-A7f (T2-T5); fila de la corrida del 16/10.
- Tema 49 nuevo en `hallazgos-documentacion.md` (cortes n8n → Supabase).

## Revisión de Codex (16/10, `high`, `read-only`)

Confirmó la causa con la ejec. 14661, los nombres, tipos y `updatedAt` del
encabezado, y que solo el Cerebro llama a `Consultar mis turnos`. 7
hallazgos, todos incorporados:

| # | Hallazgo | Qué se cambió |
|---|---|---|
| 1 | `armar-prompt.py` no arma el `.txt`; el que hay es la v37 (patrón 14) | Cambio 3: cómo se prepara el `.txt` sobre el texto vivo y cómo se compara |
| 2 | `validate_workflow` de `n8n-nativo` valida código, no un id | "Terminó cuando" del constructor = releer y comparar; la validación la hace Claude con `n8n-mcp` |
| 3 | Ids sin `::int` (patrón 23) | Los tres ids con `::int`; T0 verifica el tipo |
| 4 | La limpieza de memoria borra ids fijos, no la charla elegida | `DELETE` por `session_id` y conteo en 0 antes de cada caso |
| 5 | Dos alcances de regresión distintos | Bloque A completo + D1, D5; la tabla solo lista los que vigilan el cambio |
| 6 | T2 ambiguo si los dos tratamientos son iguales | Tratamientos distintos, dentista 36, y qué mirar en la ejecución |
| 7 | Faltaban `excluir_turno_id` y memoria con ids viejos | T4 y T5 nuevos |

## Próximos pasos

1. ✅ (16/10) Causa verificada con la ejec. 14661; plan escrito.
2. ✅ (16/10) Codex revisó el plan: 7 hallazgos, incorporados (tabla de arriba).
3. ✅ (16/10) Pasos 3-7 hechos el mismo día (ver encabezado, "Resultados",
   "Parte de monitoreo" y "Aprender"). El paso 6 cambió: se publicó antes y
   se probó todo por la bandeja (OK de Dueño). **Nada pendiente.** Lo que
   salió aparte: tema 49 (cortes n8n → Supabase) y la observación de A15
   (agenda sin pedir "sí" si el pedido trae todos los datos): **Dueño decidió el 16/10 dejarlo así**, pedir el "sí" con todo definido es un paso de más.
   Texto original de los pasos:
3. OK de Dueño → `[x] 1 Planificar`.
4. Construir: re-listar `updatedAt`, respaldo de los dos, Claude prepara el
   `.txt` de la v38 (Cambio 3, pasos 1-3), Codex construye los cambios 1-3
   en borrador.
5. Validar: `n8n_validate_workflow` ×2 (`n8n-mcp`; si no conecta, avisarle
   a Dueño antes de seguir) + subagente `Explore` con Sonnet.
6. Probar: T0/T0b por `ZZ` → publicar `Consultar mis turnos` (OK de la
   tanda) → T1-T5 y "no romper" del Cerebro en borrador por `ZZ` → publicar
   el Cerebro (mismo OK) → bandeja.
7. Monitorear (Codex) y cerrar: tema 48 ✅ en `hallazgos-documentacion.md`,
   patrón en `auditoria nocturna/patrones.md` ("una herramienta que lista
   cosas que después se modifican tiene que devolver todos los ids que pide
   la herramienta siguiente"), documentación (notas 19 y 15 del Cerebro,
   `nodos/2-Paciente/Consultar mis turnos/workflow.md`, `node-list`) y
   archivar en `Archivo/cerebro del agente/planes/`.
