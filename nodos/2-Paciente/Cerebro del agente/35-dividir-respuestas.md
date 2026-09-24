# Nodo 35: Dividir respuestas

- **ID en n8n**: `e6190ff7-0eb8-4c86-9dd6-fe2fcf0ba005`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Dividir respuestas
- **Grupo funcional**: Envío de la respuesta por WhatsApp
- **Estado**: Productivo

- **Descripción**:
  Separa el texto sanitizado en mensajes cortos (por párrafo), para
  simular cómo escribe una persona real por WhatsApp en vez de mandar un
  párrafo largo de una sola vez.

- **Rol en el sistema**:
  Convierte un único `output` largo en varios ítems, uno por mensaje a
  enviar — necesario porque `Loop Over Items` (nodo 37) después manda cada
  uno por separado, con pausa entre mensajes.

- **Credenciales**: N/A.

- **Entradas**: `{ output: string }` de `Sanitizar formato`. Viene de:
  `Sanitizar formato`.

- **Parámetros técnicos**: código completo:
  ```js
  // === NODO: Dividir Respuesta ===
  // Separa el texto sanitizado en mensajes cortos, para simular cómo
  // escribe una persona real por WhatsApp en vez de mandar un párrafo largo.

  const texto = $input.first().json.output;
  const { conversationId, accountId } = $('Preparar entrada').first().json;

  const partes = texto
    .split(/\n\n+/)
    .filter(parte => parte.trim() !== '');

  return partes.map(mensaje => ({
    json: { mensaje, conversationId, accountId }
  }));
  ```

- **Expresiones clave**: N/A (Code node).

- **Comportamiento**: Divide el texto por 2 o más saltos de línea
  seguidos (párrafos), descarta partes vacías, y devuelve un ítem por
  parte con `{ mensaje, conversationId, accountId }`.

- **Salidas**: N ítems `{ mensaje, conversationId, accountId }` (uno por
  párrafo). Va a: `Limpiar mensajes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Sanitizar formato`.
  - Nodo(s) siguiente(s): `Limpiar mensajes`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Usa `$('Preparar entrada')` — funciona también para la rama dentista
    (que llega acá vía `Filtrar cierre1` → `Sanitizar formato`), porque
    `Preparar entrada` corrió igual antes de la bifurcación
    paciente/dentista (ver nodo 06).

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
