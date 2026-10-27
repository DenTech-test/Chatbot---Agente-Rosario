# Nodo 06: Buscar calendario del dentista (Bloquear horario)

- **ID en n8n**: `18b9fb1b-7117-4293-bb9e-e0414e452f92`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Buscar calendario del dentista
- **Grupo funcional**: Reflejo de bloqueos en Google Calendar (decisión 9 de `asesor-dentista.md`)
- **Estado**: Productivo, probado el 2026-08-11.

- **Descripción**:
  Trae el `google_calendar_id` del dentista dueño del bloqueo, para saber en
  qué calendario de Google crear el evento.

- **Rol en el sistema**:
  Mismo patrón que el nodo homónimo de "Agendar turno" (`mzjO31ZGj9opz0d4`)
  — necesario porque la API de Google Calendar necesita el id del calendario
  específico del dentista (cada dentista tiene el suyo), no un calendario
  genérico de la clínica.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:
  - `{ id, dentista_id, fecha, hora_inicio, hora_fin, motivo }` — una fila por día del bloqueo.
  - Viene de: `Insertar bloqueo`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Query: `SELECT google_calendar_id FROM clientes WHERE id = $1`.
  - Query Replacement: `={{ $json.dentista_id }}`.

- **Expresiones clave**:
  - `{{ $json.dentista_id }}` → `dentista_id` de la fila actual (todas las
    filas del mismo bloqueo comparten el mismo `dentista_id`).

- **Comportamiento**: n8n ejecuta este nodo una vez por cada item que le
  llega — si "Insertar bloqueo" devolvió 5 filas (bloqueo de 5 días), esta
  query corre 5 veces con el mismo resultado.

- **Salidas**: `{ google_calendar_id: string }` por fila. Va a: `Crear
  evento bloque en google calendar`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Insertar bloqueo`.
  - Nodo(s) siguiente(s): `Crear evento bloque en google calendar`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - Correr la misma consulta N veces (una por día del rango) es redundante
    pero trivial en costo (tabla `clientes`, 8 filas) — se prefirió a
    sincronizar un `Merge` entre un lado de 1 item (el lookup) y otro de N
    items (las filas del bloqueo), que agrega complejidad sin necesidad real
    (mismo razonamiento documentado en `asesor-dentista-proceso.md`,
    sección "2026-08-11 — Decisión 9").

- **Historial de cambios**:
  - 2026-08-11: nodo creado como parte de la extensión "bloqueos visibles en
    Google Calendar", probado con un bloqueo real de 4 días (17 al 20/08).
  - 2026-09-24 (L5): nota revisada, renumerada de 12 a 06. Verificado contra
    n8n (updatedAt 2026-09-11T23:19:35.699Z): query, credencial y conexiones
    sin cambios — sigue recibiendo un ítem por tramo/día de "Insertar
    bloqueo" (rediseñado, ver `05-insertar-bloqueo.md`), el shape de entrada
    no cambió para este nodo.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:29:28.909Z`.
