# Nodo 39: HTTP Request

- **ID en n8n**: `bf5e13d3-08f5-4978-8bd2-fba7d6db179f`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: HTTP Request (`n8n-nodes-base.httpRequest`, v4.4)
- **Nombre visible**: HTTP Request
- **Grupo funcional**: Envío de la respuesta por WhatsApp
- **Estado**: Productivo

- **Descripción**:
  Envía un mensaje individual a la API de Chatwoot, que lo entrega al
  paciente/dentista por WhatsApp.

- **Rol en el sistema**:
  Es el nodo que efectivamente saca el mensaje del sistema — todo el resto
  del workflow (generación, verificación, sanitizado, división) existe
  para llegar a esta llamada con el texto correcto.

- **Credenciales**: "Header Auth - Agent Bot (Recepción Anterior)"
  (`FYcxpI51skYx27JV`).

- **Entradas**: `{ mensaje, conversationId, accountId }` de `Esperar 2
  segundos`. Viene de: `Esperar 2 segundos`.

- **Parámetros técnicos**:
  - Método: `POST`.
  - URL: `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Llamada de recepción').item.json.account_id }}/conversations/{{ $('Llamada de recepción').item.json.conversation_id }}/messages`
  - Autenticación: `authentication: genericCredentialType`, `genericAuthType: httpHeaderAuth`.
  - `sendHeaders: true`; header `Content-Type: application/json`.
  - `sendBody: true`; `bodyParameters.parameters`:

    ```json
    [{"name":"content","value":"={{ $json.mensaje }}"}]
    ```

  - `options: {}`.

- **Expresiones clave**:

```text
=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Llamada de recepción').item.json.account_id }}/conversations/{{ $('Llamada de recepción').item.json.conversation_id }}/messages
={{ $json.mensaje }}
```
  La URL toma cuenta y conversación del trigger original; `mensaje` es el
  texto del ítem actual del loop. Solo el host se sustituye por marcador.

- **Comportamiento**: Manda una request POST por cada ítem del loop (uno
  por mensaje dividido).

- **Salidas**: respuesta de la API de Chatwoot. Vuelve a `Loop Over Items`
  para habilitar el siguiente mensaje después de completar este envío.

- **Conexiones**:
  - Nodo(s) anterior(es): `Esperar 2 segundos` (main, output 0 → input 0).
  - Nodo(s) siguiente(s): `Loop Over Items` (main, output 0 → input 0).

- **Manejo de errores (configuración)**: comportamiento por defecto,
  sin `onError` ni `retryOnFail` explícitos. Un fallo detiene el loop en ese
  mensaje; el workflow tiene `errorWorkflow: GauPCQRT2vpzfG9C`.

- **Notas / gotchas**:
  - El host de Chatwoot se redacta como `<CHATWOOT_HOST>` según AGENTS.md.
  - El retorno al loop debe salir de este nodo para conservar el orden y
    la pausa antes de cada envío, tanto para pacientes como para dentistas.

- **Historial de cambios**:
  - 2026-10-08 (tanda 3, tema 28; publicado el 09/10): nueva conexión de
    salida a `Loop Over Items`; parámetros sin cambios. Verificado el
    2026-10-19 con n8n-nativo: publicado = borrador, `updatedAt`
    `2026-10-18T19:29:03.895Z`.
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
