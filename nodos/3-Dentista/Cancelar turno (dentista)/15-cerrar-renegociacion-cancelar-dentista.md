# Nodo 15: Cerrar renegociación (cancelar dentista)

- **ID en n8n**: `45576ef8-6e71-45bf-bea1-9537af9d56db`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.6.
- **Nombre visible**: Cerrar renegociación (cancelar dentista)
- **Grupo funcional**: 3-Dentista — Cancelar turno (dentista).
- **Estado**: Productivo.

- **Descripción**: Tras cancelar en la base, marca cancelada la renegociación pendiente; después salen Calendar y el aviso al paciente.

- **Rol en el sistema**: Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: Resultado de Update rows in a table; obtiene `turno_id` de When Executed by Another Workflow, no de `$json`.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('When Executed by Another Workflow').item.json.turno_id] }}"
  }
}
```

`query` completo:

```sql
UPDATE renegociaciones_activas
SET estado = 'cancelada', updated_at = now()
WHERE turno_id = $1 AND estado = 'pendiente'
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ [$('When Executed by Another Workflow').item.json.turno_id] }}
```

- **Comportamiento**: Tras cancelar en la base, marca cancelada la renegociación pendiente; después salen Calendar y el aviso al paciente.

- **Salidas**: Filas devueltas por la consulta o resultado de escritura. Con 0 filas emite un ítem vacío y los sucesores pueden correr. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Update rows in a table` | `main` / 0 | `Cerrar renegociación (cancelar dentista)` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Cerrar renegociación (cancelar dentista)` | `main` / 0 | `Call 'Sincronizar turno con Calendar'` / 0 |
  | `Cerrar renegociación (cancelar dentista)` | `main` / 0 | `Buscar contacto en Chatwoot (cancelar dentista)` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput", "alwaysOutputData": true}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - No tiene RETURNING, pero `alwaysOutputData: true` mantiene el recorrido aun cuando no había renegociación pendiente. Si falla el cierre, continúa por `continueRegularOutput`.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Tras cancelar en la base, marca cancelada la renegociación pendiente; después salen Calendar y el aviso al paciente. Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:41.586Z`.
