# Nodo 10: Avisar falla de envío por telegram

- **ID en n8n**: `d7431926-6c5b-465b-8008-eba258907036`
- **Workflow / archivo**: "Enviar recuento" (`edqoK2zhxq12Gl84`).
- **Tipo**: Telegram (`n8n-nodes-base.telegram`, v1.2)
- **Nombre visible**: Avisar falla de envío por telegram
- **Grupo funcional**: Cron del recuento de stock (07:00): pide al dentista que cuente los insumos cuando el recuento está vencido
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Le avisa a Dueño por Telegram cuando falla el envío del recuento por Chatwoot.

- **Rol en el sistema**:
  Es la red de seguridad del cron: como corre solo de noche, si no se puede mandar el mensaje, alguien tiene que enterarse.

- **Credenciales**: "Aviso de errores" (id `MPve2V985WcfShFv`), Telegram.

- **Entradas**: El ítem de `Enviar recuento al dentista1 (Output 1, error)`; el nombre del dentista sale de `Loop Over Items1`.

- **Parámetros técnicos**:
  - `chatId`: `<TELEGRAM_CHAT_ID>`.
  - `text`: `=No pude mandar el recuento a {{ $('Loop Over Items1').item.json.dentista_nombre }}: falló el envío por Chatwoot.`.
  - `additionalFields`: `{}`.
  - Operación por defecto del nodo (enviar mensaje).

- **Expresiones clave**: `{{ $('Loop Over Items1').item.json.dentista_nombre }}` → nombre del dentista afectado.

- **Comportamiento**: Manda el texto a Telegram y devuelve el control al loop.

- **Salidas**: Respuesta de Telegram, a `Loop Over Items1` (Output 0).

- **Conexiones**:
  - Nodo(s) anterior(es): `Enviar recuento al dentista1 (Output 1, error)`.
  - Nodo(s) siguiente(s): `Loop Over Items1` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, sin `alwaysOutputData`. Si Telegram falla, el error tira la corrida entera (el aviso es un nodo más del ciclo).

- **Notas / gotchas**:
  - El `chatId` real está en `config/datos-clinica.local.md`; acá va el marcador.
  - El nodo tiene el mismo `webhookId` que su gemelo del workflow (`2a813f09-1127-4bdf-8a11-5b6e55ecda12`), efecto de haber duplicado el nodo; no afecta porque el nodo no es un trigger.

- **Historial de cambios**:
  - 2026-09-22 (`today's plan/control-de-stock.md`, paso 36): workflow creado; se armó copiando `Enviar cierre de día` y se corrigieron 4 bugs de la copia.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-26T19:18:33.152Z).
