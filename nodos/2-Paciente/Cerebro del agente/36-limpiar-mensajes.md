# Nodo 36: Limpiar mensajes

- **ID en n8n**: `699e19fa-1f34-4814-b9f6-b5ffdb3eeb7b`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Limpiar mensajes
- **Grupo funcional**: Envío de la respuesta por WhatsApp
- **Estado**: Productivo

- **Descripción**:
  Recorta espacios en blanco de cada mensaje dividido y descarta los que
  quedaron vacíos después del recorte.

- **Rol en el sistema**:
  Última limpieza antes de entrar al loop de envío — evita mandar mensajes
  en blanco a WhatsApp si `Dividir respuestas` dejó algún párrafo con solo
  espacios.

- **Credenciales**: N/A.

- **Entradas**: N ítems `{ mensaje, conversationId, accountId }` de
  `Dividir respuestas`. Viene de: `Dividir respuestas`.

- **Parámetros técnicos**: código completo:
  ```js
  return $input.all()
    .map(item => ({
      json: { ...item.json, mensaje: item.json.mensaje.trim() }
    }))
    .filter(item => item.json.mensaje !== '');
  ```

- **Expresiones clave**: N/A (Code node).

- **Comportamiento**: Aplica `.trim()` a `mensaje` en cada ítem y filtra
  los que quedaron vacíos.

- **Salidas**: N ítems `{ mensaje, conversationId, accountId }` (mismo
  shape, texto recortado, posiblemente menos ítems que la entrada). Va a:
  `Loop Over Items`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Dividir respuestas`.
  - Nodo(s) siguiente(s): `Loop Over Items`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: ninguna encontrada al documentar.

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
