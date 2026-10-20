# Nodo 08: ¿Tiene la etiqueta?

- **ID en n8n**: `c27431fd-3657-4411-b6e8-68371bbc9cdb`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Tiene la etiqueta?
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Busca necesita-dentista en las etiquetas actuales.
- **Rol en el sistema**: Sin etiqueta no hace POST; evita una escritura innecesaria.
- **Credenciales**: N/A.
- **Entradas**: `Leer etiquetas actuales` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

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
        "leftValue": "={{ ($json.payload || []).includes('necesita-dentista') }}",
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
- **Comportamiento**: Busca necesita-dentista en las etiquetas actuales.
- **Salidas**: True (0) a Sacar etiqueta necesita-dentista; false (1) termina.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Leer etiquetas actuales` | main / 0 | `¿Tiene la etiqueta?` / 0 |
| `¿Tiene la etiqueta?` | main / 0 | `Sacar etiqueta necesita-dentista` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: Sin etiqueta no hace POST; evita una escritura innecesaria.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Busca necesita-dentista en las etiquetas actuales.
