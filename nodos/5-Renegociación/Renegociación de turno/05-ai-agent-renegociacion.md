# Nodo 05: AI Agent

- **ID en n8n**: `f3b0b931-ef52-4299-822c-db75cf6f72f8`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: AI Agent (`@n8n/n8n-nodes-langchain.agent`, v3.1)
- **Nombre visible**: AI Agent
- **Grupo funcional**: Agente de renegociación conversacional (Fase 3)
- **Estado**: Productivo, probado en producción el 2026-08-11 (negociación completa hasta reagendar, ejecuciones `3411`/`3415`/`3419`).

- **Descripción**:
  Genera la respuesta que negocia el nuevo horario con el paciente — tanto el mensaje que arranca la charla (`[SISTEMA]`) como cada respuesta suya durante la negociación, incluida la cancelación explícita del turno si el paciente la pide.

- **Rol en el sistema**:
  Es el agente dedicado de la Fase 3: alcance mucho más chico que "Cerebro del agente" (solo negocia un reagendo puntual de un turno ya identificado, o su cancelación, nunca agenda un turno nuevo ni deriva a la clínica).

- **Credenciales**: N/A directamente (usa `OpenAI Chat Model` y `Postgres Chat Memory` conectados).

- **Entradas**: `{ content, conversation_id, account_id, telefono, nombre, cliente_id, turno_id, es_inicio, dentista_id, tratamiento_id, contextoTemporal }`, de `Contexto temporal`.

- **Configuración de IA**:
  - **Modelo**: `gpt-5.6-terra` (nota 04) — ver "Notas / gotchas", cambió desde el placeholder original.
  - **Temperature / parámetros de generación**: por defecto (ver nota 04, `reasoningEffort: low`).
  - **System prompt**: texto completo en `prompt de agentes/renegociacion de turno/prompt-renegociacion-turno.md` (v10) — variables `{{ $json.nombre }}`, `{{ $json.contextoTemporal }}`, `{{ $json.content }}`. Comparado el `systemMessage` real del nodo contra ese archivo: **coincide carácter a carácter** con el cuerpo de la v10 (Identidad y rol, Seguridad, Tono, las 10 reglas, Resolución de fechas ambiguas, Contexto de esta conversación). Detecta el prefijo `[SISTEMA]` en `content` para distinguir "yo arranco la charla" de "el paciente me está respondiendo". 10 reglas: preguntar el día si falta; siempre llamar a "Consultar disponibilidad" antes de ofrecer horario (usando `hora_deseada_disponible` si el paciente pidió una hora puntual); confirmar antes de reagendar; no rendirse ante un rechazo (proponer alternativas propias); nunca inventar disponibilidad; pedir reformular si no entiende; **regla 7** — cierre de conversación (`NO_RESPONDER`, ver nota 09 "Filtrar cierre"); **regla 8** — cancelación explícita (confirmar una vez, llamar a `Call 'Cancelar turno (renegociación)'`, nunca afirmar sin la herramienta); **regla 9** — pedido fuera de este reagendo (reconocer con cortesía, no intentar resolverlo); **regla 10** — respuesta abierta sobre el día ("cualquier día") → elegir 2-3 fechas concretas y consultarlas, en vez de devolver la pregunta.
  - **Tools adjuntas**: `Call 'Consultar disponibilidad'` (nota 06, horarios libres reales), `Call 'Reagendar turno'` (nota 07, confirma el reagendo) y `Call 'Cancelar turno (renegociación)'` (nota 08, cancela el turno si el paciente lo pide — sumada el 2026-09-09).
  - **Memoria / contexto**: `Postgres Chat Memory` (nota 03), ventana de 25 mensajes por `conversation_id`.

- **Parámetros técnicos**:
  - `promptType: define`, `text: {{ $json.content }}`.

- **Expresiones clave**:
  - `{{ $json.content }}` → tanto el prompt de usuario como la variable `Mensaje actual` del systemMessage.

- **Comportamiento**: A diferencia de lo que documentaba la versión anterior de esta nota, este workflow **sí** tiene la rama de cierre de conversación armada: la salida del `AI Agent` pasa primero por `Filtrar cierre` (nota 09, un `Filter` que corta el `main` cuando el modelo responde exactamente `NO_RESPONDER`) antes de llegar a `Sanitizar formato`/`Insertar mensaje assistant`. Con la regla 8 del prompt (v6+), también puede decidir llamar a `Call 'Cancelar turno (renegociación)'` en vez de `Call 'Reagendar turno'` si el paciente pide cancelar.

- **Salidas**: `{ output: string }` → a `Filtrar cierre` (nota 09).

- **Conexiones**:
  - Nodo(s) anterior(es): `Contexto temporal` (main); `OpenAI Chat Model` (ai_languageModel); `Postgres Chat Memory` (ai_memory); `Call 'Consultar disponibilidad'`/`Call 'Reagendar turno'`/`Call 'Cancelar turno (renegociación)'` (ai_tool).
  - Nodo(s) siguiente(s): `Filtrar cierre` (main).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - A diferencia de "Asesor Dentista" (que devuelve texto y deja que "Cerebro del agente" lo sanitice/divida/mande), este `AI Agent` alimenta su **propia** cola de salida (decisión 5 del plan original) — no hay ningún "Cerebro del agente" en el medio cuando este agente arranca la charla.
  - **Corrección de esta nota (2026-09-24)**: la versión anterior decía que este workflow "no incluye la regla de cierre de conversación... no tiene el nodo `Filter` correspondiente armado". Eso ya estaba desactualizado desde el 2026-08-11 mismo: el propio changelog de `prompt-renegociacion-turno.md` (entrada "regla 7, detección de cierre de conversación") registra que el `Filter` "Filtrar cierre" **ya estaba armado y cableado** en el workflow real ese mismo día — la nota nunca se corrigió hasta ahora. Confirmado de nuevo contra n8n en este lote: el nodo existe (ver nota 09) y está conectado.
  - **Modelo cambiado sin registrar en `modelo-por-agente.md`**: ese plan (2026-09-06) dice "Renegociación de turno: `gpt-5.6-luna` ✅ aplicado, `reasoningEffort: high` ✅ aplicado". El nodo real hoy usa `gpt-5.6-terra` / `low` — pero esto **sí** está documentado, en el propio changelog v8 de `prompt-renegociacion-turno.md` (2026-09-16): "Dueño sube este agente de `gpt-5.6-luna` (effort high) a `gpt-5.6-terra` (effort low) — mismo modelo base que ya usa el Cerebro, para darle más margen de iniciativa". `modelo-por-agente.md` quedó desactualizado, no es una regresión.

- **Historial de cambios**:
  - 2026-08-11: nodo creado con systemMessage placeholder (paso 4 del plan).
  - 2026-08-11: prompt real pegado (paso 7), incluyendo el fix de `dentista_id`/`tratamiento_id` fijos en `Call 'Consultar disponibilidad'`.
  - 2026-08-11: confirmado en producción negociando de punta a punta hasta un reagendo real (ejecuciones `3411`→`3419`, turno `38`).
  - 2026-08-11 (regla 7): se agrega al prompt la detección de cierre (`NO_RESPONDER`) — el `Filter` "Filtrar cierre" ya estaba armado en n8n desde antes.
  - 2026-09-08 (v3, doc `defensa-de-seguridad.md`): párrafo de seguridad nuevo.
  - 2026-09-07 (v4): estructura híbrida (headers `##`), variables movidas a `## Contexto de esta conversación` al final.
  - 2026-09-08 (v5): regla 2 (hora puntual no libre) y regla 4 (alternativas propias) más proactivas; `## Tono` con frase de encuadre.
  - 2026-09-09 (v6, doc 4 `4-cancelar-desde-renegociacion.md`): tool nueva `Call 'Cancelar turno (renegociación)'` + regla 8 + guardrail "no afirmar sin herramienta".
  - 2026-09-09 (v7, `ruteo-renegociacion-multiturno.md`): regla 9 (pedido fuera de este reagendo).
  - 2026-09-16 (v8): regla 10 (respuesta abierta sobre el día) + cambio de modelo `gpt-5.6-luna`/high → `gpt-5.6-terra`/low.
  - 2026-09-16 (v9): se agrega `contextoTemporal` interpolado + sección "Resolución de fechas ambiguas".
  - 2026-09-16 (v10): cruce contra `prompt-cerebro.md`/`prompt-asesor-dentista.md` — se agrega `## Seguridad` (dato de disponibilidad no reusable de mensajes propios), ajuste de regla 10, ampliación de "Resolución de fechas ambiguas".
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 13 a 05; corregidas las conexiones (pasa por `Filtrar cierre`, nota 09), el modelo/reasoningEffort, las tools (se suma `Call 'Cancelar turno (renegociación)'`) y el resumen de reglas del prompt (6 → 10).
