# Nodo 15: Duración del tratamiento

- **ID en n8n**: `3fee5b00-adda-433e-b66c-1de485fed44d`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Duración del tratamiento
- **Grupo funcional**: Cálculo de horario del turno
- **Estado**: Productivo

- **Descripción**:
  Trae la duración en minutos y el nombre del tratamiento solicitado.

- **Rol en el sistema**:
  La duración es necesaria para calcular `hora_fin` del turno.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - `tratamiento_id` — viene de `Agendar turno` (trigger), llegando por la
    rama "no existe turno error previo" de `¿existe turno error previo?`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query
  - Query: `SELECT duracion_minutos, nombre FROM tratamientos WHERE id = $1`
  - Query Replacement: `={{$('Agendar turno').item.json.tratamiento_id}}`

- **Expresiones clave**:
  - `{{$('Agendar turno').item.json.tratamiento_id}}` → id del tratamiento,
    tomado del trigger original.

- **Comportamiento**: Devuelve `{ duracion_minutos, nombre }`; con 0 filas emite `{}`
  por `alwaysOutputData: true`. `¿Tratamiento existe?` comprueba la duración.

- **Salidas**: `{ duracion_minutos: number, nombre: string }` o `{}`.
  Va a `¿Tratamiento existe?` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿existe turno error previo?` (Output 1, false).
  - Nodo(s) siguiente(s): `¿Tratamiento existe?` (Output 0).

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: `true`.
  - `maxTries`: `3`.
  - `waitBetweenTries`: `3000`.
  - `alwaysOutputData`: `true`.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**:
  - Un tratamiento inexistente termina en `Responder tratamiento no encontrado`,
    con `disponible: false` y `motivo: "tratamiento_no_encontrado"`.
  - En ese caso no se calcula `hora_fin`, no se inserta un turno y no se llama a Calendar.
  - La guarda se aplica en la ruta de inserción; la reactivación de un turno previo usa su propia ruta.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial (bajo el bloque directo, previo al
    fix de duplicados).
  - 2026-08-23 (aprox.): su nodo anterior pasó a ser `¿existe turno error
    previo?` (antes era `¿Slot libre?` directo) por el fix de duplicados.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; actualizada la conexión de
    entrada.
  - 2026-10-06 (tanda 1): `alwaysOutputData: true` y conexión a `¿Tratamiento existe?`; SQL sin cambios. Verificado contra la versión publicada
    `8ab19472-3cc1-48eb-a8bd-fc61981d2eea` (updatedAt 2026-10-06T22:18:23.328Z).
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T23:57:13.094Z`.
