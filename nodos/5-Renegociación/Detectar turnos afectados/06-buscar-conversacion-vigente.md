# Nodo 06: Buscar conversación vigente

- **ID en n8n**: `c43ab9b7-940e-4be6-88ae-1c5a8b859c0e`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4, GET)
- **Nombre visible**: Buscar conversación vigente
- **Grupo funcional**: Mensaje saliente iniciado por el bot (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Trae todas las conversaciones asociadas al contacto encontrado, para identificar cuál es la vigente y mandarle el mensaje ahí.

- **Rol en el sistema**:
  Segundo paso de la decisión 1 del plan — resuelve "a qué conversación de Chatwoot le mando el mensaje" consultando en el momento, no con un dato guardado de antes.

- **Credenciales**: `Header Auth - Agente (chatwoot admin)` (Header Auth) — mismo motivo que el nodo anterior, no la de Agent Bot.

- **Entradas**: `{ payload: [{ id, ... }] }` de `Buscar contacto en Chatwoot`.

- **Parámetros técnicos**:
  - Método: GET.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('When Executed by Another Workflow').item.json.account_id }}/contacts/{{ $json.payload[0].id }}/conversations`

- **Expresiones clave**:
  - `$json.payload[0].id` → toma el primer (y en la práctica, único) contacto encontrado por la búsqueda anterior.

- **Comportamiento**: Devuelve un array `payload` de conversaciones del contacto, cada una con `id` (el `conversation_id` real) y `last_activity_at` (timestamp Unix).

- **Salidas**: `{ payload: [{ id, last_activity_at, ... }] }` → a `Guardar conversation_id en renegociación`, que ordena por `last_activity_at` descendente y toma la primera (misma expresión de ordenamiento que usa después `Call 'Renegociación de turno'`).

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar contacto en Chatwoot`.
  - Nodo(s) siguiente(s): `Guardar conversation_id en renegociación` (desde el 2026-09-08; antes iba directo a `Call 'Renegociación de turno'`).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Confirmado contra la respuesta real (2026-08-11)**: el contacto de prueba tenía 4 `contact_inboxes` distintos pero devolvió solo 1 conversación `open` — el criterio de ordenar por `last_activity_at` descendente y tomar la primera funciona igual con 1 o varias conversaciones en el array, no asume tamaño fijo (mismo criterio ya usado para "conversación vigente" en la Fase 3, ver decisión 1 del plan).

- **Historial de cambios**:
  - 2026-08-11: nodo creado y probado (paso 3 del plan).
  - 2026-09-08 (`renegociacion-vencida.md`): se intercaló `Guardar conversation_id en renegociación` entre este nodo y `Call 'Renegociación de turno'` — antes conectaban directo.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-08T13:19:57.372Z); renumerada de 07 a 06, conexión de salida corregida.
