# Índice del flujo: Limpieza - Resumir y purgar mensajes_historial

## Visión global

Workflow de mantenimiento periódico (`Limpieza - Resumir y purgar
mensajes_historial`, id n8n `JdPyPr0gZHzYdD3z`) que evita que
`mensajes_historial` (log/auditoría de cada mensaje desde el inicio del
proyecto, ya no es la memoria real del bot desde el 2026-07-27) crezca sin
límite. Corre solo, una vez al día a las 03:00, sin intervención de ningún
flujo de conversación. Enfoque híbrido: retención cruda de 90 días +
resumen estructurado permanente — nunca borrado simple, para no perder
información útil (turnos gestionados, aclaraciones del paciente) apenas se
cumple el plazo.

## Nodos principales

- `01-schedule-trigger.md` → dispara la corrida diaria a las 03:00.
- `02-conversaciones-a-archivar.md` → detecta conversaciones inactivas hace 90+ días sin resumen.
- `03-loop-conversaciones.md` → procesa una conversación a la vez.
- `04-traer-mensajes-de-la-conversacion.md` → trae todos los mensajes de la conversación actual, en orden cronológico.
- `05-armar-transcript.md` → consolida los mensajes en un solo texto para el resumen.
- `06-generar-resumen.md` → genera el resumen estructurado con IA (`gpt-4.1-mini`).
- `07-guardar-resumen.md` → inserta el resumen en `resumenes_conversaciones` (tabla que nunca se borra).
- `08-purgar-mensajes-crudos.md` → borra los mensajes crudos ya resumidos.

## Conexiones y lógica

### Disparo y detección

- **`Schedule Trigger` → `Conversaciones a archivar`**
  - **Razón**: arranca el ciclo una vez al día, sin depender de ningún
    evento externo.
  - **Lógica**: sin condición — dispara siempre a las 03:00. Este workflow
    tiene `settings.timezone: America/Argentina/Buenos_Aires`, a diferencia
    del resto de los workflows documentados (que corren con el default de
    la instancia, Nueva York) — las 03:00 son hora de {{CIUDAD}}, no de
    Nueva York.

- **`Conversaciones a archivar` → `Loop conversaciones`**
  - **Razón**: solo interesa procesar conversaciones ya inactivas (90+
    días) y todavía no resumidas, para no reprocesar ni tocar
    conversaciones recientes.
  - **Lógica**: `SELECT conversation_id, telefono, MAX(created_at),
    COUNT(*) FROM mensajes_historial WHERE conversation_id NOT IN (SELECT
    conversation_id FROM resumenes_conversaciones) GROUP BY
    conversation_id, telefono HAVING MAX(created_at) < NOW() - INTERVAL
    '90 days'`.

### Loop por conversación

- **`Loop conversaciones` → `Traer mensajes de la conversación`**
  - **Razón**: procesar una conversación a la vez evita mezclar
    transcripts distintos en un mismo prompt de resumen.
  - **Lógica**: `SplitInBatches` (batch size 1), salida 1 (item actual)
    mientras queden conversaciones sin procesar.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (loop done) | no quedan conversaciones sin procesar | sin conexión (fin del workflow) |
| Output 1 (item actual) | queda al menos una conversación sin procesar | `Traer mensajes de la conversación` |

- **`Traer mensajes de la conversación` → `Armar transcript`**
  - **Razón**: el resumen necesita ver la conversación completa en orden,
    no solo el conteo de mensajes.
  - **Lógica**: `SELECT rol, contenido, created_at FROM mensajes_historial
    WHERE conversation_id = $1 ORDER BY created_at ASC`.

- **`Armar transcript` → `Generar resumen`**
  - **Razón**: puente entre el formato tabular de Postgres y el texto
    libre que necesita el prompt de resumen.
  - **Lógica**: junta todas las filas en líneas `rol: contenido`, devuelve
    un solo item con `conversation_id`/`telefono`/`cantidad_mensajes`/`transcript`.

- **`Generar resumen` → `Guardar resumen`**
  - **Razón**: es el corazón del flujo — un solo llamado a IA resume la
    conversación completa (no decide mensaje por mensaje), evitando tanto
    la pérdida total de contexto del borrado simple como el riesgo de
    fragmentación de un agente que elige qué borrar.
  - **Lógica**: `gpt-4.1-mini` devuelve texto breve con nombre, teléfono si
    difiere, turnos gestionados y aclaraciones importantes — omite lo que
    no aparezca, sin inventar. Salida en `output[0].content[0].text`
    (formato Responses API).

- **`Guardar resumen` → `Purgar mensajes crudos`**
  - **Razón**: garantiza el orden estricto resumen → borrado — el DELETE
    solo corre si el INSERT del resumen tuvo éxito (comportamiento default
    de n8n al detenerse ante error).
  - **Lógica**: `INSERT INTO resumenes_conversaciones (conversation_id,
    telefono, resumen, cantidad_mensajes_originales) VALUES ($1, $2, $3,
    $4)`.

- **`Purgar mensajes crudos` → `Loop conversaciones`**
  - **Razón**: cierra el ciclo, mismo patrón que `Purgar mensajes viejos`
    en "Limpieza - Purgar memoria n8n_chat_histories".
  - **Lógica**: `DELETE FROM mensajes_historial WHERE conversation_id =
    $1`.

## Estado actual del flujo

- **Implementados**: los 8 nodos, activo en producción desde 2026-08-05.
  Validado con `n8n_validate_workflow` (0 errores). Probado de punta a
  punta con mensajes de WhatsApp reales (ejecución n8n id `1969`):
  resumen guardado con texto limpio, mensajes crudos purgados. Intervalo
  de retención confirmado en `90 days` en producción (2026-08-10).
- **En desarrollo**: ninguno.
- **Pendientes**: ninguno. Dos temas relacionados quedaron derivados a
  otros documentos, no bloquean este flujo:
  - Memoria de largo plazo del agente entre visitas (usar
    `resumenes_conversaciones` como contexto) —
    `futuras mejoras/memoria-largo-plazo-con-resumenes.md`.
  - `n8n_chat_histories` tiene el mismo problema de crecimiento sin
    límite, pero es una tabla distinta (memoria real del `AI Agent`, no
    log de auditoría) — investigación propia en
    `today's plan/investigacion-n8n-chat-histories.md`.

## Historial de cambios

- 2026-08-05 — Creación del flujo completo (8 nodos), construido y probado
  de punta a punta en n8n con mensajes reales.
- 2026-08-10 — Documentado (index, notas de nodo, node-list) tras
  confirmar contra n8n que el intervalo de retención quedó en `90 days`
  (valor de producción, no el usado durante la prueba).
- 2026-09-24 (L8) — Índice movido de `index/index-Limpieza de historial.md`
  a `index/8-Programados/`, sin cambios de contenido. Releído contra n8n
  (`updatedAt` 2026-08-07T15:53:11.167Z, sin cambios): las 8 notas de nodo y
  este índice coincidían exactos, ninguna discrepancia.
- 2026-09-24 (cierre del lote L8) — chequeo mecánico contra n8n (mismo
  `updatedAt`): se corrigieron 2 cosas que había dejado el subagente
  anterior — la nota 05 (`Armar transcript`) no tenía el código completo
  (era corto y crítico, baranda 11) y la nota 01 (`Schedule Trigger`) no
  documentaba que este workflow tiene su propia `timezone`
  (`America/Argentina/Buenos_Aires`) en `settings`, a diferencia del resto
  de los workflows ya documentados.
