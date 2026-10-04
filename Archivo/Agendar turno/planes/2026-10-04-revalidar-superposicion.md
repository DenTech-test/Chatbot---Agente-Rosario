> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** cerrado (7 ✅, 2026-10-05) — 4. Probar (inicio 2026-10-04T18:54:57Z) — borrador 19/19 ✅; **PUBLICADOS los 4 (04/10 ~19:18 UTC, OK Dueño)**; bandeja después de publicar ✅ (A3-A4, A7, A8, B2, R1, R2; ver "Resultados después de publicar"); base limpia. Sigue etapa 5 (monitor Codex) y 7
> - Versiones activas nuevas: `Agendar turno` `6b7d0b29-…`, `Agendar turno (dentista)` `c859501a-…`, `Reagendar turno` `7aa264b1-…`, `Reagendar turno (dentista)` `30b18c98-…`. Para volver atrás: `restore_workflow_version` o los respaldos `<id>-2026-10-04-1529.json` (antes del cambio; el de `Reagendar turno` previo al tema 20 es `-1121.json`).
> - **Cerrado:** plan archivado con OK de Dueño (2026-10-05) y ruta archivada puesta en los temas 20 y 22 de hallazgos. Documentar ✅ (Codex, 2026-10-05; ver "Documentación"). Monitor ✅ (6/6, 0 errores), patrones y casos ✅, temas 20 y 22 ✅ en hallazgos.
> **Validar:** ✅ vuelta 1, revisor Sonnet "Coincide" (solo cambió `Revalidar slot libre`; patrones 12 y 20 ya reconocidos, 1 = tema 36).
> - [x] 1 Planificar (OK Dueño 2026-10-04; 2 revisiones de Codex incorporadas)
> - [x] 2 Construir · [x] 3 Validar · [x] 4 Probar (borrador 19/19 + bandeja 7/7) · [x] 5 Monitorear (Codex 6/6 ✅)
> - [x] 6 Corregir (no hizo falta, 0 rondas) · [x] 7 Cerrar y aprender
> **Construir:** ✅ Codex 04/10 ~18:30 UTC, "Decisiones fuera del encargo: Ninguna"; validación igual a la línea de base (1/7/0/5). Respaldos antes `<id>-2026-10-04-1529.json`, después (borrador) `<id>-2026-10-04-1532.json`.
> **Workflows del encargo** (updatedAt al planificar, 2026-10-04):
> - `Agendar turno` (`mzjO31ZGj9opz0d4`, 2026-10-02T21:00:03.333Z)
> - `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, 2026-10-03T02:28:37.899Z)
> - `Reagendar turno` (`ffX2QZ5G98mx0J4U`, 2026-10-04T14:21:45.094Z; borrador con el tema 20 ya aplicado, sin publicar)
> - `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-10-03T03:36:53.345Z)

# `Revalidar slot libre`: frenar superposiciones, no solo la misma hora (tema 22)

## Contexto

Temas 20 y 22 de `hallazgos-documentacion.md`. Los cuatro flujos que crean o
mueven un turno tienen un nodo `Revalidar slot libre`: la última barrera antes
de escribir, por si el horario se ocupó entre que el bot lo ofreció y el
paciente (o el dentista) confirmó. Hoy solo detecta un turno que **empiece a la
misma hora exacta**:

- Hay un turno de 10:30 a 11:00. Alguien pide 10:00 con un tratamiento de 60
  min (10:00-11:00). Se pisan, pero 10:00 ≠ 10:30 → lo deja pasar.

`Consultar disponibilidad` (`O0HPAy2gzbT3uveh`) sí mira superposiciones (y
bloqueos), así que normalmente el bot ni ofrece ese horario. El hueco queda
cuando (a) otro turno entra entre la consulta y el "sí", o (b) el agente
propone una hora sin consultar disponibilidad.

Tema 20 (hecho el 04/10 en el borrador de `Reagendar turno`, sin publicar):
le faltaba el cruce por consultorio compartido. Se publica junto con esto.

## Alcance

- Entra: la query y el `queryReplacement` de `Revalidar slot libre` en los 4
  workflows; en los 2 del paciente, también los bloqueos de agenda
  (decisión 3). Nada más.
- No entra: bloqueos en los flujos del dentista, cambios de conexiones,
  prompts, `Consultar disponibilidad`.

## Decisiones (con el porqué)

### 1. Superposición calculada en SQL, con la duración del tratamiento

Un turno existente choca si `t.hora_inicio < fin_nuevo AND t.hora_fin >
inicio_nuevo`, donde `fin_nuevo = inicio_nuevo + duracion_minutos` del
tratamiento. La duración se lee con una subconsulta a `tratamientos` dentro de
la misma query: así no hay que mover `Duración del tratamiento` antes del
`Revalidar` ni cambiar conexiones. Es la misma regla que usa
`Calcular slots libres` de `Consultar disponibilidad` (`inicio < o.fin && fin >
o.inicio`).

Turnos pegados no chocan: uno que termina 10:00 y otro que empieza 10:00 están
bien (comparación estricta).

### 2. Se conserva la comparación de hora exacta como red

`t.hora_inicio = inicio_nuevo OR (superposición)`. Si el tratamiento no
existiera, la duración da `NULL`, la superposición da `NULL` y sin esta red se
perdería hasta el chequeo que hay hoy. Con la red, nunca queda peor que hoy.

### 3. Bloqueos de agenda: solo en los flujos del paciente

(Decidido con Dueño el 04/10.) `Consultar disponibilidad` ya descuenta los
bloqueos, pero queda una ventana: el bot ofrece un horario, el dentista lo
bloquea, y el paciente confirma. `Bloquear horario` (`pysarHA4RAN2DVit`) llama
a `Detectar turnos afectados` una vez por cada tramo que inserta (`mode: each`),
justo después de crearlo, y no hay ningún barrido posterior: no ve un turno que
todavía no existe. El turno queda
adentro del bloqueo y nadie avisa a nadie. Con el cambio, el paciente recibe
"ese horario ya no está disponible" y el agente ofrece otro.

- **Solo paciente** (`Agendar turno` y `Reagendar turno`): los dos flujos del
  dentista quedan como están, para no cambiarle nada al dentista. Ojo: por
  WhatsApp el Asesor ya no le ofrece horarios bloqueados (consulta
  disponibilidad); lo que se conserva es que el sub-workflow no se lo impida.
  Esta diferencia paciente/dentista es **intencional**: en la etapa 7 se anota
  en "Decisiones intencionales" de `auditoria nocturna/patrones.md` (patrón
  12), para que una auditoría no proponga igualar los cuatro.
- **Límite que queda:** entre `Revalidar slot libre` y la escritura del turno
  pasan milisegundos; un bloqueo creado justo en ese instante todavía se cuela
  (falta de atomicidad, patrón 20). La ventana baja de minutos a milisegundos;
  cerrarla del todo pediría una restricción en la base y no entra acá.
- **Límite que queda:** un turno que cruce la medianoche (`time + interval` da
  la vuelta) no se compara bien. No pasa con el horario de atención y ya
  pasaba antes; no entra acá.
- **Renegociación:** `Renegociación de turno` usa el mismo `Reagendar turno`.
  Se chequea el horario **nuevo**, así que el turno original (adentro del
  bloqueo) no la traba, y además no puede mudarse a otro horario bloqueado.
- **Bloqueo personal:** se mira solo el del dentista del turno, no el del otro
  dentista del consultorio, igual que `Consultar disponibilidad`.
- **Días completos y partidos:** se guardan como `00:00:00-23:59:59` o en 2
  filas (`00:00-09:00` + `09:00-23:59:59`). No hay horas `null` ni estado.
- **Pegado:** un turno que termina justo cuando empieza el bloqueo pasa.
- **Red:** si la hora de inicio cae adentro de un bloqueo, frena aunque falte
  la duración (tratamiento inexistente).
- **Respuesta:** la misma que con un turno ocupado (`ocupado: true`). No cambia
  ningún prompt.

### 4. Misma parte de turnos en los cuatro

Mismo cruce por consultorio (`t.dentista_id IN (…)`) y misma regla de
superposición. Solo cambian los parámetros: los de agendar no tienen turno que
excluir; los de reagendar excluyen el propio (`t.id <> $4`). Los dos del
paciente suman además la parte de bloqueos (decisión 3).

### 5. `queryReplacement` como lista

Los dos `Agendar` hoy usan la forma texto separada por comas
(`{{ a }},{{ b }},{{ c }}`). Pasan a lista (`={{ [a, b, c, d] }}`), como los de
reagendar: es la forma que no se rompe si un valor trae una coma.

## Investigación

Probado en Supabase, solo lectura, el 04/10, con el turno real de prueba del
dentista que comparte consultorio (09:00-10:00) y la query de abajo escrita con
valores: 08:30 + 60 min → ocupado; 09:00 → ocupado; 09:15 → ocupado; 10:00
(pegado al final) → libre; 08:00 + 60 min (termina justo al inicio) → libre;
el propio turno excluido → libre; otro consultorio → libre; otro día → libre;
tratamiento inexistente a la misma hora → ocupado (la red de la decisión 2).

Parte de bloqueos, también en solo lectura el 04/10, contra bloqueos reales del
dentista 9: 14:00 + 60 min pegado a un bloqueo de 15:00 → libre; 14:30 + 60 →
bloqueado; 19:00 adentro → bloqueado; día completo → bloqueado; día partido,
08:30 + 60 → bloqueado; otro dentista del consultorio → libre; tratamiento
inexistente con inicio adentro → bloqueado, con inicio antes → libre; día sin
bloqueo → libre. 9 de 9.

## Encargo para el constructor

**Workflows:** los 4 del encabezado. En cada uno se cambia **un solo nodo**:
`Revalidar slot libre` (`n8n-nodes-base.postgres`, v2.6), parámetros `query` y
`options.queryReplacement`. **No tocar:** `operation` (`executeQuery`), la
credencial, settings, posición, ningún otro nodo, ninguna conexión.
**Terminó cuando:** los 4 borradores tienen la query y el `queryReplacement`
de abajo letra por letra, y `n8n_validate_workflow` de los 4 no suma errores
nuevos. **Línea de base (04/10, antes del cambio):** 1, 7, 0 y 5 errores en
`Agendar turno`, `Agendar turno (dentista)`, `Reagendar turno` y
`Reagendar turno (dentista)`; ninguno es de `Revalidar slot libre` (versiones
fuera del catálogo del validador y la heurística que toma
`Responder error de sincronización` por salida de error). Tienen que quedar
los mismos.

Como `queryReplacement` está dentro de `options`, usar
`updateNodeParameters` con `parameters` = `{ operation, query, options: {
queryReplacement } }` completo (no hay otras claves en `options` hoy:
comprobarlo antes; si hubiera, conservarlas).

### Cambio 1 — `Agendar turno` (`mzjO31ZGj9opz0d4`), `Revalidar slot libre` (id `b77f82a7-fd5f-4f53-a095-2c1f3a3d028a`)

| Parámetro | Valor |
|---|---|
| `query` | SQL "agendar paciente" de abajo |
| `options.queryReplacement` | `={{ [$json.dentista_id, $json.fecha, $json.hora_inicio, $json.tratamiento_id] }}` |

### Cambio 2 — `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`), `Revalidar slot libre` (id `b41c177d-b459-40e8-84ff-b92521e82041`)

| Parámetro | Valor |
|---|---|
| `query` | SQL "agendar dentista" de abajo (sin bloqueos) |
| `options.queryReplacement` | el mismo del cambio 1 |

### Cambio 3 — `Reagendar turno` (`ffX2QZ5G98mx0J4U`), `Revalidar slot libre` (id `9c952e5d-a4f1-4a73-a700-e901c3e05cb5`)

| Parámetro | Valor |
|---|---|
| `query` | SQL "reagendar paciente" de abajo |
| `options.queryReplacement` | `={{ [$('Traer turno').item.json.dentista_id, $('Reagendar turno').item.json.nueva_fecha, $('Reagendar turno').item.json.nueva_hora_inicio, $('Reagendar turno').item.json.turno_id, $('Traer turno').item.json.tratamiento_id] }}` |

### Cambio 4 — `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`), `Revalidar slot libre` (id `481c359c-657c-4162-849b-3e249fc8c351`)

| Parámetro | Valor |
|---|---|
| `query` | SQL "reagendar dentista" de abajo (sin bloqueos) |
| `options.queryReplacement` | el mismo del cambio 3 (en este workflow el trigger también se llama `Reagendar turno` y `Traer turno` trae `tratamiento_id`) |

**SQL "agendar dentista"** ($1 dentista, $2 fecha, $3 hora de inicio, $4
tratamiento):

```sql
SELECT EXISTS (
  SELECT 1
  FROM turnos t
  WHERE t.fecha = $2::date
    AND t.estado = 'confirmado'
    AND (
      t.hora_inicio = $3::time
      OR (
        t.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $4))
        AND t.hora_fin > $3::time
      )
    )
    AND t.dentista_id IN (
      SELECT id FROM clientes c2
      WHERE c2.id = $1
         OR (c2.consultorio_id IS NOT NULL
             AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
    )
) AS ocupado
```

**SQL "agendar paciente"** (mismos parámetros; la de arriba más los bloqueos
del dentista):

```sql
SELECT EXISTS (
  SELECT 1
  FROM turnos t
  WHERE t.fecha = $2::date
    AND t.estado = 'confirmado'
    AND (
      t.hora_inicio = $3::time
      OR (
        t.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $4))
        AND t.hora_fin > $3::time
      )
    )
    AND t.dentista_id IN (
      SELECT id FROM clientes c2
      WHERE c2.id = $1
         OR (c2.consultorio_id IS NOT NULL
             AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
    )
)
OR EXISTS (
  SELECT 1
  FROM bloqueos_agenda b
  WHERE b.dentista_id = $1
    AND b.fecha = $2::date
    AND (
      (b.hora_inicio <= $3::time AND b.hora_fin > $3::time)
      OR (
        b.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $4))
        AND b.hora_fin > $3::time
      )
    )
) AS ocupado
```

**SQL "reagendar dentista"** ($1 dentista, $2 fecha nueva, $3 hora nueva, $4
turno que se mueve, $5 tratamiento):

```sql
SELECT EXISTS (
  SELECT 1
  FROM turnos t
  WHERE t.fecha = $2::date
    AND t.estado = 'confirmado'
    AND t.id <> $4
    AND (
      t.hora_inicio = $3::time
      OR (
        t.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $5))
        AND t.hora_fin > $3::time
      )
    )
    AND t.dentista_id IN (
      SELECT id FROM clientes c2
      WHERE c2.id = $1
         OR (c2.consultorio_id IS NOT NULL
             AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
    )
) AS ocupado
```

**SQL "reagendar paciente"** (mismos parámetros; la de arriba más los bloqueos
del dentista):

```sql
SELECT EXISTS (
  SELECT 1
  FROM turnos t
  WHERE t.fecha = $2::date
    AND t.estado = 'confirmado'
    AND t.id <> $4
    AND (
      t.hora_inicio = $3::time
      OR (
        t.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $5))
        AND t.hora_fin > $3::time
      )
    )
    AND t.dentista_id IN (
      SELECT id FROM clientes c2
      WHERE c2.id = $1
         OR (c2.consultorio_id IS NOT NULL
             AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
    )
)
OR EXISTS (
  SELECT 1
  FROM bloqueos_agenda b
  WHERE b.dentista_id = $1
    AND b.fecha = $2::date
    AND (
      (b.hora_inicio <= $3::time AND b.hora_fin > $3::time)
      OR (
        b.hora_inicio < $3::time + make_interval(mins => (SELECT duracion_minutos FROM tratamientos WHERE id = $5))
        AND b.hora_fin > $3::time
      )
    )
) AS ocupado
```

### Conexiones

Ninguna cambia.

## Verificación

Hora de inicio de las pruebas: (se anota en la etapa 4).

Preparación: la de `pruebas/casos.md` (verificada 04/10: base limpia).

**Antes de publicar, por el borrador** (`ZZ Probar sub-workflow`, `manual`,
body `{workflowId, inputs}`). Paciente de prueba (35), dentista de prueba (36,
sin consultorio, calendario de pruebas). Fecha de prueba `F` = un martes a
miércoles futuro sin turnos del 36 (el 04/10: `2026-10-13`). Tratamientos: 1 =
60 min, 3 = 30 min, 5 = 120 min. Los casos van **en orden**: los libres crean o
mueven los turnos `A` y `B` que usan los siguientes. Pasan por el nodo real, o
sea que prueban también el `queryReplacement` y las dos formas de hora.

| # | Workflow (borrador) | `inputs` | Esperado | Base / Calendar | Prueba |
|---|---|---|---|---|---|
| P1 | `Agendar turno` | `{cliente_id:35, dentista_id:36, tratamiento_id:1, fecha:F, hora_inicio:"10:00"}` | éxito | turno `A` 10:00-11:00 `confirmado`, con `google_event_id` | libre, hora sin segundos |
| P2 | `Agendar turno` | igual, `tratamiento_id:5, hora_inicio:"09:00"` | `Responder no dispobible` | sin turno nuevo | se superpone empezando antes (09-11 vs A) |
| P3 | `Agendar turno (dentista)` | `{…36, tratamiento_id:3, fecha:F, hora_inicio:"10:30:00"}` | `Responder no dispobible` | sin turno nuevo | empieza dentro de A, hora con segundos |
| P4 | `Agendar turno (dentista)` | igual, `hora_inicio:"11:00"` | éxito | turno `B` 11:00-11:30 + aviso al paciente con fecha legible | pegado al final de A → libre |
| P5 | `Reagendar turno` | `{cliente_id:35, turno_id:A, nueva_fecha:F, nueva_hora_inicio:"10:30"}` | "Ese horario ya no está disponible" | A sin cambios | choca con B; se ignora a sí mismo |
| P6 | `Reagendar turno` | igual, `nueva_hora_inicio:"09:30"` | éxito | A pasa a 09:30-10:30, evento movido | solo se superpone consigo mismo → libre |
| P7 | `Reagendar turno (dentista)` | `{dentista_id:36, turno_id:B, nueva_fecha:F, nueva_hora_inicio:"10:00"}` | `horario no disponible` | B sin cambios | choca con A (09:30-10:30) |
| P8 | `Reagendar turno (dentista)` | igual, `nueva_hora_inicio:"09:00"` | éxito | B pasa a 09:00-09:30 + aviso legible | pegado al inicio de A → libre |
| P9 | `Agendar turno` | `{cliente_id:35, dentista_id:<dentista que comparte consultorio con el turno de prueba existente>, tratamiento_id:1, fecha:<su fecha>, hora_inicio:<30 min antes>}` | `Responder no dispobible` | sin turno nuevo | cruce por consultorio + superposición |
| P10 | `Reagendar turno` | `{cliente_id:35, turno_id:999999, nueva_fecha:F, nueva_hora_inicio:"12:00"}` | `Edit Fields` (`turno_no_encontrado`) | — | no romper (A10) |
| P11 | `Reagendar turno (dentista)` | `{dentista_id:36, turno_id:999999, …}` | `Edit Fields` | — | no romper (B10) |
| P12 | SQL de solo lectura | los 9 casos de "Investigación" + uno con un turno `cancelado` en el horario | igual que en Investigación; el cancelado no bloquea | — | filtros que se conservan |

**Bloqueos.** Antes de P13: un bloqueo del dentista 36 en `F` de 14:00 a 16:00
con `db.py` (sin evento de Calendar). Si `claude_pruebas` no tiene permiso en
`bloqueos_agenda`, se crea por el Asesor como en B6 (`bloqueame el <F> de 14 a
16`); en ese rango no hay turnos, así que no abre renegociación.

| # | Workflow (borrador) | `inputs` | Esperado | Base / Calendar | Prueba |
|---|---|---|---|---|---|
| P13 | `Agendar turno` | `{cliente_id:35, dentista_id:36, tratamiento_id:1, fecha:F, hora_inicio:"13:30"}` | `Responder no dispobible` | sin turno nuevo | paciente: pisa el inicio del bloqueo |
| P13b | `Agendar turno` | igual, `tratamiento_id:3, hora_inicio:"14:00"` | `Responder no dispobible` | sin turno nuevo | empieza justo cuando empieza el bloqueo |
| P14 | `Agendar turno (dentista)` | `{…36, tratamiento_id:3, fecha:F, hora_inicio:"14:30"}` | éxito | turno `C` 14:30-15:00 | el sub-workflow del dentista no lo impide |
| P14b | `Reagendar turno (dentista)` | `{dentista_id:36, turno_id:B, nueva_fecha:F, nueva_hora_inicio:"15:00"}` | éxito | B pasa a 15:00-15:30 + aviso | ídem para reagendar (pegado a C) |
| P15 | `Reagendar turno` | `{cliente_id:35, turno_id:A, nueva_fecha:F, nueva_hora_inicio:"15:30"}` | "Ese horario ya no está disponible" | A sin cambios | paciente: adentro del bloqueo |
| P15b | `Reagendar turno` | igual, `nueva_hora_inicio:"13:30"` | "Ese horario ya no está disponible" | A sin cambios | 13:30-14:30: solo lo frena el bloqueo, usando la duración (`$5`); termina pegado a C |
| P15c | `Reagendar turno` | igual, `nueva_hora_inicio:"16:00"` | éxito | A pasa a 16:00-17:00, evento movido | empieza justo cuando termina el bloqueo → libre |
| P16 | `Agendar turno` | `{cliente_id:35, dentista_id:36, tratamiento_id:1, fecha:F, hora_inicio:"13:00"}` | éxito | turno `D` 13:00-14:00 | termina justo cuando empieza el bloqueo → libre |

Día completo, varios tramos y bloqueo del otro dentista del consultorio quedan
cubiertos por la SQL de "Investigación" (P12); la lógica es la misma consulta.

Limpieza del borrador: cancelar A y D con `Cancelar turno`, B y C con
`Cancelar turno (dentista)` (borran los eventos); borrar el bloqueo de prueba
(con `db.py`, o por el Asesor si se creó así); después la `## Limpieza` de
`pruebas/casos.md`.

**Después de publicar (con OK de Dueño), por la bandeja:** A3 + A4, A7, B2 y
A8 de `pruebas/casos.md`, más dos casos de renegociación, y la limpieza. Si
algo falla: `restore_workflow_version` o los respaldos.

- **R1 — reagendo exitoso en la renegociación:** D1 (bloqueo del día del turno
  de B2, se abre la renegociación `pendiente`) → paciente: `pasalo al <M+1
  semana> a las 11` → `sí`. Esperado: el turno queda con la fecha nueva y la
  fila de `renegociaciones_activas` se cierra.
- **R2 — destino bloqueado antes del "sí":** con otro turno de prueba del 36
  en una fecha `G`, abrir otra renegociación bloqueando `G` por el Asesor
  (verificar la fila `pendiente` antes de seguir). Paciente: pide un horario
  libre en `G+7`; antes del `sí`, bloquear ese horario con `db.py`; `sí`.
  Esperado: `Reagendar turno` devuelve "no disponible", el turno y su evento no
  cambian, la renegociación sigue `pendiente` y el agente ofrece otro horario.
- D3 (cancelar dentro de la renegociación) no se corre: no pasa por ningún
  nodo que cambie.

R1 y R2 son casos nuevos: se agregan a `pruebas/casos.md` en la etapa 7.

### Resultados (04/10, desde 18:54 UTC)

**Bloqueo externo:** la credencial OAuth de Google Calendar está desconectada
("needs to be reconnected", ejec. 11296 de `Sincronizar turno con Calendar`).
Todo lo que escribe en Calendar falla (agendar → turno en `error` + Telegram;
reagendar → revierte). Afecta a producción, no solo a esta prueba. Lo
reconecta Dueño.

Por eso los turnos `A` (141, 10:00-11:00) y `B` (142, 11:00-11:30) se
sembraron con `db.py`, sin evento. Bloqueo de prueba: 53 (14:00-16:00).

- ✅ P2 (ejec. 11300), P3 (11302), P5 (11304), P7 (11306), P9 (11308):
  "Ese horario ya no está disponible".
- ✅ P10 (11310), P11 (11312): `turno_no_encontrado`.
- ✅ P13 (11325), P13b (11327), P15 (11329), P15b (11331, 13:30-14:30: solo
  lo frena el bloqueo): "no disponible".
- ✅ chequeo libre (`ocupado: false`) en los 4: P1 (11295, agendar
  paciente), P4 variante 11:30 (11314, agendar dentista, turno 143 `error`),
  P6 (11317, reagendar paciente, revertido), P8 variante 09:30 pegado a A
  (11322, reagendar dentista, revertido). Después falló Calendar (esperado con
  la credencial caída).
- ⚠️ 11319 (P8 en paralelo con P6) dio `ocupado: true` por la carrera de la
  prueba (A estaba movido a 09:30 en ese momento); repetido solo → ✅ 11322.
  Las pruebas que mueven turnos van de a una.
- Dueño reconectó la credencial (04/10 ~19:10 UTC). Sin fallas después:
  - ✅ P16 (ejec. 11332): turno 144 13:00-14:00 `confirmado` con evento
    (éxito completo de agendar paciente, pegado al bloqueo).
  - ✅ P14 (11335): el dentista agenda dentro de su bloqueo, turno 145 con
    evento; aviso al paciente legible ("martes 13 de octubre a las 14:30").
  - ✅ P14b (11339): el dentista mueve B a 15:00 dentro del bloqueo, con evento;
    aviso legible.
  - ✅ P15c (11343): A pasa a 16:00-17:00 (pegado al final del bloqueo), con
    evento.
- **19/19 ✅.** Limpieza: 141, 142, 144 y 145 cancelados por `Cancelar turno`
  (eventos borrados, `Sincronizar…` en success); 141-145 y el bloqueo 53
  borrados con `db.py`. Preparación de `casos.md` vuelve a dar 0 filas.
- Efecto colateral: P4 con la credencial caída mandó un Telegram "Falló la
  sincronización… turno 143" (prueba, no real).

### Resultados después de publicar, por la bandeja (04/10, desde 19:21:26 UTC)

`<M>` = miércoles 7/10. El bot no ofrece al dentista 36 a los pacientes, así
que A3-A8 se corrieron con el dentista real id 9 ("Dentista A", consultorio 1 compartido): pasa por
el cruce de consultorio. 0 ejecuciones en error en toda la corrida.

- ✅ A3 + A4: turno 146 (dentista 9, 7/10 10:00-11:00) `confirmado` con
  evento (`Agendar turno` 11364). Agendó sin pedir "sí".
- ✅ A7: 146 pasa al 14/10 10:00, evento cargado, 2 filas en
  `turnos_eventos` (`Reagendar turno` 11377). Pidió confirmación dos veces
  (ya pasaba en la línea de base; no es de este cambio).
- ✅ A8: 146 `cancelado`, evento borrado (11386 + `Sincronizar…` 11387).
- ✅ B2: turno 147 (dentista 36, 7/10 11:00-12:00) con evento; aviso al
  paciente legible ("el miércoles 7 de octubre a las 11:00").
- ✅ R1: D1 (bloqueo 54, día completo) → renegociación 30 `pendiente`, conv.
  50 → paciente `pasalo al miércoles 14 a las 11` → `sí` → 147 al 14/10
  11:00 con evento y la renegociación queda `resuelta`. D1 pidió
  confirmación dos veces y los mensajes llegaron desordenados (hallazgo R7, de
  antes).
- ✅ R2: bloqueo del 14/10 por el Asesor → renegociación 31 `pendiente` →
  paciente pide el 21/10 11:00 ("está disponible") → bloqueo 56 (21/10
  11:00-12:00) con `db.py` → `sí` → "Uy, justo se ocupó ese horario. Tengo el
  miércoles 21 a las 10, 12 o 12:30". `Revalidar slot libre` → `ocupado:
  true` (`Reagendar turno` 11462); 147 sin cambios (14/10 11:00, mismo
  evento) y la renegociación 31 sigue `pendiente`.
- Limpieza: renegociaciones 30-31 borradas; 147 cancelado por el paciente
  (evento borrado, `Sincronizar…` 11472); 146-147 y los bloqueos 54-56
  borrados con `db.py`. Preparación de `casos.md` da 0 filas.

## Parte de monitoreo — pruebas desde 2026-10-04 19:18

Codex (`gpt-6.1-sol`, `medium`, `read-only`), corrido el 2026-10-05.
- ✅ A3+A4 — ejec. 11364
- ✅ A7 — ejec. 11377
- ✅ A8 — ejec. 11386 + 11387
- ✅ B2 — ejec. 11399
- ✅ R1 — ejec. 11430
- ✅ R2 — ejec. 11462

Errores sueltos: ninguno. Uso real posterior: ninguno (hasta 20:59:41Z).

## Aprender (etapa 7)

- Sin fallas en esta vuelta. Lo que una auditoría podría tomar por error
  (bloqueos solo en los flujos del paciente; hora exacta como red) quedó en
  "Decisiones intencionales" de `auditoria nocturna/patrones.md`.
- R1 y R2 pasaron a `pruebas/casos.md` como **D5 y D6** (los nombres R1-R7
  ya se usan para los hallazgos de la línea de base), más la nota del bloque A
  sobre el dentista real de A3-A8 y la corrida del 04/10.

## Documentación (etapa 7)

Codex (`gpt-6.1-sol`, `medium`, `workspace-write`), 2026-10-05, leyendo solo
el nodo `Revalidar slot libre` de cada flujo. **Tokens reales: 80.599**
(estimado antes: 100-200 mil). Tocó las 4 notas `*-revalidar-slot-libre.md`,
3 notas de `index/` (decían "hora exacta") y las 4 filas del node-list con
el `updatedAt` nuevo. Claude revisó el `git diff` y corrió `check_datos.py`
(sin datos reales) y marcó resuelta la pregunta del node-list sobre el cruce
por consultorio perdido en `Reagendar turno` (era el tema 20).

## Fuera de alcance, anotado

- **Tratamiento inexistente** (Codex, punto 7): si el `tratamiento_id` no
  existe y la hora no coincide exacta, la revalidación da libre y después
  `Duración del tratamiento` devuelve 0 filas y corta el flujo sin respuesta
  (patrón 1). Es de antes y no lo empeora este cambio. Va como tema 36 de
  `hallazgos-documentacion.md`.
