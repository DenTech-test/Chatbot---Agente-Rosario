# Nodo 02: Dentistas del consultorio

- **ID en n8n**: `50bb5f6c-e11e-4deb-8f7a-ef2e25164ecf`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Dentistas del consultorio
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo.


- **Descripción**: Busca dentistas del consultorio con avisos_stock_activos y su conversación más reciente en mensajes_historial; excluye al dentista indicado (0 no excluye a nadie).
- **Rol en el sistema**: Busca dentistas del consultorio con avisos_stock_activos y su conversación más reciente en mensajes_historial; excluye al dentista indicado (0 no excluye a nadie).
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `7fadd39a-5964-436d-b877-6da88847858b`; `updatedAt: 2026-11-09T17:34:36.592Z`; leído el 2026-11-09. Publicado = borrador.

## Parámetros técnicos

- Reintento: 3 intentos, 3000 ms entre intentos.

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
       d.idioma  AS idioma,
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

## Comportamiento

Cada fila agrega idioma, tomado del dentista destinatario.

Busca dentistas del consultorio con avisos_stock_activos y su conversación más reciente en mensajes_historial; excluye al dentista indicado (0 no excluye a nadie).

## Salidas

Un ítem por dentista `{dentista_id, dentista_nombre, telefono, idioma, conversation_id}`; conversation_id es text y puede ser null. Sin destinatarios, ítem vacío.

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

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
