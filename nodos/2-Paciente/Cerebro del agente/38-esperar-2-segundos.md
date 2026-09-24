# Nodo 38: Esperar 2 segundos

- **ID en n8n**: `dc24b0fe-b8e8-4167-be1a-35aa17271d58`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Wait (`n8n-nodes-base.wait`, v1.1)
- **Nombre visible**: Esperar 2 segundos
- **Grupo funcional**: Envío de la respuesta por WhatsApp
- **Estado**: Productivo

- **Descripción**:
  Pausa 2 segundos antes de enviar cada mensaje del lote dividido, para que
  los mensajes lleguen espaciados y no todos pegados de una vez.

- **Rol en el sistema**:
  Refuerza la simulación de "persona escribiendo" que arma `Dividir
  respuestas` — sin esta pausa, los mensajes divididos llegarían a
  WhatsApp casi instantáneos entre sí.

- **Credenciales**: N/A.

- **Entradas**: `{ mensaje, conversationId, accountId }` de `Loop Over
  Items` (rama loop). Viene de: `Loop Over Items`.

- **Parámetros técnicos**:
  - `amount`: `2` (segundos).

- **Expresiones clave**: N/A.

- **Comportamiento**: Pausa fija de 2 segundos, sin condición.

- **Salidas**: mismo ítem, sin transformar. Va a: `HTTP Request` **y**
  `Loop Over Items` (fan-out — dispara el envío y a la vez vuelve a pedir
  el próximo ítem del loop).

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (rama loop).
  - Nodo(s) siguiente(s): `HTTP Request`, `Loop Over Items`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: el fan-out a `HTTP Request` y de vuelta a `Loop Over
  Items` corre en paralelo — no espera a que termine el envío HTTP antes de
  pedir el próximo ítem del loop.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
