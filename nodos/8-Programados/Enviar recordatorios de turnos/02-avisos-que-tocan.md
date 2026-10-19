# Nodo 02: Avisos que tocan

- **ID en n8n**: `1b30c658-f950-4b52-a665-551682addd0c`.
- **Workflow / archivo**: Enviar recordatorios de turnos (`I8WHgH3sbXWp5EE8`); fuente: workflow real de n8n, no un JSON local.
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Avisos que tocan.
- **Grupo funcional**: 8-Programados — selección, reserva y envío de recordatorios.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO a propósito hasta la salida.

- **Descripción**: Consulta los avisos activos que tocan para turnos confirmados.

- **Rol en el sistema**: Filtra los candidatos antes del lote, con tolerancia menor a una hora y sin recordar turnos en renegociación.

- **Credenciales**:
  - `Postgres account` (ID `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: Ítem del trigger; $1 recibe $now.toISO(). Lee turnos, clientes (paciente y dentista), recordatorios_config, recordatorios_ajustes, turnos_eventos, renegociaciones_activas y recordatorios_enviados.

- **Parámetros técnicos** (borrador; no existe versión publicada; datos de clínica sustituidos por marcadores):
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$now.toISO()] }}"
  }
}
```

`query` completo:

```sql
with aj as (
  select zona_horaria, silencio_desde, silencio_hasta
  from recordatorios_ajustes where id = 1
),
cand as (
  select t.id as turno_id, rc.orden as aviso_orden,
         ((t.fecha + t.hora_inicio) at time zone aj.zona_horaria) as turno_inicio,
         case rc.modo
           when 'horas_antes' then ((t.fecha + t.hora_inicio) at time zone aj.zona_horaria)
                                   - make_interval(hours => rc.horas_antes)
           else (((t.fecha - 1) + rc.hora_fija) at time zone aj.zona_horaria)
         end as momento,
         t.fecha::text as fecha_txt,
         to_char(t.hora_inicio, 'HH24:MI') as hora,
         (t.fecha - ($1::timestamptz at time zone aj.zona_horaria)::date) as dias_hasta,
         cli.numero as telefono, cli.nombre as nombre_paciente,
         den.nombre as nombre_dentista,
         coalesce((select max(e.created_at) from turnos_eventos e
                   where e.turno_id = t.id and e.tipo in ('creado', 'reprogramado')),
                  t.created_at) as ultimo_cambio,
         aj.zona_horaria, aj.silencio_desde, aj.silencio_hasta
  from turnos t
  join clientes cli on cli.id = t.cliente_id
  join clientes den on den.id = t.dentista_id
  cross join recordatorios_config rc
  cross join aj
  where rc.activo
    and t.estado = 'confirmado'
    and t.fecha between ($1::timestamptz at time zone aj.zona_horaria)::date
                    and ($1::timestamptz at time zone aj.zona_horaria)::date + 4
    and not exists (select 1 from renegociaciones_activas r
                    where r.turno_id = t.id and r.estado = 'pendiente')
)
select c.*
from cand c
where c.momento <= $1::timestamptz
  and $1::timestamptz < c.momento + interval '1 hour'
  and $1::timestamptz < c.turno_inicio
  and c.ultimo_cambio < c.momento
  -- decisión 2: ni la hora prevista ni la de envío en la franja de silencio
  and not exists (
        select 1
        from (values ((c.momento at time zone c.zona_horaria)::time),
                     (($1::timestamptz at time zone c.zona_horaria)::time)) v(h)
        where case
                when c.silencio_desde > c.silencio_hasta
                  then v.h >= c.silencio_desde or v.h < c.silencio_hasta
                else v.h >= c.silencio_desde and v.h < c.silencio_hasta
              end)
  and not exists (select 1 from recordatorios_enviados re
                  where re.turno_id = c.turno_id
                    and re.aviso_orden = c.aviso_orden
                    and re.turno_inicio = c.turno_inicio)
order by c.momento;
```

- **Expresiones clave** (literales; los nombres de campo indican el dato leído):
```text
={{ [$now.toISO()] }}
```

- **Comportamiento**: Consulta los avisos activos que tocan para turnos confirmados. 0 filas corta aquí: alwaysOutputData=false y el loop no corre. Busca fechas entre hoy y hoy+4. Exige momento<=ahora<momento+1h, ahora<inicio y ultimo_cambio<momento. Verifica silencio tanto en la hora prevista como en $1 (hora de selección del lote), para que la tolerancia no mande de noche; no vuelve a calcular la hora al hacer POST. No desplaza avisos a otra franja (decisiones 2 y 6).

- **Salidas**: Una fila por candidato: turno_id, aviso_orden, turno_inicio, momento, fecha_txt, hora, dias_hasta, telefono, nombre_paciente, nombre_dentista, ultimo_cambio, zona_horaria, silencio_desde y silencio_hasta.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Schedule Trigger` | `main` / 0 | `Avisos que tocan` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Avisos que tocan` | `main` / 0 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto, un fallo detiene el workflow.
  - `alwaysOutputData`: false.
  - `retryOnFail` no configurado: sin reintentos explícitos.
  - Workflow: `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error), para errores no capturados en producción.

- **Notas / gotchas**:
  - 0 filas corta aquí: alwaysOutputData=false y el loop no corre. Busca fechas entre hoy y hoy+4. Exige momento<=ahora<momento+1h, ahora<inicio y ultimo_cambio<momento. Verifica silencio tanto en la hora prevista como en $1 (hora de selección del lote), para que la tolerancia no mande de noche; no vuelve a calcular la hora al hacer POST. No desplaza avisos a otra franja (decisiones 2 y 6).

- **Historial de cambios**:

  - 2026-10-16: documentación inicial de recordatorios-configurables, contrastada con `n8n-nativo/get_workflow_details`; `updatedAt = 2026-10-16T02:09:43.952Z`, versión `2209ba75-643b-4b1e-99f9-75d1b96c6035`. Solo borrador; no publicar hasta la salida.

