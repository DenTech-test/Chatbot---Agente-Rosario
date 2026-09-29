# Nodo 03: If: ¿turno existe?

- **ID en n8n**: `8c4ef6f0-b22b-443a-a89b-4423469ea6b9`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿turno existe?
- **Grupo funcional**: Validación de titularidad del turno
- **Estado**: Productivo

- **Descripción**:
  Bifurca según si `Traer turno` encontró o no el turno (existente,
  confirmado y del cliente correcto).

- **Rol en el sistema**:
  Corta el flujo temprano si el turno no es válido para reagendar, sin
  llegar a revalidar horarios ni tocar Google Calendar.

- **Credenciales**:
  N/A

- **Entradas**:
  - `dentista_id` (desde `Traer turno`).

- **Parámetros técnicos**:
  - Condición: `{{ $json.dentista_id }}` — operador `notEmpty` (string,
    single value), case sensitive, type validation strict.

- **Expresiones clave**:
  - `{{ $json.dentista_id }}`

- **Comportamiento**:
  Si `dentista_id` no vino vacío, el turno existe y es válido → sigue a
  chequear si es futuro. **En la práctica, la rama false casi nunca se
  ejecuta**: `Traer turno` (nodo 02) no tiene `alwaysOutputData`, así que
  cuando el turno no existe/no es del cliente/no está confirmado, ese nodo
  no emite ningún ítem — este `If` directamente no corre, y el
  sub-workflow se corta en `Traer turno` sin devolver nada (patrón de
  "sub-workflow sin respuesta"). Ver "Notas / gotchas" y
  `02-traer-turno.md`.

- **Salidas**:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `dentista_id` no vacío (turno encontrado) | `¿Turno es futuro?` |
| Output 1 (false) | `dentista_id` vacío (turno no encontrado) | `Edit Fields` |

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer turno`
  - Nodo(s) siguiente(s): `¿Turno es futuro?` (true), `Edit Fields` (false)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  Mismo patrón usado en "Cancelar turno" (If sobre `dentista_id` vacío
  como proxy de "turno no encontrado/no autorizado"). La rama true ya no
  va directo a `Revalidar slot libre` como en la versión archivada — ahora
  pasa primero por `¿Turno es futuro?` (nodo nuevo).
  - **La rama false es en gran medida código muerto**: existe para el caso
    "turno no encontrado", pero sin `alwaysOutputData` en `Traer turno` ese
    caso nunca llega a este `If` — el sub-workflow ya cortó antes. Ver
    `today's plan/hallazgos-documentacion.md`, tema 1.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (rama true iba directo a `Revalidar
    slot libre`).
  - Fecha no registrada: se intercaló `¿Turno es futuro?` en la rama true.
  - 2026-09-24: Nota reescrita contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`.
  - 2026-09-24 (L5b, corrección post-auditoría): corregido — la rama false
    no se dispara con un ítem "vacío": el nodo anterior directamente no
    emite ítem sin match. Agregado el gotcha de sub-workflow sin respuesta.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
