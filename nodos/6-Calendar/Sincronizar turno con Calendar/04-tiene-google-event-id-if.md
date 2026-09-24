# Nodo 04: ¿tiene google_event_id?

- **ID en n8n**: `181945ab-b4ef-4bd6-8b75-8f954cf9b796`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿tiene google_event_id?
- **Grupo funcional**: sincronización con Google Calendar — rama de borrado
- **Estado**: Productivo

- **Descripción**:
  Dentro de la rama de turno cancelado, decide si hace falta borrar un
  evento real de Calendar o si el turno nunca llegó a tener uno.

- **Rol en el sistema**:
  Evita un `DELETE` innecesario (y su posible error 404) contra la API de
  Google Calendar cuando el turno se canceló antes de sincronizarse nunca
  (por ejemplo, un turno que quedó en `estado = 'error'` de sync y después
  se cancela).

- **Credenciales**: N/A.

- **Entradas**: `{ google_event_id, ... }`. Viene de: `¿estado =
  'cancelado'?` (rama true).

- **Parámetros técnicos**:
  - Condición única: `{{ $json.google_event_id }}` `notEmpty` (string,
    single value, case sensitive, type validation strict).

- **Expresiones clave**:
  - `{{ $json.google_event_id }}`.

- **Comportamiento**: si `google_event_id` no está vacío, va a borrar el
  evento. Si está vacío/null, no hay nada que borrar.

- **Salidas**: sin transformar el ítem, solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿estado = 'cancelado'?` (rama true).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `google_event_id` no vacío | `Borrar turno en Google Calendar` |
    | Output 1 (false) | `google_event_id` vacío | `Marcar sync exitosa2` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
