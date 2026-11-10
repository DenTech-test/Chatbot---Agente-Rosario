# Nodo 01: When Executed by Another Workflow (trigger de "Asesor dentista")

- **ID en n8n**: `183c7c94-2706-4e74-858b-b1bd7ff40ba8`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`, instancia real de n8n).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: When Executed by Another Workflow
- **Grupo funcional**: Punto de entrada del agente dentista (invocado directo por `Call 'Asesor dentista'` en "Cerebro del agente", no por una tool de otro agente)
- **Estado**: Productivo

- **Descripción**:
  Recibe los datos ya resueltos por "Cerebro del agente" (identidad del
  dentista, mensaje, contexto de la conversación) y los expone como `$json`
  al resto del workflow.

- **Rol en el sistema**:
  Es la frontera entre "Cerebro del agente" (que ya resolvió quién escribe y
  decidió que es un dentista) y el agente especializado. Sin este trigger no
  habría forma de invocar "Asesor dentista" como sub-workflow — es el mismo
  patrón que ya usan todos los demás sub-workflows del proyecto (Agendar
  turno, Cancelar turno, etc.).

- **Credenciales**: N/A.

- **Entradas**:
  - `{ dentista_id: number, nombre: string, chatInput: string, conversationId: string, contextoTemporal: string, rol: string, idioma: string }`.
  - Viene de: `Call 'Asesor dentista'` (nodo `n8n-nodes-base.executeWorkflow`) dentro de "Cerebro del agente".

- **Parámetros técnicos**:
  - Workflow Inputs → Values, 7 campos: `dentista_id` (Number), `nombre`
    (String), `chatInput` (String), `conversationId` (String),
    `contextoTemporal` (String), `rol` (String), `idioma` (sin `type` explícito, String por defecto).

- **Expresiones clave**: N/A (nodo de entrada, no evalúa expresiones).

- **Comportamiento**: Pasa los 7 campos recibidos tal cual al siguiente nodo,
  sin transformarlos.

- **Salidas**:
  - Mismo objeto de 7 campos que recibió.
  - Va a: `Traer agenda del dentista`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (nodo de inicio del workflow).
  - Nodo(s) siguiente(s): `Traer agenda del dentista`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El campo `dentista_id` se nombró en snake_case (no `dentistaId` como
    decía el diseño original del plan) para ser consistente con el resto del
    proyecto, donde `dentista_id` es el nombre estándar en SQL.
  - `rol` está reservado para la Fase 2 (rol admin), descartada el
    2026-08-10 en favor de compartir los 4 calendarios de Google entre
    dentistas — el campo se sigue pasando (no rompe nada dejarlo) pero
    ningún nodo de este workflow lo lee todavía.

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): Declara el séptimo input `idioma`, sin tipo explícito como `nombre`. Publicado `bdb52fa4-763f-44f4-8369-1ea7d5b4ee86` = borrador; `updatedAt: 2026-11-10T11:24:11.450Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-08-10: nodo creado como parte del workflow nuevo "Asesor dentista".
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-23T15:05:14.818Z);
    conexión de salida corregida — ya no va directo a `AI Agent`, sino a
    `Traer agenda del dentista` (nodo nuevo agregado por
    `today's plan/agenda-dentista-y-preview-afectados.md`, paso 4). Resto del
    nodo (6 campos de entrada) sin cambios.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-28T20:27:48.537Z); sin cambios.
