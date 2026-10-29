# Precio de los tratamientos — HECHO (histórico)

> **Histórico (18/10):** construido y publicado. Plan archivado en
> `Archivo/cerebro del agente/planes/2026-10-18-precios.md` (tabla
> `precios_tratamientos`, sub-workflow `Consultar precios`, Cerebro v40).
> Lo de abajo queda solo como antecedente.

Este archivo es solo referencia. No forma parte del plan activo (ver
`today's plan/latest.md`).

## Qué quedó pendiente

Detectado el 2026-08-11 al armar `today's plan/llenar-datos-consultorio.md`:
la tabla `tratamientos` en Supabase solo tiene `id`, `nombre` y
`duracion_minutos` — no existe columna de precio. Tampoco hay ninguna regla
en `prompt de agentes/cerebro/prompt-cerebro.md` que instruya al agente a
informar precios cuando un paciente pregunta cuánto sale un tratamiento.

Si se le pide el precio a los dentistas ahora (como parte de
`llenar-datos-consultorio.md`) sin resolver esto, el dato queda juntado pero
sin ningún lugar donde guardarlo ni ninguna regla que lo use — mejor no pedir
ese dato hasta implementar lo de abajo, o pedirlo y dejarlo aparte
documentado (no en el prompt ni en Supabase) hasta que se resuelva.

## Próximo paso cuando se retome

1. Agregar columna `precio` (numeric) a la tabla `tratamientos` en Supabase.
2. Agregar la columna a la tabla de tratamientos en
   `prompt-cerebro.md` (la que hoy solo tiene `Nombre | tratamiento_id |
   Duración`).
3. Agregar una regla nueva (o ampliar la regla 5, "para todo lo demás...")
   para que el agente responda el precio cuando el paciente pregunte, usando
   el dato de la tabla — nunca inventado.
4. Definir si el precio se menciona proactivamente al ofrecer un turno o
   solo cuando el paciente pregunta explícitamente (decisión de tono/negocio
   para Dueño, no técnica).

> **2026-10-13: plan escrito** en `Archivo/cerebro del agente/planes/2026-10-18-precios.md`
> (L, nada construido). Lo de abajo queda como historia.

## Decisión 2026-10-12 — el bot da precios (plan a crear)

Dueño decidió que **el bot da precios siempre**. La lista se pide en el
cuestionario de la clínica (pregunta C2 de
`today's plan/cuestionario-clinica.md`: precio por tratamiento, fijo o "desde",
y si cambia según el dentista). Por el principio de Dueño del 12/10, lo de
arriba (dónde se guarda y la regla del prompt) tiene que estar construido y
probado **antes** de la salida, para que la respuesta de la clínica solo cargue
valores. Si el precio cambia según el dentista, una columna en `tratamientos`
no alcanza: diseñarlo por dentista. El punto 4 (si el bot lo menciona por su
cuenta) sigue siendo decisión de Dueño. El plan se crea en una conversación
aparte.

## Actualización 2026-10-05 — parte del panel central

El precio de los tratamientos es la base del **asistente de cobros** del panel (sugiere cuánto cobrar a partir del arancel oficial, ajustado a la clínica y a la obra social). Ver `panel-central.md`, sección 6.
