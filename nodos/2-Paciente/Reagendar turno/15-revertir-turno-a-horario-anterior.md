# Nodo 15: Revertir turno a horario anterior

- **ID en n8n**: `84d9eb3c-ce29-486e-b40a-ceef1f0bfce3`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revertir turno a horario anterior
- **Grupo funcional**: Sincronización con Google Calendar — manejo de error
- **Estado**: Productivo

- **Descripción**:
  Si falló la sincronización con Calendar, vuelve a dejar el turno con la
  fecha/hora que tenía antes de este intento de reagendo.

- **Rol en el sistema**:
  Evita que el turno quede reagendado en base de datos pero desincronizado
  del evento real de Google Calendar — a diferencia de "Agendar turno"
  (donde el turno es nuevo y se marca `error`), acá el turno ya existía
  confirmado, así que la reversión es la respuesta correcta.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `fecha`, `hora_inicio`, `hora_fin`, `id` (del turno) — vienen de
    `Traer turno` (los valores originales, leídos antes de actualizar).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - `operation`: `executeQuery`.
  - Query completa:

```sql
UPDATE turnos
SET fecha = $1, hora_inicio = $2, hora_fin = $3, modificado_por = 'sistema'
WHERE id = $4
```

  - `options.queryReplacement`:

```
={{ [$('Traer turno').item.json.fecha, $('Traer turno').item.json.hora_inicio, $('Traer turno').item.json.hora_fin, $('Traer turno').item.json.id] }}
```

- **Expresiones clave**:
  - `$('Traer turno').item.json.fecha` / `.hora_inicio` / `.hora_fin` /
    `.id` → los valores que tenía el turno **antes** de `Actualizar turno`
    (nodo 10), leídos por `Traer turno` al principio del flujo.

- **Comportamiento**:
  Update simple que deshace el cambio de `Actualizar turno` sobre la misma
  fila.

- **Salidas**:
  - Confirmación del update.
  - Va a `Responder error de sincronización`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama false)
  - Nodo(s) siguiente(s): `Responder error de sincronización`

- **Manejo de errores (configuración)**:
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `onError`: no configurado; `alwaysOutputData`: no configurado.

- **Notas / gotchas**:
  - `modificado_por = 'sistema'`: deshacer un cambio tras fallar Calendar es una compensación automática; permite distinguirla de una reprogramación pedida por el paciente o el dentista.
  Depende de que `Traer turno` (nodo 02) haya traído `id`, `fecha`,
  `hora_inicio` y `hora_fin` del turno **antes** de tocarlo — si esos
  campos no vinieran cargados ahí, esta reversión no tendría a qué volver.

- **Historial de cambios**:
  - Fecha no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow (mecanismo que no existía en la versión
    archivada del flujo).
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); parámetros sin cambios; completado el bloque de manejo de errores (reintento, que ya estaba en n8n).
