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
    | `mensajeAgendado` | String | `=Hola {{ $('Traer datos de contacto').item.json.nombre_paciente }}, {{ $('Traer datos de contacto').item.json.nombre_dentista }} te agendó un turno para el {{ $('Agendar turno').item.json.fecha }} a las {{ $('Agendar turno').item.json.hora_inicio }}hs. Cualquier cosa, escribinos por acá.` |

- **Expresiones clave**:
  - `payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id` →
    conversación más reciente del contacto.
  - `{{ $('Agendar turno').item.json.fecha }}` / `.hora_inicio` → texto sin
    formatear (fecha en formato de base, ej. `2026-09-03`, no "3 de septiembre").

- **Comportamiento**: Agrega `conversationId` y `mensajeAgendado` al ítem, sin
  descartar el resto de los campos (`Include Other Fields`).

- **Salidas**: `{ conversationId: number, mensajeAgendado: string, ... }`. Va
  a: `Avisar al paciente (agendar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar conversación vigente (agendar dentista)`.
  - Nodo(s) siguiente(s): `Avisar al paciente (agendar dentista)`.

- **Manejo de errores (configuración)**: N/A por defecto (sin `onError: continue`).

- **Notas / gotchas**:
  - `{{ $('Agendar turno').item.json.fecha }}` no pasa por ningún formateo de
    "día de la semana" (mismo patrón sin resolver que
    `today's plan/fix-fechas-dia-semana.md` señala para "Consultar mis
    turnos") — el paciente recibe la fecha en formato `AAAA-MM-DD`, no en
    lenguaje natural.

- **Historial de cambios**:
  - 2026-09-12: nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
