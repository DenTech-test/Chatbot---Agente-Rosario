# Reorganización estructural del prompt "Asesor Dentista"

## Contexto

Dueño pidió replicar en `prompt de agentes/asesor de dentista/
prompt-asesor-dentista.md` la misma reorganización estructural que ya se
hizo en `prompt de agentes/cerebro/prompt-cerebro.md` (v18→v19, ver
`today's plan/reorganizacion-prompt-cerebro.md` y su `-proceso.md`): el
prompt del Cerebro está funcionando notablemente mejor desde esa
reorganización, y la idea es que el Asesor Dentista se beneficie del mismo
enfoque antes de seguir corrigiéndolo caso por caso. El enfoque en sí (por
qué un índice + contenido fijo único + pipelines numerados, en vez de otras
alternativas) ya está discutido y decidido en el plan del Cerebro — acá no
se repite esa discusión, solo se aplica.

Esta reorganización **no cambia ninguna regla de negocio** del Asesor
Dentista — es un cambio puramente estructural, igual que lo fue la del
Cerebro. Los ajustes puntuales que Dueño encuentre al probarlo manualmente
son la etapa siguiente, fuera de este plan.

## Alcance

**Incluido:**
- Reorganización completa de `prompt-asesor-dentista.md` (único prompt
  tocado): índice, contenido fijo declarado una sola vez (identidad, tabla
  de tratamientos, contexto de conversación, tono), y las 9 reglas
  reescritas como pipelines numerados con herramienta explícita por paso.
- Prompt pasó de v3 a v4.

**Explícitamente fuera de esta etapa:**
- Cualquier corrección de contenido/comportamiento — Dueño todavía no probó
  el prompt reorganizado en producción. Eso se resuelve después, caso por
  caso, igual que se está haciendo con el Cerebro.
- Los otros prompts del proyecto (`cerebro`, ya reorganizado; `renegociación
  de turno`, sin tocar) — mismo patrón aplicable, pendiente para cuando
  Dueño lo pida.
- Actualización de las secciones "Fase 2"/"Fase 3" del plan maestro
  (`futuras mejoras/rol-admin-general.md`,
  `futuras mejoras/renegociacion-cascada-turnos.md`) — no forman parte del
  prompt actual, quedan igual que estaban.

## Decisiones (con el porqué)

### 1. Mismo enfoque híbrido que el Cerebro: contenido fijo una sola vez + pipelines numerados por acción
Se aplicó exactamente la misma estructura acordada para `prompt-cerebro.md`:
un índice corto arriba, el contenido que no cambia según la acción
(identidad, tabla de tratamientos, contexto de la conversación, tono)
declarado una sola vez, y cada regla vieja reescrita como pipeline numerado
con la herramienta marcada en cada paso.

**Por qué**: es el mismo prompt de n8n/OpenAI que se manda completo en cada
mensaje, con el mismo modelo (`gpt-4.1-mini`) y el mismo riesgo de "lost in
the middle" en prosa larga y dispersa — no hay ninguna razón para tratarlo
distinto al Cerebro. Reutilizar el enfoque ya validado evita volver a
discutir un trade-off que Dueño ya resolvió una vez.

### 2. Consolidar las variantes de "nunca inventes/asumas X" en una regla dura transversal
Las frases "nunca inventes cuántos turnos tiene ni con quién" (regla 1),
"nunca inventes bloqueos ni fechas" (regla 2), "nunca inventes ni asumas un
turno_id" + "nunca elijas vos uno... sin confirmación explícita" (reglas 4
y 5), "nunca elijas vos" sobre el paciente (regla 6) y "nunca inventes un
turno, un horario, una disponibilidad ni un dato..." (regla 7) se
unificaron en una única "Regla dura" al principio, referenciada por pointer
corto desde cada pipeline.

**Por qué**: mismo principio dicho con distinta redacción en 6 lugares
distintos — consolidarlo reduce tokens duplicados en cada mensaje de
WhatsApp y deja un solo lugar para ajustar la redacción en el futuro, sin
perder dónde aplica cada pipeline.

### 3. No generalizar el matiz de "la herramienta decide, no tu memoria" fuera del pipeline de bloquear
La regla 3 original (bloquear un horario) tenía una instrucción puntual:
aunque en la misma conversación ya parezca que un rango está bloqueado
(por haberlo consultado antes), siempre hay que volver a llamar a
"Bloquear horario" en el momento de la confirmación, porque la info pudo
cambiar. Se dejó esa instrucción **local al pipeline 3**, en vez de subirla
a la regla dura transversal para que aplique también a cancelar/reagendar/
agendar.

**Por qué**: en el prompt original ese matiz solo estaba escrito para
bloquear un horario, no para los demás pipelines. Subirlo a la regla dura
habría extendido una regla de negocio a casos donde Dueño nunca la pidió —
eso excede "reorganizar sin cambiar contenido". Si en la práctica aparece
el mismo problema en otro pipeline (igual que pasó en el Cerebro, ver
changelog v23 de `prompt-cerebro.md`), es una corrección a proponer después
de que Dueño la detecte probando, no algo a anticipar acá.

### 4. Reordenar el changelog del header por fecha, sin tocar el contenido de cada entrada
Las entradas de changelog del header (2026-08-11 "reconciliado", 2026-08-11
regla 8, 2026-08-14 regla 6, 2026-08-11 bloqueos) no estaban en orden
cronológico estricto en el archivo original. Se reordenaron con la más
reciente arriba (2026-08-14 primero), sin reescribir ni recortar ninguna.

**Por qué**: mismo criterio que ya usa `prompt-cerebro.md` (changelog
siempre en orden cronológico inverso) — pura prolijidad, no afecta ninguna
decisión de negocio.

### 5. Actualizar referencias rotas del header de metadata
El header mencionaba `today's plan/asesor-dentista.md`,
`today's plan/bloqueos-dentista.md` y `today's plan/latest.md` como fuente
del plan maestro y de reglas puntuales — los tres están vacíos hoy (ya se
archivaron). Se reemplazaron por `Archivo/asesor dentista/planes/
2026-08-11.md` y la memoria `project_plan_maestro_asesor_dentista`, que sí
tienen el contenido real vigente.

**Por qué**: es metadata para uso interno de Dueño/Claude (no se manda a
n8n), pero dejar un puntero roto ahí es el mismo tipo de problema que la
Decisión 3 del plan del Cerebro (referencia rota en el prompt en sí) —
mejor corregirlo ahora que arrastrarlo.

## Próximos pasos

1. Pegar el `systemMessage` de `prompt-asesor-dentista.md` (todo el texto
   después del primer `---`) en el campo System Message del nodo `AI
   Agent` del workflow "Asesor dentista" en n8n — el archivo es solo la
   fuente de verdad textual, nunca se edita el flujo directamente.
2. Dueño prueba manualmente los 9 pipelines (o al menos los más usados:
   consultar agenda, bloquear, cancelar, reagendar, agendar) y reporta caso
   por caso lo que encuentre, igual que se está haciendo con el Cerebro.
3. Cuando se quiera reorganizar `renegociación de turno` (el único prompt
   que queda sin tocar), replicar el mismo enfoque — no repetir la
   discusión de por qué, ya está resuelta en el plan del Cerebro.

## Verificación

- Checklist manual: los 9 pipelines nuevos cubren 1:1 el contenido de las 9
  reglas viejas de la v3, sin resúmenes ni pérdida de matices (mapeo
  completo hecho como parte de este plan, ver el propio archivo del
  prompt).
- Prueba manual de Dueño en el chat real del dentista (no hay entorno de
  Testing separado documentado para este flujo, a diferencia del Cerebro —
  confirmar con Dueño si corresponde probar primero en Testing).
