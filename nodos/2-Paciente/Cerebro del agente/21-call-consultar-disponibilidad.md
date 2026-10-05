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
  También comprueba la hora pedida con otros dentistas en una llamada.

- **Rol en el sistema**:
  Evita que el agente invente disponibilidad — es prerrequisito obligatorio
  (por prompt) antes de `Call 'Agendar turno'` y antes de confirmar un
  `Call 'Reagendar turno'` con una hora nueva.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: `tratamiento_id`, `fecha`, `dentista_id` (decididos por el
  modelo), `hora_deseada`, `excluir_turno_id` y `otros_dentistas_ids` (opcionales).

- **Parámetros técnicos**:
  - `description` literal:
    ```text
     Devuelve los horarios libres de un dentista para un tratamiento en una fecha puntual. Usar SIEMPRE antes de agendar, para ofrecer horarios reales — nunca inventar disponibilidad. Parámetros: dentista_id, tratamiento_id, fecha (YYYY-MM-DD), y opcionalmente hora_deseada (HH:MM) cuando el paciente pidió una hora puntual ese día.

    Si mandás hora_deseada, la respuesta incluye el campo hora_deseada_disponible (true/false): usá SIEMPRE ese campo para decidir si esa hora puntual está libre o no, nunca lo infieras vos mirando la lista de slots — ya viene calculado. Si el paciente pidió varias horas puntuales (mismo día o días distintos), llamá a esta herramienta una vez por cada hora, con su fecha y hora_deseada correspondiente, y citá el hora_deseada_disponible de cada llamada por separado — nunca asumas que una hora está disponible porque otra del mismo pedido lo esté.

    El campo slots sigue trayendo horarios alternativos libres ese día, para ofrecer opciones cuando la hora pedida no está disponible o cuando el paciente no pidió una hora puntual.

    Chequeo cruzado: si la hora pedida no está libre con el dentista original, mandá en la misma llamada otros_dentistas_ids con los demás dentistas que hacen ese tratamiento, separados por coma (ej. "10,11,12"). La respuesta trae hora_deseada_en_otros: [{dentista_id, disponible}] para cada uno. Usá SIEMPRE ese campo, nunca llames una vez por dentista.
    ```
  - `workflowId`: `O0HPAy2gzbT3uveh` ("Consultar disponibilidad"), modo `list`.
  - `workflowInputs.mappingMode`: `defineBelow`.
  - Valores mapeados:
    - `tratamiento_id`:
      ```js
      ={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('tratamiento_id', ``, 'number') }}
      ```
    - `fecha`:
      ```js
      ={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('fecha', ``, 'string') }}
      ```
    - `dentista_id`:
      ```js
      ={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('dentista_id', ``, 'number') }}
      ```
    - `hora_deseada`:
      ```js
      ={{ $fromAI('hora_deseada', ``, 'string', '') }}
      ```
    - `excluir_turno_id`:
      ```js
      ={{ $fromAI('excluir_turno_id', ``, 'number') }}
      ```
    - `otros_dentistas_ids`:
      ```js
      ={{ $fromAI('otros_dentistas_ids', 'IDs de los otros dentistas que hacen el tratamiento, separados por coma (ej. "10,11,12"). Vacío si no hace falta el chequeo cruzado.', 'string', '') }}
      ```
  - `matchingColumns`: `[]`.
  - Schema: los seis campos visibles, `required: false`, `removed: false`;
    `dentista_id`, `tratamiento_id`, `excluir_turno_id` son `number`;
    `fecha`, `hora_deseada`, `otros_dentistas_ids` son `string`.
  - `attemptToConvertTypes`: `false`; `convertFieldsToString`: `false`.

- **Expresiones clave**:
  - Los seis `$fromAI` literales están arriba. `hora_deseada` y
    `otros_dentistas_ids` tienen default explícito `''`; los otros cuatro
    no tienen default. El schema no los marca como requeridos.

- **Comportamiento**:
  Se usa antes de ofrecer/confirmar un horario (pipelines 2 y 4).
  Si la hora está ocupada con el original, el chequeo cruzado pasa los IDs
  de los demás dentistas que hacen el tratamiento en `otros_dentistas_ids`
  (texto como `"10,11,12"`). La descripción exige usar
  `hora_deseada_en_otros` y evitar una llamada por cada dentista.
  En reagendamiento, `excluir_turno_id` evita que el propio turno bloquee.

- **Salidas**:
  - `{ fecha, hora_deseada, hora_deseada_disponible, slots }`;
    disponibilidad es boolean con hora pedida y `null` sin ella.
  - Con hora pedida y otros IDs: `hora_deseada_en_otros`, array de
    `{ dentista_id, disponible }`. Los slots siguen siendo del principal.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool).
  - Output `ai_tool` 0 → `AI Agent`, input 0.
  - Output `ai_tool` 0 → `AI Agent(reintento)`, input 0.

- **Manejo de errores (configuración)**: N/A (default de n8n).

- **Notas / gotchas**:
  - Es la tool más reusada del sistema: la usan también "Asesor dentista",
    "Renegociación de turno" y "Cerebro del agente" — se documenta en
    detalle como workflow propio en el grupo `4-Compartidas` (L4).
  - `excluir_turno_id` es clave en el flujo de reagendamiento: permite
    consultar disponibilidad sin que el propio turno que se está por mover
    cuente como "ocupado".

- **Historial de cambios**:
  - 2026-10-01: nuevo `$fromAI` de `otros_dentistas_ids` y description de
    chequeo cruzado. Documentado el 2026-10-05 contra el nodo publicado
    actual; conexiones `ai_tool` a ambos agentes sin cambios.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).

---

## Sub-workflow invocado

- **Workflow invocado**: `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`).
- **Tools que expone**: N/A — se documenta como workflow del grupo
  `4-Compartidas` (L4).
- **Input que espera**: `{ tratamiento_id, fecha, dentista_id,
  hora_deseada?, excluir_turno_id?, otros_dentistas_ids? }`.
- **Output que devuelve**: `{ fecha, hora_deseada, hora_deseada_disponible,
  slots }`, más `hora_deseada_en_otros` solo con hora e IDs adicionales.
  Detalle en `nodos/4-Compartidas/Consultar disponibilidad/05-calcular-slots-libres.md`.
