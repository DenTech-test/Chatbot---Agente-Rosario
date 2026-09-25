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

- **Comportamiento**: Si el `UPDATE` afecta 0 filas (la guarda de carrera se activó), el `RETURNING id` no emite ítem y este nodo no corre para ese ítem del loop. Como no vuelve nada a `Loop Over Items`, no es solo esa rama la que corta: **termina toda la corrida** — las renegociaciones que quedaban después en la lista de `Renegociaciones a vencer` no se procesan esa vez, y hay que esperar a la corrida siguiente (`today's plan/hallazgos-auditoria-final.md`, tema 10). Mismo efecto si `Call 'Cancelar turno'` (nodo 05) no devuelve ítem (ver esa nota).

- **Salidas**: `{ id }` si se marcó `vencida`; nada si la guarda de carrera cortó → `Call 'Cancelar turno'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (output 1, loop).
  - Nodo(s) siguiente(s): `Call 'Cancelar turno'`.

- **Manejo de errores (configuración)**: N/A. Sin `alwaysOutputData` — con 0 filas este nodo no corre y `Call 'Cancelar turno'` no llega a ejecutarse. Que la guarda de carrera corte es comportamiento deseado (a diferencia del patrón "sub-workflow sin respuesta": acá el 0-filas es la guarda funcionando, no un bug); lo que **no** es deseado es el efecto colateral — al no volver nada a `Loop Over Items`, toda la corrida termina ahí, no solo el ítem con la guarda activada.

- **Notas / gotchas**:
  - Verificación 3 (`renegociacion-vencida.md`, "## Verificación") prueba justo este camino: marcar la fila `resuelta` a mano entre el `SELECT` y el barrido, y confirmar que este `UPDATE` no toca nada.
  - **La corrida entera corta, no solo esa rama**: si este `UPDATE` afecta 0
    filas, o si `Call 'Cancelar turno'` (nodo 05) no devuelve ítem (por
    ejemplo porque el turno ya no está `confirmado`, tema 1 de
    `hallazgos-documentacion.md`), no vuelve nada a `Loop Over Items` y las
    renegociaciones siguientes de esa corrida quedan sin procesar hasta la
    hora siguiente. Sin aviso de error propio (tema 12 de
    `hallazgos-auditoria-final.md`). Ver
    `today's plan/hallazgos-auditoria-final.md`, tema 10.

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
  - 2026-09-25 (L9b): aclarado que con 0 ítems (acá o en `Call 'Cancelar
    turno'`) termina toda la corrida, no solo la rama de ese ítem.
