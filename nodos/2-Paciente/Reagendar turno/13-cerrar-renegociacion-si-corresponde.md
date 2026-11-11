# Nodo 13: Cerrar renegociación si corresponde

- **ID en n8n**: `5a3ce20a-8300-4f6b-b496-edb0cbd8ca12`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Cerrar renegociación si corresponde
- **Grupo funcional**: Auto-resolución de renegociación
- **Estado**: Productivo

- **Descripción**:
  Marca como `resuelta` cualquier renegociación `pendiente` del turno que
  se acaba de reagendar.

- **Rol en el sistema**:
  Cierra el círculo de las renegociaciones de forma determinística, sin
  depender de que el `AI Agent` de "Renegociación de turno" se acuerde de
  llamar una tool aparte para cerrar la negociación. De paso, cubre gratis
  el caso de que el paciente reagende ese turno por su cuenta (fuera de la
  negociación) antes de que esta se cierre del otro lado.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `turno_id` (del trigger) — viene de `¿Sync exitosa?` (rama true).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query:
    ```sql
    UPDATE renegociaciones_activas
    SET estado = 'resuelta', updated_at = now()
    WHERE turno_id = $1 AND estado = 'pendiente'
    RETURNING id
    ```
  - Query Replacement: `={{ [$('Reagendar turno').item.json.turno_id] }}`

- **Expresiones clave**:
  - `$('Reagendar turno').item.json.turno_id` → toma el `turno_id` directo
    del trigger de este mismo workflow.

- **Comportamiento**:
  Si no hay ninguna fila `pendiente` para ese `turno_id` (caso normal:
  paciente reagendando por su cuenta sin ninguna renegociación en curso),
  el `UPDATE` no afecta ninguna fila y no pasa nada más — la condición va
  en el propio `WHERE`, sin necesidad de un `If` previo. Con `RETURNING id`
  devuelve el `id` de cada renegociación cerrada, y el nodo tiene
  `alwaysOutputData: true`: con 0 filas emite un ítem vacío (`{}`) en vez de
  cortar el flujo. `Call 'Avisar cambio al dentista'` (nodo 19) lee ese
  resultado (`$('Cerrar renegociación si corresponde').all().some(i =>
  i.json.id)`) para saber si el reagendo cerró una renegociación.

- **Salidas**:
  - `{ id }` de la renegociación cerrada (con `RETURNING id`), o un ítem
    vacío `{}` si no había ninguna `pendiente`.
  - Va a `Call 'Avisar cambio al dentista'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama true)
  - Nodo(s) siguiente(s): `Call 'Avisar cambio al dentista'`

- **Manejo de errores (configuración)**:
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: `true`.
  - `onError`: no configurado.

- **Notas / gotchas**:
  Corre **siempre** que se reagenda un turno con sync exitosa, sin
  importar si vino de un paciente reagendando directo o de "Renegociación
  de turno" (vía `Call 'Reagendar turno'`) — el `WHERE estado =
  'pendiente'` es lo que hace que el efecto sea nulo cuando no corresponde.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (Fase 3 del plan de renegociación),
    `n8n_validate_workflow`: 0 errores, 0 warnings.
  - 2026-08-11: confirmado en producción — `renegociaciones_activas.id=12`
    pasó a `estado='resuelta'` tras el reagendo real del turno `38`.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    renumerada de `26-cerrar-renegociacion-si-corresponde.md` a
    `13-cerrar-renegociacion-si-corresponde.md` (orden real del flujo);
    reformateada al bloque base completo de la plantilla; conexión de
    entrada actualizada (antes "Actualizar evento", nodo eliminado desde;
    hoy `¿Sync exitosa?` rama true).
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: documentado contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador): la query ahora termina en `RETURNING id`, el nodo tiene `alwaysOutputData: true` y su salida va a `Call 'Avisar cambio al dentista'` (nodo 19), ya no directo a `Responder éxito`. Condición y `queryReplacement` sin cambios.
