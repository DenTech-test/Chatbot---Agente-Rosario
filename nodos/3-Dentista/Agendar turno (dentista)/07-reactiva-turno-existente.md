# Nodo 07: Reactiva turno existente

- **ID en n8n**: `8291d96a-cb20-483b-9a10-11bfc71e7997`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Reactiva turno existente (sin "r" final — nombre real del nodo en n8n, se copia tal cual)
- **Grupo funcional**: Deduplicación de reintentos — reactivación
- **Estado**: Productivo.

- **Descripción**:
  Marca la fila `error` encontrada como `confirmado`, reutilizándola en vez
  de insertar un turno nuevo.

- **Rol en el sistema**:
  Evita filas duplicadas: si el dentista pide reintentar un agendado que
  falló antes por un problema de sincronización, este nodo reactiva la fila
  vieja en vez de crear una nueva.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ id }`. Viene de: `¿existe turno error previo?` (rama true).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - `operation`: `executeQuery`.
  - Query completa:

```sql
UPDATE turnos SET estado = 'confirmado', modificado_por = 'dentista' WHERE id = $1 RETURNING id
```

  - `options.queryReplacement`:

```
={{ $json.id }}
```

- **Expresiones clave**:
  - `{{ $json.id }}` → id de la fila `error` encontrada por `Buscar turno
    error existente`.

- **Comportamiento**: Reactiva la fila y devuelve su `id`.

- **Salidas**: `{ id: number }`. Va a: `Preparar id para sync`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿existe turno error previo?` (rama true).
  - Nodo(s) siguiente(s): `Preparar id para sync`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - `modificado_por = 'dentista'`: atribuye el reintento de agendado a quien lo pidió (dentista).
  No recalcula el horario: conserva la fecha/hora de la fila reutilizada.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:27:52.226Z`.
