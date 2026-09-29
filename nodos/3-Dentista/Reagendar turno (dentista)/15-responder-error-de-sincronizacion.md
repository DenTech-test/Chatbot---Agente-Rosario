# Nodo 15: Responder error de sincronización (Reagendar turno (dentista))

- **ID en n8n**: `1ef14ee9-1716-4949-8e05-e5b5ca408541`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder error de sincronización
- **Grupo funcional**: Respuesta de error al agente
- **Estado**: Productivo.

- **Descripción**:
  Arma la respuesta de error que recibe el `AI Agent` cuando falló la
  sincronización con Calendar y el turno ya fue revertido a su horario
  anterior.

- **Rol en el sistema**:
  Le da al dentista un mensaje claro para reintentar.

- **Credenciales**: N/A.

- **Entradas**: ítem de `Revertir turno a horario anterior`.

- **Parámetros técnicos**:
  - Assignments: `disponible` (boolean) = `false`; `mensaje` (string) =
    `"Tuve un problema para actualizar el turno en el calendario, no se movió de horario. Probá de nuevo en un momento."`.

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**: Reemplaza el ítem por `{ disponible: false, mensaje: string }`.

- **Salidas**: `{ disponible: false, mensaje: string }`. Nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `Revertir turno a horario anterior`.
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Como el turno se revirtió, no se dispara la cadena de
  aviso al paciente — coherente con que en los hechos no cambió nada.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
