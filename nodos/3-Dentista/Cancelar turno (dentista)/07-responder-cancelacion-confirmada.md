# Nodo 07: Responder cancelación confirmada

- **ID en n8n**: `5ed10600-0917-4c58-ae22-f0767dec2158`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder cancelación confirmada
- **Grupo funcional**: Respuesta de éxito al agente
- **Estado**: Productivo.

- **Descripción**:
  Arma la respuesta que recibe el `AI Agent` de "Asesor dentista" confirmando
  la cancelación — sin importar si la sincronización con Calendar salió bien
  o mal.

- **Rol en el sistema**:
  Es lo que el `AI Agent` usa para confirmarle al dentista que el turno
  quedó cancelado.

- **Credenciales**: N/A.

- **Entradas**: ítem de `¿Sync exitosa?` (ambas ramas).

- **Parámetros técnicos**:
  - Assignments: `cancelado` (boolean) = `true`; `mensaje` (string) =
    `" Listo, tu turno quedó cancelado."` (con un espacio inicial en el texto, tal cual está en n8n).

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**: Reemplaza el ítem por `{ cancelado: true, mensaje: " Listo, tu turno quedó cancelado." }`.

- **Salidas**: `{ cancelado: true, mensaje: string }`. Nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (ambas ramas).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Corre en paralelo a la cadena de aviso al paciente (nodos 10-14), sin
    esperarla. Como esos nodos no tienen `onError: continue`
    (`today's plan/aviso-al-paciente-no-rompe-respuesta.md`, sin aplicar),
    una falla ahí igual tira todo el sub-workflow a error aunque este nodo ya
    haya corrido.
  - La nota 09 de "Asesor dentista" (`Call 'Cancelar turno (dentista)'`)
    documenta la salida de este sub-workflow como `{ success: true }` — no
    coincide con el shape real (`{ cancelado: true, mensaje: string }`). Ver
    "Discrepancias" en el node-list.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original "Cancelar turno" (como
    `Edit Fields`, antes de que la sincronización pasara al sub-workflow).
  - 2026-09-12/16 (aprox.): recableado para recibir ambas ramas de `¿Sync exitosa?`.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
