# Nodo 01: Schedule Trigger

- **ID en n8n**: `7f2990de-9ab8-42bd-80d8-a385c536fba1`
- **Workflow / archivo**: "Limpieza - Purgar memoria n8n_chat_histories" (`JEBhk4uylKdWfKNZ`)
- **Tipo**: Schedule Trigger (`n8n-nodes-base.scheduleTrigger`, v1.3)
- **Nombre visible**: Schedule Trigger
- **Grupo funcional**: forma parte de la limpieza periódica de memoria del AI Agent
- **Estado**: Productivo

- **Descripción**:
  Dispara el workflow completo de purga cada 1 hora, sin condición previa.

- **Rol en el sistema**:
  Es el punto de entrada del workflow. Sin él no habría purga automática: la
  memoria de `n8n_chat_histories` seguiría creciendo sin límite en sesiones
  activas y podría volver a producir el error 400 de OpenAI (`messages with
  role 'tool' must be a response to a preceeding message with 'tool_calls'`)
  que originó este workflow.

- **Credenciales**: N/A.

- **Entradas**: N/A (nodo de inicio, disparado por tiempo).

- **Parámetros técnicos**:
  - Trigger Rules → Trigger Interval: `Hours` (`rule.interval[0].field:
    "hours"`).
  - Hours Between Triggers: `1` (valor por defecto de n8n, no hay
    `hoursInterval` seteado explícito; corre cada 1 hora).

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Corre cada hora sin evaluar ninguna condición — la decisión de qué
  sesiones purgar queda enteramente en el siguiente nodo (`Sesiones a
  purgar`).

- **Salidas**:
  - Dispara la ejecución completa del workflow, sin datos relevantes en el
    item de salida.
  - Va a `Sesiones a purgar`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (nodo de inicio).
  - Nodo(s) siguiente(s): `Sesiones a purgar`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  No resuelve el caso límite de una sesión que supera el umbral *entre* dos
  corridas del Schedule Trigger — el enfoque periódico reduce mucho el
  riesgo pero no lo elimina al 100%.

- **Historial de cambios**:
  - 2026-08-07: Creación del nodo, activo desde entonces, cada 10 minutos.
  - Fecha no registrada (entre 2026-08-07 y 2026-08-29, `updatedAt` del
    workflow 2026-08-29T15:13:21.797Z): el intervalo se cambió a cada 1
    hora — cambio sin registro en ningún plan del repo.
  - 2026-09-24: primera documentación (L8). Confirmado contra n8n que el
    intervalo real hoy es `Hours` (cada 1 hora), no `Minutes` (cada 10
    minutos) como decía la nota archivada de 2026-08-07 — ver
    "Discrepancias" del node-list.
