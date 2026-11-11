# Nodo 08: Preparar id para sync

- **ID en n8n**: `dfc3a229-f411-46e3-9da4-a8adcf2e265b`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.4)
- **Nombre visible**: Preparar id para sync
- **Grupo funcional**: Deduplicación de reintentos — punto de fusión
- **Estado**: Productivo.

- **Descripción**:
  Punto de fusión entre la ruta de "fila nueva insertada" y la de "fila
  `error` reutilizada", antes de llamar al sub-workflow de sincronización con
  Calendar.

- **Rol en el sistema**:
  El nodo `Marcar turno con error de sync` (más adelante) referencia este
  punto de fusión, no `Insertar turno` directamente — así no importa por qué
  rama vino el turno. Ver `today's plan/corrección de duplicados en db.md`,
  decisión 4. `Send a text message` (nodo 14) también toma el id de este nodo
  (`{{ $('Preparar id para sync').item.json.id }}`, verificado contra n8n el 2026-11-11; antes
  referenciaba `Insertar turno` directo) — ver su nota, "Notas / gotchas".

- **Credenciales**: N/A.

- **Entradas**:
  - `id` — viene de `Reactiva turno existente` o de `Insertar turno`.

- **Parámetros técnicos**:
  - Assignment: `id` (Number) = `{{ $json.id }}`.

- **Expresiones clave**:
  - `{{ $json.id }}` → id del turno, reactivado o recién insertado.

- **Comportamiento**: Normaliza el campo `id` a un único nombre/tipo.

- **Salidas**: `{ id: number }`. Va a: `Call 'Sincronizar turno con Calendar'`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Reactiva turno existente`, `Insertar turno`.
  - Nodo(s) siguiente(s): `Call 'Sincronizar turno con Calendar'`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Idéntico en lógica al nodo homónimo de "Agendar turno" (paciente).

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
