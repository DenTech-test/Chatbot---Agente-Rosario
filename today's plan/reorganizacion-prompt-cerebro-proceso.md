# Proceso de investigación — 2026-08-16 (reorganización prompt-cerebro)

### 1. Enfoque híbrido: contenido fijo una sola vez + pipelines numerados por acción
Fuente: discusión directa con Dueño en el chat (no un archivo). Se le
explicó que un system prompt de n8n/OpenAI se manda completo en cada
mensaje — no hay carga selectiva, a diferencia de cómo un agente de código
elige qué archivo de `AGENTS.md` leer. Se armó el argumento técnico con tres
piezas: (a) la guía de prompting de OpenAI para la familia GPT-4.1
(instrucciones explícitas/numeradas con delimitación markdown para tareas
agénticas, conocimiento propio, no un archivo del proyecto); (b) el
fenómeno "lost in the middle" (peor recall de contenido disperso en un
contexto largo, pesa más en modelos chicos); (c) evidencia real del propio
changelog de `prompt-cerebro.md` v18 (entrada "Cambios de v8 a v9",
líneas ~79-95): explicitar la obligatoriedad de un paso de orquestación
(chequeo cruzado de disponibilidad) mejoró la adherencia real, confirmado
en la ejecución n8n `3061`. Dueño confirmó el approach explícitamente
("me cierra sí y me parece correcto, tomemos este approach").

### 2. Mover "orden para conseguir los datos" al pipeline de agendar
Fuente: agente `Plan` lanzado con la tarea "Diseñar estructura reorganizada
del prompt-cerebro", que leyó `prompt-cerebro.md` directamente y mapeó todo
el contenido de la v18 sección por sección contra el esqueleto nuevo
acordado con Dueño.

### 3. Eliminar la referencia rota en el bloque de tono
Fuente: mismo agente `Plan`, al comparar la frase "Única excepción: la
lista de agenda para dentistas de la regla 4" contra el contenido real de
la Regla 4 vigente (Reagendar turno, sin ninguna lista) — detectó que era
un resto del split a "Asesor Dentista", documentado en el propio changelog
del archivo (entrada 2026-08-10, "Qué es esto", líneas ~69-77 de la v18).

### 4. Consolidar las variantes de "nunca inventes X" en una regla dura transversal
Fuente: mismo agente `Plan`, al mapear las 4 apariciones de la frase con
redacción distinta en las reglas 2, 3, 4 y 5 del prompt v18.

### 5. Headers markdown y numeración 1-8 preservada
Fuente: (headers) guía de prompting de OpenAI para GPT-4.1, conocimiento
propio. (Numeración) el agente `Plan` notó que el changelog de
`prompt-cerebro.md` referencia constantemente "regla 2 paso 4", "regla 4",
"regla 1 y regla 2" en entradas 2026-08-11 a 2026-08-16 — señaló el riesgo
de romper esa trazabilidad si se renumeraba.

### 6. `gpt-4.1-mini` alcanza para esta reorganización — no se cambia de modelo ahora
Fuente: mismo agente `Plan` (parte de evaluación de modelo de su
respuesta), cruzando tres fuentes del propio proyecto: el changelog v8→v9
de `prompt-cerebro.md` (mejora de adherencia real al explicitar una regla
de orquestación); `Archivo/cerebro del agente/planes/2026-08-16.md`
(el límite conocido de comparación literal hora-por-hora, resuelto en su
momento agregando el campo `hora_deseada_disponible` calculado en código,
no en prompt); y `today's plan/cambio-prompt-agente.md` (el bug de
confirmaciones falsas repetido el 16/08). Sobre este último punto: una
memoria del proyecto (`project_plan_manejo_errores_agente`) afirmaba que
las Reglas 9/10 ya estaban aplicadas en el prompt real — se verificó en
vivo contra n8n (`n8n_get_workflow`, modo `active`) que el `systemMessage`
de producción terminaba en la Regla 8, coincidiendo exactamente con
`prompt-cerebro.md` v18, que tampoco las tenía. Esa memoria y
`project_plan_cambio_prompt_agente` se corrigieron en la misma sesión.
