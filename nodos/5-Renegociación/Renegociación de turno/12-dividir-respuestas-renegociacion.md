# Nodo 12: Dividir respuestas

- **ID en n8n**: `1c99eae3-847f-4994-9a7e-ea2c8d9acaa8`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Dividir respuestas
- **Grupo funcional**: Cola de salida propia (Fase 3, decisión 5 del plan)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Divide el texto sanitizado en mensajes cortos (por doble salto de línea), para que se manden como varios mensajes de WhatsApp en vez de un bloque largo — clon del nodo homónimo de "Cerebro del agente".

- **Rol en el sistema**:
  Parte de la cola de salida propia de este workflow (decisión 5 del plan).

- **Credenciales**: N/A.

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Resumen: `texto.split(/\n\n+/)`, filtra partes vacías, y por cada parte arma un ítem `{ mensaje, conversationId, accountId }`, tomando `conversation_id`/`account_id` de `When Executed by Another Workflow` (no de `$json`, para no depender del ítem que atravesó `AI Agent`/`Sanitizar formato`).

- **Expresiones clave**: N/A (código JS).

- **Comportamiento**: Un ítem de entrada (`{ output: string }`) puede convertirse en varios ítems de salida.

- **Salidas**: uno o más `{ mensaje, conversationId, accountId }` → `Limpiar mensajes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Sanitizar formato`.
  - Nodo(s) siguiente(s): `Limpiar mensajes`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug 2 encontrado y corregido durante la construcción (2026-08-11)**: al clonar este nodo, quedó pegado al final del código texto de instrucción (no JS) — hubiera roto en tiempo de ejecución con `SyntaxError`. Corregido antes de la primera prueba.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan), bug de pegado corregido en la misma sesión.
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 17 a 12, sin cambios de contenido.
