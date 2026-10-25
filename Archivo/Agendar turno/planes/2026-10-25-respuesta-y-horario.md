> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** CERRADO 2026-10-25 (A13-A15 a la prueba general de `pruebas/casos.md`)
> - [x] 1 Planificar (OK Dueño 2026-10-20; decisión 5 queda como está, sin cambio de prompt)
> - [x] 2 Construir (Codex, 2026-10-20 23:00-23:02 UTC) · [x] 3 Validar (vuelta 1, coincide) · [x] 4 Probar (inicio 2026-10-21 14:58 UTC; 3ª sentada 2026-10-25 22:03 UTC) · [x] 5 Monitorear (Codex, todo ✅)
> - [ ] 6 Corregir (no hizo falta) · [x] 7 Cerrar y aprender (2026-10-25: patrón 5 ampliado, docs por Codex, temas 50/54 ✅)
> **Workflows del encargo** (updatedAt al planificar, 2026-10-20):
> - `Agendar turno` (`mzjO31ZGj9opz0d4`, 2026-10-16T20:54:51)
> - `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, 2026-10-16T20:54:52)
> - `Reagendar turno` (`ffX2QZ5G98mx0J4U`, 2026-10-16T20:55:03)
> - `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-10-16T20:55:03)
> - `Cancelar turno` (`PG4C3sSwatVgIMjx`, 2026-10-16T20:54:55)
> - `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`, 2026-10-16T20:54:55)

# Respuesta de los sub-workflows de turnos y horario de atención (temas 50 y 54)

## Contexto

Dos temas de `hallazgos-documentacion.md` que tocan los mismos workflows.

**Tema 50, ampliado.** Un sub-workflow le devuelve al agente lo que sale del
**último nodo que corrió**. Cuando un nodo tiene dos salidas en paralelo, n8n
(`executionOrder: v1`) corre primero la rama dibujada más arriba en el lienzo
y después la de abajo. Por lo tanto, lo que recibe el agente depende de dónde
está dibujado cada nodo. El hallazgo hablaba solo de los dos Agendar. Al
leerlos aparecieron tres workflows más con la misma forma; el detalle de las
ejecuciones está en `respuesta-subworkflows-y-horario-proceso.md`:

| Workflow | Rama | Hoy recibe el agente | Estado |
|---|---|---|---|
| `Agendar turno` y `(dentista)` | falla de Calendar | el objeto de Telegram | ❌ roto |
| `Cancelar turno` | falla de Calendar | el objeto de Telegram | ❌ roto |
| `Cancelar turno (dentista)` | siempre | `{success: true}` del historial (ejec. 16519) | ❌ anda de casualidad |
| `Agendar turno (dentista)` | éxito | `Responder éxito` (ejec. 16709) | ⚠️ bien por la posición |
| `Reagendar turno (dentista)` | éxito | `Responder éxito` (ejec. 16506) | ⚠️ bien por la posición |

**Tema 54.** `Revalidar slot libre` solo mira choques con otros turnos y
bloqueos, no el horario de atención. Si el agente se saltea `Consultar
disponibilidad`, puede quedar un turno a las 22 h o un día que el dentista no
atiende.

## Alcance

- **Entra:** que la respuesta al agente sea siempre el nodo `Responder…` que
  corresponde, en los 6 workflows; el horario de atención en la revalidación
  de `Agendar turno` y `Reagendar turno` (paciente); `onError` en los dos
  Telegram de Cancelar que no lo tienen.
- **No entra:** el tema 52 (aviso al paciente que falla y se guarda igual en
  el historial), el 51 (cuenta de Chatwoot y chat de Telegram fijos) y el
  texto "tu turno" de la respuesta de `Cancelar turno (dentista)`. Con este
  cambio el Asesor recibe ese texto por primera vez; el Asesor lo reformula
  igual, y se mira en la prueba.

## Decisiones (con el porqué)

### 1. Todo en serie: el `Responder…` siempre al final de su camino

En vez de reacomodar nodos en el lienzo, cada camino termina en su nodo
`Responder…`, sin ramas en paralelo. **Por qué:** depender de la posición se
rompe la próxima vez que alguien mueva un nodo, y nadie se entera.
Reacomodarlos sería el mismo arreglo frágil. La otra opción, un Merge que
espere las dos ramas, se traba si la cadena de aviso corta a mitad de camino.

**Costo:** el aviso al paciente pasa a correr **antes** de la respuesta.
Hoy ya pasa en los tres del dentista (la cadena de aviso está dibujada más
arriba o, en Cancelar, se ejecuta igual antes de terminar), así que el tiempo
de respuesta no cambia.

**Condición:** si la cadena de aviso deja de emitir un ítem, la respuesta no
sale nunca. Hoy todos sus nodos tienen `onError: continueRegularOutput`
(siguen aunque fallen) y los HTTP y Set siempre emiten. Los únicos que pueden
emitir 0 ítems son los Postgres: `Traer datos de contacto` (un SELECT) y los
tres `Guardar aviso en historial` (un INSERT sin RETURNING). Se les prende
`alwaysOutputData`.

### 2. En Cancelar (dentista), el aviso va después de Calendar, en las dos salidas

`¿Sync exitosa?` true → cadena de aviso → `Responder cancelación confirmada`.
False → Telegram → la misma cadena → la misma respuesta. **Por qué:** hoy al
paciente se le avisa aunque falle Calendar (el turno ya quedó cancelado en la
base), y así se mantiene. Una sola cadena, a la que se entra por dos lados,
evita duplicar seis nodos.

### 3. Horario: `range_agg` en la misma consulta de `Revalidar slot libre`

Se suma un tercer `OR` a la consulta: "el turno entero no cae dentro de las
franjas de ese dentista ese día de la semana". Sale `ocupado = true` y va por
la rama de "no disponible" que ya existe. **Por qué:**
- Es un parámetro por workflow, sin nodos ni conexiones nuevas.
- `range_agg` junta las franjas que se pisan o se tocan, igual que el Code de
  `Consultar disponibilidad` (decisión 2 de su plan,
  `Archivo/Consultar disponibilidad/planes/2026-10-20.md`). Así las dos
  cuentas no se contradicen. Probado en Supabase (17.6) en modo lectura, en
  el `-proceso.md`.
- El día sale de `extract(isodow …)` en Postgres, no de JavaScript (memoria de
  zona horaria).

Si el dentista no tiene franjas ese día, da "no disponible", como
`Consultar disponibilidad`. Si el tratamiento no existe, la comprobación de
horario no se hace, así `Agendar turno` sigue respondiendo "tratamiento no
encontrado" (tema 17) y no "no disponible", aunque además caiga en un día
sin franjas (corregido tras la revisión de Codex).

### 4. Mismo texto "Ese horario ya no está disponible"

**Por qué:** el Cerebro (pipeline de agendar, paso 9, y de reagendar, paso
7) ya reacciona a ese texto volviendo a consultar la disponibilidad, que es
justo lo que hace falta. Un texto nuevo obligaría a tocar el prompt.

### 5. El dentista sí puede agendar o reagendar fuera de su horario (Dueño, 2026-10-20)

Los dos workflows `(dentista)` no suman la comprobación. **Por qué:** el
dentista decide su agenda ("agendale el sábado"), igual que hoy ya puede
agendar encima de sus propios bloqueos.

**⚠️ Dato nuevo (revisión de Codex, hallazgo 2), falta que Dueño lo vea:** en
la conversación esto no cambia nada, porque el **prompt del Asesor** ya
rechaza los días que el dentista no atiende (`prompt-asesor-dentista.md`,
desde la línea 609) y el caso H5c de `pruebas/casos.md` lo exige ("ese día no
atendés", sin turno nuevo). La decisión 5 solo deja abierta la puerta en el
workflow. Si Dueño quiere que el dentista pueda agendar fuera de su horario
**por WhatsApp**, es un cambio de prompt aparte (y cambia H5c); si no, queda
como está y el caso 11 se prueba solo por ZZ.

## Encargo para el constructor

**Reglas para los 6 workflows:** cambiar solo lo que está escrito acá. No
tocar posiciones (salvo que se pida), credenciales, textos de mensajes ni
nodos que no se nombran. Cada conexión que se saca o se agrega está en la
lista. Lo que haga falta y no esté escrito va a "Decisiones fuera del
encargo".

**Terminó cuando:** los 6 borradores tienen exactamente las conexiones de
abajo y nada está publicado. La validación (`n8n_validate_workflow` de
`n8n-mcp`) la corre Claude en la etapa 3: Codex no tiene `n8n-mcp`, y el
`validate_workflow` de `n8n-nativo` valida código SDK, no un workflow
guardado (hallazgo 7 de Codex).

### W1 — `Agendar turno` (`mzjO31ZGj9opz0d4`)

**Cambio 1 — modificar `Revalidar slot libre`** (`n8n-nodes-base.postgres`
v2.6). Solo `query`: se agrega el bloque de abajo **entre** el último `)` del
segundo `EXISTS` y `AS ocupado`. `queryReplacement` queda igual
(`$1` dentista_id, `$2` fecha, `$3` hora_inicio, `$4` tratamiento_id).

```sql
OR (
  (SELECT duracion_minutos FROM tratamientos WHERE id = $4) IS NOT NULL
  AND NOT COALESCE((
    SELECT range_agg(int4range((extract(epoch FROM ha.hora_inicio)/60)::int,
                               (extract(epoch FROM ha.hora_fin)/60)::int))
    FROM horarios_atencion ha
    WHERE ha.dentista_id = $1
      AND ha.dia_semana = extract(isodow FROM $2::date)
  ) @> int4range(
    (extract(epoch FROM $3::time)/60)::int,
    (extract(epoch FROM $3::time)/60)::int
      + (SELECT duracion_minutos FROM tratamientos WHERE id = $4)
  ), false)
)
```

(Ronda de revisión de Codex, hallazgo 1: con el `COALESCE(duración, 0)`
anterior, un tratamiento inexistente **en un día sin franjas** daba "no
disponible" en vez de "tratamiento no encontrado". Ahora, sin tratamiento, la
comprobación de horario no se hace.)

**Cambio 2 — `Send a text message`** (Telegram): sin cambios de parámetros;
ya tiene `onError: continueRegularOutput`.

**Conexiones:**
- **sacar:** `Marcar turno con error de sync` salida 0 → `Responder error de sincronización`
- **agregar:** `Send a text message` salida 0 → `Responder error de sincronización` entrada 0
  (`Marcar…` → `Send a text message` queda como está)

### W2 — `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`)

Sin cambios en `Revalidar slot libre` (decisión 5).

**Cambio 1 — settings de `Traer datos de contacto`** (postgres v2.7):
`alwaysOutputData: true`. Lo demás igual.

**Cambio 2 — settings de `Guardar aviso en historial (agendar dentista)`**
(postgres v2.7): `alwaysOutputData: true`. Lo demás igual.

**Conexiones:**
- **sacar:** `Marcar turno con error de sync` salida 0 → `Responder error de sincronización`
- **agregar:** `Send a text message` salida 0 → `Responder error de sincronización` entrada 0
  (`Marcar…` → `Send a text message` queda como está)
- **sacar:** `¿Sync exitosa?` salida 0 (true) → `Responder éxito`
- **agregar:** `Guardar aviso en historial (agendar dentista)` salida 0 → `Responder éxito` entrada 0
  (`¿Sync exitosa?` true → `Traer datos de contacto` queda como está)

### W3 — `Reagendar turno` (`ffX2QZ5G98mx0J4U`)

**Cambio 1 — modificar `Revalidar slot libre`** (postgres v2.6). Solo
`query`: mismo bloque que en W1, entre el último `)` del segundo `EXISTS` y
`AS ocupado`, con **otros números de parámetro** (acá `$4` es el turno_id y
`$5` el tratamiento_id):

```sql
OR (
  (SELECT duracion_minutos FROM tratamientos WHERE id = $5) IS NOT NULL
  AND NOT COALESCE((
    SELECT range_agg(int4range((extract(epoch FROM ha.hora_inicio)/60)::int,
                               (extract(epoch FROM ha.hora_fin)/60)::int))
    FROM horarios_atencion ha
    WHERE ha.dentista_id = $1
      AND ha.dia_semana = extract(isodow FROM $2::date)
  ) @> int4range(
    (extract(epoch FROM $3::time)/60)::int,
    (extract(epoch FROM $3::time)/60)::int
      + (SELECT duracion_minutos FROM tratamientos WHERE id = $5)
  ), false)
)
```

Sin cambios de conexiones.

### W4 — `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`)

Sin cambios en `Revalidar slot libre` (decisión 5).

**Cambio 1 — settings de `Guardar aviso en historial (reagendar dentista)`**
(postgres v2.7): `alwaysOutputData: true`.

**Conexiones:**
- **sacar:** `Cerrar renegociación si corresponde` salida 0 → `Responder éxito`
- **agregar:** `Guardar aviso en historial (reagendar dentista)` salida 0 → `Responder éxito` entrada 0
  (`Cerrar renegociación…` → `Buscar contacto en Chatwoot (reagendar dentista)` queda)

### W5 — `Cancelar turno` (`PG4C3sSwatVgIMjx`)

**Cambio 1 — settings de `Avisar fallo de borrado en Calendar`** (telegram
v1.2): `onError: continueRegularOutput`. Hoy no tiene: si Telegram falla, el
sub-workflow entero da error y el bot dice "no se pudo", aunque el turno ya
quedó cancelado (memoria "patrón error no capturado tira respuesta").

**Conexiones:**
- **sacar:** `¿Sync exitosa?` salida 1 (false) → `Responder cancelación confirmada`
- **agregar:** `Avisar fallo de borrado en Calendar` salida 0 → `Responder cancelación confirmada` entrada 0
  (`¿Sync exitosa?` false → `Avisar fallo…` y true → `Responder…` quedan)

### W6 — `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`)

**Cambio 1 — settings de `Send a text message`** (telegram v1.2):
`onError: continueRegularOutput` (mismo porqué que W5).

**Cambio 2 — settings de `Guardar aviso en historial (cancelar dentista)`**
(postgres v2.7): `alwaysOutputData: true`.

**Cambio 3 — posición:** mover `Responder cancelación confirmada` a la derecha
de `Guardar aviso en historial (cancelar dentista)` (por ejemplo `[1888, 432]`),
para que el lienzo se lea en orden. Es cosmético.

**Conexiones:**
- **sacar:** `Cerrar renegociación (cancelar dentista)` salida 0 → `Buscar contacto en Chatwoot (cancelar dentista)`
- **sacar:** `¿Sync exitosa?` salida 0 (true) → `Responder cancelación confirmada`
- **sacar:** `¿Sync exitosa?` salida 1 (false) → `Responder cancelación confirmada`
- **agregar:** `¿Sync exitosa?` salida 0 (true) → `Buscar contacto en Chatwoot (cancelar dentista)` entrada 0
- **agregar:** `Send a text message` salida 0 → `Buscar contacto en Chatwoot (cancelar dentista)` entrada 0
- **agregar:** `Guardar aviso en historial (cancelar dentista)` salida 0 → `Responder cancelación confirmada` entrada 0
  (`Cerrar renegociación…` → `Call 'Sincronizar turno con Calendar'` y
  `¿Sync exitosa?` false → `Send a text message` quedan)

**Camino final esperado:** `Cerrar renegociación` → `Call Sincronizar` →
`¿Sync exitosa?` → (true) cadena de aviso · (false) Telegram → cadena de aviso
→ `Guardar aviso` → `Responder cancelación confirmada`.

### Resultado de la construcción (2026-10-20)

Codex (`gpt-6.1-sol`, `medium`) construyó W1 a W6 en borrador entre las 23:00
y las 23:02 UTC. Los 6 `updatedAt` coincidían antes de escribir. Operaciones:
W1 3, W2 6, W3 1, W4 3, W5 3, W6 9, sin advertencias. No pudo correr
`validate_workflow` de `n8n-nativo` (solo acepta código SDK); los Postgres de
W1 y W3 pasaron `validate_node_config`. Respaldos: antes
`respaldos-n8n/<id>-2026-10-20-2000.json`, después (borrador)
`respaldos-n8n/<id>-2026-10-20-2002.json`.

**Decisiones fuera del encargo:**
- Usó `updateNodeParameters` con todos los parámetros para cambiar las
  consultas — `setNodeParameter` rechazó la ruta `query`; conservó los demás
  valores.

**Validación (etapa 3, 2026-10-20):** `n8n_validate_workflow` sin errores en
W1, W3 y W5; en W2, W4 y W6 solo errores de `typeVersion` (falsos positivos,
las versiones no cambiaron respecto del respaldo de antes). Revisor Sonnet:
**coincide**, sin cambios fuera del encargo. Riesgos que anotó, ya existentes
y fuera del encargo: en W3 `Cerrar renegociación si corresponde` (Postgres,
sin `alwaysOutputData`) va antes de `Responder éxito` (patrones 1 y 5; mirarlo
en las pruebas de reagendar del paciente); `Revalidar slot libre` sin
`retryOnFail` (patrón 36).

## Próximos pasos

1. ✅ **Revisión de Codex del plan** (20/10). Confirmó el orden de las ramas
   en v1, que después del recableado los 22 caminos terminan en un
   `Responder…` y que ninguna cadena lee `$json` de un nodo que se mueve.
   Incorporado: el SQL sin tratamiento (hallazgo 1), los casos 10-11 y
   13-16 (hallazgos 3-5), la preparación de fallas como pendiente de la
   etapa 4 (6) y quién valida (7). Los `updatedAt` coinciden; para la
   comparación de la etapa 2 usar los completos: W1 `20:54:51.606Z`, W2
   `20:54:52.209Z`, W3 `20:55:03.344Z`, W4 `20:55:03.968Z`, W5
   `20:54:55.588Z`, W6 `20:54:55.889Z` (todos del 2026-10-16).
2. ✅ OK de Dueño (20/10). La decisión 5 queda como está: el workflow del
   dentista no frena por horario, el prompt del Asesor sí (H5c sigue igual).
3. ✅ (20/10) Etapas 2 y 3: construido por Codex y validado (ver
   "Resultado de la construcción"). Era: aviso de tanda abierta (los 6 workflows), re-listar `updatedAt`
   contra el encabezado, `python scripts/respaldar_n8n.py` con los 6 ids, y
   lanzar a Codex a construir (`encargos.md`, "Construir").
4. **Etapa 4 (Probar), a medias.** ✅ (21/10) Preparación armada y todos
   los casos por ZZ en verde ("Resultado por ZZ"). ✅ Los 6 publicados con
   OK de Dueño (15:07 UTC; para volver atrás, `respaldos-n8n/<id>-2026-10-20-2000.json`
   o `restore_workflow_version`). **Sigue:** caso 7 y `pruebas/casos.md`
   entero por la bandeja (`probar.py`), con los críticos 2-3 veces, y la
   `## Limpieza` de `casos.md` (quedan los turnos 272-282 del 35 con el 36,
   en `cancelado`/`error`). Etapas 5 a 7 según la skill `ciclo`. En la 7, sumar a
   `auditoria nocturna/patrones.md` la variante del patrón 5 (el orden de las
   ramas paralelas lo decide la posición en el lienzo) y marcar ✅ los temas
   50 y 54 en `hallazgos-documentacion.md`.

### Resultado por la bandeja (21/10, 15:11-15:45 UTC, a medias)

Publicado; `<M>` = martes 27/10, dentista real 9 en A3-A8. ✅ caso 7
(lunes: "<Dentista A> no atiende los lunes", nada en `turnos`), A1, A2, A3-A8
(turno 283: creado, reprogramado al 3/11 con evento, cancelado), A12, A19,
H2, B1-B4 (turno 284, aviso con fecha legible), B6 y B7 (bloqueo 114 con
evento; B6 falló la 1ª vez por un 503 de OpenAI y anduvo al reintentar), B11
y B12 (`origen = 'dentista'`, avisos "movió" y "tuvo que cancelar"). Las
ejecuciones de los 6 workflows, en `success`. Los dos únicos errores (17261-17263
y 17353-17355) son 503 de OpenAI en `Clasificador`.

**Segunda sentada (21/10, 15:54-17:17 UTC, Opus).** Todo ✅, 0 ejecuciones
en error hasta el corte:
- **B:** B5 (muestra el bloqueo 114), B8, B13, B14; críticos del dentista
  2ª y 3ª corrida (turnos 286 y 287: creado → reprogramado → cancelado,
  `origen = 'dentista'`, avisos "agendó", "movió" y "tuvo que cancelar" con
  fecha legible; en la 2ª, el 28 estaba bloqueado y lo dijo bien); B9 y B10
  (turno 287 cancelado por `db.py` antes del "sí": "ya no figura"; el
  Asesor vuelve a mirar la agenda y no llega a llamar al sub-workflow, igual
  que anota B10); B15 (bloqueo 115 14-19, renegociación 66 solo del de las
  15); H5 (5 bloqueos), H5b (2, lunes y jueves), H5c, H5d (antes pregunta el
  tratamiento, después "no tenés horario cargado"). Franjas del 36
  restauradas (17 filas).
- **D**, sobre la renegociación 66 de B15 (la apertura le llegó a Juan, vale
  como D1): D2, H6, D5 (turno 289 al 5/11 con evento, fila `resuelta`), D6
  (bloqueo 117 por `db.py` → "justo se ocupó" y ofrece 10, 12 o 14), D3
  (fila 67 `cancelada`, turno `cancelado`), D4.
- **C:** C1-C15. Stock devuelto por el bot (anestesia 79, guantes 324 y los
  4 de la receta), movimientos borrados, el 36 otra vez sin consultorio.
- **A:** A11, A20, A16-A18, V6, V7, P0, P7 (6 avisos, todos al 36), P1-P5,
  P8-P13, P6 y P14 (dentro de A3-A5; P14 preguntó cuál de los dos turnos,
  correcto), A6, A7f (turno 292 del 36 al 28/10, el de <Dentista A> sin tocar);
  críticos del paciente 2ª corrida (turno 293: creado → reprogramado →
  cancelado, `origen = 'paciente'`).

**Corte (17:17 UTC):** OpenAI sin crédito ("You have no credits remaining",
ejecución 18053 del Cerebro, A7b sin respuesta). **Falta, con crédito:**
A7b-A7e (sobre el turno 292), A9, A10, A13, A14, A15, H3, H4 y la 3ª corrida
de los críticos del paciente (A3-A8). Después, la `## Limpieza` de
`casos.md`. **Quedó vivo:** turno 292 (36, 28/10 11:00, `confirmado`, con
evento en el calendario de pruebas), semilla de `precios_tratamientos` (5
filas). Bloqueos del 36: ninguno (los de esta sentada ya se borraron).

**Tercera sentada (25/10, 22:03-22:23 UTC, Opus, `<M>` = martes 3/11).**
Dueño decidió (25/10) correr solo las pruebas que traban lo que sigue y
dejar el resto para una **prueba general** antes de la salida (lista en
`pruebas/casos.md`, `## Prueba general pendiente`). Todo ✅, 121 ejecuciones
en `success`, 0 en error:
- **H3** (conv. 357): "<Dentista A> no atiende los lunes, atiende martes, miércoles
  y jueves"; `Calcular slots libres` con `atiende_ese_dia: false` (ejec. 18569).
- **H4** (franjas del 9 el martes partidas en 9-13 y 14-18 con `db.py`,
  deshechas al terminar): "a las 13:30 no hay lugar, tiene 12:00 o desde las
  14:00". Nada entre las 13 y las 14.
- **A7b** (conv. 358, turno 292): al 4/11 11:00; `Consultar disponibilidad`
  recibió `dentista_id` 36, `tratamiento_id` 1 y `excluir_turno_id` 292
  (ejec. 18579); evento `reprogramado`/`paciente`.
- **A7c** (turno 318, restauración agendada por el 36 con B2): "pasame la
  restauración al viernes 6" → mueve ese, sin preguntar cuál; el 292 no cambia.
- **A7d**: 292 de 11:00 a 11:30 el mismo día → `reprogramado`.
- **A7e**: la restauración al 4/11 11:30 (ocupado por el 292, mismo
  dentista) → "no está libre, tengo 10:30 o 12:30". Nada cambia.
- **A9** (318 cancelado por `db.py` antes del "sí"): "ese turno ya no figura
  como vigente" y sigue con el que queda.
- **A10** (292 cancelado por `db.py` antes del "sí"): "no tenés ningún turno
  confirmado a futuro… si querés, te busco una limpieza nueva". No lo trata
  como falta de lugar.
- **Críticos del paciente, 3ª corrida** (conv. 365, turno 319 con
  <Dentista A>): A3, A4 (confirma después de agendar, "Juan"), A5, A7 (al
  10/11), A8 (cancelado, `cambio_estado`/`paciente`). Eventos
  `creado`/`reprogramado`/`cambio_estado`, todos `paciente`.
- **Firma (R4b, mitad bandeja):** `¿Firma válida?` por la rama true con
  `motivo` vacío en un mensaje de paciente (ejec. 18567) y uno de dentista
  (18593). Falta el audio de Dueño por WhatsApp.
- **Aparte (no es de esta tanda):** en B2 el Asesor pidió confirmación dos
  veces (al "sí" volvió a buscar al paciente y preguntó de nuevo, conv. 359).
  Ya pasaba (casos.md, corrida del 19/10 y del 02/10): la memoria del chat
  pierde la búsqueda del paciente y el Asesor la repite al "sí".
- **Al prueba general:** A13, A14, A15 (no tocan estos workflows).
- **Limpieza ✅:** renegociaciones 66-67, semilla de precios (5), historial
  y turnos 272-293, 318 y 319 del 35/36 borrados; `## Preparación` da 0.
  Quedan en el calendario de pruebas los eventos de los turnos 292 y 318
  (cancelados por `db.py`; ese calendario es descartable).

**Parte de monitoreo (Codex, `gpt-6.1-sol` `medium`, 25/10 ~22:30 UTC):**
H3 ✅ 18569 · H4 ✅ 18573, 18574 · A7b ✅ 18579, 18584 · B2 ✅ 18594,
18599, 18601 · A7c ✅ 18613 · A7d ✅ 18619, 18623 · A7e ✅ 18627, 18629,
18630 · A9 ✅ 18638 · A10 ✅ 18647 · A3-A8 ✅ 18659, 18663, 18674, 18683 ·
R4b ✅ 18567, 18587, 18593, 18598, 18681 (rama true en las 49 ejecuciones
con mensaje). Errores sueltos: ninguno.

## Verificación

Hora de inicio de las pruebas (UTC): 2026-10-21 14:58

Cómo se fuerza la falla de Calendar sin romper la credencial: correr el
borrador por `ZZ Probar sub-workflow` con un `turno_id` o un dentista cuyo
`google_calendar_id` no exista (detalle en el `-proceso.md`, a definir en la
etapa 4 con datos de prueba; nada con datos reales).

| # | Rol | Cómo | Respuesta esperada | Qué queda en la base / Calendar | Tipo |
|---|---|---|---|---|---|
| 1 | — | W1 por ZZ, Calendar falla | Último nodo `Responder error de sincronización`: `disponible: false` + mensaje | turno en `error`; Telegram enviado | nuevo |
| 2 | — | W2 por ZZ, Calendar falla | ídem caso 1 | ídem | nuevo |
| 3 | — | W2 por ZZ, éxito | Último nodo `Responder éxito`; aviso al paciente enviado | turno `confirmado` + evento + fila en `mensajes_historial` | nuevo |
| 4 | — | W4 por ZZ, éxito | Último nodo `Responder éxito`; aviso enviado | turno movido + evento movido + historial | nuevo |
| 5 | — | W5 por ZZ, Calendar falla | Último nodo `Responder cancelación confirmada` | turno `cancelado`; Telegram enviado | nuevo |
| 6 | — | W6 por ZZ, éxito y falla de Calendar | Último nodo `Responder cancelación confirmada` en los dos; aviso al paciente en los dos | turno `cancelado`; historial; Telegram solo en la falla | nuevo |
| 7 | paciente | pedir un turno un día que el dentista no atiende, dando la hora (`probar.py`) | El bot no lo agenda y ofrece otros horarios | nada en `turnos` | nuevo |
| 8 | — | W1 por ZZ con hora fuera de horario (ej. martes 19:00, 60 min, cierre 19:30) | `Responder no dispobible` | nada en `turnos` | nuevo |
| 9 | — | W3 por ZZ con nueva hora fuera de horario | `horario no disponible` | turno sin cambios | nuevo |
| 10 | — | W1 por ZZ, tratamiento inexistente, en un día con franjas **y** en uno sin franjas | `Responder tratamiento no encontrado` en los dos (no "no disponible") | nada en `turnos` | no romper (tema 17) |
| 11 | — | W2 y W4 por ZZ, fuera de horario | Agenda / reagenda (decisión 5). Por WhatsApp sigue valiendo H5c (el Asesor lo rechaza) | turno + evento | no romper (decisión 5) |
| 12 | todos | `pruebas/casos.md` entero (son 6 workflows) | según cada caso | según cada caso | no romper |
| 13 | — | W1 y W3 por ZZ, límites: empieza justo a la apertura; termina justo al cierre; cruza un corte entre franjas; franjas que se tocan o se pisan; dentista sin ninguna franja | pasa / pasa / no disponible / pasa / no disponible | según el caso | nuevo (hallazgo 4) |
| 14 | — | W5 y W6 por ZZ: Calendar falla **y** Telegram falla | Igual llega a `Responder cancelación confirmada` | turno `cancelado` | nuevo (hallazgo 3) |
| 15 | — | W2, W4 y W6 por ZZ: Chatwoot o el historial fallan; W2 con `Traer datos de contacto` sin filas | Igual llega al `Responder…` con el resultado correcto | turno según el caso; sin aviso | nuevo (hallazgo 3) |
| 16 | — | W3 y W4 por ZZ: Calendar falla al reagendar | `Responder error de sincronización` con `disponible: false`; turno vuelve al horario anterior; W4 **no** avisa al paciente | turno sin cambios | nuevo (hallazgo 5) |

**Preparación de los casos por ZZ (armada 2026-10-21, hallazgo 6).** Todo
con cliente 35 y dentista 36; los cambios de datos con `db.py` y se
deshacen con `db.py deshacer <n>`. Los seis workflows leen el calendario del
sub-workflow `Sincronizar turno con Calendar` (`EiYAShjmkhLNSSpj`), que toma
`clientes.google_calendar_id` del dentista del turno. El aviso al paciente va
a la conversación de Chatwoot del 35 (bandeja de pruebas, sin WhatsApp real).
Los Telegram de falla le llegan a Dueño (avisado).

Fechas: `<MAR>` = 2026-10-27 (martes, 36 atiende 8:30-19:30), `<JUE>` =
2026-10-29 y `<SAB>` = 2026-10-31 (sin franjas). Tratamientos: 1 Limpieza
(60 min), 8 Conducto (120 min), 99 inexistente.

| Falla | Cómo se fuerza | Cómo se restaura |
|---|---|---|
| Calendar | `update clientes set google_calendar_id = '<calendario-inexistente>' where id = 36` (un id de calendario inventado con forma de grupo de Google, que empieza con `zz-no-existe`) | `deshacer` (el calendario de pruebas es descartable: los eventos que queden huérfanos no importan) |
| Calendar + Telegram (caso 14) | turno sembrado del 35 con el 36 `confirmado` y `google_event_id` = 5.000 letras: el DELETE de Calendar falla y el texto del Telegram pasa el tope de 4.096 caracteres | borrar el turno en la limpieza |
| Chatwoot + historial (caso 15) | `numero` del 35 cambiado a un teléfono falso sin contacto en Chatwoot: la búsqueda vuelve vacía, `conversationId` queda vacío y el INSERT del historial falla | `deshacer` |
| Franjas (caso 13) | jueves del 36 cambiado a 9:00-13:00, más 14:00-16:00, 16:00-18:00 (se tocan) y 17:30-19:30 (se pisa) | `deshacer` de cada cambio |

`Traer datos de contacto` sin filas (caso 15, W2) **no se puede provocar**:
el turno ya se insertó con ese cliente y ese dentista (clave foránea), así
que el SELECT siempre encuentra los dos. Queda cubierto por
`alwaysOutputData` y por la falla de Chatwoot.

Orden: bloque 1 con Calendar sano (casos 8, 9, 10, 11, 13, 3, 4 y W3, W5, W6
con éxito) → bloque 2 con Calendar roto (1, 2, 5, 6-falla, 16) → bloque 3
(14) → bloque 4 (15) → limpieza de `casos.md`. Después, con OK de Dueño,
publicar los 6 y correr el caso 7 y `casos.md` entero por la bandeja (el bot
llama a lo publicado).

Sacar, cancelar y reagendar son críticos: de los casos 1 a 6 y los de
`casos.md` que los tocan, 2-3 corridas cada uno.

### Resultado por ZZ (2026-10-21, 15:00-15:05 UTC, borradores)

Ejecuciones de ZZ (la del sub-workflow es la siguiente). Todas en `success`.

| # | Resultado | Ejecuciones |
|---|---|---|
| 8 | ✅ martes 19:00, 60 min → `Responder no dispobible` | 17062 |
| 10 | ✅ tratamiento 99, martes y sábado → `Responder tratamiento no encontrado` en los dos | 17066, 17068 |
| 13 | ✅ jueves partido: 9:00 pasa, 12:00 pasa, 12:30 no, 15:00 con conducto (cruza franjas que se tocan) pasa, 17:00 (cruza franjas que se pisan) pasa, 18:30 (pasa el cierre) no; sábado sin franjas no | 17072-17086, 17070 |
| 3 | ✅ W2 éxito → `Responder éxito` al final, con la cadena de aviso antes; turno con evento; historial "martes 27 de octubre a las 10:00" | 17088 |
| 11 | ✅ W2 sábado 10:00 agenda; W4 a sábado 11:00 reagenda (decisión 5) | 17090, 17101 |
| 9 | ✅ W3 a martes 19:00 → `horario no disponible`, turno sin cambios | 17093 |
| — | ✅ W3 éxito: `Cerrar renegociación si corresponde` con 0 filas igual emite y llega a `Responder éxito` (el riesgo anotado en la validación no se dio) | 17096 |
| 4 | ✅ W4 éxito → `Responder éxito` al final; aviso en historial | 17099 |
| 6 (éxito) | ✅ W6 → `Responder cancelación confirmada` al final (antes devolvía `{success: true}` del historial); aviso | 17111 |
| — | ✅ W5 éxito, 3 corridas | 17109, 17151, 17154 |
| 1 | ✅ W1 con Calendar roto → `Responder error de sincronización`, turno en `error`, Telegram | 17116 |
| 2 | ✅ W2, ídem | 17119 |
| 16 | ✅ W3 y W4 con Calendar roto → `Responder error de sincronización`, turno vuelve al horario anterior; W4 sin aviso al paciente | 17121, 17125 |
| 5 | ✅ W5 con Calendar roto → Telegram → `Responder cancelación confirmada`, turno `cancelado` | 17128 |
| 6 (falla) | ✅ W6 con Calendar roto → Telegram → aviso → `Responder cancelación confirmada` | 17131 |
| 14 | ✅ W5 y W6 con Calendar y Telegram fallando ("message is too long") → `Responder cancelación confirmada` | 17135, 17137 |
| 15 | ✅ W2, W4 y W6 sin contacto en Chatwoot: fallan búsqueda, conversación, mensaje, aviso y el INSERT del historial, y los tres llegan a su `Responder…` | 17142, 17145, 17147 |

Los sub-workflows no dependen del modelo, así que una corrida por camino
alcanza; las 2-3 corridas de los críticos se hacen en la parte por la
bandeja. Datos de prueba restaurados (`deshacer` 2162-2166 y 2172); quedan
turnos `cancelado`/`error` del 35 con el 36 (ids 272-282) para la limpieza.
