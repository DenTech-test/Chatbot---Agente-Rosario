# Nodo 22: ¿Comprobó la obra social?

- **ID en n8n**: `23d74dbb-0ce3-4cff-8589-447b4ad0c805`
- **Workflow / archivo**: "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Comprobó la obra social?
- **Grupo funcional**: Validación de obra social
- **Estado**: Productivo

- **Descripción**:
  Comprueba que la consulta de obra social realmente respondió (que `filtra` es un booleano) antes de decidir con ese dato.

- **Rol en el sistema**:
  Separa "no se pudo comprobar" de "se comprobó y dio que no filtra". Sin este If, una falla de la consulta (que sigue por la salida regular por `onError: continueRegularOutput`) se confundiría con "no hay restricción" y se agendaría igual.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ filtra, obra_social, aceptan_ids }` o un ítem de error, desde `¿Toma su obra social?` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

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
        "id": "comprobo-obra-social",
        "leftValue": "={{ typeof $json.filtra === 'boolean' }}",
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

- **Expresiones clave**:

```text
={{ typeof $json.filtra === 'boolean' }}
```

  - `true` si la consulta devolvió `filtra` como booleano; `false` si falta (ítem de error).

- **Comportamiento**:
  Rama true: sigue a `¿Dentista compatible?`. Rama false: responde `error_obra_social` sin agendar nada.

- **Salidas**:
  - El ítem entrante, sin transformar; solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Toma su obra social?` (`main`, output 0 → input 0).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `typeof $json.filtra === 'boolean'` | `¿Dentista compatible?` |
    | Output 1 (false) | `filtra` no es booleano (la consulta falló) | `Responder error de obra social` |

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n). Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**:
  Con `typeValidation: strict`, la condición evalúa un booleano calculado (`typeof ...`) en vez de `$json.filtra` directo.

- **Historial de cambios**:
  - 2026-11-11: nodo documentado por primera vez, cotejado con n8n-nativo (versión `1a17130e-644e-4dce-b275-ae81dacc5f9c` "Obra social ronda 1: comprobar antes de agendar", `updatedAt` `2026-11-01T18:33:59.603Z`, publicado = borrador). Nodo agregado en esa versión.
