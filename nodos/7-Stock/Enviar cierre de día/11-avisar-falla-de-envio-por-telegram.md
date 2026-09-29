# Nodo 11: Avisar falla de envío por telegram

- **ID en n8n**: `84c747aa-74a3-4744-8385-50549a8767cd`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Avisar falla de envío por telegram
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Le avisa a Dueño por Telegram cuando falla el envío del cierre por Chatwoot.

- **Rol en el sistema**:
  Es la red de seguridad del cron: como corre solo de noche, si no se puede mandar el mensaje, alguien tiene que enterarse.

- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`), Telegram.

- **Entradas**: El ítem de `Enviar cierre al dentista (Output 1, error)`; el nombre del dentista sale de `Loop Over Items`.

- **Parámetros técnicos**:
  - `chatId`: `<TELEGRAM_CHAT_ID>`.
  - `text`: `=No pude mandar el cierre de día a {{ $('Loop Over Items').item.json.dentista_nombre }}: falló el envío por Chatwoot.`.
  - `additionalFields`: `{}`.
  - Operación por defecto del nodo (enviar mensaje).

- **Expresiones clave**: `{{ $('Loop Over Items').item.json.dentista_nombre }}` → nombre del dentista afectado.

- **Comportamiento**: Manda el texto a Telegram y devuelve el control al loop.

- **Salidas**: Respuesta de Telegram, a `Loop Over Items` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Enviar cierre al dentista (Output 1, error)`.
  - Nodo(s) siguiente(s): `Loop Over Items` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, sin `alwaysOutputData`. Si Telegram falla, el error tira la corrida entera (el aviso es un nodo más del ciclo).

- **Notas / gotchas**:
  - El `chatId` real está en `config/datos-clinica.local.md`; acá va el marcador.
  - El nodo tiene el mismo `webhookId` que su gemelo del workflow (`2a813f09-1127-4bdf-8a11-5b6e55ecda12`), efecto de haber duplicado el nodo; no afecta porque el nodo no es un trigger.

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
