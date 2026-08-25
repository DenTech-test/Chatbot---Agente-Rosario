# Fix: intercepción ciega de "renegociación activa" en el Cerebro

## Contexto

El domingo 23/08 Dueño reportó un comportamiento raro: le pidió al bot un
turno nuevo con Dentista A para el martes 25 a las 10, el bot dijo que estaba
libre, y al confirmar respondió "te cambié el turno con Dentista A" — sin que
Dueño hubiera pedido ningún cambio.

Revisando las ejecuciones reales (`6189`/`6194` de "Cerebro del agente",
`6190`/`6195` de "Renegociación de turno") se encontró la causa: el nodo
`Buscar renegociación activa` intercepta **cualquier** mensaje de un cliente
que tenga una fila `pendiente` en `renegociaciones_activas`, sin chequear si
el mensaje tiene algo que ver con esa renegociación. Dueño tenía una
renegociación pendiente de 5 días antes (turno `66`, motivo "vacaciones" del
dentista) y el pedido de turno nuevo quedó secuestrado por ese flujo. Dueño ya
borró a mano las filas viejas de `renegociaciones_activas` (la tabla está
vacía), pero el bug de diseño en el enrutamiento sigue ahí.

Esta tarea es el fix de ese enrutamiento — nada del resto de la conversación
de debugging (eso ya quedó resuelto al borrar las filas).

## Decisiones (con el porqué)

### 1. Guardia de "primera respuesta", no clasificador por IA en cada mensaje

En vez de agregar un paso de IA que evalúe en cada mensaje si "tiene que ver"
con la renegociación pendiente, la derivación automática se limita a **una
sola oportunidad**: la respuesta inmediatamente posterior al aviso proactivo
que ya manda "Detectar turnos afectados". Se implementa con una columna
booleana nueva `en_espera_primera_respuesta` en `renegociaciones_activas`
(default `true` al crearse), que el Cerebro apaga a `false` apenas la usa una
vez para derivar — dispare o no dispare de nuevo esa renegociación en el
futuro, ya gastó su pase automático.

**Por qué**: es gratis (no suma latencia ni costo de otra llamada a IA) y
determinístico — mismo estilo que ya usa el resto del sistema para decisiones
de control de flujo (`Cliente existe`, `Verificar grounding` con regex, el
cierre automático de la renegociación en `Cerrar renegociación si
corresponde`, que tampoco depende de que el modelo "se acuerde"). Además
reduce la ventana del bug real observado: hoy cualquier mensaje, sin importar
cuánto tiempo pasó, puede ser secuestrado; con la guardia, solo puede pasar en
el primer intercambio posterior al aviso — que es exactamente el caso ya
probado end-to-end el 2026-08-11.

Un clasificador por IA en cada mensaje sería más robusto para el caso "el
cliente la retoma varios días después con una frase explícita", pero suma
latencia/costo en cada mensaje de cualquier cliente con algo pendiente, y
depende otra vez del juicio del modelo para decidir el enrutamiento — el
mismo tipo de dependencia que ya dio problemas antes en este proyecto. No
hace falta acá: ver decisión 2.

### 2. El caso "se retoma más tarde" ya lo cubren las herramientas genéricas existentes

Cuando la guardia ya se gastó y el cliente vuelve a escribir, el mensaje sigue
al `AI Agent` normal — que **ya tiene** `Call 'Consultar disponibilidad'` y
`Call 'Reagendar turno'` como herramientas genéricas (no exclusivas de la
renegociación). El cierre de la renegociación (`Cerrar renegociación si
corresponde`, en "Reagendar turno") ya es automático y no depende de qué
camino la reagenda.

**Por qué**: evita construir un mecanismo nuevo (una tool o un hand-off
especial) para un caso que el sistema ya sabe resolver. Solo faltaba que el
agente principal *supiera* que existe algo pendiente y por qué — eso lo
resuelve la nota de contexto de la decisión 3.

### 3. Nota de contexto en vez de silencio total

Cuando hay una renegociación pendiente pero la guardia ya está gastada, se
arma un campo de texto (`notaRenegociacionPendiente`) con el motivo y el
turno afectado, sumado al input que arma `Edit Fields` antes del `AI Agent`.

**Por qué**: sin esto, apagar la derivación automática deja la renegociación
invisible para el agente principal. Con la nota, puede mencionarla si viene
al caso, sin forzar la conversación hacia ahí en cada mensaje.

## Nodos, parámetros, credenciales y servicios definidos

### Migración de base — columna nueva en `renegociaciones_activas`

```sql
ALTER TABLE renegociaciones_activas
  ADD COLUMN en_espera_primera_respuesta boolean NOT NULL DEFAULT true;
```

Sin backfill: la tabla está vacía. El `INSERT` de `Insertar renegociaciones`
(nodo 05, "Detectar turnos afectados") no necesita tocarse — el `DEFAULT
true` alcanza.

### Nodo: Buscar renegociación activa (`n8n-nodes-base.postgres`, v2.6) — query modificada

**Ubicación en n8n:** "Cerebro del agente" → pestaña Query.

**Campo: Query**
```sql
SELECT r.id, r.turno_id, r.dentista_id, t.tratamiento_id,
       r.en_espera_primera_respuesta, r.motivo, t.fecha, t.hora_inicio
FROM renegociaciones_activas r
JOIN turnos t ON t.id = r.turno_id
WHERE r.cliente_id = $1 AND r.estado = 'pendiente'
ORDER BY r.created_at DESC LIMIT 1
```

Query Replacement: sin cambios (`={{ [$('Preparar entrada').item.json.clienteId] }}`).
`alwaysOutputData: true` sin cambios.

**Conecta a:** `If: ¿tiene renegociación activa?` (sin cambios de cableado).

### Nodo: If: ¿tiene renegociación activa? (`n8n-nodes-base.if`, v2.3) — condición ampliada

**Ubicación en n8n:** pestaña Conditions.

Condición actual: `$json.id !== undefined` (boolean, `is true`).
Sumar segunda condición con combinador `AND`:
`$json.en_espera_primera_respuesta === true` (boolean, `is true`).

**Conecta a:** sin cambios en el mapa de ramas (`true` → nodo nuevo de abajo
→ `Call 'Renegociación de turno'`; `false` → `Edit Fields`, sin cambios).

### Nodo nuevo: Marcar renegociación como notificada (`n8n-nodes-base.postgres`, v2.6)

Insertado entre `If: ¿tiene renegociación activa?` (rama `true`) y `Call
'Renegociación de turno'` — apaga la guardia **antes** de derivar (fail-safe
forward, mismo principio que `Insertar renegociaciones`).

**Parámetros simples:**

| Campo (caja en n8n) | Valor |
|---|---|
| Operation | Execute Query |
| Credential | `Postgres account` (`BxgCJtUlvqAcshZQ`) |

**Campo: Query**
```sql
UPDATE renegociaciones_activas
SET en_espera_primera_respuesta = false
WHERE id = $1
```
Query Replacement: `={{ [$('Buscar renegociación activa').item.json.id] }}`

**Conecta a:** `Call 'Renegociación de turno'` (nodo 25, sin cambios en ese nodo).

### Nodo: Edit Fields (`n8n-nodes-base.set`, v3.4) — campo nuevo

**Ubicación en n8n:** pestaña Fields to Set.

Sumar assignment nuevo (junto a `conversationId`/`accountId` existentes):

| Campo (caja en n8n) | Tipo | Valor |
|---|---|---|
| `notaRenegociacionPendiente` | String | ver expresión abajo |

**Campo: Value**
```
={{ $('Buscar renegociación activa').item.json.id !== undefined
  ? `Nota interna: este cliente tiene un turno (id ${$('Buscar renegociación activa').item.json.turno_id}, ${$('Buscar renegociación activa').item.json.fecha} ${$('Buscar renegociación activa').item.json.hora_inicio}) afectado por "${$('Buscar renegociación activa').item.json.motivo}", pendiente de reprogramar. Si el cliente lo menciona o parece venir a resolver eso, ayudalo con Consultar disponibilidad y Reagendar turno. Si no viene al caso, no lo menciones vos.`
  : '' }}
```

**Conecta a:** `AI Agent` (sin cambios de cableado).

**Pendiente a confirmar en modo profesor:** dónde exactamente el `AI Agent`
arma el texto que recibe el modelo (`text`/`systemMessage`), para decidir
dónde interpolar `notaRenegociacionPendiente` — probablemente cerca de donde
ya se usa `contextoTemporal`. Se confirma leyendo ese nodo puntual en n8n
junto con Dueño, no hace falta traer el prompt completo acá.

## Próximos pasos

1. Correr la migración SQL (columna nueva) contra Supabase.
2. Modo profesor en n8n, en orden: query de `Buscar renegociación activa` →
   condición de `If: ¿tiene renegociación activa?` → nodo nuevo `Marcar
   renegociación como notificada` → campo nuevo en `Edit Fields` → confirmar
   punto de inserción de la nota en el `AI Agent`.
3. `n8n_validate_workflow` sobre "Cerebro del agente" al terminar.
4. Prueba end-to-end (ver Verificación).
5. Notas de nodo (23 y 24 actualizadas en `nodos/nodos-Renegociación de
   turno/`, nodo nuevo documentado con la plantilla `readme-nodes-2.md`),
   actualizar `index/index-Renegociación de turno.md` — recién ahí archivar
   este plan en `Archivo/Renegociación de turno/planes/`.

## Verificación

- **Caso "primera respuesta, on-topic"**: fila de prueba con
  `en_espera_primera_respuesta = true`, mensaje que confirma el cambio →
  debe derivar a "Renegociación de turno" como siempre, y la fila debe quedar
  con `en_espera_primera_respuesta = false` después.
- **Caso "primera respuesta, no relacionada" (el bug original)**: misma fila
  de prueba, primer mensaje sobre otro tema (ej. "quiero agendar un turno
  nuevo con otro dentista") → **no** debe derivar; debe procesarlo el `AI
  Agent` normal, y la fila igual debe quedar con
  `en_espera_primera_respuesta = false` (se gastó el pase).
- **Caso "segundo mensaje"**: fila con `en_espera_primera_respuesta = false`
  y `estado = 'pendiente'` → nunca debe derivar automáticamente; si el
  mensaje menciona el turno afectado, revisar que la respuesta refleje la
  nota de contexto.
- **Caso "sin renegociación pendiente"**: cliente sin filas en
  `renegociaciones_activas` → comportamiento idéntico al actual (regresión).
- `n8n_validate_workflow` sobre "Cerebro del agente" sin errores nuevos antes
  de cerrar.
