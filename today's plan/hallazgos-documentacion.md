# Hallazgos de la documentación de flujos (2026-09-24)

> **Qué es esto**: problemas reales del sistema en producción que aparecieron al
> documentar los workflows (lotes L1 a L5 de `documentacion-flujos.md`) y en la
> segunda auditoría de Opus. No son errores de la documentación: son cosas del
> sistema real para arreglar o decidir. Nada se tocó en n8n.
>
> **Cómo retomarlo**: en una conversación nueva, "leé el handoff y arranquemos
> con los hallazgos de la documentación". Se hace por tema, en el orden de abajo.
> El armado nodo por nodo (modo profesor) se define al aplicar cada tema, porque
> hay que releer el workflow en n8n (puede haber cambiado) y algunos temas
> necesitan una decisión del dueño primero.
>
> La evidencia completa de cada tema está en la nota del nodo citada
> (`nodos/<grupo>/<workflow>/NN-….md`) y en `project status/node-list-sistema.md`
> (secciones "Discrepancias" y "A confirmar con Dueño").

## Temas, por urgencia

### 1. ✅ (03/10) ~~🔴 Cancelar y Reagendar (paciente y dentista) contestan "error del sistema" si el turno no existe~~

- **✅ Arreglado el 2026-10-03** (piloto del escalón 7 del ciclo): `alwaysOutputData` en `Traer turno` de los 4 workflows, `motivo: "turno_no_encontrado"` en la rama falsa, Cerebro v33 y Asesor v25. Plan `Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`. Casos A9, A10, B9 y B10 de `pruebas/casos.md`.

- **Qué pasa**: si el paciente pide cancelar o reagendar un turno que no existe,
  que no es suyo o que ya no está confirmado, la consulta `Traer turno` devuelve
  0 filas. Como el nodo no tiene `alwaysOutputData`, el sub-workflow se corta
  ahí, no devuelve nada, y el agente recibe "The workflow did not return a
  response" → le dice al paciente "error del sistema" en vez de "no encontré ese
  turno". Es el mismo patrón de "sub-workflow sin respuesta" que ya se arregló
  4 veces en otros flujos.
- **Dónde**:
  - "Cancelar turno" (`PG4C3sSwatVgIMjx`), nodo `Traer turno`
    (`64c8a54b-1910-46ad-b2bb-0f6c3e2c285d`) → sigue `If` (nota
    `nodos/2-Paciente/Cancelar turno/03-if.md`).
  - "Reagendar turno" (`ffX2QZ5G98mx0J4U`), nodo `Traer turno`
    (`af16a2ed-83f0-4a35-bb77-ba8c78c33a9c`) → sigue `If: turno existe`.
  - **Agregado 2026-09-25 (decisión de Dueño: se arreglan juntos)**: los
    clones del dentista tienen el mismo bug. "Cancelar turno (dentista)"
    (`dOYqA4iAM1OVenKT`) y "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`),
    nodo `Traer turno` → If (notas `nodos/3-Dentista/<workflow>/02-*.md` y
    `03-*.md`). En esos, quien recibe el error es el Asesor, no el Cerebro.
    Es el tema 9 de `hallazgos-auditoria-final.md`.
- **Cómo se arregla** (patrón estándar): `alwaysOutputData: true` en `Traer
  turno`; el `If` siguiente pasa a preguntar "¿vino un turno de verdad?" (por
  ejemplo `{{ $json.id }}` existe); la rama falsa termina en un nodo de
  respuesta explícita (`{ ok: false, motivo: "turno_no_encontrado" }`), y el
  prompt del Cerebro aclara qué decir con ese motivo. Probar con un turno
  inexistente y con uno de otro paciente.
- **Reproducido (2026-10-02, 22:04 UTC, piloto del escalón 7 de `ciclo-de-trabajo.md`)**:
  con un turno vigente del paciente de prueba, el bot pidió confirmación para
  cancelar; antes del "sí" el turno se pasó a `cancelado` por `db.py`. Ejecución
  **10349** de "Cancelar turno": `Traer turno` devolvió 0 filas y el workflow
  terminó ahí (el `If` y su rama `Edit Fields` "ya no está disponible" nunca
  corrieron). El bot contestó "No pude cancelar el turno por un problema del
  sistema". Se reproduce con cualquier turno que cambie de estado entre que el
  bot lo lista y que el paciente confirma. Ojo: la rama falsa ya existe; falta
  que le lleguen datos. Limpieza hecha (turno 121 cancelado por el bot,
  ejecución 10357 con `sync_exitosa: true`, y borrado).
- **Evidencia**: auditoría del 2026-09-24; las notas 02/03 de los dos workflows
  describen hoy este comportamiento mal y se corrigen en el lote L5b.

### 2. ✅ (06/10) ~~🟠 Sincronizar turno con Calendar sin guarda si el turno no existe~~

> **Arreglado el 2026-10-06 (tanda 1):** `alwaysOutputData` en `Traer turno completo` + `¿Turno encontrado?` → `Marcar turno no encontrado` (`sync_exitosa: false`, `motivo: turno_no_encontrado`). Plan: `Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md`.

- **Qué pasa**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`), nodo
  `Traer turno completo` (`8d77a52f-b4d2-46ef-8f5e-a966a3a34d8f`): con 0 filas,
  el siguiente (`¿estado = 'cancelado'?`) evalúa un ítem vacío.
- **Decisión del dueño (2026-09-24)**: "creo que nunca pasa, pero no estaría
  mal reforzarlo por las dudas".
- **Cómo se arregla**: mismo patrón que el tema 1, devolviendo al que llama un
  resultado de sync fallida claro (que Agendar/Reagendar/Cancelar ya saben
  manejar como "sync fallida").

### 3. 🟠 La verificación de grounding del Cerebro está apagada

> **Decisión de Dueño (2026-10-06): queda apagada hasta después del pase a
> producción (~15/10). PENDIENTE DE REVISIÓN:** con más tiempo se analiza si
> hace falta reconectarla o alcanza con reglas de prompt (tema 35). No se
> borra. Detalle en `futuras mejoras/plan-verificar-grounding.md`, "Estado
> al 2026-10-06".

- **Qué pasa**: confirmado leyendo n8n el 2026-09-24 (modo structure): en
  "Cerebro del agente" (`5ap95dap1xBGUVTw`), `AI Agent → Filtrar cierre`
  directo. La cadena `Verificar grounding → If: ¿grounded? → If: ¿ya
  reintentó? → Preparar reintento → AI Agent(reintento)` / `Armar mensaje de
  fallback → Avisar dentista (verificación)` está armada pero **ningún nodo la
  alimenta**: es código muerto. Es el mismo estado que desde el bypass del
  2026-08-17 (`futuras mejoras/plan-verificar-grounding.md`); no hubo cambio.
  Es decir: nada frena al bot si dice "quedó agendado" sin haber llamado a la
  herramienta.
- **Además**: el `systemMessage` de `AI Agent(reintento)` quedó viejo (le falta
  la sección Seguridad y el pipeline 0, y tiene el horario viejo).
  **12/11 (visto en `reagendar-con-otro-dentista.md`, parte B):** sigue sin
  alimentarse, pero comparte las tools del principal (incluidas `Call
  'Reagendar turno'` con `nuevo_dentista_id` y `Call 'Consultar precios'`) y
  su prompt (25,8 mil caracteres) se quedó antes de v35: sin pipeline 10, su
  pipeline 4 ofrece otro dentista sin `nuevo_dentista_id`, y no tiene las 7
  secciones interpoladas desde `Preparar entrada` (portugués). Hoy no rompe
  nada porque nunca corre. Si se reconecta, regenerar su prompt desde el del
  principal (el del borrador, con las interpolaciones), no desde el archivo.
- **Decisión del dueño**: ¿reconectarla (retomando
  `plan-verificar-grounding.md`, después de resolver el bug que motivó el
  bypass: razonamiento interno filtrado al paciente) o borrar la cadena para
  que no confunda? Si se reconecta, el prompt del reintento se regenera como
  copia del principal.
- **Ojo**: el L2 de la documentación la describió como "reconectada"; eso fue
  un error y se corrige en el lote L5b.

### 4. 🟡 `reasoningEffort` de los modelos distinto de lo documentado

- Cerebro: el `OpenAI Chat Model` no tiene `reasoningEffort` (usa el valor por
  defecto). Asesor dentista: está en `low`. `today's plan/modelo-por-agente.md`
  dice `high` en los dos, "aplicado y verificado el 2026-09-06".
- **Se decide junto con** `today's plan/reduccion-tokens-openai.md`, sección
  `## Palancas recomendadas, en orden` (palanca 2: Cerebro en `low`). No se
  duplica acá: al aplicar esa palanca, dejar el valor elegido en los dos
  modelos y actualizar `modelo-por-agente.md`.

### 5. ✅ (08/10) ~~🟡 Ningún flujo de turnos del paciente completa `modificado_por`~~

> **Arreglado el 2026-10-08 (tanda 2)** en los 13 nodos que escriben `turnos` (8 workflows, paciente y dentista, más `Registrar cierre de día` y la entrada `origen` de `Cancelar turno` para el cron). Plan: `Archivo/Agendar turno/planes/2026-10-08-tanda-2-turnos-reales.md`. Nuevo relacionado: tema 38.

- Nodos que escriben `turnos` sin completar `modificado_por` (encontrados en el
  L3): `Insertar turno`, `Marcar turno con error de sync` (Agendar turno),
  `Actualizar turno`, `Revertir turno a horario anterior` (Reagendar turno),
  `Update rows in a table` (Cancelar turno).
- **Se aplica en** `today's plan/historial-de-turnos.md` (paso 4, completar
  `modificado_por`), antes del primer turno real. Los flujos "(dentista)" se
  suman cuando los documente el L6.

### 6. ✅ (ya estaba) ~~🟡 Reagendar puede tomar como "ya pasado" un turno de hoy~~

> **Verificado el 2026-10-07** al planificar la tanda 2: los dos `Traer turno` (paciente y dentista) ya comparan con `now() AT TIME ZONE 'America/Argentina/Buenos_Aires'`. Probablemente entró con el tema 20 (04/10). El hallazgo había quedado viejo.

- La comparación con "ahora" no pasa a hora de la clínica: un turno de hoy puede
  darse por pasado hasta 3 h antes.
- **Ya está en** `Archivo/Reagendar turno/planes/2026-09-28.md`, sección del nodo `Traer turno`
  de "Reagendar turno" (`ffX2QZ5G98mx0J4U`). Nada nuevo que planificar; el L3
  confirmó que sigue sin aplicar, igual que "Consultar mis turnos" sin el día de
  la semana (`today's plan/fix-fechas-dia-semana.md`, paso 3).

### 7. ✅ (03/10) ~~🟢 Prompts desfasados entre el repo y n8n~~

> **Cerrado 2026-10-03:** v30 subida como v34 (con el horario de los ejemplos
> corregido y el nodo `Calcular día de la semana` en `Consultar mis turnos`).
> Repo y n8n coinciden. Plan: `Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md`.

- Cerebro: `prompt de agentes/cerebro/prompt-cerebro.md` (v31) tiene un
  pipeline "9. Consultar mis turnos" que el `systemMessage` de n8n no tiene.
  **Decidir** cuál vale: pegar la v31 completa (con `scripts/armar-prompt.py`)
  o sacar el pipeline 9 del repo.
- Asesor: repo v23, n8n v22. Es a propósito: la v23 se pega con el paso 47 de
  stock (`today's plan/control-de-stock.md`, decisión 36).

- **Agregado 2026-10-02 (plan `turno-inexistente.md`)**: el Cerebro sigue
  desfasado. En n8n está v29 + v31 + v32 + v33; la copia del repo además
  tiene la v30 (pipeline 9 "Consultar mis turnos" y el encuadre de cierre en
  Tono), que nunca se subió. Y al armar el repo con `armar-prompt.py`, en
  "Ejemplos de estilo" el `{{HORARIO}}` sale duplicado ("los jueves de martes,
  miércoles y jueves de 8:30…", líneas ~745-747): corregir el texto antes de
  subir la v30. Asesor: coincide con el repo (v25).

### 8. Preguntas sueltas para responder de una sentada

Salen de "A confirmar con Dueño" del node-list (detalle completo ahí). Las del
L4 ya están respondidas y marcadas ✅.

| # | Workflow / nodo | Pregunta |
|---|---|---|
| a | Cerebro / `Filtrar cierre1` | Duplicado del filtro de cierre en la rama dentista, sin registro: ¿intencional? |
| b | Agendar turno / `Send a text message` | Si falla la sync de un turno reactivado, el aviso de Telegram puede salir sin número de turno: ¿se corrige? |
| c | Asesor / `Traer agenda del dentista` | Sin guarda si el dentista no se encuentra (no debería pasar): ¿blindar como el tema 2? |
| d | Asesor / `Call 'Agendar turno (dentista)'` | Única tool sin descripción propia: ¿descuido? |
| e | Buscar paciente por nombre | Le devuelve al agente el teléfono del paciente aunque no lo necesita: ¿sacarlo? |
| f | Bloquear horario / `Crear evento bloque en google calendar` | ✅ (06/10) Sin problema: usa "Google Calendar account - Agente {{CIUDAD}}", la única credencial de Calendar de la instancia, igual que los demás flujos. Dueño no cambió nada a mano (probablemente vino de la migración al nodo HTTP; no verificado) |
| g | Bloquear horario / mismo nodo + `Guardar google_event_id en bloqueo` | Si falla crear el evento, el flujo sigue y guarda un id vacío: ¿se blinda? |
| h | Cerebro / `AI Agent(reintento)` | Ver tema 3. |

## Agregado 2026-09-25: lotes L6 a L9 y auditoría final

Los temas 9 a 13 (lo que salió de los lotes L6 a L9 y de la auditoría final)
se pasaron a su propio plan: `today's plan/hallazgos-auditoria-final.md`. El 9
se hace junto con el tema 1 de este archivo.

## Agregado 2026-09-28: Stock (lotes L10a, L10b y L10c)

Salieron de documentar `7-Stock` (`nodos/7-Stock/`). Nada se tocó en n8n. La
evidencia de cada uno está en la nota del nodo y en "A confirmar con Dueño"
del node-list. Los números siguen después de los temas 9 a 13 de
`hallazgos-auditoria-final.md`. Los lotes L10c y L11 suman acá lo que
encuentren.

### 14. ✅ (03/11, publicado 01/11) `Registrar recuento` no filtra por consultorio — `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`

- La query actualiza el `insumo_id` que le llega sin mirar si es del
  consultorio del dentista. `Ajustar stock` y `Registrar cierre de día` sí
  filtran.
- Hoy no pasa nada (solo el consultorio 1 tiene insumos), pero con varias
  clínicas un dentista podría tocar el stock de otra.
- **Se arregla** antes de cargar insumos de un segundo consultorio: sumar
  `AND consultorio_id = <el del dentista>` en el `UPDATE`/`INSERT`, igual que
  en `Ajustar stock`.

### 15. 🟠 Datos fijos que hay que parametrizar antes de sumar otra clínica

- `consultorio_id` fijo en 1 en las llamadas a `Sincronizar pantalla de stock`
  (`Ajustar stock`, `Registrar cierre de día`, `Registrar recuento`; `Agregar
  insumo` usa `?? 1`). Es la decisión 24 de `control-de-stock.md`, válida
  mientras haya un solo consultorio.
- El ID de la planilla de Google (`<SHEET_ID_STOCK>`) escrito a mano en 6
  nodos de `Sincronizar pantalla de stock`. Con otra clínica tendría que salir
  de la base (ej. una columna en `consultorios`).
- La zona horaria `America/Argentina/Buenos_Aires` fija en las queries.
- **Se aplica en** el trabajo de multi-clínica (pase a producción del ~15/10):
  conviene revisarlo junto con el resto de los IDs "únicos" del sistema.

### 16. ✅ (03/11, publicado 01/11) `Sincronizar pantalla de stock` puede dejar la planilla vacía o sin respuesta — `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`

> **06/10 (tanda 1):** consulta antes de borrar (`Clear sheet` con `executeOnce`) y `Recuperar filas de stock` (con 0 insumos escribe "Sin insumos activos"). Plan: `Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md`. Queda la otra mitad para la tanda 4 (ver abajo).
>
> **29/10 (verificado en n8n):** la otra mitad **está hecha solo en el borrador** (22/10): `Consultar movimientos del mes` corre antes de `Vaciar pestaña del mes`. **El publicado (16/10) sigue con el orden viejo** (vacía y después consulta). Se cierra al publicar los sub-workflows de stock en la prueba general.

- `Clear sheet` borra la pestaña Stock **antes** de consultar la base: si la
  consulta falla, la planilla queda vacía hasta la próxima sincronización.
  Arreglo posible: consultar primero y borrar después.
- `Consultar stock de planilla` no tiene `alwaysOutputData`: con 0 insumos
  activos el flujo se corta y no devuelve nada (patrón "sub-workflow sin
  respuesta"). Hoy no pasa porque siempre hay insumos.
- Los que lo llaman tienen `On Error → Continue`, así que ninguno de los dos
  casos rompe la respuesta al dentista: solo la planilla queda mal.
- **06/10:** la pestaña Stock se arregla en la tanda 1
  (`Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md`). Queda para la tanda 4: las
  pestañas mensuales tienen el mismo orden (`Vaciar pestaña del mes` antes de
  `Consultar movimientos del mes`).

### 17. ✅ (03/11, publicado 01/11) `Ajustar stock`: rama "no encontrado" sin nodo y escritura en dos pasos — `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`

> **06/10 (tanda 1):** `Respuesta no encontrado` en la salida false de `If: ¿insumo resuelto?`. Plan: `Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md`. La escritura en dos pasos (sin transacción) y `confirmado` van con la tanda 4.
>
> **29/10 (verificado en n8n):** `Respuesta no encontrado` está en el publicado y en el borrador. La escritura en dos pasos **está arreglada solo en el borrador** (22/10): un solo nodo con una CTE que inserta el movimiento con `confirmado = true` y actualiza el saldo. El publicado sigue con los dos nodos separados. Se cierra al publicar.

- `If: ¿insumo resuelto?` → la salida false no tiene nada conectado: puede dar
  "The workflow did not return a response" y el agente contestaría "error del
  sistema". Desde el paso 34d casi siempre llega un `insumo_id` válido, así que
  es poco probable, pero es el mismo patrón que ya pasó 4 veces.
- El movimiento (`Insertar movimiento de ajuste`) y el `UPDATE` del saldo son
  dos nodos separados, sin transacción: si falla el segundo, queda el
  movimiento sin el saldo actualizado. Además no manda `confirmado`.

### 18. 🟢 Detalles menores

> **03/11:** los casts `::int` / `::float8` de `Consultar stock` y de `Buscar insumo` ya están publicados (01/11). Los dos "confirmar" los confirmó Codex el 22/10, sin cambios: Stock usa `n8n_chat_histories`, y `Filtrar cierre1` del Cerebro ataja el `NO_RESPONDER`. Los 6 crons tienen `errorWorkflow` en el borrador, que sale al publicarlos en el paso 46.

- ✅ (08/10, tanda 2) ~~`Registrar cierre de día`: el `UPDATE turnos` no completa `modificado_por`
  (mismo tema 5; sumarlo en `historial-de-turnos.md`).~~ Ahora `dentista` si
  `confirmado`, `sistema` si es el barrido.
- `Consultar stock` y `Buscar insumo` (Ajustar stock): el `SELECT` no usa
  `::int` / `::float8` (regla de tipos del paso 32 de stock); el agente puede
  recibir números como texto. Funciona hoy, pero es la regla del proyecto.
- `Postgres Chat Memory` del agente Stock sin `tableName` explícito (usa la
  tabla por defecto): confirmar que es la misma que el resto.
- Stock devuelve `NO_RESPONDER` al Asesor: confirmar que el filtro de cierre
  lo ataja antes de mandarlo por WhatsApp.
- Los crons `Actualizar planilla de stock` y `Generar lista de compra` no
  tienen "Notificación de error" como `errorWorkflow`: ponerlo al activarlos en
  el paso 46 de stock.
- ✅ (15/10) ~~`Generar lista de compras`: nadie manda la lista todavía y `proxima_compra`
  no avanza si nadie confirma la compra. Ya es el paso 42 de stock.~~ Resuelto
  con los pasos 42 y 43 (`Archivo/Stock/planes/2026-10-15-lista-y-criticos.md`):
  la lista se manda a los dentistas y `proxima_compra` avanza sola.

### 19. 🟡 Crons de Stock: blindarlos antes de activarlos (lote L10c)

> **03/11:** condición cumplida y probada: los arreglos, y los 🟡 11, 14 y 21 de la auditoría, están en el borrador de los crons y salen al publicarlos en el paso 46 (`today's plan/control-de-stock.md`, paso 46). Sigue abierta la hora fija 20:00 (tema 15).
>
> **29/10 (verificado en n8n, todo en el borrador; ninguno de los 6 crons está publicado):** los 6 tienen `errorWorkflow`; en `Enviar cierre de día` y `Preguntar por turno terminado` el `Call` tiene `onError: continueErrorOutput` y los 3 Telegram `continueRegularOutput`; `Enviar recuento` tiene el If `¿Hay insumos?` y manda **un** Telegram por dentista sin conversación. Siguen abiertos: la hora fija 20:00 (tema 15) y los menores solo de las notas. Falta además lo que anotó la auditoría del 26/10 (🟡 11, 14, 17, 20, 21), que va al paso 46.

Los 4 crons (`Enviar cierre de día`, `Preguntar por turno terminado`, `Enviar
recuento`, `Barrido de turnos sin confirmar`) están apagados a propósito hasta
el paso 46 de stock. Antes de prenderlos:
- **Ninguno de los 6 crons de Stock tiene "Notificación de error" como
  `errorWorkflow`** (estos 4 más los 2 del tema 18). Si fallan de noche, nadie
  se entera.
- En `Enviar cierre de día` y `Preguntar por turno terminado`, el `Call
  'Consultar turnos pendientes de cierre'` y los 2 nodos de Telegram no tienen
  `onError`: un fallo con un dentista corta la corrida para todos los demás.
- En `Enviar recuento`: con 0 insumos activos manda igual un recuento con las
  listas vacías; y como el If corre por ítem, un dentista sin conversación
  dispara **un aviso de Telegram por cada insumo** en vez de uno solo.
- La hora del cierre (20:00) está fija en el trigger; `hora_cierre_dia` solo
  se usa como interruptor (`IS NOT NULL`). Si cada consultorio va a tener su
  hora, hay que cambiar el diseño (tema 15, multi-clínica).
- Menores, solo en las notas: variable `y` sin usar en el Code del cierre y de
  la pregunta; los dos Telegram de cada cron comparten `webhookId`; el trigger
  de `Preguntar por turno terminado` se llama `Schedule Trigger1`.
- **Se aplica en** el paso 46 de `control-de-stock.md` (el que activa los
  crons): sumar ahí estos puntos como condición antes de prenderlos.

## Agregado 2026-09-28: puesta al día (lote L11)

### 20. 🟠 `Reagendar turno` (paciente) perdió el cruce por consultorio compartido — ✅ 2026-10-04

> **Arreglado el 04/10** junto con el tema 22: `Revalidar slot libre` de los 4
> flujos de agendar/reagendar frena superposiciones con cruce por consultorio
> (los 2 del paciente, además, los bloqueos de agenda). Publicado ~19:18 UTC,
> borrador 19/19, bandeja 7/7, monitor de Codex 6/6. Plan:
> `Archivo/Agendar turno/planes/2026-10-04-revalidar-superposicion.md` (archivado 2026-10-04, documentación completa).

- En `Reagendar turno` (`ffX2QZ5G98mx0J4U`), el nodo `Revalidar slot libre`
  hoy mira solo los turnos del mismo dentista (`WHERE dentista_id = $1`). La
  nota del L3 (24/09) lo documentaba con el cruce por `consultorio_id`
  (turnos de cualquier dentista del mismo consultorio), que es lo que decidió
  `Archivo/Consultorios y calendarios/planes/consultorio-compartido-bloqueo-cruzado.md`
  (punto c).
- `Agendar turno` (paciente) y `Reagendar turno (dentista)` **sí** tienen el
  cruce (verificado en n8n el 28/09). Lo más probable es que se haya perdido al
  editar la query por la zona horaria el 26/09. No se puede confirmar: n8n no
  guarda la versión anterior.
- **Consecuencia**: con Dentista A y Dentista B en el mismo consultorio, un
  paciente puede reagendar su turno a un horario en el que ya hay un turno del
  otro dentista (mismo sillón, dos pacientes).
- **Arreglo**: volver a poner en esa query el `AND t.dentista_id IN (…)` que
  tiene `Revalidar slot libre` de `Agendar turno`, **conservando** el `AT TIME
  ZONE` del 26/09. Probar reagendando a un horario ocupado por el otro dentista
  del consultorio. Es corto y conviene hacerlo antes del primer turno real.
- **Plan S (04/10, ciclo):** verificado en n8n que `Agendar turno`,
  `Agendar turno (dentista)` y `Reagendar turno (dentista)` tienen el cruce;
  solo falta acá. La query de este nodo no tiene `AT TIME ZONE` (está en
  `Traer turno`): no hay nada que conservar. Cambio: misma query que
  `Revalidar slot libre` de `Reagendar turno (dentista)` (`t.id <> $4` +
  `t.dentista_id IN (…consultorio_id…)`), mismo `queryReplacement`. `updatedAt`
  2026-10-03T02:29:03.808Z, respaldo `ffX2QZ5G98mx0J4U-2026-10-04-1121.json`.
  Caso: reagendar el turno de un dentista de prueba a un horario ocupado por
  otro dentista del mismo consultorio → `ocupado: true`; a un horario libre →
  `false`. Más A9/A10 de `pruebas/casos.md` (no romper).
  - [x] 1 Planificar (OK Dueño 2026-10-04, "mete el tema 20") · [x] 2 Construir
    (borrador, `setNodeParameter` de `query`) · [x] 3 Validar (vuelta 1: 0
    errores, 0 advertencias; un solo parámetro, sin revisor) · [~] 4 Probar
    (inicio 14:21 UTC) · [x] 5 Monitorear · [~] 7 Cerrar (con el tema 22; falta documentar)
  - Pruebas (04/10): query en solo lectura con los dentistas que comparten
    consultorio → vieja `false` / nueva `true` contra un turno del otro
    dentista; horario libre, el propio turno y otro consultorio → `false`.
    Borrador por `ZZ Probar sub-workflow` (ejec. 11283/11284) con un turno de
    prueba del paciente de prueba → "Ese horario ya no está disponible", turno
    sin cambios. Limpieza: turno de prueba borrado con `db.py`. **Publicado el
    04/10 junto con el tema 22** (la query de este nodo la reemplazó el cambio
    3 de `Archivo/Agendar turno/planes/2026-10-04-revalidar-superposicion.md`, que conserva el cruce). Se cierra con
    ese plan.

## Agregado 2026-09-28: auditoría de Opus de L10-L11

### 21. ✅ (03/11, en el borrador; sale en el paso 46) `Enviar recuento` falla siempre: nombre de nodo equivocado

> **29/10 (verificado en n8n):** corregido **en el borrador** (`Armar mensaje de recuento` usa `$('Loop Over Items1').first()`). `Enviar recuento` no tiene versión publicada, así que no hay nada vivo que corregir; queda cerrado al probarlo con una corrida manual antes de prender el cron (paso 46).

- En `Enviar recuento` (`edqoK2zhxq12Gl84`), el Code `Armar mensaje de
  recuento` empieza con `$('Loop Over Items').item.json.dentista_nombre`, pero
  en ese workflow el nodo se llama **`Loop Over Items1`** (verificado en n8n el
  28/09). Al correr, el Code tira "referenced node doesn't exist" y **ningún
  dentista recibe el recuento**.
- Probablemente quedó de copiar `Enviar cierre de día`, o de un renombre
  posterior a la prueba del 22/09 (el `updatedAt` es del 26/09). El nodo
  `¿Tiene conversación?` del mismo workflow ya usa `Loop Over Items1`.
- Hoy no pasa nada porque el cron está apagado. Saltaría al prenderlo en el
  paso 46.
- **Arreglo** (1 minuto, modo profesor): cambiar a `$('Loop Over Items1')` en
  ese Code, o renombrar el Loop a `Loop Over Items`. Después, disparar el
  cron a mano una vez con los turnos/insumos de prueba. Conviene hacerlo junto
  con el tema 19.

### 22. 🟡 `Revalidar slot libre` compara solo la hora de inicio exacta — ✅ 2026-10-04

> **Arreglado el 04/10** junto con el tema 20: `Revalidar slot libre` de los 4
> flujos de agendar/reagendar frena superposiciones con cruce por consultorio
> (los 2 del paciente, además, los bloqueos de agenda). Publicado ~19:18 UTC,
> borrador 19/19, bandeja 7/7, monitor de Codex 6/6. Plan:
> `Archivo/Agendar turno/planes/2026-10-04-revalidar-superposicion.md` (archivado 2026-10-04, documentación completa).

- En `Reagendar turno` (paciente) la query busca `hora_inicio = $3`: un turno
  que **se superpone** sin empezar a la misma hora (ej. uno a las 10:30 y el
  paciente quiere mover el suyo a las 10:00 con un tratamiento de 60 min) no
  lo bloquea.
- Falta verificar si `Agendar turno` y `Reagendar turno (dentista)` tienen el
  mismo límite (el `Agendar turno` leído el 28/09 también compara
  `hora_inicio = $3`). Puede que `Consultar disponibilidad` ya ofrezca solo
  horarios sin superposición y esto sea solo una segunda barrera: confirmarlo
  antes de cambiar nada.
- **Se hace** junto con el tema 20 (mismo nodo).
- **(04/10) Confirmado en n8n:** los 4 `Revalidar slot libre` (agendar y
  reagendar, paciente y dentista) comparan solo `hora_inicio = $3`;
  `Consultar disponibilidad` sí mira superposición. Dueño pidió arreglarlo ya
  (tamaño L). Plan (archivado): `Archivo/Agendar turno/planes/2026-10-04-revalidar-superposicion.md`. El tema 20 se
  publica junto con este. **Publicado 04/10 ~19:18 UTC** (con bloqueos de
  agenda en los 2 flujos del paciente). Bandeja y monitor ✅; documentado y
  plan archivado (etapa 7 ✅).

## Agregado 2026-10-02: primera corrida de `pruebas/casos.md`

Salieron de la línea de base del escalón 5 del ciclo de trabajo, corrida
por la bandeja de pruebas. En la tabla de corridas de `pruebas/casos.md` se
nombran como R1 a R7. Nada aplicado.

### 23. (R4) ✅ (06/10) ~~🟠 `Bloquear horario` sin turnos afectados → el bot dice "no se pudo"~~

> **Arreglado el 2026-10-06 (tanda 1):** `alwaysOutputData` en `Call 'Detectar turnos afectados'`. B6 por la bandeja ✅ ("Quedó bloqueado el jueves 22/10…"). Plan: `Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md`.

- Caso B6: el bloqueo se guardó (fila 51) con su evento de Calendar, pero el
  Asesor le contestó al dentista "No se pudo registrar el bloqueo…".
- **Causa (verificada, ejec. 10224):** el último nodo,
  `Call 'Detectar turnos afectados'`, devuelve 0 ítems cuando no hay turnos
  en el rango, y la tool queda sin respuesta. Es el patrón de "sub-workflow
  sin respuesta", que ya pasó 4 veces. Cuando hay un turno afectado (caso D1),
  devuelve algo y anda.
- **Arreglo:** el estándar de ese patrón. Una respuesta explícita al final
  (`alwaysOutputData` + Code con el ítem de éxito), que no dependa de lo que
  devuelva la cascada. Tamaño S.

### 24. (R3) 🟠 "hoy usé 2 anestesias" lo toma como cierre del día — ✅ 2026-10-03

> **03/10:** Stock v12 publicado (sin turnos pendientes, el uso va como salida
> suelta y se aplica sin preguntar; 11/11 pruebas; patrón 30 en
> `auditoria nocturna/patrones.md`). El mensaje real de Dueño falló con
> pendientes viejos (ejec. 11097) → **ronda 1** (v13 + `contextoTemporal`)
> en `today's plan/stock-uso-suelto.md`, `## Ronda 1`.
> **Cerrado el 03/10 ~21:50 UTC:** Stock v13 + `contextoTemporal` desde el
> Asesor, publicados 21:26 UTC; R1-R5 ✅, monitoreo 9/9 ✅; patrón 31 y casos
> C10-C11. Plan archivado en `Archivo/Stock/planes/2026-10-03-stock-uso-suelto.md`.
> Mensaje real de Dueño ✅ (22:47 UTC, ejec. 11229: descontó sin preguntar).

- Caso C3: Stock contestó "No queda ningún turno pendiente por marcar hoy" y
  no registró el consumo. Con "quiero descontar 2 anestesias del stock" anduvo.
- La frase es la del caso real que originó el paso 34d. El prompt Stock v11
  parece mandar todo "hoy usé…" al cierre de día. Revisar las reglas de
  ruteo del prompt (cierre contra ajuste) antes de tocar nada. Cambio de
  prompt, tamaño M.

### 25. (R1) ✅ (09/10) ~~🟡 El Cerebro pide el nombre completo aunque ya lo tiene~~
> **Arreglado en la tanda 3** (publicada el 09/10; Cerebro v35/v36, Asesor
> v26/v27, prueba real de Dueño ✅). Plan: `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`.


- Caso A1: primer mensaje de Juan ("hola / quería hacer una consulta"). El
  Cerebro recibió `tieneNombreCompleto: true` (ejec. 10128) y aun así
  preguntó "¿Me pasás tu nombre completo…?".
- Contradice el caso de `pruebas-restantes.md`: "si ya lo contestó, no
  vuelve a preguntarlo". Mirar la regla del prompt que dispara la pregunta en
  el primer mensaje.

### 26. (R2) 🟡 `Recepción anterior`: dos mensajes seguidos → una ejecución en error — ✅ 2026-10-05

> **Arreglado el 05/10** (cambio 4 del plan de la espera del dentista,
> publicado ~04:50 UTC): `Verificar debounce` compara `body.id`. En las 36
> ejecuciones de la prueba, las que perdían el debounce terminaron en
> `success` por "No hacer nada" y ninguna llegó a `Parsear mensaje` con
> `message: null`. Plan archivado en `Archivo/recepción de mensajes/planes/`.
>
> **05/10: sumado al plan de la espera del dentista** (`today's plan/respuesta-rapida-dentista.md`,
> cambio 4). Causa verificada: en la bandeja de pruebas `source_id` llega en
> `null` y `Verificar debounce` deja pasar todo; el arreglo compara `body.id`.

- Caso A1 (2 mensajes a 2 s): la ejecución 10127 pasó `Verificar debounce`,
  encontró el buffer ya vaciado (`Split Out` → `message: null`) y se cayó en
  `Parsear mensaje` ("Cannot read properties of null (reading 'file_type')").
  La otra ejecución contestó bien, así que el paciente no lo ve. Pero cada
  ráfaga de mensajes deja un error y dispara `Notificación de error`.
- **Arreglo:** una guarda al principio de `Parsear mensaje` (o un filtro
  antes) que descarte los ítems con `message` nulo. No tocar el `LPUSH` del
  buffer (memoria del proyecto: rompe el debounce).

### 27. (R6) 🟡 Credencial de Google Sheets desconectada — ✅ 2026-10-06

> **06/10:** Dueño la reconectó. Se verifica con el caso 9 de
> `Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md`. El arreglo de fondo (OAuth en
> modo Testing, vence sola) sigue en `futuras mejoras/google-oauth-produccion.md`.

- `Sincronizar pantalla de stock`, ejec. 10270: "The credential 'Google Sheets
  account - Agente {{CIUDAD}}' needs to be reconnected". El ajuste de stock se
  registró igual (el enganche está en *On Error → Continue*), pero la
  planilla no se actualiza.
- **Dueño:** reconectar la credencial en n8n. Es la misma familia de OAuth
  en modo Testing que la de Calendar (`futuras mejoras/google-oauth-produccion.md`).

### 28. (R7) ✅ (09/10) ~~🟢 Asesor: doble confirmación y mensajes desordenados~~
> **Arreglado en la tanda 3** (publicada el 09/10; Cerebro v35/v36, Asesor
> v26/v27, prueba real de Dueño ✅). Plan: `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`.


- Caso D1: el bloqueo pidió confirmación dos veces. En la primera respuesta,
  los 3 mensajes partidos llegaron al revés (la pregunta primero, la
  introducción al final).
- Mirar el envío partido del Asesor (¿manda en paralelo, sin esperar entre un
  mensaje y otro?) antes de suponer que es el prompt.
- **08/10, diagnóstico (tanda 3):** son dos causas. (1) Orden: en el Cerebro,
  `Esperar 2 segundos` sale en paralelo a `Loop Over Items` y a `HTTP
  Request`, y n8n corre primero el loop: los envíos salen al final y al revés
  (ejec. 10279). Afecta también al paciente. (2) Doble confirmación: del
  prompt, en el pipeline 3 del Asesor (bloqueo) y en el pipeline 4 del
  Cerebro (A7, reagendo). Pasa también en Renegociación (D5, D6): queda fuera
  de la tanda 3, se arregla con la próxima tanda que toque ese prompt.
- **12/10 (tanda de Renegociación):** D5/D6 **ya no pedían doble
  confirmación** (ejec. 12305-12341 del 08/10 y bandeja del 12/10, una sola
  pregunta). El orden de los mensajes partidos de Renegociación se arregló en
  esa tanda (envío en serie). Plan: `Archivo/Renegociación de turno/planes/2026-10-12.md`.

### 29. (R5) 🟢 Aviso al paciente con la fecha cruda — ✅ 2026-10-03

> **Arreglado el 03/10** en los 3 avisos del dentista y en los 2 "Responder
> turno ya pasado" (que además daban error con `.slice()` sobre un `Date`);
> de paso, `onError` en la cadena de aviso. 12/12 pruebas. Plan archivado:
> `Archivo/asesor dentista/planes/2026-10-03-fecha-en-avisos.md`.

- Caso B2: "Dentista Prueba te agendó un turno para el 2026-10-07 a las
  11:00hs". Tendría que decir "el miércoles 7 de octubre a las 11:00".
  Formatear la fecha en el nodo que arma el aviso.
- **Agregado 2026-10-03 (monitoreo del tema 1, ejec. 10484):** en `Cancelar
  turno (dentista)` (`dOYqA4iAM1OVenKT`), el nodo `Preparar mensaje de
  cancelación` manda "tu turno del Tue Oct 06 2026 00:00:00 GMT+0000
  (Coordinated Universal Time) a las 11:00:00hs" (usa `$('Traer turno').item.json.fecha`
  y `hora_inicio` crudos). Revisar también `Preparar mensaje de reagendado` en
  `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`) y el aviso de B2 (agendar
  del dentista). Arreglo: formatear fecha ("martes 6 de octubre") y hora
  ("11:00") en esos nodos. Tamaño S/M según cuántos nodos sean. Ojo zona
  horaria: la fecha viene como medianoche UTC; formatear sin convertir de zona.

## Agregado 2026-10-03: revisión del servidor (capturas de Easypanel + MCP)

Revisados: registros de n8n (captura), ejecuciones en error de n8n (las 21
que hay; todas son de pruebas o de los temas 26 y 27, ya anotados) y los
avisos de Supabase. No vistos: registros de Chatwoot, sidekiq, Evolution y
Redis, ni el disco del servidor.

### 30. 🟠 Algo sigue llamando al webhook del flujo viejo de recepción

> **03/10:** Dueño encontró la dirección y la borró. Confirmado que el flujo
> vivo (`Recepción anterior`) usa otra (`…/webhook/93cec9c5-…`). Falta mirar
> que el registro de n8n ya no muestre "unknown webhook". Después de borrarla
> el registro seguía mostrando el mensaje (el registro no tiene hora: puede ser
> viejo). Próximo paso: mandar un mensaje de prueba y ver si aparecen líneas
> nuevas; si aparecen, buscar la dirección en Chatwoot → Bots (Agent Bot), en
> la configuración del inbox (canal API, "URL del webhook") y en el webhook de
> la instancia de Evolution.
>
> **Retomar aquí (03/10, noche):**
> - Chatwoot → Bots tiene 2: **DenTech** → `https://<N8N_CLOUD_VIEJO>/webhook/65ba78f4-…`
>   (otro n8n, el de la nube de la prueba inicial: **no** genera el registro de
>   nuestro n8n) y **Recepción anterior Bot** → `…<EASYPANEL_HOST>/webhook/93cec9c5-…`
>   (el vivo, no tocar). DenTech se recomienda borrar igual: si está asignado a
>   una bandeja, manda mensajes de pacientes a un servicio externo que no
>   usamos. Antes, confirmar en Bandejas → la bandeja → Bot que el elegido es
>   "Recepción anterior Bot".
> - Lo que llama a **nuestro** n8n con la dirección vieja sigue sin aparecer.
>   Prueba para ubicarlo: (1) Dueño anota la última línea del registro de n8n;
>   (2) Claude manda un mensaje solo por Chatwoot (`probar.py`) → ¿líneas
>   nuevas? = Chatwoot; (3) Dueño manda un WhatsApp desde el celular (Evolution
>   + Chatwoot) → líneas nuevas solo acá = webhook de la instancia de
>   Evolution; (4) sin líneas nuevas en ninguno = eran viejas, cerrado.

- El registro de n8n repite sin parar "Received request for unknown webhook
  … `<WEBHOOK_PATH_2>` is not registered". Ese webhook es
  el de `Recepción de mensajes` (`kkESFCiI0YLgirxD`), **archivado el 06/09**.
  Quien lo llama tiene configuradas todavía las dos direcciones (la vieja y la
  de `Recepción anterior`), así que cada mensaje se manda dos veces y una
  falla. Sospechoso principal: los webhooks de Chatwoot (sidekiq lleva 27 GB
  de tráfico de salida); si no, el webhook de Evolution.
- **Dueño:** en Chatwoot → Configuración → Integraciones → Webhooks, borrar
  la dirección que termina en `65ba78f4-…`. Si no está ahí, buscarla en la
  configuración de webhook de Evolution. Verificar: el registro de n8n deja
  de mostrar el mensaje.
- Para el manual: al dar de alta una clínica, Chatwoot tiene que tener **un
  solo** webhook, el de su n8n.

### 31. 🟠 Tres funciones de la base se pueden llamar desde afuera sin login — ✅ 2026-10-03

- Aviso de seguridad de Supabase: `auditar_claude()`, `tope_claude()` y
  `registrar_evento_turno()` son `SECURITY DEFINER` y los roles `anon` y
  `authenticated` las pueden ejecutar por `/rest/v1/rpc/…`. Hoy el riesgo es
  bajo (la clave `anon` no está publicada en ningún lado y
  `registrar_evento_turno` es de trigger), pero con el panel web la clave
  pasa a estar en el navegador.
- **Arreglo (S, SQL):** `REVOKE EXECUTE ON FUNCTION … FROM anon,
  authenticated, public;` para las tres. Entra también en el esquema base de
  `manual-instalacion.md`, Parte 0.
- Menor, mismo aviso: la extensión `unaccent` está en el esquema `public`.
- ✅ **Arreglado el 03/10:** `EXECUTE` revocado a `anon`, `authenticated` y
  `PUBLIC`, y dado explícito a `n8n_app` y `claude_pruebas` (las tres son
  funciones de trigger). Avisos de Supabase apagados, 5/5 pruebas. Plan
  archivado: `Archivo/base de datos/planes/2026-10-03-permisos-funciones.md`.
  Queda abierto lo menor de `unaccent`.

### 32. 🟢 Índices faltantes en claves foráneas (para el esquema base)

> **En el esquema base (12/10):** los 17 están en `config/esquema-base.sql`,
> parte 3b. En `turnos.dentista_id` va `(dentista_id, fecha)`, que también
> sirve para buscar la agenda. La base actual sigue sin ellos: con el volumen
> de hoy no hace falta. Se cierra cuando el esquema se use en la primera
> instalación.

- Supabase marca 17 claves foráneas sin índice (`turnos.cliente_id`,
  `turnos.dentista_id`, `turnos.tratamiento_id`, `clientes.consultorio_id`,
  tablas de stock y renegociaciones…). Con el volumen de hoy no se nota;
  agregarlos en el esquema base de `manual-instalacion.md`, Parte 0, así cada
  clínica nueva arranca con ellos.

### 33. 🟢 `If: ¿turno existe?` de `Reagendar turno (dentista)` con chequeo de tipo estricto — ✅ 2026-10-03

> **Arreglado el 03/10 (tamaño S, construyó Claude):** `looseTypeValidation:
> true` en el nodo; validado, publicado con OK de Dueño y probado por la
> bandeja (agendar → reagendar → cancelar como dentista; `Reagendar turno
> (dentista)` 10756 en `success`, pasa por la rama true con `dentista_id:
> "36"`). Base limpia. Respaldo previo:
> `respaldos-n8n/lY33QUWMDnhzyZMX-2026-10-03-0036.json`. Patrón 28 en
> `auditoria nocturna/patrones.md`.

- Ejec. 10551/10552 (prueba manual del 03/10, 02:31 UTC): "Wrong type: '36'
  is a number but was expecting a string". El nodo compara `dentista_id`
  como texto con validación estricta. Las ejecuciones reales (10528, 10579)
  pasaron, así que hoy llega como texto, pero si `Traer turno` alguna vez lo
  devuelve como número, se cae. **Arreglo (S):** activar "Convert types where
  required" (`looseTypeValidation`) o comparar `String($json.dentista_id)`.

### 34. ✅ (09/10) ~~🟢 "Vino Juan" sin turnos por marcar: el Asesor contesta de usted y sin el motivo~~
> **Arreglado en la tanda 3** (publicada el 09/10; Cerebro v35/v36, Asesor
> v26/v27, prueba real de Dueño ✅). Plan: `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`.


- Visto en la ronda 1 del tema 24 (03/10, caso R5, ejec. 11169 de `Asesor
  dentista`). Con "Turnos sin marcar: no", "vino Juan" va a agenda (por
  diseño) y el Asesor cae en el pipeline 8: "Por ahora no puedo registrar la
  asistencia de un paciente desde acá. Gestionelo por el circuito habitual."
  Funciona, pero sale de usted (el resto del bot tutea) y no dice lo que el
  dentista necesita saber: que no le queda ningún turno por marcar.
- **Arreglo posible (M, prompt del Asesor):** en el pipeline 7, para "Turnos
  sin marcar: no" y un aviso de asistencia, contestar "No te queda ningún
  turno por marcar" en vez de mandarlo al pipeline 8; y en el pipeline 8
  pedir el tuteo de forma explícita. No urgente.

### 35. ✅ (09/10) ~~🟠 El Cerebro (pacientes) confirma una corrección de stock que no hizo~~
> **Arreglado en la tanda 3** (publicada el 09/10; Cerebro v35/v36, Asesor
> v26/v27, prueba real de Dueño ✅). Plan: `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`.


- Visto el 04/10 00:59 UTC (`mensajes_historial`, conversación 7). El número de
  Dueño estaba en la ficha de paciente 13; escribió "corregí la anestesia. ayer
  no use ninguna" y el Cerebro contestó "Ya quedó anotada la corrección: ayer
  no usaste anestesia. Un dentista lo revisa apenas pueda." **No pasó nada**:
  el Cerebro no tiene herramientas de stock, el mov. 357 y el stock (78)
  siguieron iguales.
- Es el mismo problema de fondo que el grounding del Cerebro (afirmar una
  acción sin una herramienta que la respalde), en un tema fuera de su
  alcance. Riesgo real: un paciente pide algo que el bot no puede hacer y cree
  que quedó hecho.
- **Arreglo posible (M, prompt del Cerebro):** regla explícita para pedidos
  fuera de su alcance (stock, insumos, cosas de dentista): decir que no puede
  hacerlo por acá, sin prometer que "lo revisa alguien", salvo que haya una
  herramienta de derivación que lo registre. Sumar caso en `pruebas/casos.md`.
  Antes de diseñar: buscar la ejecución del Cerebro de ese mensaje y ver qué
  herramienta llamó (si llamó alguna).
- **08/10, diagnóstico (tanda 3):** sí llamó a una herramienta, `Derivar a
  dentista` (ejec. 11251 → 11252). Lo que estuvo mal fue la respuesta: el
  pipeline 5 dice "ya queda anotada la consulta", y el modelo lo convirtió en
  "ya quedó anotada la corrección". De paso salió el tema 41 (la derivación
  solo pone una etiqueta).

### 36. ✅ (06/10) ~~🟢 Agendar/Reagendar con un `tratamiento_id` inexistente: sin respuesta~~

> **Arreglado el 2026-10-06 (tanda 1)** en `Agendar turno` y `Agendar turno (dentista)`: `alwaysOutputData` en `Duración del tratamiento` + `¿Tratamiento existe?` → `Responder tratamiento no encontrado` (`disponible: false`, `motivo: tratamiento_no_encontrado`, mensaje al agente). Reagendar no hace falta: el `tratamiento_id` sale del turno guardado (clave foránea). Plan: `Archivo/Agendar turno/planes/2026-10-06-tanda-1-sin-respuesta.md`.

- Lo vio Codex al revisar `revalidar-superposicion.md` (04/10). En los 4
  workflows de agendar/reagendar, `Duración del tratamiento` (Postgres, sin
  `alwaysOutputData`) devuelve 0 filas si el tratamiento no existe y el flujo
  se corta → "The workflow did not return a response" → el agente dice "error
  del sistema" (patrón 1 de `auditoria nocturna/patrones.md`).
- Poco probable: el agente elige el tratamiento de la lista real. Es de antes;
  el tema 22 no lo empeora.
- **Arreglo** (patrón estándar): `alwaysOutputData` + rama con
  `{ ok: false, motivo: "tratamiento_no_encontrado" }`, o validar el
  tratamiento al principio.

### 37. ✅ (09/10) ~~🟠 El Asesor le pasa a `Reagendar turno (dentista)` un `turno_id` inventado~~
> **Arreglado en la tanda 3** (publicada el 09/10; Cerebro v35/v36, Asesor
> v26/v27, prueba real de Dueño ✅). Plan: `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`.


- Visto el 06/10 (pruebas de la tanda 1 por la bandeja, conv. 69). El dentista
  pidió pasar el turno de Juan del 14 al 15/10. `Consultar agenda propia`
  (ejec. 11841) le devolvió el turno con `id: "150"`, pero al confirmar el
  Asesor llamó a `Reagendar turno (dentista)` con `turno_id: 282`, que no
  existe (ejec. 11847). El flujo contestó bien `turno_no_encontrado` (tema 1)
  y el bot dijo "No se pudo reprogramar… confirmame nuevamente". Al segundo
  "sí" usó el 150 y anduvo.
- Es del modelo, no del flujo: el mismo problema de fondo que el grounding
  (tema 3), aplicado a un id. Riesgo real: con dos turnos parecidos podría
  mover el equivocado si el id inventado existiera.
- **Arreglo posible (M, prompt del Asesor, va con la tanda 3):** regla
  explícita de copiar el `id` del turno tal cual lo devolvió la agenda en ese
  mismo intercambio, nunca de memoria. Antes: ver de dónde salió el 282 (¿la
  memoria del chat tiene un turno 282 de pruebas viejas?). Sumar caso en
  `pruebas/casos.md`.
- **08/10, diagnóstico (tanda 3):** el 282 no está en la memoria. En el
  mensaje anterior al "sí" (ejec. 11840) el Asesor llamó a `Consultar agenda
  propia` (11841, devolvió el 150) y después a `Consultar disponibilidad`.
  Pero la memoria que cargó al "sí" (11846, `Postgres Chat Memory`) **solo
  tiene la llamada a disponibilidad** de ese mensaje: la de la agenda se
  perdió. Sin el id a la vista, el modelo inventó uno; recién después del
  `turno_no_encontrado` volvió a consultar la agenda. En el pipeline 5 la
  agenda siempre va antes que disponibilidad, así que su resultado se pierde
  siempre: que B11 haya andado el 08/10 fue porque volvió a consultar.

## Agregado 2026-10-08: tanda 2 (turnos reales)

Plan: `Archivo/Agendar turno/planes/2026-10-08-tanda-2-turnos-reales.md`.

### 38. 🟡 El CHECK de `turnos.modificado_por` no frena nada

- Visto el 07/10 al planificar la tanda 2 (con `db.py`, lectura).
  `turnos_modificado_por_chk` solo admite `paciente`, `dentista`, `sistema` y
  `panel`, pero el trigger `turnos_registrar_evento` es `BEFORE` y vacía la
  columna (`NEW.modificado_por := NULL`) **antes** de que Postgres revise el
  CHECK. Por eso `turnos_eventos.origen` ya tiene valores como
  `claude_pruebas`, `prueba` o `claude-demo`, de pruebas manuales.
- Riesgo: una falta de ortografía en un workflow o en el panel futuro
  (`Paciente`, `dentsta`) se guarda en silencio y rompe las estadísticas por
  origen.
- **Arreglo** (cambio de estructura, SQL que corre Dueño): validar dentro del
  trigger o poner un CHECK en `turnos_eventos.origen`. Antes hay que decidir
  qué pasa con un valor mal escrito: rechazar el cambio de turno (más seguro
  para los datos, pero un typo rompe el agendado) o guardarlo con origen
  vacío y un aviso (no rompe nada, pero se pierde el "quién"). Limpiar los
  orígenes de prueba con el corte a datos reales (`historial-de-turnos.md`,
  paso 3).
- **Decisión de Dueño (11/10): baja a prioridad 2, se hace con el panel web.**
  Probabilidad baja: en los 13 nodos el valor es fijo (no lo elige la IA) y
  quedó probado en la tanda 2; los valores raros de hoy son de SQL manual. El
  riesgo aparece solo al sumar un escritor nuevo (el panel, un flujo nuevo, la
  copia para otra clínica). Cuando se haga: opción b, guardar el cambio sin el
  "quién" y avisar por Telegram (lo accesorio no tira abajo lo principal).

### 39. ✅ (12/10) ~~🟠 `Vencer renegociaciones`: si falla la cancelación, el turno queda vivo para siempre~~

> **Arreglado en la tanda de Renegociación** (publicada el 12/10): marca
> primero, saltea el ítem si la marca da 0 filas, vuelve a `pendiente` si
> falla la cancelación (T5c no reproducible, anotado) y Telegram en cada
> caso. Plan: `Archivo/Renegociación de turno/planes/2026-10-12.md`.

- Lo vio Codex al revisar el plan de la tanda 2 (07/10). El cron primero
  marca la renegociación `vencida` y después llama a `Cancelar turno`. Si la
  cancelación falla, el turno sigue `confirmado` y la próxima corrida ya no
  lo toma (solo busca `pendiente`): nadie lo reintenta (patrones 6 y 20).
  Además, si la guarda de carrera devuelve 0 filas, puede cortar los ítems
  siguientes del lote.
- Desde la tanda 2 el cron tiene `errorWorkflow`, así que una falla avisa por
  Telegram, pero no se corrige sola.
- **Arreglo (M, rediseño del cron):** marcar `vencida` recién después de
  cancelar bien, o un estado intermedio que la corrida siguiente reintente;
  `alwaysOutputData` y `onError` por ítem.

### 40. ✅ (12/10, parte del cron) 🟢 Aviso de `Vencer renegociaciones` al paciente con la fecha cruda

> **El aviso del cron ya sale con la fecha legible** (tanda de Renegociación,
> T5: "el miércoles 21 de octubre a las 11:00"). Queda abierto el resto: el
> Telegram de `Send a text message` de los dos Agendar (aviso interno, menor).
> Plan: `Archivo/Renegociación de turno/planes/2026-10-12.md`.

- Visto el 08/10 en la prueba T11 de la tanda 2: "no llegamos a coordinar un
  nuevo horario para tu turno del 2026-10-14 a las 10:00:00".
- Mismo problema que el tema 29 (ya arreglado en otro aviso) y patrón 27.
- **Arreglo (S):** formatear fecha y hora como en el aviso del tema 29
  ("el miércoles 14 de octubre a las 10:00"). También lo tiene el Telegram de
  `Send a text message` de los dos Agendar (aviso interno, menor).

## Agregado 2026-10-08: planificación de la tanda 3 (prompts)

Plan: `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`. Al buscar las ejecuciones de los
temas 25, 28, 34, 35 y 37 cambió el diagnóstico de dos: el 35 sí derivó (lo
que estuvo mal fue la respuesta) y el 37 no había consultado la agenda. El 28
tiene dos causas: el orden de los mensajes es del flujo (y también afecta al
paciente), y la doble confirmación es del prompt, en los dos agentes. Detalle
en la tabla "Contexto" del plan.

### 41. ✅ (12/10) ~~🟡 `Derivar a dentista` solo pone una etiqueta: el motivo se pierde y no se avisa a nadie~~

> **Arreglado en la tanda de Renegociación** (publicada el 12/10): workflow
> nuevo `Avisar derivación a dentista` (`pU7IB0AHZpsh0brO`), llamado sin
> esperar. Nota privada con el motivo en la conversación del paciente y
> WhatsApp a su dentista (o a todos si no tiene); Telegram si falla. Conserva
> las etiquetas previas. Plan: `Archivo/Renegociación de turno/planes/2026-10-12.md`.

- Visto el 08/10 al diagnosticar el tema 35 (ejec. 11252). El sub-workflow
  (`z976901fyjbuhaBy`) tiene 4 nodos: trae las etiquetas de la conversación,
  le agrega `necesita-dentista` y las guarda. El `motivo` que le pasa el
  Cerebro no se usa, y no hay aviso por Telegram ni por WhatsApp.
- El Cerebro le dice al paciente que "un dentista lo revisa apenas pueda".
  Eso solo pasa si alguien mira las etiquetas de Chatwoot.
- **Antes de arreglar:** decisión de Dueño (a quién se avisa y por dónde: el
  dentista del paciente por WhatsApp, Telegram de la clínica, el panel
  futuro). Después, cambio de flujo (M): guardar el motivo (nota privada en
  la conversación o tabla) y avisar.
- **Decisión de Dueño (11/10): se avisa al dentista del paciente por
  WhatsApp**, con el nombre del paciente y el motivo. El motivo también
  queda guardado en la conversación.

## Agregado 2026-10-09: Ronda 1 de la tanda 3 (P1, P2, P3, P5)

Plan: `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`, "## Ronda 1". Salieron dos temas
nuevos, ninguno roto por la ronda.

### 42. 🟡 `Consultar agenda propia` le pasa al Asesor todos los turnos futuros

- Visto el 09/10 al planificar P2 (decisión R1-1). La consulta del
  sub-workflow (`OiYh8KSPIoyxcnIX`) no tiene límite de fechas ni de filas: trae
  todos los turnos `confirmado` del dentista desde ahora.
- Hoy no se nota (el dentista de prueba tiene 1-3 turnos). Con una agenda
  real son decenas o cientos de filas **en cada consulta**, también antes de
  cada cancelar o reagendar (pipelines 4 y 5). Eso sube los tokens y le hace
  más difícil al modelo encontrar el turno.
- **Arreglo (M, con el plan de tokens, antes de la segunda clínica):**
  parámetros `fecha_desde`/`fecha_hasta` en la herramienta, con un tope por
  defecto (por ejemplo, 30 días). Hay que mirar qué rango necesitan los
  pipelines 4 y 5 para encontrar un turno nombrado por fecha.

### 43. 🟢 Un bloqueo de varios días bloquea también los días en que el dentista no atiende

- Visto el 09/10 en R2b: "bloqueame del jueves 15 al martes 20" creó
  bloqueos del viernes 16 al lunes 19 (bloqueos 81-84), y el dentista 36 no
  atiende esos días. El pipeline 3 del Asesor dice que el rango se acota a los
  días de atención, pero el dentista de prueba puede no tener esos días
  cargados en su contexto. No hace daño: esos días igual no se ofrecen.
- **Antes de arreglar:** mirar qué "Días y horario de atención" le llega al
  Asesor para el dentista 36 y para uno real (ejec. 13308). Si al real le
  llegan bien, es solo un tema de los datos de prueba.

## Agregado 2026-10-11: revisión de la prueba por WhatsApp del 09/10

Revisión con el `/revisa` del mod 2 (ejecuciones 13379-13526). Todo lo demás
de la prueba salió bien; queda un tema nuevo.

### 44. ✅ (12/10) ~~🔴 El aviso de Renegociación al paciente sale sin fecha, hora ni motivo~~

> **Arreglado en la tanda de Renegociación** (publicada el 12/10): `content`
> como expresión válida con la fecha formateada; prompt de Renegociación v11
> sin "mover". Bandeja D1: "tu dentista no va a poder atenderte el miércoles
> 14 de octubre a las 11". Patrón 32 en `auditoria nocturna/patrones.md`.
> Plan: `Archivo/Renegociación de turno/planes/2026-10-12.md`.

- Visto en la ejec. 13519 (09/10, bloqueo del martes 13 que afectó el turno
  196 de Juan). El paciente recibió: "tuvimos que mover tu turno por un
  inconveniente en la agenda. Qué día te queda mejor para reprogramarlo?". Un
  paciente real no sabe de qué turno le hablan, y "mover" está mal: el turno
  queda para reprogramar.
- **Causa (confirmada contra el workflow publicado):** en "Detectar turnos
  afectados" (`QQNHlE4sFH5Lt74l`), nodo `Call 'Renegociación de turno'`, el
  campo `content` es
  `="[SISTEMA] Se bloqueó tu turno del " + $('When Executed by Another\nWorkflow').item.json.fecha + ...`:
  le faltan las `{{ }}`, así que n8n lo pasa como texto literal, y además los
  nombres de nodo quedaron cortados en dos renglones. El agente de
  Renegociación recibe la expresión sin evaluar y arranca sin datos (memoria
  vacía).
- **Arreglo (S):** reescribir `content` como expresión válida
  (`={{ "[SISTEMA] Se bloqueó tu turno del " + ... }}` con los nombres de nodo
  en una línea) y formatear fecha y hora para el paciente ("el martes 13 de
  octubre a las 11:00", como en el tema 29 y el 40). Revisar que el prompt de
  Renegociación no diga "mover". Va en la tanda de Renegociación (prioridad 1,
  punto 3 del handoff). Prueba: bloquear un día con un turno y leer el aviso.
- **Para aprender (cierre):** patrón para `auditoria nocturna/patrones.md`:
  campo de texto que empieza con `="` sin `{{ }}` = expresión que nunca se
  evalúa.

### 45. ✅ (26/10) ~~Si falla `Detectar turnos afectados`, el bloqueo queda guardado pero el dentista escucha "no pude"~~

> **Resuelto el 26/10** (publicado, plan archivado en `Archivo/asesor dentista/planes/2026-10-26-lote-hallazgos-45-52-53.md`): `Call 'Detectar turnos afectados'`
> sigue ante errores; un Code resume (`fallo`, `fallidos`, `total`), un If manda un Telegram y la respuesta trae
> `aviso_pacientes_fallo` y `mensaje_para_el_dentista` (sin afirmar que nadie fue avisado: el loop puede haber avisado a algunos).
> Probado con la colisión de id del 12/10 (ejec. 18976/18977). La excepción del paso 6 del pipeline 3 del prompt del Asesor ✅ ya está en el borrador de v31
> (sin publicar; sale con v31 en la prueba general).


- Visto el 12/10 en la bandeja de la tanda de Renegociación (ejec. 13780 →
  13781 → 13782). La falla la provocó la preparación de la prueba:
  renegociaciones sembradas con id fijo que chocaron con la secuencia. **No es
  de la tanda.** Lo que sí quedó a la vista: el bloqueo 88 (con su evento de
  Calendar) **quedó creado**, no se abrió ninguna renegociación, el paciente no
  recibió aviso y el Asesor le dijo al dentista "No pude completar el bloqueo…
  lo intento nuevamente". Si el dentista lo repite, el día ya figura como
  bloqueado (B7) y el turno afectado queda sin avisar.
- **Causa probable (sin leer el workflow todavía):** el workflow del bloqueo
  (`pysarHA4RAN2DVit`) guarda el bloqueo y después llama a `Detectar turnos
  afectados` esperando su resultado; el error del sub-workflow tira todo el
  workflow a error.
- **Arreglo posible (a decidir):** si `Detectar` falla, avisar por Telegram con
  el bloqueo y los turnos afectados, y que el Asesor diga "quedó bloqueado,
  pero no pude avisar a los pacientes; ya avisé para que lo revisen". Tamaño M.
  Hoy solo pasa con una falla de base o de Chatwoot en ese momento.
- **Para aprender:** sembrar con `db.py` **sin** `id` en tablas con identidad
  (`renegociaciones_activas`, `bloqueos_agenda`): un id fijo choca con la
  próxima fila que crea n8n. Va a `pruebas/casos.md`.

### 46. ✅ (16/10) El prompt de Renegociación se presenta como "Dentech" y no con el nombre de la clínica

> **Resuelto el 16/10:** Renegociación v12 dice "Sos la secretaria de
> {{NOMBRE_CLINICA}}". En la misma tanda, marcador nuevo `{{NOMBRE_ASISTENTE}}`
> (nombre que le ponen los dentistas; con pacientes solo si preguntan):
> Cerebro v39, Asesor v28, Stock v16. Publicado y probado por la bandeja.
> Plan: `Archivo/cerebro del agente/planes/2026-10-16-nombre-asistente-tema-46.md`.


- Visto el 12/10 al revisar los datos que usa el sistema para el cuestionario
  de la clínica. `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md`
  dice "Sos la secretaria de Dentech" (línea ~248), y también su
  `_para-pegar/prompt-renegociacion-turno-systemMessage.txt`. Dentech es el
  nombre del producto, no el de la clínica: al paciente le llega un nombre que
  no conoce. Ya estaba anotado como bloqueante en
  `archivo/handoff-hasta-2026-09-19.md` y se perdió.
- **Arreglo:** cambiar a `{{NOMBRE_CLINICA}}`, armar con
  `scripts/armar-prompt.py` y publicar (tamaño S, va por el ciclo). Revisar
  también el título y la línea ~142 del prompt (son notas, no van al bot) y
  los otros prompts, por si queda algún "Dentech" escrito a mano.
- **Bloquea la salida.**

### 47. 🟡 El bot no ve los avisos que el sistema le manda al paciente por su cuenta

- Visto el 12/10 al planificar `Archivo/Recordatorios/planes/2026-10-16.md` (detalle en
  `Archivo/Recordatorios/planes/2026-10-16-proceso.md`, "El Cerebro no ve
  `mensajes_historial`"). Los avisos de cancelación, agendado y reagendado
  del dentista, y el de `Vencer renegociaciones`, se guardan solo en
  `mensajes_historial`. El modelo del Cerebro solo ve `chatInput` y su
  memoria (`n8n_chat_histories`). `Traer historial de conversacion` solo lo
  usa el reintento del grounding, que está apagado.
- **Qué pasa:** si el paciente contesta el aviso ("y a qué hora me lo
  pasaste?"), el bot no sabe qué le dijeron. Se las arregla consultando los
  turnos, pero puede contestar como si no hubiera pasado nada. La nota 14 de
  `Cancelar turno (dentista)` dice lo contrario y está mal.
- **Arreglo posible (a decidir):** que esos avisos pasen por el
  sub-workflow `Avisar al paciente` del plan de recordatorios, que también
  escribe en la memoria del chat. Tamaño M, después de que ese plan esté
  publicado.

### 48. ✅ (16/10) El paciente no puede reagendar un turno que no sacó en esa misma conversación

> **Resuelto el 16/10:** `Consultar mis turnos` devuelve `dentista_id` y
> `tratamiento_id` (con `::int`) y el Cerebro v38 los toma de ahí al
> reagendar. Publicado y probado por la bandeja (A7b-A7f nuevos en
> `pruebas/casos.md`). Plan: `Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md`.
> Patrón 35 de `auditoria nocturna/patrones.md`.

- Visto el 16/10 en las pruebas de `Archivo/Recordatorios/planes/2026-10-16.md` (caso
  "no romper" A7, Cerebro ejec. 14661). El turno lo había agendado el
  dentista (B2). El paciente pidió "pasalo al martes 27/10 a la misma hora":
  el modelo llamó a `Consultar disponibilidad` sin `dentista_id`,
  `tratamiento_id` ni `excluir_turno_id` (n8n la rechazó: "Required → at
  dentista_id…") y terminó en `Derivar a dentista` ("Le pasé tu pedido a un
  dentista").
- **Causa:** `Call 'Consultar mis turnos'` devuelve el nombre del dentista y
  del tratamiento, pero no sus ids. En la corrida de siempre (A4 → A7) el
  paciente sacó el turno en la misma conversación y los ids quedan en la
  memoria del chat; si no, no hay de dónde sacarlos. Mismo fondo que el tema
  37 (un id no se toma de un mensaje anterior).
- **Por qué es 🔴:** el recordatorio termina con "si no podés venir avisame y
  lo movemos". A un paciente cuyo turno cargó el dentista, o que lo sacó hace
  semanas (la memoria guarda 15 mensajes), el bot no se lo puede mover y lo
  deriva. Pega en la promesa del aviso, que sale con la producción. Cancelar
  sí anda (solo necesita el id del turno, que `Consultar mis turnos` da).
  Dentro de una renegociación también anda (D5): Renegociación recibe los ids.
- **Arreglo probable:** que `Consultar mis turnos` devuelva también
  `dentista_id` y `tratamiento_id`, y que la regla del prompt diga de dónde
  tomarlos al reagendar. Tamaño M (sub-workflow + prompt del Cerebro).
  Antes de la salida.

### 49. ✅ Cortes de la conexión n8n → Supabase pierden mensajes de pacientes

> **✅ 19/10: cerrado** (plan archivado en
> `Archivo/base de datos/planes/2026-10-19-reintentos-postgres.md`; patrón 36
> de `auditoria nocturna/patrones.md`). Monitoreo de 63 h: 494 ejecuciones,
> ningún error de conexión; las 4 en error tienen otra causa (falta de
> crédito de OpenAI y una prueba en borrador del plan de horarios). Sigue
> abierto aparte: la red del VPS (cada conexión nueva tarda ~4 s), con Dueño
> en Hostinger/Easypanel, y que `Recepción anterior` avise al paciente si
> falla igual después de los reintentos.
>
> **16/10: reintento publicado** (plan archivado arriba):
> 87 nodos Postgres con 3 intentos y 3 s de espera (77 en los 31 activos,
> publicados; 10 en crons apagados, en borrador). Causa vista en los
> registros de Supabase: los pedidos no llegan al pooler durante el corte.
> `connectionTimeout: 10` se descartó: impedía conectar (R6, ejec.
> 15118-15120). Falta: pruebas de "no romper" por la bandeja, monitoreo de
> 48 h, y revisar la red del VPS (cada conexión nueva tarda ~4 s).

- Visto el 16/10 en las pruebas del tema 48 (`Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md`):
  el "sí" del paciente en D5 no tuvo respuesta. `Recepción anterior` ejec.
  14918 (18:12 UTC) se cortó en `Contar Mensajes Previos` con "The connection
  to the server was closed unexpectedly" (`read ECONNRESET`), antes de llegar
  al Cerebro. Reenviado, anduvo.
- **No es nuevo:** el mismo corte en los crons `Vencer renegociaciones` (14551
  y 14585 del 15/10, 14771 del 16/10 16:00 UTC) y "socket disconnected" en
  `Limpieza - Purgar memoria n8n_chat_histories` (14552). Ya figuraba como
  "error suelto" en el monitoreo de Stock
  (`Archivo/Stock/planes/2026-10-15-lista-y-criticos.md`), sin tema propio.
- **Por qué importa:** en un cron la corrida siguiente lo cubre; en un mensaje
  de paciente, el mensaje se pierde sin aviso y el paciente queda esperando.
  Con pacientes reales es un "el bot no me contestó".
- **Arreglo probable (a diagnosticar):** primero ver la causa (pooler de
  Supabase, conexiones ociosas que cierra el servidor, el VPS). Paliativo
  barato: `retryOnFail` (2 intentos, 1-2 s) en los nodos Postgres de
  `Recepción anterior` antes del Cerebro. Tamaño S-M. Antes de la salida.

## Agregado 2026-10-19: primera auditoría en la nube

Primera corrida de la auditoría en la nube (rutina a mano, plan
`today's plan/auditoria-nocturna.md`). Leyó por rotación 4 workflows sin cambios:
`Agendar turno` (`mzjO31ZGj9opz0d4`), `Agendar turno (dentista)`
(`2LPXRyLlHfLdU4lH`), `Agregar insumo` (`8vA87uY3ucUcZoJ7`) y `Actualizar
planilla de stock` (`Dr5qi021lbslILWt`). Hubo un solo lector (Opus) y el
verificador revisó los 4 hallazgos contra la foto. Ninguno está probado en n8n
todavía: al tomar cada uno, primero se confirma leyendo el workflow (etapa 1
del ciclo). Reporte entero, con la evidencia: `auditoria nocturna/reportes/2026-10-19.md`.

### 50. ✅ (25/10) ~~🟠 Agendar (los dos): si falla la sync con Calendar, el agente recibe la respuesta de Telegram~~
> **Arreglado (publicado 21/10, pruebas cerradas 25/10)** junto con el tema 54: los 6 workflows de turnos responden siempre con su `Responder…` al final, en serie, y `Revalidar slot libre` mira el horario de atención. Plan: `Archivo/Agendar turno/planes/2026-10-25-respuesta-y-horario.md`.

- **En plan (20/10):** `Archivo/Agendar turno/planes/2026-10-25-respuesta-y-horario.md`.
  Ampliado a 6 workflows: también Cancelar (los dos) y las ramas de éxito de
  Agendar y Reagendar (dentista). `Cancelar turno (dentista)` hoy devuelve
  `{success: true}` del historial (ejec. 16519).

- **Qué pasa:** `Marcar turno con error de sync` sale en paralelo a
  `Responder error de sincronización` y a `Send a text message` (Telegram).
  Con `executionOrder: v1`, las ramas corren de arriba hacia abajo según su
  posición en el lienzo: Telegram queda más abajo y corre último. Un
  sub-workflow devuelve lo del último nodo que corrió, así que al Cerebro o al
  Asesor no le llega `disponible: false`, le llega el objeto de Telegram.
- **En la práctica:** cuando falla Calendar (por ejemplo, una credencial de
  Google desconectada, como en el tema 27), el bot puede contestar "error del
  sistema" o hasta dar el turno por hecho, cuando en la base quedó en `error`.
- **Arreglo sugerido:** poner el aviso en serie (`Marcar…` → Telegram →
  `Responder error…`). Telegram ya tiene `onError: continueRegularOutput`.
  En `Agendar turno (dentista)`, poner también en serie la rama de éxito, que
  hoy anda solo porque la cadena de aviso quedó dibujada más arriba. Tamaño
  S, probar forzando `sync_exitosa: false`.
- **Patrón:** 5, con una variante nueva: el orden de las ramas paralelas lo
  decide la posición en el lienzo.

### 51. 🟠 Agendar (los dos): cuenta de Chatwoot y chat de Telegram escritos a mano

- **Qué pasa:** las tres URL de Chatwoot de `Agendar turno (dentista)` tienen
  fijos el host y `accounts/1`. El `chatId` de `Send a text message` está fijo
  en los dos Agendar.
- **En la práctica:** hoy anda. Con una segunda clínica, el aviso al paciente
  se busca en la cuenta 1 y no sale, sin que nadie se entere (toda la cadena
  sigue con `continueRegularOutput`), y las fallas de todas las clínicas
  llegan al mismo chat de Telegram.
- **Arreglo sugerido:** sacar la cuenta de Chatwoot y el chat de avisos de
  `consultorios` (o de una variable por instancia). **Va con el tema 15**
  (multi-clínica), que no lo incluía. Revisar también los avisos de Cancelar y
  Reagendar (dentista).

### 52. ✅ (26/10) ~~`Agendar turno (dentista)`: si el aviso al paciente no sale, el historial lo guarda como enviado~~

> **Resuelto el 26/10** (plan archivado en `Archivo/asesor dentista/planes/2026-10-26-lote-hallazgos-45-52-53.md`): la cadena de seis nodos ya no existía (tema 47: `Avisar al paciente`,
> que no guarda el historial si el envío falla y avisa por Telegram). Faltaba que `Responder éxito` lo dijera: ahora avisa
> "no se pudo avisar al paciente". Cancelar y Reagendar (dentista) ya llaman a `Avisar al paciente`; solo su documentación estaba vieja (corregida).


- **Qué pasa:** los seis nodos de la cadena de aviso tienen
  `onError: continueRegularOutput` y ningún If revisa si el paso anterior
  funcionó. Si el `POST` a Chatwoot falla, `Guardar aviso en historial` igual
  inserta el mensaje en `mensajes_historial`.
- **En la práctica:** el dentista oye "turno agendado", el paciente no se
  entera y el historial dice que se le avisó. No hay plan B por Telegram, como
  sí tienen `Avisar derivación a dentista` (tema 41) y Renegociación.
- **Arreglo sugerido:** un If después de `Avisar al paciente…`: si vino el `id`
  del mensaje, guarda el historial; si no, Telegram "no pude avisarle al
  paciente del turno N". Revisar si Cancelar y Reagendar (dentista) tienen la
  misma cadena. Se puede juntar con el tema 47 (avisos por `Avisar al
  paciente`).

### 53. ✅ (26/10) ~~`Agregar insumo`: sin stock inicial, o con un mínimo que no es número, el "no se pudo" no dice por qué~~

> **Resuelto el 26/10** (plan archivado en `Archivo/asesor dentista/planes/2026-10-26-lote-hallazgos-45-52-53.md`): `Agregar insumo` devuelve `stock_inicial_invalido` o `stock_minimo_invalido` con un mensaje
> que dice qué falta; acepta "1,5". Probado (ejec. 18933-18968).


- **Qué pasa:** el `INSERT` exige `$4::numeric >= 0`. Si `stock_inicial` llega
  vacío, cae en el mensaje genérico "No se pudo agregar el insumo.". Si
  `stock_minimo` (sin tipo en el trigger) llega como "2 cajas", el `::numeric`
  tira un error y el agente dice "error del sistema".
- **En la práctica:** "agregá guantes" sin cantidad termina en un "no se pudo"
  sin explicación. No se pierden datos.
- **Arreglo sugerido:** un `resultado` propio (`stock_inicial_invalido`) con un
  mensaje que diga qué falta, y tipar `stock_minimo` como `number` en el
  trigger. Tamaño S.

**Documentación desfasada (✅ 26/10, hecha en el lote de Codex del plan archivado arriba):** el
reporte lista 8 notas de `nodos/` que no coinciden con n8n. En los dos Agendar:
los "Pendientes" del `_index` (ya resueltos), `07` (`modificado_por`), `15` y
`02` (dicen "sin reintentos", pero tienen 3), `18` y `23` del dentista. En Stock:
el `updatedAt` en `workflow.md` de `Actualizar planilla de stock` y de `Agregar
insumo`. Según el reporte, también queda resuelto el 13b de
`hallazgos-auditoria-final.md` (y la pregunta 8b): confirmarlo al documentar.

**Sospechas sin confirmar (para la próxima auditoría o al tomar el 50):** qué
pasa si `Sincronizar turno con Calendar` tira error en vez de devolver
`sync_exitosa: false` (el `Call` no tiene `onError`); si `Sincronizar
pantalla de stock` puede devolver 0 ítems (el `Call` de `Agregar insumo` no
tiene `alwaysOutputData`); dos "sí" simultáneos para el mismo horario (no hay
bloqueo entre revalidar e insertar); agendar en el pasado; el cruce por
consultorio en `Agendar turno (dentista)`; y si el cron de la planilla manda
el aviso de críticos todos los días cuando se prenda (paso 46).

## Agregado 2026-10-20: cierre de horario por dentista y aviso de derivación

Salieron de las pruebas de los dos planes, archivados en
`Archivo/Consultar disponibilidad/planes/2026-10-20.md` y
`Archivo/derivación/planes/2026-10-20.md`. Ninguno rompió una prueba.

### 54. ✅ (25/10) ~~🟡 Agendar y Reagendar no validan el horario de atención~~
> **Arreglado (publicado 21/10, pruebas cerradas 25/10)** junto con el tema 50: los 6 workflows de turnos responden siempre con su `Responder…` al final, en serie, y `Revalidar slot libre` mira el horario de atención. Plan: `Archivo/Agendar turno/planes/2026-10-25-respuesta-y-horario.md`.

- **En plan (20/10):** `Archivo/Agendar turno/planes/2026-10-25-respuesta-y-horario.md`.
  Solo en los dos del paciente: el dentista puede agendar fuera de su horario
  (decisión de Dueño).

- **Qué pasa:** `Agendar turno` y `Reagendar turno` (y sus versiones del
  dentista) confían en que el agente consultó `Consultar disponibilidad`
  antes. `Revalidar slot libre` (tema 22) solo mira superposiciones con
  otros turnos, no `horarios_atencion`.
- **En la práctica:** si el agente se saltea la consulta (o el dentista pide
  una hora a mano), puede quedar un turno fuera del horario del dentista. En
  las pruebas del 18 al 20/10 no pasó: los agentes siempre consultaron antes.
- **Arreglo sugerido:** en la misma revalidación, comprobar que el turno
  entero cae dentro de una franja de ese dentista ese día de la semana. Si
  no, la misma respuesta que "no está libre". Tamaño M (4 workflows).

### 55. 🟢 Detalles menores de los dos planes

- **Punto doble en el aviso de derivación:** el motivo ya trae punto y
  `Armar avisos` agrega otro (`cepillarse.".`). Sacar el punto final del
  motivo antes de armar el texto. Tamaño S.
- **"Ese día no atendés" de más (H5d):** si el dentista no tiene ninguna
  franja cargada, el Asesor dice "ese día no atendés. Además, no tenés el
  horario cargado". Con el horario vacío, `atiende_ese_dia` da `false`. Basta
  con la segunda parte: ajustar el prompt cuando se toque por otra cosa.
- **El envío del Cerebro no reintenta (B5, 20/10):** el `HTTP Request` que
  manda la respuesta a Chatwoot falló 2 veces por DNS del VPS (`EAI_AGAIN`,
  ejec. 16453/16459) y el mensaje se perdió. Va con lo de la red del VPS
  (tema 49, pendiente de Dueño en Hostinger/Easypanel); si sigue pasando,
  reintentos en ese nodo (patrón 36).
- **`Clasificador` del Asesor sin reintento (21/10):** dos 503 de OpenAI
  ("servers are currently overloaded", ejec. 17263 y 17355) cortaron el
  nodo y el dentista no recibió respuesta. Activar `retryOnFail` (2-3
  intentos) en el `Clasificador` y en su `OpenAI Chat Model1`. Tamaño S.

## Agregado 2026-11-10: escalón 4b del portugués

Salieron de la revisión y las pruebas del 4b (`today's plan/idioma-portugues-switch.md`,
`### Resultado de la prueba del 4b`). Ninguno lo trajo el portugués: en español
pasa igual, y ninguno rompió una prueba.

### 56. 🟢 `relajarTildesSeguras` solo le saca la tilde a "cómo"
- **Qué pasa:** en `Sanitizar formato` (Cerebro y Renegociación), la regla usa
  `\b` de JavaScript, que no toma la "é"/"á" como letra. Por eso "qué" y "acá"
  nunca pierden la tilde; solo funciona con "cómo".
- **En la práctica:** el bot escribe "qué" con tilde. Es cosmético: las tildes
  relajadas son a propósito (bot lo más humano posible), pero la regla no hace
  lo que dice.
- **Arreglo sugerido:** cambiar `\b` por límites con clases Unicode
  (`(?<![\p{L}])…(?![\p{L}])` con la bandera `u`). Tamaño S, en los dos workflows.

### 57. 🟢 `Call 'Renegociación de turno'` del Cerebro pasa el nombre con un `=` adelante
- **Qué pasa:** el parámetro `nombre` está como `=={{ … }}` (doble `=`), así que
  a Renegociación le llega "=Juan". Lo vio el revisor del 4b; es de antes.
- **Arreglo sugerido:** dejar un solo `=`. Tamaño S (un parámetro), junto con el
  próximo cambio del Cerebro.

### 58. 🟡 La apertura de Renegociación repite el motivo del dentista
- **Qué pasa:** la consigna dice "Motivo que anotó el dentista (es para vos, no
  lo repitas tal cual)", y el agente igual lo dice: "va a estar en un congreso" /
  "estará em um congresso" (ejec. 21182 del 10/11; en español, igual en la tanda
  del 09/11).
- **En la práctica:** si el dentista anota algo personal ("cirugía", "viaje"),
  el paciente lo lee.
- **Arreglo sugerido:** decidir con Dueño si el motivo se puede decir de forma
  genérica ("un compromiso") o no se dice nunca, y reforzarlo en el prompt de
  Renegociación con un ejemplo. Tamaño S (prompt).

### 59. 🟢 El agente a veces manda un `id` de más o en lugar del parámetro
- **Qué pasa:** en las llamadas a herramientas aparece un `id` que nadie pidió
  (`id: call_…` en `Cancelar turno`, `Consultar precios`, `Consultar mis turnos`).
  Una vez lo mandó **en lugar** de `turno_id`: `Call 'Reagendar turno'` dio
  "Required → at turno_id" (ejec. 21259, 10/11, en español) y el agente reintentó
  solo con `turno_id`.
- **En la práctica:** hasta ahora siempre se recupera en el mismo mensaje; cuesta
  una vuelta más de OpenAI.
- **Arreglo sugerido:** mirar si vuelve a pasar en la prueba general. Si pasa
  seguido, en la descripción de las herramientas de turnos decir "el parámetro se
  llama `turno_id`, no `id`". Tamaño S (descripciones).

## Agregado 2026-11-10: cierre de la tanda 1 de turnos

Sale de la decisión 5 de la tanda 1 del triage (archivada en
`Archivo/Cancelar turno/planes/2026-11-10-turnos-antes-de-salida.md`).

### 60. 🟢 Columnas `recordatorio_24h_enviado` y `recordatorio_2h_enviado` sin uso
- **Qué pasa:** `Enviar recordatorios de turnos` registra cada aviso en
  `recordatorios_enviados` (turno, aviso, hora de inicio) y no lee esas dos
  columnas de `turnos`. Quedaron de un diseño viejo.
- **Ojo:** los dos `Insertar turno` (`Agendar turno` y `Agendar turno
  (dentista)`) todavía las escriben con `false`, y `config/esquema-base.sql` las
  crea. Borrarlas de la base sin tocar esos dos nodos rompe el agendado.
- **Arreglo sugerido:** con la próxima migración, en este orden: sacarlas de los
  dos `Insertar turno` (publicar), después `alter table turnos drop column …`
  (lo corre Dueño) y sacarlas de `esquema-base.sql`. No traba la salida.

## Agregado 2026-12-02: Tanda Asesor-base

Sale del monitoreo de Codex de la Tanda Asesor-base (`pruebas/casos.md`, `## Corridas`, fila del 02/12).

### 61. 🟢 `Cancelar turno (dentista)` rechaza el `turno_id` cuando llega como texto
- **Qué pasa:** en LT-12 (ejec. 23063 del Asesor, 02/12) el Asesor mandó el `turno_id`
  como texto ("403") y la herramienta lo rechazó. Reintentó solo con número y salió bien.
- **En la práctica:** el dentista no nota nada; cuesta una vuelta más de OpenAI, y si
  algún día no reintenta, el dentista escucha "no se pudo". Es de la familia del tema 59.
- **Arreglo sugerido:** que la herramienta acepte los dos formatos (convertir a número
  en el sub-workflow o en el `$fromAI`). Tamaño S, cambio en n8n por el ciclo. Decisión
  de Dueño (02/12): no se arregla ahora; va con el próximo cambio que toque las
  herramientas de turnos del Asesor. No traba la salida.

## Próximos pasos

0. ✅ Temas 20 y 22 (04/10). El tema 21 (un minuto) se hace junto con el 19, antes de prender los crons.
1. Tema 1 (urgente): leer los dos workflows en n8n, armar en modo profesor,
   probar por WhatsApp con un turno inexistente y uno ajeno.
2. Tema 2 en la misma pasada (mismo patrón). El tema 1 incluye los clones del
   dentista. Después del tema 1 sigue el tema 10 de `hallazgos-auditoria-final.md`.
3. Tema 3: decisión del dueño (reconectar o borrar) → si reconectar, reabrir
   `plan-verificar-grounding.md`.
4. Temas 4 a 6: se aplican en sus planes (tokens, historial, zona horaria).
5. Tema 7 y preguntas 8: una charla corta con el dueño.
5b. Temas 14 a 19 (Stock): el 14 y el 15 antes de sumar un segundo
   consultorio; el 16 y el 17 en una pasada corta de modo profesor; el 18 se
   reparte en sus planes (historial de turnos, paso 42 y paso 46 de stock); el
   19 es condición para activar los crons en el paso 46.
5c. Temas 23 a 29 (primera corrida de `pruebas/casos.md`): el 27 lo hace
   Dueño (reconectar la credencial). El 23 y el 26 son tamaño S. El 24 y el 25
   son cambios de prompt (M). El 28 y el 29 son menores. Al cerrar cada uno, se
   vuelve a correr su caso en `pruebas/casos.md`.
5d. Temas 50 a 53 (primera auditoría en la nube, 19/10): ✅ el 50 (con el
   54, 25/10). El 51 va con el tema 15. El 52
   se puede juntar con el 47. El 53 es menor. ✅ 26/10: 45, 52, 53 y la
   documentación desfasada (lote archivado).
5e. Tema 61 (02/12, Tanda Asesor-base): con el próximo cambio de las herramientas de
   turnos del Asesor, junto con el 59. No traba la salida.
6. Al cambiar un workflow, actualizar su documentación en `nodos/` y el
   `updatedAt` en `node-list-sistema.md` (regla de AGENTS.md).
