# Nodo 04: Postgres Chat Memory

- **ID en n8n**: `06886a02-2de5-429e-9c0d-2d9227a89c7e`
- **Workflow / archivo**: "Stock" (`p3z8kXAtFMURi26C`).
- **Tipo**: Postgres Chat Memory (`@n8n/n8n-nodes-langchain.memoryPostgresChat`, v1.4)
- **Nombre visible**: Postgres Chat Memory
- **Grupo funcional**: Memoria de conversación del agente de Stock
- **Estado**: Productivo

- **Descripción**:
  Guarda y devuelve el historial reciente de la conversación para el
  `AI Agent` de "Stock".

- **Rol en el sistema**:
  Sin memoria, el agente no podría cerrar un intercambio de varios turnos
  (ej. "¿Agrego Implantes, contados por unidad, con 3 en stock?" → "sí"), ni
  aplicar el pipeline 7 (cierre de conversación), que mira su propio mensaje
  anterior.

- **Credenciales**:
  - "Postgres account" (id `BxgCJtUlvqAcshZQ`), servicio Postgres (Supabase).

- **Entradas**: N/A (nodo de configuración; el ítem del `AI Agent` le da el
  `conversationId`).

- **Parámetros técnicos**:
  - `sessionIdType`: `customKey`.
  - `sessionKey`: `={{ $json.conversationId }}`.
  - `contextWindowLength`: `15`.
  - `tableName`: no seteado (usa el valor por defecto del nodo,
    `n8n_chat_histories`).

- **Expresiones clave**:
  - `{{ $json.conversationId }}` → id de conversación que llega en el trigger.

- **Comportamiento**:
  Lee y escribe en la tabla de historial por `sessionKey`; devuelve las
  últimas 15 interacciones al agente.

- **Salidas**:
  - Memoria → `AI Agent` (ai_memory).

- **Conexiones**:
  - Nodo(s) anterior(es): `None`.
  - Nodo(s) siguiente(s): `AI Agent` (ai_memory, índice 0).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Memoria compartida**: `conversationId` es el mismo que usa "Asesor
    dentista" (le llega por `Call 'Stock'`), así que ambas memorias
    comparten sesión. Cada mensaje derivado a Stock deja
    turnos del Asesor (con el sentinel `DERIVAR_STOCK`) y turnos de Stock
    (ver `nodos/3-Dentista/Asesor dentista/17-call-stock.md`, "Notas /
    gotchas").
  - El `tableName` no está seteado en el nodo: la tabla por defecto es una
    inferencia del comportamiento estándar del nodo, no un valor leído de
    n8n (⚠️ a confirmar con Dueño si se quiere verificar en la base).

- **Historial de cambios**:
  - 2026-09-28 (L10a): nota nueva, escrita contra n8n (updatedAt
    2026-09-28T21:57:36.800Z).
