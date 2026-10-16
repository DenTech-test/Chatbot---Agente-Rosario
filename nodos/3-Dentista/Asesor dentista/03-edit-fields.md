# Nodo 03: Edit Fields

- **ID en n8n**: `a52a471a-ec79-411c-970d-6e1f5bb6e42c`
- **Workflow / archivo**: Asesor dentista (`ATCmt3cnHKezcwZw`).
- **Tipo**: `n8n-nodes-base.set` (v3.5).
- **Nombre visible**: Edit Fields
- **Grupo funcional**: Clasificación stock/agenda.
- **Estado**: Productivo; versión publicada `9c00d238-9ab7-4147-91ba-83e427598553`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-14T22:58:07.724Z`. Productivo; versión publicada `9c00d238-9ab7-4147-91ba-83e427598553`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Reconstruye el contexto de entrada y horario del dentista y conserva cierre_pendiente y lista_pendiente como booleanos; no incluye automáticamente otros campos.
- **Rol en el sistema**: Reconstruye el contexto de entrada y horario del dentista y conserva cierre_pendiente y lista_pendiente como booleanos; no incluye automáticamente otros campos.
- **Credenciales**: N/A.
- **Entradas**: `Traer agenda del dentista` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "assignments": {
    "assignments": [
      {
        "id": "4db7aef0-27ee-4d62-9a03-7cb71ec09be2",
        "name": "dentista_id",
        "value": "={{ $('When Executed by Another Workflow').item.json.dentista_id }}",
        "type": "number"
      },
      {
        "id": "d37690d2-6c00-4683-8c8c-f925c5e1ff52",
        "name": "nombre",
        "value": "={{ $('When Executed by Another Workflow').item.json.nombre }}",
        "type": "string"
      },
      {
        "id": "3b516841-3772-40bb-8b7e-037500d24974",
        "name": "chatInput",
        "value": "={{ $('When Executed by Another Workflow').item.json.chatInput }}",
        "type": "string"
      },
      {
        "id": "9ca98e34-8058-464f-ae84-6f8cdb43d3b8",
        "name": "conversationId",
        "value": "={{ $('When Executed by Another Workflow').item.json.conversationId }}",
        "type": "string"
      },
      {
        "id": "866ac7c6-4275-4af1-9933-1395483b7521",
        "name": "contextoTemporal",
        "value": "={{ $('When Executed by Another Workflow').item.json.contextoTemporal }}",
        "type": "string"
      },
      {
        "id": "5ff5b620-9ed1-4369-a627-c27e840faa56",
        "name": "rol",
        "value": "={{ $('When Executed by Another Workflow').item.json.rol }}",
        "type": "string"
      },
      {
        "id": "61ce7e43-61a7-46a6-9133-ebea6481cde0",
        "name": "dias_atencion",
        "value": "={{ $json.dias_atencion }}",
        "type": "string"
      },
      {
        "id": "8b85255a-66f0-4728-ae47-c86cf1cd6874",
        "name": "hora_atencion_inicio",
        "value": "={{ $json.hora_atencion_inicio }}",
        "type": "string"
      },
      {
        "id": "13388ee0-3235-463f-831b-c4c897f2317a",
        "name": "hora_atencion_fin",
        "value": "={{ $json.hora_atencion_fin }}",
        "type": "string"
      },
      {
        "id": "7b724518-5960-4c74-9d6a-57702edfdaae",
        "name": "cierre_pendiente",
        "value": "={{ $json.cierre_pendiente }}",
        "type": "boolean"
      },
      {
        "id": "stock-lista-pendiente",
        "name": "lista_pendiente",
        "type": "boolean",
        "value": "={{ $json.lista_pendiente }}"
      }
    ]
  },
  "options": {}
}
```

## Expresiones clave

**`assignments.assignments[0].value`**:

```text
={{ $('When Executed by Another Workflow').item.json.dentista_id }}
```

**`assignments.assignments[1].value`**:

```text
={{ $('When Executed by Another Workflow').item.json.nombre }}
```

**`assignments.assignments[2].value`**:

```text
={{ $('When Executed by Another Workflow').item.json.chatInput }}
```

**`assignments.assignments[3].value`**:

```text
={{ $('When Executed by Another Workflow').item.json.conversationId }}
```

**`assignments.assignments[4].value`**:

```text
={{ $('When Executed by Another Workflow').item.json.contextoTemporal }}
```

**`assignments.assignments[5].value`**:

```text
={{ $('When Executed by Another Workflow').item.json.rol }}
```

**`assignments.assignments[6].value`**:

```text
={{ $json.dias_atencion }}
```

**`assignments.assignments[7].value`**:

```text
={{ $json.hora_atencion_inicio }}
```

**`assignments.assignments[8].value`**:

```text
={{ $json.hora_atencion_fin }}
```

**`assignments.assignments[9].value`**:

```text
={{ $json.cierre_pendiente }}
```

**`assignments.assignments[10].value`**:

```text
={{ $json.lista_pendiente }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Reconstruye el contexto de entrada y horario del dentista y conserva cierre_pendiente y lista_pendiente como booleanos; no incluye automáticamente otros campos.

## Salidas

Un ítem con 11 campos: `{dentista_id, nombre, chatInput, conversationId, contextoTemporal, rol, dias_atencion, hora_atencion_inicio, hora_atencion_fin, cierre_pendiente, lista_pendiente}`.

`Último mensaje del bot` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Traer agenda del dentista` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Último mensaje del bot` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-14T22:58:07.724Z`.
