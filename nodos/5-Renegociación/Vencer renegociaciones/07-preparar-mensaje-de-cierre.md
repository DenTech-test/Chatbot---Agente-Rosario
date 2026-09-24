# Nodo 07: Preparar mensaje de cierre

- **ID en n8n**: `3cef399c-eb78-4ca9-b4bf-c9f62b3edaaa`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: Edit Fields / Set (`n8n-nodes-base.set`, v3.5)
- **Nombre visible**: Preparar mensaje de cierre
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo.

- **Descripción**:
  Calcula una sola vez el texto de cierre que se le manda al paciente por WhatsApp, para que tanto `Avisar al paciente` (el envío real) como `Guardar aviso en el historial` (el registro en `mensajes_historial`) usen exactamente el mismo string — evita mandar un texto y guardar otro por un desajuste entre dos expresiones separadas.

- **Rol en el sistema**:
  Nodo agregado por Dueño al armar el workflow en modo profesor (no estaba en la spec original del plan, que tenía la expresión duplicada en los dos nodos siguientes) — una sola fuente de verdad del texto.

- **Credenciales**: N/A.

- **Entradas**: la fila actual (rama `true` de `¿Tiene conversación?`), con `{ renegociacion_id, turno_id, cliente_id, conversation_id, turno_fecha, turno_hora, paciente_nombre, paciente_telefono, dentista_nombre }`.

- **Parámetros técnicos**:
  - Assignment `mensajeCierre` (String), `includeOtherFields: true` (conserva el resto de los campos del ítem).
  - Valor:
    ```
    =Hola {{ $('Renegociaciones a vencer').item.json.paciente_nombre }}, no llegamos a coordinar un nuevo horario para tu turno del {{ $('Renegociaciones a vencer').item.json.turno_fecha }} a las {{ $('Renegociaciones a vencer').item.json.turno_hora }}. Como {{ $('Renegociaciones a vencer').item.json.dentista_nombre }} no va a atender ese día, ese turno quedó cancelado. Cuando quieras sacar uno nuevo, escribinos por acá y lo agendamos.
    ```

- **Expresiones clave**:
  - Referencia directa a `$('Renegociaciones a vencer').item.json...` en vez de `$json...` — mismo patrón que el resto del workflow, para no depender de qué campos sobrevivieron en el ítem que pasó por `Marcar renegociación vencida`/`Call 'Cancelar turno'`/`¿Tiene conversación?`.

- **Comportamiento**: Determinístico, arma el texto fijo de cierre (no pasa por IA — es una notificación transaccional, no una negociación).

- **Salidas**: el ítem de entrada + `{ mensajeCierre: string }` → `Avisar al paciente`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tiene conversación?` (rama `true`).
  - Nodo(s) siguiente(s): `Avisar al paciente`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - No estaba en la spec original de `renegociacion-vencida.md` (que tenía el texto repetido en `Avisar al paciente` y `Guardar aviso en el historial` por separado) — Dueño lo agregó en modo profesor el 2026-09-08 como resuelto explícito en el propio plan.

- **Historial de cambios**:
  - 2026-09-08 (Dueño, modo profesor): nodo creado, resuelto contra la spec original de `renegociacion-vencida.md`.
  - 2026-09-24: primera documentación (L7).
