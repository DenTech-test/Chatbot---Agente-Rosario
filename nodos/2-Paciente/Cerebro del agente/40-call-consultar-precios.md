# Nodo 40: Call 'Consultar precios'

- **ID en n8n**: `e85a3e6a-9e51-4105-9a28-9251c50ab4ea`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: `@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2.
- **Nombre visible**: Call 'Consultar precios'
- **Grupo funcional**: Tool del agente de pacientes — consulta de precios.
- **Estado**: Productivo (publicado).
- **Descripción**: Invoca Consultar precios cuando el paciente pregunta cuánto sale un tratamiento o pide la lista.
- **Rol en el sistema**: Obtiene importes reales ya formateados para el pipeline 10 del prompt v40.
- **Credenciales**: N/A directamente; Postgres está en el sub-workflow.
- **Entradas**: `tratamiento_id` numérico elegido por el modelo; 0 para todos.
- **Parámetros técnicos** (completos):

```json
{
  "description": "Devuelve el precio de un tratamiento con la plata ya escrita: el precio general (precio_general_texto, tipo_general), el de cada dentista que cobra distinto (por_dentista, con su tipo), si cubre a todos los dentistas (cubre_a_todos) y, si varía, el rango (desde_texto, hasta_texto). Con tratamiento_id 0 devuelve todos. Si no hay precio cargado devuelve sin_precio: true. Usar solo cuando el paciente pregunta cuánto sale algo.",
  "workflowId": {
    "__rl": true,
    "value": "8zsPQItpmQqBjxc6",
    "mode": "list",
    "cachedResultUrl": "/workflow/8zsPQItpmQqBjxc6",
    "cachedResultName": "Consultar precios"
  },
  "workflowInputs": {
    "mappingMode": "defineBelow",
    "value": {
      "tratamiento_id": "={{ $fromAI('tratamiento_id', 'tratamiento_id de la tabla de tratamientos; 0 si pide la lista entera de precios', 'number') }}"
    },
    "matchingColumns": [
      "tratamiento_id"
    ],
    "schema": [
      {
        "id": "tratamiento_id",
        "displayName": "tratamiento_id",
        "required": false,
        "defaultMatch": false,
        "display": true,
        "canBeUsedToMatch": true,
        "type": "number",
        "removed": false
      }
    ],
    "attemptToConvertTypes": false,
    "convertFieldsToString": false
  }
}
```

- **Expresiones clave** (literal):

```text
={{ $fromAI('tratamiento_id', 'tratamiento_id de la tabla de tratamientos; 0 si pide la lista entera de precios', 'number') }}
```

- **Comportamiento**: La tool consulta; el prompt elige el precio general, el del dentista o el rango y deriva si falta el precio. Nunca informa precios por iniciativa propia.
- **Salidas**: Una fila por tratamiento: `tratamiento`, `cubre_a_todos` (hay precio general), `precio_general_texto`, `tipo_general`, `por_dentista: [{ dentista, dentista_id, precio_texto, tipo }]`, `varia_por_dentista`, `desde_texto` y `hasta_texto`. Sin filas: `{ sin_precio: true, mensaje: "No hay precio cargado para ese tratamiento." }`.
- **Conexiones**:
  - Nodo(s) anterior(es): N/A (subnodo de herramienta).
  - `Call 'Consultar precios'` output `ai_tool` 0 → `AI Agent` input `ai_tool` 0.
  - `Call 'Consultar precios'` output `ai_tool` 0 → `AI Agent(reintento)` input `ai_tool` 0.
- **Manejo de errores (configuración)**: N/A (por defecto; sin `retryOnFail`, `onError` ni salida de error propios). Los reintentos de la lectura están en `Precios del tratamiento`.
- **Notas / gotchas**: El enlace al agente de reintento existe aunque su cadena principal está desconectada. `attemptToConvertTypes: false`, `convertFieldsToString: false`; input numérico.
- **Historial de cambios**:
  - 2026-10-18: nodo nuevo, leído de n8n-nativo; publicado = borrador, `updatedAt` `2026-10-18T17:21:11.434Z`.

## Sub-workflow invocado

- **Workflow invocado**: Consultar precios (`8zsPQItpmQqBjxc6`).
- **Tools que expone**: N/A; trigger + Postgres + Code.
- **Input que espera**: `{ tratamiento_id: number }`; `0` para todos.
- **Output que devuelve**: contrato completo en `nodos/2-Paciente/Consultar precios/workflow.md`; importes como texto, cobertura general, precios por dentista y rango; o `sin_precio`.

