# Nodo 02: Revalidar slot libre

- **ID en n8n**: `b41c177d-b459-40e8-84ff-b92521e82041`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revalidar slot libre
- **Grupo funcional**: Validación de disponibilidad
- **Estado**: Productivo.

- **Descripción**:
  Vuelve a chequear en base de datos si el horario pedido por el dentista
  sigue libre, justo antes de confirmar el turno.

- **Rol en el sistema**:
  Mismo rol que su equivalente en "Agendar turno" (paciente): evita
  condiciones de carrera entre que se chequeó disponibilidad y este momento.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ dentista_id, fecha, hora_inicio }`. Viene de: `Agendar turno` (trigger).

- **Parámetros técnicos**:
  - Query:
    ```sql
    SELECT EXISTS (
      SELECT 1
      FROM turnos t
      WHERE t.fecha = $2
        AND t.estado = 'confirmado'
        AND t.hora_inicio = $3
        AND t.dentista_id IN (
          SELECT id FROM clientes c2
          WHERE c2.id = $1
             OR (c2.consultorio_id IS NOT NULL
                 AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
        )
    ) AS ocupado
    ```
  - Query Replacement: `={{ $json.dentista_id }},{{ $json.fecha }},{{ $json.hora_inicio }}`.

- **Expresiones clave**:
  - `{{ $json.dentista_id }}`, `{{ $json.fecha }}`, `{{ $json.hora_inicio }}` → parámetros `$1`/`$2`/`$3`.

- **Comportamiento**: Devuelve `{ ocupado: boolean }`, cruzando también contra
  turnos confirmados de otro dentista que comparta `consultorio_id`.

- **Salidas**: `{ ocupado: boolean }`. Va a: `¿Slot libre?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Agendar turno` (trigger).
  - Nodo(s) siguiente(s): `¿Slot libre?`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Idéntico en lógica al nodo homónimo de "Agendar turno" (paciente),
    incluido el cruce por `consultorio_id` compartido (Dentista A/Dentista B).

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original "Agendar turno".
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
