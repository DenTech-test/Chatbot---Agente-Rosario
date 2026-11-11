# Nodo 05: Buscar turno error existente

- **ID en n8n**: `5b62475b-6f7f-4eeb-b96d-714df4685bcd`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Buscar turno error existente
- **Grupo funcional**: Deduplicación de reintentos (fix de duplicados)
- **Estado**: Productivo

- **Descripción**:
  Busca si ya existe un intento fallido anterior (`estado = 'error'`) con
  exactamente las mismas características del turno que se está por
  agendar (mismo cliente, dentista, tratamiento, fecha y hora).

- **Rol en el sistema**:
  Evita turnos duplicados cuando el paciente le pide al bot que reintente
  agendar después de que un intento anterior quedó en `error` por una
  falla de sincronización con Calendar. Ver
  `today's plan/corrección de duplicados en db.md` (decisiones 1 y 3).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `cliente_id`, `dentista_id`, `tratamiento_id`, `fecha`, `hora_inicio` —
    vienen de `Agendar turno` (trigger).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - `alwaysOutputData`: `true` (tiene que pasar un item, aunque vacío, al
    `IF` siguiente — si no, cortaría la ejecución en vez de seguir por la
    rama "no existe").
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
  - Query Replacement (lista de 5 valores, `$1` a `$5`):
    ```
    ={{ [$('Agendar turno').item.json.cliente_id, $('Agendar turno').item.json.dentista_id, $('Agendar turno').item.json.tratamiento_id, $('Agendar turno').item.json.fecha, $('Agendar turno').item.json.hora_inicio] }}
    ```

- **Expresiones clave**:
  - `$('Agendar turno').item.json.<campo>` → los 5 parámetros posicionales,
    tomados del trigger original.

- **Comportamiento**:
  Si encuentra una fila `error` con las mismas características, devuelve
  su `id` (el más reciente, por `created_at DESC`). Si no encuentra
  ninguna, devuelve un item vacío gracias a `alwaysOutputData`.

- **Salidas**:
  - `{ id: number }` o `{}` (sin `id`).
  - Va a `¿existe turno error previo?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Slot libre?` (rama false)
  - Nodo(s) siguiente(s): `¿existe turno error previo?`

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: `true`.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  Nodo agregado por el fix de deduplicación (`today's plan/corrección de
  duplicados en db.md`, aplicado). Antes de este fix, `¿Slot libre?`
  (rama false) iba directo a `Duración del tratamiento`, y cada reintento
  del paciente insertaba una fila nueva — se confirmaron en producción 16
  turnos `error` duplicados para `cliente_id=13` antes del fix.

- **Historial de cambios**:
  - 2026-08-23 (aprox.): nodo creado como parte del fix de duplicados
    (fecha exacta no registrada en el proyecto; `updatedAt` del workflow es
    2026-08-23T17:03:30).
  - 2026-09-24: Nota creada — el nodo no tenía nota individual, solo el
    plan `today's plan/corrección de duplicados en db.md` que lo definía
    como pendiente de armar. Verificado contra n8n: el fix está aplicado.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T23:57:13.094Z`.
  - 2026-11-11: cotejado con n8n-nativo (versión `1a17130e-644e-4dce-b275-ae81dacc5f9c`, `updatedAt` `2026-11-01T18:33:59.603Z`, publicado = borrador); el `queryReplacement` figuraba como cinco expresiones separadas por coma y en n8n es una lista `{ [ ... ] }` (mismos cinco valores, mismo orden). Query y conexiones sin cambios.
