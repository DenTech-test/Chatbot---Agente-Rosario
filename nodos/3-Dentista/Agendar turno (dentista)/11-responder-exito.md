# Nodo 11: Responder éxito

- **ID en n8n**: `0737912f-64de-4fd9-8c33-3d577ffad7f1`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder éxito
- **Grupo funcional**: Respuesta de éxito al agente
- **Estado**: Productivo.

- **Descripción**:
  Arma la respuesta que recibe el `AI Agent` de "Asesor dentista" cuando el
  turno se agendó y sincronizó bien.

- **Rol en el sistema**:
  Es lo que el `AI Agent` usa para confirmarle al dentista que el turno quedó
  agendado.

- **Credenciales**: N/A.

- **Entradas**: ítem de `¿Sync exitosa?` (rama true).

- **Parámetros técnicos**:
  - Assignments: `disponible` (boolean) = `true`; `mensaje` (string) =
    `"Turno agendado con éxito."`.

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**: Reemplaza el ítem por `{ disponible: true, mensaje: "Turno agendado con éxito." }`.

- **Salidas**: `{ disponible: true, mensaje: string }`. Nodo final de esta rama
  (corre en paralelo a la cadena de aviso al paciente, no espera su resultado).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama true).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Corre en paralelo a la cadena de aviso al paciente (`Traer datos de
    contacto` → ... → `Guardar aviso en historial (agendar dentista)`), sin
    depender de que termine. Como esos nodos no tienen `onError: continue`
    seteado (ver `today's plan/aviso-al-paciente-no-rompe-respuesta.md`,
    todavía sin aplicar), una falla ahí igual tira todo el sub-workflow a
    error aunque este nodo ya haya corrido — mismo patrón de bug que motivó
    ese plan.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
