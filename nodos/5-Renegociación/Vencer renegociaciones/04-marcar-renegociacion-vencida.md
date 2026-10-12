# Nodo 04: Marcar renegociación vencida

- **ID en n8n**: `ac7a6155-affc-422d-a0ca-cdc551bc401f`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Marcar renegociación vencida
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Marca vencida solo si sigue pendiente y devuelve id. Con cero filas emite un ítem vacío para que ¿Se marcó? saltee solo esta renegociación.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: Ítem de Loop Over Items con `renegociacion_id`, `turno_id`, `cliente_id`, `conversation_id`, `turno_fecha`, `turno_hora`, `paciente_nombre`, `paciente_telefono`, `dentista_nombre`.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.renegociacion_id] }}"
  }
}
```

`query` completo:

```sql
UPDATE renegociaciones_activas
SET estado = 'vencida', updated_at = now()
WHERE id = $1 AND estado = 'pendiente'
RETURNING id
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ [$json.renegociacion_id] }}
```

- **Comportamiento**: Marca vencida solo si sigue pendiente y devuelve id. Con cero filas emite un ítem vacío para que ¿Se marcó? saltee solo esta renegociación.

- **Salidas**: Filas devueltas por la consulta o resultado de escritura. Con 0 filas emite un ítem vacío y los sucesores pueden correr. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Loop Over Items` | `main` / 1 | `Marcar renegociación vencida` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Marcar renegociación vencida` | `main` / 0 | `¿Se marcó?` / 0 |

- **Manejo de errores (configuración)**:
  - {"alwaysOutputData": true}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
  - 2026-09-25 (L9b): aclarado que con 0 ítems (acá o en `Call 'Cancelar
    turno'`) termina toda la corrida, no solo la rama de ese ítem.
  - 2026-10-12: tanda-renegociacion; Marca vencida solo si sigue pendiente y devuelve id. Con cero filas emite un ítem vacío para que ¿Se marcó? saltee solo esta renegociación. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
