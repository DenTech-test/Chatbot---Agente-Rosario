# Nodo 14: Esperar 2 segundos

- **ID en n8n**: `71db46bf-aec8-458b-bd3e-53deba382e61`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Wait (`n8n-nodes-base.wait`, v1.1)
- **Nombre visible**: Esperar 2 segundos
- **Grupo funcional**: Envío de la respuesta (patrón multi-mensaje humanizado)
- **Estado**: Productivo

- **Descripción**:
  Pausa 2 segundos entre cada mensaje enviado, simulando el tiempo que tardaría una persona en escribir el siguiente mensaje.

- **Rol en el sistema**:
  Es lo que le da al patrón multi-mensaje su apariencia "humana" — sin esta pausa, todos los mensajes divididos llegarían al cliente casi al mismo tiempo, delatando que es un bot.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ mensaje, conversationId, accountId }` (un item del loop).
  - Viene de: `Loop Over Items` (output 1, loop).

- **Parámetros técnicos**:
  - Amount: 2 (segundos, default de n8n).

- **Expresiones clave**: N/A.

- **Comportamiento**:
  Detiene la ejecución 2 segundos y continúa, en fan-out hacia dos nodos en paralelo.

- **Salidas**:
  - Mismo dato de entrada, sin modificar.
  - Va a: `HTTP Request` (envía este mensaje) y `Loop Over Items` (pide el siguiente item del loop) — ambas conexiones salen del mismo output.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (output 1, loop).
  - Nodo(s) siguiente(s): `HTTP Request`, `Loop Over Items` (ciclo).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - La conexión fan-out (un mismo output hacia dos nodos distintos) es intencional acá: a diferencia del anti-patrón corregido en `Recepción de mensajes` (ver `nodos/nodos-recepción-de-mensajes/19b-merge.md`), acá ambos destinos son ramas independientes que no vuelven a converger en un nodo común aguas abajo, así que no genera el problema de doble ejecución que forzó a agregar un `Merge` en el otro flujo.
  - Si se quiere ajustar qué tan "humano" se siente el ritmo de mensajes, este es el único lugar donde cambiar el tiempo (2s).

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
