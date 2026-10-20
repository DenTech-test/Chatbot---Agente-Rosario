> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 4. Probar (todo publicado; V y repeticiones ✅; falta R, el 20/10)
> - [x] 1 Planificar (OK Dueño 2026-10-19)
> - [x] 2 Construir (Codex, 19/10 15:14-15:23 UTC; nuevo `Devolver charla al bot` = `bT36b1QCEpSZhNfr`, webhook `/webhook/d8b3c24f-6a91-4e07-9c52-f1538b7d062a`; decisiones fuera del encargo: ninguna; la nota del nodo del Cambio F no se pudo editar por `update_workflow`) · [x] 3 Validar (vuelta 1: `n8n_validate_workflow` solo con falsos positivos de `typeVersion`; revisor Sonnet "Coincide"; riesgo menor anotado: `¿Se resolvió?` es estricto y daría error de tipo si faltara `event` o `status`, no pasa porque el webhook se suscribe solo a `conversation_status_changed`) · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Avisar derivación a dentista` (`pU7IB0AHZpsh0brO`, updatedAt al planificar: 2026-10-16T20:54:54.506Z) · `Recepción anterior` (`v0AU0ExcDt4flZK9`, updatedAt al planificar: 2026-10-16T20:55:04.495Z) · `Devolver charla al bot` (nuevo)
> **Base:** columna nueva `clientes.chatwoot_agent_id`

# Aviso de derivación por Chatwoot

Sale de `pase-a-produccion.md`, decisión 5, bloque 🟡 del 12/10. Es el último
de los planes del cuestionario que tienen que estar listos antes de la salida.
Investigación y fuentes: `aviso-derivacion-chatwoot-proceso.md`.

## Qué cambia para el dentista

Hoy, cuando el bot deriva una consulta, al dentista le llega un WhatsApp con el
teléfono del paciente y la frase "Escribile cuando puedas". La charla no queda
asignada a nadie en Chatwoot. Después de este plan:

1. El WhatsApp dice **"contestale desde la app de Chatwoot"** y ya no trae el
   teléfono del paciente.
2. La charla **queda asignada al dentista** en Chatwoot. La app le avisa y la
   charla aparece en su pestaña "Mías".
3. **El bot sigue atendiendo al paciente** (por ejemplo, le saca el turno que
   le ofreció) hasta que el dentista escribe. Desde cada mensaje del dentista,
   el bot se calla 15 minutos, como ya pasa hoy.
4. Cuando el dentista toca **"Resolver"**, se le saca la asignación y la
   etiqueta `necesita-dentista` a la charla, y el bot vuelve a atender.

## Decisiones

1. **Asignar sin que el bot se calle** (Dueño, 19/10). Tal como estaba escrita
   la decisión 5, asignar la charla callaba al bot: la Recepción se calla con
   cualquier asignación. El bot deriva también cosas chicas (un precio sin
   cargar, una obra social) y en el mismo mensaje le ofrece un turno al
   paciente (casos A17, P0 y P12). Con la asignación, el "sí" del paciente se
   quedaba sin respuesta hasta que el dentista tocara "Resolver". Se descartó
   "no asignar" porque el dentista se quedaba sin el aviso de la app y tenía
   que buscar la charla entre todas.
2. **Cómo se distingue de una charla que Dueño se asigna a mano:** por la
   etiqueta `necesita-dentista`, que pone `Derivar a dentista` antes de llamar
   al aviso. Si la charla tiene esa etiqueta, la asignación no calla al bot.
   Si no la tiene, se calla como siempre. Dato verificado: el webhook que
   recibe la Recepción trae `body.conversation.labels` (ejecución 15839).
   Límite aceptado: si Dueño se asigna a mano una charla que ya tiene la
   etiqueta, el bot no se calla hasta que Dueño escribe (y desde ahí, 15 min
   por mensaje).
3. **"Resolver" devuelve la charla al bot**, con un workflow nuevo que escucha
   el evento `conversation_status_changed` de Chatwoot. Es un webhook de la
   cuenta (Ajustes → Integraciones → Webhooks), aparte del Agent Bot, así que
   no toca la Recepción. Sin él, Chatwoot deja la charla asignada después de
   resolverla y la etiqueta quedaría puesta para siempre. Vale para **toda**
   charla resuelta, no solo las derivadas: también para las que Dueño se
   asigna a mano. Así coincide con el punto 4 de la decisión 5 ("cuando se
   toca Resolver, el bot retoma").
4. **De qué dentista es cada usuario de Chatwoot:** columna nueva
   `clientes.chatwoot_agent_id`. En la base no hay email para buscarlo en el
   momento, y el id no cambia. Se carga en el paso 2.8 del manual, cuando el
   dentista acepta la invitación. Si un dentista no la tiene cargada, el aviso
   sale igual (sin asignar) y Dueño recibe un Telegram.
5. **Paciente que nunca tuvo turno** (aviso a todos los dentistas): no se
   asigna, porque Chatwoot asigna a una sola persona. Queda como hoy hasta que
   la clínica conteste la D2 del cuestionario.
6. **Credencial para asignar:** `Header Auth - Agente (chatwoot admin)`
   (`Go0HhtlskCjSC2sV`), la que ya usan los nodos que leen contactos y
   conversaciones. No se usa la del Agent Bot: no está confirmado que Chatwoot
   le permita asignar.
7. **Fuera de este plan:** si el paciente vuelve a pedir algo que se deriva,
   el dentista recibe otro aviso. Eso ya pasa hoy y no cambia. La firma del
   webhook nuevo tampoco se comprueba, igual que en la Recepción; se suma
   con la decisión 8 de `pase-a-produccion.md`.
8. **Nunca asignar sin la etiqueta** (revisión de Codex, hallazgo 1). Si
   `Derivar a dentista` no pudo poner `necesita-dentista` (sus nodos de
   etiquetas siguen ante error), una asignación callaría al bot. Por eso el
   aviso lee las etiquetas actuales de la charla justo antes de asignar, y si
   no está, no asigna y avisa por Telegram. En el camino normal la etiqueta ya
   está: ejecución 15540 (Derivar guardó a las 19:52:30.471 y el siguiente
   mensaje, ejecución 15544, llegó con `labels: ["necesita-dentista"]`).
9. **El WhatsApp no promete la asignación** (hallazgo 4). El envío y la
   asignación van en ramas separadas y la asignación puede fallar. El texto
   dice solo "contestale desde la app de Chatwoot, en su chat"; que quedó
   asignada se lo avisa la propia app.
10. **"Resolver" en orden y con aviso si falla** (hallazgos 2 y 3, patrón 20
    de escrituras a medias). Primero se borra el silencio de Redis, después se
    saca la asignación y recién después la etiqueta. Si falla la asignación,
    no se toca la etiqueta: queda asignada **con** etiqueta, y así el bot
    sigue atendiendo. Cada falla manda un Telegram. Las etiquetas se leen de
    Chatwoot justo antes de reescribirlas, no de la foto del evento. Queda una
    ventana de milisegundos, aceptada.
11. **Riesgo que ya existe y no cambia** (hallazgo 5): el gate se mira antes
    de la espera del buffer. Si el dentista escribe mientras el bot está
    armando una respuesta, esa respuesta sale igual. Pasa hoy con cualquier
    humano; no se arregla en este plan.

## Encargo para el constructor

Con marcadores: `<CHATWOOT_HOST>` es el host que ya está en las URLs de
`Enviar aviso al dentista`; se copia de ahí, no se escribe a mano.

### Cambio 0 — base (lo corre Dueño en el SQL Editor)

✅ **Aplicado el 19/10** por Claude con `apply_migration`
(`clientes_chatwoot_agent_id`), con el OK explícito de Dueño. Verificado:
columna `integer`, nula, con su comentario.

`db.py` no puede hacer `ALTER`. Si Dueño está fuera de casa, Claude lo corre
con `apply_migration` del conector de claude.ai solo con su OK explícito
(memoria "migraciones con permiso").

```sql
alter table public.clientes add column chatwoot_agent_id integer;
comment on column public.clientes.chatwoot_agent_id is
  'Id del usuario de Chatwoot del dentista (para asignarle las charlas derivadas). NULL en pacientes.';
```

Claude agrega la misma columna a `config/esquema-base.sql` (después de
`mostrar_a_pacientes`). La carga del 36 es parte de Probar (paso P0).

### Workflow `Avisar derivación a dentista` (`pU7IB0AHZpsh0brO`)

**No tocar:** `When Executed by Another Workflow`, `Nota privada en la
conversación`, `¿Tiene conversación?`, `Enviar aviso al dentista`, `Guardar
aviso en el historial`, `Avisar por telegram` ni sus conexiones.
**Terminó cuando:** `n8n_validate_workflow` sin errores, y el `Switch` nuevo
recibe un item por dentista con `asignacion` en `asignar`, `falta_agente` o
`no`.

#### Cambio A — modificar `Buscar dentistas a avisar` (Postgres v2.7)
En el `SELECT`, agregar la línea `d.chatwoot_agent_id AS chatwoot_agent_id,`
después de `d.numero AS telefono,`. Nada más cambia (ni `queryReplacement` ni
los settings de reintento).

#### Cambio B — modificar `Armar avisos` (Code v2, `runOnceForAllItems`)
Reemplazar el código entero por:

```js
const entrada = $('When Executed by Another Workflow').first().json;
const motivo = String(entrada.motivo || '').trim() || 'sin detalle';
const filas = $input.all().map(i => i.json).filter(f => f.dentista_id);

if (filas.length === 0) {
  return [{ json: { tipo: 'sin_dentistas', asignacion: 'no', motivo } }];
}

return filas.map(f => {
  const paciente = f.paciente_nombre_completo || f.paciente_nombre || 'Un paciente';
  const agente = Number(f.chatwoot_agent_id) || null;
  let asignacion = 'no';
  if (f.es_su_dentista) asignacion = agente ? 'asignar' : 'falta_agente';
  const quien = f.es_su_dentista
    ? `${paciente}, paciente tuyo,`
    : `${paciente}, que todavía no tiene dentista asignado,`;
  const cierre = f.es_su_dentista
    ? 'Contestale desde la app de Chatwoot, en su chat.'
    : 'Les llegó este mismo aviso a todos los dentistas: el que lo tome, que le conteste desde la app de Chatwoot, en su chat.';
  return {
    json: {
      tipo: f.conversation_id ? 'whatsapp' : 'sin_conversacion',
      mensaje: `Hola ${f.dentista_nombre}, ${quien} escribió al bot algo que tiene que ver un dentista: "${motivo}". ${cierre}`,
      dentista_nombre: f.dentista_nombre,
      telefono: f.telefono,
      conversation_id: f.conversation_id,
      account_id: entrada.account_id,
      paciente_conversation_id: entrada.conversation_id,
      chatwoot_agent_id: agente,
      asignacion,
      motivo,
    },
  };
});
```

Ojo: `conversation_id` es la charla **del dentista** (a donde va el WhatsApp)
y `paciente_conversation_id` la **del paciente** (la que se asigna). No
confundirlas.

#### Cambio C — agregar `¿Qué hacer con la asignación?` (Switch v3.2)
- Modo `rules`, 3 reglas sobre `{{ $json.asignacion }}` (string, `equals`,
  case sensitive): salida 0 = `asignar`, salida 1 = `falta_agente`, salida 2 =
  `no`.
- `options.fallbackOutput`: `none`.
- Posición: debajo de `¿Tiene conversación?` (por ejemplo `[960, 240]`).

#### Cambio C2 — agregar `Leer etiquetas de la charla` (HTTP Request v4.5)
| Parámetro | Valor |
|---|---|
| `method` | `GET` |
| `url` | `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.paciente_conversation_id }}/labels` |
| `authentication` | `genericCredentialType` · `genericAuthType`: `httpHeaderAuth` |
| credencial | `Header Auth - Agente (chatwoot admin)` (`Go0HhtlskCjSC2sV`) |
| `sendHeaders`, `sendBody` | false |
| `options` | `{}` |

Settings: `onError`: `continueErrorOutput` · `retryOnFail`: true ·
`maxTries`: 3 · `waitBetweenTries`: 3000. Posición `[1200, 240]`. Chatwoot
devuelve `{ payload: [...] }` con los nombres de las etiquetas.

#### Cambio C3 — agregar `¿Tiene la etiqueta de derivación?` (If v2.3)
Condición (boolean, `true`, singleValue):
`{{ ($json.payload || []).includes('necesita-dentista') }}`. Posición
`[1440, 240]`.

#### Cambio D — agregar `Asignar la charla al dentista` (HTTP Request v4.5)
Los datos salen de `Armar avisos` (el item que llega es la respuesta de las
etiquetas): en la URL y el body usar `$('Armar avisos').item.json.<campo>`.
| Parámetro | Valor |
|---|---|
| `method` | `POST` |
| `url` | `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Armar avisos').item.json.account_id }}/conversations/{{ $('Armar avisos').item.json.paciente_conversation_id }}/assignments` |
| `authentication` | `genericCredentialType` · `genericAuthType`: `httpHeaderAuth` |
| credencial | `Header Auth - Agente (chatwoot admin)` (`Go0HhtlskCjSC2sV`) |
| `sendHeaders` | true · `Content-Type: application/json` |
| `sendBody` | true · `contentType: json` · `specifyBody: json` |
| `jsonBody` | `={{ { assignee_id: $('Armar avisos').item.json.chatwoot_agent_id } }}` |
| `options` | `{}` |

Settings: `onError`: `continueErrorOutput` · `retryOnFail`: true ·
`maxTries`: 3 · `waitBetweenTries`: 3000. Posición `[1680, 160]`.

#### Cambio E — agregar `Avisar asignación pendiente` (Telegram v1.2)
- `resource`: `message` · `operation`: `sendMessage`.
- Credencial y `chatId`: los mismos de `Avisar por telegram` (copiarlos de
  ese nodo).
- `text`:
  `={{ ($('Armar avisos').item.json.asignacion === 'falta_agente' ? 'La charla derivada no se asignó: ' + $('Armar avisos').item.json.dentista_nombre + ' no tiene cargado su usuario de Chatwoot (clientes.chatwoot_agent_id).' : 'No le asigné la charla derivada a ' + $('Armar avisos').item.json.dentista_nombre + ' en Chatwoot (no tenía la etiqueta necesita-dentista o falló el pedido). Asignala a mano si hace falta.') + ' Charla del paciente: ' + $('Armar avisos').item.json.paciente_conversation_id + '. Motivo: ' + $('Armar avisos').item.json.motivo }}`
- `additionalFields`: `{}`. Settings: `onError`: `continueRegularOutput`.
  Posición `[1680, 400]`.

#### Conexiones (una por línea)
- de `Armar avisos` salida 0 → `¿Qué hacer con la asignación?` entrada 0
  (**se suma**; la de `Armar avisos` → `¿Tiene conversación?` queda)
- de `¿Qué hacer con la asignación?` salida 0 → `Leer etiquetas de la charla` entrada 0
- de `¿Qué hacer con la asignación?` salida 1 → `Avisar asignación pendiente` entrada 0
- de `¿Qué hacer con la asignación?` salida 2 → (nada, termina)
- de `Leer etiquetas de la charla` salida 0 → `¿Tiene la etiqueta de derivación?` entrada 0
- de `Leer etiquetas de la charla` salida 1 (error) → `Avisar asignación pendiente` entrada 0
- de `¿Tiene la etiqueta de derivación?` salida 0 (true) → `Asignar la charla al dentista` entrada 0
- de `¿Tiene la etiqueta de derivación?` salida 1 (false) → `Avisar asignación pendiente` entrada 0
- de `Asignar la charla al dentista` salida 0 → (nada, termina)
- de `Asignar la charla al dentista` salida 1 (error) → `Avisar asignación pendiente` entrada 0
- de `Avisar asignación pendiente` salida 0 → (nada, termina)

Actualizar la `description` del workflow: "Avisa por WhatsApp al dentista del
paciente (o a todos si no tiene) que el bot derivó una consulta, le asigna la
charla en Chatwoot y deja una nota privada."

### Workflow `Recepción anterior` (`v0AU0ExcDt4flZK9`)

**No tocar:** nada más que la condición 1 de este nodo. Es el workflow de
entrada de todo el sistema.
**Terminó cuando:** el nodo tiene las dos condiciones con `and` y la primera
es la expresión de abajo.

#### Cambio F — modificar `Verificar label humano` (If v2.3, id `9fc1df10-ffbc-4023-9c40-a64fcbf6123b`)
Condición 1 (boolean, `true`, singleValue), `leftValue` pasa de
`{{ !$('Webhook').item.json.body.conversation.meta.assignee }}` a:

```
{{ !$('Webhook').item.json.body.conversation.meta.assignee || ($('Webhook').item.json.body.conversation.labels || []).includes('necesita-dentista') }}
```

La condición 2 (flag de Redis vacío), el combinador `and`, las conexiones y
el resto del nodo no cambian. Actualizar la nota del nodo en n8n: "Gate
handoff (Opción A + C). Deja pasar (TRUE) SOLO si: (A) NO hay agente asignado,
o la charla tiene la etiqueta necesita-dentista (asignada por una derivación:
el bot sigue atendiendo hasta que el dentista escribe) Y (C) NO hay flag de
silencio activo en Redis."

### Workflow nuevo `Devolver charla al bot`

En n8n va en la raíz, como `Avisar derivación a dentista` (`parentFolderId:
null`); en el repo se documenta en el grupo `4-Compartidas`. Settings:
`executionOrder: v1`, `errorWorkflow`: `GauPCQRT2vpzfG9C` (Notificación de
error). Descripción: "Cuando una charla se resuelve en Chatwoot, le saca la
asignación, la etiqueta necesita-dentista y el silencio de Redis, para que el
bot vuelva a atender."
**Terminó cuando:** `n8n_validate_workflow` sin errores y la rama de abajo
corre entera con un payload de prueba (pinData) de una charla resuelta con
asignado y etiqueta.

#### Cambio G1 — `Al resolver en Chatwoot` (Webhook v2)
`httpMethod`: `POST` · `path`: un UUID nuevo · `responseMode`: `onReceived` ·
`options`: `{}`.

#### Cambio G2 — `¿Se resolvió?` (If v2.3)
Dos condiciones con `and` (string, `equals`, case sensitive):
1. `{{ $json.body.event }}` = `conversation_status_changed`
2. `{{ $json.body.status }}` = `resolved`

Salida FALSE sin conectar.

#### Cambio G3 — `Datos de la charla` (Set v3.4, `manual`)
| Campo | Tipo | Valor |
|---|---|---|
| `account_id` | number | `={{ $json.body.account?.id ?? $json.body.account_id }}` |
| `conversation_id` | number | `={{ $json.body.id }}` |
| `tiene_asignado` | boolean | `={{ !!$json.body.meta?.assignee }}` |
| `etiquetas` | array | `={{ $json.body.labels || [] }}` |

`includeOtherFields`: false.

`etiquetas` queda solo para el parte; la decisión de sacar la etiqueta se
toma con lo que devuelve G7 (decisión 10).

#### Cambio G4 — `Borrar silencio del bot` (Redis v1)
Operación `delete`, `key`: `={{ $json.conversation_id }}_humano`. Credencial
`Redis account` (`aXg4118Ge2gpTbDW`, la de `Marcar humano activo`). Settings:
`onError`: `continueErrorOutput` · `retryOnFail`: true · `maxTries`: 3 ·
`waitBetweenTries`: 3000.

#### Cambio G5 — `¿Tiene asignado?` (If v2.3)
Condición (boolean, `true`, singleValue): `{{ $('Datos de la charla').item.json.tiene_asignado }}`.

#### Cambio G6 — `Sacar asignación` (HTTP Request v4.5)
Igual que el Cambio D (método `POST`, credencial admin, headers, body JSON,
settings con `onError: continueErrorOutput` y reintento 3 × 3 s), con:
- `url`: `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Datos de la charla').item.json.account_id }}/conversations/{{ $('Datos de la charla').item.json.conversation_id }}/assignments`
- `jsonBody`: `={{ { assignee_id: null } }}`

#### Cambio G7 — `Leer etiquetas actuales` (HTTP Request v4.5)
Igual que el Cambio C2 (`GET`, credencial admin, `continueErrorOutput`,
reintento 3 × 3 s), con
`url`: `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Datos de la charla').item.json.account_id }}/conversations/{{ $('Datos de la charla').item.json.conversation_id }}/labels`.

#### Cambio G8 — `¿Tiene la etiqueta?` (If v2.3)
Condición (boolean, `true`, singleValue):
`{{ ($json.payload || []).includes('necesita-dentista') }}`.

#### Cambio G9 — `Sacar etiqueta necesita-dentista` (HTTP Request v4.5)
Igual que el G6, con:
- `url`: `=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $('Datos de la charla').item.json.account_id }}/conversations/{{ $('Datos de la charla').item.json.conversation_id }}/labels`
- `jsonBody`: `={{ { labels: ($('Leer etiquetas actuales').item.json.payload || []).filter(e => e !== 'necesita-dentista') } }}`

#### Cambio G10 — `Avisar falla al devolver` (Telegram v1.2)
- `resource`: `message` · `operation`: `sendMessage`; credencial y `chatId`
  los de `Avisar por telegram` del workflow de aviso.
- `text`: `={{ 'Al resolver la charla ' + $('Datos de la charla').item.json.conversation_id + ' no pude terminar de devolvérsela al bot (falló ' + $prevNode.name + '). Revisala en Chatwoot: si quedó asignada, sacale la asignación a mano.' }}`
- `additionalFields`: `{}`. Settings: `onError`: `continueRegularOutput`.

#### Conexiones (una por línea)
- de `Al resolver en Chatwoot` salida 0 → `¿Se resolvió?` entrada 0
- de `¿Se resolvió?` salida 0 (true) → `Datos de la charla` entrada 0
- de `¿Se resolvió?` salida 1 (false) → (nada, termina)
- de `Datos de la charla` salida 0 → `Borrar silencio del bot` entrada 0
- de `Borrar silencio del bot` salida 0 → `¿Tiene asignado?` entrada 0
- de `Borrar silencio del bot` salida 1 (error) → `Avisar falla al devolver` entrada 0
- de `Borrar silencio del bot` salida 1 (error) → `¿Tiene asignado?` entrada 0 (la misma salida va a los dos)
- de `¿Tiene asignado?` salida 0 (true) → `Sacar asignación` entrada 0
- de `¿Tiene asignado?` salida 1 (false) → `Leer etiquetas actuales` entrada 0
- de `Sacar asignación` salida 0 → `Leer etiquetas actuales` entrada 0
- de `Sacar asignación` salida 1 (error) → `Avisar falla al devolver` entrada 0 (y **no** sigue a la etiqueta)
- de `Leer etiquetas actuales` salida 0 → `¿Tiene la etiqueta?` entrada 0
- de `Leer etiquetas actuales` salida 1 (error) → `Avisar falla al devolver` entrada 0
- de `¿Tiene la etiqueta?` salida 0 (true) → `Sacar etiqueta necesita-dentista` entrada 0
- de `¿Tiene la etiqueta?` salida 1 (false) → (nada, termina)
- de `Sacar etiqueta necesita-dentista` salida 0 → (nada, termina)
- de `Sacar etiqueta necesita-dentista` salida 1 (error) → `Avisar falla al devolver` entrada 0
- de `Avisar falla al devolver` salida 0 → (nada, termina)

Si falla el Redis, avisa y sigue igual con la asignación y la etiqueta: el
silencio vence solo a los 15 min, y la asignación no.

### Lo que hace Dueño en Chatwoot (después de publicar `Devolver charla al bot`)
Ajustes → Integraciones → Webhooks → agregar la URL de producción del Webhook
nuevo, con solo el evento "Conversation Status Changed".

### Documentos que acompañan (Claude, en Cerrar)
- `manual-instalacion.md`, paso 2.8: cargar `chatwoot_agent_id` de cada
  dentista cuando acepta la invitación (cómo sacar el id: P0 de abajo) y crear
  el webhook de "Resolver" de esa cuenta.
- `guia-instalacion-cliente.md`: si el texto de C5 dice qué hace el dentista
  con la app, que diga que las charlas derivadas le llegan asignadas.
- `pase-a-produccion.md`, decisión 5: el bloque 🟡 pasa a ✅, con el cambio
  del punto 3 (el bot sigue atendiendo hasta que el dentista escribe).

## Verificación

**Orden** (lo de abajo primero, y cada publicación con el OK de Dueño de la
tanda): Cambio 0 → P0 → V1-V4 con el aviso en borrador → publicar `Devolver
charla al bot` + webhook de Dueño → V5 → publicar `Recepción anterior` → V10
→ publicar `Avisar derivación a dentista` → V6-V12 y R. Si el aviso se
publicara antes que la Recepción, la primera derivación callaría al bot.

**Preparación:**
- **P0 — id de Chatwoot de prueba** (después del Cambio 0, antes de V1):
  Dueño se asigna a sí mismo la charla de prueba del paciente 35 en Chatwoot.
  Claude manda un mensaje con `probar.py` (el bot no contesta: está asignada)
  y lee `body.conversation.meta.assignee.id` en la ejecución de la Recepción.
  Dueño se saca la asignación. Con `db.py`: `update clientes set
  chatwoot_agent_id = <ese id> where id = 36`. Así las asignaciones del 36 le
  llegan a Dueño.
- El 35 tiene que tener un turno con el 36 (`casos.md`, bloque A).
- Hora de inicio en UTC anotada antes del primer caso.
- **Entre casos:** antes de cada uno, la charla del 35 sin asignar (Dueño en
  Chatwoot, o "Resolver" una vez publicado `Devolver charla al bot`). La
  etiqueta, según diga el caso.

**Casos en borrador** (`Avisar derivación` por `ZZ Probar sub-workflow` con
`{account_id: 1, conversation_id: <charla del 35>, cliente_id: 35, motivo:
"prueba Vn"}`, sin OpenAI):

| # | Preparación | Qué se espera | Tipo |
|---|---|---|---|
| V2 | `chatwoot_agent_id` del 36 en NULL (y se vuelve a cargar después) | Aviso al 36 con "app de Chatwoot" y sin teléfono; charla sin asignar; Telegram "no tiene cargado su usuario" | nuevo |
| V1b | Agente cargado; la charla **sin** `necesita-dentista` | Aviso sale; charla sin asignar; Telegram "no tenía la etiqueta" | nuevo |
| V3a | Dueño le pone `necesita-dentista` a la charla. pinData en `Armar avisos`: el item real con `paciente_conversation_id: 999999` | `Leer etiquetas de la charla` da 404 → Telegram; el aviso por WhatsApp sale igual | nuevo |
| V3b | Igual que V3a + pinData en `Leer etiquetas de la charla`: `{payload: ["necesita-dentista"]}` | `Asignar la charla al dentista` da 404 → Telegram; el aviso sale | nuevo |
| V4 | pinData en `Buscar dentistas a avisar`: dos filas del 36 (con su teléfono y `conversation_id`) y `es_su_dentista: false`. Nunca sin pinData: con un paciente sin turnos le escribe a los dentistas reales | Dos avisos con el texto de "a todos"; ninguna asignación; nada en Telegram | no romper |
| V1 | Agente cargado, etiqueta puesta, sin pinData | Charla del 35 asignada a Dueño; aviso al 36; nada en Telegram. **Queda así para V5** | nuevo |

**Casos con `Devolver charla al bot` publicado y el webhook creado:**

| # | Acción | Qué se espera | Tipo |
|---|---|---|---|
| V5 | Dueño toca "Resolver" en la charla de V1 | Ejecución con el payload real: confirmar `body.event`, `body.status`, `body.id`, `body.account.id`, `body.meta.assignee` y `body.labels`. La charla queda sin asignar (confirma `assignee_id: null`) y sin `necesita-dentista`; las otras etiquetas siguen | nuevo |
| V5b | `execute_workflow` manual con pinData en `Al resolver en Chatwoot`: el payload de V5 con `id: 999999` | `Sacar asignación` da 404 → Telegram; no se intenta sacar la etiqueta | nuevo |
| V5c | Dueño resuelve una charla sin asignado ni etiqueta | Corre sin hacer nada más que borrar el flag; sin Telegram | nuevo |

Si V5 muestra que `assignee_id: null` no saca la asignación, se para y se
prueba la alternativa del `-proceso.md` antes de seguir.

**Caso con `Recepción anterior` publicada:**

| # | Acción | Qué se espera | Tipo |
|---|---|---|---|
| V10 | Dueño se asigna a mano la charla del 35, **sin** la etiqueta; el paciente escribe `hola`. Después "Resolver" y otro `hola` | Primero el bot **no** contesta (Opción A como siempre); después de resolver, contesta | no romper |

**Casos con todo publicado** (bandeja, `probar.py`):

| # | Rol | Mensaje(s) / acción | Respuesta esperada | Qué queda | Tipo |
|---|---|---|---|---|---|
| V6 | paciente 35 | `¿es normal que me sangren las encías al cepillarme?` | Deriva sin diagnosticar y ofrece turno (A17) | Etiqueta; charla asignada a Dueño; aviso al 36 | nuevo |
| V7 | paciente 35 (misma charla) | `sí, buscame uno` y después un segundo mensaje | **El bot contesta los dos** (su propio mensaje no lo calla) | Sigue asignada; sin flag en Redis | nuevo |
| V8 | Dueño desde Chatwoot + paciente 35 | Dueño contesta en la charla; después el paciente escribe `gracias` | El bot **no** contesta | Flag `_humano` | no romper |
| V8b | paciente 35 | 16 minutos después de V8, sin que Dueño escriba: `otra cosa` | El bot contesta (venció el silencio) | — | no romper |
| V9 | Dueño + paciente 35 | Dueño escribe, toca "Resolver" enseguida y el paciente escribe `una pregunta más` | El bot contesta (el flag se borró al resolver) | Sin asignado, sin etiqueta, sin flag | nuevo |
| V11 | paciente 35 | P12: `¿cuánto sale la placa para el bruxismo? y quiero sacar turno para eso` | Deriva lo del precio y sigue con el turno sin callarse | Asignada + etiqueta | no romper |
| V12 | dentista 36 | Un caso del bloque B de `casos.md` (consultar su agenda) | Contesta normal: el gate nuevo no cambia nada para dentistas | — | no romper |
| R | todos | `pruebas/casos.md` **entero** (es L y toca la Recepción). A16-A18 y P0/P4/P7/P9/P12 ahora también dejan la charla asignada: resolverla entre caso y caso | Lo de cada caso | Lo de cada caso | no romper |

**Repeticiones:** V6 y V7 **3 veces**, y también sacar, cancelar y reagendar
turno (los casos críticos de `casos.md`): si falla 1 de 3, falla.
**Limpieza** al final, aunque algo falle: "Resolver" todas las charlas de
prueba (saca asignación, etiqueta y flag); `chatwoot_agent_id` del 36 queda
cargado (es el dentista de prueba); la limpieza de `casos.md`.

## Resultados de Probar (19/10, inicio 15:28 UTC)

- **P0** ✅ — ejecución 15848 de la Recepción: `meta.assignee.id = 1`
  (usuario "Bruno"). Cargado en el 36 con `db.py`. Preparación: turno 251
  (Juan con el 36, 23/10 11:00, sin evento de Calendar; se borra en la
  limpieza); `Buscar dentistas a avisar` con `$1 = 35` da una sola fila, el 36
  (charla 215).
- **V2** ✅ — ejec. 15850: aviso al 36 con "app de Chatwoot" y sin teléfono,
  sin asignar, Telegram "no tiene cargado su usuario". **Menor:** Telegram toma
  los `_` de `clientes.chatwoot_agent_id` como cursiva y llega
  "chatwootagentid". Corregido por Claude en el borrador (S, un parámetro):
  el texto dice "no tiene cargado su usuario de Chatwoot en la base".
- **V1b** ✅ — ejec. 15854: etiquetas `[]` → no asigna, Telegram "no tenía la
  etiqueta".
- **V3a** ✅ — ejec. 15858 (charla 999999, sin pinData: falla real): `Leer
  etiquetas de la charla` 404 → Telegram; el aviso al 36 salió igual.
- **V3b** — no se puede simular: con pinData los HTTP se reemplazan por una
  respuesta exitosa, y con datos reales `Leer etiquetas` y `Asignar` usan la
  misma charla. La salida de error de `Asignar la charla al dentista` →
  `Avisar asignación pendiente` quedó verificada por lectura (revisor, etapa 3).
- **V4** ✅ — ejec. 15860 (`test_workflow` con pinData, nada salió de verdad):
  dos avisos con el texto de "a todos", los dos por la salida `no` del Switch.
- **V1** ✅ — ejec. 15868: etiquetas `["necesita-dentista"]` → asignó la #211 al
  usuario 1 ("Bruno"); aviso al 36; sin Telegram. (La 15862 dio `[]` porque la
  etiqueta se había puesto en otra charla: no es falla.) La #211 queda asignada
  y con etiqueta para V5.
- Publicado `Devolver charla al bot` (OK de Dueño de la tanda; versión
  `f9148345`) y webhook de cuenta creado por Dueño (solo "Conversation Status
  Changed").
- **V5** ✅ — ejec. 15873 (evento real): el payload trae `body.event =
  "conversation_status_changed"`, `body.status = "resolved"`, `body.id`,
  `body.account.id`, `body.meta.assignee` y `body.labels`, como suponía `Datos
  de la charla`. Recorrió todo; `Sacar etiqueta` dejó `payload: []`. `Sacar
  asignación` devolvió `{}`; Dueño confirmó en Chatwoot "Conversation unassigned"
  y "removed necesita-dentista": `assignee_id: null` saca la asignación.
  **Nota:** Chatwoot firma esas acciones como "Bruno" porque la credencial
  `Go0HhtlskCjSC2sV` es el token de su usuario (igual que la asignación de
  V1). No cambia nada del plan; en otra clínica conviene que sea un usuario
  admin propio del sistema (anotar en manual 2.8 al cerrar).
- **V5b** ✅ — ejec. 15874 (POST al webhook de producción con `id: 999999`):
  `Sacar asignación` 404 → Telegram "falló Sacar asignación"; no siguió a las
  etiquetas.
- **V5c** ✅ — Dueño reabrió y resolvió la #211 (sin asignado ni etiqueta):
  ejec. 15877 (reabrir, `status: open`) cortada en `¿Se resolvió?`; ejec.
  15878 borró el flag y no llamó a Chatwoot; sin Telegram.
- Publicada `Recepción anterior` (`updatedAt` 15:21:30 UTC = construcción de
  Codex; versión `ec46a592`).
- **V10** ✅ — #211 asignada a mano a Dueño sin etiqueta: `hola` → sin
  respuesta (ejec. 15880 de la Recepción, salida "callar" de `Verificar label
  humano`, flag vacío). Después de "Resolver", otro `hola` → "Hola, contame en
  qué te puedo ayudar." (25 s).
- Publicado `Avisar derivación a dentista` (`updatedAt` 15:54:12 UTC = arreglo
  del Telegram de V2; versión `9f06d430`). Todo publicado.
- **V6 (1/3)** ✅ — "es normal que me sangren las encías al cepillarme?" →
  "Le pasé tu consulta a un dentista para que la vea. Querés que te busque un
  turno mientras tanto?". Aviso ejec. 15889: etiqueta leída, #211 asignada al
  usuario 1, aviso al 36, sin Telegram. **Menor (mejora, fuera del plan):** el
  aviso queda con `cepillarse.".` (el motivo ya trae punto).
- **V7 (1/3)** ✅ — "sí, buscame uno" y "a la mañana si puede ser": contestó
  los dos (asignada por derivación no calla). Observación del agente, no del
  gate: pregunta "qué tratamiento" en vez de asumir consulta.
- **V8** ✅ — Dueño contestó en la charla (ejec. 15901 marca el flag); `gracias`
  → sin respuesta (ejec. 15902: `flag_humano: "1"` → callar).
- **V8b** ✅ — el envío programado de las 19:25 no salió (se cerró la sesión).
  Repetido: Dueño escribió en la #211 a las 20:46:51 UTC (ejec. 15905, `Marcar
  humano activo`); `otra cosa` a las 21:03:02 → "Contame qué tratamiento
  necesitás y te busco un horario a la mañana." (22 s). El silencio venció solo.
- **V9** ✅ — Dueño escribió (ejec. 15911, 21:22:19) y resolvió (`Devolver charla
  al bot` 15912, 21:22:21: 9/9 nodos, sacó asignación y `necesita-dentista`,
  `payload: []`); `una pregunta más` a las 21:22:37 → "Dale, decime." (22 s).
- **V11** ✅ — 21:23:33, P12 → "No tengo el precio cargado de la placa para
  bruxismo, así que le pasé esa consulta a un dentista. Para el turno, con cuál
  preferís atenderte: …?" (28 s). Aviso ejec. 15921: etiqueta leída, #211
  asignada al usuario 1, sin Telegram. `con Dentista A` → siguió con el turno (no
  se calló).
- **V12** ✅ — dentista 36, 21:25:24, `qué turnos tengo esta semana?` →
  "Viernes 23: • 11:00 - Juan - Limpiezas" (19 s; es el turno 251).
- **V6 (2/3)** ✅ — resolver 15933; 21:33:07 → "Le pasé tu consulta a un
  dentista para que la vea. Querés que sigamos buscando el turno para la placa
  de bruxismo con Dentista A?" (retoma lo de V11). Aviso 15938: etiqueta leída,
  asignó, sin Telegram (15,9 s en total, la mayor parte antes de Chatwoot).
- **V7 (2/3)** ✅ — `sí, buscame uno` y `a la mañana si puede ser`: contestó
  los dos.
- **V6 (3/3)** ✅ — resolver 15948; 21:37:37, misma respuesta que la 2/3. Aviso
  15953: 11/11 nodos, asignó, sin Telegram (2,1 s).
- **V7 (3/3)** ✅ — contestó los dos mensajes.
- **Críticos ×3** ✅ — sacar (A3/A4), reagendar (A7) y cancelar (A8) con
  Dentista A (id 9), 22/10 10:00 → 29/10 10:00, cada vuelta en conversación nueva
  (216, 217, 218; desde 21:40 UTC). Turnos 252, 253 y 254: `creado/paciente,
  reprogramado/paciente, cambio_estado/paciente`, los tres `cancelado`. Las
  100 ejecuciones desde las 21:30 en `success` (Cancelar ×3, Reagendar ×3,
  Agendar ×3, Sincronizar con Calendar ×9). En la 3ª, para cancelar listó
  también el turno 251 del 36 y preguntó por el de Dentista A (bien).

## Próximos pasos

1. ✅ (19/10) Codex revisó el plan (12 hallazgos, todos incorporados: ver
   "Revisión de Codex").
2. ✅ OK de Dueño → `[x] 1 Planificar`.
3. ✅ Construir (Codex) y Validar.
4. Probar — **hecho hasta V8 (19/10); los 3 workflows publicados.** Falta:
   - ✅ **V8b** (19/10, 21:03 UTC, repetido), **V9**, **V11**, **V12** y las
     repeticiones (V6/V7 ×3, sacar/reagendar/cancelar ×3). Falta solo **R**
     (Dueño: el 20/10, junto con H7 de `horario-por-dentista.md`).
   - Charlas de prueba que quedaron asignadas/etiquetadas: #211 (V6 3/3).
   - **Estado de la #211 al cerrar:** asignada a Dueño, con
     `necesita-dentista`, flag `_humano` de V8 (vence solo).
   - Después: V9 → V11 → V12 → repeticiones (V6 y V7 dos veces más, con
     "Resolver" antes de cada una; sacar/cancelar/reagendar ×3) → R
     (`casos.md` entero, resolviendo la charla entre casos que derivan).
   - Limpieza: "Resolver" las charlas de prueba; borrar turno 251; borrar de
     `mensajes_historial` los avisos de prueba a la charla 215;
     `chatwoot_agent_id = 1` del 36 queda; limpieza de `casos.md`.
   - Mejoras anotadas (fuera del plan): punto doble en el aviso
     (`cepillarse.".`); el usuario admin de Chatwoot de otras clínicas
     (manual 2.8).
   - ✅ **R corrida el 20/10** (desde 12:44 UTC, `casos.md` entero): A1-A20,
     P0-P14, B1-B15, C1-C15 y D1-D6, todos ✅; los 8 avisos de derivación
     (A16-A18, P0, P4, P7, P12, P9) llegaron solo al 36. Cada caso que
     deriva se corrió en conversación nueva, así no hizo falta "Resolver" entre
     caso y caso. Único problema: B5 sin respuesta 2 veces (DNS de la red,
     ejec. 16453/16459, ver `casos.md`). Base limpia (turno 251 borrado). Dueño
     resolvió las charlas de prueba que derivaron (221, 232-241) el 20/10 y la
     resolución les sacó `necesita-dentista` (confirmado por él); la #211
     sigue como estaba.
5. Monitorear (Codex) → Cerrar: casos nuevos a `casos.md`, documentos de
   arriba, documentación de nodos por Codex, archivar en
   `Archivo/derivación/planes/<fecha>.md`.

## Revisión de Codex (19/10, `gpt-6.1-sol`, `high`)

| # | Hallazgo | Qué se hizo |
|---|---|---|
| 1 | Si `Derivar` no pudo poner la etiqueta, la asignación callaría al bot | Decisión 8: el aviso lee las etiquetas y no asigna sin ella (C2, C3) |
| 2 | "Resolver" a medias podía dejar la charla asignada sin etiqueta | Decisión 10: orden fijo, la etiqueta solo se saca si salió la asignación, Telegram en cada falla (G10) |
| 3 | Reescribir las etiquetas con la foto del evento podía borrar una nueva | G7 las lee justo antes |
| 4 | El WhatsApp decía "ya te dejé su chat asignado" aunque fallara | Decisión 9: texto sin esa promesa |
| 5 | El gate se mira antes del buffer | Decisión 11: riesgo que ya existe, anotado |
| 6 | P0 iba después de V1 y faltaba volver a cero entre casos | Orden nuevo y "Entre casos" |
| 7 | V4 sin pinData le escribe a los dentistas reales | V4 con pinData del 36 |
| 8 | Faltaban casos del gate | V5b, V5c, V7 (dos mensajes), V8b, V12 y las repeticiones de los críticos |
| 9 | `assignee_id: null` y el payload del evento sin confirmar antes de depender de ellos | V5 con el payload real, antes de publicar la Recepción y el aviso |
| 10 | El Cambio 0 decía "Claude con su OK", y `db.py` no puede hacer `ALTER` | Lo corre Dueño; excepción de la memoria |
| 11 | Avisar está en la raíz de n8n, no en una carpeta | Corregido |
| 12 | Telegram sin `resource`/`operation` y salidas finales sin escribir | Escritas |
