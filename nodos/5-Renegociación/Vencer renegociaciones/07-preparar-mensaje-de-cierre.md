# Nodo 07: Preparar mensaje de cierre

- **ID en n8n**: `3cef399c-eb78-4ca9-b4bf-c9f62b3edaaa`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.set`, v3.5.
- **Nombre visible**: Preparar mensaje de cierre
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Arma una sola vez el mensaje de cancelación, con día de semana, día y mes en es-AR y hora HH:MM.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "5d01c06a-99c3-407f-a0bc-03b6a7bff9d8",
        "name": "mensajeCierre",
        "value": "=Hola {{ $('Renegociaciones a vencer').item.json.paciente_nombre }}, no llegamos a coordinar un nuevo horario para tu turno del {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Renegociaciones a vencer').item.json.turno_fecha) }} a las {{ String($('Renegociaciones a vencer').item.json.turno_hora).slice(0, 5) }}. Como {{ $('Renegociaciones a vencer').item.json.dentista_nombre }} no va a atender ese día, ese turno quedó cancelado. Cuando quieras sacar uno nuevo, escribinos por acá y lo agendamos.",
        "type": "string"
      }
    ]
  },
  "includeOtherFields": true,
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
=Hola {{ $('Renegociaciones a vencer').item.json.paciente_nombre }}, no llegamos a coordinar un nuevo horario para tu turno del {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Renegociaciones a vencer').item.json.turno_fecha) }} a las {{ String($('Renegociaciones a vencer').item.json.turno_hora).slice(0, 5) }}. Como {{ $('Renegociaciones a vencer').item.json.dentista_nombre }} no va a atender ese día, ese turno quedó cancelado. Cuando quieras sacar uno nuevo, escribinos por acá y lo agendamos.
```

- **Comportamiento**: Arma una sola vez el mensaje de cancelación, con día de semana, día y mes en es-AR y hora HH:MM.

- **Salidas**: Ítems según los parámetros técnicos. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Tiene conversación?` | `main` / 0 | `Preparar mensaje de cierre` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Preparar mensaje de cierre` | `main` / 0 | `Avisar al paciente` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:
  - 2026-09-08 (Dueño, modo profesor): nodo creado, resuelto contra la spec original de `renegociacion-vencida.md`.
  - 2026-09-24: primera documentación (L7).
  - 2026-10-12: tanda-renegociacion; Arma una sola vez el mensaje de cancelación, con día de semana, día y mes en es-AR y hora HH:MM. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
