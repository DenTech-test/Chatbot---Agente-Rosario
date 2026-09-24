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
    | `mensajeCancelacion` | String | `=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} tuvo que cancelar tu turno del {{ $('Traer turno').item.json.fecha }} a las {{ $('Traer turno').item.json.hora_inicio }}hs. Escribinos cuándo te quedaría bien reagendarlo y vemos los horarios disponibles.` |

- **Expresiones clave**:
  - `payload.sort((a,b) => b.last_activity_at - a.last_activity_at)[0].id` → conversación más reciente.
  - `{{ $('Traer turno').item.json.fecha }}` → sin formatear (formato de base, ej. `2026-09-03`).

- **Comportamiento**: Agrega `conversationId` y `mensajeCancelacion` al ítem, sin descartar el resto de los campos.

- **Salidas**: `{ conversationId: number, mensajeCancelacion: string, ... }`. Va a: `Avisar al paciente (cancelar dentista)`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar conversación vigente (cancelar dentista)`.
  - Nodo(s) siguiente(s): `Avisar al paciente (cancelar dentista)`.

- **Manejo de errores (configuración)**: N/A por defecto (sin `onError: continue`).

- **Notas / gotchas**: Mismo patrón (y mismo pendiente de formateo de fecha)
  que `Preparar mensaje de agendado`/`Preparar mensaje de reagendado`.

- **Historial de cambios**:
  - 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
