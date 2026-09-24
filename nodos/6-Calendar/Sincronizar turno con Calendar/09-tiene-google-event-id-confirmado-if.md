# Nodo 09: ¿tiene google_event_id? (confirmado)

- **ID en n8n**: `e6b6d72e-43e9-408a-9e62-49c0a40b084d`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿tiene google_event_id? (confirmado)
- **Grupo funcional**: sincronización con Google Calendar — rama de crear/actualizar
- **Estado**: Productivo

- **Descripción**:
  Dentro de la rama de turno no cancelado, decide si hay que actualizar un
  evento existente o crear uno nuevo.

- **Rol en el sistema**:
  Homólogo de `¿tiene google_event_id?` (nodo 04) pero para la rama
  contraria: en vez de decidir si hay algo que borrar, decide si hay algo
  que actualizar. El nombre visible incluye "(confirmado)" para
  distinguirlo del otro If homónimo en el canvas de n8n.

- **Credenciales**: N/A.

- **Entradas**: `{ google_event_id, ... }`. Viene de: `¿estado =
  'cancelado'?` (rama false).

- **Parámetros técnicos**:
  - Condición única: `{{ $json.google_event_id }}` `notEmpty` (string,
    single value, case sensitive, type validation strict) — misma
    condición que el nodo 04, aplicada sobre la rama contraria.

- **Expresiones clave**:
  - `{{ $json.google_event_id }}`.

- **Comportamiento**: si `google_event_id` no está vacío, intenta
  actualizar el evento existente. Si está vacío, va directo a crear uno
  nuevo.

- **Salidas**: sin transformar el ítem, solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿estado = 'cancelado'?` (rama false).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `google_event_id` no vacío | `Actualizar evento` |
    | Output 1 (false) | `google_event_id` vacío | `Buscar nombre del paciente` |

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  La rama false (crear evento nuevo) converge en `Buscar nombre del
  paciente` — el mismo nodo al que también cae `Actualizar evento` cuando
  el `PATCH` falla (ver `10-actualizar-evento.md`). Un turno sin evento
  previo y un turno cuya actualización falló terminan en el mismo camino:
  "crear un evento nuevo desde cero".

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
