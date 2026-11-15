# Nodo 06: Horario de atención

- **ID en n8n**: `6612f38d-f9b5-4372-8724-db9fc74ce0e1`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.6.
- **Nombre visible**: Horario de atención
- **Grupo funcional**: 4-Compartidas — Consultar disponibilidad.
- **Estado**: Productivo.
- **Descripción**: Consulta todas las franjas de los dentistas pedidos en horarios_atencion y calcula el día ISO de la fecha en Postgres.
- **Rol en el sistema**: executeOnce=true evita repetir la consulta por cada ítem del Merge. La agregación devuelve una fila sin necesitar alwaysOutputData.
- **Credenciales**: Postgres account (`BxgCJtUlvqAcshZQ`, postgres).
- **Entradas**: `Merge` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "operation": "executeQuery",
  "query": "WITH dentistas AS (\n  SELECT DISTINCT unnest(ARRAY[$1::int] || COALESCE(string_to_array(NULLIF($3, ''), ',')::int[], '{}')) AS id\n)\nSELECT COALESCE(\n         json_agg(json_build_object(\n           'dentista_id', h.dentista_id,\n           'dia_semana', h.dia_semana,\n           'inicio', to_char(h.hora_inicio, 'HH24:MI'),\n           'fin', to_char(h.hora_fin, 'HH24:MI'))\n           ORDER BY h.dentista_id, h.dia_semana, h.hora_inicio),\n         '[]'::json) AS franjas,\n       EXTRACT(ISODOW FROM $2::date)::int AS dia_pedido\nFROM horarios_atencion h\nWHERE h.dentista_id IN (SELECT id FROM dentistas)",
  "options": {
    "queryReplacement": "={{ [$('Consultar disponibilidad').first().json.dentista_id, $('Consultar disponibilidad').first().json.fecha, $('Consultar disponibilidad').first().json.otros_dentistas_ids || ''] }}"
  }
}
```


Consulta SQL completa (`parameters.query`):

```sql
WITH dentistas AS (
  SELECT DISTINCT unnest(ARRAY[$1::int] || COALESCE(string_to_array(NULLIF($3, ''), ',')::int[], '{}')) AS id
)
SELECT COALESCE(
         json_agg(json_build_object(
           'dentista_id', h.dentista_id,
           'dia_semana', h.dia_semana,
           'inicio', to_char(h.hora_inicio, 'HH24:MI'),
           'fin', to_char(h.hora_fin, 'HH24:MI'))
           ORDER BY h.dentista_id, h.dia_semana, h.hora_inicio),
         '[]'::json) AS franjas,
       EXTRACT(ISODOW FROM $2::date)::int AS dia_pedido
FROM horarios_atencion h
WHERE h.dentista_id IN (SELECT id FROM dentistas)
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Consulta todas las franjas de los dentistas pedidos en horarios_atencion y calcula el día ISO de la fecha en Postgres.
- **Salidas**: Una fila { franjas: array, dia_pedido: number }; sin horarios devuelve franjas=[]. Va a `Quién toma su obra social`; el Code recupera estas franjas por nombre.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Merge` | main / 0 | `Horario de atención` / 0 |
| `Horario de atención` | main / 0 | `Quién toma su obra social` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`; `executeOnce=true`.
- **Notas / gotchas**: executeOnce=true evita repetir la consulta por cada ítem del Merge. La agregación devuelve una fila sin necesitar alwaysOutputData.
- **Versión consultada**: `updatedAt=2026-11-01T18:33:56.532Z`; `activeVersionId=fcabb10f-a704-46d8-ab7e-aa0c458d9a7f`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-11-15. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-11-15: documentada la salida hacia `Quién toma su obra social`; consulta y configuración sin cambios, verificadas contra el publicado de 2026-11-01.
  - 2026-10-20: documentación del publicado de horario por dentista; Consulta todas las franjas de los dentistas pedidos en horarios_atencion y calcula el día ISO de la fecha en Postgres.
