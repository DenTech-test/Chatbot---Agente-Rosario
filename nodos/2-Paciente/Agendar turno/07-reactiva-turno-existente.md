# Nodo 07: Reactiva turno existente

- **ID en n8n**: `51b05511-cf20-4008-824a-be359bddca01`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Reactiva turno existente
- **Grupo funcional**: Deduplicación de reintentos (fix de duplicados)
- **Estado**: Productivo

- **Descripción**:
  Vuelve a poner en `confirmado` la fila `error` encontrada, para
  reintentar la sincronización con Calendar sobre esa misma fila.

- **Rol en el sistema**:
  Es el paso central del fix de deduplicación: en vez de crear una fila
  nueva, reutiliza la existente.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `id` — viene de `¿existe turno error previo?` (rama true, que a su vez
    viene de `Buscar turno error existente`).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - `operation`: `executeQuery`.
  - Query completa:

```sql
UPDATE turnos SET estado = 'confirmado', modificado_por = 'paciente' WHERE id = $1 RETURNING id
```

  - `options.queryReplacement`:

```
={{ $json.id }}
```

- **Expresiones clave**:
  - `{{ $json.id }}` → id de la fila `error` a reactivar.

- **Comportamiento**:
  Cambia `estado` de `error` a `confirmado` sobre la fila existente y
  devuelve su `id`.

- **Salidas**:
  - `{ id: number }` (el mismo id de la fila reactivada).
  - Va a `Preparar id para sync`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿existe turno error previo?` (rama true)
  - Nodo(s) siguiente(s): `Preparar id para sync`

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - `modificado_por = 'paciente'`: atribuye el reintento de agendado a quien lo pidió (paciente).
  El plan `today's plan/corrección de duplicados en db.md` nombra este
  nodo como `Reactivar turno existente` (con "r" final); el nombre real en
  n8n es `Reactiva turno existente` — se documenta el nombre real.
  Solo cambia `estado` y `modificado_por`; no toca `google_event_id`: la fila conserva
  cualquier `google_event_id` que ya tuviera de un intento anterior (ver
  nota del sub-workflow "Sincronizar turno con Calendar", que decide
  `PATCH` vs `POST` según si ese campo ya viene cargado).

- **Historial de cambios**:
  - 2026-08-23 (aprox.): nodo creado como parte del fix de duplicados.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T23:57:13.094Z`.
