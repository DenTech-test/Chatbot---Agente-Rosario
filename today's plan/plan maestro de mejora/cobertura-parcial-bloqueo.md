# Bloqueo parcial: completar lo que falta sin tocar lo ya bloqueado

## Contexto

El 2026-09-05 se cerró el "Riesgo A" de `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`: antes,
si el rango pedido pisaba *cualquier* bloqueo existente, `Bloquear horario`
abortaba sin insertar nada y sin avisar. El fix agregó el nodo `Set` `Bloqueo
ya existente`, que al menos devuelve los datos del bloqueo que causa el
solapamiento. Pero el gate que decide esa rama (`If: ¿Hay bloqueo existente?`,
condición `$json.id !== undefined`) sigue siendo todo-o-nada: si el rango
pedido se solapa con un bloqueo existente en **una sola parte**, el workflow
trata el pedido entero como "ya bloqueado" y no inserta ni siquiera la parte
que sí estaba libre.

Esto se confirmó hoy (2026-09-11) con un caso real: Dentista A (`dentista_id=9`)
ya tenía `bloqueos_agenda id=45` (2026-09-17, 00:00–09:00, con evento real en
Google Calendar). Pidió bloquear el 17/09 completo. `Chequear bloqueo
existente` encontró el solapamiento con `id=45` → el `If` mandó todo a
`Bloqueo ya existente` → no se insertó nada para 09:00–23:59:59 (tramo
genuinamente libre) → `Call 'Detectar turnos afectados'` nunca corrió → el
turno 92 (José, cliente 7, 09:00, `confirmado`) nunca se detectó ni se
renegoció, a pesar de que el dentista pidió explícitamente bloquear todo el
día.

Con Dueño se validó el enfoque: no modificar ni recrear el bloqueo existente
(tiene evento real de Google Calendar; recrearlo es más riesgo y más
superficie de fallo por poco beneficio), sino calcular qué parte del rango
pedido **no** está cubierta todavía e insertar un bloqueo nuevo solo para esa
parte, dejando el bloqueo viejo intacto y reutilizando la cadena que ya
funciona (insertar → Calendar → cascada) en vez de construir un camino nuevo.

## Alcance

**Incluido:**
- Reemplazar el gate binario de `Bloquear horario` (`pysarHA4RAN2DVit`) por un
  cálculo de "tramos sin cubrir" por día (resta de intervalos), que inserta
  solo lo que falta y deja intactos los bloqueos existentes.
- Contrato de respuesta explícito de la tool (`ya_bloqueado` /
  `bloqueo_nuevo` + `bloqueo_parcial`) para que el prompt pueda distinguir los
  3 estados posibles.
- Pipeline 3, pasos 6-7 del prompt del Asesor Dentista: mensaje distinto para
  cobertura parcial completada, sin tocar el resto del prompt.
- Documentar en `nodos/nodos-Asesor dentista/` los nodos que quedaron sin nota
  desde el plan `Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md` (`Chequear bloqueo
  existente`, `If`, `Bloqueo ya existente` — deuda ya señalada en
  `project status/inventario-flujos-2026-09-06.md`) más los 2 nodos nuevos de
  este plan.

**Explícitamente fuera de esta etapa:**
- Cualquier tool de "modificar/extender un bloqueo existente" — descartada a
  favor de insertar tramos nuevos (ver Decisión 1).
- Fusionar automáticamente en una sola fila los bloqueos contiguos del mismo
  motivo (ej. el 17/09 va a quedar con 2 filas separadas — `id=45` y la
  nueva — en vez de una sola 00:00–23:59:59). Es la consecuencia directa de
  no tocar el bloqueo viejo; una limpieza cosmética de datos no es necesaria
  para que el sistema funcione bien.
- Cualquier camino especial para "cancelar/avisar distinto" un turno que
  arranca justo en el límite del corte — la cascada existente
  (`Detectar turnos afectados`, mismo operador de solapamiento estricto) ya
  lo encuentra sin lógica aparte, según confirmó el propio caso de José.
- Cambios en `Consultar turnos afectados por bloqueo` (preview del paso 2) —
  no tiene este bug: no consulta `bloqueos_agenda`, calcula sobre el rango
  pedido directamente.
- `agenda-dentista-y-preview-afectados.md` y `fix-enrutamiento-renegociacion.md`
  — planes hermanos sin relación con este bug.
- Reportar explícitamente al dentista los días de un rango multi-día que ya
  estaban 100% cubiertos y por eso no generan ninguna fila nueva (ver
  Decisión 5) — el dentista ya vio el preview de turnos afectados en el paso
  2 del pipeline antes de confirmar; no hace falta un segundo informe de qué
  día no se tocó.

## Decisiones (con el porqué)

### 1. Insertar solo el tramo que falta, sin tocar el bloqueo existente

Ante un solapamiento parcial, no se edita ni se borra/recrea la fila de
`bloqueos_agenda` existente — se calcula qué parte del rango pedido no está
cubierta y se inserta como fila(s) nueva(s) independiente(s), con su propio
paso por `Insertar bloqueo` → Google Calendar → `Detectar turnos afectados`.

**Por qué**: el bloqueo existente puede tener un evento real ya creado en
Google Calendar; editarlo o recrearlo agrega una superficie de fallo (llamada
de update/delete a la API de Calendar) para un beneficio cosmético (una sola
fila en vez de dos). Insertar un tramo nuevo reutiliza exactamente la cadena
que ya está construida, conectada y probada, sin tocar lo que ya funcionaba.

### 2. El gate pasa de "¿hay algún solapamiento?" a "¿el rango pedido quedó 100% cubierto?"

Se agrega un nodo de cálculo entre `Chequear bloqueo existente` y el `If`,
que por cada día del rango pedido resta los bloqueos existentes de ese día de
la ventana pedida (resta de intervalos) y devuelve 0, 1 o más tramos libres
por día. El `If` pasa a decidir sobre el resultado de esa resta, no sobre la
mera existencia de una fila de solapamiento.

**Por qué**: es el cambio mínimo que corrige el bug real — hoy la pregunta
que hace el `If` ("¿hay algo que se solape?") no es la pregunta que hay que
responder ("¿queda algo por bloquear?"). Cualquier otra forma de resolver
esto (ej. reescribir todo `Bloquear horario` desde cero) sería más trabajo
para el mismo resultado.

### 3. `Chequear bloqueo existente` no se toca

La query ya trae, por cada bloqueo existente que se solapa con el rango
pedido, su `fecha`/`hora_inicio`/`hora_fin` reales — exactamente el insumo
que necesita la resta de intervalos. No hace falta cambiar una sola línea de
esa consulta.

**Por qué**: menos superficie de cambio en un nodo que ya está probado en
producción; el problema nunca estuvo en qué trae esa query, sino en cómo se
usaba su resultado después.

### 4. `Insertar bloqueo` pasa de "una ejecución con `generate_series`" a "una ejecución por tramo"

Hoy `Insertar bloqueo` corre una sola vez (recibe 1 item del trigger) y usa
`generate_series` para generar internamente una fila por día del rango
pedido completo. Con la resta de intervalos, los tramos a insertar ya no son
necesariamente un rango contiguo simple (pueden ser 2-3 tramos sueltos del
mismo día, o días salteados) — así que este nodo pasa a insertar exactamente
lo que le llega, una fila por item, sin `generate_series`.

**Por qué**: `generate_series` resuelve "un rango contiguo → una fila por
día"; una vez que el cálculo de tramos puede producir huecos y sub-tramos
dentro de un mismo día, la única forma simple de insertar exactamente eso es
un `INSERT` de una fila por item — el patrón que ya usan los 3 nodos
siguientes de la cadena (`Buscar calendario del dentista`, Calendar,
`Guardar google_event_id`), que ya corren una vez por fila.

### 5. Nodo agregador nuevo al final, con un contrato de respuesta explícito

Se agrega un nodo después de `Call 'Detectar turnos afectados'` que arma la
respuesta final de la tool con 3 campos claros: `bloqueo_nuevo`,
`bloqueo_parcial`, `tramos_bloqueados`. Hoy esa rama no tiene ninguna
respuesta definida a propósito — lo que llega al agente es, por accidente,
lo último que devuelve `Detectar turnos afectados` en su propia cadena
interna.

**Por qué**: el pedido explícito de esta tarea es que el prompt distinga 3
mensajes distintos ("bloqueo nuevo", "ya estaba todo bloqueado", "cobertura
parcial completada"). Sin un contrato de respuesta explícito para el primer y
tercer caso, el agente no tiene de dónde leer esa diferencia — hoy ni
siquiera existe un campo pensado para "esto salió bien", es casualidad que
funcione.

### 6. Segundos como unidad interna del cálculo, no minutos

El nodo de resta de intervalos trabaja internamente en segundos desde
medianoche (`aSegundos`/`aHora`), no en minutos como el patrón ya usado en
`Calcular slots libres`.

**Por qué**: `bloqueos_agenda` usa el formato `HH:MM:SS` de punta a punta
(incluidos los defaults ya establecidos `00:00:00`/`23:59:59`); trabajar en
minutos redondearía `23:59:59` a `23:59:00`, perdiendo el segundo y
generando una inconsistencia de formato con el resto de las filas de la
tabla. `Calcular slots libres` puede trabajar en minutos porque ahí los
turnos siempre caen en pasos de 15 minutos exactos — acá no aplica el mismo
supuesto.

## Nodos, parámetros, credenciales y servicios definidos

Todos los cambios son en el workflow `Bloquear horario` (`pysarHA4RAN2DVit`).
No se toca `Detectar turnos afectados` (`QQNHlE4sFH5Lt74l`) ni ningún otro
workflow.

### Nodo nuevo: `Calcular tramos sin cubrir` (`n8n-nodes-base.code`, v2)

Reemplaza la pregunta "¿hay algún solapamiento?" por "¿qué parte del rango
pedido no está cubierta todavía?". Por cada día entre `fecha_inicio` y
`fecha_fin`, resta de la ventana pedida los bloqueos existentes de ese día
(fusionados si se solapan entre sí) y devuelve un item por cada tramo libre
resultante. Si no queda ningún tramo libre (el rango pedido ya estaba 100%
cubierto), devuelve en cambio los bloqueos existentes que lo cubren, con
`ya_bloqueado: true` — mismo contrato que usa hoy el `If`.

**Ubicación en n8n:** nuevo nodo entre `Chequear bloqueo existente` y el `If`
(hoy conectados directo). Se borra esa conexión directa; queda `Chequear
bloqueo existente` → `Calcular tramos sin cubrir` → `If`.

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Language | JavaScript |
| Mode | Run Once for All Items |

**Parámetros extensos:**

**Campo: JavaScript Code** (ubicación: cuerpo del nodo)
```javascript
// Ventana pedida por el dentista (viene del trigger de este mismo workflow)
const trigger = $('When Executed by Another Workflow').first().json;
const dentistaId = Number(trigger.dentista_id);
const fechaInicio = trigger.fecha_inicio;
const fechaFin = trigger.fecha_fin;
const horaInicioPedida = trigger.hora_inicio || null;
const horaFinPedida = trigger.hora_fin || null;
const motivo = trigger.motivo || null;

// Bloqueos ya guardados que se solapan con el rango pedido (de "Chequear
// bloqueo existente"). alwaysOutputData puede traer 1 item vacío ({}) cuando
// no hay ningún solapamiento — se descarta.
const existentes = $input.all()
  .map(item => item.json)
  .filter(row => row.id !== undefined);

function aSegundos(hora) {
  const [h, m, s] = hora.split(':').map(Number);
  return h * 3600 + m * 60 + (s || 0);
}
function aHora(segundos) {
  const h = String(Math.floor(segundos / 3600)).padStart(2, '0');
  const m = String(Math.floor((segundos % 3600) / 60)).padStart(2, '0');
  const s = String(segundos % 60).padStart(2, '0');
  return `${h}:${m}:${s}`;
}

// Un día por cada fecha del rango pedido (mismo generate_series de la SQL, en JS)
function diasEntre(inicio, fin) {
  const dias = [];
  let actual = new Date(`${inicio}T00:00:00Z`);
  const limite = new Date(`${fin}T00:00:00Z`);
  while (actual <= limite) {
    dias.push(actual.toISOString().slice(0, 10));
    actual.setUTCDate(actual.getUTCDate() + 1);
  }
  return dias;
}

const tramosSinCubrir = [];

for (const dia of diasEntre(fechaInicio, fechaFin)) {
  // Ventana pedida para este día puntual (mismo CASE WHEN que usan
  // "Chequear bloqueo existente" e "Insertar bloqueo")
  const ventanaInicio = aSegundos(dia === fechaInicio && horaInicioPedida ? horaInicioPedida : '00:00:00');
  const ventanaFin = aSegundos(dia === fechaFin && horaFinPedida ? horaFinPedida : '23:59:59');

  // Bloqueos existentes de este día, fusionados si se tocan o se solapan entre sí
  const ocupados = existentes
    .filter(b => b.fecha === dia)
    .map(b => ({ inicio: aSegundos(b.hora_inicio), fin: aSegundos(b.hora_fin) }))
    .sort((a, b) => a.inicio - b.inicio)
    .reduce((fusionados, b) => {
      const ultimo = fusionados[fusionados.length - 1];
      if (ultimo && b.inicio <= ultimo.fin) {
        ultimo.fin = Math.max(ultimo.fin, b.fin);
      } else {
        fusionados.push({ ...b });
      }
      return fusionados;
    }, []);

  // Resta: ventana pedida menos los bloqueos existentes ya fusionados
  let cursor = ventanaInicio;
  for (const bloqueo of ocupados) {
    if (bloqueo.inicio > cursor) {
      tramosSinCubrir.push({
        dentista_id: dentistaId,
        fecha: dia,
        hora_inicio: aHora(cursor),
        hora_fin: aHora(Math.min(bloqueo.inicio, ventanaFin)),
        motivo,
        hubo_bloqueo_previo: ocupados.length > 0,
      });
    }
    cursor = Math.max(cursor, bloqueo.fin);
    if (cursor >= ventanaFin) break;
  }
  if (cursor < ventanaFin) {
    tramosSinCubrir.push({
      dentista_id: dentistaId,
      fecha: dia,
      hora_inicio: aHora(cursor),
      hora_fin: aHora(ventanaFin),
      motivo,
      hubo_bloqueo_previo: ocupados.length > 0,
    });
  }
}

// Nada del rango pedido quedó sin cubrir: todo ya estaba bloqueado de antes.
if (tramosSinCubrir.length === 0) {
  return existentes.map(row => ({ json: { ...row, ya_bloqueado: true } }));
}

return tramosSinCubrir.map(t => ({ json: t }));
```

Nota sobre `hubo_bloqueo_previo`: se calcula por día (`ocupados.length > 0`,
es decir "¿este día puntual ya tenía algún bloqueo?"), no de forma global
sobre todo el rango — así un rango multi-día con estados mixtos no marca
como "parcial" un día que en realidad estaba completamente libre.

**Credencial/servicio:** ninguna.
**Conecta a:** `If: ¿Hay bloqueo existente?` (ver nodo siguiente).

### Nodo: `If: ¿Hay bloqueo existente?` — ajuste de condición

**Ubicación en n8n:** cuerpo del nodo, condición única.

**Parámetros simples:**

| Campo (caja en n8n) | Valor actual | Valor nuevo |
|---|---|---|
| Condición (Value 1) | `{{ $json.id !== undefined }}` | `{{ $json.ya_bloqueado === true }}` |
| Tipo de condición | Boolean, "is true" | Sin cambios |

No hace falta tocar el tipo de condición ni las opciones — solo el texto de
la expresión. Renombrarlo (opcional, mismo momento) a `If: ¿Rango ya cubierto
del todo?` ayuda a que el nombre refleje lo que pregunta ahora.

**Conecta a:** sin cambios — TRUE → `Bloqueo ya existente`, FALSE →
`Insertar bloqueo`.

### Nodo: `Bloqueo ya existente` — sin cambios

No requiere ningún edit. Ya tiene `Include Other Input Fields: On` y
`ya_bloqueado: true` — el nodo `Calcular tramos sin cubrir` ya le manda items
con ese mismo contrato (`ya_bloqueado: true` + los campos del bloqueo
existente), así que sigue funcionando exactamente igual, ahora también para
el caso en que la cobertura total viene de **más de un** bloqueo distinto
cubriendo distintos días del rango pedido (antes, con el `If` viejo, ya
procesaba todas las filas que le llegaban de una en una — este nodo no
cambia ese comportamiento).

### Nodo: `Insertar bloqueo` — reemplazo de Query y Query Replacement

Pasa de "una ejecución con `generate_series` que genera N filas por el rango
pedido completo" a "una ejecución por tramo sin cubrir, un `INSERT` de una
sola fila por item".

**Ubicación en n8n:** cuerpo del nodo, campos Query y Query Replacement
(pestaña Query Parameters/Options).

**Parámetros extensos:**

**Campo: Query**
```sql
INSERT INTO bloqueos_agenda (dentista_id, fecha, hora_inicio, hora_fin, motivo)
VALUES ($1, $2::date, $3::time, $4::time, $5)
RETURNING id, dentista_id, to_char(fecha, 'YYYY-MM-DD') AS fecha, hora_inicio, hora_fin, motivo
```

**Campo: Query Replacement**
```
={{ [$json.dentista_id, $json.fecha, $json.hora_inicio, $json.hora_fin, $json.motivo || null] }}
```

Nota: ya no referencia `$('When Executed by Another Workflow')` — ahora lee
del item que le llega de `Calcular tramos sin cubrir` (vía el `If`), que ya
trae la fecha/hora exacta de ese tramo puntual, no el rango pedido completo.

**Credencial:** `Postgres account` (sin cambios).
**Conecta a:** `Buscar calendario del dentista` (sin cambios — cadena
completa sin tocar: → `Crear evento bloque en google calendar` → `Guardar
google_event_id en bloqueo` → `Call 'Detectar turnos afectados'`).

### Nodo nuevo: `Responder resultado del bloqueo` (`n8n-nodes-base.code`, v2)

Arma la respuesta final que recibe la tool `Call 'Bloquear horario'` cuando
sí se insertó algo — hoy esa rama no devuelve ningún campo pensado para esto.
Distingue si hubo cobertura parcial previa (`bloqueo_parcial`) leyendo los
tramos calculados más arriba en la misma ejecución.

**Ubicación en n8n:** nuevo nodo final de la rama FALSE, después de `Call
'Detectar turnos afectados'` (que hoy es el nodo final de esa rama).

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Language | JavaScript |
| Mode | Run Once for All Items |

**Parámetros extensos:**

**Campo: JavaScript Code**
```javascript
const tramos = $('Calcular tramos sin cubrir').all().map(item => item.json);
const bloqueoParcial = tramos.some(t => t.hubo_bloqueo_previo === true);

return [{
  json: {
    bloqueo_nuevo: true,
    bloqueo_parcial: bloqueoParcial,
    tramos_bloqueados: tramos.map(t => ({
      fecha: t.fecha,
      hora_inicio: t.hora_inicio,
      hora_fin: t.hora_fin,
    })),
  },
}];
```

**Credencial/servicio:** ninguna.
**Conecta a:** nada (nodo final de la rama FALSE, mismo patrón que `Bloqueo
ya existente` en la rama TRUE).

## Próximos pasos

1. Claude escribe `prompt-asesor-dentista.md` → v18 (pipeline 3, pasos 6-7) —
   ver detalle abajo, no depende de ningún paso de n8n.
2. En n8n, modo profesor, sobre `Bloquear horario` (`pysarHA4RAN2DVit`),
   Testing primero:
   a. Agregar el nodo Code `Calcular tramos sin cubrir` entre `Chequear
      bloqueo existente` y el `If` (pegar el JS de arriba); borrar la
      conexión directa `Chequear bloqueo existente` → `If` y reconectar
      pasando por el nodo nuevo.
   b. En el `If`, cambiar la condición a `{{ $json.ya_bloqueado === true }}`
      (renombrarlo si querés, es opcional).
   c. Confirmar que las dos ramas del `If` no cambiaron: TRUE → `Bloqueo ya
      existente`, FALSE → `Insertar bloqueo`.
   d. En `Insertar bloqueo`, reemplazar el Query y el Query Replacement por
      los nuevos de arriba.
   e. Agregar el nodo Code `Responder resultado del bloqueo` después de
      `Call 'Detectar turnos afectados'` (pegar el JS de arriba).
   f. Correr `n8n_validate_workflow` sobre el workflow completo — 0 errores
      antes de seguir (esto lo puede correr Claude, es de solo lectura).
3. En el System Message del `AI Agent` de "Asesor dentista"
   (`ATCmt3cnHKezcwZw`), Testing primero, pegar v18 (arrastra también v15,
   v16 y v17, que todavía no se pegaron).
4. Confirmar en Supabase que `bloqueos_agenda id=45` (Dentista A, 2026-09-17,
   00:00–09:00) y el turno `id=92` (José, 09:00, `confirmado`) siguen como
   están. Si ya se tocaron a mano, recrear un escenario equivalente en otra
   fecha futura (dentista con bloqueo parcial de un día + turno confirmado en
   la parte libre).
5. Retest end-to-end por WhatsApp como Dentista A, los 7 casos de Verificación.
6. Con todo probado: notas de nodo nuevas en `nodos/nodos-Asesor dentista/`
   para `Chequear bloqueo existente`, `If`, `Bloqueo ya existente` (deuda
   pendiente desde el plan anterior) + `Calcular tramos sin cubrir`,
   `Insertar bloqueo` (actualizar), `Responder resultado del bloqueo`;
   actualizar `project status/node-list-Asesor dentista.md` e
   `index/index-Asesor dentista.md`. Recién ahí archivar este plan.

### Detalle del paso 1 — `prompt-asesor-dentista.md` v18

Reemplaza los pasos 6-7 actuales del pipeline 3 (Bloquear un horario / no
atender un día) por:

```
6. Leé el resultado de "Bloquear horario":
   - Si trae `ya_bloqueado: true` (sin `bloqueo_nuevo`): ese rango ya
     estaba bloqueado de punta a punta — no digas que bloqueaste nada
     nuevo. Informale al dentista los datos exactos que te devolvió la
     herramienta (fecha, horario, motivo) y preguntale si quiere hacer otra
     cosa (ej. elegir otro rango, extender el bloqueo existente).
     → Regla dura: nunca inventes que ya había un bloqueo previo si la
     herramienta no te lo indicó, ni al revés.
   - Si trae `bloqueo_nuevo: true` y `bloqueo_parcial: true`: una parte del
     rango que pediste bloquear ya estaba bloqueada de antes (esa parte no
     se tocó) y se bloqueó el resto, que estaba libre. Decíselo así — ni
     "ya estaba todo bloqueado" ni "se bloqueó todo el rango de cero" —
     aclarale que se completó lo que faltaba.
   - Si trae `bloqueo_nuevo: true` y `bloqueo_parcial: false` (o sin ese
     campo): el bloqueo es enteramente nuevo, nada de ese rango estaba
     bloqueado antes.
   - Herramienta: ninguna (lectura del resultado del paso 5).
7. Si la respuesta confirma un bloqueo nuevo (`bloqueo_nuevo: true`, con o
   sin `bloqueo_parcial`):
   - Avisale que el día (o el rango, o la parte que faltaba si fue
     parcial) quedó bloqueado y que esos horarios dejan de ofrecerse a los
     pacientes automáticamente.
   - Si en el paso 2 había turnos afectados (`cantidad` mayor a 0),
     aclarale que **los pacientes afectados ya están siendo contactados
     para reprogramar** — no hace falta que haga nada más, ni que te dicte
     turno por turno.
   - Herramienta: ninguna.
```

## Verificación

1. **Reproducir el bug real.** Como Dentista A, pedir bloquear el 17/09 completo
   (con `id=45` intacto). Verificar en `n8n_executions` de `pysarHA4RAN2DVit`:
   `Calcular tramos sin cubrir` devuelve 1 item (`hora_inicio: "09:00:00"`,
   `hora_fin: "23:59:59"`, `hubo_bloqueo_previo: true`). En Supabase: fila
   nueva en `bloqueos_agenda` para dentista 9, 2026-09-17, 09:00:00–23:59:59;
   `id=45` sigue igual (mismo `google_event_id`, sin modificar). Una
   ejecución de `Call 'Detectar turnos afectados'` que encuentra el turno 92
   → fila nueva en `renegociaciones_activas` → José recibe WhatsApp. El bot
   le responde a Dentista A mencionando la cobertura parcial completada, no "ya
   estaba todo bloqueado" ni "se bloqueó todo de cero".
2. **Regresión — ya cubierto del todo.** Pedir bloquear un sub-rango 100%
   dentro de `id=45` (ej. 08:00–08:30 del 17/09). `Calcular tramos sin
   cubrir` devuelve 0 tramos + 1 item `ya_bloqueado: true`. No se inserta
   fila, no corre `Call 'Detectar turnos afectados'`, el bot dice "ya está
   bloqueado" con los datos exactos.
3. **Regresión — bloqueo enteramente nuevo.** Bloquear un día sin ningún
   bloqueo previo. 1 tramo, `hubo_bloqueo_previo: false`. Inserta 1 fila,
   corre la cascada si hay turnos, el bot no menciona cobertura parcial.
4. **Multi-día con estados mixtos.** Rango de 3 días donde el día del medio
   ya está 100% bloqueado y los otros dos están libres. 2 tramos (día 1 y
   día 3 completos), el día 2 no genera fila nueva ni se duplica.
5. **Día con hueco en el medio.** Día con bloqueos existentes 09:00–10:00 y
   14:00–15:00; pedir el día completo. 3 tramos (00:00–09:00, 10:00–14:00,
   15:00–23:59:59), 3 filas nuevas, hasta 3 llamadas a `Call 'Detectar
   turnos afectados'` (menos si algún tramo no tiene turnos).
6. **Riesgo B sigue funcionando.** Si se puede forzar el fallo de Calendar en
   alguno de los tramos, confirmar que igual se inserta la fila y corre la
   cascada para ese tramo (`onError: continueRegularOutput`, sin tocar).
7. **Validación estática.** `n8n_validate_workflow` sobre `pysarHA4RAN2DVit`:
   0 errores, 0 warnings, después de todos los cambios.

Cruces: `n8n_executions` sobre `pysarHA4RAN2DVit`, `QQNHlE4sFH5Lt74l`,
`ATCmt3cnHKezcwZw`, `qaIjHARdOqVI2nIt`; SQL sobre `bloqueos_agenda`, `turnos`,
`renegociaciones_activas`.
