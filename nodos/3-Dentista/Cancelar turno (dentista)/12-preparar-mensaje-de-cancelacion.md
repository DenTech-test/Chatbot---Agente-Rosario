# Nodo 12: Preparar mensaje de cancelación

- **ID en n8n**: `15d85626-d98e-4b78-9e7b-d94aaf6a9db4`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: Set / Edit Fields (`n8n-nodes-base.set`, v3.5)
- **Nombre visible**: Preparar mensaje de cancelación
- **Grupo funcional**: Aviso al paciente — armado del mensaje
- **Estado**: Productivo.

- **Descripción**:
  Calcula una sola vez el texto del aviso de cancelación y la conversación
  destino.

- **Rol en el sistema**:
  El texto invita al paciente a reagendar cuando le convenga — deja la
  puerta abierta a que el "Cerebro del agente" normal lo atienda si responde
  (decisión 2 de `notificacion-acciones-dentista.md`: no se dispara
  "Renegociación de turno").

- **Credenciales**: N/A.

- **Entradas**: `{ payload: [...] }`. Viene de: `Buscar conversación vigente (cancelar dentista)`.

- **Parámetros técnicos**:
  - `Include Other Fields`: On.
  - Assignments:

    | Nombre | Tipo | Valor |
    |---|---|---|
    | `conversationId` | Number | `={{ $json.payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id }}` |
    | `mensajeCancelacion` | String | `=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} tuvo que cancelar tu turno del {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Traer turno').item.json.fecha) }} a las {{ String($('Traer turno').item.json.hora_inicio).slice(0, 5) }}. Escribinos cuándo te quedaría bien reagendarlo y vemos los horarios disponibles.` |

- **Expresiones clave**:
  - `payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id` → conversación más reciente.
  - `(f => { ... timeZone: 'UTC' ... })($('Traer turno').item.json.fecha)` → fecha en lenguaje
    natural ("martes 6 de octubre"), leída en UTC (ver gotchas).
  - `String($('Traer turno').item.json.hora_inicio).slice(0, 5)` → hora `HH:MM` (ej. "11:00").

- **Comportamiento**: Agrega `conversationId` y `mensajeCancelacion` al ítem, sin descartar el resto de los campos.

- **Salidas**: `{ conversationId: number, mensajeCancelacion: string, ... }`. Va a: `Avisar al paciente (cancelar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar conversación vigente (cancelar dentista)`.
  - Nodo(s) siguiente(s): `Avisar al paciente (cancelar dentista)`.

- **Manejo de errores (configuración)**: `onError: continueRegularOutput`: una falla del armado no tira el sub-workflow (la cancelación ya se aplicó).

- **Notas / gotchas**: Mismo patrón que `Preparar mensaje de agendado`/`Preparar mensaje de reagendado`.
  - **Fecha en lenguaje natural (fecha-en-avisos)**: antes la fecha salía cruda como `Date` en inglés
    ("Tue Oct 06 2026 00:00:00 GMT+0000…", ejec. 10484) y la hora "11:00:00hs". Ahora una función auxiliar arma, por
    ejemplo, "martes 6 de octubre" a las "11:00". Decisiones: (1) **lee la
    fecha en UTC (`timeZone: 'UTC'`) sin convertirla a hora de Argentina**: la
    columna `fecha` es un `date` sin hora que n8n entrega como Date a
    medianoche UTC; convertirla a UTC-3 daría el día anterior. (2) **Acepta
    Date o texto `AAAA-MM-DD`**: si es string toma `slice(0, 10)`; si no se
    puede interpretar (`isNaN`), devuelve el valor crudo en vez de romper.
    (3) La hora sale con `String(hora_inicio).slice(0, 5)` (`HH:MM`).
    Ejemplo con datos de prueba: "Hola Juan, Dentista Prueba tuvo que cancelar tu turno del martes 6 de octubre a las 11:00. Escribinos cuándo te quedaría bien reagendarlo y vemos los horarios disponibles.".

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-03 (fecha-en-avisos): texto con fecha en lenguaje natural y hora `HH:MM` sin `hs`; `onError: continueRegularOutput`. Verificado contra n8n (updatedAt 2026-10-03T02:28:25.753Z).
