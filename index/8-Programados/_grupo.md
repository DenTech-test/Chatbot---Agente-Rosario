# Grupo: 8-Programados

## Qué hace este grupo

Workflows de mantenimiento que corren solos, sin que ningún flujo de
conversación los dispare: dos barridos periódicos (`Schedule Trigger`) que
evitan que dos tablas crezcan sin límite, y un mini-flujo reusable que avisa
por Telegram cuando otro workflow falla. Ninguno de los 3 llama ni es
llamado por un workflow de otro grupo salvo por la relación indirecta de
Error Workflow (configuración a nivel workflow, no un nodo `Execute
Workflow`/`toolWorkflow`).

## Workflows

| Workflow | ID | Tipo de doc | Qué hace (1 línea) | Documentación |
|---|---|---|---|---|
| Limpieza - Resumir y purgar mensajes_historial | `JdPyPr0gZHzYdD3z` | Por nodo | Una vez al día, resume con IA y purga las conversaciones de `mensajes_historial` inactivas hace 90+ días | `nodos/8-Programados/Limpieza - Resumir y purgar mensajes_historial/`, `index/8-Programados/Limpieza - Resumir y purgar mensajes_historial.md` |
| Limpieza - Purgar memoria n8n_chat_histories | `JEBhk4uylKdWfKNZ` | Por nodo | Cada 1 hora, purga `n8n_chat_histories` para mantener cada sesión por debajo de 25 mensajes, sin cortar un par `tool_calls`/`tool` | `nodos/8-Programados/Limpieza - Purgar memoria n8n_chat_histories/`, `index/8-Programados/Limpieza - Purgar memoria n8n_chat_histories.md` |
| Notificación de error | `GauPCQRT2vpzfG9C` | Por nodo (excepción: ya tenía notas por nodo) | Avisa por Telegram a Dueño cuando otro workflow falla en producción | `nodos/8-Programados/Notificación de error/`, `index/8-Programados/Notificación de error.md` |

## Cómo se llaman entre sí y con otros grupos

Ninguno de los 3 workflows tiene nodos `Execute Workflow` ni `toolWorkflow`
— no se llaman entre sí ni a workflows de otros grupos.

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
