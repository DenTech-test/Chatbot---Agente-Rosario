# Nodo 03: If: ¿turno existe? (Reagendar turno (dentista))

- **ID en n8n**: `6fe0380a-5a81-4532-bf17-dbc49b45615d`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿turno existe?
- **Grupo funcional**: Bifurcación turno-encontrado / turno-no-encontrado
- **Estado**: Productivo.

- **Descripción**:
  Evalúa si `Traer turno` devolvió una fila (turno encontrado y autorizado).

- **Rol en el sistema**:
  Mismo rol que el `If` de "Cancelar turno (dentista)" — corta el flujo
  antes de intentar revalidar disponibilidad o actualizar un turno que no
  existe/no es del dentista que pide reagendar.

- **Credenciales**: N/A.

- **Entradas**: `{ id, fecha, hora_inicio, hora_fin, dentista_id, cliente_id, tratamiento_id, google_event_id, google_calendar_id, nombre_dentista, telefono_paciente, nombre_paciente, idioma_paciente, es_futuro }` (0 o 1 fila). Viene de: `Traer turno`.

- **Parámetros técnicos**:
  - Una condición, combinador `and`:
    - Campo: `{{ $json.dentista_id }}`
    - Operador: `notEmpty` (string, single value)
  - `looseTypeValidation: true` ("Convert types where required"), desde el
    2026-10-03.

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → vacío si `Traer turno` no devolvió filas.

- **Comportamiento**:
  - `true` (turno encontrado) → `¿Turno es futuro?`.
  - `false` (turno no encontrado/no autorizado) → `Edit Fields`.
  - Desde el 2026-10-02 la rama false **sí se alcanza**: `Traer turno`
    (nodo 02) tiene `alwaysOutputData: true`, así que con 0 filas le pasa a
    este `If` un ítem vacío (sin `dentista_id`), que da falso.

- **Salidas**: mismo ítem, sin transformar.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer turno`.
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | true | `dentista_id` no vacío | `¿Turno es futuro?` |
    | false | `dentista_id` vacío | `Edit Fields` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `dentista_id` llega como texto (`"36"`, columna `bigint`), pero con
    validación estricta un número lo hacía caer con "Wrong type" (ejec.
    10551/10552, prueba manual). Por eso convierte tipos (patrón 28 de
    `auditoria nocturna/patrones.md`).
  - Mismo patrón que el `If` (sin nombre distintivo) de "Cancelar turno
    (dentista)" — acá sí tiene un nombre descriptivo (`If: ¿turno existe?`),
    heredado del workflow original de pacientes.
  - Este nodo **no cambió** el 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`); lo que cambió es lo que
    recibe. Antes, sin `alwaysOutputData` en `Traer turno`, la rama false era
    código muerto (tema 1 de `today's plan/hallazgos-documentacion.md`). Ya
    no aplica. Mismo cambio que en "Reagendar turno" (paciente).

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:54:36.622Z); renumerada de 23 a 03; corregida la rama
    `true` — la nota vieja decía que iba directo a "Revalidar slot libre",
    pero en n8n hoy pasa primero por `¿Turno es futuro?` (nodo agregado
    después de que se escribió la nota original); actualizado el campo
    "Entradas" con el shape real (que creció).
  - 2026-09-25 (L9b): agregado el mismo gotcha que el L5b aplicó a
    "Reagendar turno" (paciente) — con 0 filas `Traer turno` no emite ítem,
    este `If` no corre, y en la práctica la rama false no se usa.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): descripción corregida — con `alwaysOutputData: true` en `Traer turno` el `If` recibe el ítem vacío y la rama false se alcanza. Nodo sin cambios (updatedAt 2026-10-02T23:55:58.842Z).
  - 2026-10-03 (tema 33 de `today's plan/hallazgos-documentacion.md`): activado `looseTypeValidation` para que un `dentista_id` numérico no corte el flujo. Probado por la bandeja (ejec. 10756, agendar → reagendar → cancelar como dentista). updatedAt 2026-10-03T03:36:53.345Z.
  - 2026-11-09: nodo sin cambios; solo se agrega `idioma_paciente` a "Entradas" (campo nuevo de `Traer turno`, ver `02-traer-turno.md`). Cotejado con n8n-nativo, `updatedAt` `2026-11-09T19:32:34.996Z`.
