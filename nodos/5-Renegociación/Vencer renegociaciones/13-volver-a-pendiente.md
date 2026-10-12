# Nodo 13: Volver a pendiente

- **ID en n8n**: `3582ec1b-fe59-4093-9dc4-aad8f2cc8286`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Volver a pendiente
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Revierte vencida a pendiente con guarda y RETURNING id, para que la corrida siguiente reintente. También continúa si falla esta escritura.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: Error de Call Cancelar turno; lee `renegociacion_id` desde Renegociaciones a vencer para restaurar solo esa fila.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Renegociaciones a vencer').item.json.renegociacion_id] }}"
  }
}
```

`query` completo:

```sql
UPDATE renegociaciones_activas
SET estado = 'pendiente', updated_at = now()
WHERE id = $1 AND estado = 'vencida'
RETURNING id
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ [$('Renegociaciones a vencer').item.json.renegociacion_id] }}
```

- **Comportamiento**: Revierte vencida a pendiente con guarda y RETURNING id, para que la corrida siguiente reintente. También continúa si falla esta escritura.

- **Salidas**: Filas devueltas por la consulta o resultado de escritura. Con 0 filas emite un ítem vacío y los sucesores pueden correr. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Cancelar turno'` | `main` / 1 | `Volver a pendiente` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Volver a pendiente` | `main` / 0 | `Avisar falla de cancelación por telegram` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput", "alwaysOutputData": true}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).
  - T5c no pudo reproducir una falla dentro de Cancelar turno. Una entrada no numérica puede salir por la salida regular antes de invocar el sub-workflow; no se afirma que la recuperación haya quedado probada.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Revierte vencida a pendiente con guarda y RETURNING id, para que la corrida siguiente reintente. También continúa si falla esta escritura. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
