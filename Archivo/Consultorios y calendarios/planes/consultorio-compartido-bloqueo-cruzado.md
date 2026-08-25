# Consultorio compartido: bloqueo cruzado de turnos (Dentista A/Dentista B)

## Contexto

El fix anterior (`cambios-en-consultorios-y-calendarios.md`, 2026-08-22) fusionó los
calendarios de Google de Dentista A y Dentista B asumiendo que era un cambio puramente
"cosmético" (dónde se ve el evento). Su decisión 2 decía textualmente que "Dentista B y
Dentista A pueden seguir teniendo turnos superpuestos en el mismo horario" — y la
verificación de ese plan probaba exactamente eso como comportamiento correcto.

Dueño corrigió esa suposición: en la realidad, Dentista A y Dentista B **comparten
físicamente el consultorio y la camilla** — atienden "sobre la marcha" (el que llega
primero atiende al paciente), así que no pueden tener turnos confirmados superpuestos
entre sí. Ese supuesto queda revertido acá: ahora un turno de Dentista A debe bloquear la
misma franja para Dentista B, y viceversa. El paciente sigue sin enterarse de nada de
esto — sigue pidiendo turno por nombre de dentista, nunca por consultorio.

El filtro "solo mi propio dentista" no vive en un solo lugar sino en 4 nodos Postgres
distintos, repartidos en 3 workflows de n8n. No hay ningún concepto de "consultorio"
en el schema de Supabase hoy.

## Decisiones (con el porqué)

### 1. Modelo de consultorio: columna nueva `clientes.consultorio_id`
En vez de reusar `google_calendar_id` (que ya está igualado entre Dentista A y Dentista B)
como proxy de "comparten sala", se agrega una columna nueva y explícita.

**Por qué**: `google_calendar_id` está pensado para "a qué calendario de Google va el
evento" — un concepto visual, no de disponibilidad real. Mezclar ambos significa que
el día que se reorganicen los calendarios de Google sin tocar la asignación física de
salas (o al revés), la lógica de disponibilidad se rompería en silencio.
`consultorio_id` es explícito y fácil de extender el día que Dentista D sume un
compañero real.

### 2. Un bloqueo propio (`Bloquear horario`) NO reserva la sala para el compañero
Si Dentista A se bloquea (vacaciones, trámite personal), Dentista B puede seguir atendiendo
en esa franja sin problema.

**Por qué**: el bloqueo significa "yo no trabajo esa franja", no "la sala queda
inutilizable" — coincide con "atienden sobre la marcha". Consecuencia directa: **no
hace falta tocar "Bloquear horario" ni la cascada "Detectar turnos afectados" →
"Renegociación de turno"** — esos workflows quedan exactamente como están. El fix se
acota a los 4 puntos donde se chequean `turnos` (no `bloqueos_agenda`) contra otro
dentista.

### 3. El fix es un cambio de queries en n8n + una columna nueva en Supabase, no un cambio de prompt
`prompt-cerebro.md` (pipeline 2, paso 4) ya hace "chequeo cruzado obligatorio" contra
los demás dentistas llamando de nuevo a "Consultar disponibilidad" por cada uno. Una
vez que esa tool devuelva los horarios correctos, el prompt automáticamente deja de
ofrecer a Dentista B como alternativa en un horario que Dentista A ya tiene ocupado, sin
que haga falta tocar una palabra del prompt.

## Alcance

**Incluido:**
- Columna `clientes.consultorio_id`, asignada a Dentista A/Dentista B (mismo valor) y a
  Dentista D (valor distinto, solo).
- 4 queries Postgres en 3 workflows de n8n, para que el chequeo de turnos ocupados
  cruce entre dentistas del mismo consultorio.

**Explícitamente fuera de esta etapa:**
- `Bloquear horario` / `Detectar turnos afectados` — sin cambios (decisión 2).
- Dentista C — sigue sin tocarse, agenda en papel aparte.
- Dentista D sigue solo en su consultorio — no hay compañero real todavía.
- Gaps preexistentes, no introducidos por este fix: no hay constraint único a nivel
  Postgres contra turnos superpuestos (protección 100% a nivel aplicación, ya era así
  antes); `Revalidar slot libre` no chequea `bloqueos_agenda`, solo `Consultar
  disponibilidad` lo hace.

## Próximos pasos

1. **Dueño — Supabase (SQL Editor):**
   ```sql
   ALTER TABLE clientes ADD COLUMN consultorio_id integer;

   UPDATE clientes SET consultorio_id = 1 WHERE id IN (9, 10);  -- Dentista A, Dentista B
   UPDATE clientes SET consultorio_id = 2 WHERE id = 12;        -- Dentista D
   -- Dentista C (id 11) queda con consultorio_id NULL a propósito — sin tocar.
   ```

2. **Dueño — n8n (UI, modo profesor):** reemplazar el SQL de 4 nodos. Patrón común: el
   `WHERE dentista_id = $1` de cada uno pasa a `WHERE dentista_id IN (subquery)`,
   donde la subquery devuelve siempre al propio dentista ($1) más cualquiera que
   comparta su `consultorio_id` (con guarda contra `NULL`, para que un dentista sin
   consultorio asignado siga viéndose a sí mismo sin arrastrar a nadie más).

   **a) "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`), nodo `Turnos ocupados del día`:**
   ```sql
   SELECT hora_inicio, hora_fin
   FROM turnos t
   WHERE t.fecha = $2
     AND t.estado = 'confirmado'
     AND ($3::int IS NULL OR t.id <> $3)
     AND t.dentista_id IN (
       SELECT id FROM clientes c2
       WHERE c2.id = $1
          OR (c2.consultorio_id IS NOT NULL
              AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
     )
   UNION ALL
   SELECT hora_inicio, hora_fin
   FROM bloqueos_agenda
   WHERE dentista_id = $1
     AND fecha = $2
   ORDER BY hora_inicio
   ```
   (el `UNION ALL` con `bloqueos_agenda` queda igual, solo por el propio dentista —
   decisión 2). `queryReplacement` no cambia.

   **b) "Agendar turno" (`mzjO31ZGj9opz0d4`), nodo `Revalidar slot libre`:**
   ```sql
   SELECT EXISTS (
     SELECT 1
     FROM turnos t
     WHERE t.fecha = $2
       AND t.estado = 'confirmado'
       AND t.hora_inicio = $3
       AND t.dentista_id IN (
         SELECT id FROM clientes c2
         WHERE c2.id = $1
            OR (c2.consultorio_id IS NOT NULL
                AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
       )
   ) AS ocupado
   ```

   **c) "Reagendar turno" (`ffX2QZ5G98mx0J4U`), nodo `Revalidar slot libre`:**
   ```sql
   SELECT EXISTS (
     SELECT 1
     FROM turnos t
     WHERE t.fecha = $2
       AND t.estado = 'confirmado'
       AND t.hora_inicio = $3
       AND t.id <> $4
       AND t.dentista_id IN (
         SELECT id FROM clientes c2
         WHERE c2.id = $1
            OR (c2.consultorio_id IS NOT NULL
                AND c2.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1))
       )
   ) AS ocupado
   ```

   **d) "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`), nodo `Revalidar slot libre`:**
   Misma query que (c), texto idéntico.

   **Sin cambios**: `Insertar turno` / `Actualizar turno`, `Calcular slots libres`,
   `Bloquear horario`, `Detectar turnos afectados`, `Renegociación de turno`,
   `Sincronizar turno con Calendar`, y ningún prompt.

3. **Dueño**: avisar a Claude cuando los pasos 1 y 2 estén hechos, para correr la
   ronda de Verificación de abajo.

## Verificación

1. Pedir un turno con Dentista B a una hora en la que Dentista A ya tiene un turno
   confirmado ese día → debe rechazarse/no ofrecerse esa hora.
2. Al revés: pedir un turno con Dentista A a una hora en la que Dentista B ya tiene un
   turno confirmado → debe rechazarse/no ofrecerse esa hora.
3. Intentar reagendar un turno de Dentista A hacia una hora ya ocupada por un turno
   confirmado de Dentista B (y viceversa) → debe rechazarse.
4. Pedir un turno con Dentista A a una hora libre para ambos → debe agendarse sin
   problema (no debe quedar todo bloqueado por error).
5. Que Dentista A se bloquee una franja (`Bloquear horario`) y confirmar que Dentista B
   puede seguir agendando/atendiendo en esa misma franja (confirma decisión 2).
6. Pedir un turno con Dentista D → sigue funcionando igual que antes.
7. Que Dentista A y Dentista B prueben "Consultar agenda propia" → cada uno debe seguir
   viendo solo sus propios turnos.
8. Repetir el pipeline 2 del "Cerebro del agente" (chequeo cruzado entre dentistas)
   pidiendo un tratamiento sin especificar dentista, en un horario donde Dentista A está
   ocupado — confirmar que ya no ofrece a Dentista B como alternativa en esa misma
   hora.
