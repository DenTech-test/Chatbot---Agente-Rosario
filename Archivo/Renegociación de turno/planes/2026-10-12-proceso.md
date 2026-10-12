# Tanda de Renegociación + tema 41 — investigación (2026-10-11)

Detalle de lo leído para armar `tanda-renegociacion.md`. Solo se lee si hace
falta revisar una causa.

## Lectura de los workflows (n8n-mcp, 11/10)

- `Detectar turnos afectados` (`QQNHlE4sFH5Lt74l`): `versionId`
  `1ce996f6…` ≠ `activeVersionId` `47da20de…`. `get_workflow_versions_diff`:
  la única diferencia es `Guardar conversation_id en renegociación`
  (`onError: continueRegularOutput` agregado y `RETURNING id` al final del
  `UPDATE`). El `content` de `Call 'Renegociación de turno'` es igual en los
  dos: empieza con `="[SISTEMA] Se bloqueó tu turno del " + $('When Executed
  by Another\nWorkflow')…`, sin `{{ }}`.
- `Renegociación de turno` (`qaIjHARdOqVI2nIt`): publicado = borrador.
  Conexiones: `Esperar 2 segundos` → [`Loop Over Items`, `HTTP Request`] en
  paralelo (mismo patrón del tema 28 en el Cerebro). La descripción de `Call
  'Reagendar turno'` es la del Cerebro ("Usar solo después de llamar a
  Consultar mis turnos…").
- `Vencer renegociaciones` (`Lrwhqj6rgUkI7zDc`): publicado = borrador.
  `Marcar renegociación vencida` sin `alwaysOutputData`; `Call 'Cancelar
  turno'` sin `onError`; `Preparar mensaje de cierre` con la fecha cruda.
  Tiene `errorWorkflow` (tanda 2).
- `Cancelar turno` (`PG4C3sSwatVgIMjx`): responde `{cancelado: true, mensaje}`
  o `{cancelado: false, motivo: "turno_no_encontrado"}` cuando el turno no
  está `confirmado`. Si la sincronización con Calendar responde
  `sync_exitosa: false`, igual devuelve `cancelado: true` y manda su propio
  Telegram. Lo que hace fallar la ejecución es una excepción (Postgres, o un
  error dentro de la llamada): si pasa **después** del `UPDATE`, el turno ya
  quedó `cancelado`, el cron lo vuelve a `pendiente` y en el reintento
  `Cancelar turno` responde `cancelado: false` sin volver a sincronizar ni
  avisar al paciente (por eso el Telegram de 5j; revisión de Codex, punto 10).
- `Reagendar turno (dentista)` y `Cancelar turno (dentista)`: no tocan
  `renegociaciones_activas` (revisión de Codex, punto 1). Los nodos que
  siguen al punto donde se inserta el cierre leen `$('Traer turno')` y el
  trigger, no `$json`.
- `Derivar a dentista` (`z976901fyjbuhaBy`): publicado = borrador. Entradas
  `account_id`, `conversation_id`, `motivo`. 4 nodos, termina en `Guardar
  etiquetas`.
- `Cerebro del agente`: `Call 'Derivar a dentista'` pasa `accountId`,
  `conversationId` y `motivo` (`$fromAI`). `Avisar dentista (verificación)`
  (rama del grounding) también llama a `Derivar a dentista`. El `cliente_id`
  está en `$('Preparar entrada').item.json.clienteId` (lo usa `Call 'Agendar
  turno'`).
- `clientes` no tiene un "dentista de cabecera": el dentista del paciente
  sale de sus turnos.
- Patrón para escribirle al dentista: `Preguntar por turno terminado`
  (conversación = última de `mensajes_historial` con su teléfono, POST a
  Chatwoot con la credencial del Agent Bot, guardar en `mensajes_historial`,
  Telegram si no hay conversación o falla el envío).

## Doble confirmación de Renegociación (D5, D6)

Ejecuciones del 08/10 (bandeja de la tanda 2), conversación 75:

| Ejec. | Paciente | Agente |
|---|---|---|
| 12305 | "pasalo al miércoles 21 a las 11" | "Sí, el miércoles 21 a las 11 está disponible. ¿Te lo dejo en ese horario?" |
| 12310 | "sí" | "Listo, quedó reagendado para el miércoles 21 a las 11." |
| 12336 | "pasalo al miércoles 28 a las 11" | "Sí, el miércoles 28 a las 11 está disponible. ¿Te lo dejo en ese horario?" |
| 12341 | "sí" (con el bloqueo sembrado, D6) | "Perdón, justo se ocupó el de las 11…" |

Una sola pregunta en los dos. La nota de `casos.md` ("A7, D5 y D6 pidieron
confirmación dos veces") no se ve en estas ejecuciones: no se cambia el
prompt por esto.

## WhatsApp fuera de las 24 h

Hoy todos los avisos del bot (renegociación, cierre de día, avisos al
paciente) salen como texto libre por Chatwoot. Con la API oficial tienen que
ser plantillas aprobadas por Meta (`pase-a-produccion.md`): el aviso de
derivación al dentista entra en esa misma lista. No cambia esta tanda.
