# Nodo 07: Enviar al dentista

- **ID en n8n**: `b3edc267-c78d-45ca-a765-cc9a5ba6119f`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.httpRequest` (v4.5).
- **Nombre visible**: Enviar al dentista
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo.


- **Descripción**: Envía texto al hilo de Chatwoot. La salida 0 guarda historial; la salida 1 avisa la falla por Telegram.
- **Rol en el sistema**: Envía texto al hilo de Chatwoot. La salida 0 guarda historial; la salida 1 avisa la falla por Telegram.
- **Credenciales**: Header Auth - Agent Bot (Recepción Anterior) (id `FYcxpI51skYx27JV`, tipo `httpHeaderAuth`).
- **Entradas**: `¿Tiene conversación?` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `7fadd39a-5964-436d-b877-6da88847858b`; `updatedAt: 2026-11-09T17:34:36.592Z`; leído el 2026-11-09. Publicado = borrador.

## Parámetros técnicos

```json
{
  "method": "POST",
  "url": "=<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $('Loop Over Items').item.json.conversation_id }}/messages",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "sendHeaders": true,
  "headerParameters": {
    "parameters": [
      {
        "name": "Content-Type",
        "value": "application/json"
      }
    ]
  },
  "sendBody": true,
  "bodyParameters": {
    "parameters": [
      {
        "name": "content",
        "value": "={{ ($('Loop Over Items').item.json.idioma === 'pt-BR' && $('When Executed by Another Workflow').first().json.texto_pt) ? $('When Executed by Another Workflow').first().json.texto_pt : $('When Executed by Another Workflow').first().json.texto }}"
      }
    ]
  },
  "options": {}
}
```

## Expresiones clave

**`url`**:

```text
=<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $('Loop Over Items').item.json.conversation_id }}/messages
```

**`bodyParameters.parameters[0].value`**:

```text
={{ ($('Loop Over Items').item.json.idioma === 'pt-BR' && $('When Executed by Another Workflow').first().json.texto_pt) ? $('When Executed by Another Workflow').first().json.texto_pt : $('When Executed by Another Workflow').first().json.texto }}
```

## Comportamiento

Envía texto_pt solo si el dentista es pt-BR y ese texto no está vacío; en otro caso usa texto.

Envía texto al hilo de Chatwoot. La salida 0 guarda historial; la salida 1 avisa la falla por Telegram.

## Salidas

Salida 0: respuesta de creación de mensaje de Chatwoot; salida 1: error HTTP. El historial usa la ficha del loop por nombre, no campos asumidos de la respuesta HTTP.

`Guardar en el historial` (main, output 0 → entrada 0); `Avisar falla de envío` (main, output 1 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `¿Tiene conversación?` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Guardar en el historial` (main, output 0 → entrada 0); `Avisar falla de envío` (main, output 1 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "onError": "continueErrorOutput"
}
```


- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

## Historial de cambios

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
