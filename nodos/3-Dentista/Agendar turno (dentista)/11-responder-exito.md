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
  - Corre en paralelo a la cadena de aviso al paciente (nodos 18-23).
    Los seis tienen `onError: continueRegularOutput`: una falla del aviso
    no tira el sub-workflow a error después de confirmar el turno.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-06 (tanda 1): Actualizada la nota del aviso: la protección incluye los seis nodos. Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
