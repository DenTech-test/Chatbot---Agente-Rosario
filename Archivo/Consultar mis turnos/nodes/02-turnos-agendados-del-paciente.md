# Nodo 02: Turnos agendados del paciente

- **ID en n8n**: `590a425e-da5d-46a5-9970-7d59e51230e8`
- **Workflow / archivo**: `Consultar mis turnos`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Turnos agendados del paciente
- **Grupo funcional**: consulta de turnos del cliente
- **Estado**: Productivo

- **Descripción**:
  Trae todos los turnos confirmados y futuros de un cliente, con el nombre
  del tratamiento y del dentista, para que el agente se los liste por
  WhatsApp.

- **Rol en el sistema**:
  Es el nodo que realmente resuelve la pregunta "¿cuáles son mis próximos
  turnos?" — es el único nodo de lógica del sub-workflow (además del
  trigger).

- **Credenciales**:
  - Postgres: `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `cliente_id` (desde el trigger).

- **Parámetros técnicos**:
  - Operation: Execute Query
  - Query:
    ```sql
    SELECT t.id, t.fecha, t.hora_inicio, t.hora_fin, tr.nombre AS tratamiento, d.nombre AS dentista
    FROM turnos t
    JOIN tratamientos tr ON tr.id = t.tratamiento_id
    JOIN clientes d ON d.id = t.dentista_id
    WHERE t.cliente_id = $1
      AND t.estado = 'confirmado'
      AND (t.fecha + t.hora_inicio) > now()
    ORDER BY t.fecha, t.hora_inicio
    ```
  - Query Replacement: `={{ $json.cliente_id }}`

- **Expresiones clave**:
  - `{{ $json.cliente_id }}` → parámetro posicional `$1`.

- **Comportamiento**:
  Filtra por `estado = 'confirmado'` (turnos cancelados no aparecen) y por
  `(t.fecha + t.hora_inicio) > now()` (solo turnos futuros, no historial).
  El join contra `clientes d ON d.id = t.dentista_id` usa la misma tabla
  `clientes` compartida entre dentistas y pacientes (no hay una tabla
  `dentistas` separada), filtrando por `dentista_id` en vez de `cliente_id`.

- **Salidas**:
  - Una fila por turno futuro confirmado, con `id`, `fecha`, `hora_inicio`,
    `hora_fin`, `tratamiento`, `dentista`.
  - Es el output final del sub-workflow (sin nodos después).

- **Conexiones**:
  - Nodo(s) anterior(es): `When Executed by Another Workflow` (trigger)
  - Nodo(s) siguiente(s): None (fin del workflow)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Si el cliente no tiene turnos futuros confirmados, la query simplemente
  devuelve cero filas — no hay un nodo de "no tenés turnos" explícito, esa
  respuesta queda a cargo del agente al interpretar un resultado vacío.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
