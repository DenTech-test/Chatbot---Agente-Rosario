# Nodo 41: Traer horarios de atención

- **ID en n8n**: `8ec942c9-398e-432f-b50d-cf88a702686c`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: `n8n-nodes-base.postgres`, v2.6.
- **Nombre visible**: Traer horarios de atención
- **Grupo funcional**: 2-Paciente — Cerebro del agente.
- **Estado**: Productivo.
- **Descripción**: Lee horarios_atencion_texto, vista de horarios_atencion, solo de dentistas con mostrar_a_pacientes.
- **Rol en el sistema**: Ronda 1: va antes de Edit Fields. Si se pone justo antes del AI Agent, su salida reemplaza el $json de memoria y herramientas y se pierden conversationId/accountId. El prompt lee horarios por nombre.
- **Credenciales**: Postgres account (`BxgCJtUlvqAcshZQ`, postgres).
- **Entradas**: `If: ¿tiene renegociación activa?` (main, output 1 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "operation": "executeQuery",
  "query": "SELECT COALESCE(string_agg(nombre || ': ' || texto, '; ' ORDER BY dentista_id),\n                'sin horarios cargados') AS horarios\nFROM horarios_atencion_texto\nWHERE mostrar_a_pacientes",
  "options": {}
}
```


Consulta SQL completa (`parameters.query`):

```sql
SELECT COALESCE(string_agg(nombre || ': ' || texto, '; ' ORDER BY dentista_id),
                'sin horarios cargados') AS horarios
FROM horarios_atencion_texto
WHERE mostrar_a_pacientes
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Lee horarios_atencion_texto, vista de horarios_atencion, solo de dentistas con mostrar_a_pacientes.
- **Salidas**: Una fila { horarios: string }; sin horarios visibles devuelve 'sin horarios cargados'.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `If: ¿tiene renegociación activa?` | main / 1 | `Traer horarios de atención` / 0 |
| `Traer horarios de atención` | main / 0 | `Edit Fields` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`.
- **Notas / gotchas**: Ronda 1: va antes de Edit Fields. Si se pone justo antes del AI Agent, su salida reemplaza el $json de memoria y herramientas y se pierden conversationId/accountId. El prompt lee horarios por nombre.
- **Versión consultada**: `updatedAt=2026-10-18T19:29:03.895Z`; `activeVersionId=c2cf24db-1dd7-4a8f-999b-b0a4a470d50c`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de horario por dentista; Lee horarios_atencion_texto, vista de horarios_atencion, solo de dentistas con mostrar_a_pacientes.
