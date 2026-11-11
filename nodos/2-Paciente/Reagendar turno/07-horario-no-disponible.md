# Nodo 07: horario no disponible

- **ID en n8n**: `e43bb688-8557-44ee-bd78-867e5c542625`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Set (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: horario no disponible
- **Grupo funcional**: Validación de disponibilidad del nuevo horario
- **Estado**: Productivo

- **Descripción**:
  Arma una respuesta fija de error para cuando el nuevo horario solicitado
  ya está ocupado.

- **Rol en el sistema**:
  Es el nodo terminal de la rama de error de `If: ¿Slot libre?` — le da al
  agente un mensaje concreto para comunicarle al cliente, sin llegar a
  tocar la base de datos ni Google Calendar.

- **Credenciales**:
  N/A

- **Entradas**:
  - Ninguna relevante (rama de error).

- **Parámetros técnicos**:
  - Assignments:
    - `disponible` (boolean) = `false`
    - `mensaje` (string) = `"Ese horario ya no está disponible"`

- **Expresiones clave**:
  N/A (valores fijos, no expresiones)

- **Comportamiento**:
  Reemplaza el item de entrada con los dos campos fijos.

- **Salidas**:
  - `{ disponible: false, mensaje: "Ese horario ya no está disponible" }`.
  - Nodo terminal (sin conexiones salientes).

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Slot libre?` (rama true)
  - Nodo(s) siguiente(s): `None`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  Este nodo devuelve `disponible: false` y `mensaje`; `Edit Fields` (nodo
  18) devuelve además `motivo: "turno_no_encontrado"`, y `Responder turno
  ya pasado` (nodo 17) solo `mensaje` — pequeña inconsistencia de formato
  de respuesta entre las ramas de error del flujo, sin impacto funcional
  porque el agente igual interpreta el `mensaje`. Desde el 2026-11-09 este
  mensaje también se devuelve cuando el horario nuevo ya pasó (nodo 05).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`; sin cambios de contenido.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); nodo sin cambios; corregida la comparación con `Edit Fields` (ahora tiene `motivo`) y anotado el caso de hora pasada.
