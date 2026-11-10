# Nodo 03: Edit Fields

- **ID en n8n**: `a52a471a-ec79-411c-970d-6e1f5bb6e42c`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: `n8n-nodes-base.set`, v3.5.
- **Nombre visible**: Edit Fields
- **Grupo funcional**: 3-Dentista — Asesor dentista.
- **Estado**: Productivo.
- **Descripción**: Rearma el contexto del dentista y agrega horario_atencion en lugar de dias_atencion y hora_atencion_inicio/fin.
- **Rol en el sistema**: Preparar Asesor copia ...base desde Edit Fields; así horario_atencion llega al AI Agent sin cambiar ese Code.
- **Credenciales**: N/A.
- **Entradas**: `Traer agenda del dentista` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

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
        "id": "horario-atencion",
        "name": "horario_atencion",
        "type": "string",
        "value": "={{ $json.horario_atencion }}"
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
      },
      {
        "id": "idioma",
        "name": "idioma",
        "type": "string",
        "value": "={{ $('When Executed by Another Workflow').item.json.idioma || 'es-AR' }}"
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Asigna `idioma` como string desde el trigger con `|| 'es-AR'`;  Rearma el contexto del dentista y agrega horario_atencion en lugar de dias_atencion y hora_atencion_inicio/fin.
- **Salidas**: Diez campos: dentista_id, nombre, chatInput, conversationId, contextoTemporal, rol, horario_atencion, cierre_pendiente, lista_pendiente, idioma.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Traer agenda del dentista` | main / 0 | `Edit Fields` / 0 |
| `Edit Fields` | main / 0 | `Último mensaje del bot` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: Preparar Asesor copia ...base desde Edit Fields; así horario_atencion llega al AI Agent sin cambiar ese Code.
- **Versión consultada**: `updatedAt=2026-10-18T19:24:54.858Z`; `activeVersionId=f8bc3048-f8b3-49fa-b744-ff5517e31a3b`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-11-10 (escalón 4b del portugués): Asigna `idioma` con default `es-AR`; conserva los nueve campos anteriores. Publicado `bdb52fa4-763f-44f4-8369-1ea7d5b4ee86` = borrador; `updatedAt: 2026-11-10T11:24:11.450Z`. Leído con n8n-nativo; conexiones sin cambios.
  - 2026-10-20: documentación del publicado de horario por dentista; Rearma el contexto del dentista y agrega horario_atencion en lugar de dias_atencion y hora_atencion_inicio/fin.
