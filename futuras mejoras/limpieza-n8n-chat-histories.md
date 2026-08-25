# Purgar `n8n_chat_histories` — referencia para diseño futuro

Este archivo es solo referencia. No forma parte del plan de trabajo actual
(ver `today's plan/limpieza-historial.md`). Documenta una idea que surgió
al terminar de construir el flujo `Limpieza - Resumir y purgar
mensajes_historial` (2026-08-05), para no perder el contexto de esa
conversación.

## El problema

`n8n_chat_histories` (tabla que usa el nodo `Postgres Chat Memory` de
`Cerebro del agente`) tiene el mismo problema que tenía
`mensajes_historial` antes de la limpieza: crece sin límite, nadie la
purga.

## Por qué la solución es más simple que la de `mensajes_historial`

`n8n_chat_histories` guarda esencialmente el mismo contenido conversacional
que `mensajes_historial` (mismo `conversation_id`/`session_id`), solo que
en el formato interno del nodo de LangChain. Esas conversaciones **ya
quedan resumidas** por el flujo `Limpieza - Resumir y purgar
mensajes_historial` una vez que pasan los 90 días. Generar un segundo
resumen de la misma conversación sería redundante — acá alcanzaría con un
**borrado simple por antigüedad**, sin paso de IA.

## Punto a confirmar antes de diseñar esto

No está confirmado si `n8n_chat_histories` tiene alguna columna de fecha
(`created_at` o similar) para filtrar por antigüedad — la tabla la crea
automáticamente el nodo Postgres Chat Memory, y en algunas versiones el
esquema default es solo `id`, `session_id`, `message` (sin timestamp). Si
no la tiene, hay dos caminos:
- Agregar una columna de fecha a mano (si el nodo lo permite sin romper
  nada).
- Cruzar por `conversation_id`/`session_id` contra
  `resumenes_conversaciones.fecha_generado` (ambas tablas comparten esa
  clave) — si ya existe un resumen para esa conversación, sus filas en
  `n8n_chat_histories` son candidatas a borrar, sin necesitar fecha propia
  en esta tabla.

## Cuándo retomar

Cuando Dueño quiera avanzar, confirmar primero el esquema real de
`n8n_chat_histories` en Supabase, y entra como tarea nueva en el flujo de
trabajo normal del proyecto (ver `AGENTS.md`).
