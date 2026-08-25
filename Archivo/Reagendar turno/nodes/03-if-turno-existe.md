# Nodo 03: If: ¿turno existe?

- **ID en n8n**: `8c4ef6f0-b22b-443a-a89b-4423469ea6b9`
- **Workflow / archivo**: `Reagendar turno`
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿turno existe?
- **Grupo funcional**: validación de titularidad del turno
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
  revalidar el nuevo horario. Si vino vacío, el turno no existe / no es del
  cliente / no está confirmado → corta a `Edit Fields`.

- **Salidas**:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `dentista_id` no vacío (turno encontrado) | `Revalidar slot libre` |
| Output 1 (false) | `dentista_id` vacío (turno no encontrado) | `Edit Fields` |

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer turno`
  - Nodo(s) siguiente(s): `Revalidar slot libre` (true), `Edit Fields` (false)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  Mismo patrón usado en "Cancelar turno" (If sobre `dentista_id` vacío como
  proxy de "turno no encontrado/no autorizado").

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
