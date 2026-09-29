# Nodo 10: Avisar gap por telegram

- **ID en n8n**: `e1fe12bf-7ab4-466f-8182-f02f8d158756`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Avisar gap por telegram
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Le avisa a Dueño por Telegram cuando un dentista no tiene conversación registrada.

- **Rol en el sistema**:
  Es la red de seguridad del cron: como corre solo de noche, si no se puede mandar el mensaje, alguien tiene que enterarse.

- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`), Telegram.

- **Entradas**: El ítem de `¿Tiene conversación? (Output 1)`; el nombre del dentista sale de `Loop Over Items`.

- **Parámetros técnicos**:
  - `chatId`: `<TELEGRAM_CHAT_ID>`.
  - `text`: `=No pude mandar el cierre de día a {{ $('Loop Over Items').item.json.dentista_nombre }}: no tiene una conversación registrada.`.
  - `additionalFields`: `{}`.
  - Operación por defecto del nodo (enviar mensaje).

- **Expresiones clave**: `{{ $('Loop Over Items').item.json.dentista_nombre }}` → nombre del dentista afectado.

- **Comportamiento**: Manda el texto a Telegram y devuelve el control al loop.

- **Salidas**: Respuesta de Telegram, a `Loop Over Items` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tiene conversación? (Output 1)`.
  - Nodo(s) siguiente(s): `Loop Over Items` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, sin `alwaysOutputData`. Si Telegram falla, el error tira la corrida entera (el aviso es un nodo más del ciclo).

- **Notas / gotchas**:
  - El `chatId` real está en `config/datos-clinica.local.md`; acá va el marcador.
  - El nodo tiene el mismo `webhookId` que su gemelo del workflow (`2a813f09-1127-4bdf-8a11-5b6e55ecda12`), efecto de haber duplicado el nodo; no afecta porque el nodo no es un trigger.

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
