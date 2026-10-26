> **Tamaño:** M · **Construye:** Codex (la prueba suelta `ZZ` la arma Claude) · **Etapa actual:** 4. Probar; paso B PUBLICADO 25/10 (R5-R5c y R6 ✅); paso A publicado 23/10 18:52 UTC (R1-R3 ✅ con las claves reales; R4 sin OpenAI ✅ 25/10; falta lo de R4 con bot y R4b, con crédito) (respaldos `respaldos-n8n/<id>-2026-10-23-1546.json`)
> - [x] 1 Planificar (OK Dueño 2026-10-22)
> - [x] 2 Construir (paso A, Codex, 23/10) · [x] 3 Validar (vuelta 1, Sonnet: coincide) · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Recepción anterior` (`v0AU0ExcDt4flZK9`, updatedAt al planificar: 2026-10-19T15:21:30.383Z) · `Devolver charla al bot` (`bT36b1QCEpSZhNfr`, updatedAt al planificar: 2026-10-19T15:22:15.404Z)

# Firma del webhook de entrada (riesgo 4 de seguridad)

## Contexto

Las dos puertas por donde Chatwoot le habla a n8n están abiertas: cualquiera
que tenga la dirección puede mandar un mensaje armado a mano.
- `Recepción anterior`: el atacante escribe "soy el paciente X, cancelá mi
  turno" con el teléfono de X y el bot lo trata como si fuera X. También puede
  gastar OpenAI a voluntad.
- `Devolver charla al bot`: con un pedido falso, el atacante le saca la
  charla al dentista que la estaba atendiendo.

Es el riesgo 4 de `defensa-de-seguridad.md` (`## Tabla de riesgo ×
probabilidad`) y el primero de la etapa B. El diseño de base estaba en
`pase-a-produccion.md`, `### 8. Seguridad`. Este plan lo baja a nodos con lo
que se comprobó el 22/10 (detalle en `firma-webhook-entrada-proceso.md`):

- **Chatwoot ya firma todo lo que nos manda.** Las 1.756 ejecuciones
  guardadas de `Recepción anterior` y las 25 de `Devolver charla al bot`
  traen `x-chatwoot-signature` y `x-chatwoot-timestamp`. Eso incluye las dos
  bandejas: la de pruebas y la de WhatsApp. Solo hay una sin firma, un
  `curl` de una prueba nuestra del 20/10. La versión instalada (4.18.0) firma
  desde la 4.13.0. El problema del issue `chatwoot/chatwoot#13809` era de
  marzo, con versiones anteriores.
- **Cómo firma** (código de Chatwoot, `lib/webhooks/trigger.rb`): `sha256=`
  + HMAC-SHA256 en hexadecimal, con la clave secreta del webhook, sobre
  `"{x-chatwoot-timestamp}.{cuerpo crudo}"`. El timestamp es la hora en
  segundos, y la firma se recalcula en cada reintento.
- Cada mensaje llega una sola vez (400 ids distintos en 400 ejecuciones) y
  `Recepción anterior` solo recibe `message_created`. Eso indica una sola
  fuente por workflow y, por lo tanto, **una clave por workflow**. Falta
  confirmar en el panel cuál es (decisión 6).

## Alcance

**Entra:**
- Comprobar la firma al principio de los dos workflows y descartar lo que no
  venga de Chatwoot.
- Un aviso por Telegram, como máximo uno por hora, si llega algo sin firma
  válida.
- Una prueba suelta de la lógica (`ZZ Probar firma webhook`) con una clave
  de prueba.
- La salida en dos pasos: primero "solo mirar" y después "bloquear".

**No entra:**
- Descartar mensajes repetidos (decisión 2 de `lecciones-agentkit.md`). Va
  después y puede usar el header `x-chatwoot-delivery`.
- Límite de mensajes por remitente (riesgo 7).
- Los webhooks de workflows viejos o inactivos (riesgo 12).

## Decisiones (con el porqué)

### 1. Firma de Chatwoot, no una clave en la dirección ni un header fijo

Se comprueba la firma que Chatwoot ya manda.
- Las alternativas eran un `?token=` en la dirección o autenticación por
  header en el nodo Webhook. Las dos se apoyan en un secreto que viaja en cada
  pedido y queda escrito en la configuración de Chatwoot: si se filtra una vez,
  sirve para siempre.
- La firma nunca viaja, y además ata el cuerpo y la hora. Un mensaje copiado y
  modificado no pasa, y uno viejo tampoco.
- Además, Chatwoot no deja agregar headers propios a sus webhooks.

### 2. La clave secreta va en una credencial "Crypto" de n8n, no en el workflow

El nodo `Crypto` (v2), acción `Hmac`, lee la clave de una credencial de tipo
Crypto (campo **Hmac Secret**).
- Así la clave no queda escrita en el JSON del workflow. Ese JSON se exporta
  (`scripts/exportar_workflows.py`, respaldos) y nunca tiene que llevar
  secretos.
- No hace falta tocar variables de entorno de n8n. Hacer el HMAC dentro del
  Code obligaba a sumar `NODE_FUNCTION_ALLOW_BUILTIN=crypto`, y guardar la
  clave en el entorno obligaba a abrir `$env`, que expone todo el entorno a
  cualquier expresión.
- Es una credencial por workflow: `Firma Chatwoot - Recepción` y `Firma
  Chatwoot - Devolver charla`. La carga Dueño en la pantalla de n8n y la clave
  no pasa nunca por el chat.

### 3. Cuerpo crudo del Webhook y hora con 5 minutos de margen

- Se prende la opción **Raw Body** del Webhook. La firma es sobre los bytes
  exactos que mandó Chatwoot. Rearmarlos desde el JSON ya leído no sirve,
  porque Ruby y JavaScript escriben distinto los decimales y algunos
  caracteres, y la firma no coincidiría.
- Se rechaza lo que tenga más de 5 minutos de diferencia con la hora de n8n,
  para los dos lados. Chatwoot firma justo al mandar (también en los
  reintentos), y Chatwoot y n8n están en el mismo servidor, así que 5 minutos
  sobran.
- La comparación es con un `If` común, no con una comparación de tiempo
  constante. Medir diferencias de microsegundos a través de internet, Traefik
  y n8n no es un ataque práctico, y un nodo más no lo vale.

### 4. Si la firma falla: se corta y avisa una vez por hora

- La rama `false` cuenta en Redis (`firma_invalida_<workflow>_<AAAAMMDDHH>`,
  1 h). Solo con el primero de la hora manda un Telegram, con el mismo
  patrón de `Incrementar tope` / `¿Recién pasó?` / `Aviso tope`.
- El aviso sirve para dos cosas: detectar un ataque y, sobre todo, detectar
  que **la clave dejó de coincidir**. Pasa si alguien recrea el webhook en
  Chatwoot, y ahí el bot queda sordo sin que nadie se entere.
- Que sea uno por hora evita que alguien llene el Telegram de Dueño
  mandando basura.
- El aviso no lleva nada del cuerpo: puede ser texto de un atacante.

### 5. Salida en dos pasos: "solo mirar" y después "bloquear"

- **Paso A, solo mirar:** se publica con la rama `false` conectada **también**
  a lo que sigue. Avisa pero no corta.
- **Paso B, bloquear:** se saca esa conexión. Es un cambio de una línea (S),
  con su OK.
- **Por qué:** si la clave cargada no es la que usa Chatwoot, el paso A lo
  muestra con un Telegram y el bot sigue contestando. Sin este paso, el bot
  dejaría de contestarle a todos. Se pasa al B cuando hay eventos reales
  firmados sin ningún aviso (casos R2 y R3 de abajo, más la sentada de la
  bandeja de los temas 50/54 si se da antes).

### 6. Qué clave de Chatwoot va en cada credencial (lo confirma Dueño)

Chatwoot 4.18 firma con una clave propia en tres lugares: los webhooks de la
cuenta (Configuración → Integraciones → Webhooks), los bots (Configuración →
Bots) y la "URL del webhook" de las bandejas de tipo API. Para cada dirección
de n8n, Dueño busca **cuál de esos lugares la tiene cargada**:
- `Recepción anterior`: termina en `93cec9c5-…`. En Bots está "Recepción
  anterior Bot" con esa dirección. Mirar también Integraciones → Webhooks.
- `Devolver charla al bot`: termina en `d8b3c24f-…`.

Después copia la clave que muestra esa pantalla a la credencial de n8n.
- **Si la misma dirección aparece en dos lugares,** frenar y avisar. Los
  datos dicen que no, porque no hay mensajes repetidos.
- **Si la pantalla no muestra la clave,** frenar también: hay que ver de
  dónde sacarla antes de construir.

### 7. La lógica se prueba primero suelta, con una clave de prueba

- Claude no puede ver la clave real, así que no puede armar pedidos firmados
  a mano contra los workflows reales.
- `ZZ Probar firma webhook` tiene los mismos nodos, con una credencial de
  prueba (`ZZ firma prueba`) que Claude sí conoce. Contesta el resultado en
  la misma respuesta HTTP.
- Ahí se prueban todos los casos con `curl` firmado: válido, sin firma, firma
  falsa, hora vieja, cuerpo cambiado y tildes. Recién después se toca lo real.
- También confirma dos cosas que la documentación no asegura:
  - que con Raw Body el Webhook sigue entregando `body` ya leído (los 38
    nodos de abajo lo usan);
  - que el Code puede leer el cuerpo crudo con `getBinaryDataBuffer`.
- Si alguna de las dos falla, se ajusta el encargo antes de que Codex
  construya.

## Encargo para el constructor

**Workflows:** `Recepción anterior` (`v0AU0ExcDt4flZK9`) y `Devolver charla
al bot` (`bT36b1QCEpSZhNfr`). Los mismos 6 nodos nuevos en cada uno; cambian
los nombres de la credencial y de la clave de Redis.

**No tocar:** ningún nodo existente salvo el Webhook (solo la opción Raw Body)
y las conexiones que se listan. Ni los paths, ni el modo de respuesta de los
Webhooks, ni `Mensaje Creado`, ni `¿Se resolvió?` ni nada de lo que sigue.

**Terminó cuando:** `get_workflow_details` de cada borrador muestra los 6
nodos con estos parámetros y estas conexiones, el Webhook con
`rawBody: true` y los dos workflows **sin publicar**. Codex no tiene
validador por id. `n8n_validate_workflow` lo corre Claude en la etapa 3.

### Cambio 1 — modificar `Webhook` / `Al resolver en Chatwoot` (`n8n-nodes-base.webhook`)
| Parámetro | Valor |
|---|---|
| `options.rawBody` | `true` |
| todo lo demás | igual que hoy |

### Cambio 2 — agregar `Preparar firma` (`n8n-nodes-base.code`, v2)
| Parámetro | Valor |
|---|---|
| `mode` | `runOnceForEachItem` |
| `language` | JavaScript |
| `jsCode` | el de abajo, igual en los dos workflows |
Settings: `alwaysOutputData`: false · `onError`: `stopWorkflow`

```js
// Arma lo que firma Chatwoot: "{timestamp}.{cuerpo crudo}" (lib/webhooks/trigger.rb).
// El HMAC lo calcula el nodo siguiente con la credencial; acá no hay secretos.
const h = $json.headers || {};
const recibida = String(h['x-chatwoot-signature'] || '');
const ts = String(h['x-chatwoot-timestamp'] || '');

let crudo = '';
if ($input.item.binary && $input.item.binary.data) {
  const buf = await this.helpers.getBinaryDataBuffer($itemIndex, 'data');
  crudo = buf.toString('utf8');
}

// Margen de 5 minutos para los dos lados.
const ahora = Math.floor(Date.now() / 1000);
const horaOk = /^\d+$/.test(ts) && Math.abs(ahora - Number(ts)) <= 300;

let motivo = '';
if (!recibida || !ts) motivo = 'sin firma';
else if (!horaOk) motivo = 'hora fuera de margen';
else if (!crudo) motivo = 'sin cuerpo';

// Sin binary a la salida: el cuerpo crudo no sigue viajando por el flujo.
return {
  json: { ...$json, firma: { recibida, a_firmar: ts + '.' + crudo, motivo } },
};
```

### Cambio 3 — agregar `Calcular firma` (`n8n-nodes-base.crypto`, v2)
| Parámetro | Valor |
|---|---|
| `action` | `hmac` |
| `binaryData` | `false` |
| `type` | `SHA256` |
| `value` | `={{ $json.firma.a_firmar }}` |
| `dataPropertyName` | `firma_calculada` |
| `encoding` | `hex` |
| credencial `crypto` | Recepción: `Firma Chatwoot - Recepción` · Devolver: `Firma Chatwoot - Devolver charla` (las crea Dueño antes; si no existen, frenar y avisar) |
Settings: `onError`: `stopWorkflow`

### Cambio 4 — agregar `¿Firma válida?` (`n8n-nodes-base.if`, v2.3)
Condiciones con `and`, `typeValidation: strict`:
1. `={{ $json.firma.motivo }}` → string `is empty`
2. `={{ 'sha256=' + $json.firma_calculada }}` → string `equals` →
   `={{ $json.firma.recibida }}`

### Cambio 5 — agregar `Contar firma inválida` (`n8n-nodes-base.redis`, v1)
| Parámetro | Valor |
|---|---|
| `operation` | `incr` |
| `key` | Recepción: `=firma_invalida_recepcion_{{ $now.toFormat('yyyyMMddHH') }}` · Devolver: `=firma_invalida_devolver_{{ $now.toFormat('yyyyMMddHH') }}` |
| `expire` | `true` |
| `ttl` | `3600` |
| credencial | `Redis account` (la misma de los otros nodos Redis) |
Settings: `onError`: `continueRegularOutput`

### Cambio 6 — agregar `¿Primera de la hora?` (`n8n-nodes-base.if`, v2.3)
Condición: `={{ $json.error ? 1 : Number(Object.values($json)[0]) }}` →
number `equals` → `1`.
- Lee el resultado del `incr` igual que `¿Recién pasó?`, con dos guardas
  (patrones 4 y 28 de `auditoria nocturna/patrones.md`). Si Redis falla,
  `continueRegularOutput` deja `{ error }` y la expresión da 1: se avisa
  igual, porque Redis caído también merece aviso. El `Number()` evita
  comparar texto con un número.

Settings: `onError`: `continueRegularOutput`. Salida 1 (false): sin conectar
(fin, a propósito).

### Cambio 7 — agregar `Avisar firma inválida` (`n8n-nodes-base.telegram`, v1.2)
| Parámetro | Valor |
|---|---|
| `chatId` | el mismo de `Aviso tope` (Recepción) / `Avisar falla al devolver` (Devolver) |
| `text` | la expresión de abajo, tal cual |
| `additionalFields` | `{}` |
| credencial | `Aviso de errores` |
Settings: `onError`: `continueRegularOutput`

```
={{ '⚠️ Llegó a "' + $workflow.name + '" un pedido que no viene firmado por Chatwoot (' + ($('Preparar firma').item.json.firma.motivo || 'firma distinta') + '). Si todavía está en "solo mirar", el pedido siguió de largo; si ya bloquea, no pasó. Si el bot dejó de contestar, la clave de la credencial de firma no coincide con la de Chatwoot. Este aviso sale una vez por hora.' }}
```

Salida del Telegram: sin conectar (fin).

### Conexiones (una por línea), en los dos workflows
- **sacar**: de `Webhook` salida 0 → `Mensaje Creado` (en Devolver: de `Al
  resolver en Chatwoot` salida 0 → `¿Se resolvió?`)
- de `Webhook` (`Al resolver en Chatwoot`) salida 0 → `Preparar firma` entrada 0
- de `Preparar firma` salida 0 → `Calcular firma` entrada 0
- de `Calcular firma` salida 0 → `¿Firma válida?` entrada 0
- de `¿Firma válida?` salida 0 (true) → `Mensaje Creado` (`¿Se resolvió?`) entrada 0
- de `¿Firma válida?` salida 1 (false) → `Contar firma inválida` entrada 0
- **solo paso A, "solo mirar":** de `¿Firma válida?` salida 1 (false) →
  `Mensaje Creado` (`¿Se resolvió?`) entrada 0
- de `Contar firma inválida` salida 0 → `¿Primera de la hora?` entrada 0
- de `¿Primera de la hora?` salida 0 (true) → `Avisar firma inválida` entrada 0

**Posiciones (deciden el orden en el paso A):**
- Con `executionOrder: v1`, de dos ramas que salen de la misma salida corre
  primero la que está **más arriba** en el lienzo (memoria "ramas paralelas
  por posición").
- Por eso `Contar firma inválida`, `¿Primera de la hora?` y `Avisar firma
  inválida` van **más arriba** (y menor) que `Mensaje Creado` / `¿Se
  resolvió?`. Así el aviso corre primero y, como sus 3 nodos no pueden cortar
  la ejecución (guardas y `continueRegularOutput`), después siempre sigue la
  rama normal.
- Al revés no sirve: si el aviso fuera segundo, una falla de abajo (por
  ejemplo, OpenAI sin crédito) cortaría la ejecución antes del aviso.
- `Preparar firma`, `Calcular firma` y `¿Firma válida?` van en fila entre
  el Webhook y el primer `If`. En `Recepción anterior`, el Webhook se corre a
  la izquierda; el resto queda donde está.

**Paso B, "bloquear" (después, con OK):** sacar la conexión marcada "solo
paso A" en los dos workflows. Cambia conexiones en dos workflows, así que es
**M** por la definición de AGENTS.md: construye Codex y valida el revisor,
aunque sean dos líneas.

## Próximos pasos

1. ✅ Revisión del plan por Codex (22/10, `-proceso.md`).
2. ✅ OK de Dueño (22/10). El desarrollo arranca el 23/10.
3. ✅ (23/10) **Dueño, en la pantalla de n8n:** crear la credencial Crypto `ZZ firma
   prueba` con el Hmac Secret de prueba que le pasa Claude. No es una clave
   real; solo sirve para la `ZZ`. Claude la genera en el momento
   (`python -c "import secrets; print(secrets.token_hex(32))"`) y la guarda
   en `config/pruebas.local.json` (`firma_zz_secret`), que está fuera de git.
4. ✅ (23/10, Z1-Z13; ver `## Resultado de la prueba suelta`) **Claude:** crear `ZZ Probar firma webhook` con `create_workflow_from_code`:
   - Webhook con Raw Body y `responseMode: responseNode`.
   - Los cambios 2 a 7 tal cual, con la credencial `ZZ firma prueba` y la
     clave de Redis `firma_invalida_zz_<AAAAMMDDHH>`.
   - Dos `Respond to Webhook`, en las dos salidas de `¿Firma válida?`:
     - true → `Pasa`: `{ pasa: true, motivo: "", event: $json.body.event }`;
     - false → `Rechaza`: `{ pasa: false, motivo: $json.firma.motivo ||
       "firma distinta", event: $json.body.event }`.
   - `Rechaza` va **más arriba** que `Contar firma inválida`, para que
     conteste antes de la cadena del aviso.

   Publicarla con OK de Dueño, correr Z1-Z13 y, si algo de la decisión 7
   falla, ajustar el encargo.
   - **Script de los pedidos** (en el scratchpad, no en el repo): lee la
     clave de `config/pruebas.local.json`, arma el cuerpo como bytes (UTF-8,
     `json.dumps(..., ensure_ascii=False, separators=(',', ':'))`), firma
     `f"{ts}.".encode() + cuerpo` con `hmac.new(clave, msg, 'sha256').hexdigest()`,
     manda `POST` con `Content-Type: application/json`,
     `X-Chatwoot-Timestamp`, `X-Chatwoot-Signature: sha256=<hex>` y
     `X-Chatwoot-Delivery`, y muestra la respuesta. Cada caso Z cambia un
     solo dato (hora, clave, cuerpo, header).
   - **Cuerpo de Z1:** la forma del `message_created` de la ejecución 18184,
     con los datos de prueba (Dentista Prueba, número falso de la bandeja de
     pruebas). No se usa ningún mensaje de paciente real.
   - Al terminar: despublicar la `ZZ` (se borra en la etapa 7).
5. ✅ (23/10) Las dos claves salen de **Integraciones → Webhooks** (el "Recepción anterior Bot" de Bots no está conectado a ninguna bandeja: no manda nada). Credenciales `Firma Chatwoot - Recepción` (`LSvcoBkWWEryt73s`) y `Firma Chatwoot - Devolver charla` (`eptuKxzIs4jSwGB9`). Era: **Dueño:** ubicar las dos claves (decisión 6) y crear las credenciales
   `Firma Chatwoot - Recepción` y `Firma Chatwoot - Devolver charla`.
6. ✅ (23/10) Etapa 2: aviso de tanda abierta (los dos workflows), comparar `updatedAt`,
   respaldo, y Codex construye en borrador el paso A.
7. Etapas 3 y 4: ✅ (23/10) validar, publicar el paso A con OK y casos R1-R3. ✅ (25/10) R4 sin OpenAI: V1, V5, V5c, V8 y la 1ª mitad de V10 (`### R4 sin OpenAI`). ✅ (25/10, 22:03-22:23 UTC) R4b por la bandeja: `¿Firma válida?` por la rama true con `motivo` vacío en paciente (ejec. 18567) y dentista (18593), dentro de la sentada de los temas 50/54; con eso se cumple la decisión 5 y **el paso B ya se puede construir**. **Dueño (25/10): lo que sigue con crédito pasa a la prueba general** (`pruebas/casos.md`, `## Prueba general pendiente`), incluido el audio de Dueño de R4b. **Sigue, con crédito (junto con la sentada de los temas 50/54):** V6, V7, V8b, V9, 2ª mitad de V10, V11, V12 y R4b. El script de los pedidos firmados se perdió con el scratchpad: si hace falta para R5b, se rearma con la receta del paso 4. Pasar al
   B (Codex construye, revisor valida, OK) cuando se cumpla lo de la decisión
   5. Casos R5-R6 y la regresión de `casos.md`.
8. Etapa 7: notas de los nodos nuevos en `nodos/`, `index/` de los dos
   workflows (cambian las conexiones), fila de `node-list-sistema.md`, dos credenciales en
   `config/credenciales-plantilla.json`, el paso "copiar la clave de firma de
   cada webhook" en `manual-instalacion.md`, riesgo 4 ✅ en
   `defensa-de-seguridad.md` y la fila 1 de `lecciones-agentkit.md`. Borrar
   la `ZZ` y su credencial.

## Verificación

**Suelta (`ZZ Probar firma webhook`, clave de prueba, `curl` desde la PC con
un script que firma igual que Chatwoot).** Antes de Z2, anotar la hora: el
aviso es "uno por hora", y si Z2 cae en una hora que ya tuvo aviso, esperar a
la siguiente.

| # | Pedido | Resultado esperado | Tipo |
|---|---|---|---|
| Z1 | cuerpo de un `message_created` real (anonimizado), firma y hora correctas | `pasa: true`, `event` leído del `body` (Raw Body no rompe `body`) | nuevo |
| Z2 | sin headers de firma, primero de una hora | `pasa: false`, `sin firma`; llega 1 Telegram | nuevo |
| Z3 | firma de otro cuerpo, en la misma hora que Z2 | `pasa: false`, `firma distinta`; **no** llega otro Telegram | nuevo |
| Z4 | firma válida con hora de hace 301 s | `pasa: false`, `hora fuera de margen` | nuevo |
| Z4b | firma válida con hora de hace 299 s | `pasa: true` | nuevo |
| Z5 | firma válida con hora de dentro de 301 s | `pasa: false`, `hora fuera de margen` | nuevo |
| Z6 | firma válida, y después se cambia un carácter del cuerpo | `pasa: false` | nuevo |
| Z7 | cuerpo con tildes, ñ y emoji, firmado | `pasa: true` | nuevo |
| Z8 | firmado con otra clave | `pasa: false` | nuevo |
| Z9 | timestamp `"abc"` con firma cualquiera | `pasa: false`, `hora fuera de margen` | nuevo |
| Z10 | cuerpo vacío, headers de firma presentes | `pasa: false` (`sin cuerpo` o error controlado, nunca `pasa: true`) | nuevo |
| Z11 | firma sin el prefijo `sha256=` (solo el hex correcto) | `pasa: false` | nuevo |
| Z12 | primer pedido inválido de una hora nueva (después de Z3) | 1 Telegram nuevo | nuevo |
| Z13 | Redis caído | no se fuerza a propósito: la guarda del cambio 6 se revisa leyendo, en la etapa 3 | (lectura) |

**Real, paso A (publicado, "solo mirar").** Antes, anotar la hora y elegir
una hora sin avisos previos para R1.

| # | Qué | Esperado | Tipo |
|---|---|---|---|
| R1 | `curl` sin firma a cada webhook, con cuerpo `{"event":"prueba_firma"}` | `¿Firma válida?` false → corre primero la cadena del aviso (1 Telegram por workflow) → después sigue y corta en `Mensaje Creado` / `¿Se resolvió?` (el evento no coincide); nada en la base ni en Redis salvo el contador | nuevo |
| R2 | mensaje saliente por la API de Chatwoot en la charla de prueba del 36 (no usa OpenAI) | `¿Firma válida?` true, sin Telegram; `¿Es agente humano?` → `Marcar humano activo` como hoy | nuevo |
| R3 | resolver en Chatwoot una charla de prueba asignada y con `necesita-dentista` | `Devolver charla al bot`: firma true, sin Telegram; queda sin asignado, sin la etiqueta y sin `<conv>_humano` en Redis | nuevo |
| R4 | casos V1-V10 de `Archivo/derivación/planes/2026-10-20.md`, `## Verificación` (asignación, silencio cuando escribe un humano, "Resolver" devuelve la charla, asignada a mano sin etiqueta calla al bot, resolver conserva las otras etiquetas, resolver sin asignado ni etiqueta) | igual que el 20/10, con `¿Firma válida?` true en cada ejecución | no romper |
| R4b | (con crédito) un mensaje de paciente y uno de dentista por la bandeja, más un audio de Dueño por WhatsApp | firma true en las dos bandejas; el bot contesta igual que antes | no romper |

**Real, paso B (bloqueando):**

| # | Qué | Esperado | Tipo |
|---|---|---|---|
| R5 | R1 otra vez, en la misma hora que R1 | corta en `¿Firma válida?`; no llega a `Mensaje Creado` / `¿Se resolvió?`; sin otro Telegram | nuevo |
| R5b | `curl` con firma inventada y un `message_created` **completo** (copia anonimizada de uno real del 35, bandeja de pruebas) | corta en `¿Firma válida?`: nada en el buffer de Redis, ni Cerebro, ni `mensajes_historial` | nuevo |
| R5c | `curl` con firma inventada y un `conversation_status_changed` `resolved` completo de una charla de prueba asignada | corta: la charla sigue asignada y con sus etiquetas | nuevo |
| R6 | R2 y R3 otra vez | pasan igual | no romper |

**Regresión de `pruebas/casos.md` (requisito para cerrar la etapa 4):**
`casos.md` entero por la bandeja, con los críticos (sacar, cancelar y
reagendar) 2-3 veces, como pide AGENTS.md para M. Hace falta crédito de
OpenAI.
- Se puede compartir con la sentada pendiente de los temas 50/54, porque todo
  pasa por `Recepción anterior`. Los resultados se anotan **también acá**,
  con la hora de inicio, y en cada ejecución se mira que `¿Firma válida?`
  haya dado true.
- Si el paso B ya está publicado, la sentada vale como regresión de los dos
  pasos. Si no, se repite R6 después del B.

## Construcción del paso A (23/10, Codex)

Cambios 1-7, conexiones y posiciones en los borradores de los dos workflows,
con la conexión "solo paso A". `validate_workflow` de Codex: Recepción 44
nodos, Devolver 16, sin errores. Sin publicar.

### Decisiones fuera del encargo

- Coordenadas exactas de los nodos nuevos — el plan da el orden y las
  posiciones relativas, no coordenadas. En Devolver quedaron entre el Webhook
  y el primer `If` sin mover nodos existentes; las cadenas del aviso, por
  encima de la rama normal.

### Paso A publicado (23/10, 18:52 UTC, OK de Dueño)

Inicio de Probar: 18:52 UTC. Para volver atrás:
`respaldos-n8n/<id>-2026-10-23-1546.json` o `restore_workflow_version`.

| # | Resultado | ✅/❌ |
|---|---|---|
| R1 | `curl` sin firma a los dos webhooks: `sin firma`, 1 Telegram por workflow (claves `…recepcion_2026102314` y `…devolver_2026102314` = 1), después siguió y cortó en `Mensaje Creado` / `¿Se resolvió?` (ejecuciones 18331 y 18332) | ✅ |
| R2 | 19:05 UTC, mensaje de agente de Dueño en la charla 355 (Pruebas Claude): firma calculada = recibida, `¿Firma válida?` true, sin Telegram; `¿Es agente humano?` → `Marcar humano activo` como siempre (ejecución 18336). **La clave de Recepción es la correcta** | ✅ |
| R3 | 19:05 UTC, Dueño resolvió la 355: firma true, sin Telegram (ejecución 18337). La charla no tenía asignado ni etiqueta, así que cortó en `¿Tiene la etiqueta?` como siempre; el caso completo (asignada + `necesita-dentista`) queda para R4. Ojo: el `355_humano` de R2 queda en Redis hasta que venza. **La clave de Devolver es la correcta** | ✅ (firma) |

### R4 sin OpenAI (25/10, 13:42-13:50 UTC)

Solo los casos de derivación que pasan por los dos webhooks firmados y no
necesitan que el bot conteste. Charla 355 (paciente 35, turno 292 con el 36);
etiquetas, estados y el mensaje de agente, por `ZZ Chatwoot API` con el
usuario de Dueño (mismo evento firmado que el botón). En cada ejecución,
`Contar firma inválida` no corrió y la firma calculada = recibida. Sin
OpenAI, "el bot no contesta" no prueba nada: se miró que cada ejecución
cortara **antes** del Cerebro. 0 ejecuciones en error.

| # | Resultado | ✅/❌ |
|---|---|---|
| V1 | `Avisar derivación` por ZZ (18528) con `necesita-dentista` + `prueba` puestas: nota privada, aviso al 36, charla asignada a Dueño, sin Telegram. De rebote, firma true en la reapertura (Devolver 18526, corta en `¿Se resolvió?`) y en la nota privada del bot (Recepción 18529, corta en `¿Es agente humano?`) | ✅ |
| V5 | Dueño tocó "Resolver" (Devolver 18531): firma true; borra el silencio, `Sacar asignación`, saca `necesita-dentista` y deja `prueba` | ✅ |
| V5c | Resuelta sin asignado ni `necesita-dentista` (18535): firma true, llega con `tiene_asignado: false` (confirma que V5 sacó la asignación), corta en `¿Tiene la etiqueta?`, sin Telegram | ✅ |
| V8 | Mensaje de agente de Dueño (Recepción 18537 → `Marcar humano activo`) y `gracias` del paciente (18539: `flag_humano = 1`, corta en `Verificar label humano`) | ✅ |
| V10 (1ª mitad) | Resuelta (borra el flag), asignada a Dueño sin etiqueta, `hola` del paciente (18544): `flag_humano` null y corta en `Verificar label humano` por la asignación (Opción A) | ✅ |

Al final: la 355 resuelta, sin asignar y sin etiquetas; el aviso de V1 quedó
en `mensajes_historial` (dato de prueba). **Falta, con crédito (R4b, en la
sentada de los temas 50/54):** V6, V7, V8b, V9, la 2ª mitad de V10, V11, V12
y R4b. V2-V4 no pasan por los webhooks firmados: no aportan a la firma.

### Validación (23/10)

`n8n_validate_workflow`: solo el falso positivo de `typeVersion` en nodos que
ya existían (HTTP 4.5, Set 3.5); nada en los nodos nuevos. Revisor Sonnet:
**coincide** (nodos, credenciales, claves de Redis, chatId, Webhook con solo
`rawBody`, conexiones una por una con la de "solo paso A", cadena del aviso
más arriba que la rama normal). Patrón 38 mirado: `Mensaje Creado` lee
`$json.body.event`, que se conserva, y `Aviso tope` lee `$('Webhook')`.
Patrones 4 y 28 cubiertos por las guardas → **Z13 ✅ por lectura**. Menor:
en Devolver, los tres nodos en fila quedaron a 60 px (se superponen en el
lienzo; no afecta).

## Resultado de la prueba suelta (23/10, 18:32 UTC)

`ZZ Probar firma webhook` (`Q3DKIBb4Zzylsfdv`), armada por Claude con
`create_workflow_from_code` y publicada con OK de Dueño. Credencial `ZZ firma
prueba` (`0Q8BSvqiqq8Jschw`), creada por Dueño; la clave está en
`config/pruebas.local.json` (`firma_zz_secret`). Script de los pedidos en el
scratchpad de la conversación (no en el repo). Ejecuciones 18319-18330.

| # | Respuesta | ✅/❌ |
|---|---|---|
| Z1 | `pasa: true`, `event: message_created` | ✅ |
| Z2 | `pasa: false`, `sin firma`; 1 Telegram (contador = 1) | ✅ |
| Z3 | `pasa: false`, `firma distinta`; sin Telegram (contador = 2) | ✅ |
| Z4 | `pasa: false`, `hora fuera de margen` | ✅ |
| Z4b | `pasa: true` | ✅ |
| Z5 | `pasa: false`, `hora fuera de margen` | ✅ |
| Z6 | `pasa: false`, `firma distinta` | ✅ |
| Z7 | `pasa: true` (tildes, ñ, emoji, ¿) | ✅ |
| Z8 | `pasa: false`, `firma distinta` | ✅ |
| Z9 | `pasa: false`, `hora fuera de margen` | ✅ |
| Z10 | rechazado por `sin cuerpo` (salida false); la respuesta HTTP vino vacía porque `Rechaza` (solo de la ZZ) lee `$json.body.event` y sin cuerpo no hay `body`. Nunca `pasa: true` | ✅ (error controlado) |
| Z11 | `pasa: false`, `firma distinta` | ✅ |
| Z12 | 19:00:31 UTC: `pasa: false`, `sin firma`; contador nuevo `…_2026102315` = 1 → 1 Telegram nuevo (ejecución 18335) | ✅ |
| Z13 | guarda de Redis caído revisada leyendo (etapa 3) | ✅ |

**Las dos dudas de la decisión 7, confirmadas:** con Raw Body el Webhook
sigue entregando `body` ya leído (Z1 devuelve `event` desde `$json.body`), y
el Code lee el cuerpo crudo con `getBinaryDataBuffer` (`a_firmar` sale con
el JSON exacto). El encargo no cambia.

**Dato para el encargo:** la clave de Redis usa la hora de n8n (Nueva York):
a las 18:32 UTC quedó `firma_invalida_zz_2026102314`. No cambia nada (el
aviso es uno por hora igual), pero el "uno por hora" corta en horas de NY.

## Paso B, construir y validar (25/10)

Aviso de tanda abierta en los dos workflows. `updatedAt` re-listados, iguales a
los del paso A (Recepción `2026-10-23T18:49:12.751Z`, Devolver
`2026-10-23T18:49:17.285Z`). Respaldos antes `<id>-2026-10-25-1954.json`,
después `-1956.json`. **Codex** sacó solo la conexión "solo paso A" en los dos
(`removeConnection`); decisiones fuera del encargo: ninguna.
**Validar (vuelta 1):** `n8n_validate_workflow`: solo el falso positivo de
`typeVersion` en nodos viejos. Revisor Sonnet: **coincide** (una conexión
menos en cada uno, nada más; la rama false termina en el aviso, nadie
depende de ella). **Sigue:** OK de Dueño para publicar, y después R5, R5b y R5c
con `curl` (sin OpenAI; el script de pedidos firmados se rearma con la receta
del paso 4) y R6 (R2/R3 con un mensaje de agente y un "Resolver" de Dueño en
Chatwoot).

### Paso B publicado (25/10, ~23:54 UTC, OK de Dueño)

Versiones: Recepción `854c9b65…`, Devolver `78d71399…`. Para volver atrás:
`respaldos-n8n/<id>-2026-10-25-1954.json` (paso A) o `restore_workflow_version`.
Pedidos desde la PC con un script del scratchpad (firma inventada `sha256=abab…`).

| # | Resultado | ✅/❌ |
|---|---|---|
| R5 | sin firma, `{"event":"prueba_firma"}`, a los dos (ejec. 18777 y 18778): `¿Firma válida?` false → contador 1 → **1 Telegram por workflow** (primero de la hora 19 de Argentina; R1 había sido otra hora) → termina en `Avisar firma inválida`; no corre `Mensaje Creado` / `¿Se resolvió?` | ✅ |
| R5b | `message_created` completo (charla 355, Juan, número falso) con firma inventada (18779): contador 2, sin Telegram, no corre `Mensaje Creado`: nada en el buffer ni en el Cerebro | ✅ |
| R5c | `conversation_status_changed` resolved de la 355 con firma inventada (18780): contador 2, sin Telegram, no corre `¿Se resolvió?` | ✅ |
| R6 | R2 y R3 otra vez (mensaje de agente y "Resolver" de Dueño en la 355) | ✅ 25/10 ~23:58 UTC: Recepción ejec. 18783 y Devolver ejec. 18792, `¿Firma válida?` por la salida true (firma calculada = recibida), siguieron a `Mensaje Creado` y `¿Se resolvió?`, sin errores |
