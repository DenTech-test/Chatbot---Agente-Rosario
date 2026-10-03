# Fix: manejo de fechas / día de la semana (Cerebro + Asesor Dentista)

## Contexto

Dueño probó a propósito escribirle al Asesor Dentista "agendame un turno para
Paciente Prueba Sanatorio, el jueves 26 a las 6:30 pm, se hace una limpieza" — el 26
de agosto de 2026 cae miércoles, no jueves. El bot no notó la contradicción:
ofreció confirmar "el jueves 26 de agosto a las 18:30" tal cual, repitiendo
el día equivocado sin avisar (ejecuciones n8n `6048`/`6049`/`6051`, no llegó
a agendarse pero por otra razón — el paciente no existe en la base). En vez
de arreglar solo este síntoma puntual, se investigó a fondo (ejecuciones
reales + ambos prompts + las 5 tools de n8n involucradas, verificado en vivo
contra la instancia) para identificar y cerrar de una todos los huecos de la
misma familia, no uno por uno.

Hallazgo central: la fecha de "hoy" siempre llega bien calculada al modelo
(nodo `Preparar entrada`, con el nombre del día incluido, timezone Argentina
explícito) — el problema es todo lo que el modelo tiene que calcular *a
partir* de esa fecha, sin ninguna red de seguridad determinística.

## Alcance

**Incluido:**
- Regla dura nueva en ambos prompts: detectar cuando quien escribe da un día
  de semana + un número de fecha que no coinciden entre sí, y preguntar en
  vez de asumir.
- Tabla completa de "Resolución de fechas ambiguas" agregada al prompt del
  Asesor Dentista (no la tenía).
- `dia_semana` agregado a la salida de "Consultar disponibilidad" y
  "Consultar mis turnos" (las dos tools que todavía obligan al modelo a
  calcular el día de la semana por su cuenta).

**Explícitamente fuera de esta etapa:**
- El nodo `Verificar grounding` de "Cerebro del agente" no corre en la rama
  `rol === "dentista"` — tema ya trackeado en el plan abierto
  `today's plan/cambio-prompt-agente.md` (memoria `project_plan_cambio_prompt_agente`), no se mezcla acá.
- El horario de atención hardcodeado en "Calcular slots libres" solo cubre
  martes/miércoles/jueves — confirmado con Dueño que es a propósito por
  ahora (días en que atienden los dentistas de prueba). No se toca.

## Decisiones (con el porqué)

### 1. Ante contradicción día/fecha, el bot siempre pregunta
Nunca asume el número ni el día en silencio — ofrece las dos lecturas
posibles y espera que el usuario elija, antes de consultar disponibilidad o
agendar/bloquear/mover nada.

**Por qué**: asumir uno de los dos (aunque el número parezca el dato más
"duro") puede fallar si en realidad el usuario se equivocó en el número y no
en el día — no hay forma de saberlo sin preguntar, y el costo de preguntar es
bajo comparado con agendar en la fecha equivocada.

### 2. La regla se agrega a los dos prompts, no solo al del Asesor Dentista
Aunque el bug de hoy fue del lado dentista, `prompt-cerebro.md` (paciente)
tiene el mismo hueco conceptual: su única regla parecida solo audita lo que
el propio agente va a decir, nunca lo que el paciente ya escribió.

**Por qué**: no hay ninguna razón para que un paciente que escribe "el
jueves 26" mal armado esté peor protegido que un dentista haciendo lo mismo
— es el mismo tipo de error, en el mismo tipo de conversación de agendamiento.

### 3. Se replica la tabla de "Resolución de fechas ambiguas" en el Asesor Dentista
Mismo texto que ya tiene `prompt-cerebro.md` desde la v19, agregado a la
sección "Contexto de esta conversación" del prompt del dentista.

**Por qué**: tres de sus pipelines (Bloquear un horario, Reagendar, Agendar
turno nuevo) capturan fechas en texto libre sin ninguna guía de resolución
— esto completa el mismo patrón ya acordado al reorganizar este prompt
(v3→v4), que había quedado sin esta tabla.

### 4. `dia_semana` se agrega a "Consultar disponibilidad" y "Consultar mis turnos"
"Consultar agenda propia" (dentista) ya lo tiene aplicado — no se toca. Las
otras dos tools que devuelven o involucran una fecha siguen sin ese campo,
obligando al modelo a calcularlo mentalmente.

**Por qué**: es la misma causa raíz que ya generó un bug documentado y
confirmado (17/08, `prompt-asesor-dentista.md`) en la tool que sí se
arregló — cerrar el mismo hueco en las otras dos antes de que aparezca el
mismo síntoma ahí también, en vez de esperar a que pase.

### 5. En "Consultar disponibilidad" no se fuerza `timeZone: 'UTC'`
Se reusa el mismo objeto `Date` que ya arma la variable `diaSemana` (índice
numérico) existente, sin agregar una zona horaria explícita al formatear el
nombre del día.

**Por qué**: ahí la fecha llega como string plano `"YYYY-MM-DD"` (no como
ISO con `Z` de Postgres), así que ya se interpreta como hora local del
servidor — que es exactamente la base que usa el cálculo de horario de
atención que hoy ya funciona bien. Forzar `UTC` (el patrón correcto en
"Consultar agenda propia", donde la fecha sí viene con `Z`) desacoplaría el
nombre del día del índice numérico ya usado, e introduciría un desfasaje
silencioso de un día — justo la clase de bug que se está cerrando.

## Nodos, parámetros y servicios definidos

### Nodo: `Calcular slots libres` (`n8n-nodes-base.code`, ya existente — workflow "Consultar disponibilidad", `O0HPAy2gzbT3uveh`)

Agrega el nombre del día de la semana a lo que ya devuelve esta tool, para
que ni el Cerebro ni el Asesor Dentista tengan que calcularlo mentalmente al
ofrecer o confirmar un horario nuevo.

**Ubicación en n8n:** pestaña "Parameters" del nodo, campo "JavaScript Code".

**Cambio exacto:** agregar una línea que calcule `diaSemanaTexto` reusando el
mismo objeto `Date` que ya arma `diaSemana` (la variable numérica que ya
existe, **no tocarla**), e incluir el campo nuevo en los 2 `return` que ya
tiene la función (el de "sin horario ese día" y el final):

```js
// después de la línea existente:
// const diaSemana = new Date(fecha + 'T00:00:00').getDay();
const diaSemanaTexto = new Intl.DateTimeFormat('es-AR', { weekday: 'long' }).format(new Date(fecha + 'T00:00:00'));
```

Y agregar `dia_semana: diaSemanaTexto` en ambos objetos que arma el `return`
(el de horario inexistente ese día y el final con `slots`), sin cambiar nada
más de la lógica existente.

**Credencial/servicio:** ninguna.
**Conecta a:** sin cambios (nodo terminal del sub-workflow).

### Nodo nuevo: `Calcular día de la semana` (`n8n-nodes-base.code` — workflow "Consultar mis turnos", `SuvpnwCy2yUryDpF`)

Hoy este workflow termina en el nodo Postgres `Turnos agendados del
paciente` sin ningún Code node después — el paciente nunca recibe el día de
semana de sus propios turnos ya agendados, el modelo lo calcula mentalmente
(mismo tipo de error que ya se vio del lado dentista).

**Ubicación en n8n:** nodo Code nuevo, insertado entre `Turnos agendados del
paciente` y la salida del sub-workflow.

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Mode | Run Once for Each Item |

**Campo: JavaScript Code**
```js
// Caso lista vacía: el nodo Postgres tiene alwaysOutputData, así que cuando el
// paciente no tiene turnos igual llega 1 item pero sin ningún campo. Sin esta
// guarda, new Date(undefined) tira "RangeError: Invalid time value" — es el
// mismo crash que tuvo "Consultar agenda propia" el 26/08 (ejec. 6872/6873/6878).
if (!$json.fecha) {
  return {
    json: {
      sin_turnos: true,
      mensaje: 'No tenés turnos confirmados a futuro.'
    }
  };
}

const fecha = new Date($json.fecha);
const dia_semana = new Intl.DateTimeFormat('es-AR', { weekday: 'long', timeZone: 'UTC' }).format(fecha);

return {
  json: {
    ...$json,
    dia_semana
  }
};
```
(Mismo patrón exacto ya aplicado en "Consultar agenda propia" —acá sí
corresponde `timeZone: 'UTC'` porque `fecha` viene de Postgres como ISO con
`Z`— más la guarda de lista vacía, obligatoria por el `alwaysOutputData` del
nodo Postgres. Ver el plan del fix del 06/09 para el detalle del crash.)

**Credencial/servicio:** ninguna.
**Conecta a:** reemplaza la conexión directa `Turnos agendados del paciente`
→ salida; ahora es `Turnos agendados del paciente` → `Calcular día de la
semana` → salida.

## Próximos pasos

> **Estado verificado por MCP contra la instancia viva PROD el 2026-09-06
> ~21:55 UTC:** los prompts (pasos 1 y 4) ya están pegados en n8n; **los dos
> cambios de nodo (pasos 2 y 3) NO están aplicados todavía**. El plan sigue
> abierto — no marcar como cerrado.

1. ~~Editar `prompt-cerebro.md` (v24→v25) y `prompt-asesor-dentista.md`
   (v6→v7) con la regla dura nueva, la tabla de fechas ambiguas y los
   pointers en los pipelines.~~ ✅ Hecho.
2. ⬜ **PENDIENTE — confirmado sin aplicar 2026-09-06.** Dueño agrega el campo
   `dia_semana` en el nodo `Calcular slots libres` de "Consultar
   disponibilidad" (`O0HPAy2gzbT3uveh`) — ver arriba. El `jsCode` vivo sigue
   devolviendo solo `{ fecha, hora_deseada, hora_deseada_disponible, slots }`,
   sin `diaSemanaTexto` ni el campo `dia_semana` en los `return`.
3. ✅ **HECHO 2026-10-03** (plan `Archivo/cerebro del agente/planes/2026-10-03-consultar-mis-turnos.md`,
   el pipeline 9 del Cerebro ya usa `dia_semana` y `sin_turnos`). Texto original: Dueño agrega el nodo
   Code nuevo en "Consultar mis turnos" (`SuvpnwCy2yUryDpF`, ver arriba) —
   con la guarda `if (!$json.fecha)` incluida; sin ella reintroduce el crash
   "Invalid time value" del lado paciente (mismo bug que "Consultar agenda
   propia", 26/08). El workflow vivo sigue con solo 2 nodos (trigger →
   `Turnos agendados del paciente`), sin ningún Code node después.
   - **Depende de esto:** el pipeline nuevo `### 9. Consultar mis turnos` del
     Cerebro (v30, fix B del plan maestro de mejora) consume esta salida. Su
     paso 3 **no nombra el día de la semana** justamente hasta que este nodo
     esté aplicado; una vez que devuelva `dia_semana` + el envelope
     `{ sin_turnos, mensaje }`, actualizar ese paso del prompt para usarlo.
4. ~~Dueño pega el System Message actualizado de ambos prompts en los nodos
   AI Agent correspondientes en n8n.~~ ✅ Hecho — verificado en vivo: el
   `AI Agent` del Cerebro (`5ap95dap1xBGUVTw`) y el del Asesor dentista
   (`ATCmt3cnHKezcwZw`) ya tienen la regla de contradicción día-de-semana /
   número y la sección "Resolución de fechas ambiguas" (en el Asesor, además,
   los pointers "→ Regla dura" en los pipelines 3, 5 y 6).
5. ⬜ Probar en Testing (ver Verificación) — recién cuando estén los pasos 2
   y 3.
6. ⬜ Una vez confirmado en producción: actualizar las notas de nodo
   existentes de las tools tocadas y archivar este plan en
   `Archivo/<flujo>/planes/2026-08-22.md` (paso 7 del flujo de trabajo de
   `AGENTS.md`) — dos flujos en paralelo acá (Cerebro y Asesor Dentista),
   confirmar con Dueño si se archiva en ambas carpetas o solo en una con
   referencia cruzada.

## Verificación

1. Repetir el caso exacto de hoy del lado dentista: pedir un turno nuevo con
   día de semana + número que a propósito no coincidan → el bot debe frenar
   y preguntar, no ofrecer confirmar directo.
2. Mismo caso del lado paciente (Cerebro).
3. Caso **sin** contradicción (día y número correctos) → debe seguir fluido,
   sin preguntar de más — chequear que no haya falsos positivos.
4. Paciente pregunta "qué turnos tengo" → el día que menciona el bot debe
   coincidir con la fecha real (ahora grounded en `dia_semana` de la tool).
5. Dentista pide disponibilidad para un día común (ej. "el jueves que viene a
   las 10") → la resolución de la fecha ambigua y el día que dice el bot
   tienen que ser coherentes entre sí.
6. Revisar cada ejecución en n8n (`n8n_executions`) para confirmar que las
   tools modificadas no rompen (fecha inválida, fin de semana) y que
   `dia_semana` sale correcto comparado con un calendario real.
