# Nodo 06: Call 'Consultar disponibilidad'

- **ID en n8n**: `c0778c9f-86b5-406b-8a6c-d9b2eb14e730`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Tool Workflow (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Consultar disponibilidad'
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3)
- **Estado**: Productivo, probado en producción.

- **Descripción**:
  Tool del `AI Agent` que consulta horarios libres reales del dentista, reusando el mismo sub-workflow compartido que ya usan "Cerebro del agente" y "Asesor Dentista".

- **Rol en el sistema**:
  Garantiza que este agente nunca ofrezca un horario inventado — misma regla de negocio de todo el sistema ("never inventing availability", ver `CONTEXT.md`), acá aplicada a la negociación de un reagendo forzado.

- **Sub-workflow invocado**:
  - **Workflow invocado**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`), workflow compartido, sin clonar.
  - **Tools que expone**: N/A (es la tool en sí, no un agente con sub-tools).
  - **Input que espera**: `dentista_id`, `tratamiento_id`, `fecha` (YYYY-MM-DD), `hora_deseada` opcional (HH:MM).
  - **Output que devuelve**: `slots` (horarios libres del día) y, si se mandó `hora_deseada`, `hora_deseada_disponible` (boolean, calculado en código, no a inferir por el modelo).

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Parámetros técnicos**:
  - Workflow Inputs (`mappingMode: defineBelow`):
    - `dentista_id`: `={{ $('When Executed by Another Workflow').item.json.dentista_id }}` — **fijo**, no en modo IA.
    - `tratamiento_id`: `={{ $('When Executed by Another Workflow').item.json.tratamiento_id }}` — **fijo**, no en modo IA.
    - `fecha`: `` $fromAI('fecha', ``, 'string') `` — lo decide el modelo.
    - `hora_deseada`: `` $fromAI('hora_deseada', ``, 'string') `` — lo decide el modelo.
  - Description (la lee el modelo): explica que hay que llamarla siempre antes de ofrecer horario, y que `hora_deseada_disponible` decide si una hora puntual está libre, nunca inferirlo mirando `slots`.

- **Expresiones clave**:
  - `dentista_id`/`tratamiento_id` fijos desde el trigger → el agente **no** decide ni puede inventar con quién es el turno o qué tratamiento es, ya viene resuelto de "Cerebro del agente"/"Detectar turnos afectados".

- **Comportamiento**: El modelo la llama con la fecha (y hora puntual si el paciente la pidió) antes de ofrecer cualquier horario.

- **Salidas**: `{ slots: [...], hora_deseada_disponible?: boolean }` → al `AI Agent`.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, conexión `ai_tool` hacia `AI Agent`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug real corregido en el paso 7 del plan (2026-08-11)**: `dentista_id`/`tratamiento_id` estaban originalmente en modo IA (`fromAI`), sin que el trigger del workflow los recibiera todavía — el agente no tenía forma de saberlos sin arriesgarse a inventarlos. Se agregaron como inputs fijos del trigger (nota 01) y se fijaron acá, dejando solo `fecha`/`hora_deseada` en modo IA (esos sí los decide el modelo).

- **Historial de cambios**:
  - 2026-08-11: tool conectada (paso 4 del plan), con `dentista_id`/`tratamiento_id` en modo IA (bug).
  - 2026-08-11: `dentista_id`/`tratamiento_id` pasados a fijo (paso 7, fix).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 14 a 06, `$fromAI(...)` completados literales (antes abreviados con `...`).
