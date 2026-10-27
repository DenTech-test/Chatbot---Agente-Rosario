# Nodo 15: Duración del tratamiento (Agendar turno (dentista))

- **ID en n8n**: `a14ca25e-b826-46e2-aa5b-253c33a4e763`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Duración del tratamiento
- **Grupo funcional**: Cálculo de `hora_fin`
- **Estado**: Productivo.

- **Descripción**:
  Trae la duración en minutos y el nombre del tratamiento pedido.

- **Rol en el sistema**:
  El trigger solo recibe `hora_inicio`; hace falta la duración del
  tratamiento para calcular `hora_fin` antes de insertar el turno.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ tratamiento_id }` (del trigger, vía `¿existe turno error
  previo?` rama false). Viene de: `¿existe turno error previo?`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Query: `SELECT duracion_minutos, nombre FROM tratamientos WHERE id = $1`.
  - Query Replacement: `={{$('Agendar turno').item.json.tratamiento_id}}`.

- **Expresiones clave**:
  - `$('Agendar turno').item.json.tratamiento_id` → referencia directa al trigger.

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
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-06 (tanda 1): `alwaysOutputData: true` y conexión a `¿Tratamiento existe?`; SQL sin cambios. Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
  - 2026-10-26: cotejado con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:27:52.226Z`.
