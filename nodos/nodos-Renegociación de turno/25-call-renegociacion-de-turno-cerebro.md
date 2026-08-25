# Nodo 25: Call 'Renegociación de turno' (desde "Cerebro del agente")

- **ID en n8n**: `7959b37a-9ea6-4b77-a12a-122694b83451`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Renegociación de turno'
- **Grupo funcional**: Enrutamiento cliente/renegociación (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Dispara "Renegociación de turno" con `es_inicio = false` cuando el paciente que escribe tiene una negociación pendiente — le pasa el mensaje real del paciente en vez del `content` sintético `[SISTEMA]`.

- **Rol en el sistema**:
  Segundo punto de entrada al mismo agente de negociación (ver nodo 08, el otro `Call 'Renegociación de turno'`, en "Detectar turnos afectados") — mientras la renegociación está `pendiente`, todos los mensajes del paciente los atiende este agente, no el `AI Agent` normal.

- **Credenciales**: N/A directamente.

- **Entradas**: combina datos de `Preparar entrada` y `Buscar renegociación activa`.

- **Parámetros técnicos**:
  - Source: Database → workflow "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
  - Workflow Inputs (`mappingMode: defineBelow`):
    - `es_inicio`: `false`
    - `cliente_id`: `={{ $('Preparar entrada').item.json.clienteId.toNumber() }}`
    - `content`: `={{ $('Preparar entrada').item.json.chatInput }}`
    - `conversation_id`: `={{ $('Preparar entrada').item.json.conversationId }}`
    - `account_id`: `={{ $('Preparar entrada').item.json.accountId }}`
    - `telefono`: `={{ $('Preparar entrada').item.json.telefono }}`
    - `nombre`: `=={{ $('Preparar entrada').item.json.nombre }}`
    - `turno_id`: `={{ $('Buscar renegociación activa').item.json.turno_id.toNumber() }}`
    - `dentista_id`: `={{ $('Buscar renegociación activa').item.json.dentista_id.toNumber() }}`
    - `tratamiento_id`: `={{ $('Buscar renegociación activa').item.json.tratamiento_id.toNumber() }}`

- **Expresiones clave**:
  - `.toNumber()` en los campos numéricos → mismo patrón de casteo estricto que exige `executeWorkflow` (ver nodo 01, nodo 08, `37-call-asesor-dentista.md`).

- **Comportamiento**: Ejecuta "Renegociación de turno" con el mensaje real del paciente. **No** se conecta a `Sanitizar formato`/`Execute a SQL query` de "Cerebro del agente" — decisión 5 del plan, "Renegociación de turno" maneja su propio envío con su propia cola de salida (nodos 16-22).

- **Salidas**: `{ success: true }` (no se consume, ver Conexiones).

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿tiene renegociación activa?` (rama true).
  - Nodo(s) siguiente(s): ninguno — a propósito, sin conexión de salida.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **No confundir con el nodo homónimo de "Detectar turnos afectados" (nodo 08)** — mismo nombre visible, mismo sub-workflow invocado, pero nodos distintos en workflows distintos: este arranca desde una respuesta real del paciente (`es_inicio = false`), el otro desde la detección del turno afectado (`es_inicio = true`).
  - Sin conexión de salida es intencional, no un bug — replica la decisión 5 del plan (a diferencia de `Call 'Asesor dentista'`, que si conecta a la cola de salida de "Cerebro del agente" porque ese sub-workflow no tiene la suya propia).

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 5 del plan), `n8n_validate_workflow`: 0 errores.
