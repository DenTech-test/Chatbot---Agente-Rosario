# Nodo 03: Buscar dentistas a avisar

- **ID en n8n**: `9d2b67f2-883e-442e-80d5-e986d84615e0`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Buscar dentistas a avisar
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.
- **Descripción**: Selecciona el dentista del próximo turno confirmado o del último turno no erróneo; si no hay vínculo, selecciona todos. Incluye chatwoot_agent_id.
- **Rol en el sistema**: Armar avisos filtra ítems sin dentista_id y produce sin_dentistas. Los IDs de usuario de Chatwoot se obtienen en ejecución, nunca se fijan en la documentación.
- **Credenciales**: Postgres account (`BxgCJtUlvqAcshZQ`, postgres).
- **Entradas**: `Nota privada en la conversación` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "operation": "executeQuery",
  "query": "WITH proximo AS (\r\n  SELECT dentista_id FROM turnos\r\n  WHERE cliente_id = $1 AND estado = 'confirmado'\r\n    AND (fecha + hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')\r\n  ORDER BY fecha, hora_inicio\r\n  LIMIT 1\r\n), ultimo AS (\r\n  SELECT dentista_id FROM turnos\r\n  WHERE cliente_id = $1 AND estado <> 'error'\r\n  ORDER BY fecha DESC, hora_inicio DESC\r\n  LIMIT 1\r\n), elegido AS (\r\n  SELECT COALESCE((SELECT dentista_id FROM proximo),\r\n                  (SELECT dentista_id FROM ultimo)) AS dentista_id\r\n)\r\nSELECT d.id::int AS dentista_id,\r\n       d.nombre  AS dentista_nombre,\r\n       d.numero  AS telefono,\r\n       d.chatwoot_agent_id AS chatwoot_agent_id,\r\n       (SELECT h.conversation_id FROM mensajes_historial h\r\n         WHERE h.telefono = d.numero\r\n         ORDER BY h.created_at DESC LIMIT 1) AS conversation_id,\r\n       p.nombre          AS paciente_nombre,\r\n       p.nombre_completo AS paciente_nombre_completo,\r\n       p.numero          AS paciente_telefono,\r\n       (SELECT dentista_id FROM elegido) IS NOT NULL AS es_su_dentista\r\nFROM clientes d\r\nLEFT JOIN clientes p ON p.id = $1\r\nWHERE d.rol = 'dentista'\r\n  AND ((SELECT dentista_id FROM elegido) IS NULL\r\n       OR d.id = (SELECT dentista_id FROM elegido))\r\nORDER BY d.id",
  "options": {
    "queryReplacement": "={{ [ Number($('When Executed by Another Workflow').item.json.cliente_id) || 0 ] }}"
  }
}
```


Consulta SQL completa (`parameters.query`):

```sql
WITH proximo AS (
  SELECT dentista_id FROM turnos
  WHERE cliente_id = $1 AND estado = 'confirmado'
    AND (fecha + hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
  ORDER BY fecha, hora_inicio
  LIMIT 1
), ultimo AS (
  SELECT dentista_id FROM turnos
  WHERE cliente_id = $1 AND estado <> 'error'
  ORDER BY fecha DESC, hora_inicio DESC
  LIMIT 1
), elegido AS (
  SELECT COALESCE((SELECT dentista_id FROM proximo),
                  (SELECT dentista_id FROM ultimo)) AS dentista_id
)
SELECT d.id::int AS dentista_id,
       d.nombre  AS dentista_nombre,
       d.numero  AS telefono,
       d.chatwoot_agent_id AS chatwoot_agent_id,
       (SELECT h.conversation_id FROM mensajes_historial h
         WHERE h.telefono = d.numero
         ORDER BY h.created_at DESC LIMIT 1) AS conversation_id,
       p.nombre          AS paciente_nombre,
       p.nombre_completo AS paciente_nombre_completo,
       p.numero          AS paciente_telefono,
       (SELECT dentista_id FROM elegido) IS NOT NULL AS es_su_dentista
FROM clientes d
LEFT JOIN clientes p ON p.id = $1
WHERE d.rol = 'dentista'
  AND ((SELECT dentista_id FROM elegido) IS NULL
       OR d.id = (SELECT dentista_id FROM elegido))
ORDER BY d.id
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Selecciona el dentista del próximo turno confirmado o del último turno no erróneo; si no hay vínculo, selecciona todos. Incluye chatwoot_agent_id.
- **Salidas**: Una fila por dentista, con conversación propia, datos del paciente y es_su_dentista. Con 0 filas, alwaysOutputData=true emite un ítem vacío.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Nota privada en la conversación` | main / 0 | `Buscar dentistas a avisar` / 0 |
| `Buscar dentistas a avisar` | main / 0 | `Armar avisos` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=true`.
- **Notas / gotchas**: Armar avisos filtra ítems sin dentista_id y produce sin_dentistas. Los IDs de usuario de Chatwoot se obtienen en ejecución, nunca se fijan en la documentación.
- **Versión consultada**: `updatedAt=2026-10-19T15:54:12.670Z`; `activeVersionId=9f06d430-5814-4086-9b3b-e072c28d0e38`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Selecciona el dentista del próximo turno confirmado o del último turno no erróneo; si no hay vínculo, selecciona todos. Incluye chatwoot_agent_id.

### Historial anterior
- 2026-10-12: tanda-renegociacion; Selecciona al dentista del próximo turno confirmado comparando fecha y hora en Argentina; en su defecto, el último turno no error; sin turnos, todos los dentistas. Toma su conversación más reciente del historial. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
