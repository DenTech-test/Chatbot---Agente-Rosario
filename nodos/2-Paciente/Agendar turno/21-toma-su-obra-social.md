# Nodo 21: ¿Toma su obra social?

- **ID en n8n**: `b143d04d-c8a5-4b4b-ac50-101322769a20`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: ¿Toma su obra social?
- **Grupo funcional**: Validación de obra social (primer paso del flujo, antes de revalidar el horario)
- **Estado**: Productivo

- **Descripción**:
  Calcula, con una sola consulta, si hay que filtrar por obra social, cuál es la obra social del paciente que coincide con una activa y qué dentistas la aceptan.

- **Rol en el sistema**:
  Es la primera barrera del agendado: evita crear un turno con un dentista que no atiende la obra social del paciente. Sin este nodo el turno se agendaría solo con la disponibilidad de horario. Es la misma consulta que usa `Consultar disponibilidad` (ver `today's plan/obra-social.md`, ronda 1).

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - Ítem de `Agendar turno` → `¿Toma su obra social?` (`main`, output 0 → input 0). Usa `cliente_id` y `como_particular` del trigger.

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [String($('Agendar turno').item.json.cliente_id ?? ''), $('Agendar turno').item.json.como_particular || '', ''] }}"
  }
}
```

`query` completa:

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

- **Expresiones clave**:

```text
={{ [String($('Agendar turno').item.json.cliente_id ?? ''), $('Agendar turno').item.json.como_particular || '', ''] }}
```

  - `$1`: `cliente_id` como texto; `$2`: `como_particular` del trigger (vacío si no vino); `$3`: cadena vacía fija (por la consulta, es el id de un turno existente cuya obra social tendría prioridad; en `Agendar turno` no hay turno todavía: el CTE `turno` no devuelve filas y el valor sale de `clientes.obra_social`).

- **Comportamiento**:

  - `aj` lee el `modo` de `obra_social_ajustes` (fila `id = 1`). Solo filtra si `modo = 'pide'`.
  - Toma la obra social del paciente (`clientes.obra_social`), la normaliza (minúsculas, sin tildes, espacios colapsados) y descarta los valores "particular", "no tengo", "ninguna", "no" y "sin obra social".
  - La compara con las obras sociales activas (`obras_sociales.activa = true`) por nombre exacto, por nombre seguido de un espacio y más texto (ej. un plan) o por alguno de sus alias. Solo hay filtro si coincide con exactamente una obra social (`count(*) = 1`).
  - `filtra` es `true` solo si: modo `pide`, `como_particular` distinto de `'true'` y una única coincidencia. Si no, es `false` y el flujo sigue sin restricción de dentista.
  - `aceptan_ids` lista (como `jsonb`) los ids de dentistas con `rol = 'dentista'` y `mostrar_a_pacientes = true` para los que existe esa obra social activa con `dentista_id` nulo (la toma toda la clínica) o igual al dentista.

- **Salidas**:

  - Siempre una fila: `{ filtra: boolean, obra_social: string | null, aceptan_ids: [numbers] }` (`aceptan_ids` puede llegar como arreglo o como texto JSON).
  - Va a `¿Comprobó la obra social?` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Agendar turno` | `main` / 0 | `¿Toma su obra social?` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Toma su obra social?` | `main` / 0 | `¿Comprobó la obra social?` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`. Si la consulta falla, sigue por la salida regular con un ítem de error (sin `filtra`), y `¿Comprobó la obra social?` lo manda a `Responder error de obra social`.
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: `true`.
  - `executeOnce`: no configurado.

- **Notas / gotchas**:

  - Como el SELECT final no tiene `FROM` y solo agrega subconsultas, siempre devuelve una fila; el corte por 0 filas no aplica. El `alwaysOutputData` cubre el caso del error continuado.
  - Un nombre de obra social escrito de forma que no coincida con ninguna activa (o que coincida con más de una) da `filtra: false` y deja agendar con cualquier dentista: la falta de coincidencia no bloquea.
  - Depende de `public.unaccent` y de las tablas `obra_social_ajustes` y `obras_sociales`; si faltan, la consulta falla y, por el `onError` de arriba, se responde `error_obra_social` (la prueba F14 del plan `today's plan/obra-social.md` lo cubre con una copia temporal del workflow; el resultado de esa prueba no está verificado acá).
  - Por estar antes de `Revalidar slot libre`, este nodo cambió el `$json` que recibe ese nodo; por eso `Revalidar slot libre` lee del trigger por nombre.

- **Historial de cambios**:

  - 2026-11-11: nodo documentado por primera vez, cotejado con n8n-nativo (versión `1a17130e-644e-4dce-b275-ae81dacc5f9c` "Obra social ronda 1: comprobar antes de agendar", `updatedAt` `2026-11-01T18:33:59.603Z`, publicado = borrador). Nodo agregado en esa versión.
