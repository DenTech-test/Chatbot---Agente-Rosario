# Nodo 13: Responder éxito (Reagendar turno (dentista))

- **ID en n8n**: `c58605c5-e30e-4750-bc23-955960a37a5e`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Responder éxito
- **Grupo funcional**: Respuesta de éxito al agente
- **Estado**: Productivo.

- **Descripción**:
  Arma la respuesta que recibe el `AI Agent` de "Asesor dentista" cuando el
  turno se reagendó y sincronizó bien.

- **Rol en el sistema**:
  Es lo que el `AI Agent` usa para confirmarle al dentista que el turno
  quedó reagendado.

- **Credenciales**: N/A.

- **Entradas**: ítem de `¿Sync exitosa?` (rama true).

- **Parámetros técnicos**:
  - Assignments: `disponible` (boolean) = `true`; `mensaje` (string) =
    `"Turno reagendado con éxito"`.

- **Expresiones clave**: N/A (valores fijos).

- **Comportamiento**: Reemplaza el ítem por `{ disponible: true, mensaje: "Turno reagendado con éxito" }`.

- **Salidas**: `{ disponible: true, mensaje: string }`. Nodo final de esta
  rama (corre en paralelo a la cadena de aviso al paciente).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama true).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Corre en paralelo a la cadena de aviso al paciente
  (nodos 18-22), sin esperarla — mismo gotcha de `onError` que "Agendar turno
  (dentista)" (ver `today's plan/aviso-al-paciente-no-rompe-respuesta.md`).

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
