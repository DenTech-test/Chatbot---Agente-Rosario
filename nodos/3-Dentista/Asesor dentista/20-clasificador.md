# Nodo 20: Clasificador

- **ID en n8n**: `5a62ed95-8427-4e4e-8e87-3c9477b81285`
- **Workflow / archivo**: "Asesor dentista" (`ATCmt3cnHKezcwZw`).
- **Tipo**: Basic LLM Chain (`@n8n/n8n-nodes-langchain.chainLlm`, v1.9)
- **Nombre visible**: Clasificador
- **Grupo funcional**: Clasificación stock/agenda (escalón 4 de `today's plan/reduccion-tokens-openai.md`)
- **Estado**: Productivo desde el 2026-09-29; probado el 2026-10-01 (stock 5/5, agenda 3/3, cambios de tema 3/3 con el Asesor v24).

- **Descripción**:
  Decide con un modelo barato (`gpt-5.6-luna`) si el mensaje del dentista es
  de stock o de agenda, antes de llamar a ningún agente grande.

- **Rol en el sistema**:
  Hasta el escalón 4, todo mensaje de stock pasaba primero por el `AI Agent`
  del Asesor (Terra, ~8 mil tokens) solo para que contestara
  `DERIVAR_STOCK`. Ahora los mensajes de stock van directo a Stock. Ahorro
  esperado: ~25 % de los tokens de un mensaje de stock. El modelo y el
  prompt salen del banco de prueba (`today's plan/banco-clasificador-casos.md`,
  `## Resultados`: luna `low`, 86/86).

- **Credenciales**: N/A directamente (usa la de `OpenAI Chat Model1`).

- **Entradas**: el ítem de `Último mensaje del bot` (`{ ultimo_bot }` o `{}`).
  `cierre_pendiente` y `chatInput` se leen por nombre de nodo de `Edit Fields`.

- **Parámetros técnicos**:
  - `promptType`: `define`.
  - `text`:
    ```
    =Clasificá el mensaje que un dentista le manda a su asistente de WhatsApp.

    stock: insumos y materiales del consultorio. Cuánto queda de algo, compras, roturas, recuentos, materiales usados en un turno, agregar un insumo, la lista de compras. También va a stock, si "Turnos sin marcar" es sí, la respuesta al cierre del día: quién vino, quién faltó, "vinieron todos", a qué turno se refiere.
    agenda: todo lo demás. Turnos, bloqueos, disponibilidad, pacientes, saludos, agradecimientos, preguntas generales. Si "Turnos sin marcar" es no, "faltó X" es agenda.

    Si el mensaje es corto y depende de lo anterior ("sí", "dale", "intenta de nuevo", un número), decidí por el último mensaje del bot.

    Respondé solo una palabra: stock o agenda.

    Turnos sin marcar: {{ $('Edit Fields').item.json.cierre_pendiente ? 'sí' : 'no' }}
    Último mensaje del bot: {{ $json.ultimo_bot || '(ninguno)' }}
    Mensaje del dentista: {{ $('Edit Fields').item.json.chatInput }}
    ```
  - `batching`: `{}` (sin configurar).
  - Sin output parser.

- **Expresiones clave**:
  - `$('Edit Fields').item.json.cierre_pendiente ? 'sí' : 'no'` → si el
    dentista tiene turnos terminados sin marcar (lo calcula
    `Traer agenda del dentista`).
  - `$json.ultimo_bot || '(ninguno)'` → el último mensaje real del bot, o
    `(ninguno)` en una conversación nueva.
  - `$('Edit Fields').item.json.chatInput` → el mensaje del dentista.

- **Comportamiento**:
  Una sola llamada al modelo, sin memoria ni tools. El prompt es fijo hasta
  "Turnos sin marcar", así OpenAI lo puede cachear (`promptCacheKey:
  clasificador` en el modelo).

- **Salidas**:
  - `{ text: "stock" | "agenda" }` (puede venir con mayúsculas o
    puntuación; el `If` siguiente lo normaliza).
  - Va a: `If: ¿Es stock?`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Último mensaje del bot` (main),
    `OpenAI Chat Model1` (ai_languageModel).
  - Nodo(s) siguiente(s): `If: ¿Es stock?` (main, índice 0).

- **Manejo de errores (configuración)**: N/A (sin `onError`, sin reintentos).

- **Notas / gotchas**:
  - Cualquier respuesta que no sea "stock" va al Asesor. Es el lado seguro:
    el error que más daña es mandar agenda a Stock (criterio del banco), y
    aun así Stock tiene la red `DERIVAR_ASESOR`.
  - **Riesgo aceptado (prompt del Asesor v24):** si el clasificador manda a
    agenda un "sí" que contesta el mensaje de cierre del día, el Asesor ya
    no lo pasa a Stock. En el banco no hubo ningún error de ese tipo.

- **Historial de cambios**:
  - 2026-09-29 (`today's plan/reduccion-tokens-openai.md`, escalón 4): nodo
    creado por Dueño como `Basic LLM Chain`, con el prompt de
    `## Workflow de prueba` de `banco-clasificador-casos.md`.
  - 2026-10-01: renombrado a `Clasificador`. Nota nueva, escrita contra n8n
    (updatedAt 2026-10-01T17:45:56.401Z).
