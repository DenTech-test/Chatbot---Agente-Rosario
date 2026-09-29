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

### 1. 🔴 Cancelar y Reagendar (paciente y dentista) contestan "error del sistema" si el turno no existe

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
- **Evidencia**: auditoría del 2026-09-24; las notas 02/03 de los dos workflows
  describen hoy este comportamiento mal y se corrigen en el lote L5b.

### 2. 🟠 Sincronizar turno con Calendar sin guarda si el turno no existe

- **Qué pasa**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`), nodo
  `Traer turno completo` (`8d77a52f-b4d2-46ef-8f5e-a966a3a34d8f`): con 0 filas,
  el siguiente (`¿estado = 'cancelado'?`) evalúa un ítem vacío.
- **Decisión del dueño (2026-09-24)**: "creo que nunca pasa, pero no estaría
  mal reforzarlo por las dudas".
- **Cómo se arregla**: mismo patrón que el tema 1, devolviendo al que llama un
  resultado de sync fallida claro (que Agendar/Reagendar/Cancelar ya saben
  manejar como "sync fallida").

### 3. 🟠 La verificación de grounding del Cerebro está apagada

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

### 5. 🟡 Ningún flujo de turnos del paciente completa `modificado_por`

- Nodos que escriben `turnos` sin completar `modificado_por` (encontrados en el
  L3): `Insertar turno`, `Marcar turno con error de sync` (Agendar turno),
  `Actualizar turno`, `Revertir turno a horario anterior` (Reagendar turno),
  `Update rows in a table` (Cancelar turno).
- **Se aplica en** `today's plan/historial-de-turnos.md` (paso 4, completar
  `modificado_por`), antes del primer turno real. Los flujos "(dentista)" se
  suman cuando los documente el L6.

### 6. 🟡 Reagendar puede tomar como "ya pasado" un turno de hoy

- La comparación con "ahora" no pasa a hora de la clínica: un turno de hoy puede
  darse por pasado hasta 3 h antes.
- **Ya está en** `Archivo/Reagendar turno/planes/2026-09-28.md`, sección del nodo `Traer turno`
  de "Reagendar turno" (`ffX2QZ5G98mx0J4U`). Nada nuevo que planificar; el L3
  confirmó que sigue sin aplicar, igual que "Consultar mis turnos" sin el día de
  la semana (`today's plan/fix-fechas-dia-semana.md`, paso 3).

### 7. 🟢 Prompts desfasados entre el repo y n8n

- Cerebro: `prompt de agentes/cerebro/prompt-cerebro.md` (v31) tiene un
  pipeline "9. Consultar mis turnos" que el `systemMessage` de n8n no tiene.
  **Decidir** cuál vale: pegar la v31 completa (con `scripts/armar-prompt.py`)
  o sacar el pipeline 9 del repo.
- Asesor: repo v23, n8n v22. Es a propósito: la v23 se pega con el paso 47 de
  stock (`today's plan/control-de-stock.md`, decisión 36).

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
| f | Bloquear horario / `Crear evento bloque en google calendar` | Cambió de credencial de Google sin registro: ¿intencional? |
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

### 14. 🟠 `Registrar recuento` no filtra por consultorio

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

### 16. 🟡 `Sincronizar pantalla de stock` puede dejar la planilla vacía o sin respuesta

- `Clear sheet` borra la pestaña Stock **antes** de consultar la base: si la
  consulta falla, la planilla queda vacía hasta la próxima sincronización.
  Arreglo posible: consultar primero y borrar después.
- `Consultar stock de planilla` no tiene `alwaysOutputData`: con 0 insumos
  activos el flujo se corta y no devuelve nada (patrón "sub-workflow sin
  respuesta"). Hoy no pasa porque siempre hay insumos.
- Los que lo llaman tienen `On Error → Continue`, así que ninguno de los dos
  casos rompe la respuesta al dentista: solo la planilla queda mal.

### 17. 🟡 `Ajustar stock`: rama "no encontrado" sin nodo y escritura en dos pasos

- `If: ¿insumo resuelto?` → la salida false no tiene nada conectado: puede dar
  "The workflow did not return a response" y el agente contestaría "error del
  sistema". Desde el paso 34d casi siempre llega un `insumo_id` válido, así que
  es poco probable, pero es el mismo patrón que ya pasó 4 veces.
- El movimiento (`Insertar movimiento de ajuste`) y el `UPDATE` del saldo son
  dos nodos separados, sin transacción: si falla el segundo, queda el
  movimiento sin el saldo actualizado. Además no manda `confirmado`.

### 18. 🟢 Detalles menores

- `Registrar cierre de día`: el `UPDATE turnos` no completa `modificado_por`
  (mismo tema 5; sumarlo en `historial-de-turnos.md`).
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
- `Generar lista de compras`: nadie manda la lista todavía y `proxima_compra`
  no avanza si nadie confirma la compra. Ya es el paso 42 de stock.

### 19. 🟡 Crons de Stock: blindarlos antes de activarlos (lote L10c)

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

### 20. 🟠 `Reagendar turno` (paciente) perdió el cruce por consultorio compartido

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

## Agregado 2026-09-28: auditoría de Opus de L10-L11

### 21. 🔴 (cuando se prenda el cron) `Enviar recuento` falla siempre: nombre de nodo equivocado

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

### 22. 🟡 `Revalidar slot libre` compara solo la hora de inicio exacta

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

## Próximos pasos

0. Tema 20 (corto, antes del primer turno real): devolverle el cruce por
   consultorio a `Reagendar turno`; en la misma pasada, revisar el tema 22.
   El tema 21 (un minuto) se hace junto con el 19, antes de prender los crons.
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
6. Al cambiar un workflow, actualizar su documentación en `nodos/` y el
   `updatedAt` en `node-list-sistema.md` (regla de AGENTS.md).
