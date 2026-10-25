# Índice del flujo: Bloquear horario

## Visión global

Sub-workflow invocado como tool por "Asesor dentista" (pipeline 3), para
bloquear un rango de fecha(s)/hora(s) en la agenda de un dentista
(vacaciones, licencias, imprevistos). Calcula qué parte del rango pedido
todavía no está cubierta por un bloqueo existente (cobertura parcial),
inserta solo esos tramos, los refleja en Google Calendar (un evento por
tramo) y dispara "Detectar turnos afectados" para arrancar la cascada de
renegociación con los pacientes que tenían turno en el rango bloqueado.

## Nodos principales

**Cálculo de cobertura parcial**
- `01-trigger-bloquear-horario.md` → recibe el rango pedido.
- `02-chequear-bloqueo-existente.md` → trae los bloqueos existentes que se
  solapan con el rango.
- `03-calcular-tramos-sin-cubrir.md` → resta, día por día, lo que falta
  cubrir.
- `04-if-hay-bloqueo-existente.md` → bifurca según si queda algo por
  insertar.

**Rama principal — bloqueo nuevo/parcial**
- `05-insertar-bloqueo.md` → inserta cada tramo sin cubrir.
- `06-buscar-calendario-del-dentista.md` → busca el `google_calendar_id`.
- `07-crear-evento-bloque-en-google-calendar.md` → crea el evento en Google
  Calendar.
- `08-guardar-google-event-id-en-bloqueo.md` → guarda el `google_event_id`.
- `09-call-detectar-turnos-afectados.md` → dispara la cascada de
  renegociación.
- `10-responder-resultado-del-bloqueo.md` → arma la respuesta final
  (`bloqueo_nuevo`/`bloqueo_parcial`).

**Rama lateral — ya bloqueado**
- `11-bloqueo-ya-existente.md` → responde con `ya_bloqueado: true`, sin
  insertar nada.

## Conexiones y lógica

### Cálculo de cobertura parcial

- **`When Executed by Another Workflow` → `Chequear bloqueo existente`**
  - **Razón**: antes de insertar nada, hace falta saber qué bloqueos
    existentes se solapan con el rango pedido.
  - **Lógica**: `SELECT` con `generate_series` + `CASE WHEN` por
    primer/último día, comparando contra `bloqueos_agenda`.

- **`Chequear bloqueo existente` → `Calcular tramos sin cubrir`**
  - **Razón**: hace falta lógica de fusión de intervalos (bloqueos
    existentes que se tocan entre sí) no expresable con una sola query
    simple.
  - **Lógica**: resta, día por día, la ventana pedida menos los bloqueos
    existentes fusionados. Si no queda ningún tramo sin cubrir, marca
    `ya_bloqueado: true` sobre los bloqueos existentes.

- **`Calcular tramos sin cubrir` → `If: ¿Hay bloqueo existente?`**
  - **Razón**: bifurca según si hay que insertar algo.
  - **Lógica**: condición `{{ $json.ya_bloqueado === true }}`.

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | `$json.ya_bloqueado === true` | `Bloqueo ya existente` |
| Output 1 (false) | tramos a insertar | `Insertar bloqueo` |

### Rama principal — bloqueo nuevo/parcial

- **`Insertar bloqueo` → `Buscar calendario del dentista` → `Crear evento bloque en google calendar` → `Guardar google_event_id en bloqueo`**
  - **Razón**: mismo patrón 1:1 fila-evento que usa `turnos`/
    `google_event_id` — cada tramo insertado en `bloqueos_agenda` se refleja
    como un evento propio en el calendario de Google del dentista.
  - **Lógica**: `Insertar bloqueo` corre un `INSERT` por tramo (rediseñado,
    ya no `generate_series` en la misma sentencia); los 3 nodos siguientes
    corren, cada uno, una vez por tramo.

- **`Guardar google_event_id en bloqueo` → `Call 'Detectar turnos afectados'`**
  - **Razón**: cada tramo bloqueado puede haber dejado turnos confirmados
    "adentro" que ahora hay que renegociar con el paciente.
  - **Lógica**: `Execute Workflow` en `mode: each` — una ejecución de
    "Detectar turnos afectados" por tramo.

- **`Call 'Detectar turnos afectados'` → `Responder resultado del bloqueo`**
  - **Razón**: el `AI Agent` de "Asesor dentista" necesita un resumen único
    (no uno por tramo) para decidir qué decirle al dentista.
  - **Lógica**: junta todos los tramos (`$('Calcular tramos sin
    cubrir').all()`) en un solo ítem con `bloqueo_nuevo: true` y
    `bloqueo_parcial` (`true` si algún tramo tenía un bloqueo previo
    pegado).

### Rama lateral — ya bloqueado

- **`If: ¿Hay bloqueo existente?` → `Bloqueo ya existente`** (rama true)
  - **Razón**: corto circuito — nada nuevo que insertar ni que renegociar.
  - **Lógica**: agrega `ya_bloqueado: true` a los bloqueos existentes que
    cubren el rango, sin tocar la base ni disparar la cascada.

## Estado actual del flujo

- **Implementados**: los 11 nodos, activo y en producción (id
  `pysarHA4RAN2DVit`).
- **En desarrollo**: ninguno.
- **Pendientes**:
  - Sin probar el caso "Google Calendar falla": por diseño la cascada
    sigue igual y el bloqueo queda sin `google_event_id` (notas 07 y 08).
## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Para qué |
|---|---|---|
| `Call 'Detectar turnos afectados'` | Detectar turnos afectados (`QQNHlE4sFH5Lt74l`) | Arrancar la cascada de renegociación de los turnos que quedaron dentro del bloqueo |

## Historial de cambios

- 2026-08-09: workflow creado (rango multi-día ya en el diseño original).
- 2026-08-11: reflejo en Google Calendar (3 nodos), 2 bugs corregidos.
- 2026-08-11 (`renegociacion-turnos.md`, paso 2): enganchado con "Detectar
  turnos afectados" — 9 nodos.
- 2026-09-05 (`Archivo/asesor dentista/planes/2026-09-05-no-atiendo-ese-dia.md`,
  paso 3): `Bloqueo ya existente` colgado de la rama `true` del `If`, que
  estaba vacía (corto circuito simple, sin cobertura parcial), y `onError:
  continueRegularOutput` en `Crear evento bloque en google calendar`.
- 2026-10-25: notas 07, 08 y 11 corregidas (fechas, `RETURNING id`, qué
  pasa si falla Calendar); sin cambios en n8n (updatedAt
  2026-10-16T20:54:55.018Z).
- 2026-09-2x (`plan maestro de mejora/cobertura-parcial-bloqueo.md`):
  `Calcular tramos sin cubrir` y `Responder resultado del bloqueo`
  agregados; `Insertar bloqueo` rediseñado de `generate_series` a `INSERT`
  por tramo — 11 nodos.
- 2026-09-24 (L5, operación `documentacion-flujos.md`): índice reescrito
  completo en `index/3-Dentista/`, a partir de las 11 notas verificadas
  contra n8n (updatedAt 2026-09-11T23:19:35.699Z). Corregido durante el
  cierre del lote: sacado el "pendiente" sobre el workflow duplicado
  `GsDehwDC9UZrV8px` — confirmado con `n8n_get_workflow` que ya no existe
  (`404`), ver `01-trigger-bloquear-horario.md`.
