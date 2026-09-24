# Nodo 09: Edit Fields (turno no encontrado — Cancelar turno (dentista))

- **ID en n8n**: `5713055f-99dc-4d78-aac5-b95cf5883fa1`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Manejo de caso "turno no encontrado" (lado dentista)
- **Estado**: Productivo.

- **Descripción**:
  Arma el mensaje de error que recibe el `AI Agent` cuando el turno no
  existe, no está confirmado, o no pertenece al dentista que pide cancelar.

- **Rol en el sistema**:
  Le da al `AI Agent` un texto claro para decirle al dentista que no
  encontró el turno, en vez de que el sub-workflow termine en silencio o con
  un error técnico.

- **Credenciales**: N/A.

- **Entradas**: ítem vacío/sin `dentista_id` (rama `false` de `If`). Viene de: `If`.

- **Parámetros técnicos**:
  - Assignments: `mensaje` (string) = `"Ese turno ya no está disponible para cancelar."`; `cancelado` (boolean) = `false`.

- **Expresiones clave**: N/A (valores fijos, no expresiones).

- **Comportamiento**: Reemplaza el ítem por `{ mensaje: "Ese turno ya no
  está disponible para cancelar.", cancelado: false }`.

- **Salidas**: `{ mensaje: string, cancelado: false }`. No conecta a ningún
  nodo más — es el nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `If` (rama false).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El texto no distingue entre "el turno no existe", "ya estaba cancelado"
    y "es de otro dentista" — las 3 situaciones devuelven el mismo mensaje
    genérico. Es intencional (no filtrar información de a quién pertenece
    realmente un `turno_id` inválido), mismo criterio que ya usa el
    "Cancelar turno" original de pacientes.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt
    2026-09-16T22:57:50.479Z); renumerada de 19 a 09; agregado el assignment
    `cancelado: false`, que la nota vieja no documentaba.
