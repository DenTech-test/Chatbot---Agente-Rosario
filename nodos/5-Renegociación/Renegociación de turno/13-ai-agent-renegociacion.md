# Nodo 13: AI Agent

- **ID en n8n**: `f3b0b931-ef52-4299-822c-db75cf6f72f8`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: AI Agent (`@n8n/n8n-nodes-langchain.agent`, v3.1)
- **Nombre visible**: AI Agent
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11 (negociación completa hasta reagendar, ejecuciones `3411`/`3415`/`3419`).

- **Descripción**:
  Genera la respuesta que negocia el nuevo horario con el paciente — tanto el mensaje que arranca la charla (`[SISTEMA]`) como cada respuesta suya durante la negociación.

- **Rol en el sistema**:
  Es el agente dedicado de la Fase 3: alcance mucho más chico que "Cerebro del agente" (solo negocia un reagendo puntual de un turno ya identificado, nunca agenda nuevo, cancela, ni deriva a la clínica).

- **Credenciales**: N/A directamente (usa `OpenAI Chat Model` y `Postgres Chat Memory` conectados).

- **Entradas**: `{ content, conversation_id, account_id, telefono, nombre, cliente_id, turno_id, es_inicio, dentista_id, tratamiento_id, contextoTemporal }`, de `Contexto temporal`.

- **Configuración de IA**:
  - **Modelo**: `gpt-4.1-mini` (nodo 12).
  - **Temperature / parámetros de generación**: por defecto.
  - **System prompt**: texto completo en `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md` — variables `{{ $json.nombre }}`, `{{ $json.contextoTemporal }}`, `{{ $json.content }}`. Detecta el prefijo `[SISTEMA]` en `content` para distinguir "yo arranco la charla" de "el paciente me está respondiendo". 6 reglas: preguntar el día si falta, siempre llamar a "Consultar disponibilidad" antes de ofrecer horario (usando `hora_deseada_disponible` si el paciente pidió una hora puntual), confirmar antes de reagendar, no rendirse ante un rechazo (priorizar no perder al paciente), nunca inventar disponibilidad, pedir reformular si no entiende.
  - **Tools adjuntas**: `Call 'Consultar disponibilidad'` (nodo 14, horarios libres reales) y `Call 'Reagendar turno'` (nodo 15, confirma el cambio).
  - **Memoria / contexto**: `Postgres Chat Memory` (nodo 11), ventana de 25 mensajes por `conversation_id`.

- **Parámetros técnicos**:
  - `promptType: define`, `text: {{ $json.content }}`.

- **Expresiones clave**:
  - `{{ $json.content }}` → tanto el prompt de usuario como la variable `Mensaje actual` del systemMessage.

- **Comportamiento**: No incluye la regla de cierre de conversación (`NO_RESPONDER`) que sí tienen "Cerebro del agente" y "Asesor Dentista" — este workflow no tiene el nodo `Filter` correspondiente armado (ver prompt, sección "Diferencia con prompt-cerebro.md").

- **Salidas**: `{ output: string }` → en paralelo a `Sanitizar formato` (nodo 16) e `Insertar mensaje assistant` (nodo 22).

- **Conexiones**:
  - Nodo(s) anterior(es): `Contexto temporal` (main); `OpenAI Chat Model` (ai_languageModel); `Postgres Chat Memory` (ai_memory); `Call 'Consultar disponibilidad'`/`Call 'Reagendar turno'` (ai_tool).
  - Nodo(s) siguiente(s): `Sanitizar formato` y `Insertar mensaje assistant` (fan-out en paralelo).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - A diferencia de "Asesor Dentista" (que devuelve texto y deja que "Cerebro del agente" lo sanitice/divida/mande), este `AI Agent` alimenta su **propia** cola de salida (decisión 5 del plan) — no hay ningún "Cerebro del agente" en el medio cuando este agente arranca la charla.
  - Placeholder de prueba usado hasta el paso 7 del plan; el prompt real se pegó y validó el 2026-08-11 (ver `prompt-renegociacion-turno.md`).

- **Historial de cambios**:
  - 2026-08-11: nodo creado con systemMessage placeholder (paso 4 del plan).
  - 2026-08-11: prompt real pegado (paso 7), incluyendo el fix de `dentista_id`/`tratamiento_id` fijos en `Call 'Consultar disponibilidad'`.
  - 2026-08-11: confirmado en producción negociando de punta a punta hasta un reagendo real (ejecuciones `3411`→`3419`, turno `38`).
