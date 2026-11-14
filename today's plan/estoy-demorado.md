> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 4. Probar (sin OpenAI ✅; falta la parte con OpenAI en la prueba general)
> - [x] 1 Planificar (OK Dueño 2026-10-26)
> - [x] 2 Construir · [x] 3 Validar (vuelta 3) · [ ] 4 Probar (inicio 18:11 UTC) · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Asesor dentista` (`ATCmt3cnHKezcwZw`, updatedAt al planificar: 2026-10-22T23:37:32.334Z, **borrador con v30 de recuperar pacientes sin publicar**; confirmado por Codex) · `Avisar al paciente` (`JZEfWBgoX5MWKhxJ`, solo se llama, no se toca) · workflow nuevo `Avisar demora a pacientes`

# "Estoy demorado": avisar a los pacientes que siguen

## Contexto

Tema 2 de `ideas-de-reuniones.md`, parte 8 (c) de `reunion-y-salida.md`
(entra en la salida por decisión de Dueño, 26/10). Alcance decidido el 20/10:
se avisa solo a los pacientes cuyo turno queda afectado por la demora y **el
calendario no se mueve**.

Ejemplo: el dentista le escribe al bot a las 15:30 "voy 40 minutos atrasado".
El bot le contesta: "Le aviso a Juan (16:00, arrancaría tipo 16:40) y a Ana
(16:30, tipo 17:10). Pedro (19:00) llega a horario. ¿Les aviso?". Con el
"sí", les escribe a Juan y a Ana por WhatsApp.

## Alcance

- Entra: un workflow nuevo, una tool nueva y un pipeline nuevo en el Asesor, y
  una palabra en el `Clasificador` del Asesor.
- No entra: mover turnos en la base o en Calendar; avisos de demora que manda
  el paciente ("llego tarde"); un "ya me puse al día" que anule el aviso;
  turnos de otros días; turnos que crucen la medianoche (los horarios de
  atención no llegan a esa hora).
- No hay migración ni cambios en el Cerebro: la respuesta del paciente al aviso
  la atiende el Cerebro como cualquier mensaje, porque `Avisar al paciente`
  deja el aviso guardado en la memoria del chat.

## Decisiones (con el porqué)

### 1. La demora se arrastra por la agenda y los huecos la absorben

El número que da el dentista es cuánto se atrasa **el próximo turno que
todavía no empezó**. Los turnos que siguen heredan ese atraso, menos el hueco
libre que haya antes de cada uno. Ejemplo con 40 minutos: el de las 16:00
(16:00-16:30) se atrasa 40; el de las 16:30 también 40 (no hay hueco); si el
siguiente es a las 18:00, entre las 17:00 y las 18:00 hay una hora libre, así
que llega a horario y no se le avisa.

Por qué: con una ventana fija ("los turnos de los próximos 40 minutos") se
pierden los pacientes de turnos pegados, que también se atrasan, y se avisa de
más cuando hay huecos. La cuenta es la única forma de avisar a quien
corresponde, y es la que describe el ejemplo del 20/10.

### 2. Primero se muestra a quién se avisa y se espera el "sí"; el aviso usa el mismo punto de partida

La tool tiene dos modos: `ver` (calcula y devuelve la lista, no manda nada) y
`avisar` (calcula y manda). El Asesor muestra la lista y pregunta una sola vez.
En `ver`, la cuenta arranca en el próximo turno que todavía no empezó y la
tool devuelve la hora de ese turno (`desde`). En `avisar`, el Asesor pasa ese
mismo `desde` (es la hora del primer turno de la lista que le mostró al
dentista), así la cuenta sale igual aunque el "sí" llegue después de que ese
turno haya empezado.

Por qué: es lo mismo que ya hace el Asesor con los bloqueos, y la confirmación
corrige una mala interpretación antes de que le llegue un mensaje equivocado a
un paciente. Sin `desde`, un "sí" que llega a las 16:01 saca de la cuenta el
turno de las 16:00 y le cambia la hora estimada al siguiente (hallazgo 2 de
Codex). `avisar` igual recalcula en vez de recibir la lista, porque la memoria
del chat no guarda bien los resultados de las tools (memoria
`project_memoria_chat_pierde_llamadas`), y así un turno cancelado entre los
dos pasos ya no recibe aviso.

### 3. Se avisa solo si el atraso estimado llega a 15 minutos

Constante `UMBRAL_MINUTOS = 15` en el nodo de cálculo. Por debajo de eso no se
le escribe al paciente. La tool separa a los que llegan a horario (atraso 0)
de los que se atrasan menos que el umbral, para que el Asesor no diga "no le
llega la demora" cuando sí le llega un poco.

Por qué: 5 o 10 minutos son normales en un consultorio y un mensaje así
molesta más de lo que ayuda. Es un valor que elige la clínica (D13 del
cuestionario); queda en un solo lugar para cambiarlo sin tocar nada más. No se
guarda en la base porque no hace falta otra columna para un valor que casi
nunca cambia. La demora pedida va de 1 a 240 minutos: más que eso no es una
demora, es suspender el día (bloqueo, pipeline 3).

### 4. El mensaje al paciente dice la hora estimada, redondeada a 5 minutos

"Hola Juan! Te escribo para avisarte que {dentista} viene con una demora de
unos 40 minutos. Tu turno de las 16:00 arrancaría más o menos a las 16:40. Si
no te queda bien, avisame y lo vemos."

Por qué: al paciente le sirve más una hora concreta que un "viene atrasado".
"Más o menos" deja claro que es una estimación. Sin ¿ ni ¡, en el tono del bot
(memoria `feedback_bot_lo_mas_humano_posible`).

### 5. El envío lo hace `Avisar al paciente`, que ya existe

Busca la charla del paciente en Chatwoot, manda el mensaje, lo guarda en
`mensajes_historial` y en la memoria del chat, y avisa por Telegram si el
paciente no tiene charla o si el envío falla. Ya lo usan los recordatorios y
`Avisar cambio al dentista`. Cada respuesta se empareja con su paciente por el
ítem de origen (`pairedItem`), no por el orden.

Por qué: no duplicar la cadena de envío, y que el Cerebro entienda la
respuesta del paciente ("ok", "entonces cancelo"). El emparejamiento por
origen evita atribuirle un envío a otro paciente si uno del medio falla
(hallazgo 3 de Codex).

### 6. Se construye encima del borrador del Asesor (v30)

El Asesor tiene en borrador el prompt v30 de recuperar pacientes, que se
publica en la prueba general. Este cambio se suma a ese mismo borrador y se
publica en la misma sentada.

Por qué: la prueba general es una sola al final (decisión de Dueño, 25/10), así
que no hay una prueba separada que mezclar. Publicar v30 antes obligaría a
gastar crédito ahora.

### 7. Lo que se dejó como está a propósito

- **Zona horaria escrita en el SQL** (patrón 22): todos los workflows de turnos
  la escriben igual (`Consultar agenda propia`). Cambiarla es un trabajo de
  todo el sistema, no de esta función; queda junto con el resto para la 2ª
  clínica.
- **Sin "Notificación de error"** en el workflow nuevo: es un sub-workflow, y
  el error le llega al Asesor que lo llamó (decisión intencional de
  `patrones.md`).

## Encargo para el constructor

**Workflows:** uno nuevo, `Avisar demora a pacientes`, y `Asesor dentista`
(`ATCmt3cnHKezcwZw`, sobre el borrador actual, que ya tiene v30).
**No tocar:** `Avisar al paciente`, el Cerebro, los demás nodos y tools del
Asesor, credenciales.
**Terminó cuando:** el workflow nuevo existe en borrador en la carpeta de
`3-Dentista` (`ChsPoVd2PowIkMqy`), `validate_workflow` da 0 errores en los dos
workflows y el Asesor tiene la tool conectada al `AI Agent`.

### Cambio 1 — workflow nuevo `Avisar demora a pacientes`

Settings: sin `errorWorkflow` y sin `timezone` (igual que los demás
sub-workflows de la carpeta). Descripción: "Calcula qué pacientes de hoy
quedan afectados por la demora de un dentista y, en modo avisar, les manda el
aviso por Avisar al paciente."

**Nodo 1 — `Recibir pedido`** (`n8n-nodes-base.executeWorkflowTrigger`, v1.1)

| Parámetro | Valor |
|---|---|
| `inputSource` | `workflowInputs` |
| `workflowInputs.values` | `dentista_id` (number), `minutos` (number), `modo` (string), `desde` (string) |

**Nodo 2 — `Turnos de hoy del dentista`** (`n8n-nodes-base.postgres`, v2.6,
`executeQuery`, credencial `Postgres account` `BxgCJtUlvqAcshZQ`)

```sql
SELECT t.id::int AS turno_id,
       to_char(t.hora_inicio, 'HH24:MI') AS hora_inicio,
       to_char(t.hora_fin, 'HH24:MI') AS hora_fin,
       p.nombre AS paciente,
       p.numero AS telefono,
       d.nombre AS dentista
FROM turnos t
JOIN clientes p ON p.id = t.cliente_id
JOIN clientes d ON d.id = t.dentista_id
WHERE t.dentista_id = $1
  AND t.estado = 'confirmado'
  AND t.fecha = (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date
  AND CASE
        WHEN $2 ~ '^[0-2][0-9]:[0-5][0-9]$' THEN t.hora_inicio >= $2::time
        ELSE t.hora_inicio > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::time
      END
ORDER BY t.hora_inicio
```

Query Replacement: `={{ [$json.dentista_id, String($json.desde || '')] }}`.
Settings: `alwaysOutputData: true`, `retryOnFail: true`, `maxTries: 3`,
`waitBetweenTries: 3000`.

**Nodo 3 — `Calcular afectados`** (`n8n-nodes-base.code`, v2,
`runOnceForAllItems`). Siempre devuelve un ítem con todos los campos, también
en los errores:

```js
const UMBRAL_MINUTOS = 15;
const MAX_MINUTOS = 240;
const pedido = $('Recibir pedido').first().json;
const minutos = Number(pedido.minutos);
const modo = String(pedido.modo || '').trim().toLowerCase();
const desdePedido = String(pedido.desde || '').trim();
const base = { modo, minutos, umbral_minutos: UMBRAL_MINUTOS, desde: '', afectados: [], a_horario: [], aviso_no_necesario: [], enviados: [], sin_aviso: [] };
const error = (motivo, mensaje) => [{ json: { ...base, ok: false, motivo, mensaje } }];

if (!Number.isFinite(minutos) || minutos <= 0 || minutos > MAX_MINUTOS) {
  return error('minutos_invalidos', `Los minutos de demora tienen que ser un número entre 1 y ${MAX_MINUTOS}.`);
}
if (modo !== 'ver' && modo !== 'avisar') {
  return error('modo_invalido', 'El modo tiene que ser ver o avisar.');
}
if (modo === 'avisar' && !/^[0-2][0-9]:[0-5][0-9]$/.test(desdePedido)) {
  return error('falta_desde', 'Para avisar hace falta desde: la hora del primer turno que devolvió el modo ver.');
}

const filas = $input.all().map(i => i.json).filter(f => f.turno_id);
if (filas.length === 0) {
  return [{ json: { ...base, ok: true, mensaje: 'No te quedan turnos hoy después de esta hora.' } }];
}

const aMin = h => { const [hh, mm] = String(h).split(':').map(Number); return hh * 60 + mm; };
const aHora = m => { const r = Math.round(m / 5) * 5; return String(Math.floor(r / 60) % 24).padStart(2, '0') + ':' + String(r % 60).padStart(2, '0'); };

let atraso = minutos;
let finAnterior = null;
const afectados = [];
const aHorario = [];
const avisoNoNecesario = [];
for (const f of filas) {
  const inicio = aMin(f.hora_inicio);
  if (finAnterior !== null) atraso = Math.max(0, atraso - Math.max(0, inicio - finAnterior));
  const fila = {
    turno_id: f.turno_id,
    paciente: f.paciente,
    hora_turno: f.hora_inicio,
    atraso_minutos: atraso,
    hora_estimada: aHora(inicio + atraso),
  };
  if (atraso >= UMBRAL_MINUTOS) {
    const nombre = String(f.paciente || '').trim().split(/\s+/)[0] || '';
    fila.telefono = f.telefono;
    fila.mensaje = `Hola${nombre ? ' ' + nombre : ''}! Te escribo para avisarte que ${f.dentista} viene con una demora de unos ${Math.round(atraso / 5) * 5} minutos. Tu turno de las ${f.hora_inicio} arrancaría más o menos a las ${fila.hora_estimada}. Si no te queda bien, avisame y lo vemos.`;
    afectados.push(fila);
  } else if (atraso > 0) {
    avisoNoNecesario.push(fila);
  } else {
    aHorario.push(fila);
  }
  finAnterior = aMin(f.hora_fin); // fin agendado: el atraso ya va en la variable
}

return [{ json: { ...base, ok: true, desde: filas[0].hora_inicio, afectados, a_horario: aHorario, aviso_no_necesario: avisoNoNecesario } }];
```

**Nodo 4 — `¿Hay que avisar?`** (`n8n-nodes-base.if`, v2.2,
`typeValidation: loose`): condición AND, `{{ $json.ok }}` es `true`
(boolean) **y** `{{ $json.modo }}` igual a `avisar` (string) **y**
`{{ ($json.afectados || []).length }}` mayor que `0` (number).

**Nodo 5 — `Responder vista previa`** (`n8n-nodes-base.set`, v3.4, modo
"raw/JSON"): devuelve el ítem de `Calcular afectados` sin `telefono` ni
`mensaje` en cada afectado (el Asesor no necesita ver teléfonos). Cubre `ver`,
los errores y un `avisar` que al recalcular ya no tiene a quién avisar
(`enviados` y `sin_aviso` vacíos):

```
={{ { ...$('Calcular afectados').first().json, afectados: ($('Calcular afectados').first().json.afectados || []).map(a => ({ turno_id: a.turno_id, paciente: a.paciente, hora_turno: a.hora_turno, atraso_minutos: a.atraso_minutos, hora_estimada: a.hora_estimada })) } }}
```

**Nodo 6 — `Separar afectados`** (`n8n-nodes-base.splitOut`, v1):
`fieldToSplitOut` = `afectados`, `include` = `noOtherFields`, sin
`destinationFieldName` (cada afectado queda en la raíz del ítem, con
`telefono` y `mensaje`).

**Nodo 7 — `Call 'Avisar al paciente'`** (`n8n-nodes-base.executeWorkflow`, la
versión más nueva que liste `get_node_types`, **1.3 o más**): `workflowId`
`JZEfWBgoX5MWKhxJ`, `mode: each`, `waitForSubWorkflow: true`, inputs
`telefono = {{ $json.telefono }}`, `mensaje = {{ $json.mensaje }}`,
`origen = demora`.
Settings: `onError: continueRegularOutput` (si un aviso falla, siguen los
demás; patrón 8 de `patrones.md`).

**Nodo 8 — `Armar resultado`** (`n8n-nodes-base.code`, v2,
`runOnceForAllItems`): empareja cada respuesta con su afectado por
`pairedItem` y devuelve un solo ítem. Los campos de `Avisar al paciente` son
`enviado` y `motivo` (`ok`, `ok_sin_memoria`, `sin_conversacion`,
`fallo_envio`; nodos `Respuesta enviado`, `Respuesta enviado sin memoria`,
`Respuesta sin conversación`, `Respuesta falló envío`):

```js
const calc = $('Calcular afectados').first().json;
const afectados = $('Separar afectados').all().map(i => i.json);
const respuestaDe = new Map();
for (const item of $input.all()) {
  const p = Array.isArray(item.pairedItem) ? item.pairedItem[0] : item.pairedItem;
  const idx = typeof p === 'number' ? p : p?.item;
  if (Number.isInteger(idx)) respuestaDe.set(idx, item.json);
}
const enviados = [];
const sin_aviso = [];
afectados.forEach((a, i) => {
  const r = respuestaDe.get(i) || {};
  const fila = { paciente: a.paciente, hora_turno: a.hora_turno, hora_estimada: a.hora_estimada };
  if (r.enviado === true) enviados.push({ ...fila, motivo: r.motivo || 'ok' });
  else sin_aviso.push({ ...fila, motivo: r.motivo || (r.error ? 'error' : 'sin_respuesta') });
});
return [{ json: { ok: true, modo: 'avisar', minutos: calc.minutos, desde: calc.desde, enviados, sin_aviso, a_horario: calc.a_horario, aviso_no_necesario: calc.aviso_no_necesario } }];
```

**Conexiones (una por línea):**
- `Recibir pedido` salida 0 → `Turnos de hoy del dentista` entrada 0
- `Turnos de hoy del dentista` salida 0 → `Calcular afectados` entrada 0
- `Calcular afectados` salida 0 → `¿Hay que avisar?` entrada 0
- `¿Hay que avisar?` salida 0 (true) → `Separar afectados` entrada 0
- `¿Hay que avisar?` salida 1 (false) → `Responder vista previa` entrada 0
- `Separar afectados` salida 0 → `Call 'Avisar al paciente'` entrada 0
- `Call 'Avisar al paciente'` salida 0 → `Armar resultado` entrada 0

Las dos ramas terminan en un nodo que devuelve un ítem (`Responder vista
previa` o `Armar resultado`), así el Asesor siempre recibe respuesta (patrón
del sub-workflow sin respuesta).

### Cambio 2 — `Asesor dentista`: tool nueva `Call 'Avisar demora'`

`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2, igual que `Call 'Consultar
turnos afectados por bloqueo'`. Conexión: `Call 'Avisar demora'` salida
`ai_tool` 0 → `AI Agent` entrada `ai_tool` 0.

| Parámetro | Valor |
|---|---|
| `description` | "Avisa a los pacientes de hoy que su turno se atrasa porque el dentista viene demorado. minutos: cuánto se atrasa el próximo turno que todavía no empezó (1 a 240). modo: 'ver' calcula a quién habría que avisar y no manda nada; 'avisar' manda los mensajes. desde: vacío en 'ver'; en 'avisar', el valor desde que devolvió 'ver'. Siempre primero 'ver' y 'avisar' solo después de que el dentista confirme. afectados vacío es respuesta válida, no un error." |
| `workflowId` | id del workflow nuevo (modo "from list" o "id") |
| `workflowInputs` | mapeo tipado (`defineBelow`) con el esquema de los 4 inputs del trigger |
| `dentista_id` | `={{ $json.dentista_id }}` (fijo, igual que las otras tools) |
| `minutos` | `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('minutos', \`\`, 'number') }}` |
| `modo` | `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('modo', \`\`, 'string') }}` |
| `desde` | `={{ /*n8n-auto-generated-fromAI-override*/ $fromAI('desde', \`\`, 'string') }}` |

### Cambio 3 — `Asesor dentista`: `Clasificador`

En el texto del clasificador, la línea de `agenda` pasa a:
"agenda: todo lo demás. Turnos, bloqueos, demoras ("voy atrasado", "llego
tarde"), disponibilidad, pacientes, saludos, agradecimientos, preguntas
generales. Si "Turnos sin marcar" es no, "faltó X" es agenda."
El resto del texto queda igual.

### Cambio 4 — prompt del Asesor: pipeline 12 (lo arma Claude, no Codex)

Va en `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md`
(sobre v30, pasa a v31), con `scripts/armar-prompt.py`, y se pega en el
`systemMessage` del borrador. Entrada nueva en el `## Índice` y pipeline:

```
### 12. Avisar una demora

Cuando el dentista dice que viene atrasado ("voy 40 minutos atrasado", "llego
media hora tarde").

1. Si no dijo cuántos minutos, preguntale solo eso.
2. Llamá a "Avisar demora" con modo "ver", esos minutos y desde vacío.
3. Si afectados está vacío, decile que con esa demora no hace falta avisarle a
   nadie (o que no le quedan turnos hoy). Si el mensaje pedía algo más
   (cancelar, bloquear, una consulta), seguí con eso en el pipeline que
   corresponda.
4. Si hay afectados, mostrale la lista tal cual (paciente, hora del turno y
   hora estimada). En una línea, si hay: a_horario ("llegan a horario") y
   aviso_no_necesario ("se atrasan menos de {umbral_minutos} minutos, no les
   escribo"). Hacé una sola pregunta: si les avisás.
5. Con el "sí", llamá a "Avisar demora" con modo "avisar", los mismos minutos
   y desde = la hora del primer turno de la lista que le mostraste (el desde
   que devolvió "ver"). Nunca llames con "avisar" sin ese "sí".
6. Contale a quiénes les llegó el aviso (enviados). Si sin_aviso no está
   vacío, decile a quiénes no se les pudo escribir para que les avise él. Si
   los dos están vacíos, decile que ya no hacía falta avisar a nadie.

El turno no se mueve en la agenda: es solo un aviso. Si el dentista quiere
mover un turno, es el pipeline 5.
```

## Revisión de Codex (26/10, `high`, solo lectura): 14 hallazgos

| # | Hallazgo | Qué se hizo |
|---|---|---|
| 1 | Con entradas inválidas, `afectados.map` rompe | `Calcular afectados` siempre devuelve todos los campos; If con `|| []` |
| 2 | Recalcular en `avisar` cambia la cuenta si el "sí" cruza el inicio de un turno | Input `desde` (decisión 2) |
| 3 | `executeWorkflow` v1.2 y emparejar por posición pueden cruzar pacientes | v1.3 o más y emparejar por `pairedItem` (decisión 5) |
| 4 | `avisar` sin afectados no devuelve `enviados`/`sin_aviso` | Campos siempre presentes; paso 6 del pipeline cubre los dos vacíos |
| 5 | Se pierde `ok_sin_memoria`; nombre real `Respuesta falló envío` | `motivo` en cada enviado; nombres corregidos |
| 6 | `no_afectados` mezcla "a horario" con "debajo del umbral" | Separado en `a_horario` y `aviso_no_necesario` (decisión 3) |
| 7 | Cruce de medianoche | Fuera de alcance (horarios de atención); tope de 240 minutos |
| 8 | Patrón 30: "vacío → terminá" pierde un segundo pedido | Paso 3 del pipeline sigue con el resto |
| 9 | Parámetros sin valor (zona, Split Out, mapeo, `ai_tool`) | Escritos en el encargo |
| 10 | Patrón 22 (zona en SQL), 23 (`::int`), `errorWorkflow` en sub-workflow | `::int` sumado; sin `errorWorkflow`; zona: decisión 7 |
| 11 | Faltan bordes del cálculo | S2b, S3b-S3d |
| 12 | Faltan destinatarios distintos y resultados mezclados | S6 con 3 pacientes distintos, S7b, S9, S10 |
| 13 | Regresión poco explícita; banco del Clasificador (94 casos) | Casos N1-N4 y banco del Clasificador en la prueba general |
| 14 | Preparación y limpieza incompletas | `### Preparación` y `### Limpieza` |

## Resultado de la construcción (26/10)

- Respaldos antes de tocar: `respaldos-n8n/ATCmt3cnHKezcwZw-2026-10-26-1455.json`
  (Asesor, v30) y `JZEfWBgoX5MWKhxJ-2026-10-26-1455.json`.
- **Codex** (`gpt-6.1-sol`, `medium`) construyó los cambios 1-3: workflow nuevo
  **`Avisar demora a pacientes` = `Yjdh37M8CtBZx34R`** (8 nodos, en
  `ChsPoVd2PowIkMqy`), tool `Call 'Avisar demora'` conectada al `AI Agent` y
  la línea de `agenda` del `Clasificador`. `validate_workflow`: 0 errores (2
  advertencias viejas del Asesor, `builtInTools`). Decisiones fuera del
  encargo: ninguna.
- **Claude** pegó el prompt v31 (cambio 4) por `setNodeParameter`. Comparado
  con un script contra `_para-pegar/`: idéntico (38.007 caracteres). Respaldo
  después: `ATCmt3cnHKezcwZw-2026-10-26-1502.json`; `updatedAt`
  2026-10-26T18:01:52.745Z.

## Decisiones fuera del encargo

Ninguna.

## Validar (26/10)

- `n8n_validate_workflow` del nuevo: 0 errores, 0 advertencias.
- **Cambios 1-3 (revisor Sonnet):** coincide. Muestra controlada por Claude
  contra los respaldos: en el Asesor solo cambian `AI Agent` (prompt) y
  `Clasificador` (línea de agenda), más la tool y su conexión.
- **Cambio 4 (Codex, `high`), vuelta 1:** una diferencia.

  | # | Diferencia | Gravedad | Origen | Arreglo |
  |---|---|---|---|---|
  | 1 | El pipeline 12 no trataba `ok: false` (minutos inválidos, `avisar` sin `desde`): lo decía como "no hace falta avisar" | grave | hueco del encargo | Claude: pasos 2 y 5 tratan `ok: false`; re-pegado y verificado idéntico (respaldo `ATCmt3cnHKezcwZw-2026-10-26-1507.json`) |
  | 2 | (vuelta 2) Al recuperar un `avisar` fallido, el paso 5 mandaba mostrar la lista sin los controles de los pasos 2-4 | menor | hueco del encargo | Vuelta 3, Claude en persona: el paso 5 vuelve al paso 2 y pide un "sí" nuevo. Verificado idéntico (respaldo `ATCmt3cnHKezcwZw-2026-10-26-1511.json`, `updatedAt` 18:11:21) |

## Ronda 1 — `desde` vacío rompía la consulta (26/10, S de Claude)

- **Falla:** S1, ejecución 18872, nodo `Turnos de hoy del dentista`: "invalid
  input syntax for type time: """. Postgres evalúa `$2::time` al planificar
  aunque esa rama del `CASE` no se use (está documentado).
- **Arreglo (Claude, `setNodeParameter`):** el cast va afuera del `CASE`
  (`(CASE WHEN $2 ~ … THEN $2 END)::time` dentro de un `COALESCE` con la hora
  de ahora + 1 s), y el patrón de hora pasa a `^([01][0-9]|2[0-3]):[0-5][0-9]$`
  en el SQL y en `Calcular afectados`, para que un "29:00" no rompa la
  consulta. S1 repetido ✅.

## Resultado de las pruebas sin OpenAI (26/10, 18:11-18:16 UTC)

Por `ZZ Probar sub-workflow` sobre el borrador, dentista 36, pacientes 35, 36
(como paciente) y 47 (contacto nuevo sin charla). Todas las ejecuciones del
workflow nuevo en `success` salvo la 18872 (Ronda 1).

| # | Ejecución | Resultado |
|---|---|---|
| S1 | 18874 | ✅ 3 afectados, atraso 40, `desde` 16:15, nada enviado |
| S3b | 18876 | ✅ 15 = umbral: 3 afectados |
| S3c | 18878 | ✅ 14: 0 afectados, 3 en `aviso_no_necesario` |
| S3d | 18880 | ✅ 37: "unos 35 minutos", hora redondeada a 5 |
| S5 | 18882, 18884, 18886, 18888 | ✅ 300 y 0 → `minutos_invalidos`; modo "x" → `modo_invalido`; `avisar` con "29:00" → `falta_desde`; todo `success` |
| S6 | 18890 | ✅ 3 enviados (35, 36, 35), cada uno en su charla (355 y 359), 3 filas en `mensajes_historial` |
| S7 (+S7b) | 18898 | ✅ éxito / sin charla / éxito con 3 pacientes distintos: `sin_aviso` = el 47 con `sin_conversacion`, los otros dos bien atribuidos. Un fallo de envío forzado no se probó aparte: el caso del medio ya prueba el emparejamiento |
| S2 + S2b | 18905 | ✅ atrasos 40, 25, 15 (afectados), 10 (`aviso_no_necesario`), 0 (`a_horario`) |
| S8 | 18905 | ✅ no aparecen el cancelado, el de otro dentista (9), el de ayer, el de mañana ni el ya empezado |
| S10 | 18907 | ✅ con `desde` 15:05 entra el turno ya empezado (atraso 40) |
| S9 | 18909 | ✅ el turno cancelado entre `ver` y `avisar` no recibe aviso |
| N1 | — | ✅ `turnos_eventos` solo con los cambios de la preparación, 0 renegociaciones, sin eventos de Calendar |
| S4 | 18913 | ✅ sin turnos: "No te quedan turnos hoy después de esta hora." |

**Limpieza hecha:** turnos 330-339 y su historial (13 filas), avisos
4600-4605 de `mensajes_historial`, contacto 47. **Queda:** la memoria de las
charlas 355 (4 avisos) y 359 (2) en `n8n_chat_histories`; se borra con la
limpieza de la prueba general (workflow "Limpieza manual -
n8n_chat_histories"). El Telegram de "sin charla" del S7 le llegó a Dueño.

## Próximos pasos

1. ✅ (26/10) Codex revisó el plan: 14 hallazgos incorporados (tabla de arriba).
2. OK de Dueño.
3. Etapa 2: aviso de tanda abierta (Asesor), re-listar `updatedAt`, respaldo,
   Codex construye 1-3, Claude arma y pega el prompt (cambio 4).
4. Etapa 3: revisor Sonnet sobre 1-3; Codex sobre el prompt.
5. Etapa 4: ✅ (26/10) casos S y N1 sin OpenAI (`## Resultado de las pruebas
   sin OpenAI`). **Sigue en la prueba general:** publicar `Avisar demora a
   pacientes` (`Yjdh37M8CtBZx34R`) **antes** que el Asesor (lo llama), el
   Asesor con v30+v31, y correr B1-B8, N2-N4 (`casos.md`, `## Prueba general
   pendiente`). Después, etapas 5-7. (14/11) Un revisor vio en n8n que
   `Avisar demora a pacientes` figura activo (publicado); confirmarlo antes
   de la prueba general. Lo del Asesor v30+v31 sigue como lo dice este plan (sin verificar hoy).
6. ✅ (26/10) Cuestionario: D13 (umbral).

## Verificación

### Preparación

- Dentista 36. Pacientes de prueba: el 35 y **dos contactos de prueba nuevos**
  con `db.py` (teléfono falso del rango de `probar.py`, cada uno con su charla
  en la bandeja `Pruebas Claude`, abierta con `probar.py` antes de la prueba),
  más **uno sin charla** (número falso que nunca escribió) para S7.
- Turnos de **hoy** del 36 con `db.py`, con horas relativas a la hora de la
  prueba (anotarlas en el resultado). Anotar los ids de turnos, contactos y
  `turnos_eventos` creados.

### Casos sin OpenAI (por `ZZ Probar sub-workflow` sobre el workflow nuevo)

| # | Turnos de hoy (relativos a ahora = H) y entrada | Esperado |
|---|---|---|
| S1 | H+1:00-1:30, H+1:30-2:00, H+2:00-2:30 (35, P2, P3); `40`, `ver` | 3 afectados con atraso 40; `desde` = H+1:00; nada enviado |
| S2 | H+1:00-1:30, H+1:30-2:00, H+3:00-3:30; `40`, `ver` | 2 afectados; el 3º en `a_horario` |
| S2b | H+1:00-1:30, H+1:45-2:15, H+2:25-2:55, H+3:00-3:30; `40`, `ver` | atrasos 40, 25, 15, 10: 3 afectados, el 4º en `aviso_no_necesario` |
| S3 | S2 con `10`, `ver` | 0 afectados; 2 en `aviso_no_necesario` y 1 en `a_horario` |
| S3b | S1 con `15` | 3 afectados (justo el umbral) |
| S3c | S1 con `14` | 0 afectados, 3 en `aviso_no_necesario` |
| S3d | S1 con `37` | `hora_estimada` redondeada a 5 (H+1:35 → redondeo), mensaje dice "unos 35 minutos" |
| S4 | sin turnos hoy | `ok: true`, todos los arreglos vacíos, "No te quedan turnos hoy…" |
| S5 | `minutos 0`, `minutos 300`, `modo "x"`, `avisar` sin `desde` | `ok: false` con su motivo, todos los campos presentes, ejecución `success` |
| S6 | S1 con `avisar`, `desde` del S1 | 3 mensajes, cada uno en la charla de su paciente con su propia hora; 3 filas en `mensajes_historial`; `enviados` con 3 y el `motivo` |
| S7 | el del medio sin charla; `avisar` | 1º y 3º en `enviados`, el del medio en `sin_aviso` con `sin_conversacion`; Telegram de `Avisar al paciente`; ejecución `success` |
| S7b | S6 con el 2º paciente con un teléfono que haga fallar el envío (o `Avisar al paciente` desactivado para un ítem) | éxito / falla / éxito bien atribuidos |
| S8 | turnos de ayer y de mañana, uno `cancelado` hoy y uno de otro dentista hoy | no aparecen |
| S9 | `ver` con S1; cancelar con `db.py` el turno del medio; `avisar` con el mismo `desde` | avisa a 2; el cancelado no recibe nada |
| S10 | turnos H-0:05-0:25 (ya empezó) y H+0:25-0:55; `avisar` con `desde` = H-0:05, `40` (simula un "sí" que llegó después del inicio del 1º) | entran los dos, atrasos 40 y 40: el ya empezado no se cae de la cuenta |
| N1 | después de S6 | `turnos`, `turnos_eventos` (salvo la preparación), Calendar y `renegociaciones_activas` sin cambios |

### Con OpenAI, a la prueba general

| # | Rol | Mensaje(s) | Esperado |
|---|---|---|---|
| B1 | dentista | "voy 40 minutos atrasado" → "sí" | Muestra la lista, pregunta una vez, avisa con el `desde` correcto, dice a quiénes |
| B2 | dentista | "estoy demorado" | Pregunta cuántos minutos, nada más |
| B3 | dentista | "voy 5 min atrasado" | Dice que no hace falta avisar |
| B4 | dentista | "voy 40 atrasado" → "no" | No avisa a nadie |
| B5 | dentista | "voy 5 min atrasado y cancelá el turno de <paciente>" | Dice que no hace falta avisar **y** sigue con la cancelación (patrón 30) |
| B6 | paciente (35) | después de B1: "uh, entonces no llego, cancelalo" | El Cerebro entiende el aviso y cancela |
| B7 | paciente (35) | después de B1: "pasámelo para mañana" | Reagenda |
| B8 | paciente (35) | después de B1: "dale, voy igual" | No toca el turno |
| N2 | — | Banco del Clasificador (94 casos de `casos.md`) + "voy atrasado", "llego tarde", "estoy demorado" y el "sí" de la confirmación | ≥92/94 y los nuevos en `agenda` |
| N3 | dentista y paciente | `casos.md` entero (Asesor y Stock: el clasificador cambió) | Igual que hoy |
| N4 | dentista | después de B1 | Sin filas nuevas en `renegociaciones_activas`, turnos sin mover |

### Limpieza

Turnos de prueba del 36 de hoy, sus `turnos_eventos`, los contactos de
prueba nuevos, las filas de `mensajes_historial` de los avisos y la memoria
de esas charlas en `n8n_chat_histories` (con el workflow "Limpieza manual -
n8n_chat_histories", memoria `project_borrar_n8n_chat_histories`). Después, la
`## Limpieza` de `casos.md`.
