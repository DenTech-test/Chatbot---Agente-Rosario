# Duración custom de turnos + gancho de cascada (Asesor Dentista)

## Contexto

Dueño le pidió al "Asesor Dentista" un turno de extracción de muelas de
juicio de 1 hora y media (la duración estándar de ese tratamiento es 2
horas). El turno quedó agendado igual a 2 horas. Al pedir que se ajustara a
1.5h, el bot confirmó el cambio pero no se reflejó ni en Google Calendar ni
en Supabase.

En paralelo, en la última reunión con los dentistas surgió un pedido
relacionado: poder extender la hora de finalización de una consulta (ej. una
extracción se complica y demora más), y que el sistema reacomode de forma
automática — sin gestión manual — a los pacientes siguientes de la agenda
que quedan afectados, sin tocar turnos que no hace falta tocar.

Esto se traduce en dos funciones nuevas:
- **Función A**: fijar una duración/hora de fin de turno distinta a la
  estándar del tratamiento (al agendar un turno nuevo, y al ajustar uno ya
  confirmado).
- **Función B**: cuando una extensión de duración pisa turnos siguientes del
  mismo dentista/día, gestionar en cascada — de forma lógica, no moviendo
  toda la agenda — el reacomodo de los turnos realmente afectados.

## Alcance

**Incluido en esta etapa:**
- Función A completa: duración custom al agendar un turno nuevo y al ajustar
  uno ya confirmado.
- Fix del bug de grounding real encontrado (el agente confirmaba un ajuste
  que en realidad había fallado), versión mínima.
- El "gancho" de detección de la Función B (detectar que una extensión pisa
  al turno siguiente) — sin el mecanismo que decide qué hacer con ese turno
  en riesgo.

**Explícitamente fuera de esta etapa:**
- El mecanismo completo de resolución de la cascada de la Función B (a quién
  se le avisa, si se negocia o se aplica un corrimiento directo, si se tiene
  en cuenta la prioridad del tratamiento) — pendiente de que Dueño hable con
  los dentistas reales sobre cómo manejan hoy un atraso, para replicar ese
  comportamiento en vez de suponerlo.
- Adelanto automático de turnos ante una **reducción** de duración —
  descartado con Dueño y su socio: si un turno se acorta, la agenda sigue
  normal, el hueco libre queda disponible sin mover a nadie.
- El flujo de pacientes ("Agendar turno"/"Reagendar turno" patient-facing) —
  el pedido de duración custom siempre lo inicia el dentista.

## Decisiones (con el porqué)

### 1. Fix del bug de grounding: versión mínima

Corregir el error puntual que hace que el tool call falle, y agregar una
regla dura al prompt de "Asesor dentista": nunca confirmar una acción sin
que la tool haya devuelto éxito explícito en ese mismo turno de la
conversación.

**Por qué**: cubre el caso real encontrado sin heredar el riesgo del
mecanismo de verificación completo ("Verificar grounding" con reintento),
que en "Cerebro del agente" quedó con un bug propio (filtra razonamiento
interno del modelo) y está desconectado en producción — replicarlo acá daría
poco beneficio adicional frente al esfuerzo y el riesgo de arrastrar el mismo
bug.

### 2. Disparo de la Función B: automático

Apenas el dentista confirma el cambio de duración, el sistema detecta los
turnos afectados y arranca la gestión, sin pedirle confirmación previa sobre
a quién va a afectar.

**Por qué**: el objetivo explícito de los dentistas es no tener que
gestionar el atraso a mano — pedirle confirmación previa reintroduce esa
carga manual que la función busca eliminar.

### 3. La reducción de duración nunca dispara la Función B

Si un turno se acorta, la agenda sigue normal — no se adelanta a nadie, el
hueco libre queda simplemente disponible.

**Por qué**: mover a los turnos siguientes por una reducción le genera una
molestia innecesaria a pacientes que no pidieron nada — no hay ningún
conflicto real que resolver (a diferencia de una extensión, donde el
dentista no puede estar en dos lugares al mismo tiempo). Confirmado con
Dueño y su socio.

### 4. Mecanismo de resolución de la cascada: pendiente, no se construye todavía

Se identificaron 4 ejes de decisión independientes para cómo resolver la
cascada (profundidad de la cascada, qué se le ofrece primero al paciente
afectado, cómo se aplica el cambio, si se prioriza por tipo de tratamiento).
Ninguno se cierra en esta etapa.

**Por qué**: Dueño prefiere preguntarles directamente a los dentistas cómo
manejan hoy un atraso en su agenda y replicar ese comportamiento, en vez de
que el sistema suponga uno sin dato real. Las 4 opciones válidas que
surgieron durante el diseño quedan documentadas en la sección de nodos/ideas
más abajo para retomarlas con esa información.

### 5. Validación de solapamiento distinta según la operación

Al agendar un turno **nuevo** con duración custom, un solapamiento con otro
turno confirmado se **bloquea** (se le avisa al dentista, no se crea el
turno). Al **ajustar la duración de un turno ya confirmado**, un
solapamiento con el turno siguiente **no se bloquea** — se permite, y es
justamente lo que dispara la Función B.

**Por qué**: no hay ninguna urgencia que justifique crear un conflicto
nuevo de cero al agendar. En cambio, extender un turno que ya está en curso
(o ya confirmado) es exactamente el escenario real que la Función B tiene
que poder gestionar — bloquearlo ahí anularía el propósito de la función.

## Nodos, parámetros, credenciales y servicios definidos

### Nodo: `Agendar turno` — trigger (`n8n-nodes-base.executeWorkflowTrigger`)
**Workflow:** "Agendar turno" (`mzjO31ZGj9opz0d4`)

Agregar un input nuevo a los 5 ya existentes (`cliente_id`, `dentista_id`,
`tratamiento_id`, `fecha`, `hora_inicio`).

**Ubicación en n8n:** pestaña "Parameters" → "Workflow Inputs".

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Nombre del input nuevo | `duracion_minutos` |
| Tipo | `number` |

**Credencial/servicio:** ninguna.
**Conecta a:** `Revalidar slot libre` (sin cambios en esta conexión).

---

### Nodo: `Calcular hora_fin` (`n8n-nodes-base.code`, v2)
**Workflow:** "Agendar turno" (`mzjO31ZGj9opz0d4`)

Hoy calcula `hora_fin` siempre a partir de la duración estándar del
tratamiento (`Duración del tratamiento`). Hay que hacer que prefiera la
duración custom cuando el dentista la pidió explícitamente.

**Ubicación en n8n:** pestaña "Parameters" → "JS Code".

**Parámetros extensos:**

**Campo: JS Code**
```js
function aMinutos(horaStr) {
  const [h, m] = horaStr.split(':').map(Number);
  return h * 60 + m;
}
function aHoraStr(minutos) {
  const h = Math.floor(minutos / 60).toString().padStart(2, '0');
  const m = (minutos % 60).toString().padStart(2, '0');
  return `${h}:${m}`;
}

const horaInicio = $('Agendar turno').item.json.hora_inicio;
const duracionCustom = $('Agendar turno').item.json.duracion_minutos;
const duracion = (duracionCustom !== undefined && duracionCustom !== null && duracionCustom !== '')
  ? Number(duracionCustom)
  : $json.duracion_minutos;

const finMin = aMinutos(horaInicio) + duracion;

return [{ json: { hora_inicio: horaInicio, hora_fin: aHoraStr(finMin) } }];
```

**Credencial/servicio:** ninguna.
**Conecta a:** `Revalidar solapamiento (duración custom)` (nodo nuevo, ver
abajo) — antes conectaba directo a `Insertar turno`.

---

### Nodo nuevo: `Revalidar solapamiento (duración custom)` (`n8n-nodes-base.postgres`, v2.6)
**Workflow:** "Agendar turno" (`mzjO31ZGj9opz0d4`)

Chequeo de solapamiento real (no solo `hora_inicio` exacta, que es lo único
que ya cubre `Revalidar slot libre`) antes de insertar el turno — necesario
porque una duración custom puede hacer que un turno nuevo invada el rango de
otro turno confirmado ya existente, aunque no arranque a la misma hora.

**Ubicación en n8n:** nodo Postgres nuevo, insertado entre `Calcular
hora_fin` e `Insertar turno`.

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Operation | Execute Query |

**Parámetros extensos:**

**Campo: Query**
```sql
SELECT EXISTS (
  SELECT 1 FROM turnos
  WHERE dentista_id = $1
    AND fecha = $2
    AND estado = 'confirmado'
    AND hora_inicio < $4
    AND hora_fin > $3
) AS solapa
```

**Campo: Query Replacement**
```
={{ [$('Agendar turno').item.json.dentista_id, $('Agendar turno').item.json.fecha, $json.hora_inicio, $json.hora_fin] }}
```

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).
**Conecta a:** `If: ¿Se solapa?` (nodo nuevo, ver abajo).

---

### Nodo nuevo: `If: ¿Se solapa?` (`n8n-nodes-base.if`)
**Workflow:** "Agendar turno" (`mzjO31ZGj9opz0d4`)

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Condición | `{{ $json.solapa }}` es `true` |

**Conecta a:**
- `true` → `Responder horario no disponible (solape)` (nodo `Set` nuevo,
  mismo patrón que `Responder no dispobible` ya existente — sin conexión de
  salida).
- `false` → `Insertar turno` (conexión ya existente, sin cambios).

---

### Nodo: `Reagendar turno` — trigger (`n8n-nodes-base.executeWorkflowTrigger`)
**Workflow:** "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`)

Agregar un input nuevo a los 4 ya existentes (`dentista_id`, `turno_id`,
`nueva_fecha`, `nueva_hora_inicio`).

**Ubicación en n8n:** pestaña "Parameters" → "Workflow Inputs".

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Nombre del input nuevo | `duracion_minutos` |
| Tipo | `number` |

**Credencial/servicio:** ninguna.
**Conecta a:** `Traer turno` (sin cambios en esta conexión).

---

### Nodo: `Calcular nueva_hora_fin` (`n8n-nodes-base.code`, v2)
**Workflow:** "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`)

Mismo cambio que en "Agendar turno": preferir la duración custom del trigger
por sobre la duración estándar del tratamiento cuando está presente.

**Ubicación en n8n:** pestaña "Parameters" → "JS Code".

**Parámetros extensos:**

**Campo: JS Code**
```js
function aMinutos(horaStr) {
  const [h, m] = horaStr.split(':').map(Number);
  return h * 60 + m;
}
function aHoraStr(minutos) {
  const h = Math.floor(minutos / 60).toString().padStart(2, '0');
  const m = (minutos % 60).toString().padStart(2, '0');
  return `${h}:${m}`;
}

const horaInicio = $('Reagendar turno').item.json.nueva_hora_inicio;
const duracionCustom = $('Reagendar turno').item.json.duracion_minutos;
const duracion = (duracionCustom !== undefined && duracionCustom !== null && duracionCustom !== '')
  ? Number(duracionCustom)
  : $json.duracion_minutos;

const finMin = aMinutos(horaInicio) + duracion;

return [{ json: { nueva_hora_inicio: horaInicio, nueva_hora_fin: aHoraStr(finMin) } }];
```

**Credencial/servicio:** ninguna.
**Conecta a:** `Actualizar turno` (sin cambios).

**Nota:** `Revalidar slot libre` de este workflow **no se toca** — sigue
comparando solo `hora_inicio` exacta, lo cual nunca bloquea un ajuste de
"misma hora_inicio, duración distinta" (decisión 5 de arriba).

---

### Nodo nuevo: `If: ¿Hubo duración custom?` (`n8n-nodes-base.if`)
**Workflow:** "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`)

Filtro para que el gancho de la Función B solo se dispare cuando el cambio
fue realmente una duración custom, no un reagendado común de fecha/hora.

**Ubicación en n8n:** insertado colgando de la rama `true` de `¿Sync
exitosa?` (junto a `Responder éxito`, en paralelo).

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Condición | `{{ $('Reagendar turno').item.json.duracion_minutos }}` no está vacío |

**Conecta a:**
- `true` → `Call 'Detectar próximo turno en riesgo'` (nodo nuevo, ver abajo).
- `false` → nada (fin de esa rama).

---

### Nodo nuevo: `Call 'Detectar próximo turno en riesgo'` (`n8n-nodes-base.executeWorkflow`)
**Workflow:** "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`)

Llama al sub-workflow nuevo que detecta si la extensión de este turno pisa
al turno siguiente. Es un `executeWorkflow` normal (no una tool de IA) — la
decisión de llamarlo ya la tomó código determinístico (`If: ¿Hubo duración
custom?`), no el modelo.

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Workflow | "Detectar próximo turno en riesgo" (nuevo, ver abajo) |
| `dentista_id` | `={{ $('Traer turno').item.json.dentista_id }}` |
| `fecha` | `={{ $('Reagendar turno').item.json.nueva_fecha }}` |
| `turno_id` | `={{ $('Reagendar turno').item.json.turno_id }}` |
| `nueva_hora_fin` | `={{ $('Calcular nueva_hora_fin').item.json.nueva_hora_fin }}` |

**Credencial/servicio:** ninguna (execute workflow interno).
**Conecta a:** nada todavía — el resultado no dispara ninguna acción real
hasta que se construya el mecanismo de resolución (decisión 4).

---

### Workflow nuevo: "Detectar próximo turno en riesgo"

Solo detección — el "gancho" de la Función B. No decide qué hacer con el
turno en riesgo, solo lo identifica.

**Nodo: `When Executed by Another Workflow`** (`n8n-nodes-base.executeWorkflowTrigger`)

| Input | Tipo |
|---|---|
| `dentista_id` | number |
| `fecha` | string |
| `turno_id` | number |
| `nueva_hora_fin` | string |

**Nodo: `Próximo turno` (`n8n-nodes-base.postgres`, v2.6)**

**Campo: Query**
```sql
SELECT t.id AS turno_id, t.cliente_id, t.tratamiento_id,
       t.hora_inicio, t.hora_fin,
       c.numero AS telefono, c.nombre AS nombre_paciente
FROM turnos t
JOIN clientes c ON c.id = t.cliente_id
WHERE t.dentista_id = $1
  AND t.fecha = $2
  AND t.estado = 'confirmado'
  AND t.id <> $3
  AND t.hora_inicio >= $4
ORDER BY t.hora_inicio ASC
LIMIT 1
```
(`$4` = `hora_fin` **anterior** del turno extendido, antes del cambio —
identifica al turno que le sigue cronológicamente en la agenda de ese
dentista/día.)

**Campo: Query Replacement**
```
={{ [$json.dentista_id, $json.fecha, $json.turno_id, $('When Executed by Another Workflow').item.json.hora_fin_anterior] }}
```
*(nota: hay que pasarle también `hora_fin_anterior` al trigger de este
workflow — sumarlo como input junto a los 4 de arriba, valor = `hora_fin`
que tenía el turno ANTES del ajuste, disponible en "Reagendar turno
(dentista)" como `$('Traer turno').item.json.hora_fin`).*

**Credencial/servicio:** `Postgres account` (`BxgCJtUlvqAcshZQ`).

**Comportamiento esperado:** 0 filas → no hay nada que gestionar. 1 fila →
comparar `turno_id.hora_inicio < nueva_hora_fin` (recibido del trigger): si
es `true`, hay un conflicto real; si es `false`, la extensión no llegó a
pisar a nadie. Esta comparación final y lo que se hace con el resultado
queda para cuando se resuelva la decisión 4.

## Opciones válidas para la decisión 4 (a resolver con los dentistas reales)

Documentadas para no perderlas — Dueño las va a contrastar con cómo trabajan
los dentistas hoy antes de elegir una combinación:

- **Profundidad de la cascada**: seguir la cadena hasta el primer hueco
  natural (multi-eslabón) vs. tocar solo el turno inmediatamente siguiente
  (un eslabón, solo seguro si el paciente siempre se reagenda a otra fecha).
- **Qué se le ofrece primero al paciente afectado**: correrse ese mismo día
  primero, y recién si no sirve buscar otra fecha vs. ir directo a "busquemos
  otra fecha" sin ofrecer el corrimiento en el día.
- **Cómo se aplica el cambio**: corrimiento ya aplicado + aviso (con puerta
  abierta a renegociar) vs. negociación conversacional secuencial (un
  eslabón resuelto antes de tocar el siguiente, reutilizando "Renegociación
  de turno") vs. esperar confirmación de todos los afectados antes de mover
  a cualquiera.
- **Priorización por tipo de tratamiento**: orden estrictamente cronológico
  (FIFO) vs. proteger activamente a tratamientos "menos postergables" (ej.
  extracciones), reordenando para que un tratamiento más flexible absorba el
  corrimiento — requiere definir un dato nuevo (postergabilidad por tipo de
  tratamiento o por turno puntual) que hoy no existe.

## Próximos pasos

1. Dueño agrega los inputs `duracion_minutos` en los 2 triggers ("Agendar
   turno", "Reagendar turno (dentista)").
2. Dueño modifica `Calcular hora_fin` y `Calcular nueva_hora_fin` con el
   código de arriba.
3. Dueño arma el chequeo de solapamiento nuevo en "Agendar turno"
   (`Revalidar solapamiento (duración custom)` + `If: ¿Se solapa?` +
   `Responder horario no disponible (solape)`).
4. Dueño construye el workflow nuevo "Detectar próximo turno en riesgo" y lo
   engancha en "Reagendar turno (dentista)" (`If: ¿Hubo duración custom?` +
   `Call 'Detectar próximo turno en riesgo'`).
5. Dueño activa `attemptToConvertTypes: true` en los tool nodes `Call
   'Agendar turno'` y `Call 'Reagendar turno (dentista)'` (en "Asesor
   dentista"), agrega `duracion_minutos` a ambos, y actualiza sus
   `description` para explicar el parámetro nuevo.
6. Dueño agrega la regla dura nueva al prompt de "Asesor dentista"
   (confirmar acción solo si la tool devolvió éxito explícito) y la regla de
   uso de `duracion_minutos` — actualizar `prompt-asesor-dentista.md`.
7. Probar según la sección de Verificación.
8. Recién con todo probado: documentar (notas de nodo nuevas/actualizadas en
   `nodos/nodos-Asesor dentista/`, actualizar `index/index-Asesor
   dentista.md` y `project status/node-list-Asesor dentista.md`), y archivar
   este plan.
9. Dueño habla con los dentistas sobre cómo manejan un atraso hoy, resuelve
   la decisión 4, y se retoma con un plan nuevo para construir el mecanismo
   de resolución de la cascada.

## Verificación

- Repetir el escenario real: pedir un turno de extracción de muela de
  juicio con duración custom (1.5h) — confirmar en Supabase
  (`turnos.hora_fin`) que queda en 90 min y no en el estándar de 120, y que
  el evento de Google Calendar coincide.
- Ajustar un turno ya confirmado a otra duración sin cambiar fecha/hora —
  confirmar contra `n8n_executions` que el tool call ya no falla por el
  error de tipo, que `turnos.updated_at` cambia, y que el evento de Calendar
  se actualiza.
- Forzar una falla real de tool (ej. `turno_id` inexistente) y confirmar que
  el agente ya no dice "quedó ajustado" — debe avisar el problema.
- Pedir un turno nuevo con duración custom que se solape con otro turno
  confirmado existente — confirmar que se rechaza en vez de crearse
  solapado.
- Extender un turno de forma que pise al turno siguiente — confirmar contra
  `n8n_executions` que "Detectar próximo turno en riesgo" se ejecuta y
  devuelve la fila correcta, sin disparar ninguna acción real todavía.
- Regresión: agendar/reagendar sin duración custom (camino feliz de
  siempre) — confirmar que sigue usando la duración estándar sin cambios de
  comportamiento.
