# Nodo 11: ¿Tiene la etiqueta de derivación?

- **ID en n8n**: `a4301482-e2ac-483f-bc29-e10c46dea0a5`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Tiene la etiqueta de derivación?
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.
- **Descripción**: Comprueba necesita-dentista en payload de las etiquetas.
- **Rol en el sistema**: La ausencia de payload equivale a lista vacía.
- **Credenciales**: N/A.
- **Entradas**: `Leer etiquetas de la charla` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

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
- **Comportamiento**: Comprueba necesita-dentista en payload de las etiquetas.
- **Salidas**: True (0): asigna; false (1): avisa asignación pendiente.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Leer etiquetas de la charla` | main / 0 | `¿Tiene la etiqueta de derivación?` / 0 |
| `¿Tiene la etiqueta de derivación?` | main / 0 | `Asignar la charla al dentista` / 0 |
| `¿Tiene la etiqueta de derivación?` | main / 1 | `Avisar asignación pendiente` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: La ausencia de payload equivale a lista vacía.
- **Versión consultada**: `updatedAt=2026-10-19T15:54:12.670Z`; `activeVersionId=9f06d430-5814-4086-9b3b-e072c28d0e38`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Comprueba necesita-dentista en payload de las etiquetas.
