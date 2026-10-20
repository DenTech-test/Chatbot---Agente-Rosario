# Nodo 02: Traer agenda del dentista

- **ID en n8n**: `b2c203f0-4113-43ff-8b58-0f5d79b17a3b`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.7.
- **Nombre visible**: Traer agenda del dentista
- **Grupo funcional**: 3-Dentista — Asesor dentista.
- **Estado**: Productivo.
- **Descripción**: Lee el texto del horario del dentista desde horarios_atencion_texto y conserva los indicadores de cierre y lista pendientes.
- **Rol en el sistema**: Sin fila de clientes y sin alwaysOutputData, la consulta devuelve 0 ítems y el recorrido no sigue. COALESCE cubre la falta del horario, no la falta del cliente.
- **Credenciales**: Postgres account (`BxgCJtUlvqAcshZQ`, postgres).
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "operation": "executeQuery",
  "query": "SELECT COALESCE((SELECT v.texto FROM horarios_atencion_texto v WHERE v.dentista_id = c.id), 'sin horario cargado') AS horario_atencion,\n  EXISTS (\n    SELECT 1 FROM turnos t\n    WHERE t.dentista_id = c.id AND t.estado = 'confirmado'\n      AND t.fecha >= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - 3\n      AND (t.fecha + t.hora_fin) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')\n  ) AS cierre_pendiente,\n  EXISTS (\n    SELECT 1 FROM listas_compra l\n    JOIN consultorios co ON co.id = l.consultorio_id\n    WHERE l.consultorio_id = c.consultorio_id\n      AND l.estado = 'pendiente'\n      AND co.avisos_stock_activos\n  ) AS lista_pendiente\nFROM clientes c WHERE c.id = $1",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id] }}"
  }
}
```


Consulta SQL completa (`parameters.query`):

```sql
SELECT COALESCE((SELECT v.texto FROM horarios_atencion_texto v WHERE v.dentista_id = c.id), 'sin horario cargado') AS horario_atencion,
  EXISTS (
    SELECT 1 FROM turnos t
    WHERE t.dentista_id = c.id AND t.estado = 'confirmado'
      AND t.fecha >= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date - 3
      AND (t.fecha + t.hora_fin) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
  ) AS cierre_pendiente,
  EXISTS (
    SELECT 1 FROM listas_compra l
    JOIN consultorios co ON co.id = l.consultorio_id
    WHERE l.consultorio_id = c.consultorio_id
      AND l.estado = 'pendiente'
      AND co.avisos_stock_activos
  ) AS lista_pendiente
FROM clientes c WHERE c.id = $1
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Lee el texto del horario del dentista desde horarios_atencion_texto y conserva los indicadores de cierre y lista pendientes.
- **Salidas**: { horario_atencion: string, cierre_pendiente: boolean, lista_pendiente: boolean }. Sin texto: 'sin horario cargado'.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `When Executed by Another Workflow` | main / 0 | `Traer agenda del dentista` / 0 |
| `Traer agenda del dentista` | main / 0 | `Edit Fields` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`.
- **Notas / gotchas**: Sin fila de clientes y sin alwaysOutputData, la consulta devuelve 0 ítems y el recorrido no sigue. COALESCE cubre la falta del horario, no la falta del cliente.
- **Versión consultada**: `updatedAt=2026-10-18T19:24:54.858Z`; `activeVersionId=f8bc3048-f8b3-49fa-b744-ff5517e31a3b`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de horario por dentista; Lee el texto del horario del dentista desde horarios_atencion_texto y conserva los indicadores de cierre y lista pendientes.
