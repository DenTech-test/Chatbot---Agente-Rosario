# Grupo: 8-Programados

## Qué hace este grupo

Dos barridos periódicos mantienen el historial y la memoria; Notificación de error avisa por Telegram ante fallos. Enviar recordatorios de turnos agrega avisos cada 15 minutos: BORRADOR SIN PUBLICAR y APAGADO hasta la salida; publicarlo lo prende. Llama a Avisar al paciente en 4-Compartidas.

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Limpieza - Resumir y purgar mensajes_historial | `JdPyPr0gZHzYdD3z` | Por nodo | Una vez al día, resume con IA y purga las conversaciones de `mensajes_historial` inactivas hace 90+ días | `nodos/8-Programados/Limpieza - Resumir y purgar mensajes_historial/`, `index/8-Programados/Limpieza - Resumir y purgar mensajes_historial.md` |
| Limpieza - Purgar memoria n8n_chat_histories | `JEBhk4uylKdWfKNZ` | Por nodo | Cada 1 hora, purga `n8n_chat_histories` para mantener cada sesión por debajo de 25 mensajes, sin cortar un par `tool_calls`/`tool` | `nodos/8-Programados/Limpieza - Purgar memoria n8n_chat_histories/`, `index/8-Programados/Limpieza - Purgar memoria n8n_chat_histories.md` |
| Notificación de error | `GauPCQRT2vpzfG9C` | Por nodo (excepción: ya tenía notas por nodo) | Avisa por Telegram a Dueño cuando otro workflow falla en producción | `nodos/8-Programados/Notificación de error/`, `index/8-Programados/Notificación de error.md` |
| Enviar recordatorios de turnos | `I8WHgH3sbXWp5EE8` | Por nodo | Cada 15 min selecciona, reserva y envía avisos; borrador apagado hasta salida | `nodos/8-Programados/Enviar recordatorios de turnos/`, `index/8-Programados/Enviar recordatorios de turnos.md` |

## Cómo se llaman entre sí y con otros grupos

Los dos barridos y Notificación de error no tienen nodos Execute Workflow ni toolWorkflow. Relaciones nuevas verificadas:

| Desde (workflow → nodo) | Llama a (workflow, ID) | Tipo |
|---|---|---|
| Enviar recordatorios de turnos (borrador sin publicar, apagado hasta la salida) → `Call 'Avisar al paciente'` | Avisar al paciente (`JZEfWBgoX5MWKhxJ`) | Execute Workflow — `waitForSubWorkflow: true` |
| Avisar al paciente (`settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |
| Enviar recordatorios de turnos (borrador; `settings.errorWorkflow`) → Notificación de error | Notificación de error (`GauPCQRT2vpzfG9C`) | errorWorkflow |

La única relación entre "Notificación de error" y el resto del sistema es
por `settings.errorWorkflow` (configuración de workflow, no un nodo): al
menos "Recepción anterior" (`1-Entrada`) y "Cerebro del agente"
(`2-Paciente`) lo tienen seteado; "Agendar turno" (`2-Paciente`) confirma
que no. El resto de los workflows ya documentados (L1-L7) no se releyeron
en este lote solo para chequear este campo — ver "A confirmar con Dueño"
del node-list.

## Historial de cambios

- 2026-09-24 (L8): `_grupo.md` creado junto con la documentación completa
  de los 3 workflows. "Limpieza - Resumir y purgar mensajes_historial" ya
  tenía notas e índice (movidos por el L0 desde `nodos-Limpieza de
  historial/` e `index/index-Limpieza de historial.md`, revisados sin
  cambios de contenido). "Limpieza - Purgar memoria n8n_chat_histories" y
  "Notificación de error" no tenían documentación en `nodos/`/`index/`
  (solo en `Archivo/`) — escritos/movidos por primera vez en este lote.

- 2026-10-16: recordatorios-configurables; Avisar al paciente publicado y Enviar recordatorios de turnos en borrador apagado hasta salida. Llamada y errorWorkflow de ambos contrastados con n8n-nativo.
