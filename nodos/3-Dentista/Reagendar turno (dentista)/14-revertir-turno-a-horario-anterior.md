# Nodo 14: Revertir turno a horario anterior

- **ID en n8n**: `97057883-1172-42a8-8a07-9603c1e2836b`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Revertir turno a horario anterior
- **Grupo funcional**: Manejo de error de sincronización — reversión
- **Estado**: Productivo.

- **Descripción**:
  Deshace el cambio en `turnos` (vuelve a la fecha/hora original) si la
  sincronización con Calendar falló.

- **Rol en el sistema**:
  `Actualizar turno` ya escribió la nueva fecha/hora antes de sincronizar —
  si Calendar falla, el turno quedaría "movido" en base pero no en el
  calendario visual del dentista. Este nodo lo revierte para que ambas
  fuentes sigan de acuerdo.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: ítem de `¿Sync exitosa?` (rama false).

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
  - `$('Traer turno').item.json.fecha` / `.hora_inicio` / `.hora_fin` / `.id`
    → los valores **originales** del turno, tal como los trajo `Traer turno`
    al principio del flujo (antes de `Actualizar turno`).

- **Comportamiento**: Reescribe `fecha`, `hora_inicio`, `hora_fin` con los
  valores previos al intento de reagendado.

- **Salidas**: `{ success: true }`. Va a: `Responder error de sincronización`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama false).
  - Nodo(s) siguiente(s): `Responder error de sincronización`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - `modificado_por = 'sistema'`: deshacer un cambio tras fallar Calendar es una compensación automática; permite distinguirla de una reprogramación pedida por el paciente o el dentista.
  - Como "Reagendar turno (dentista)" no invoca "Renegociación de turno"
    (decisión 2 de `notificacion-acciones-dentista.md`), a diferencia de
    "Reagendar turno" (paciente), esta rama de reversión no cierra
    renegociaciones: el cierre (`Cerrar renegociación si corresponde`, nodo 20, `UPDATE renegociaciones_activas SET estado = 'resuelta', updated_at = now() WHERE turno_id = $1 AND estado = 'pendiente'`) corre solo en la rama de éxito.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.
