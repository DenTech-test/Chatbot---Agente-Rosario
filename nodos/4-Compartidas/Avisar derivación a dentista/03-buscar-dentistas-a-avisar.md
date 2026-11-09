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

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `5271e18d-28c0-44eb-8580-9eafa55d336a`; `updatedAt: 2026-11-09T17:35:43.630Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

- Reintento: 3 intentos, 3000 ms entre intentos.

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [ Number($('When Executed by Another Workflow').item.json.cliente_id) || 0 ] }}"
  }
}
```

**`query` literal:**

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
       d.idioma  AS idioma,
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

- **Expresiones clave**:

**`options.queryReplacement`**:

```text
={{ [ Number($('When Executed by Another Workflow').item.json.cliente_id) || 0 ] }}
```

- **Comportamiento**: Selecciona el dentista del próximo turno confirmado o del último turno no erróneo; si no hay vínculo, selecciona todos. Incluye chatwoot_agent_id.

La consulta agrega el idioma del dentista y Armar avisos elige portugués solo con pt-BR. Conserva motivo y asignación de Chatwoot; traduce el motivo vacío a sem detalhes.
- **Salidas**: Una fila por dentista, con conversación propia, datos del paciente y es_su_dentista. Con 0 filas, alwaysOutputData=true emite un ítem vacío.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Nota privada en la conversación` | main / 0 | `Buscar dentistas a avisar` / 0 |
| `Buscar dentistas a avisar` | main / 0 | `Armar avisos` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=true`.
- **Notas / gotchas**: Armar avisos filtra ítems sin dentista_id y produce sin_dentistas. Los IDs de usuario de Chatwoot se obtienen en ejecución, nunca se fijan en la documentación.
- **Versión consultada**: publicado = borrador; `updatedAt=2026-11-09T17:35:43.630Z`; `activeVersionId=5271e18d-28c0-44eb-8580-9eafa55d336a`; leído con n8n-nativo el 2026-11-09.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Selecciona el dentista del próximo turno confirmado o del último turno no erróneo; si no hay vínculo, selecciona todos. Incluye chatwoot_agent_id.

### Historial anterior
- 2026-10-12: tanda-renegociacion; Selecciona al dentista del próximo turno confirmado comparando fecha y hora en Argentina; en su defecto, el último turno no error; sin turnos, todos los dentistas. Toma su conversación más reciente del historial. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
