# Firma del webhook de entrada — investigación (22/10)

Detalle de lo que se miró para el plan `firma-webhook-entrada.md`. Solo se
lee si hace falta.

## Lo que mandan hoy los webhooks (n8n, solo lectura)

- Script en el scratchpad (`GET /executions?includeData=true`, borrado al
  terminar) sobre todas las ejecuciones guardadas:
  - `Recepción anterior`: 1.756 ejecuciones, todas con
    `x-chatwoot-signature`, `x-chatwoot-timestamp` y `x-chatwoot-delivery`,
    `user-agent: Ruby`. Vienen de las bandejas 3 (pruebas, 1.699) y 2
    (WhatsApp, 57), las dos `Channel::Api`, y todas con evento
    `message_created`.
  - `Devolver charla al bot`: 26 ejecuciones. 25 firmadas
    (`conversation_status_changed`, bandejas 2 y 3) y 1 sin firma, con
    `user-agent: curl` (una prueba nuestra del 20/10).
- En las últimas 400 de Recepción: 400 ids de mensaje distintos. No hay dos
  fuentes mandando lo mismo. Mezcla: 224 salientes del bot, 175 entrantes y 1
  saliente de un humano.
- La IP de origen que ve n8n es la del proxy (`x-real-ip` 172.18.0.1, red
  interna de Docker). Por eso **la lista de IPs permitidas del Webhook no
  sirve** para separar a Chatwoot de un atacante: todos llegan con la misma.

## Cómo firma Chatwoot (código fuente)

- `lib/webhooks/trigger.rb` (rama `develop`): si hay `secret`, se agregan
  `X-Chatwoot-Timestamp` (segundos Unix) y `X-Chatwoot-Signature` =
  `sha256=` + `HMAC-SHA256(secret, "#{timestamp}.#{body}")` en hexadecimal.
  `body` es `payload.to_json`, el mismo texto que se manda. Se recalcula en
  cada intento.
- La clave sale de distintos lugares según quién manda:
  - webhooks de la cuenta: `webhook.secret` (`app/listeners/webhook_listener.rb`);
  - bandejas API: `inbox.channel.secret` (ídem);
  - bots: `agent_bot.secret` (`app/listeners/agent_bot_listener.rb`,
    v4.18.0, pasa por `AgentBots::WebhookJob`).
- Clave por webhook: PR #13573 (26/02/2026). Las notas de la versión 4.13.0
  (17/04/2026) dicen: "Chatwoot now generates dedicated signing secrets and
  sends signed webhook headers". Instalada: 4.18.0 (18/09/2026). La última es
  la 4.19.0 (20/10).
- Issue `#13809` (marzo, abierto): con la nube de Chatwoot de esa época, la
  clave que devolvía la API no verificaba, y un maintainer decía que los bots
  no firmaban. Es anterior a la 4.13. Lo que importa es que hoy llegan
  firmados; igual, el paso "solo mirar" (decisión 5) cubre el caso de que la
  clave que muestra el panel no sea la que usa.

## n8n

- `Crypto` v2: la acción `Hmac` toma la clave de una credencial `crypto`
  (campos Hmac Secret, Private Key, Encryption Passphrase…; documentación de
  n8n, "Crypto credentials"). No hay clave escrita en el nodo.
- `Webhook` v2/v2.1: la opción `rawBody` deja el cuerpo crudo en el binario
  `data`. Falta confirmar en la `ZZ` que `body` sigue llegando ya leído.
- Code: `require('crypto')` necesita `NODE_FUNCTION_ALLOW_BUILTIN`, y `$env`
  está bloqueado por defecto en n8n 2.x. Por eso se descartó hacer el HMAC
  en el Code.
- `Webhook` v2.1 trae `onlyRunIf`, que descarta pedidos sin crear una
  ejecución. Se descartó: si Chatwoot dejara de firmar, los mensajes
  desaparecerían sin dejar rastro ni aviso.

## Fuentes

- https://github.com/chatwoot/chatwoot/issues/13809
- https://raw.githubusercontent.com/chatwoot/chatwoot/develop/lib/webhooks/trigger.rb
- https://raw.githubusercontent.com/chatwoot/chatwoot/develop/app/listeners/webhook_listener.rb
- https://raw.githubusercontent.com/chatwoot/chatwoot/v4.18.0/app/listeners/agent_bot_listener.rb
- https://api.github.com/repos/chatwoot/chatwoot/releases
- https://docs.n8n.io/integrations/builtin/credentials/crypto/

## Revisión del plan por Codex (22/10, `gpt-6.1-sol`, `high`, solo lectura)

Nombres, tipos y `updatedAt` coinciden con n8n. 10 hallazgos, todos
incorporados:
1. Redis con `continueRegularOutput` puede dejar `{ error }` y romper
   `¿Primera de la hora?` → guarda `$json.error ? 1 : Number(...)` y
   `onError` en el If (patrones 4 y 28).
2. Orden de las ramas del paso A sin definir → la cadena del aviso va más
   arriba en el lienzo y no puede cortar; corre primero.
3. La `ZZ` no tenía Redis ni Telegram ni respuesta en las dos salidas → lleva
   los cambios 2-7 y dos `Respond to Webhook`.
4. `validate_workflow` de n8n-nativo recibe código, no ids → "Terminó cuando"
   pasa a `get_workflow_details`; el validador por id lo corre Claude.
5. La regresión entera no puede quedar como propuesta → requisito para cerrar
   la etapa 4 (se puede compartir con la sentada de 50/54).
6. Faltaban los casos del control humano y de "Resolver" → R3 detallado y R4
   con V1-V10 del plan de derivación.
7. Faltaban negativos con el payload completo, límites de 300/301 s,
   timestamp malo, cuerpo vacío y hora nueva → Z4b, Z9-Z12, R5b, R5c.
8. El paso B cambia conexiones en dos workflows: es M, no S → construye
   Codex y valida el revisor.
9. El Telegram decía "no pasó" también en el paso A → texto que sirve para
   los dos pasos.
10. Decía 5 nodos (son 6), faltaba decir que las salidas false y el
    Telegram terminan, y faltaba `index/` en el cierre → corregido.

Sin roturas por los campos nuevos (`firma`, `firma_calculada`) ni por
`pairedItem`: el Code en `runOnceForEachItem` y el Crypto conservan el
enlace con el Webhook.
