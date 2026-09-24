# Nodo 01: Llamada de recepción

- **ID en n8n**: `88a04b5f-cf29-49f7-9986-e3036beb8eff`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: Llamada de recepción
- **Grupo funcional**: Entrada del workflow
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada único de "Cerebro del agente". Recibe el mensaje ya
  normalizado y agrupado que arma "Recepción anterior" (`Call 'Cerebro del
  agente'` / `Call 'Cerebro del agente'1`) y lo dispara como sub-workflow.

- **Rol en el sistema**:
  Es el trigger que separa "Recepción anterior" (webhook, buffer, handoff
  bot-humano, normalización texto/audio) de "Cerebro del agente" (identidad
  del cliente, enrutamiento paciente/dentista, generación de la respuesta).
  Sin este trigger, no habría forma de invocar este workflow como
  sub-workflow desde otro.

- **Credenciales**: N/A.

- **Entradas**:
  - `content` (string): texto del mensaje ya unido.
  - `conversation_id` (number): id de la conversación en Chatwoot.
  - `telefono` (string): número del paciente/dentista.
  - `nombre` (string): nombre tal como lo tiene Chatwoot.
  - `account_id` (number): cuenta de Chatwoot.
  - `es_primer_mensaje` (boolean): si es el primer contacto de la conversación.
  - Viene de: `Call 'Cerebro del agente'` o `Call 'Cerebro del agente'1` en
    "Recepción anterior".

- **Parámetros técnicos**:
  - `inputSource: passthrough` con schema explícito para los 6 campos de
    arriba.
  - `pinData` de ejemplo (datos personales redactados — teléfono y nombre
    reales, regla de la operación de documentación):
    ```json
    {
      "content": "hola",
      "conversation_id": 7,
      "telefono": "<tel-redactado>",
      "nombre": "Dueño",
      "account_id": 1,
      "es_primer_mensaje": false
    }
    ```

- **Expresiones clave**: N/A (nodo de entrada, no evalúa expresiones).

- **Comportamiento**: Recibe el ítem tal cual se lo pasa el llamador, sin
  transformarlo.

- **Salidas**: el mismo ítem de entrada. Va a: `Buscar cliente por telefono`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None` (nodo de inicio).
  - Nodo(s) siguiente(s): `Buscar cliente por telefono`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El `pinData` real en n8n tiene el teléfono y el nombre del `Dueño`
    (usado para probar el flujo) — redactado en esta nota, ver marcador de
    arriba. El resto del `pinData` (`content`, `conversation_id: 7`,
    `account_id: 1`, `es_primer_mensaje: false`) no es dato personal.
  - Casi todos los nodos siguientes referencian `$('Llamada de
    recepción').item.json...` en vez de `$json` a secas, para no depender
    de qué campos propaguen los nodos intermedios.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
