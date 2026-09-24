# Nodo 03: ¿Slot libre?

- **ID en n8n**: `91c2a53d-6f03-484c-b23d-07e28fd942ce`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Slot libre?
- **Grupo funcional**: Validación de disponibilidad
- **Estado**: Productivo

- **Descripción**:
  Bifurca el flujo según si el horario sigue disponible o ya fue tomado.

- **Rol en el sistema**:
  Es el punto de decisión que evita que se cree un turno duplicado sobre un
  horario ya ocupado.

- **Credenciales**:
  N/A

- **Entradas**:
  - `{ ocupado: boolean }` — viene de `Revalidar slot libre`.

- **Parámetros técnicos**:
  - Condición: `{{$json.ocupado}}` es `true` (boolean, strict type
    validation).
  - Combinator: AND (una sola condición).

- **Expresiones clave**:
  - `{{$json.ocupado}}` → resultado de la revalidación del nodo anterior.

- **Comportamiento**:
  Si `ocupado == true`, va por la rama de "no disponible". Si `ocupado ==
  false`, continúa con el proceso normal de agendado.

- **Salidas**:
  - Sin transformar el item, solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `Revalidar slot libre`
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `ocupado == true` | `Responder no dispobible` |
    | Output 1 (false) | `ocupado == false` | `Buscar turno error existente` |

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  N/A

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-08-23: la rama false pasó a apuntar a `Buscar turno error
    existente` (nodo nuevo del fix de duplicados) en vez de ir directo a
    `Duración del tratamiento` — ver
    `today's plan/corrección de duplicados en db.md`.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`.
