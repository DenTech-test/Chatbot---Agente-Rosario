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

- **Entradas**:

  - Ítem de `Update rows in a table` → `Cerrar renegociación (cancelar dentista)` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('When Executed by Another Workflow').item.json.turno_id] }}"
  }
}
```

`query` completa:

```sql
UPDATE renegociaciones_activas
SET estado = 'cancelada', updated_at = now()
WHERE turno_id = $1 AND estado = 'pendiente'
```

- **Expresiones clave**:

```text
={{ [$('When Executed by Another Workflow').item.json.turno_id] }}
```

- **Comportamiento**:

  - Marca la renegociación pendiente del turno como `cancelada` y actualiza `updated_at`. Continúa en serie a `Call 'Sincronizar turno con Calendar'`.

- **Salidas**:

  - Resultado del UPDATE; con 0 filas `alwaysOutputData: true` mantiene la salida y permite seguir.
  - Sigue por `Cerrar renegociación (cancelar dentista)` → `Call 'Sincronizar turno con Calendar'` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Update rows in a table` | `main` / 0 | `Cerrar renegociación (cancelar dentista)` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Cerrar renegociación (cancelar dentista)` | `main` / 0 | `Call 'Sincronizar turno con Calendar'` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: `true`; mantiene la salida con 0 filas.

- **Notas / gotchas**:

  - Sin `RETURNING`; `alwaysOutputData: true` y `onError: continueRegularOutput` mantienen la cadena aun sin renegociación pendiente o si falla el cierre.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Tras cancelar en la base, marca cancelada la renegociación pendiente; después salen Calendar y el aviso al paciente. Decisión 2b: cerrar la renegociación evita seguir desviando al paciente al agente de renegociación por un turno cancelado. Va en serie antes de Calendar y del aviso; los sucesores leen el trigger y Traer turno. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:41.586Z`.
  - 2026-10-25: documentado W6 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:02:01.640Z`.
