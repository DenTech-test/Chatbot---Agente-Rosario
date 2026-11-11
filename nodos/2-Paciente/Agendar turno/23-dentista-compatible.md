# Nodo 23: ¿Dentista compatible?

- **ID en n8n**: `e4c370a8-9018-4513-9da7-9d3d8da2c44b`
- **Workflow / archivo**: "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: If (`n8n-nodes-base.if`, v2.3)
- **Nombre visible**: ¿Dentista compatible?
- **Grupo funcional**: Validación de obra social
- **Estado**: Productivo

- **Descripción**:
  Decide si el dentista elegido atiende la obra social del paciente. Si no hay filtro, deja pasar.

- **Rol en el sistema**:
  Es la barrera que impide agendar con un dentista que no toma la obra social del paciente (devuelve `no_toma_obra_social` al agente para que ofrezca otro dentista o venir como particular).

- **Credenciales**: N/A.

- **Entradas**:
  - `{ filtra, obra_social, aceptan_ids }` desde `¿Comprobó la obra social?` (`main`, output 0 → input 0). `dentista_id` se lee del trigger por nombre.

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
        "id": "dentista-compatible",
        "leftValue": "={{ $json.filtra !== true || (Array.isArray($json.aceptan_ids) ? $json.aceptan_ids : JSON.parse($json.aceptan_ids || '[]')).map(Number).includes(Number($('Agendar turno').item.json.dentista_id)) }}",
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
={{ $json.filtra !== true || (Array.isArray($json.aceptan_ids) ? $json.aceptan_ids : JSON.parse($json.aceptan_ids || '[]')).map(Number).includes(Number($('Agendar turno').item.json.dentista_id)) }}
```

  - Es `true` si `filtra` no es `true` (sin restricción) o si `dentista_id` está en `aceptan_ids`. `aceptan_ids` se acepta como arreglo o como texto JSON.

- **Comportamiento**:
  Rama true: sigue a `Revalidar slot libre`. Rama false: responde `no_toma_obra_social` sin agendar.

- **Salidas**:
  - El ítem entrante, sin transformar; solo enruta.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Comprobó la obra social?` (`main`, output 0 → input 0).
  - Nodo(s) siguiente(s):

    | Rama / output | Condición | Nodo destino |
    |---|---|---|
    | Output 0 (true) | `filtra !== true` o el dentista está en `aceptan_ids` | `Revalidar slot libre` |
    | Output 1 (false) | `filtra === true` y el dentista no está en `aceptan_ids` | `Responder no toma su obra social` |

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n). Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**:
  - Si `aceptan_ids` llega como texto que no es JSON válido, la expresión falla y detiene el workflow; no se contempla ese caso (la consulta lo devuelve como `jsonb`).
  - Con `filtra: true` y `aceptan_ids` vacío, ningún dentista es compatible.

- **Historial de cambios**:
  - 2026-11-11: nodo documentado por primera vez, cotejado con n8n-nativo (versión `1a17130e-644e-4dce-b275-ae81dacc5f9c` "Obra social ronda 1: comprobar antes de agendar", `updatedAt` `2026-11-01T18:33:59.603Z`, publicado = borrador). Nodo agregado en esa versión.
