# Nodo 04: Reservar aviso

- **ID en n8n**: `af268cb0-1de2-40c5-a705-b3eb35e3e583`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Reservar aviso.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Reserva una fila de recordatorios_enviados antes de enviar y solo si el turno sigue vigente.

- **Rol en el sistema**: UNIQUE(turno_id,aviso_orden,turno_inicio) con ON CONFLICT DO NOTHING evita duplicados en corridas repetidas o simultáneas; el horario nuevo puede tener sus propios avisos (decisión 5).

- **Credenciales**:
  - `Postgres account` (ID `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: Candidato del Loop Over Items: turno_id, aviso_orden y turno_inicio.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.turno_id, $json.aviso_orden, $json.turno_inicio] }}"
  }
}
```

`query` completo:

```sql
insert into recordatorios_enviados (turno_id, aviso_orden, turno_inicio)
select t.id, $2, $3::timestamptz
from turnos t
cross join recordatorios_ajustes aj
where t.id = $1 and aj.id = 1
  and t.estado = 'confirmado'
  and ((t.fecha + t.hora_inicio) at time zone aj.zona_horaria) = $3::timestamptz
  and not exists (select 1 from renegociaciones_activas r
                  where r.turno_id = t.id and r.estado = 'pendiente')
on conflict do nothing
returning id;
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
={{ [$json.turno_id, $json.aviso_orden, $json.turno_inicio] }}
```

- **Comportamiento**: Reserva una fila de recordatorios_enviados antes de enviar y solo si el turno sigue vigente. Vuelve a comprobar estado confirmado, mismo inicio y ausencia de renegociación pendiente en la misma sentencia: el turno pudo cambiar desde la selección (decisión 10). Se acepta la ventana entre reserva y envío. La reserva conserva el estado inicial reservado de la tabla; no se libera para reintentar. Observación (a) de «Resultados de Probar»: con `alwaysOutputData: true` y `onError: continueErrorOutput`, un fallo sale por las dos salidas: error y un ítem vacío por la normal. En Reservar aviso, la normal pasa por ¿Se reservó? → false; en Marcar resultado vuelve directo al loop. En la ejecución 14634 hubo 4 vueltas al loop para 2 ítems: no repitió ni salteó ítems, pero los Telegram llegaron cruzados. Se documenta lo observado, sin cambiar el cableado.

- **Salidas**: `{ id }` si insertó; `{}` con 0 filas hacia ¿Se reservó?; error hacia Telegram.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Loop Over Items` | `main` / 1 | `Reservar aviso` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Reservar aviso` | `main` / 0 | `¿Se reservó?` / 0 |
  | `Reservar aviso` | `main` / 1 | `Avisar falla al reservar por Telegram` / 0 |

- **Manejo de errores (configuración)**:
  - `onError: continueErrorOutput`.
  - `alwaysOutputData`: true.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - Vuelve a comprobar estado confirmado, mismo inicio y ausencia de renegociación pendiente en la misma sentencia: el turno pudo cambiar desde la selección (decisión 10). Se acepta la ventana entre reserva y envío. La reserva conserva el estado inicial reservado de la tabla; no se libera para reintentar. Observación (a) de «Resultados de Probar»: con `alwaysOutputData: true` y `onError: continueErrorOutput`, un fallo sale por las dos salidas: error y un ítem vacío por la normal. En Reservar aviso, la normal pasa por ¿Se reservó? → false; en Marcar resultado vuelve directo al loop. En la ejecución 14634 hubo 4 vueltas al loop para 2 ítems: no repitió ni salteó ítems, pero los Telegram llegaron cruzados. Se documenta lo observado, sin cambiar el cableado.

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

