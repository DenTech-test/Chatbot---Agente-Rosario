# Nodo 04: Marcar renegociación vencida

- **ID en n8n**: `ac7a6155-affc-422d-a0ca-cdc551bc401f`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7, `executeQuery`)
- **Nombre visible**: Marcar renegociación vencida
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo.

- **Descripción**:
  Pasa la fila de `renegociaciones_activas` actual a `estado = 'vencida'`, con guarda de carrera.

- **Rol en el sistema**:
  Es el punto sin retorno del barrido: a partir de acá la fila deja de estar `pendiente`, así que "Cerebro del agente" (nota 12, `If: ¿tiene renegociación activa?`) deja de derivar los mensajes de ese paciente a "Renegociación de turno".

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: ítem actual del loop, `{ renegociacion_id, turno_id, cliente_id, conversation_id, turno_fecha, turno_hora, paciente_nombre, paciente_telefono, dentista_nombre }` de `Renegociaciones a vencer`.

- **Parámetros técnicos**:
  - Operation: `executeQuery`.
  - Query:
    ```sql
    UPDATE renegociaciones_activas
    SET estado = 'vencida', updated_at = now()
    WHERE id = $1 AND estado = 'pendiente'
    RETURNING id
    ```
  - Query Replacement: `={{ [$json.renegociacion_id] }}`

- **Expresiones clave**:
  - `AND estado = 'pendiente'` → guarda de carrera: si el paciente resolvió la renegociación (reagendó, canceló) entre el `SELECT` de `Renegociaciones a vencer` y esta corrida, no la pisa.

- **Comportamiento**: Si el `UPDATE` afecta 0 filas (la guarda de carrera se activó), el `RETURNING id` no emite ítem y, por el comportamiento nativo de n8n con 0 ítems, esa rama del loop termina ahí — no cancela el turno ni avisa al paciente.

- **Salidas**: `{ id }` si se marcó `vencida`; nada si la guarda de carrera cortó → `Call 'Cancelar turno'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (output 1, loop).
  - Nodo(s) siguiente(s): `Call 'Cancelar turno'`.

- **Manejo de errores (configuración)**: N/A. Sin `alwaysOutputData` — con 0 filas el flujo se corta acá y `Call 'Cancelar turno'` no llega a correr (comportamiento deseado en este caso, a diferencia del patrón "sub-workflow sin respuesta": acá el 0-filas es la guarda de carrera funcionando, no un bug).

- **Notas / gotchas**:
  - Verificación 3 (`renegociacion-vencida.md`, "## Verificación") prueba justo este camino: marcar la fila `resuelta` a mano entre el `SELECT` y el barrido, y confirmar que este `UPDATE` no toca nada.

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
