# Nodo 12: Limpiar mensajes

- **ID en n8n**: `43b04c99-5077-4c85-9b8e-62cb1fdc046b`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Limpiar mensajes
- **Grupo funcional**: Formateo de la respuesta para WhatsApp (patrón multi-mensaje humanizado)
- **Estado**: Productivo

- **Descripción**:
  Recorta espacios sobrantes de cada mensaje dividido y descarta los que quedaron vacíos.

- **Rol en el sistema**:
  Limpieza final antes de entrar al loop de envío — evita mandar mensajes vacíos o con espacios/saltos de línea residuales del split anterior.

- **Credenciales**: N/A.

- **Entradas**:
  - N items `{ mensaje, conversationId, accountId }`.
  - Viene de: `Dividir respuestas`.

- **Parámetros técnicos**:
  - Modo: por defecto (`runOnceForAllItems`, usa `$input.all()`).
  - Lenguaje: JavaScript.
  - Resumen del script: mapea cada item aplicando `.trim()` a `mensaje`, y filtra los que quedan como string vacío.

- **Expresiones clave**: N/A (código JS, no expresiones n8n).

- **Comportamiento**: Transformación + filtro, sin lógica de negocio adicional.

- **Salidas**:
  - N items (puede ser menos que la entrada si algún mensaje quedó vacío), cada uno `{ mensaje, conversationId, accountId }`.
  - Va a: `Loop Over Items`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Dividir respuestas`.
  - Nodo(s) siguiente(s): `Loop Over Items`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
