# Nodo 10: Call 'Reagendar turno (dentista)'

- **ID en n8n**: `c578ba1b-6e1f-4b14-b45b-b7a324e8bbf3`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Reagendar turno (dentista)'
- **Grupo funcional**: Tool del `AI Agent` — pipeline 5 (reagendar el turno de un paciente)
- **Estado**: Productivo, probado el 2026-08-10 (paso 6.8).

- **Descripción**:
  Le permite al `AI Agent` cambiar la fecha/hora del turno de un paciente en
  nombre del dentista, autorizado por `dentista_id`.

- **Rol en el sistema**:
  Es la acción "reagendar" del lado dentista — mismo motivo de separación
  que `Call 'Cancelar turno (dentista)'` (decisión 4).

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: ítem actual (`dentista_id`) + `turno_id`, `nueva_fecha`, `nueva_hora_inicio` decididos por el modelo.

- **Parámetros técnicos**:
  - `description`: "Reagenda (cambia fecha/hora de) el turno de un paciente
    y actualiza el evento del calendario. Usar solo después de llamar a
    Consultar agenda propia y de que el dentista confirme cuál turno
    reagendar y a qué fecha/hora nueva. Si la nueva fecha/hora no fue
    chequeada antes, primero llamar a Consultar disponibilidad con el mismo
    dentista_id. Parámetros: turno_id (de Consultar agenda propia, nunca
    inventado), nueva_fecha (YYYY-MM-DD), nueva_hora_inicio (HH:MM)."
  - `workflowId`: `lY33QUWMDnhzyZMX` ("Reagendar turno (dentista)").
  - `workflowInputs` (mapeo literal):
    - `dentista_id`: `={{ $json.dentista_id }}` (fijo)
    - `turno_id`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('turno_id', \`\`, 'number') }}`
    - `nueva_fecha`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_fecha', \`\`, 'string') }}`
    - `nueva_hora_inicio`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('nueva_hora_inicio', \`\`, 'string') }}`

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → fijo.
  - Los 3 `$fromAI(...)` de arriba → el modelo completa `turno_id`,
    `nueva_fecha` y `nueva_hora_inicio`.

- **Comportamiento**: Se dispara en el pipeline 5, después de identificar el
  turno sin ambigüedad, validar disponibilidad (vía `Call 'Consultar
  disponibilidad'`) y obtener confirmación del dentista.

- **Salidas**: resultado del sub-workflow (turno actualizado + evento movido
  en Google Calendar, o `mensaje: "Ese turno ya no está disponible para
  reagendar."` / `mensaje: "Ese horario ya no está disponible"` según en qué
  rama falle).

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Depende de `Call 'Consultar disponibilidad'` (nota 11) para no reagendar
    a un horario ya ocupado — el gap que tenía esa tool (`hora_deseada` sin
    mapear) ya está cerrado, ver `11-call-consultar-disponibilidad-asesor-dentista.md`.

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado (paso 6.6), apuntando al sub-workflow clonado.
  - 2026-09-24 (L5): nota revisada, renumerada de 08 a 10. Verificado contra
    n8n (updatedAt 2026-09-23T15:05:14.818Z): sin cambios de contenido; el
    gap de `Call 'Consultar disponibilidad'` del que depende este pipeline
    ya está cerrado, ver `11-call-consultar-disponibilidad-asesor-dentista.md`.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-09-28: corrección post-auditoría (L11b): "Sub-workflow invocado" decía 11 nodos y salida de `Actualizar evento` (ya no existe); ahora 22 nodos y salida real (`Responder éxito` / `Responder error de sincronización` / `Responder turno ya pasado`). La línea de revisión contra n8n pasó de esa sección a este historial.

## Sub-workflow invocado

- **Workflow invocado**: `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`), clon de `Reagendar turno` (`ffX2QZ5G98mx0J4U`).
- **Tools que expone**: N/A — sub-workflow por nodo de 22 nodos (ver `nodos/3-Dentista/Reagendar turno (dentista)/` e `index/3-Dentista/Reagendar turno (dentista).md`), no un agente con tools propias.
- **Input que espera**: `{ dentista_id: number, turno_id: number, nueva_fecha: string, nueva_hora_inicio: string }`.
- **Output que devuelve**: según la rama, `{ disponible: true, mensaje }` de `Responder éxito` (turno reagendado), `{ disponible: false, mensaje }` de `Responder error de sincronización` (se revirtió el turno) o `{ mensaje }` de `Responder turno ya pasado`. Si el turno no existe, `Traer turno` no emite ítem y el sub-workflow no devuelve nada (ver `today's plan/hallazgos-documentacion.md`, tema 1).
