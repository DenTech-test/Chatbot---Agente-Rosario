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

### 1. 🔴 Cancelar y Reagendar (paciente) contestan "error del sistema" si el turno no existe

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
- **Ya está en** `today's plan/zona-horaria.md`, sección del nodo `Traer turno`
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

Aparecieron al documentar los lotes L6 a L8 y en la auditoría final de Opus.
Nada se tocó en n8n. Evidencia en las notas citadas y en `node-list-sistema.md`.

### 9. 🔴 El tema 1 también afecta a los clones del dentista

"Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`) y "Reagendar turno (dentista)"
(`lY33QUWMDnhzyZMX`): `Traer turno` tampoco tiene `alwaysOutputData`. Con 0
filas el sub-workflow no responde. **Decidir** si se arreglan en la misma
pasada que el tema 1. Lo más probable es que sí, porque es el mismo arreglo.

### 10. 🟠 "Vencer renegociaciones" puede dejar renegociaciones vencidas sin avisar

`Lrwhqj6rgUkI7zDc`, cron cada hora.
- No tiene `errorWorkflow`: si falla `Avisar al paciente` (Chatwoot), el turno
  ya se canceló y la renegociación ya quedó `vencida`, y nadie se entera.
- Si `Marcar renegociación vencida` o `Call 'Cancelar turno'` devuelven 0
  ítems, termina toda la corrida, no solo esa rama. Pasa, por ejemplo, si el
  turno ya no está `confirmado`, porque "Cancelar turno" (paciente) no responde
  (tema 1). Esa renegociación queda `vencida` sin aviso y no se vuelve a
  intentar. Las que venían después esperan a la hora siguiente.
- Pruebas no registradas: V8 (renegociación sin `conversation_id` → aviso por
  Telegram) y 2.C (el agente no dice que canceló sin haber cancelado), de
  `plan maestro de mejora/retest-renegociacion-pendientes.md`.

### 11. 🟡 La tool `Call 'Reagendar turno'` de Renegociación tiene la descripción del Cerebro

"Renegociación de turno" (`qaIjHARdOqVI2nIt`): el `description` le dice al
modelo que la use "solo después de llamar a Consultar mis turnos", pero este
agente no tiene esa tool y el `turno_id` viene fijo. El modelo se puede trabar
y no llegar a confirmar el reagendado. Arreglo: escribir un `description` propio.

### 12. 🟡 Los cron no avisan si fallan

Ninguno de los de `8-Programados` (los 2 de Limpieza y Notificación de error)
ni "Vencer renegociaciones" tiene `errorWorkflow`. Solo está confirmado en
Recepción anterior y Cerebro del agente. **Decidir**: ¿se les pone
"Notificación de error" a todos los cron? ¿Se revisan uno por uno los ~26
workflows?

### 13. 🟢 Menores

- "Limpieza - Purgar memoria n8n_chat_histories" (`JEBhk4uylKdWfKNZ`),
  `Calcular corte seguro`: si no encuentra un corte seguro, devuelve `[]` y
  termina la corrida. Las sesiones siguientes no se purgan. Es un caso raro,
  pero si pasa, se repite en cada corrida.
- "Agendar turno (dentista)", `Send a text message`: tiene el mismo problema
  que la pregunta b del tema 8 (usa `$('Insertar turno')` en vez de `Preparar
  id para sync`). ¿Se corrigen los dos juntos?
- "Limpieza - Resumir y purgar mensajes_historial" tiene su propia zona horaria
  (Buenos Aires). ¿Sirve como alternativa para `zona-horaria.md`: configurar la
  zona en cada workflow en vez de usar `AT TIME ZONE` en cada consulta?
- ¿Siguen abiertos `retest-renegociacion-pendientes.md`,
  `4-cancelar-desde-renegociacion.md` y `renegociacion-vencida.md`, o se
  cerraron en alguna sesión que no quedó en el repo?
- Hook de pre-commit: revisa línea por línea, así que no detecta un nombre
  partido entre dos líneas ni la variante sin tilde del nombre de `Dentista C`.
  Hay casos así en planes viejos: `cambio-prompt-agente.md:196`,
  `faq-info-general-cerebro.md:128`, `llenar-datos-consultorio.md:218` y el
  handoff archivado hasta el 19/09. **Decidir** si se tapan y si se refuerza el
  hook. Además, "hora de pared en" + la ciudad real se coló en una nota del L7
  (ya tapado el 25/09): conviene revisar si el hook busca la ciudad.

## Próximos pasos

1. Tema 1 (urgente): leer los dos workflows en n8n, armar en modo profesor,
   probar por WhatsApp con un turno inexistente y uno ajeno.
2. Tema 2 en la misma pasada (mismo patrón), y el tema 9 si el dueño aprueba.
   El tema 10 (Vencer renegociaciones) mejora solo con el tema 1.
3. Tema 3: decisión del dueño (reconectar o borrar) → si reconectar, reabrir
   `plan-verificar-grounding.md`.
4. Temas 4 a 6: se aplican en sus planes (tokens, historial, zona horaria).
5. Tema 7 y preguntas 8: una charla corta con el dueño.
6. Al cambiar un workflow, actualizar su documentación en `nodos/` y el
   `updatedAt` en `node-list-sistema.md` (regla de AGENTS.md).
