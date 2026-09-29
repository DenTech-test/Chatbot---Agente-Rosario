# Nodo 11: Avisar falla de envío por telegram

- **ID en n8n**: `2fd27989-4982-488d-8d24-6ec00e713974`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Avisar falla de envío por telegram
- **Grupo funcional**: Cron de la pregunta por turno terminado (cada 15 min): pregunta al dentista 15 minutos después de que termina un turno
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Le avisa a Dueño por Telegram cuando falla el envío de la pregunta por Chatwoot.

- **Rol en el sistema**:
  Es la red de seguridad del cron: como corre solo de noche, si no se puede mandar el mensaje, alguien tiene que enterarse.

- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`), Telegram.

- **Entradas**: El ítem de `Enviar pregunta al dentista (Output 1, error)`; el nombre del dentista sale de `Loop Over Items`.

- **Parámetros técnicos**:
  - `chatId`: `<TELEGRAM_CHAT_ID>`.
  - `text`: `=No pude mandar la pregunta del turno terminado a {{ $('Loop Over Items').item.json.dentista_nombre }}: falló el envío por Chatwoot.`.
  - `additionalFields`: `{}`.
  - Operación por defecto del nodo (enviar mensaje).

- **Expresiones clave**: `{{ $('Loop Over Items').item.json.dentista_nombre }}` → nombre del dentista afectado.

- **Comportamiento**: Manda el texto a Telegram y devuelve el control al loop.

- **Salidas**: Respuesta de Telegram, a `Loop Over Items` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Enviar pregunta al dentista (Output 1, error)`.
  - Nodo(s) siguiente(s): `Loop Over Items` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, sin `alwaysOutputData`. Si Telegram falla, el error tira la corrida entera (el aviso es un nodo más del ciclo).

- **Notas / gotchas**:
  - El `chatId` real está en `config/datos-clinica.local.md`; acá va el marcador.
  - El nodo tiene el mismo `webhookId` que su gemelo del workflow (`2a813f09-1127-4bdf-8a11-5b6e55ecda12`), efecto de haber duplicado el nodo; no afecta porque el nodo no es un trigger.

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
