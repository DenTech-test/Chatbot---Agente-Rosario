# Nodo 17: Traer horario del dentista

- **ID en n8n**: `df7a6bcc-e894-4faf-81e7-968f85d1aa04`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.6.
- **Nombre visible**: Traer horario del dentista
- **Grupo funcional**: 5-Renegociación — Renegociación de turno.
- **Estado**: Productivo.
- **Descripción**: Lee el horario del dentista de horarios_atencion_texto, vista de horarios_atencion.
- **Rol en el sistema**: SELECT escalar con COALESCE siempre devuelve una fila; no requiere alwaysOutputData.
- **Credenciales**: Postgres account (`BxgCJtUlvqAcshZQ`, postgres).
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "operation": "executeQuery",
  "query": "SELECT COALESCE((SELECT texto FROM horarios_atencion_texto WHERE dentista_id = $1),\n                'sin horario cargado') AS horario_atencion",
  "options": {
    "queryReplacement": "={{ [$json.dentista_id] }}"
  }
}
```


Consulta SQL completa (`parameters.query`):

```sql
SELECT COALESCE((SELECT texto FROM horarios_atencion_texto WHERE dentista_id = $1),
                'sin horario cargado') AS horario_atencion
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Lee el horario del dentista de horarios_atencion_texto, vista de horarios_atencion.
- **Salidas**: Una fila { horario_atencion: string }; sin horario devuelve 'sin horario cargado'.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `When Executed by Another Workflow` | main / 0 | `Traer horario del dentista` / 0 |
| `Traer horario del dentista` | main / 0 | `Contexto temporal` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`.
- **Notas / gotchas**: SELECT escalar con COALESCE siempre devuelve una fila; no requiere alwaysOutputData.
- **Versión consultada**: `updatedAt=2026-10-18T19:24:55.129Z`; `activeVersionId=0f0ef299-f921-4070-9ca5-36e5786c4dad`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de horario por dentista; Lee el horario del dentista de horarios_atencion_texto, vista de horarios_atencion.
