# Nodo 08: Call 'Bloquear horario'

- **ID en n8n**: `dfadfd46-36bb-44ba-aaa1-8b405f3ffe3b`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Call n8n Sub-Workflow Tool (`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2)
- **Nombre visible**: Call 'Bloquear horario'
- **Grupo funcional**: Tool del `AI Agent` — pipeline 3 (bloquear un horario / no atender un día)
- **Estado**: Productivo, probado en producción el 2026-08-11 (paso 10).

- **Descripción**:
  Le permite al `AI Agent` bloquear un rango de fecha(s)/hora(s) en la
  agenda del dentista que escribe, invocando el sub-workflow nuevo
  "Bloquear horario".

- **Rol en el sistema**:
  Es la única forma de que un horario deje de ofrecerse a los pacientes sin
  necesitar un turno real — resuelve el caso "vacaciones/imprevisto" sin
  inventar un cliente ficticio en `turnos` (decisión 5 de `asesor-dentista.md`).

- **Credenciales**: N/A directamente (las tiene el sub-workflow).

- **Entradas**: ítem actual del `AI Agent` (`dentista_id`) + los 5 parámetros
  que decide el modelo.

- **Parámetros técnicos**:
  - `workflowId`: `pysarHA4RAN2DVit` ("Bloquear horario").
  - `workflowInputs` → `dentista_id`: `={{ $json.dentista_id }}` (fijo);
    los otros 5, en modo IA, literales:
    - `fecha_inicio`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('fecha_inicio', \`\`, 'string') }}`
    - `fecha_fin`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('fecha_fin', \`\`, 'string') }}`
    - `hora_inicio`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('hora_inicio', \`\`, 'string') }}`
    - `hora_fin`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('hora_fin', \`\`, 'string') }}`
    - `motivo`: `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('motivo', \`\`, 'string') }}`
  - `description` (texto real cargado en n8n al 2026-08-11, versión
    corregida tras el bug del mismo día):
    ```
    Bloquea un rango de fecha(s)/hora(s) en la agenda del dentista que está
    escribiendo (vacaciones, viaje, imprevisto). fecha_inicio y fecha_fin van
    iguales si es un solo día.

    hora_inicio y hora_fin son dos campos INDEPENDIENTES, cada uno atado a un
    solo extremo del rango:
    - hora_inicio es la hora en la que empieza el bloqueo el día fecha_inicio.
      Si ese día no tiene horario particular (por ejemplo, ya arranca bloqueado
      desde temprano o es un rango de un solo día sin restricción de inicio),
      dejala vacía y ese día queda bloqueado desde las 00:00.
    - hora_fin es la hora en la que termina el bloqueo el día fecha_fin. Si ese
      día no tiene horario particular, dejala vacía y ese día queda bloqueado
      hasta las 23:59.
    - Es perfectamente normal completar solo uno de los dos y dejar el otro
      vacío — por ejemplo, si el dentista dijo "bloqueame del lunes al jueves,
      pero el jueves hasta las 11", hora_inicio queda vacía (el lunes arranca
      bloqueado desde las 00:00) y hora_fin = "11:00" (el jueves se libera a
      esa hora). No dejes hora_fin vacía en ese caso: si la dejás vacía, el
      jueves queda bloqueado el día completo, que es exactamente lo que el
      dentista pidió evitar.
    - Los días intermedios entre fecha_inicio y fecha_fin siempre quedan
      bloqueados completos, no dependen de estos campos.

    No pedir dentista_id, se completa solo. Confirmar todos los datos con el
    dentista antes de llamar a esta herramienta.
    ```

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → fijo, no lo decide el modelo.
  - Los 5 `$fromAI(...)` de arriba → el modelo completa estos 5 campos en
    base a la conversación.

- **Comportamiento**: Se dispara en el pipeline 3, después de que el dentista
  confirma los datos del bloqueo. Ejecuta "Bloquear horario" con los 6
  parámetros y devuelve el resultado.

- **Salidas**: filas insertadas en `bloqueos_agenda` (una por día del
  rango), con `id, dentista_id, fecha, hora_inicio, hora_fin, motivo`.

- **Conexiones**:
  - Nodo(s) anterior(es): N/A (tool, `ai_tool`).
  - Nodo(s) siguiente(s): `AI Agent` (vía `ai_tool`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug real encontrado y corregido el 2026-08-11 (paso 10, prueba real
    dentista+paciente)**: la `description` original no aclaraba
    explícitamente qué campo (`hora_inicio`/`hora_fin`) ata a qué extremo
    del rango cuando solo uno de los dos días tenía hora puntual. El agente
    entendía bien el pedido en lenguaje natural ("bloqueame hasta las 11 el
    jueves") pero pasaba ambos campos vacíos a la tool, y el día quedaba
    bloqueado completo en vez de hasta la hora pedida. Confirmado el bug
    contra Supabase (`bloqueos_agenda`, fila del jueves con
    `hora_fin=23:59:59` en vez de `11:00:00`) y descartado que fuera un bug
    de la query SQL de "Insertar bloqueo" (lógica de `CASE WHEN` correcta,
    confirmado leyendo el nodo). Fix: `description` reescrita con ejemplo
    resuelto (texto de arriba). Confirmado correcto después del fix: fila
    id 15 en `bloqueos_agenda` con `hora_inicio=00:00:00`,
    `hora_fin=11:00:00` para el jueves.

- **Historial de cambios**:
  - 2026-08-09/10: nodo creado (paso 6.4), `description` original (sin el
    ejemplo resuelto de los extremos).
  - 2026-08-11: `description` reescrita tras el bug 1 del paso 10.
  - 2026-09-2x (`today's plan/plan maestro de mejora/cobertura-parcial-bloqueo.md`):
    el sub-workflow invocado (`Bloquear horario`) cambió de comportamiento
    (cobertura parcial de rangos, resultado `ya_bloqueado`/`bloqueo_nuevo`/
    `bloqueo_parcial`) — la `description` de esta tool no cambió, pero el
    `systemMessage` del `AI Agent` sí (pipeline 3, pasos 6-7, ver
    `04-ai-agent-asesor-dentista.md`).
  - 2026-09-24 (L5): nota revisada, renumerada de 06 a 08. Verificado contra
    n8n (updatedAt 2026-09-23T15:05:14.818Z): `description` y `workflowId`
    sin cambios respecto a lo ya documentado.
  - 2026-09-24 (L5b, corrección post-auditoría): completados los 5
    `$fromAI(...)` literales (antes abreviados), verificado contra n8n modo
    `filtered`.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
  - 2026-09-28: corrección post-auditoría (L11b): la línea de revisión contra n8n estaba al final de "Sub-workflow invocado"; movida acá.

## Sub-workflow invocado

- **Workflow invocado**: `Bloquear horario` (`pysarHA4RAN2DVit`).
- **Tools que expone**: N/A — sub-workflow lineal de 5 nodos (insert +
  reflejo en Google Calendar), no un agente con tools propias.
- **Input que espera**: `{ dentista_id: number, fecha_inicio: string, fecha_fin: string, hora_inicio?: string, hora_fin?: string, motivo?: string }`.
- **Output que devuelve**: resultado de `Guardar google_event_id en bloqueo`
  (`{ success: true }` por fila) — no es la respuesta final al dentista, el
  `AI Agent` arma esa respuesta en base a la confirmación previa.
