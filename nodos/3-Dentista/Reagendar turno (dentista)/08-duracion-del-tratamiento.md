# Nodo 08: Duración del tratamiento (Reagendar turno (dentista))

- **ID en n8n**: `54fad379-e967-4ec0-a377-33260bf25302`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Duración del tratamiento
- **Grupo funcional**: Cálculo de la nueva hora de fin del turno
- **Estado**: Productivo.

- **Descripción**:
  Trae la duración en minutos del tratamiento del turno que se está
  moviendo, para poder calcular `nueva_hora_fin`.

- **Rol en el sistema**:
  El turno original guarda `hora_inicio`/`hora_fin`; al reagendar solo se
  pide `nueva_hora_inicio`, así que hace falta la duración del tratamiento
  para calcular a qué hora termina el turno en su nueva fecha.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ ocupado: false }` (rama false de `If: ¿Slot libre?`). Viene de: `If: ¿Slot libre?`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Query: `SELECT duracion_minutos FROM tratamientos WHERE id = $1`.
  - Query Replacement: `={{ [$('Traer turno').item.json.tratamiento_id] }}`.

- **Expresiones clave**:
  - `$('Traer turno').item.json.tratamiento_id` → traído por `Traer turno`
    al inicio del workflow (columna agregada respecto a "Cancelar turno
    (dentista)", que no la necesita).

- **Comportamiento**: Devuelve la duración del tratamiento del turno.

- **Salidas**: `{ duracion_minutos: number }`. Va a: `Calcular nueva_hora_fin`.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿Slot libre?` (rama false, "libre").
  - Nodo(s) siguiente(s): `Calcular nueva_hora_fin`.

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt 2026-09-16T22:54:36.622Z); renumerada de 28 a 08; sin cambios de contenido.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.
