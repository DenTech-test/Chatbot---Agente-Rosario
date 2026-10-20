> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 1. Planificar (falta revisión de Codex y OK de Dueño)
> - [ ] 1 Planificar
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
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
`Consultar disponibilidad`. Si el tratamiento no existe, la duración cuenta
como 0 y deja pasar la comprobación, así `Agendar turno` sigue respondiendo
"tratamiento no encontrado" (tema 17) y no "no disponible".

### 4. Mismo texto "Ese horario ya no está disponible"

**Por qué:** el Cerebro (pipeline de agendar, paso 9, y de reagendar, paso
7) ya reacciona a ese texto volviendo a consultar la disponibilidad, que es
justo lo que hace falta. Un texto nuevo obligaría a tocar el prompt.

### 5. El dentista sí puede agendar o reagendar fuera de su horario (Dueño, 2026-10-20)

Los dos workflows `(dentista)` no suman la comprobación. **Por qué:** el
dentista decide su agenda ("agendale el sábado"), igual que hoy ya puede
agendar encima de sus propios bloqueos.

## Encargo para el constructor

**Reglas para los 6 workflows:** cambiar solo lo que está escrito acá. No
tocar posiciones (salvo que se pida), credenciales, textos de mensajes ni
nodos que no se nombran. Cada conexión que se saca o se agrega está en la
lista. Lo que haga falta y no esté escrito va a "Decisiones fuera del
encargo".

**Terminó cuando:** los 6 borradores tienen exactamente las conexiones de
abajo, `n8n_validate_workflow` da 0 errores en los 6, y nada está publicado.

### W1 — `Agendar turno` (`mzjO31ZGj9opz0d4`)

**Cambio 1 — modificar `Revalidar slot libre`** (`n8n-nodes-base.postgres`
v2.6). Solo `query`: se agrega el bloque de abajo **entre** el último `)` del
segundo `EXISTS` y `AS ocupado`. `queryReplacement` queda igual
(`$1` dentista_id, `$2` fecha, `$3` hora_inicio, `$4` tratamiento_id).

```sql
OR NOT COALESCE((
  SELECT range_agg(int4range((extract(epoch FROM ha.hora_inicio)/60)::int,
                             (extract(epoch FROM ha.hora_fin)/60)::int))
  FROM horarios_atencion ha
  WHERE ha.dentista_id = $1
    AND ha.dia_semana = extract(isodow FROM $2::date)
) @> int4range(
  (extract(epoch FROM $3::time)/60)::int,
  (extract(epoch FROM $3::time)/60)::int
    + COALESCE((SELECT duracion_minutos FROM tratamientos WHERE id = $4), 0)
), false)
```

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
OR NOT COALESCE((
  SELECT range_agg(int4range((extract(epoch FROM ha.hora_inicio)/60)::int,
                             (extract(epoch FROM ha.hora_fin)/60)::int))
  FROM horarios_atencion ha
  WHERE ha.dentista_id = $1
    AND ha.dia_semana = extract(isodow FROM $2::date)
) @> int4range(
  (extract(epoch FROM $3::time)/60)::int,
  (extract(epoch FROM $3::time)/60)::int
    + COALESCE((SELECT duracion_minutos FROM tratamientos WHERE id = $5), 0)
), false)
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

## Próximos pasos

1. **Revisión de Codex del plan** (lanzada el 2026-10-20 a la noche, `high`,
   `read-only`; resultado en el scratchpad de esa sesión,
   `codex-revision-plan.md`). Si no llegó o se perdió con el `/clear`,
   relanzarla con el texto de `.claude/skills/ciclo/encargos.md`, "Revisión
   del plan", sumando los puntos (a), (b) y (c): orden de ramas en v1, que
   todo camino termine en un `Responder…`, y que ninguna cadena recableada
   lea `$json` de un nodo que se mueve.
2. Incorporar lo que encuentre y pedirle a Dueño el OK (marca la etapa 1).
3. Etapa 2: aviso de tanda abierta (los 6 workflows), re-listar `updatedAt`
   contra el encabezado, `python scripts/respaldar_n8n.py` con los 6 ids, y
   lanzar a Codex a construir (`encargos.md`, "Construir").
4. Etapas 3 a 7 según la skill `ciclo`. En la 7, sumar a
   `auditoria nocturna/patrones.md` la variante del patrón 5 (el orden de las
   ramas paralelas lo decide la posición en el lienzo) y marcar ✅ los temas
   50 y 54 en `hallazgos-documentacion.md`.

## Verificación

Hora de inicio de las pruebas (UTC): —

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
| 10 | — | W1 por ZZ, tratamiento inexistente | `Responder tratamiento no encontrado` (no "no disponible") | nada en `turnos` | no romper (tema 17) |
| 11 | dentista | agendar fuera de su horario ("el sábado a las 10") | Lo agenda | turno + evento | no romper (decisión 5) |
| 12 | todos | `pruebas/casos.md` entero (son 6 workflows) | según cada caso | según cada caso | no romper |

Sacar, cancelar y reagendar son críticos: de los casos 1 a 6 y los de
`casos.md` que los tocan, 2-3 corridas cada uno.
