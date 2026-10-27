# Hallazgos de la auditoría final (2026-09-25)

## Contexto

Al documentar los lotes L6 a L9 de `documentacion-flujos.md`, y en la auditoría
final de Opus del 2026-09-25, aparecieron problemas del **sistema real**, no de
la documentación. Son cosas para arreglar en n8n o en el repo. Nada se tocó
todavía.

Es la continuación de `today's plan/hallazgos-documentacion.md`, que cubre lo
que salió de los lotes L1 a L5 (temas 1 a 8). Acá están los temas 9 a 13.

**Cómo retomarlo**: en una conversación nueva, *"leé el handoff y arranquemos
con los hallazgos de la auditoría final"*. Se hace por tema, en el orden de
`## Próximos pasos`. El armado nodo por nodo (modo profesor) se define al
aplicar cada tema, porque hay que releer el workflow en n8n (puede haber
cambiado).

La evidencia completa de cada tema está en la nota del nodo citada
(`nodos/<grupo>/<workflow>/NN-….md`) y en `project status/node-list-sistema.md`
(secciones "Discrepancias" y "A confirmar con Dueño").

## Alcance

**Incluido:** los temas 10 a 13.

**Fuera de este plan:**
- El **tema 9** se hace junto con el tema 1 de `hallazgos-documentacion.md`
  (decisión 1).
- La **zona horaria configurada en cada workflow** (tema 13d) es solo una idea
  para `Archivo/Reagendar turno/planes/2026-09-28.md`. Se decide allá.
- Los **cron de Stock**: reciben el aviso de error cuando se activen (anotado
  en el L10 de `documentacion-flujos.md`).

## Temas, por urgencia

### 9. ✅ (03/10) ~~🔴 Cancelar y Reagendar (dentista) no responden si el turno no existe~~

> **Arreglado el 2026-10-03 junto con el tema 1** de `hallazgos-documentacion.md`
> (`alwaysOutputData` en `Traer turno` de los 4 workflows, incluidos los dos
> del dentista). Plan: `Archivo/Cancelar turno/planes/2026-10-03-turno-inexistente.md`.
> Casos B9 y B10 de `pruebas/casos.md`. Marcado el 06/10.

"Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`) y "Reagendar turno (dentista)"
(`lY33QUWMDnhzyZMX`) tienen el mismo bug que los del paciente: `Traer turno` no
tiene `alwaysOutputData`, así que con 0 filas el sub-workflow no responde y el
Asesor recibe "error del sistema". **Se arregla y se prueba en la misma sesión
que el tema 1 de `hallazgos-documentacion.md`**, que ya lista los 4 flujos.
Notas: `nodos/3-Dentista/Cancelar turno (dentista)/02-*.md` y `03-*.md`, y las
mismas de Reagendar.

### 10. ✅ (12/10) ~~🟠 "Vencer renegociaciones" puede dejar renegociaciones vencidas sin avisar~~

> **Arreglado junto con el tema 39 de `hallazgos-documentacion.md`** en la
> tanda de Renegociación (publicada el 12/10, T5-T5d). Plan:
> `Archivo/Renegociación de turno/planes/2026-10-12.md`.

- **Dónde**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`), cron cada hora.
  Notas en `nodos/5-Renegociación/Vencer renegociaciones/`.
- **Qué pasa**:
  - Si `Marcar renegociación vencida` o `Call 'Cancelar turno'` devuelven 0
    ítems, termina **toda la corrida**, no solo esa rama. Pasa, por ejemplo, si
    el turno ya no está `confirmado`: "Cancelar turno" (paciente) no responde
    (tema 1). Esa renegociación queda `vencida` sin aviso al paciente y no se
    vuelve a intentar, porque ya no está `pendiente`. Las que venían después
    esperan a la hora siguiente.
  - No tiene aviso de error: se resuelve con el tema 12.
- **Cómo se arregla**: **después del tema 1**. Con "Cancelar turno" respondiendo
  siempre, la mitad del problema desaparece. Lo que quede (que un ítem sin
  resultado no corte la corrida y que igual se avise al paciente o al dentista)
  se define al aplicar, releyendo el workflow.

### 11. ✅ (12/10) ~~🟡 La tool `Call 'Reagendar turno'` de Renegociación tiene la descripción del Cerebro~~

> **Arreglado en la tanda de Renegociación** (publicada el 12/10, T4: con el
> "sí" llama a `Reagendar turno` solo con fecha y hora, sin pedir id). Plan:
> `Archivo/Renegociación de turno/planes/2026-10-12.md`.

- **Dónde**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`), nota
  `nodos/5-Renegociación/Renegociación de turno/07-call-reagendar-turno-renegociacion.md`.
- **Qué pasa**: el `description` de la tool le dice al modelo que la use "solo
  después de llamar a Consultar mis turnos" y que saque el `turno_id` de ahí.
  Pero este agente no tiene esa tool, y el `turno_id` viene fijo. El modelo se
  puede trabar y no llegar a confirmar el reagendado.
- **Cómo se arregla**: un `description` propio. Dice que la tool se usa cuando
  el paciente confirma una fecha y una hora nuevas, que el turno ya viene dado y
  qué pasarle en `nueva_fecha` y `nueva_hora_inicio`. Claude redacta el texto y
  Dueño lo pega en n8n.

### 12. 🟡 Los cron no avisan si fallan

- **Qué pasa**: solo "Recepción anterior" y "Cerebro del agente" tienen
  "Notificación de error" (`GauPCQRT2vpzfG9C`) como `errorWorkflow`. Los cron
  que corren solos no lo tienen: si fallan, nadie se entera.
- **Cómo se arregla** (decisión 2): en n8n, *Settings → Error workflow →
  Notificación de error* en los 3 cron vivos:
  - "Limpieza - Resumir y purgar mensajes_historial" (`JdPyPr0gZHzYdD3z`);
  - "Limpieza - Purgar memoria n8n_chat_histories" (`JEBhk4uylKdWfKNZ`);
  - "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).

  En "Recepción anterior" (`v0AU0ExcDt4flZK9`) solo se verifica que siga puesto.

### 13. 🟢 Menores

- **a) Purgar memoria corta la corrida**: "Limpieza - Purgar memoria
  n8n_chat_histories", `Calcular corte seguro`. Si no encuentra un corte seguro
  devuelve `[]` y termina la corrida: las sesiones siguientes no se purgan. Es
  raro, pero si pasa se repite en cada corrida con la misma sesión. Arreglo:
  que el loop siga con la sesión siguiente.
- **b) ✅ (verificado 26/10) Aviso de Telegram al agendar (dentista), 13b; pregunta 8b del flujo paciente también resuelta**: en los dos `Send a text message` publicados, el número de turno sale de `$('Preparar id para sync').item.json.id`, válido tanto para insertar como para reactivar. Verificado con `get_workflow_details` de n8n-nativo: publicado = borrador en `2LPXRyLlHfLdU4lH` (`updatedAt` `2026-10-26T23:27:52.226Z`) y `mzjO31ZGj9opz0d4` (`2026-10-25T23:57:13.094Z`). Confirmación por lectura, sin ejecutar ni modificar n8n. `hallazgos-documentacion.md` queda sin cambios por alcance del encargo.
- **c) Hook de pre-commit** (decisión 3; trabajo en el repo, sin n8n):
  - reforzar `scripts/hooks/check_datos.py` para que detecte un valor partido
    entre dos líneas y la variante sin tilde de un nombre;
  - tapar con marcadores los 4 archivos viejos que tienen nombres reales:
    `today's plan/cambio-prompt-agente.md` (~línea 196),
    `today's plan/faq-info-general-cerebro.md` (~128),
    `today's plan/llenar-datos-consultorio.md` (~218) y
    `pickup/handoff/archivo/handoff-hasta-2026-09-19.md` (~254);
  - averiguar por qué el commit `8da2f4e` (L7) dejó pasar la ciudad real. Hoy
    el chequeo sí la detecta, y el archivo de valores reales ya existía a esa
    hora.
- **d) Zona horaria por workflow**: "Limpieza - Resumir…" tiene su propia zona
  horaria (Buenos Aires). Se anota en `Archivo/Reagendar turno/planes/2026-09-28.md` como alternativa a usar
  `AT TIME ZONE` en cada consulta. No se decide acá.

## Decisiones (con el porqué)

### 1. El tema 9 va con el tema 1

Cancelar y Reagendar del dentista se arreglan en la misma sesión que los del
paciente, con la misma prueba.

**Por qué**: es el mismo arreglo en 4 flujos casi iguales. Hacerlo por separado
obliga a armar y probar dos veces lo mismo, y deja el bug vivo del lado dentista
mientras tanto.

### 2. Aviso de error en los cron y en la entrada, no en los sub-workflows

"Notificación de error" en todo lo que arranca solo: los 3 cron vivos y la
entrada de mensajes (ya lo tiene). Los sub-workflows no llevan. Los cron de
Stock se suman cuando se activen.

**Por qué**: el error de un sub-workflow ya le llega al flujo que lo llamó, así
que ponerlo ahí duplica avisos. Lo que queda sin cubrir hoy son justo los cron,
que corren sin que nadie los mire.

### 3. Reforzar el hook y tapar los archivos viejos

Se mejora el hook y se reemplazan por marcadores los nombres reales de los 4
archivos viejos. Además, se averigua por qué el L7 pasó el hook con la ciudad.

**Por qué**: tapar sin reforzar deja el mismo hueco para la próxima vez. Y si
no se entiende por qué el L7 pasó, un refuerzo puede no alcanzar.

### 4. Los retests de renegociación siguen abiertos

Las pruebas V8 (renegociación sin `conversation_id` → el aviso va por Telegram)
y 2.C (el agente no dice que canceló sin haber cancelado) de
`plan maestro de mejora/retest-renegociacion-pendientes.md` entran en la
verificación de este plan. Los 3 planes de renegociación se archivan recién
cuando pasen.

**Por qué**: no hay registro de que se hayan corrido, y las dos cubren justo los
caminos que la documentación encontró frágiles.

## Próximos pasos

1. **Hook (13c)**: Claude, sin n8n. Se puede hacer en cualquier sesión corta.
2. **Tema 12**: los 3 cambios de settings en n8n (modo profesor corto) y
   verificar Recepción anterior.
3. **Tema 11**: Claude redacta el `description` nuevo y Dueño lo pega en n8n.
4. **Tema 10**: **recién después** de aplicar el tema 1 (+9) de
   `hallazgos-documentacion.md`.
5. **13a**: cuando se toque ese workflow. **13b y pregunta 8b**: resueltos en lo publicado, confirmados por lectura el 26/10 (ver arriba).
6. **13d**: una línea en `Archivo/Reagendar turno/planes/2026-09-28.md`.
7. Después de cada cambio en n8n, actualizar la documentación del workflow en
   `nodos/` y el `updatedAt` en `project status/node-list-sistema.md` (regla de
   AGENTS.md, "Documentación de workflows").

## Verificación

- **Renegociación**: pruebas V8 y 2.C del retest. Si pasan, se archivan
  `retest-renegociacion-pendientes.md`, `4-cancelar-desde-renegociacion.md` y
  `renegociacion-vencida.md`.
- **Tema 10**: una renegociación vencida cuyo turno ya no está `confirmado` no
  corta la corrida. Las que siguen se procesan en la misma corrida y alguien
  recibe el aviso.
- **Tema 11**: reagendar desde Renegociación por WhatsApp. El agente confirma
  sin pedir "Consultar mis turnos" y el turno queda con la fecha nueva.
- **Tema 12**: los 3 cron muestran "Notificación de error" en Settings. Forzar
  un error en uno de Limpieza (por ejemplo, una ejecución manual con una
  consulta rota en una copia) y ver que llegue el aviso por Telegram.
- **Hook**: `check_datos.py` rechaza un texto de prueba con un nombre partido
  entre dos líneas y otro con la variante sin tilde. Probarlo sin commitear
  (ejecutando el chequeo sobre un diff de prueba) o en una rama descartable.
  `git grep` con los valores reales no encuentra nada en los 4 archivos tapados.
