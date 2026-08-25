# Rol admin general (dueño de la clínica) — DESCARTADO, ver alternativa elegida

**Actualización 2026-08-10: descartado.** Dueño evaluó construir esto (tool
de WhatsApp con `$fromAI` para elegir dentista) contra compartir los 4
calendarios de Google entre todos los dentistas (y con un eventual
administrador de la clínica) — decidió que compartir calendarios resuelve
el mismo problema (ver agenda de cualquier dentista sin preguntarle a la
persona) mejor y sin construcción: es visual (superposición, prender/apagar
calendarios), de solo lectura, y los 4 calendarios ya existen y están
sincronizados desde Supabase. Ver `futuras mejoras/compartir-calendarios-con-dentistas.md`
(scope ampliado ese mismo día para cubrir esto) y la nota en
`today's plan/asesor-dentista.md`, sección "Plan maestro".

De paso quedó aclarado un punto que motivaba parte del diseño de abajo: que
"Consultar agenda propia" solo traiga los turnos de quien escribe **no es
una restricción de privacidad** — es una decisión de comodidad de producto
(mostrar tus propios turnos primero tiene sentido). Dueño no tiene problema
en que un dentista vea la agenda de otro (de hecho eso es justo lo que
habilita compartir los calendarios).

No se borra este archivo por si en algún momento hace falta una acción de
escritura sobre la agenda de otro dentista vía bot (eso sí necesitaría
autorización real, no solo visibilidad) — pero la parte de "verla" queda
resuelta por Calendar, no por acá.

---

**Contenido original (2026-08-09), dejado como referencia histórica del
diseño que se descartó:**

Confirmado con Dueño como **Fase 2** del plan
maestro de `today's plan/asesor-dentista.md` (ver su sección "Plan maestro").
Alcance acordado: **solo lectura** en esta fase (ver la agenda de cualquier
dentista) — escribir sobre la agenda de otro se deja para cuando se resuelva
junto con la Fase 3 (reprogramación masiva). Construcción diferida hasta
después de la Fase 1, pero el diseño de Fase 1 ya deja el input `rol`
disponible en el trigger del `Asesor Dentista` para no tener que rehacer el
workflow cuando le toque el turno a esto.

Este archivo es solo referencia. Surgió el 2026-08-07 mientras se probaba
"Consultar agenda propia": Dueño, como dueño de la clínica, necesita poder
ver la agenda de cualquier dentista (hoy solo puede probar con su propio
`clienteId`, que no tiene turnos reales cargados), mientras que un dentista
real (Dentista A, Dentista B) tiene que seguir viendo únicamente la suya.

## El problema concreto

El diseño actual de `CONTEXT.md` distingue solo dos roles (`cliente` /
`dentista`) en la columna `clientes.rol`. "Consultar agenda propia" fuerza
el `dentista_id` de la query al `clienteId` de quien escribe — a propósito,
para que un dentista nunca pueda pedir ver la agenda de otro. Pero eso deja
a Dueño (dueño) sin forma de ver "todo lo que están haciendo los demás".

## Decisión de scope tomada el 2026-08-07

Dueño eligió **no** resolver esto ahora con una construcción nueva. Para
poder seguir probando "Consultar agenda propia" hoy mismo, usa un atajo
manual por SQL (reasignar el `dentista_id` de turnos de prueba a su propio
`clienteId`, sin tocar el bot ni el prompt) — no requiere ningún cambio de
diseño y no se documenta como feature, es solo una maniobra de testing.
Este archivo registra la función real pendiente para cuando le toque el
turno en la cola de `Acciones esperadas del agente.md` (fila #9).

## Boceto de diseño (sin decisiones cerradas todavía)

- **Tercer valor de `rol`**: `admin`, además de `cliente` y `dentista`, en
  la misma columna `clientes.rol` que ya existe.
- **Cambio en la tool "Consultar agenda propia"**: hoy el `dentista_id` es
  siempre un valor fijo (`$('Preparar entrada').item.json.clienteId`, nunca
  decidido por el modelo — ver `Archivo/Calendario/planes/` o
  `today's plan/latest.md` una vez archivado el plan de esa tool). Para
  soportar el rol admin sin debilitar la protección que ya tiene el
  dentista, la lógica tendría que quedar así:
  - Si `rol = dentista`: `dentista_id` sigue fijo en su propio `clienteId`,
    sin excepción — no se toca este camino.
  - Si `rol = admin`: el parámetro pasa a ser decidido por el modelo
    (`$fromAI`), a partir del nombre del dentista que pida (reutilizando la
    tabla nombre → `dentista_id` que ya está en el `systemMessage`).
  - Esto requiere lógica condicional en algún punto (¿un IF antes de armar
    los parámetros de la tool? ¿dos tools separadas, una fija y otra con
    `$fromAI`, y el `systemMessage` elige cuál llamar según `rol`?) — no
    decidido todavía, evaluar cuál encaja mejor con el patrón de
    `toolWorkflow` que ya usa el resto del proyecto.
- **Alcance a definir**: ¿el rol `admin` solo lee (agenda de cualquiera), o
  también actúa (cancelar/reagendar turnos de cualquier dentista)? Dueño no
  lo definió todavía — probablemente valga la pena acotarlo a solo lectura
  en una primera etapa, dado que escribir sobre turnos ajenos ya empieza a
  superponerse con "Reprogramación masiva"
  (`futuras mejoras/renegociacion-cascada-turnos.md`).

## Cuándo retomar

Después de "Derivar a humano" y "Reprogramación masiva" en la cola actual,
salvo que Dueño decida re-priorizarlo antes (ej. si la necesidad de probar
manualmente se vuelve más frecuente). Cuando le toque el turno: confirmar
con Dueño el alcance (solo lectura vs. lectura+escritura) y el mecanismo
condicional elegido, y recién ahí escribir el plan completo en
`today's plan/latest.md` siguiendo el flujo de trabajo de "Construcción
nueva" de `AGENTS.md`.
