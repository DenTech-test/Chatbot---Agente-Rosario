# Nodo 05: Buscar turno error existente

- **ID en n8n**: `0aac7c7d-ae9b-41bc-87d3-f1a25749d0e1`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Buscar turno error existente
- **Grupo funcional**: Deduplicación de reintentos (fix de duplicados)
- **Estado**: Productivo.

- **Descripción**:
  Busca si ya existe un intento fallido anterior (`estado = 'error'`) con
  exactamente las mismas características del turno que el dentista está por
  agendar (mismo cliente, dentista, tratamiento, fecha y hora).

- **Rol en el sistema**:
  Mismo rol que su equivalente en "Agendar turno" (paciente): evita turnos
  duplicados cuando se reintenta agendar después de una falla de
  sincronización con Calendar. Ver
  `today's plan/corrección de duplicados en db.md` (decisiones 1 y 3).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ cliente_id, dentista_id, tratamiento_id, fecha, hora_inicio }`. Viene
    de: `¿Slot libre?` (rama false).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - `alwaysOutputData`: `true` (tiene que pasar un ítem, aunque vacío, al `If`
    siguiente).
  - Query:
    ```sql
    SELECT id FROM turnos
    WHERE cliente_id = $1
      AND dentista_id = $2
      AND tratamiento_id = $3
      AND fecha = $4
      AND hora_inicio = $5
      AND estado = 'error'
    ORDER BY created_at DESC
    LIMIT 1
    ```
  - Query Replacement (una sola expresión que devuelve una lista): `={{ [$('Agendar turno').item.json.cliente_id, $('Agendar turno').item.json.dentista_id, $('Agendar turno').item.json.tratamiento_id, $('Agendar turno').item.json.fecha, $('Agendar turno').item.json.hora_inicio] }}`.

- **Expresiones clave**:
  - `$('Agendar turno').item.json.<campo>` → los 5 parámetros, tomados del trigger.

- **Comportamiento**: Si encuentra una fila `error` con las mismas
  características, devuelve su `id`. Si no, devuelve un ítem vacío gracias a
  `alwaysOutputData`.

- **Salidas**: `{ id: number }` o `{}`. Va a: `¿existe turno error previo?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Slot libre?` (rama false).
  - Nodo(s) siguiente(s): `¿existe turno error previo?`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: `true`.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**: Idéntico en lógica al nodo homónimo de "Agendar turno"
  (paciente) — mismo fix de deduplicación, clonado tal cual.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:27:52.226Z`.
