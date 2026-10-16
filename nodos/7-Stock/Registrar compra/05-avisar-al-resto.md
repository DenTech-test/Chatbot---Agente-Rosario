# Nodo 05: ¿Avisar al resto?

- **ID en n8n**: `4de1e69d-0358-49f4-9ca6-8a8106957596`
- **Workflow / archivo**: Registrar compra (`nYSR0XPXOvnZEz0b`).
- **Tipo**: `n8n-nodes-base.if` (v2.3).
- **Nombre visible**: ¿Avisar al resto?
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:28.451Z`. Productivo; versión publicada `8cbeed6c-642a-4018-a567-a2a0dd98c969`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Si texto no está vacío envía el aviso al resto; en otro caso pasa directo a Armar respuesta.
- **Rol en el sistema**: Si texto no está vacío envía el aviso al resto; en otro caso pasa directo a Armar respuesta.
- **Credenciales**: N/A.
- **Entradas**: `Preparar aviso al resto` (main, output 0 → entrada 0)

## Parámetros técnicos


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
        "id": "condition-0",
        "leftValue": "={{ $json.texto }}",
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
={{ $json.texto }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Si texto no está vacío envía el aviso al resto; en otro caso pasa directo a Armar respuesta.

## Salidas

Conserva el ítem de Preparar aviso al resto. True (0) envía; false (1) arma respuesta directamente.

`Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0); `Armar respuesta` (main, output 1 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Preparar aviso al resto` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0); `Armar respuesta` (main, output 1 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

La sincronización está fijada en consultorio 1; revisar antes de incorporar otro consultorio. La escritura de compra ya ocurrió si Sheets falla después. El resultado usa campos originales del nodo SQL, no la salida de Sheets.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:28.451Z`.
