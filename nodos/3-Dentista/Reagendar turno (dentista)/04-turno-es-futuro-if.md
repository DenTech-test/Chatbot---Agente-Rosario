# Nodo 04: ¿Turno es futuro?

- **ID en n8n**: `711b632c-32b7-44ea-89f1-f07e809b62a6`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Turno es futuro?
- **Grupo funcional**: Validación de que el turno todavía no pasó
- **Estado**: Productivo.

- **Descripción**:
  Evalúa `es_futuro` (calculado por `Traer turno`) para decidir si tiene
  sentido mover el turno.

- **Rol en el sistema**:
  No tiene sentido "reagendar" un turno cuyo horario original ya pasó —
  mismo rol que su equivalente en "Reagendar turno" (paciente). Nodo
  agregado después de que se cloneó el workflow originalmente (no estaba en
  la primera versión de agosto).

- **Credenciales**: N/A.

- **Entradas**: `{ ..., es_futuro: boolean }`. Viene de: `If: ¿turno existe?` (rama true).

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.es_futuro }}`
    - Operador: `true` (boolean, single value)

- **Expresiones clave**:
  - `{{ $json.es_futuro }}` → calculado por `Traer turno` (`(t.fecha +
    t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')`,
    en hora de {{CIUDAD}} — ver la nota de `Traer turno`, nodo 02).

- **Comportamiento**:
  - `true` (todavía no pasó) → `Revalidar slot libre`.
  - `false` (ya pasó) → `Responder turno ya pasado`.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿turno existe?` (rama true).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `es_futuro == true` | `Revalidar slot libre` |
    | false | `es_futuro == false` | `Responder turno ya pasado` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Idéntico en lógica al nodo homónimo de "Reagendar
  turno" (paciente, `index/2-Paciente/Reagendar turno.md`, nodo 04).

- **Historial de cambios**:
  - 2026-08-09 (aprox., fecha exacta no registrada): nodo clonado del
    original "Reagendar turno" (paciente).
  - 2026-09-24 (L6): nota creada por primera vez — el nodo no tenía nota
    individual (la vieja documentación previa al L0 lo omitía). Verificado
    contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
