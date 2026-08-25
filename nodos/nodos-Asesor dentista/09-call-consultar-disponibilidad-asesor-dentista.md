# Nodo 09: Call 'Consultar disponibilidad' (Asesor dentista)

- **ID en n8n**: `c43594dc-d83d-4b86-a0b3-c95f1c528e8e`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar disponibilidad'
- **Grupo funcional**: Tool del `AI Agent` — apoyo de la regla 4 (validar horario antes de reagendar)
- **Estado**: Productivo, pero con un gap conocido pendiente (ver "Notas / gotchas").

- **Descripción**:
  Le permite al `AI Agent` chequear los horarios libres del dentista antes
  de reagendar un turno, reusando el sub-workflow compartido `Consultar
  disponibilidad` (el mismo que usan los pacientes al agendar).

- **Rol en el sistema**:
  Evita que el agente asuma que un horario está libre sin comprobarlo — es
  el mismo principio de "nunca inventar disponibilidad" que ya aplica del
  lado paciente.

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: ítem actual (`dentista_id`) + `tratamiento_id`, `fecha` decididos por el modelo.

- **Parámetros técnicos**:
  - `description`: "Devuelve los horarios libres del dentista que está
    escribiendo para un tratamiento en una fecha puntual. Usar antes de
    reagendar, para confirmar que el horario nuevo está libre — nunca
    inventar disponibilidad. Parámetros: tratamiento_id, fecha (YYYY-MM-DD)."
  - `workflowId`: `O0HPAy2gzbT3uveh` ("Consultar disponibilidad").
  - `workflowInputs` → `dentista_id`: `={{ $json.dentista_id }}` (fijo);
    `tratamiento_id`, `fecha`: modo IA. **No mapea `hora_deseada`** (ver
    "Notas / gotchas").

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → fijo.

- **Comportamiento**: Se dispara en la regla 4, cuando el horario nuevo
  pedido por el dentista no fue chequeado antes en la misma conversación.

- **Salidas**: `{ fecha, hora_deseada: null, hora_deseada_disponible: null, slots: [...] }`
  (el sub-workflow siempre calcula estos 3 campos; acá `hora_deseada`
  siempre llega `null` porque esta tool no la manda — ver gap abajo).

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Gap pendiente, detectado el 2026-08-11, sin corregir a la fecha de
    esta nota**: el sub-workflow `Consultar disponibilidad` fue extendido
    ese mismo día con un input opcional `hora_deseada` y un campo calculado
    `hora_deseada_disponible`, específicamente para resolver el bug 3 del
    paso 10 (el modelo no comparaba de forma confiable una hora puntual
    contra una lista larga de `slots`). La tool homónima de "Cerebro del
    agente" (`Call 'Consultar disponibilidad'`, usada al agendar/reagendar
    del lado paciente) ya se actualizó para mapear `hora_deseada` y su
    `description` ya le dice al modelo que cite
    `hora_deseada_disponible`. **Esta tool (lado dentista) no se tocó** — no
    fue la que falló en la prueba del 2026-08-11 (que fue del lado
    paciente), pero el mismo bug puede repetirse el día que se pruebe
    reagendar con una hora puntual específica del lado dentista. Queda
    registrado en `pickup/handoff/latest.md` como pendiente no bloqueante.
    Fix cuando se retome: agregar `hora_deseada: $fromAI('hora_deseada', ...)`
    al mapeo de `workflowInputs` y actualizar la `description` con la misma
    instrucción que ya tiene la tool de "Cerebro del agente".

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado (paso 6.7), apuntando al sub-workflow compartido.
  - 2026-08-11: el sub-workflow invocado (`Consultar disponibilidad`) se
    extendió con `hora_deseada`/`hora_deseada_disponible`, pero esta tool no
    se actualizó para usarlo (ver "Notas / gotchas").

## Sub-workflow invocado

- **Workflow invocado**: `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`) — compartido con "Cerebro del agente", no exclusivo de este agente.
- **Tools que expone**: N/A — sub-workflow de cálculo (Postgres + Code), no un agente con tools propias.
- **Input que espera**: `{ dentista_id: number, tratamiento_id: number, fecha: string, hora_deseada?: string }` — esta tool solo manda los primeros 3.
- **Output que devuelve**: `{ fecha, hora_deseada, hora_deseada_disponible, slots: [{hora_inicio, hora_fin}, ...] }`.
