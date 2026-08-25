# Nodo 23: Buscar renegociación activa

- **ID en n8n**: `f7927d5c-5e4e-4b97-a64b-2206d5dd55dd`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Buscar renegociación activa
- **Grupo funcional**: Enrutamiento cliente/renegociación (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Chequea si el paciente que acaba de escribir tiene una renegociación de turno pendiente, para desviar el mensaje a "Renegociación de turno" en vez del `AI Agent` normal de pacientes.

- **Rol en el sistema**:
  Es la consulta que reemplaza confiar en la memoria del LLM (decisión 2 del plan) — se ejecuta antes de rutear cada mensaje entrante de un paciente, insertada en la rama `FALSE` de `If: ¿es dentista?`, antes de `Edit Fields`.

- **Credenciales**: `Postgres account` (Postgres).

- **Entradas**: ítem de `If: ¿es dentista?` (rama false); lee `clienteId` de `Preparar entrada`.

- **Parámetros técnicos**:
  - Operation: `executeQuery`.
  - `alwaysOutputData: true` — para que el `If` siguiente siempre reciba un ítem, aunque la query no devuelva filas (mismo patrón que `Buscar cliente por telefono`).
  - Query:
    ```sql
    SELECT r.id, r.turno_id, r.dentista_id, t.tratamiento_id
    FROM renegociaciones_activas r
    JOIN turnos t ON t.id = r.turno_id
    WHERE r.cliente_id = $1 AND r.estado = 'pendiente'
    ORDER BY r.created_at DESC LIMIT 1
    ```
  - Query Replacement: `={{ [$('Preparar entrada').item.json.clienteId] }}`

- **Expresiones clave**:
  - `$('Preparar entrada').item.json.clienteId` → mismo campo que ya usan el resto de las tools de pacientes para identificar al cliente.

- **Comportamiento**: Devuelve 0 o 1 fila — si el paciente tiene más de una renegociación `pendiente` (no debería pasar, hay un índice único parcial que lo evita), toma la más reciente.

- **Salidas**: `{ id, turno_id, dentista_id, tratamiento_id }` si hay renegociación pendiente, o ítem vacío (por `alwaysOutputData`) si no.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿es dentista?` (rama false).
  - Nodo(s) siguiente(s): `If: ¿tiene renegociación activa?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El JOIN contra `turnos` (para traer `tratamiento_id`) se agregó porque "Renegociación de turno" necesita ese dato para poder llamar a "Consultar disponibilidad" sin inventarlo — mismo fix en cadena que el de `Turnos afectados` (nodo 03) y `Call 'Consultar disponibilidad'` (nodo 14).

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 5 del plan), `n8n_validate_workflow`: 0 errores.
