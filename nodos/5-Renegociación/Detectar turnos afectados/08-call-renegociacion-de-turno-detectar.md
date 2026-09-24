# Nodo 08: Call 'Renegociación de turno' (desde "Detectar turnos afectados")

- **ID en n8n**: `c930cee5-e127-4776-a26f-a8e86dee80c9`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Renegociación de turno'
- **Grupo funcional**: Mensaje saliente iniciado por el bot (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Dispara "Renegociación de turno" con `es_inicio = true` y un `content` sintético con prefijo `[SISTEMA]`, para que el bot le escriba primero al paciente sin que este haya mandado nada — mismo agente que después atiende sus respuestas (nodo 25, desde "Cerebro del agente").

- **Rol en el sistema**:
  Es el "arranque" de la negociación: convierte la detección de un turno afectado en un mensaje real de WhatsApp. Existe un segundo nodo con el mismo nombre en "Cerebro del agente" (nodo 25) que invoca el mismo sub-workflow para las respuestas del paciente — no confundirlos, son nodos distintos en workflows distintos.

- **Credenciales**: N/A directamente (las tiene el sub-workflow invocado).

- **Entradas**: combina datos de `Turnos afectados`, `When Executed by Another Workflow` y `Buscar conversación vigente`.

- **Parámetros técnicos**:
  - Source: Database → workflow "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
  - Workflow Inputs (`mappingMode: defineBelow`):
    - `es_inicio`: `true`
    - `content`: `="[SISTEMA] Se bloqueó tu turno del " + fecha + " a las " + hora_inicio + " por: " + motivo + ". Iniciá la conversación con el paciente ofreciendo reprogramar."` (concatenación de `fecha`/`motivo` del trigger y `hora_inicio` de `Turnos afectados`)
    - `conversation_id`: `={{ $('Buscar conversación vigente').item.json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id }}`
    - `account_id`: `={{ $('When Executed by Another Workflow').item.json.account_id }}`
    - `telefono` / `nombre`: de `Turnos afectados` (`telefono`, `nombre_paciente`)
    - `cliente_id`: `={{ $('Turnos afectados').item.json.cliente_id.toNumber() }}`
    - `turno_id`: `={{ $('Turnos afectados').item.json.turno_id.toNumber() }}`
    - `dentista_id`: `={{ $('When Executed by Another Workflow').item.json.dentista_id }}`
    - `tratamiento_id`: `={{ $('Turnos afectados').item.json.tratamiento_id.toNumber() }}`

- **Expresiones clave**:
  - `.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id` → toma la conversación con actividad más reciente del array de `Buscar conversación vigente`.
  - `.toNumber()` en `cliente_id`/`turno_id`/`tratamiento_id` — mismo patrón de casteo estricto que `executeWorkflow` exige (ver nodo 01 y `37-call-asesor-dentista.md` en `nodos-Asesor dentista`).

- **Comportamiento**: Ejecuta "Renegociación de turno" con `es_inicio = true`, que hace que el `AI Agent` de ese workflow interprete el `content` como una instrucción de sistema en vez de un mensaje real del paciente (ver nodo 09 y 13).

- **Salidas**: `{ success: true }` (no se consume).

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar conversación vigente`.
  - Nodo(s) siguiente(s): `Loop Over Items` (vuelta, para procesar el siguiente turno afectado del lote si hay más de uno).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug real encontrado y corregido en el paso 7 del plan (2026-08-11)**: los inputs `dentista_id`/`tratamiento_id` no existían en la versión original de este nodo — "Renegociación de turno" no tenía forma de saber esos datos para poder llamar a "Consultar disponibilidad" sin arriesgarse a inventarlos. Corregido en cadena: este nodo suma los 2 inputs (arriba), el trigger de "Renegociación de turno" (nodo 09) los suma también, y `Call 'Consultar disponibilidad'` de ese workflow (nodo 14) los pasa fijos en vez de en modo IA.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 3 del plan).
  - 2026-08-11: agregados los inputs `dentista_id`/`tratamiento_id` (paso 7, fix del bug de arriba).
