# Nodo 06: If: ¿Slot libre?

- **ID en n8n**: `8f414516-c635-464d-b65e-d45ebde3f53d`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: If: ¿Slot libre?
- **Grupo funcional**: Validación de disponibilidad del nuevo horario
- **Estado**: Productivo

- **Descripción**:
  Bifurca según el resultado de `Revalidar slot libre`.

- **Rol en el sistema**:
  Decide si se puede continuar con el reagendamiento o si hay que cortar
  porque el nuevo horario ya se ocupó.

- **Credenciales**:
  N/A

- **Entradas**:
  - `ocupado` (desde `Revalidar slot libre`).

- **Parámetros técnicos**:
  - Condición: `{{$json.ocupado}}` — operador `true` (boolean, single
    value), case sensitive, type validation strict.

- **Expresiones clave**:
  - `{{$json.ocupado}}`

- **Comportamiento**:
  Si `ocupado == true`, el horario ya no está disponible → corta a
  "horario no disponible". Si `ocupado == false`, sigue con el cálculo de
  `nueva_hora_fin` y la actualización del turno. Desde el arreglo "hora
  pasada" (2026-11-09) `ocupado` también es `true` si el horario nuevo ya
  pasó (ver nodo 05): en ese caso el flujo corta igual en `horario no
  disponible`.

- **Salidas**:

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `ocupado == true` | `horario no disponible` |
| Output 1 (false) | `ocupado == false` | `Duración del tratamiento` |

- **Conexiones**:
  - Nodo(s) anterior(es): `Revalidar slot libre`
  - Nodo(s) siguiente(s): `horario no disponible` (true), `Duración del
    tratamiento` (false)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  Mismo patrón usado en "Agendar turno" (`¿Slot libre?` sobre `ocupado`).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`; sin cambios de contenido.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); el If no cambió; se aclara en Comportamiento que `ocupado` ahora cubre también la hora pasada (nodo 05).
