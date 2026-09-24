# Nodo 11: Bloqueo ya existente

- **ID en n8n**: `d44ef206-1fa5-432f-a949-317bae97570d`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Edit Fields / Set (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Bloqueo ya existente
- **Grupo funcional**: Armado de la respuesta final del sub-workflow (rama lateral "ya bloqueado")
- **Estado**: Productivo

- **Descripción**:
  Marca la respuesta con `ya_bloqueado: true` cuando "Calcular tramos sin
  cubrir" determinó que el rango pedido ya estaba completamente bloqueado —
  sin insertar nada nuevo.

- **Rol en el sistema**:
  Es la rama corta del corto circuito de cobertura parcial: le devuelve al
  `AI Agent` de "Asesor dentista" los datos exactos del bloqueo existente
  (fecha, horario, motivo) para que le diga al dentista que ese rango ya
  estaba bloqueado, sin inventar que bloqueó algo nuevo.

- **Credenciales**: N/A.

- **Entradas**: ítems de `Calcular tramos sin cubrir` con `ya_bloqueado:
  true` (los bloqueos existentes que cubren todo el rango pedido).

- **Parámetros técnicos**:
  - 1 assignment: `ya_bloqueado` (boolean) = `true`.
  - `includeOtherFields: true` — conserva el resto de los campos del ítem
    (`id`, `fecha`, `hora_inicio`, `hora_fin`, `motivo` del bloqueo
    existente).

- **Expresiones clave**: N/A (valor fijo `true`, no una expresión).

- **Comportamiento**: Agrega el campo `ya_bloqueado: true` a cada ítem que
  recibe, sin tocar los demás campos.

- **Salidas**: uno o más ítems `{ id, fecha, hora_inicio, hora_fin, motivo,
  ya_bloqueado: true }` (los bloqueos existentes que cubren el rango
  pedido) — es el resultado final que recibe `Call 'Bloquear horario'` en
  "Asesor dentista" en esta rama.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Hay bloqueo existente?` (rama `true`).
  - Nodo(s) siguiente(s): `None` (nodo final de esta rama del workflow).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Rama lateral, sin sub-workflow de renegociación**: a diferencia de la
    rama principal (`Insertar bloqueo` → ... → `Call 'Detectar turnos
    afectados'`), esta rama nunca dispara "Detectar turnos afectados" — no
    tiene sentido, porque no se bloqueó nada nuevo, los turnos que hubiera
    afectados ya se habrían procesado cuando se creó el bloqueo original.
  - Deuda de documentación heredada desde `today's plan/no-atiendo-ese-dia-cascada.md`
    (2026-09-05, paso 3a): este nodo ya existía como parte del diseño
    original de 9 nodos, pero nunca había tenido nota propia hasta este
    lote (el L0 solo movió notas desde `Insertar bloqueo` en adelante).

- **Historial de cambios**:
  - 2026-09-05 (`today's plan/no-atiendo-ese-dia-cascada.md`, paso 3a): nodo
    creado, colgado de la salida `true` del `If`, sin salida (nodo final).
  - 2026-09-24 (L5): nota nueva, escrita contra n8n (updatedAt
    2026-09-11T23:19:35.699Z).
