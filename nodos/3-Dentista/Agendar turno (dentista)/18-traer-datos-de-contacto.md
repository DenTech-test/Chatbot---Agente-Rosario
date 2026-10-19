# Nodo 18: Traer datos de contacto

- **ID en n8n**: `baadc5cd-01c9-46da-9703-dacebeb2ea20`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)
- **Nombre visible**: Traer datos de contacto
- **Grupo funcional**: Aviso al paciente (dentista agendó) — datos de contacto
- **Estado**: Productivo.

- **Descripción**:
  Trae el teléfono/nombre del paciente y el nombre del dentista, para armar
  el mensaje de aviso.

- **Rol en el sistema**:
  El workflow original ("Agendar turno", paciente) nunca necesitó estos
  datos, solo trabaja con los `id` numéricos — este nodo es el primero de la
  Función 1 de `today's plan/notificacion-acciones-dentista.md` (aviso al
  paciente cuando el dentista le agenda un turno).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ sync_exitosa: true }`, de `¿Sync exitosa?` (Output 0),
  en paralelo con `Responder éxito`. Los IDs se leen del trigger `Agendar turno`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Query:
    ```sql
    SELECT cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente,
           den.nombre AS nombre_dentista
    FROM clientes cli, clientes den
    WHERE cli.id = $1 AND den.id = $2
    ```
  - Query Replacement: `={{ [$('Agendar turno').item.json.cliente_id, $('Agendar turno').item.json.dentista_id] }}`.

- **Expresiones clave**:
  - `$('Agendar turno').item.json.cliente_id` / `.dentista_id` → referencia
    directa al trigger, no al ítem actual.

- **Comportamiento**: Trae teléfono/nombre del paciente y nombre del dentista
  en una sola fila (cruce sin `JOIN`, dos veces la tabla `clientes`).

- **Salidas**: `{ telefono_paciente, nombre_paciente, nombre_dentista }`. Va
  a: `Buscar contacto en Chatwoot (agendar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama true).
  - Nodo(s) siguiente(s): `Buscar contacto en Chatwoot (agendar dentista)`.

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`; sin `retryOnFail` ni `alwaysOutputData`.
  Una falla continúa por la salida regular: el aviso es secundario y el turno ya
  está agendado y sincronizado. No se transforma la confirmación en error.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-09-12: nodo creado (`today's plan/notificacion-acciones-dentista.md`, Función 1).
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-06 (tanda 1): Cadena de aviso completa con `onError: continueRegularOutput` (nodos 18-23). Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
