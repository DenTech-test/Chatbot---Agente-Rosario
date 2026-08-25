# Nodo 01: Llamada de recepción

- **ID en n8n**: `f951c037-bd00-446d-94bf-c96a36607dfb`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Execute Workflow Trigger (`n8n-nodes-base.executeWorkflowTrigger`, v1.2)
- **Nombre visible**: Llamada de recepción
- **Grupo funcional**: Entrada del flujo — punto de disparo desde "Recepción de mensajes"
- **Estado**: Productivo

- **Descripción**:
  Punto de entrada del sub-workflow. Recibe los datos que le manda "Recepción de mensajes" (nodos `Call 'Cerebro del agente'` / `Call 'Cerebro del agente'1`) al invocarlo.

- **Rol en el sistema**:
  Es la única puerta de entrada del Cerebro — sin este nodo, el sub-workflow no podría recibir el mensaje del cliente ni los metadatos de la conversación.

- **Credenciales**: N/A.

- **Entradas**:
  - Definidas explícitamente como inputs tipados del workflow:
    ```
    content        (string, implícito)
    conversation_id (number)
    telefono        (string, implícito)
    nombre          (string, implícito)
    account_id      (number)
    es_primer_mensaje (boolean)
    ```
  - De qué nodo(s) viene: `None` (nodo de inicio). En la práctica, viene del `Execute Workflow` del flujo "Recepción de mensajes" que lo invoca.

- **Parámetros técnicos**:
  - `workflowInputs.values`: lista de 6 campos (`content`, `conversation_id` [number], `telefono`, `nombre`, `account_id` [number], `es_primer_mensaje` [boolean]).

- **Expresiones clave**: N/A (nodo de entrada, no evalúa expresiones — pero es la fuente de `$('Llamada de recepción').item.json...` usado en el resto del flujo).

- **Comportamiento**:
  Recibe los 6 campos tal cual se los pasa el workflow que invoca, sin transformarlos.

- **Salidas**:
  - `{ content, conversation_id, telefono, nombre, account_id, es_primer_mensaje }`.
  - Va a: `Buscar cliente por telefono`.

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `Buscar cliente por telefono`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Varios nodos posteriores referencian datos de este nodo directamente vía `$('Llamada de recepción').item.json...` en lugar de encadenar los datos nodo a nodo (ej. `Traer historial de conversacion`, `Crear cliente nuevo`, `Guardar mensaje del usuario`, `HTTP Request`) — importante tenerlo en cuenta si se renombra este nodo, porque rompería esas expresiones.
  - El campo `nombre` del trigger se referencia en `Crear cliente nuevo` como `$('Llamada de recepción').item.json['nombre ']` (con un espacio al final) — ver nota en `04-crear-cliente-nuevo.md`, posible typo a revisar.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
