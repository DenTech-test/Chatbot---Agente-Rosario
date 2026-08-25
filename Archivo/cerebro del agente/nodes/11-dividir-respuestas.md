# Nodo 11: Dividir respuestas

- **ID en n8n**: `0d73f3ea-b0ae-4379-86ec-c00a8e200f6e`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Dividir respuestas
- **Grupo funcional**: Formateo de la respuesta para WhatsApp (patrón multi-mensaje humanizado)
- **Estado**: Productivo

- **Descripción**:
  Separa el texto sanitizado en varios mensajes cortos, partiendo por párrafos (doble salto de línea).

- **Rol en el sistema**:
  Simula cómo escribe una persona real por WhatsApp — varios mensajes cortos seguidos en vez de un párrafo largo. Ver `inspiración flujos/patron-multi-mensaje-humanizado.png` para la referencia visual de este patrón.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ output }` (texto sanitizado).
  - Viene de: `Sanitizar formato`.
  - También lee `conversationId` y `accountId` de `Preparar entrada` (nodo 07) vía `$(...)`.

- **Parámetros técnicos**:
  - Modo: por defecto (`runOnceForAllItems`, usa `$input.first()`).
  - Lenguaje: JavaScript.
  - Resumen del script:
    1. Toma `texto = $input.first().json.output`.
    2. Toma `conversationId`/`accountId` de `Preparar entrada`.
    3. Divide el texto por `\n\n+` (uno o más saltos de línea dobles) con `split()`.
    4. Filtra partes vacías.
    5. Devuelve un item por cada parte, cada uno con `{ mensaje, conversationId, accountId }`.

- **Expresiones clave**: N/A (código JS, no expresiones n8n).

- **Comportamiento**: Convierte 1 item (texto completo) en N items (uno por "párrafo" separado por línea en blanco).

- **Salidas**:
  - N items, cada uno `{ mensaje, conversationId, accountId }`.
  - Va a: `Limpiar mensajes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Sanitizar formato`.
  - Nodo(s) siguiente(s): `Limpiar mensajes`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Depende de que el LLM efectivamente separe ideas con línea en blanco doble — el `systemMessage` pide "responder una cosa por mensaje", pero no instruye explícitamente al modelo a usar `\n\n` como separador; si el modelo devuelve todo en un solo bloque sin dobles saltos, este nodo no lo va a dividir.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
