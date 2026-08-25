# Nodo 10: Sanitizar formato

- **ID en n8n**: `ff4bcc5b-045f-4f72-a6fc-1b5d1181311f`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Sanitizar formato
- **Grupo funcional**: Formateo de la respuesta para WhatsApp
- **Estado**: Productivo

- **Descripción**:
  Convierte el markdown que devuelve el LLM (negrita con `**`, listas con `-`) al formato de énfasis que entiende WhatsApp, y aplica de forma determinística (por código, no depende del modelo) parte de las reglas de escritura informal del prompt: saca el signo de apertura `¿`/`¡` y relaja la tilde de un set cerrado de palabras sin riesgo de ambigüedad (`qué`→`que`, `cómo`→`como`, `acá`→`aca`) — agregado 2026-08-10.

- **Rol en el sistema**:
  El modelo de OpenAI tiende a devolver markdown estándar, pero WhatsApp usa su propia sintaxis de formato (`*negrita*` en vez de `**negrita**`). Sin este nodo, el cliente vería literalmente los asteriscos dobles o guiones en el mensaje. Desde 2026-08-10 también es la garantía determinística de un par de reglas de ortografía informal que el modelo (`gpt-4.1-mini`) venía sin cumplir de forma consistente pese a estar pedidas explícitamente en el prompt — ver `09-ai-agent.md`.

- **Credenciales**: N/A.

- **Entradas**:
  - `{ output }` (texto crudo del LLM).
  - Viene de: `AI Agent`.

- **Parámetros técnicos**:
  - Modo: por defecto (`runOnceForAllItems`, usa `$input.first()`).
  - Lenguaje: JavaScript.
  - Resumen del script: reemplaza `**texto**` → `*texto*` (negrita markdown → negrita WhatsApp), `- ` al inicio de línea → `• ` (viñeta), saca todo `¿`/`¡` del texto (agregado 2026-08-10 — el modelo seguía escribiéndolo pese a la regla del prompt), y relaja la tilde de `qué`/`cómo`/`acá` con una función `relajarTildesSeguras` que preserva mayúscula/minúscula (agregado 2026-08-10, segunda ronda).

- **Expresiones clave**: N/A (código JS, no expresiones n8n).

- **Comportamiento**: Transformación de texto pura, sin condicionales de negocio.

- **Salidas**:
  - `{ output: "<texto sanitizado>" }`.
  - Va a: `Dividir respuestas`.

- **Conexiones**:
  - Nodo(s) anterior(es): `AI Agent`.
  - Nodo(s) siguiente(s): `Dividir respuestas`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - El `systemMessage` del `AI Agent` ya pide explícitamente "nunca viñetas, guiones, asteriscos ni listas numeradas" en la respuesta — este nodo es una red de seguridad por si el modelo no respeta esa instrucción al pie de la letra. Lo mismo aplica ahora al `¿`/`¡` y a las tildes: el prompt sigue pidiéndolo (para que el registro general del texto sea consistente), pero el resultado final ya no depende de que el modelo se acuerde.
  - Solo cubre negrita y viñetas en la parte de markdown; no sanitiza itálica (`_texto_` es igual en ambos formatos, no necesita cambio) ni otros casos de markdown (tachado, código, etc.).
  - El reemplazo de tildes es un set cerrado y elegido a propósito para que sea seguro (`qué`/`cómo`/`acá` — la tilde ahí nunca cambia el significado de la palabra). **No** se agregaron `más/mas`, `sí/si`, `tú/tu`, `él/el`, `cuándo/cuando` — esos sí son palabras distintas con significados distintos, y un regex no puede saber cuál de las dos quiso decir el modelo; esa parte se queda a criterio del modelo, definida en el prompt.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
  - 2026-08-10: Agregado el reemplazo de `¿`/`¡` de apertura (el modelo no lo omitía pese a que el prompt lo pedía como OBLIGATORIO — ver `09-ai-agent.md`).
  - 2026-08-10 (segunda ronda): agregada `relajarTildesSeguras` (`qué`→`que`, `cómo`→`como`, `acá`→`aca`), como parte de repartir las reglas de ortografía entre prompt (lo que necesita criterio) y este nodo (lo mecánico). Detalle completo en `Archivo/cerebro del agente/planes/2026-08-10-2.md`.
