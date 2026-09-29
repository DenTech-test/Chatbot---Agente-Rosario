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
    | `mensajeReagendado` | String | `=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} movió tu turno para el {{ $('Reagendar turno').item.json.nueva_fecha }} a las {{ $('Reagendar turno').item.json.nueva_hora_inicio }}hs. Si por algo ese horario no te sirve, escribinos y lo vemos.` |

- **Expresiones clave**:
  - `payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id` → conversación más reciente.
  - `{{ $('Reagendar turno').item.json.nueva_fecha }}` → del trigger, sin
    formatear (formato de base, no lenguaje natural).

- **Comportamiento**: Agrega `conversationId` y `mensajeReagendado` al ítem, sin descartar el resto de los campos.

- **Salidas**: `{ conversationId: number, mensajeReagendado: string, ... }`. Va a: `Avisar al paciente (reagendar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar conversación vigente (reagendar dentista)`.
  - Nodo(s) siguiente(s): `Avisar al paciente (reagendar dentista)`.

- **Manejo de errores (configuración)**: N/A por defecto (sin `onError: continue`).

- **Notas / gotchas**: Mismo pendiente de formateo de fecha que
  `Preparar mensaje de agendado`/`Preparar mensaje de cancelación`.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
