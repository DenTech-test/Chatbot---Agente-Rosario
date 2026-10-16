# Nodo 03: ¿Hay a quién avisar?

- **ID en n8n**: `cc40f423-91bb-4f15-aeab-b0d5ca4ce157`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Hay a quién avisar?
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T16:39:34.986Z`. Productivo; versión publicada `578001ee-3de3-479c-882a-54e731159b87`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Exige dentista_id y texto no vacío. Verdadero recorre dentistas; falso devuelve el resumen sin enviar.
- **Rol en el sistema**: Exige dentista_id y texto no vacío. Verdadero recorre dentistas; falso devuelve el resumen sin enviar.
- **Credenciales**: N/A.
- **Entradas**: `Dentistas del consultorio` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "loose",
      "version": 3
    },
    "conditions": [
      {
        "id": "condition-0",
        "leftValue": "={{ $json.dentista_id }}",
        "rightValue": "",
        "operator": {
          "type": "number",
          "operation": "exists",
          "singleValue": true
        }
      },
      {
        "id": "condition-1",
        "leftValue": "={{ $('When Executed by Another Workflow').first().json.texto }}",
        "rightValue": "",
        "operator": {
          "type": "string",
          "operation": "notEmpty",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```

## Expresiones clave

**`conditions.conditions[0].leftValue`**:

```text
={{ $json.dentista_id }}
```

**`conditions.conditions[1].leftValue`**:

```text
={{ $('When Executed by Another Workflow').first().json.texto }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Exige dentista_id y texto no vacío. Verdadero recorre dentistas; falso devuelve el resumen sin enviar.

## Salidas

Conserva el ítem del SELECT; salida 0 si hay dentista y texto, salida 1 si falta alguno.

`Loop Over Items` (main, output 0 → entrada 0); `Resumen` (main, output 1 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Dentistas del consultorio` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Loop Over Items` (main, output 0 → entrada 0); `Resumen` (main, output 1 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
