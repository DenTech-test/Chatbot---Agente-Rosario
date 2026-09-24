# Nodo 08: Preparar id para sync

- **ID en n8n**: `b2c5fa18-7448-4a7c-887a-a9b3751b39a6`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Preparar id para sync
- **Grupo funcional**: Deduplicación de reintentos (fix de duplicados) — punto de fusión
- **Estado**: Productivo

- **Descripción**:
  Punto de fusión entre la ruta de "fila nueva insertada" y la ruta de
  "fila `error` reutilizada", antes de llamar al sub-workflow de
  sincronización con Calendar.

- **Rol en el sistema**:
  El nodo `Marcar turno con error de sync` (más adelante en el flujo)
  necesita el `id` del turno sin importar qué rama se disparó. Antes del
  fix de duplicados, ese nodo referenciaba `Insertar turno` por nombre; si
  el camino real era por la fila reutilizada, esa referencia se rompía
  (`Insertar turno` nunca corría). Este nodo da un punto estable al que
  referenciar. Ver `today's plan/corrección de duplicados en db.md`,
  decisión 4.

- **Credenciales**:
  N/A

- **Entradas**:
  - `id` — viene de `Reactiva turno existente` o de `Insertar turno`
    (las dos rutas confluyen acá).

- **Parámetros técnicos**:
  - Assignment: `id` (Number) = `{{ $json.id }}`

- **Expresiones clave**:
  - `{{ $json.id }}` → id del turno, sea el reactivado o el recién
    insertado.

- **Comportamiento**:
  Normaliza el campo `id` a un único nombre y tipo, sin importar de qué
  rama viene el item.

- **Salidas**:
  - `{ id: number }`
  - Va a `Call 'Sincronizar turno con Calendar'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Reactiva turno existente`, `Insertar turno`
  - Nodo(s) siguiente(s): `Call 'Sincronizar turno con Calendar'`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  Es el nodo que resuelve el gotcha descripto en su propio plan de origen:
  sin este punto de fusión, `Marcar turno con error de sync` (nodo 12)
  rompería su referencia `$('Insertar turno')` cuando el turno viene de la
  rama de reactivación en vez de la de inserción.

- **Historial de cambios**:
  - 2026-08-23 (aprox.): nodo creado como parte del fix de duplicados.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
