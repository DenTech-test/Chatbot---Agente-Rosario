# Nodo 04: Responder no dispobible

- **ID en n8n**: `bf576f5e-38ea-47b5-a8c8-cbd481c2a05a`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder no dispobible (nombre real del nodo en n8n — tiene un typo, "dispobible" en vez de "disponible"; se copia tal cual)
- **Grupo funcional**: Manejo de caso "slot ocupado"
- **Estado**: Productivo.

- **Descripción**:
  Arma la respuesta de error cuando el horario pedido ya no está libre.

- **Rol en el sistema**:
  Le da al `AI Agent` de "Asesor dentista" un shape consistente
  (`disponible: false`) para que pueda avisarle al dentista y ofrecer
  chequear otro horario.

- **Credenciales**: N/A.

- **Entradas**: `{ ocupado: true }` (rama true de `¿Slot libre?`). Desde 2026-11-09 `ocupado: true` también significa "hora ya pasada" (ver `02-revalidar-slot-libre.md`); el mensaje es el mismo.

- **Parámetros técnicos**:
  - Assignments: `disponible` (boolean) = `false`; `mensaje` (string) =
    `"Ese horario ya no está disponible"`.

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**: Reemplaza el ítem por `{ disponible: false, mensaje: "Ese horario ya no está disponible" }`.

- **Salidas**: `{ disponible: false, mensaje: string }`. Nodo final de esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Slot libre?` (rama true).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Mismo texto que el nodo equivalente de "Agendar turno"
  (paciente, `04-responder-no-disponible.md`), que tiene el mismo typo en el
  nombre — es un detalle solo del nombre visible del nodo, no del mensaje que
  recibe el usuario.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
