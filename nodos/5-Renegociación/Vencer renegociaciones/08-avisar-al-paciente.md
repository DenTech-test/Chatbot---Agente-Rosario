# Nodo 08: Avisar al paciente

- **ID en n8n**: `b8f89c52-70f9-4b4c-88e5-883d4fd6e8d0`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.5.
- **Nombre visible**: Avisar al paciente
- **Grupo funcional**: 5-Renegociación — Vencer renegociaciones.
- **Estado**: Productivo.

- **Descripción**: Envía el cierre por Chatwoot. Si falla va a Telegram; solo el envío exitoso se registra en el historial.

- **Rol en el sistema**: Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40).

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`, tipo `httpHeaderAuth`).

- **Entradas**: `Mensaje por idioma` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `3b76ac1f-7786-4d0b-b957-fcf8577ad75c`; `updatedAt: 2026-11-09T17:36:08.407Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

```json
{
  "method": "POST",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $('Renegociaciones a vencer').item.json.conversation_id }}/messages",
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
        "value": "={{ $('Mensaje por idioma').item.json.mensajeCierre }}"
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave**:

**`url`**:

```text
=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $('Renegociaciones a vencer').item.json.conversation_id }}/messages
```

**`bodyParameters.parameters[0].value`**:

```text
={{ $('Mensaje por idioma').item.json.mensajeCierre }}
```

- **Comportamiento**: Envía el cierre por Chatwoot. Si falla va a Telegram; solo el envío exitoso se registra en el historial.

- **Salidas**: Respuesta de Chatwoot. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:

- **Nodo(s) anterior(es)**: `Mensaje por idioma` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Guardar aviso en el historial` (main, output 0 → entrada 0); `Avisar falla de aviso por telegram` (main, output 1 → entrada 0)

- **Manejo de errores (configuración)**:
  - {"onError": "continueErrorOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La guarda no elimina la carrera con un reagendo ya en curso; el plan acepta ese riesgo (un candado en la base queda fuera de alcance).

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado.
  - 2026-09-24: primera documentación (L7).
  - 2026-10-12: tanda-renegociacion; Envía el cierre por Chatwoot. Si falla va a Telegram; solo el envío exitoso se registra en el historial. Decisión 2: marcar primero conserva la guarda contra una renegociación ya resuelta. Si falla la cancelación, volver a pendiente permite reintentar en la próxima corrida; cada rama vuelve al loop para no abandonar los ítems siguientes. La fecha del aviso se forma antes del envío (tema 40). Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:38.564Z`.
