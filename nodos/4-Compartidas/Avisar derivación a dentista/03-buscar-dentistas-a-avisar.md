# Nodo 03: Buscar dentistas a avisar

- **ID en n8n**: `9d2b67f2-883e-442e-80d5-e986d84615e0`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Buscar dentistas a avisar
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.

- **Descripción**: Selecciona al dentista del próximo turno confirmado comparando fecha y hora en Argentina; en su defecto, el último turno no error; sin turnos, todos los dentistas. Toma su conversación más reciente del historial.

- **Rol en el sistema**: Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**: Respuesta HTTP (o error) de la nota privada; usa `cliente_id` directamente del trigger para la consulta.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [ Number($('When Executed by Another Workflow').item.json.cliente_id) || 0 ] }}"
  }
}
```

`query` completo:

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

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ [ Number($('When Executed by Another Workflow').item.json.cliente_id) || 0 ] }}
```

- **Comportamiento**: Selecciona al dentista del próximo turno confirmado comparando fecha y hora en Argentina; en su defecto, el último turno no error; sin turnos, todos los dentistas. Toma su conversación más reciente del historial.

- **Salidas**: Filas devueltas por la consulta o resultado de escritura. Con 0 filas emite un ítem vacío y los sucesores pueden correr. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Nota privada en la conversación` | `main` / 0 | `Buscar dentistas a avisar` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar dentistas a avisar` | `main` / 0 | `Armar avisos` / 0 |

- **Manejo de errores (configuración)**:
  - {"alwaysOutputData": true}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Workflow asíncrono con `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error); el llamador no espera su resultado. Sin turnos del paciente, el aviso puede llegar a todos los dentistas.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Selecciona al dentista del próximo turno confirmado comparando fecha y hora en Argentina; en su defecto, el último turno no error; sin turnos, todos los dentistas. Toma su conversación más reciente del historial. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
