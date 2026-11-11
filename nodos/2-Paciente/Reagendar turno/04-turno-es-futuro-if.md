# Nodo 04: ¿Turno es futuro?

- **ID en n8n**: `dceb5cd5-bb81-447e-acdc-fe8a0cacd6c3`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Turno es futuro?
- **Grupo funcional**: Validación de titularidad del turno
- **Estado**: Productivo

- **Descripción**:
  Bifurca según si el turno a reagendar todavía no pasó.

- **Rol en el sistema**:
  Evita reagendar (moverle la fecha) a un turno cuyo horario original ya
  pasó — en ese caso conviene ofrecer agendar uno nuevo en vez de "mover"
  uno que ya sucedió.

- **Credenciales**:
  N/A

- **Entradas**:
  - `es_futuro` (desde `Traer turno`).

- **Parámetros técnicos**:
  - Condición: `{{ $json.es_futuro }}` — operador `true` (boolean, single
    value), case sensitive, type validation strict.

- **Expresiones clave**:
  - `{{ $json.es_futuro }}`

- **Comportamiento**:
  Si `es_futuro == true`, sigue con la revalidación del nuevo horario. Si
  `es_futuro == false`, corta con un mensaje explicando que el turno ya
  pasó.

- **Salidas**:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `es_futuro == true` | `Revalidar slot libre` |
| Output 1 (false) | `es_futuro == false` | `Responder turno ya pasado` |

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿turno existe?` (rama true)
  - Nodo(s) siguiente(s): `Revalidar slot libre` (true), `Responder turno
    ya pasado` (false)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  `es_futuro` ya viene calculado en hora de {{CIUDAD}} (ver la nota de
  zona horaria de `Traer turno`, nodo 02). Hasta el 2026-09-26 podía dar
  `false` para un turno que todavía no pasaba.

- **Historial de cambios**:
  - Fecha no registrada: nodo agregado junto con el campo `es_futuro` de
    `Traer turno`, entre el 2026-08-07 (documentación inicial del flujo
    sin este nodo) y el 2026-08-16 (`updatedAt` actual).
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); sin cambios.
