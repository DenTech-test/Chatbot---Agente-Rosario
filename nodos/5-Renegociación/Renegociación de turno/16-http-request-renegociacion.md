# Nodo 16: HTTP Request

- **ID en n8n**: `35fbbd45-cb87-4da9-92e0-f869866592b3`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.4.
- **Nombre visible**: HTTP Request
- **Grupo funcional**: 5-Renegociación — Renegociación de turno.
- **Estado**: Productivo.

- **Descripción**: Envía el fragmento a Chatwoot y luego vuelve al loop, conservando el orden de los mensajes.

- **Rol en el sistema**: Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente.

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`, tipo `httpHeaderAuth`).

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "method": "POST",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.accountId }}/conversations/{{ $json.conversationId }}/messages",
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
        "value": "={{ $json.mensaje }}"
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.accountId }}/conversations/{{ $json.conversationId }}/messages
```
```text
={{ $json.mensaje }}
```

- **Comportamiento**: Envía el fragmento a Chatwoot y luego vuelve al loop, conservando el orden de los mensajes.

- **Salidas**: Respuesta de Chatwoot. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Esperar 2 segundos` | `main` / 0 | `HTTP Request` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `HTTP Request` | `main` / 0 | `Loop Over Items` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan). Confirmado en producción entregando mensajes reales por WhatsApp (ejecuciones `3411`-`3419`).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 21 a 16, sin cambios de contenido.
  - 2026-10-12: tanda-renegociacion; Envía el fragmento a Chatwoot y luego vuelve al loop, conservando el orden de los mensajes. Decisiones 1 y 4: el turno aún no tiene horario nuevo; la apertura debe decir que el dentista no puede atenderlo. Los datos fijos de la clínica evitan promesas de averiguarlos después. Contexto, punto 7, y cambio 2: el envío debe terminar antes de avanzar al mensaje siguiente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:37.942Z`.
