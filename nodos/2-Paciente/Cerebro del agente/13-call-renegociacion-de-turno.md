# Nodo 13: Call 'Renegociación de turno' (desde "Cerebro del agente")

- **ID en n8n**: `7959b37a-9ea6-4b77-a12a-122694b83451`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Execute Workflow (`n8n-nodes-base.executeWorkflow`, v1.3)
- **Nombre visible**: Call 'Renegociación de turno'
- **Grupo funcional**: Enrutamiento cliente/renegociación (Fase 3)
- **Estado**: Productivo. Probado en producción el 2026-08-11; re-probado end-to-end el 2026-09-10 (retest de `ruteo-renegociacion-multiturno.md`).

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
    - `idioma`: `={{ $('Preparar entrada').item.json.idioma }}` (schema string, `required: false`).

- **Expresiones clave**:
  - `.toNumber()` en los campos numéricos → mismo patrón de casteo estricto que exige `executeWorkflow` (ver nodo 09, `09-call-asesor-dentista.md`).

- **Comportamiento**: Ejecuta "Renegociación de turno" con el mensaje real del paciente. **No** se conecta a `Sanitizar formato`/`Execute a SQL query` de "Cerebro del agente" — decisión 5 del plan, "Renegociación de turno" maneja su propio envío con su propia cola de salida (nodos 16-22).

- **Salidas**: `{ success: true }` (no se consume, ver Conexiones).

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿tiene renegociación activa?` (rama true), **directo**. Entre el 2026-09-08 y el 2026-09-10 hubo un nodo `Marcar renegociación como notificada` en el medio (ver nodo 27); se borró al revertir la guardia de un solo pase.
  - Nodo(s) siguiente(s): ninguno — a propósito, sin conexión de salida.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **No confundir con el nodo homónimo de "Detectar turnos afectados" (nodo 08)** — mismo nombre visible, mismo sub-workflow invocado, pero nodos distintos en workflows distintos: este arranca desde una respuesta real del paciente (`es_inicio = false`), el otro desde la detección del turno afectado (`es_inicio = true`).
  - Sin conexión de salida es intencional, no un bug — replica la decisión 5 del plan (a diferencia de `Call 'Asesor dentista'`, que si conecta a la cola de salida de "Cerebro del agente" porque ese sub-workflow no tiene la suya propia).
  - **Bug cosmético en el mapeo de `nombre`**: el valor está puesto como `=={{ $('Preparar entrada').item.json.nombre }}` (doble `=`), así que el sub-workflow recibe `nombre` con un `=` pegado adelante (ej. `=<nombre del paciente>`). Observado en el retest del 2026-09-10 (ejec. 7791/7824 de `qaIjHARdOqVI2nIt`). No rompe nada — el agente igual saluda bien porque el modelo ignora el `=` — pero conviene sacarle un `=` cuando se toque el nodo. Debería ser `={{ $('Preparar entrada').item.json.nombre }}`. Confirmado que sigue así en n8n al 2026-09-24 (sin cambios desde el retest).

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): Suma input `idioma` y su schema string sin cambiar el destino ni el resto del mapeo. Publicado `5bedaa38-8674-45d1-9bf5-7c258da01516` = borrador; `updatedAt: 2026-11-10T11:24:34.753Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-08-11: nodo creado (paso 5 del plan), `n8n_validate_workflow`: 0 errores.
  - 2026-09-08 (`fix-enrutamiento-renegociacion.md`): quedó aguas abajo de `Marcar renegociación como notificada` (nodo 27), no directo del `If`.
  - 2026-09-10 (`ruteo-renegociacion-multiturno.md`): volvió a colgar **directo** de la rama `true` del `If` al borrarse `Marcar renegociación como notificada`. Re-probado end-to-end: los mensajes 2, 3, 4… del paciente durante una renegociación `pendiente` ahora sí entran por acá (antes caían en el `AI Agent` normal).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-10T02:21:58.090Z);
    sin cambios de contenido (el bug cosmético del `nombre` sigue presente),
    renumerada de 25 a 13 según el orden real del flujo.
