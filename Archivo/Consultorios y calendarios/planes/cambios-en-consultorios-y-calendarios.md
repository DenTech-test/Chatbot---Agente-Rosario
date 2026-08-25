# Cambios en consultorios y calendarios

## Contexto

En la reunión con los dentistas (2026-08-22) surgió que Dentista B y Dentista A
comparten físicamente el mismo consultorio. El sistema hoy asume lo
contrario: se crearon 4 calendarios de Google el 2026-07-25, uno por
dentista, porque en ese momento se pensaba que cada uno tenía consultorio
propio. Resultado: un turno con Dentista B y uno con Dentista A aparecen en
calendarios de Google distintos, aunque en la realidad ocupan el mismo
espacio físico.

El objetivo es corregir esto antes de pasarles la prueba a los dentistas,
para que la vean ya actualizada. El paciente no debe notar el cambio: sigue
pidiendo turno por nombre de dentista ("quiero un blanqueamiento con
Dentista A"), nunca por consultorio — es el sistema el que resuelve
internamente a qué calendario va cada turno según el dentista elegido.

## Alcance

**Incluido:**
- Fusionar el calendario de Google de Dentista B con el de Dentista A
  ("Consultorio 1").
- Renombrar el calendario de Dentista D a "Consultorio 2" (sin fusionar con
  nadie más).

**Explícitamente fuera de esta etapa:**
- Dentista C: lleva su agenda en papel aparte, no se toca su calendario
  ni su fila en `clientes` — decisión de Dueño, se retoma más adelante.
- Agregar un segundo dentista a "Consultorio 2": hoy Dentista D queda solo ahí
  — decisión de Dueño (2026-08-22), no hay otro dentista real para
  agrupar todavía.
- Horarios reales por dentista, teléfonos, especialidades: siguen abiertos
  en `today's plan/llenar-datos-consultorio.md`, no se tocan acá.

## Dentistas confirmados (Supabase, tabla `clientes`, rol='dentista')

| id | Nombre | `google_calendar_id` actual | Turnos reales hoy |
|---|---|---|---|
| 9 | Dentista A | `<GCAL_ID_4>` | 20 (18 confirmados con evento en Calendar, 2 cancelados) |
| 10 | Dentista B | `<GCAL_ID_2>` | 0 |
| 11 | Dentista C | `<GCAL_ID_3>` | 0 — sin tocar |
| 12 | Dentista D | `<GCAL_ID_1>` | 0 |

## Decisiones (con el porqué)

### 1. El fix es un cambio de datos en Supabase, no un cambio de flujo n8n
La asignación calendario↔dentista no está hardcodeada en ningún nodo ni
prompt: vive en una sola columna, `clientes.google_calendar_id`, y cada
flujo que crea/actualiza/borra un evento en Google Calendar hace un
`JOIN`/`SELECT` en vivo contra esa columna usando `dentista_id`.

**Por qué**: esto significa que actualizar esa columna alcanza para mover
el destino del evento — no hace falta tocar ningún nodo de los flujos
`Sincronizar turno con Calendar`, `Agendar turno`, `Cancelar turno`,
`Reagendar turno` (ni sus variantes "(dentista)"), `Bloquear horario`, ni
ningún prompt.

### 2. [CORREGIDO — ver `consultorio-compartido-bloqueo-cruzado.md`] Fusionar calendarios no afecta el chequeo de disponibilidad
Esta decisión asumía que Dentista A y Dentista B solo compartían calendario
visual, sin compartir espacio físico. Dueño aclaró después (2026-08-23)
que en realidad comparten consultorio y camilla — no pueden atender al
mismo tiempo. El párrafo original de esta decisión quedaba así:

> `Consultar disponibilidad` filtra los choques de horario exclusivamente
> por `turnos.dentista_id` / `bloqueos_agenda.dentista_id` — nunca lee
> Google Calendar. Esto confirma que Dentista B y Dentista A pueden seguir
> teniendo turnos superpuestos en el mismo horario (cada uno con su propia
> agenda independiente en Supabase) aunque ambos eventos terminen
> reflejados en el mismo calendario visual de Google. La fusión es solo de
> "dónde se ve el evento", no de disponibilidad real.

Esto queda revertido: el fix real (columna `clientes.consultorio_id` +
4 queries en n8n para que el chequeo de turnos cruce entre dentistas del
mismo consultorio) está documentado en
`consultorio-compartido-bloqueo-cruzado.md`.

### 3. Reusar el calendario de Dentista A como "Consultorio 1", no crear uno nuevo
En vez de crear un calendario nuevo y migrar todo a él, se reutiliza el
calendario que Dentista A ya tiene.

**Por qué**: Dentista A ya tiene 18 turnos reales sincronizados (con
`google_event_id` guardado, apuntando a eventos reales). Dentista B no
tiene ningún turno todavía. Crear un calendario nuevo obligaría a recrear
a mano los 18 eventos de Dentista A, con riesgo de que `turnos.google_event_id`
quede apuntando a un evento borrado/inexistente. Reusar el calendario de
Dentista A evita esa migración por completo: solo se mueve la referencia de
Dentista B (que no tiene nada que migrar).

### 4. Dentista D queda solo en "Consultorio 2" por ahora
No se fusiona con nadie más — solo se renombra su calendario actual.

**Por qué**: confirmado con Dueño (2026-08-22, ver `-proceso.md`) que hoy
no hay un segundo dentista real para agrupar con Dentista D — Dentista C
queda excluida de este cambio, y no hay un quinto dentista cargado en el
sistema.

## Próximos pasos

1. **Dueño — Supabase (SQL Editor):**
   ```sql
   UPDATE clientes
   SET google_calendar_id = '<GCAL_ID_4>' -- calendario de Dentista A
   WHERE id = 10 AND rol = 'dentista'; -- Dentista B
   ```
   No hace falta tocar la fila de Dentista A (9), Dentista D (12) ni Dentista C
   (11).
2. **Dueño — Google Calendar (UI):**
   - Renombrar el calendario de Dentista A (termina en `...cd6bf0875`) de
     "Dentista A" a "Consultorio 1".
   - Renombrar el calendario de Dentista D (termina en `...9520cd9ae8`) de
     "Dentista D" a "Consultorio 2".
   - Calendario viejo de Dentista B (termina en `...cd2a59d084c`): queda sin
     uso, no bloquea nada dejarlo — borrarlo es opcional y recién después
     del punto 6 de Verificación.
3. **Dueño**: avisar a Claude cuando el paso 1 y 2 estén hechos, para correr
   la ronda de Verificación de abajo.

## Verificación

- Pedir un turno con Dentista B por WhatsApp (paciente de prueba) y
  confirmar en Google Calendar que el evento aparece en "Consultorio 1"
  (el calendario de Dentista A), no en el viejo calendario de Dentista B.
- [CORREGIDO — ver `consultorio-compartido-bloqueo-cruzado.md`] Este ítem
  decía originalmente: "Pedir un turno con Dentista A el mismo día/hora que el
  de Dentista B del paso anterior, y confirmar que el sistema SÍ permite
  agendarlo (no se bloquean entre sí)". Es la prueba contraria a la
  correcta — Dentista A y Dentista B comparten consultorio físico, así que SÍ
  deben bloquearse entre sí. La verificación real de este comportamiento
  está en `consultorio-compartido-bloqueo-cruzado.md`.
- Cancelar o reagendar el turno de Dentista B creado arriba y confirmar que
  el evento se borra/actualiza correctamente en "Consultorio 1".
- Pedir un turno con Dentista D y confirmar que el evento cae en su
  calendario, ahora renombrado "Consultorio 2".
- Que Dentista A y Dentista B prueben "Consultar agenda propia" y "Bloquear
  horario" como dentistas — confirmar que cada uno sigue viendo solo sus
  propios turnos/bloqueos.
- Confirmar que no queda ningún turno con `google_event_id` apuntando al
  calendario viejo de Dentista B, antes de decidir si borrarlo.
