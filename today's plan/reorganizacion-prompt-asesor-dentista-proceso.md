# Proceso de investigación — 2026-08-17 (reorganización prompt-asesor-dentista)

### 1. Mismo enfoque híbrido que el Cerebro
Fuente: pedido directo de Dueño en el chat, citando explícitamente
`today's plan/reorganizacion-prompt-cerebro.md` y
`today's plan/reorganizacion-prompt-cerebro-proceso.md` como el contexto a
replicar. Se leyeron ambos archivos completos para reconstruir la Decisión
1 de ese plan (enfoque híbrido, con su "por qué": costo/latencia de
duplicar contenido fijo por acción + "lost in the middle" en modelos
chicos + evidencia real del propio changelog del Cerebro) y se aplicó tal
cual, sin volver a discutirla con Dueño — ya estaba validada
("me cierra sí y me parece correcto, tomemos este approach", registrado en
el proceso del plan del Cerebro).

### 2. Consolidar las variantes de "nunca inventes/asumas X"
Fuente: lectura directa de `prompt-asesor-dentista.md` v3 (herramienta
Read), regla por regla, buscando cada aparición de "nunca inventes"/"nunca
asumas"/"nunca elijas vos" en las reglas 1, 2, 4, 5, 6 y 7. Mismo criterio
de consolidación que documenta la Decisión 4 del plan del Cerebro (mismo
principio repetido con redacción distinta en varios lugares).

### 3. No generalizar el matiz de "la herramienta decide, no tu memoria"
Fuente: lectura de la regla 3 original del asesor (bloquear un horario),
que contiene la frase "la info puede haber cambiado desde que la
consultaste; la herramienta es la que decide, no tu memoria de la
conversación" — se verificó que esa frase no aparece en ninguna otra regla
del prompt v3 (reglas 4, 5, 6 no la tienen), así que generalizarla habría
sido agregar contenido nuevo, no reorganizar. Se cruzó además contra el
changelog v23 de `prompt-cerebro.md` (entrada 2026-08-17, "no confundir 'ya
llamé la herramienta antes' con 'tengo el dato ahora'"), que muestra que en
el Cerebro este mismo tipo de generalización se hizo, pero **como fix de un
bug real encontrado en producción**, no como parte de la reorganización
original v19 — reforzó la decisión de no anticiparlo acá sin evidencia
equivalente para el Asesor Dentista.

### 4. Reordenar el changelog del header por fecha
Fuente: lectura del header completo de `prompt-asesor-dentista.md` v3
(las 4 entradas fechadas) comparado contra el header de
`prompt-cerebro.md` v23 (herramienta Read), que sí mantiene orden
cronológico inverso estricto en sus entradas de changelog.

### 5. Actualizar referencias rotas del header de metadata
Fuente: se intentó leer `today's plan/asesor-dentista.md` y
`today's plan/asesor-dentista-proceso.md` (herramienta Read) — ambos
existen pero están vacíos. Se buscó dónde había quedado el contenido real
con `find` sobre `Archivo/asesor dentista/` (Bash), que listó
`planes/2026-08-11.md`, `2026-08-11-proceso.md`, `2026-08-16.md`,
`2026-08-16-2.md` y sus `-proceso.md`. Se confirmó el contenido exacto
leyendo la memoria `project_plan_maestro_asesor_dentista` (6 días de
antigüedad al momento de esta tarea), que documenta explícitamente "Fase 1
— Asesor Dentista básico ... Cerrada y probada en producción el 2026-08-11
... plan archivado en `Archivo/asesor dentista/planes/2026-08-11.md`" — de
ahí salió la referencia nueva del header.
