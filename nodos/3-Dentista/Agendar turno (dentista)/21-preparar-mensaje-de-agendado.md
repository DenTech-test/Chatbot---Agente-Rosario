# Nodo 21: Preparar mensaje de agendado

- **ID en n8n**: `ed41130c-c73a-481c-8e78-7107cba6f2cc`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.5)
- **Nombre visible**: Preparar mensaje de agendado
- **Grupo funcional**: Aviso al paciente — armado del mensaje
- **Estado**: Productivo.

- **Descripción**:
  Calcula una sola vez el texto del aviso y la conversación destino, para que
  el envío y el guardado en historial referencien exactamente lo mismo.

- **Rol en el sistema**:
  Mismo patrón que `Preparar mensaje de cierre` en "Vencer renegociaciones":
  evita recalcular (y potencialmente desincronizar) el texto entre el nodo
  que lo envía y el que lo guarda en `mensajes_historial`.

- **Credenciales**: N/A.

- **Entradas**: `{ payload: [...] }`. Viene de: `Buscar conversación vigente (agendar dentista)`.

- **Parámetros técnicos**:
  - `Include Other Fields`: On.
  - Assignments:

    | Nombre | Tipo | Valor |
    |---|---|---|
    | `conversationId` | Number | `={{ $json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id }}` |
    | `mensajeAgendado` | String | `=Hola {{ $('Traer datos de contacto').item.json.nombre_paciente }}, {{ $('Traer datos de contacto').item.json.nombre_dentista }} te agendó un turno para el {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Agendar turno').item.json.fecha) }} a las {{ String($('Agendar turno').item.json.hora_inicio).slice(0, 5) }}. Cualquier cosa, escribinos por acá.` |

- **Expresiones clave**:
  - `payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id` →
    conversación más reciente del contacto.
  - `(f => { ... timeZone: 'UTC' ... })($('Agendar turno').item.json.fecha)` →
    fecha en lenguaje natural ("martes 6 de octubre"), leída en UTC (ver gotchas).
  - `String($('Agendar turno').item.json.hora_inicio).slice(0, 5)` → hora `HH:MM` (ej. "11:00").

- **Comportamiento**: Agrega `conversationId` y `mensajeAgendado` al ítem, sin
  descartar el resto de los campos (`Include Other Fields`).

- **Salidas**: `{ conversationId: number, mensajeAgendado: string, ... }`. Va
  a: `Avisar al paciente (agendar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar conversación vigente (agendar dentista)`.
  - Nodo(s) siguiente(s): `Avisar al paciente (agendar dentista)`.

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`; sin `retryOnFail` ni `alwaysOutputData`.
  Una falla continúa por la salida regular: el aviso es secundario y el turno ya
  está agendado y sincronizado. No se transforma la confirmación en error.

- **Notas / gotchas**:
  - **Fecha en lenguaje natural (fecha-en-avisos)**: antes la fecha salía cruda
    (`AAAA-MM-DD`) y la hora con `hs`. Ahora una función auxiliar arma, por
    ejemplo, "martes 6 de octubre" a las "11:00". Decisiones: (1) **lee la
    fecha en UTC (`timeZone: 'UTC'`) sin convertirla a hora de Argentina**: la
    columna `fecha` es un `date` sin hora que n8n entrega como Date a
    medianoche UTC; convertirla a UTC-3 daría el día anterior. (2) **Acepta
    Date o texto `AAAA-MM-DD`**: si es string toma `slice(0, 10)`; si no se
    puede interpretar (`isNaN`), devuelve el valor crudo en vez de romper.
    (3) La hora sale con `String(hora_inicio).slice(0, 5)` (`HH:MM`).
    Ejemplo con datos de prueba: "Hola Juan, Dentista Prueba te agendó un turno para el martes 6 de octubre a las 11:00. Cualquier cosa, escribinos por acá.".

- **Historial de cambios**:
  - 2026-09-12: nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-03 (fecha-en-avisos): texto con fecha en lenguaje natural ("martes 6 de octubre") y hora `HH:MM` sin `hs`; `onError: continueRegularOutput`. Verificado contra n8n (updatedAt 2026-10-03T02:28:37.899Z).
  - 2026-10-06 (tanda 1): Cadena de aviso completa con `onError: continueRegularOutput` (nodos 18-23). Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
