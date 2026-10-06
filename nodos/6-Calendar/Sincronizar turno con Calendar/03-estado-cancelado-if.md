# Nodo 03: ¿estado = 'cancelado'?

- **ID en n8n**: `b99c2822-acea-4faa-b87a-cf26e081e021`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿estado = 'cancelado'?
- **Grupo funcional**: sincronización con Google Calendar
- **Estado**: Productivo

- **Descripción**:
  Primera bifurcación del sub-workflow: decide si la operación que
  corresponde en Calendar es borrar un evento (turno cancelado) o
  crear/actualizar uno (turno confirmado).

- **Rol en el sistema**:
  Es el punto donde el sub-workflow decide "modo borrado" vs. "modo
  crear/actualizar" — el resto del flujo está organizado como dos
  subárboles independientes colgando de esta condición.

- **Credenciales**: N/A.

- **Entradas**: `{ estado, ... }`. Viene de: `¿Turno encontrado?` (Output 0, true).

- **Parámetros técnicos**:
  - Condición única: `{{ $json.estado }}` `equals` `cancelado` (string,
    case sensitive, type validation strict).

- **Expresiones clave**:
  - `{{ $json.estado }}`.

- **Comportamiento**: si `estado == 'cancelado'`, va por la rama de
  borrado; en cualquier otro caso (`confirmado`, `error`, etc.), va por la
  rama de crear/actualizar.

- **Salidas**: sin transformar el ítem, solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Turno encontrado?` (Output 0, true).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `estado == 'cancelado'` | `¿tiene google_event_id?` |
    | Output 1 (false) | `estado != 'cancelado'` | `¿tiene google_event_id? (confirmado)` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  El nombre de la rama `false` ("confirmado") es una simplificación del
  canvas — en la práctica cubre cualquier `estado` distinto de
  `'cancelado'` (incluido `'error'`, que usa "Agendar turno" para turnos
  con sync fallida, ver `nodos/2-Paciente/Agendar turno/12-marcar-turno-con-error-de-sync.md`).
  Este sub-workflow no distingue ese caso — trata un turno en `'error'`
  igual que uno `'confirmado'`.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
  - 2026-10-06 (tanda 1): La entrada ahora viene de la rama true de `¿Turno encontrado?`. Verificado contra la versión publicada
    `34736c88-4847-4c4e-8d81-5c52860ab4d7` (updatedAt 2026-10-06T22:18:22.282Z).
