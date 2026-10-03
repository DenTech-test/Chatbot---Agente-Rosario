# Nodo 20: Preparar mensaje de reagendado

- **ID en n8n**: `c0bee2cd-a86a-4295-99f1-7336cc4e6c2c`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.5)
- **Nombre visible**: Preparar mensaje de reagendado
- **Grupo funcional**: Aviso al paciente — armado del mensaje
- **Estado**: Productivo.

- **Descripción**:
  Calcula una sola vez el texto del aviso de reagendado y la conversación
  destino.

- **Rol en el sistema**:
  El texto invita al paciente a responder si el horario nuevo no le sirve —
  esa respuesta la atiende el "Cerebro del agente" normal, usando el
  `turno_id` existente (decisión 2 de `notificacion-acciones-dentista.md`).

- **Credenciales**: N/A.

- **Entradas**: `{ payload: [...] }`. Viene de: `Buscar conversación vigente (reagendar dentista)`.

- **Parámetros técnicos**:
  - `Include Other Fields`: On.
  - Assignments:

    | Nombre | Tipo | Valor |
    |---|---|---|
    | `conversationId` | Number | `={{ $json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id }}` |
    | `mensajeReagendado` | String | `=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} movió tu turno para el {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Reagendar turno').item.json.nueva_fecha) }} a las {{ String($('Reagendar turno').item.json.nueva_hora_inicio).slice(0, 5) }}. Si por algo ese horario no te sirve, escribinos y lo vemos.` |

- **Expresiones clave**:
  - `payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id` → conversación más reciente.
  - `(f => { ... timeZone: 'UTC' ... })($('Reagendar turno').item.json.nueva_fecha)` → fecha del
    trigger en lenguaje natural ("martes 6 de octubre"), leída en UTC (ver gotchas).
  - `String($('Reagendar turno').item.json.nueva_hora_inicio).slice(0, 5)` → hora `HH:MM`.

- **Comportamiento**: Agrega `conversationId` y `mensajeReagendado` al ítem, sin descartar el resto de los campos.

- **Salidas**: `{ conversationId: number, mensajeReagendado: string, ... }`. Va a: `Avisar al paciente (reagendar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar conversación vigente (reagendar dentista)`.
  - Nodo(s) siguiente(s): `Avisar al paciente (reagendar dentista)`.

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`: una falla del armado no tira el sub-workflow (el turno ya está movido y sincronizado).

- **Notas / gotchas**: Mismo patrón que `Preparar mensaje de agendado`/`Preparar mensaje de cancelación`.
  - **Fecha en lenguaje natural (fecha-en-avisos)**: antes la fecha salía cruda
    (`AAAA-MM-DD`) y la hora con `hs`. Ahora una función auxiliar arma, por
    ejemplo, "martes 6 de octubre" a las "11:00". Decisiones: (1) **lee la
    fecha en UTC (`timeZone: 'UTC'`) sin convertirla a hora de Argentina**: la
    columna `fecha` es un `date` sin hora que n8n entrega como Date a
    medianoche UTC; convertirla a UTC-3 daría el día anterior. (2) **Acepta
    Date o texto `AAAA-MM-DD`**: si es string toma `slice(0, 10)`; si no se
    puede interpretar (`isNaN`), devuelve el valor crudo en vez de romper.
    (3) La hora sale con `String(hora_inicio).slice(0, 5)` (`HH:MM`).
    Ejemplo con datos de prueba: "Hola Juan, Dentista Prueba movió tu turno para el martes 6 de octubre a las 11:00. Si por algo ese horario no te sirve, escribinos y lo vemos.".

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-03 (fecha-en-avisos): texto con fecha en lenguaje natural y hora `HH:MM` sin `hs`; `onError: continueRegularOutput`. Verificado contra n8n (updatedAt 2026-10-03T02:28:55.144Z).
