# Proceso de investigación — 2026-08-05 (flujo: Limpieza de historial)

Las decisiones de la sección 2 de `limpieza-historial.md` no se
re-investigaron en esta sesión: ya habían quedado definidas en una
conversación previa con Dueño el mismo día (2026-08-05) y documentadas en
`futuras mejoras/limpieza-mensajes-historial.md`. Esta sesión tomó ese
contenido, lo pasó a `today's plan/` como tarea activa (en archivo aparte,
no en `latest.md`, porque ese archivo sigue ocupado por el plan sin
terminar de Calendario) y sigue desde el paso 5 del flujo de trabajo (modo
profesor) en adelante.

### Enfoque híbrido (retención + resumen) vs. borrado simple vs. agente selector
Fuente: conversación directa con Dueño, sin research externo — es una
decisión de producto/riesgo (qué tan aceptable es perder detalle vs. qué
tan aceptable es fragmentar el log de auditoría), no una mejor práctica
técnica objetiva.

### Ventana de 90 días, resumen único por conversación, orden resumen→borrado, corrida diaria 03:00, loop de a una conversación, modelo `gpt-4.1-mini`, credenciales existentes
Fuente: mismo origen — decisiones tomadas con Dueño, sin research adicional
en esta sesión. El modelo `gpt-4.1-mini` y las credenciales (`Postgres
account` id `4ITzgBXmID6eug6l`, `OpenAI account` id `zZhU9jyhIcYQ8Kpa`) se
confirmaron contra `Archivo/cerebro del agente/nodes/08-openai-chat-model.md`,
ya usado y validado en el proyecto.

### Nodos del workflow (sección 3 del plan)
Fuente: patrón ya usado en el flujo `Cerebro del agente` para armar
transcripts a partir de filas de Postgres (`Preparar entrada`, antes de la
limpieza del 2026-08-05) y para el query replacement como array
(`06-guardar-mensaje-del-usuario.md`). El nodo exacto de IA (`openAi` vs.
`lmChatOpenAi`) y el campo de salida quedan pendientes de confirmar con
`search_nodes`/`get_node` (MCP, solo lectura) al momento de construir —
ver checklist del plan principal.
