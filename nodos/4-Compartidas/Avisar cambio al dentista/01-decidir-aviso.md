# Nodo 01: Decidir aviso

- **ID en n8n**: `8403881a-6bee-461d-849c-15bef90fd10c`
- **Workflow / archivo**: Avisar cambio al dentista (`30sSU3xC2lEeiRWb`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.6).
- **Nombre visible**: Decidir aviso
- **Grupo funcional**: 4-Compartidas.
- **Estado**: Productivo.
- **Descripción**: Consulta el turno, el idioma del dentista y sus preferencias para decidir si corresponde avisarle.
- **Rol en el sistema**: Consulta el turno, el idioma del dentista y sus preferencias para decidir si corresponde avisarle.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo postgres).
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `ec6d67dd-7c83-4d88-ac76-55f9205bafa6`; `updatedAt: 2026-11-09T17:35:29.822Z`; leído el 2026-11-09. Publicado = borrador.

## Parámetros técnicos

- Reintento: 3 intentos, 3000 ms entre intentos.

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.turno_id, $json.fecha_anterior || '', $json.hora_anterior || '', $json.es_renegociacion === true || $json.es_renegociacion === 'true' ? 'true' : 'false'] }}"
  }
}
```

**`query` literal:**

```sql
WITH ahora AS (
  SELECT (now() AT TIME ZONE 'America/Argentina/Buenos_Aires') AS ts
), t AS (
  SELECT t.id, to_char(t.fecha, 'YYYY-MM-DD') AS fecha,
         to_char(t.hora_inicio, 'HH24:MI') AS hora,
         (t.fecha + t.hora_inicio) AS inicio,
         p.nombre AS paciente, d.numero AS telefono_dentista,
         d.idioma AS idioma_dentista,
         d.aviso_cambios_horas AS horas, tr.nombre AS tratamiento
  FROM turnos t
  JOIN clientes p ON p.id = t.cliente_id
  JOIN clientes d ON d.id = t.dentista_id
  LEFT JOIN tratamientos tr ON tr.id = t.tratamiento_id
  WHERE t.id = $1
), anterior AS (
  SELECT NULLIF($2, '')::date + NULLIF($3, '')::time AS inicio
), reneg AS (
  SELECT ($4 = 'true') OR EXISTS (
    SELECT 1 FROM renegociaciones_activas
    WHERE turno_id = $1 AND estado = 'pendiente'
  ) AS es
)
SELECT t.*, reneg.es AS es_renegociacion,
  ( t.horas > 0 AND (
      reneg.es
      OR (t.horas >= 9999 AND (t.inicio >= a.ts OR an.inicio >= a.ts))
      OR t.inicio BETWEEN a.ts AND a.ts + make_interval(hours => t.horas)
      OR an.inicio BETWEEN a.ts AND a.ts + make_interval(hours => t.horas)
  ) ) IS TRUE AS avisar
FROM t CROSS JOIN ahora a CROSS JOIN anterior an CROSS JOIN reneg;
```

## Expresiones clave

**`options.queryReplacement`**:

```text
={{ [$json.turno_id, $json.fecha_anterior || '', $json.hora_anterior || '', $json.es_renegociacion === true || $json.es_renegociacion === 'true' ? 'true' : 'false'] }}
```

## Comportamiento

Consulta el turno, el idioma del dentista y sus preferencias para decidir si corresponde avisarle.

Evalúa aviso_cambios_horas, el inicio actual y el anterior y si hay renegociación. idioma_dentista se devuelve sin elegir aquí el texto.

## Salidas

Fila con id, fecha, hora, inicio, paciente, telefono_dentista, idioma_dentista, horas, tratamiento, es_renegociacion y avisar. Con 0 filas, alwaysOutputData=true emite un ítem vacío para que corra ¿Avisar?.

## Conexiones

- **Nodo(s) anterior(es)**: `When Executed by Another Workflow` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `¿Avisar?` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

```json
{
  "alwaysOutputData": true,
  "retryOnFail": true,
  "maxTries": 3,
  "waitBetweenTries": 3000
}
```

## Notas / gotchas

La zona de comparación es America/Argentina/Buenos_Aires. No usa el idioma del paciente: prepara un aviso al dentista. La consulta no modifica filas.

## Historial de cambios

- 2026-11-09: Nota creada contra la versión publicada: idioma del dentista y aviso bilingüe (4a).
