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
  - Query: `UPDATE turnos SET estado = 'confirmado' WHERE id = $1 RETURNING id`.
  - Query Replacement: `={{ $json.id }}`.

- **Expresiones clave**:
  - `{{ $json.id }}` → id de la fila `error` encontrada por `Buscar turno
    error existente`.

- **Comportamiento**: Reactiva la fila y devuelve su `id`.

- **Salidas**: `{ id: number }`. Va a: `Preparar id para sync`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿existe turno error previo?` (rama true).
  - Nodo(s) siguiente(s): `Preparar id para sync`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Idéntico en lógica al nodo homónimo de "Agendar turno"
  (paciente) — no recalcula `hora_fin` ni ningún otro campo, solo cambia
  `estado`; el turno queda con los datos de fecha/hora que tenía cuando se
  insertó en error.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
