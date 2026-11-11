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
  chequear si es futuro. Si no, va a `Edit Fields`. Desde el 2026-10-02 la
  rama false **sí se alcanza**: `Traer turno` (nodo 02) tiene
  `alwaysOutputData: true`, así que con 0 filas le pasa a este `If` un ítem
  vacío (sin `dentista_id`), que da falso.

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
  - Este nodo **no cambió** el 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`); lo que cambió es lo que
    recibe. Antes, sin `alwaysOutputData` en `Traer turno`, la rama false era
    código muerto (tema 1 de `today's plan/hallazgos-documentacion.md`). Ya
    no aplica.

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
  - 2026-10-02 (`Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`): descripción corregida — con `alwaysOutputData: true` en `Traer turno` el `If` recibe el ítem vacío y la rama false se alcanza. Nodo sin cambios (updatedAt 2026-10-02T23:55:58.008Z).
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); sin cambios.
