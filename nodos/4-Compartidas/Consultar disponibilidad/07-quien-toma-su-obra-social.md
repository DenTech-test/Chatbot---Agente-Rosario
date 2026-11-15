# Nodo 07: Quién toma su obra social

- **ID en n8n**: `7ae5cb38-a100-4010-bfc6-238132668404`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.6.
- **Nombre visible**: Quién toma su obra social
- **Grupo funcional**: 4-Compartidas — Consultar disponibilidad.
- **Estado**: Productivo.
- **Descripción**: Determina si corresponde filtrar por obra social y qué dentistas la aceptan.
- **Rol en el sistema**: Da al cálculo de slots la compatibilidad de cobertura sin modificar las consultas de horarios ni ocupados.
- **Credenciales**: Postgres account (`BxgCJtUlvqAcshZQ`, postgres).
- **Entradas**: `Horario de atención` (main, output 0 → input 0). Lee del trigger `cliente_id`, `como_particular` y `excluir_turno_id`.
- **Parámetros técnicos**: `operation=executeQuery`; `executeOnce=true`. Consulta completa:

```sql
WITH aj AS (SELECT modo FROM public.obra_social_ajustes WHERE id = 1),
turno AS (
  SELECT t.obra_social FROM public.turnos t
  WHERE t.id = nullif($3::text, '')::bigint
    AND t.cliente_id = nullif($1::text, '')::bigint
),
pac AS (
  SELECT coalesce(nullif((SELECT obra_social FROM turno), ''), c.obra_social) AS valor
  FROM public.clientes c WHERE c.id = nullif($1::text, '')::bigint
),
norm AS (
  SELECT nullif(regexp_replace(lower(public.unaccent(trim(valor))),
                '[[:space:]]+', ' ', 'g'), '') AS n
  FROM pac
),
activas AS (
  SELECT o.nombre, o.alias, o.dentista_id,
         regexp_replace(lower(public.unaccent(trim(o.nombre))),
                        '[[:space:]]+', ' ', 'g') AS nombre_normalizado
  FROM public.obras_sociales o WHERE o.activa = true
),
os AS (
  SELECT DISTINCT a.nombre FROM activas a, norm
  WHERE norm.n IS NOT NULL
    AND norm.n NOT IN ('particular', 'no tengo', 'ninguna', 'no', 'sin obra social')
    AND (norm.n = a.nombre_normalizado
         OR left(norm.n, length(a.nombre_normalizado) + 1) = a.nombre_normalizado || ' '
         OR EXISTS (SELECT 1 FROM unnest(a.alias) AS al(texto)
                    WHERE norm.n = regexp_replace(lower(public.unaccent(trim(al.texto))),
                                                  '[[:space:]]+', ' ', 'g')))
)
SELECT
  coalesce((SELECT modo FROM aj) = 'pide', false)
    AND coalesce($2::text, '') <> 'true'
    AND (SELECT count(*) FROM os) = 1 AS filtra,
  (SELECT min(nombre) FROM os) AS obra_social,
  coalesce((
    SELECT jsonb_agg(DISTINCT c.id)
    FROM public.clientes c
    WHERE c.rol = 'dentista' AND c.mostrar_a_pacientes = true
      AND EXISTS (SELECT 1 FROM activas a, os
                  WHERE a.nombre = os.nombre
                    AND (a.dentista_id IS NULL OR a.dentista_id = c.id))
  ), '[]'::jsonb) AS aceptan_ids
```

- **Expresiones clave**: `options.queryReplacement` literal; `$1` paciente, `$2` atención particular y `$3` turno excluido:

```js
={{ [String($('Consultar disponibilidad').first().json.cliente_id ?? ''), $('Consultar disponibilidad').first().json.como_particular || '', String($('Consultar disponibilidad').first().json.excluir_turno_id ?? '')] }}
```

- **Comportamiento**:
  - Busca la obra social del turno excluido solo si pertenece al paciente; si es nula o vacía, usa la de `clientes`.
  - Normaliza espacios, mayúsculas y acentos. Reconoce nombre exacto, nombre seguido de espacio y texto adicional, o alias exacto normalizado, solo de obras sociales activas. Excluye las respuestas de particular o sin cobertura enumeradas en la consulta.
  - `filtra=true` solo si el ajuste `id=1` tiene `modo='pide'`, `como_particular` es distinto de `'true'` y hay exactamente un nombre reconocido.
  - `aceptan_ids` reúne dentistas con `rol='dentista'` y `mostrar_a_pacientes=true`, con aceptación específica o general (`dentista_id IS NULL`). No limita la lista a los dentistas solicitados.
- **Salidas**: Una fila `{ filtra: boolean, obra_social: string|null, aceptan_ids: number[] }` hacia `Calcular slots libres`. Sin coincidencias devuelve `filtra=false`, `obra_social=null` y `aceptan_ids=[]`. La consulta final sin FROM produce una fila aun sin paciente o ajuste; además tiene `alwaysOutputData=true`.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Horario de atención` | main / 0 | `Quién toma su obra social` / 0 |
| `Quién toma su obra social` | main / 0 | `Calcular slots libres` / 0 |

- **Manejo de errores (configuración)**: `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `onError=continueRegularOutput`; `alwaysOutputData=true`; `executeOnce=true`. Sin rama de error separada.
- **Notas / gotchas**:
  - El filtro exige el booleano `true` en el Code. Si la consulta falla y la salida de error carece de `filtra=true`, el Code no restringe por cobertura.
  - La consulta no modifica datos ni comprueba cobertura del tratamiento.
  - Si hay varios nombres reconocidos, `filtra=false` aunque `obra_social=min(nombre)` y `aceptan_ids` tengan datos.
- **Versión consultada**: `updatedAt=2026-11-01T18:33:56.532Z`; `activeVersionId=fcabb10f-a704-46d8-ab7e-aa0c458d9a7f`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-11-15.
- **Historial de cambios**:
  - 2026-11-15: nota creada desde el publicado de 2026-11-01; consulta, expresión, configuración y conexiones verificadas con n8n-nativo.
