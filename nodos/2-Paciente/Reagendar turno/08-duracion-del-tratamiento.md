# Nodo 08: Duración del tratamiento

- **ID en n8n**: `dcb89bd7-86ec-424c-b4f6-41fe2f161c98`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Duración del tratamiento
- **Grupo funcional**: Cálculo y persistencia del nuevo horario
- **Estado**: Productivo

- **Descripción**:
  Trae `duracion_minutos` del tratamiento del turno original, necesario
  para calcular la nueva `hora_fin` al mover el turno.

- **Rol en el sistema**:
  El tratamiento no cambia al reagendar (solo fecha/hora), así que se
  reutiliza el `tratamiento_id` traído por `Traer turno` para mantener la
  misma duración.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `tratamiento_id` (de `Traer turno`).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query: `SELECT duracion_minutos FROM tratamientos WHERE id = $1`
  - Query Replacement: `={{ [$('Traer turno').item.json.tratamiento_id] }}`

- **Expresiones clave**:
  - `$('Traer turno').item.json.tratamiento_id` → `$1`

- **Comportamiento**:
  Consulta simple de una sola fila.

- **Salidas**:
  - `{ duracion_minutos }`.
  - Va a `Calcular nueva_hora_fin`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Slot libre?` (rama false)
  - Nodo(s) siguiente(s): `Calcular nueva_hora_fin`

- **Manejo de errores (configuración)**:
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `onError`: no configurado; `alwaysOutputData`: no configurado.

- **Notas / gotchas**:
  Mismo nombre de nodo que en "Agendar turno" y "Consultar disponibilidad",
  pero acá lee `tratamiento_id` desde `Traer turno` (turno existente) en
  vez de desde el trigger, porque el tratamiento no es un input de este
  flujo.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`; sin cambios de contenido.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); parámetros sin cambios; completado el bloque de manejo de errores (reintento, que ya estaba en n8n).
