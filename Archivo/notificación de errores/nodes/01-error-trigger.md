# Nodo 01: Error Trigger

- **ID en n8n**: `2e349978-55bc-4cfa-af76-c8a1c867398b`
- **Workflow / archivo**: "Notificación de error" (n8n, id `GauPCQRT2vpzfG9C`)
- **Tipo**: Error Trigger (`n8n-nodes-base.errorTrigger`, v1)
- **Nombre visible**: Error Trigger
- **Grupo funcional**: Notificación de errores (workflow completo)
- **Estado**: Productivo

- **Descripción**:
  Dispara este workflow cuando otro workflow (referenciado desde su Settings → Error Workflow) falla en ejecución.

- **Rol en el sistema**:
  Es el único tipo de nodo en n8n que puede arrancar un workflow a partir del error de *otro* workflow. Sin él no hay forma de enterarse de que "Recepción anterior" o "Cerebro del agente" fallaron sin revisar manualmente las ejecuciones en n8n.

- **Credenciales**: N/A.

- **Entradas**:
  - Ninguna manual — n8n lo invoca automáticamente pasándole los datos del error (workflow que falló, nodo, mensaje, URL de la ejecución).
  - No viene de ningún nodo (es el trigger del workflow).

- **Parámetros técnicos**: sin parámetros configurables.

- **Expresiones clave**: N/A (nodo de entrada, no evalúa expresiones).

- **Comportamiento**:
  No hace falta activar el workflow que lo contiene para que funcione como Error Workflow de otro flujo — alcanza con seleccionarlo en Settings → Error Workflow del flujo que puede fallar (confirmado vía `n8n-mcp`, doc oficial). El workflow "Notificación de error" está igualmente activo en n8n.

- **Salidas**:
  - `{ execution: { id, url, error: { message, ... }, lastNodeExecuted }, workflow: { id, name } }`
  - Va a: `Send a text message` (Telegram).

- **Conexiones**:
  - Nodo(s) anterior(es): None (nodo de inicio).
  - Nodo(s) siguiente(s): `Send a text message`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Referenciado como Error Workflow desde `Recepción anterior` y `Cerebro del agente` (Settings → Error Workflow → "Notificación de error").
  - Confirmado en producción el 2026-07-25: disparó 3 veces seguidas (ejecuciones n8n 1416, 1420, 1424 del lado de "Cerebro del agente") por un bug real en el nodo `Execute a SQL query` de "Cerebro del agente" (query INSERT con un carácter de más). El aviso llegó las tres veces a Telegram — confirma que el mini-flujo funciona en un caso real, no solo en la prueba manual.

- **Historial de cambios**:
  - 2026-07-25: Nodo creado. Workflow completo armado y probado (ver `16-guardar-respuesta-del-agente.md` en `nodos/nodos-cerebro-del-agente/` para el bug que lo disparó en producción).
