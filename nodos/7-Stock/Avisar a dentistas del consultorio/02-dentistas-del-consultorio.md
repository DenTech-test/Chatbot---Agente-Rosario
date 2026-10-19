# Nodo 02: Dentistas del consultorio

- **ID en n8n**: `50bb5f6c-e11e-4deb-8f7a-ef2e25164ecf`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Dentistas del consultorio
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:39:34.986Z`. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Busca dentistas del consultorio con avisos_stock_activos y su conversación más reciente en mensajes_historial; excluye al dentista indicado (0 no excluye a nadie).
- **Rol en el sistema**: Busca dentistas del consultorio con avisos_stock_activos y su conversación más reciente en mensajes_historial; excluye al dentista indicado (0 no excluye a nadie).
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → entrada 0)

## Parámetros técnicos

- Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$json.consultorio_id, $json.excepto_dentista_id || 0] }}"
  }
}
```

**`query` literal:**

```sql
SELECT d.id::int AS dentista_id,
       d.nombre  AS dentista_nombre,
       d.numero  AS telefono,
       (SELECT h.conversation_id
          FROM mensajes_historial h
         WHERE h.telefono = d.numero
         ORDER BY h.created_at DESC
         LIMIT 1) AS conversation_id
FROM clientes d
JOIN consultorios c ON c.id = d.consultorio_id
WHERE d.rol = 'dentista'
  AND c.id = $1::int
  AND c.avisos_stock_activos
  AND d.id <> $2::bigint
ORDER BY d.id
```

## Expresiones clave

**`options.queryReplacement`**:

```text
={{ [$json.consultorio_id, $json.excepto_dentista_id || 0] }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Busca dentistas del consultorio con avisos_stock_activos y su conversación más reciente en mensajes_historial; excluye al dentista indicado (0 no excluye a nadie).

## Salidas

Un ítem por dentista `{dentista_id, dentista_nombre, telefono, conversation_id}`; conversation_id es text y puede ser null. Sin destinatarios, ítem vacío.

`¿Hay a quién avisar?` (main, output 0 → entrada 0)

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Conexiones

- **Nodo(s) anterior(es)**: `When Executed by Another Workflow` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `¿Hay a quién avisar?` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "alwaysOutputData": true
}
```


- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
