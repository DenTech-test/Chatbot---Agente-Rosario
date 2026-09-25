# Nodo 07: Call 'Reagendar turno'

- **ID en n8n**: `5f8ca314-7ba2-4ddc-8b7d-40949c628dcb`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Tool Workflow (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Reagendar turno'
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11 (turno `38` movido a `2026-08-26 09:00`, ejecución `3420`).

- **Descripción**:
  Tool del `AI Agent` que confirma el nuevo horario negociado, reusando el workflow "Reagendar turno" que ya usan los pacientes para reagendar por su cuenta.

- **Rol en el sistema**:
  Cierra la negociación escribiendo el cambio real en Supabase y Google Calendar. Al reusar exactamente el mismo sub-workflow que el reagendo normal, hereda gratis la revalidación de último momento (`Revalidar slot libre`) y, desde el paso 6 del plan, también dispara `Cerrar renegociación si corresponde` (nota 13 de "Reagendar turno") sin que este agente tenga que acordarse de nada más.

- **Sub-workflow invocado**:
  - **Workflow invocado**: "Reagendar turno" (`ffX2QZ5G98mx0J4U`), patient-facing, sin clonar.
  - **Tools que expone**: N/A.
  - **Input que espera**: `turno_id`, `cliente_id`, `nueva_fecha` (YYYY-MM-DD), `nueva_hora_inicio` (HH:MM).
  - **Output que devuelve**: turno actualizado (o aviso de que el horario ya no está disponible).

- **Credenciales**: N/A directamente.

- **Parámetros técnicos**:
  - `description` de la tool (literal):
    ```
    Reagenda (cambia fecha/hora de) un turno existente y actualiza el evento del calendario. Usar solo después de llamar a Consultar mis turnos y de que el paciente confirme cuál turno reagendar y a qué fecha/hora nueva. Si la nueva fecha/hora no fue chequeada antes, primero llamar a Consultar disponibilidad con el mismo dentista_id. Parámetros: turno_id (de Consultar mis turnos, nunca inventado), nueva_fecha (YYYY-MM-DD), nueva_hora_inicio (HH:MM).
    ```
  - Workflow Inputs (`mappingMode: defineBelow`):
    - `turno_id`: `={{ $('When Executed by Another Workflow').item.json.turno_id }}` — **fijo**, no en modo IA.
    - `cliente_id`: `={{ $('When Executed by Another Workflow').item.json.cliente_id }}` — **fijo**.
    - `nueva_fecha` y `nueva_hora_inicio` (los dos `$fromAI`, literales):
      ```
      nueva_fecha: ={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_fecha', ``, 'string') }}
      nueva_hora_inicio: ={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_hora_inicio', ``, 'string') }}
      ```

- **Expresiones clave**:
  - `turno_id` fijo desde el trigger → a diferencia de cómo lo usa el `AI Agent` normal de pacientes (que primero llama "Consultar mis turnos" para que el modelo identifique cuál turno), acá ya se sabe de entrada cuál turno se está renegociando, no hace falta que el modelo lo adivine ni pregunte.

- **Comportamiento**: El modelo la llama recién con la confirmación explícita del paciente sobre la fecha/hora nueva.

- **Salidas**: turno actualizado, o error de disponibilidad → al `AI Agent`.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, conexión `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **`description` heredado del Cerebro**: el texto le dice al modelo que la
    use "solo después de llamar a Consultar mis turnos" y que saque el
    `turno_id` de ahí, pero este agente (Renegociación) no tiene esa tool — el
    `turno_id` ya viene fijo desde el trigger. El modelo se puede trabar
    tratando de cumplir una instrucción que no puede ejecutar en vez de
    confirmar el reagendado. Pendiente: un `description` propio para este
    agente (`today's plan/hallazgos-auditoria-final.md`, tema 11).

- **Historial de cambios**:
  - 2026-08-11: tool conectada (paso 4 del plan). Confirmada en producción moviendo un turno real (ejecución `3420`).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 15 a 07, `$fromAI(...)` completados literales, referencia a `Cerrar renegociación si corresponde` corregida (nota 13 de "Reagendar turno").
  - 2026-09-25 (L9b): agregado el `description` literal de la tool y el
    gotcha de que manda a usar "Consultar mis turnos" (tool que este agente
    no tiene); los dos `$fromAI(...)` pasados a bloque de código con la
    expresión completa.
