# Memoria de largo plazo del agente usando `resumenes_conversaciones` — referencia para diseño futuro

Este archivo es solo referencia. No forma parte del plan de trabajo actual
(ver `today's plan/limpieza-historial.md`). Documenta una idea que surgió
al terminar de construir el flujo `Limpieza - Resumir y purgar
mensajes_historial` (2026-08-05), para no perder el contexto de esa
conversación.

## El problema

Hoy `Cerebro del agente` no tiene memoria entre visitas separadas de un
mismo paciente. La memoria activa (`Postgres Chat Memory`, tabla
`n8n_chat_histories`) está acotada a la sesión actual (`conversation_id`,
últimos 10 mensajes) — si un paciente escribe hoy y vuelve a escribir en 4
meses (probablemente con un `conversation_id` nuevo), el agente no tiene
ningún rastro de la conversación anterior. Esto ya era así antes de la
limpieza de `mensajes_historial` — no es algo que rompió la limpieza, es
una limitación que ya existía.

## La idea

Con `resumenes_conversaciones` (tabla nueva, ver
`Archivo/Limpieza de historial/` una vez archivado el flujo) ya existe un
resumen estructurado y permanente de cada conversación vieja, indexado por
`telefono`. Se podría usar como lookup al arrancar una conversación nueva:
si el número de teléfono ya tiene resúmenes previos, pasárselos al AI
Agent como contexto adicional (ej. "la vez pasada tuviste que cancelar un
turno por tal motivo", alergias mencionadas antes, preferencia de
dentista).

## Por qué no se hizo ahora

Dueño lo priorizó para más adelante (2026-08-05) — no es el foco actual.
Además hay decisiones de diseño propias que no se investigaron todavía:

- Cuánto meter en el prompt del AI Agent (¿el resumen completo? ¿solo
  turnos gestionados, sin aclaraciones?) — impacta el costo en tokens de
  cada conversación nueva, no solo de las que tienen historial.
- Si conviene traer todos los resúmenes de ese teléfono o solo el más
  reciente.
- Dónde encaja el lookup en el flujo (¿en `Buscar cliente por telefono`,
  agregando el resumen a la salida de ese nodo? ¿en `Preparar entrada`?).

## Cuándo retomar

Cuando Dueño quiera avanzar con esto, entra como "Construcción nueva" en
el flujo de trabajo normal del proyecto (ver `AGENTS.md`) — necesita
Context + Constraints antes de definir nodos.
