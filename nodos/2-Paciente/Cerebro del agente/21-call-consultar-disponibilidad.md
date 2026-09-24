# Nodo 21: Call 'Consultar disponibilidad'

- **ID en n8n**: `8615aef0-421c-4693-baae-0269857e23a5`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar disponibilidad'
- **Grupo funcional**: Tool del `AI Agent` de pacientes — consultar horarios libres antes de agendar
- **Estado**: Productivo

- **Descripción**:
  Le permite al `AI Agent` traer los horarios libres de un dentista para un
  tratamiento en una fecha puntual, antes de ofrecer o confirmar un turno.

- **Rol en el sistema**:
  Evita que el agente invente disponibilidad — es prerrequisito obligatorio
  (por prompt) antes de `Call 'Agendar turno'` y antes de confirmar un
  `Call 'Reagendar turno'` con una hora nueva.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: `tratamiento_id`, `fecha`, `dentista_id` (decididos por el
  modelo), `hora_deseada` (opcional) y `excluir_turno_id` (opcional).

- **Parámetros técnicos**:
  - `description`: "Devuelve los horarios libres de un dentista para un
    tratamiento en una fecha puntual. Usar SIEMPRE antes de agendar, para
    ofrecer horarios reales — nunca inventar disponibilidad. Parámetros:
    dentista_id, tratamiento_id, fecha (YYYY-MM-DD), y opcionalmente
    hora_deseada (HH:MM) cuando el paciente pidió una hora puntual ese día.

    Si mandás hora_deseada, la respuesta incluye el campo
    hora_deseada_disponible (true/false): usá SIEMPRE ese campo para
    decidir si esa hora puntual está libre o no, nunca lo infieras vos
    mirando la lista de slots — ya viene calculado. Si el paciente pidió
    varias horas puntuales (mismo día o días distintos), llamá a esta
    herramienta una vez por cada hora, con su fecha y hora_deseada
    correspondiente, y citá el hora_deseada_disponible de cada llamada por
    separado — nunca asumas que una hora está disponible porque otra del
    mismo pedido lo esté.

    El campo slots sigue trayendo horarios alternativos libres ese día,
    para ofrecer opciones cuando la hora pedida no está disponible o
    cuando el paciente no pidió una hora puntual."
  - `workflowId`: `O0HPAy2gzbT3uveh` ("Consultar disponibilidad").
  - `workflowInputs` (`mappingMode: defineBelow`):
    - `tratamiento_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('tratamiento_id', ``, 'number') }}`.
    - `fecha`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('fecha', ``, 'string') }}`.
    - `dentista_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('dentista_id', ``, 'number') }}`.
    - `hora_deseada`: `={{ $fromAI('hora_deseada', ``, 'string', '') }}` (default `''`).
    - `excluir_turno_id`: `={{ $fromAI('excluir_turno_id', ``, 'number') }}`.
  - `matchingColumns`: `[]`.

- **Expresiones clave**:
  - `$fromAI('hora_deseada', ``, 'string', '')` → único parámetro con
    default explícito (`''`), el resto son obligatorios sin default.

- **Comportamiento**: Se dispara antes de ofrecer/confirmar un horario
  (pipelines "2. Agendar" y "4. Reagendar/cambiar").

- **Salidas**: `slots` (horarios libres del día) y, si se mandó
  `hora_deseada`, también `hora_deseada_disponible` (boolean) — shape del
  sub-workflow "Consultar disponibilidad".

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` **y** `AI Agent(reintento)` (vía
    `ai_tool`, a los dos).

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - Es la tool más reusada del sistema: la usan también "Asesor dentista",
    "Renegociación de turno" y "Cerebro del agente" — se documenta en
    detalle como workflow propio en el grupo `4-Compartidas` (L4).
  - `excluir_turno_id` es clave en el flujo de reagendamiento: permite
    consultar disponibilidad sin que el propio turno que se está por mover
    cuente como "ocupado".

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).

---

## Sub-workflow invocado

- **Workflow invocado**: `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`).
- **Tools que expone**: N/A — se documenta como workflow del grupo
  `4-Compartidas` (L4).
- **Input que espera**: `{ tratamiento_id, fecha, dentista_id,
  hora_deseada?, excluir_turno_id? }`.
- **Output que devuelve**: `{ slots: [...], hora_deseada_disponible?:
  boolean }` — detalle en la doc del L4.
