# Nodo 01: Schedule Trigger

- **ID en n8n**: `7f2990de-9ab8-42bd-80d8-a385c536fba1`
- **Workflow / archivo**: `Limpieza - Purgar memoria n8n_chat_histories.json`
- **Tipo**: Schedule Trigger (`n8n-nodes-base.scheduleTrigger`, v1.3)
- **Nombre visible**: Schedule Trigger
- **Grupo funcional**: forma parte de la limpieza periódica de memoria del AI Agent
- **Estado**: Productivo

- **Descripción**:
  Dispara el workflow completo de purga cada 10 minutos, sin condición previa.

- **Rol en el sistema**:
  Es el punto de entrada del workflow. Sin él no habría purga automática: la
  memoria de `n8n_chat_histories` seguiría creciendo sin límite en sesiones
  activas y podría volver a producir el error 400 de OpenAI (`messages with
  role 'tool' must be a response to a preceeding message with 'tool_calls'`)
  que originó este workflow.

- **Credenciales**:
  N/A

- **Entradas**:
  N/A (nodo de inicio, disparado por tiempo)

- **Parámetros técnicos**:
  - Trigger Interval: Minutes
  - Minutes Between Triggers: 10

- **Expresiones clave**:
  N/A

- **Comportamiento**:
  Corre cada 10 minutos sin evaluar ninguna condición — la decisión de qué
  sesiones purgar queda enteramente en el siguiente nodo (`Sesiones a
  purgar`). El intervalo de 10 minutos se eligió porque, a diferencia de
  `Limpieza - Resumir y purgar mensajes_historial` (que corre una vez al día
  sobre conversaciones inactivas), acá hay que proteger sesiones que pueden
  seguir activas en cualquier momento: cuanto más seguido corre, menos
  tiempo pasa una sesión por encima del umbral de riesgo (25 mensajes) antes
  de purgarse.

- **Salidas**:
  - Dispara la ejecución completa del workflow, sin datos relevantes en el
    item de salida.
  - Va a `Sesiones a purgar`.

- **Conexiones**:
  - Nodo(s) anterior(es): None
  - Nodo(s) siguiente(s): `Sesiones a purgar`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  El intervalo de 10 minutos es un punto de partida razonable para el
  volumen de conversaciones actual; fácil de bajar más adelante si hiciera
  falta (mismo criterio de "ventanas editables en un solo lugar" que se usó
  para los recordatorios de Calendario).

- **Historial de cambios**:
  - 2026-08-07: Creación del nodo, activo desde entonces.
