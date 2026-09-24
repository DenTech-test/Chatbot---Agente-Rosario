# Nodo 04: Insertar renegociaciones

- **ID en n8n**: `4b437719-a89f-40af-99d9-acb4de823171`
- **Workflow / archivo**: "Detectar turnos afectados" (`QQNHlE4sFH5Lt74l`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `executeQuery`)
- **Nombre visible**: Insertar renegociaciones
- **Grupo funcional**: Estado de la negociación (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11 (fila `id=12` confirmada).

- **Descripción**:
  Inserta la fila de estado `pendiente` en `renegociaciones_activas` para el turno afectado actual del loop.

- **Rol en el sistema**:
  Es la fuente de verdad de "este paciente está a mitad de una renegociación" (decisión 2 del plan) — se consulta desde "Cerebro del agente" (`Buscar renegociación activa`, nodo 23) antes de rutear cada mensaje entrante de un paciente, en vez de confiar en la memoria del LLM.

- **Credenciales**: `Postgres account` (Postgres).

- **Entradas**: ítem actual del loop, con `{ turno_id, cliente_id, tratamiento_id, hora_inicio, hora_fin, telefono, nombre_paciente, tratamiento }` (de `Turnos afectados`).

- **Parámetros técnicos**:
  - Operation: `executeQuery`.
  - Query:
    ```sql
    INSERT INTO renegociaciones_activas (turno_id, cliente_id, dentista_id, motivo)
    VALUES ($1, $2, $3, $4)
    RETURNING id
    ```
  - Query Replacement: `={{ [$json.turno_id, $json.cliente_id, $('When Executed by Another Workflow').item.json.dentista_id, $('When Executed by Another Workflow').item.json.motivo] }}`

- **Expresiones clave**:
  - `$('When Executed by Another Workflow').item.json.dentista_id/motivo` → estos dos campos no vienen del turno afectado, sino del bloqueo original (el trigger de este workflow), por eso se referencian directo en vez de vía `$json`.

- **Comportamiento**: Inserta con `estado` en su default `'pendiente'` (columna con `DEFAULT 'pendiente'`), devuelve el `id` generado.

- **Salidas**: `{ id: <bigint> }` — el `RETURNING id` no arrastra el resto de los campos del turno (`telefono`, `nombre_paciente`, etc.), ver nota abajo.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items`.
  - Nodo(s) siguiente(s): `Buscar contacto en Chatwoot`.

- **Manejo de errores (configuración)**: N/A. El índice único parcial `renegociaciones_activas_turno_pendiente_uk` (sobre `turno_id` donde `estado = 'pendiente'`) evitaría un duplicado si este nodo se disparara dos veces para el mismo turno, pero eso haría fallar el `INSERT` — no hay rama de error configurada para ese caso.

- **Notas / gotchas**:
  - **Bug corregido durante la construcción (2026-08-11)**: la expresión original del siguiente nodo (`Buscar contacto en Chatwoot`) leía `$json.telefono` asumiendo que venía de acá, pero este nodo solo devuelve `{ id }` — se corrigió para que `Buscar contacto en Chatwoot` referencie `Turnos afectados` directo, mismo patrón que ya usa este nodo para `dentista_id`/`motivo`.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 3 del plan), `n8n_validate_workflow`: 0 errores.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-08T13:19:57.372Z); renumerada de 05 a 04, sin cambios de contenido.
