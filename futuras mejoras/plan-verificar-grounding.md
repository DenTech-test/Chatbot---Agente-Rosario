# Plan — arreglar y completar la cadena "Verificar grounding"

Este archivo es un plan (mismo formato que `today's plan/`), pero vive en
`futuras mejoras/` porque el trabajo queda explícitamente pospuesto: Dueño
tiene que entregar una demo hoy (2026-08-17) y decidió no invertir tiempo en
depurar esta cadena antes de esa entrega. Retomarlo cuando haya más tiempo,
después de la demo.

## Estado al 2026-10-06 — pendiente de revisión

Dueño decidió (tema 3 de `today's plan/hallazgos-documentacion.md`): la
cadena **sigue desconectada hasta después del pase a producción** (~15/10).
Después, con más tiempo, se analiza **si el cambio hace falta**: desde el
17/08 cambió el modelo del Cerebro (`gpt-5.6-terra`) y el prompt (v18 → v34),
pero el bot todavía afirmó una acción que no hizo el 04/10 (tema 35). Mientras
tanto, el tema 35 se ataca con una regla de prompt. No se borra nada.

Al retomar, antes de los "Próximos pasos" de abajo: decidir si reconectar o
alcanza con el prompt, mirando cuántas veces apareció el problema en uso real
desde el 15/10.

## Contexto

La cadena de verificación de grounding con reintento (`Verificar grounding`
→ `If: ¿grounded?` → si no está grounded, reintenta con `AI Agent(reintento)`
→ si vuelve a fallar, cae a `Armar mensaje de fallback` + `Avisar dentista
(verificación)`) ya está construida y cableada en "Cerebro del agente"
(`5ap95dap1xBGUVTw`) — 7 nodos, diseñada en la sesión de hoy más temprano
para cubrir el patrón de bugs donde el agente afirma una acción
(agendó/canceló/reagendó/disponibilidad) sin haber llamado antes a la
herramienta correspondiente.

Al probarla hoy, Dueño encontró que **la cadena está devolviendo al paciente
mensajes que son razonamiento interno del agente**, no la respuesta pensada
para el cliente — un bug de por sí, sin importar si el chequeo de grounding
en sí funciona bien o no. No se identificó todavía en qué nodo exacto se
filtra ese texto (candidatos: `AI Agent(reintento)` devolviendo algo distinto
a lo esperado, o `Armar mensaje de fallback` armando mal el mensaje) ni se
guardó el ID de una ejecución puntual donde se vio — queda como lo primero a
hacer al retomar.

Dado que lo que había antes (sin esta cadena) funcionaba de forma mínima, y
depurar esto ahora consumiría tiempo que no hay antes de la entrega, Dueño
desconectó la cadena manualmente en n8n: hoy `AI Agent` conecta su salida
directo a `Filtrar cierre` (como estaba antes de agregar la cadena), en vez
de a `Verificar grounding`. Confirmado contra el workflow real
(`n8n_get_workflow`, modo `structure`): los 7 nodos siguen en el canvas,
completos, pero el subgrafo entero queda huérfano — nada alimenta a
`Verificar grounding`, así que nunca se ejecuta.

Además, durante el debugging de hoy (ver `prompt-cerebro.md`, changelog
2026-08-17, y `pickup/handoff/latest.md`) salió a la luz un gap de diseño en
el propio código de `Verificar grounding`: solo chequea 4 patrones
(disponibilidad, confirmación de agendado/cancelado/reagendado) — ninguno
cubre el caso de reagendar/cancelar un turno sin haber llamado antes a
`Consultar mis turnos` en ese mismo turno (el bug de la ejecución `4885`,
donde el agente movió el turno equivocado entre dos turnos ambiguos). Ese
gap queda para sumar acá también, no es un problema aparte.

## Alcance

**Incluido, cuando se retome:**
- Diagnosticar y arreglar por qué el paciente recibe razonamiento interno en
  vez del mensaje pensado (candidatos: `AI Agent(reintento)`, `Armar mensaje
  de fallback`).
- Reconectar `AI Agent` → `Verificar grounding` (hoy va directo a `Filtrar
  cierre`).
- Agregar un quinto chequeo a `Verificar grounding`: reagendar/cancelar sin
  haber llamado a `Call 'Consultar mis turnos'` en ese turno.
- Correr las 8 pruebas ya definidas y nunca ejecutadas en `today's plan/
  cambio-prompt-agente.md` (sección "Pendiente"), más un noveno caso nuevo
  para el quinto chequeo.

**Explícitamente fuera de esta etapa:**
- No se toca nada de esto antes de la demo de hoy — es justamente lo que se
  está evitando con este plan diferido.
- No se rediseña la arquitectura de la cadena (reintento con `AI Agent`
  separado sin memoria) — ese diseño ya fue decidido con Dueño y sigue
  vigente, el problema es de implementación/cobertura, no de enfoque.

## Decisiones (con el porqué)

### 1. Bypassear la cadena para la demo de hoy, no depurarla a las apuradas

Se desconectó `Verificar grounding` del flujo principal (`AI Agent` vuelve a
conectar directo a `Filtrar cierre`) en vez de dejarla activa mientras se
prueban los demás casos de hoy.

**Por qué**: un mensaje de razonamiento interno filtrado al paciente es un
síntoma peor y más visible en una demo que los síntomas de grounding que la
cadena buscaba tapar (una respuesta incorrecta pero coherente). Con poco
tiempo antes de la entrega, conviene una demo estable con menos cobertura de
errores que una con un bug nuevo, más raro de explicar si aparece frente a
alguien.

### 2. No se borra ni se simplifica lo ya construido

Los 7 nodos quedan en el canvas, completos, solo desconectados — no se
revierte el diseño ni se borra código.

**Por qué**: ya está construido y (parcialmente) probado; retomarlo
reconectando y corrigiendo el bug puntual es más rápido que reconstruir de
cero, y no hay ganancia en borrar trabajo que ya está hecho.

### 3. Sumar el quinto chequeo (Consultar mis turnos) al mismo plan, no aparte

El gap de `Verificar grounding` para reagendar/cancelar sin `Consultar mis
turnos` se suma a este plan en vez de abrir un plan nuevo separado.

**Por qué**: es el mismo mecanismo de código, mismo nodo, mismo momento de
retomarlo — separarlo solo fragmentaría el trabajo sin necesidad.

## Próximos pasos

1. Buscar (o generar de nuevo, forzando el caso) una ejecución real donde la
   cadena de reintento haya devuelto razonamiento interno al paciente, y
   diagnosticar con `n8n_executions` (modo `full` o `error`) en qué nodo
   exacto se arma mal el mensaje.
2. Corregir ese nodo (`AI Agent(reintento)` o `Armar mensaje de fallback`,
   según lo que diga el diagnóstico).
3. Agregar el quinto chequeo al código de `Verificar grounding`: si la
   respuesta confirma o pregunta por un reagendamiento/cancelación con datos
   concretos de un turno, sin que se haya llamado a `Call 'Consultar mis
   turnos'` en ese turno, marcar `grounded: false` con el mismo mecanismo de
   `fueLlamada(...)` que ya usan los otros 4 chequeos.
4. Reconectar `AI Agent` → `Verificar grounding` (revertir el bypass de hoy).
5. Correr las 8 pruebas de `today's plan/cambio-prompt-agente.md` (sección
   "Pendiente") más el caso nuevo del punto de Verificación de abajo.
6. Recién con todo probado: actualizar `nodos/nodos-Cerebro del agente/`,
   `index/index-Cerebro del agente.md`, y archivar `today's plan/
   cambio-prompt-agente.md` (que sigue abierto desde antes de hoy).

## Verificación

- **Fuga de razonamiento interno resuelta**: forzar un caso que dispare el
  reintento (mismo patrón que motivó la cadena) y confirmar que el mensaje
  que llega al paciente por WhatsApp es una respuesta normal, nunca texto de
  razonamiento/instrucciones internas.
- **Quinto chequeo funciona**: reagendar un turno cuando el paciente tiene 2
  turnos con el mismo tratamiento el mismo día a distinta hora (mismo
  escenario real que la ejecución `4885`, datos ya cargados en Supabase:
  `turnos.id 66` y `70`), sin que el agente vuelva a llamar a `Consultar mis
  turnos` en ese turno — confirmar que `Verificar grounding` lo marca
  `grounded: false` y dispara el reintento en vez de dejarlo pasar.
- Los 8 casos de prueba ya definidos en `today's plan/cambio-prompt-agente.md`
  (regresión del camino feliz, fallo también en el reintento, `NO_RESPONDER`
  no se rompe, `n8n_chat_histories` no se duplica, etc.) — ninguno se corrió
  todavía, correrlos todos antes de dar esto por cerrado.

## Cuándo retomar

Después de la demo de hoy (2026-08-17), sin fecha fija — a criterio de
Dueño. No es bloqueante para nada más del proyecto: con la cadena
desconectada, el flujo vuelve al comportamiento que ya estaba en producción
antes de hoy (sin esta red de seguridad extra, pero funcional).
