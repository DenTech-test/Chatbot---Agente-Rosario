# Nodo 05: ¿Tiene asignado?

- **ID en n8n**: `29684ba0-45e9-4a42-9f01-e0fd298a904c`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Tiene asignado?
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Decide con tiene_asignado del evento si debe quitar la asignación.
- **Rol en el sistema**: Lee Datos de la charla por nombre para no depender del resultado de Redis.
- **Credenciales**: N/A.
- **Entradas**: `Borrar silencio del bot` (main, output 0 → input 0); `Borrar silencio del bot` (main, output 1 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "strict",
      "version": 3
    },
    "conditions": [
      {
        "leftValue": "={{ $('Datos de la charla').item.json.tiene_asignado }}",
        "rightValue": "",
        "operator": {
          "type": "boolean",
          "operation": "true",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Decide con tiene_asignado del evento si debe quitar la asignación.
- **Salidas**: True (0) a Sacar asignación; false (1) a Leer etiquetas actuales.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Borrar silencio del bot` | main / 0 | `¿Tiene asignado?` / 0 |
| `Borrar silencio del bot` | main / 1 | `¿Tiene asignado?` / 0 |
| `¿Tiene asignado?` | main / 0 | `Sacar asignación` / 0 |
| `¿Tiene asignado?` | main / 1 | `Leer etiquetas actuales` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: Lee Datos de la charla por nombre para no depender del resultado de Redis.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Decide con tiene_asignado del evento si debe quitar la asignación.
