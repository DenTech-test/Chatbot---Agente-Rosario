# Nodo 13: Responder error de sincronización

- **ID en n8n**: `10c637ff-a4ba-4c77-a73b-8708c38d7d6b`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder error de sincronización
- **Grupo funcional**: Respuesta de error al agente
- **Estado**: Productivo.

- **Descripción**:
  Arma la respuesta de error que recibe el `AI Agent` cuando falló la
  sincronización con Calendar.

- **Rol en el sistema**:
  Le da al dentista un mensaje claro para reintentar, en vez de que el
  sub-workflow termine en un error técnico sin explicación.

- **Credenciales**: N/A.

- **Entradas**: ítem de `Marcar turno con error de sync`.

- **Parámetros técnicos**:
  - Assignments: `disponible` (boolean) = `false`; `mensaje` (string) =
    `"Tuve un problema para confirmar el turno en el calendario, no quedó agendado. Probá de nuevo en un momento."`.

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**: Reemplaza el ítem por `{ disponible: false, mensaje: string }`.

- **Salidas**: `{ disponible: false, mensaje: string }`. Nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `Marcar turno con error de sync`.
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Como este turno quedó en `error` (no `confirmado`), no
  se dispara la cadena de aviso al paciente — coherente con la decisión de
  que solo se avisa si la sincronización salió bien.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
