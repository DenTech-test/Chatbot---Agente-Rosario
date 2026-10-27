# Índice del flujo: Bloquear horario

## Visión global

Calcula los tramos aún sin cubrir, guarda los bloqueos y sus eventos de Calendar e invoca Detectar turnos afectados por tramo. Agrupa los resultados y, si contienen error, intenta Telegram. Devuelve un único resumen: el bloqueo se conserva y la advertencia indica que puede haber pacientes sin avisar.

- **ID**: `pysarHA4RAN2DVit`.
- **Verificación**: n8n-nativo, publicado = borrador; `updatedAt` `2026-10-26T23:29:28.909Z`; versión `343ede31-5f27-4ff8-ae4c-bfefb342c5a7`.

## Nodos principales

- [01-trigger-bloquear-horario.md](<../../nodos/3-Dentista/Bloquear horario/01-trigger-bloquear-horario.md>) — Recibe los inputs declarados por el llamador.
- [02-chequear-bloqueo-existente.md](<../../nodos/3-Dentista/Bloquear horario/02-chequear-bloqueo-existente.md>) — Busca bloqueos que puedan cubrir el rango solicitado.
- [03-calcular-tramos-sin-cubrir.md](<../../nodos/3-Dentista/Bloquear horario/03-calcular-tramos-sin-cubrir.md>) — Calcula únicamente los tramos que faltan cubrir.
- [04-if-hay-bloqueo-existente.md](<../../nodos/3-Dentista/Bloquear horario/04-if-hay-bloqueo-existente.md>) — Si está totalmente cubierto devuelve bloqueo existente; si no, inserta los tramos pendientes.
- [05-insertar-bloqueo.md](<../../nodos/3-Dentista/Bloquear horario/05-insertar-bloqueo.md>) — Persiste los tramos sin cubrir en bloqueos_agenda.
- [06-buscar-calendario-del-dentista.md](<../../nodos/3-Dentista/Bloquear horario/06-buscar-calendario-del-dentista.md>) — Consulta el calendario donde debe reflejarse el bloqueo.
- [07-crear-evento-bloque-en-google-calendar.md](<../../nodos/3-Dentista/Bloquear horario/07-crear-evento-bloque-en-google-calendar.md>) — Crea el evento de Calendar de cada tramo.
- [08-guardar-google-event-id-en-bloqueo.md](<../../nodos/3-Dentista/Bloquear horario/08-guardar-google-event-id-en-bloqueo.md>) — Guarda el identificador de Calendar en el bloqueo.
- [09-call-detectar-turnos-afectados.md](<../../nodos/3-Dentista/Bloquear horario/09-call-detectar-turnos-afectados.md>) — Ejecuta Detectar por tramo; conserva resultados vacíos o errores para el resumen.
- [10-responder-resultado-del-bloqueo.md](<../../nodos/3-Dentista/Bloquear horario/10-responder-resultado-del-bloqueo.md>) — Devuelve un solo resumen de tramos y agrega la advertencia de pacientes solo si hubo fallo.
- [11-bloqueo-ya-existente.md](<../../nodos/3-Dentista/Bloquear horario/11-bloqueo-ya-existente.md>) — Devuelve que el rango ya estaba cubierto sin repetir el bloqueo ni la detección.
- [12-resumir-deteccion.md](<../../nodos/3-Dentista/Bloquear horario/12-resumir-deteccion.md>) — Agrupa los ítems recibidos y cuenta cuáles contienen error.
- [13-fallo-la-deteccion-if.md](<../../nodos/3-Dentista/Bloquear horario/13-fallo-la-deteccion-if.md>) — Con fallo true intenta Telegram; con false devuelve el resultado directamente.
- [14-avisar-falla-de-deteccion-por-telegram.md](<../../nodos/3-Dentista/Bloquear horario/14-avisar-falla-de-deteccion-por-telegram.md>) — Intenta avisar que el bloqueo está guardado pero puede haber pacientes sin contactar.

## Conexiones y lógica

### When Executed by Another Workflow → Chequear bloqueo existente

- **`When Executed by Another Workflow` → `Chequear bloqueo existente`** (`main`, salida 0 → entrada 0).
  - **Razón**: Busca bloqueos que puedan cubrir el rango solicitado.
  - **Lógica**: Salida regular; Busca bloqueos que puedan cubrir el rango solicitado.

### Chequear bloqueo existente → Calcular tramos sin cubrir

- **`Chequear bloqueo existente` → `Calcular tramos sin cubrir`** (`main`, salida 0 → entrada 0).
  - **Razón**: Calcula únicamente los tramos que faltan cubrir.
  - **Lógica**: Salida regular; Calcula únicamente los tramos que faltan cubrir.

### Calcular tramos sin cubrir → If: ¿Hay bloqueo existente?

- **`Calcular tramos sin cubrir` → `If: ¿Hay bloqueo existente?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Si está totalmente cubierto devuelve bloqueo existente; si no, inserta los tramos pendientes.
  - **Lógica**: Salida regular; Si está totalmente cubierto devuelve bloqueo existente; si no, inserta los tramos pendientes.

### If: ¿Hay bloqueo existente? → Bloqueo ya existente

- **`If: ¿Hay bloqueo existente?` → `Bloqueo ya existente`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve que el rango ya estaba cubierto sin repetir el bloqueo ni la detección.
  - **Lógica**: Rama true; condición literal: `={{ $json.ya_bloqueado === true }}` / `boolean.true`.

### If: ¿Hay bloqueo existente? → Insertar bloqueo

- **`If: ¿Hay bloqueo existente?` → `Insertar bloqueo`** (`main`, salida 1 → entrada 0).
  - **Razón**: Persiste los tramos sin cubrir en bloqueos_agenda.
  - **Lógica**: Rama false; condición literal: `={{ $json.ya_bloqueado === true }}` / `boolean.true`.

### Insertar bloqueo → Buscar calendario del dentista

- **`Insertar bloqueo` → `Buscar calendario del dentista`** (`main`, salida 0 → entrada 0).
  - **Razón**: Consulta el calendario donde debe reflejarse el bloqueo.
  - **Lógica**: Salida regular; Consulta el calendario donde debe reflejarse el bloqueo.

### Buscar calendario del dentista → Crear evento bloque en google calendar

- **`Buscar calendario del dentista` → `Crear evento bloque en google calendar`** (`main`, salida 0 → entrada 0).
  - **Razón**: Crea el evento de Calendar de cada tramo.
  - **Lógica**: Salida regular; Crea el evento de Calendar de cada tramo.

### Crear evento bloque en google calendar → Guardar google_event_id en bloqueo

- **`Crear evento bloque en google calendar` → `Guardar google_event_id en bloqueo`** (`main`, salida 0 → entrada 0).
  - **Razón**: Guarda el identificador de Calendar en el bloqueo.
  - **Lógica**: Salida regular; Guarda el identificador de Calendar en el bloqueo.

### Guardar google_event_id en bloqueo → Call 'Detectar turnos afectados'

- **`Guardar google_event_id en bloqueo` → `Call 'Detectar turnos afectados'`** (`main`, salida 0 → entrada 0).
  - **Razón**: Ejecuta Detectar por tramo; conserva resultados vacíos o errores para el resumen.
  - **Lógica**: Salida regular; Ejecuta Detectar por tramo; conserva resultados vacíos o errores para el resumen.

### Call 'Detectar turnos afectados' → Resumir detección

- **`Call 'Detectar turnos afectados'` → `Resumir detección`** (`main`, salida 0 → entrada 0).
  - **Razón**: Agrupa los ítems recibidos y cuenta cuáles contienen error.
  - **Lógica**: Salida regular; Agrupa los ítems recibidos y cuenta cuáles contienen error.

### Resumir detección → If: ¿Falló la detección?

- **`Resumir detección` → `If: ¿Falló la detección?`** (`main`, salida 0 → entrada 0).
  - **Razón**: Con fallo true intenta Telegram; con false devuelve el resultado directamente.
  - **Lógica**: Salida regular; Con fallo true intenta Telegram; con false devuelve el resultado directamente.

### If: ¿Falló la detección? → Avisar falla de detección por Telegram

- **`If: ¿Falló la detección?` → `Avisar falla de detección por Telegram`** (`main`, salida 0 → entrada 0).
  - **Razón**: Intenta avisar que el bloqueo está guardado pero puede haber pacientes sin contactar.
  - **Lógica**: Rama true; condición literal: `={{ $json.fallo === true }}` / `boolean.true`.

### Avisar falla de detección por Telegram → Responder resultado del bloqueo

- **`Avisar falla de detección por Telegram` → `Responder resultado del bloqueo`** (`main`, salida 0 → entrada 0).
  - **Razón**: Devuelve un solo resumen de tramos y agrega la advertencia de pacientes solo si hubo fallo.
  - **Lógica**: Salida regular; Devuelve un solo resumen de tramos y agrega la advertencia de pacientes solo si hubo fallo.

### If: ¿Falló la detección? → Responder resultado del bloqueo

- **`If: ¿Falló la detección?` → `Responder resultado del bloqueo`** (`main`, salida 1 → entrada 0).
  - **Razón**: Devuelve un solo resumen de tramos y agrega la advertencia de pacientes solo si hubo fallo.
  - **Lógica**: Rama false; condición literal: `={{ $json.fallo === true }}` / `boolean.true`.

## Llamadas a otros workflows

| Nodo | Workflow llamado (ID) | Espera / finalidad |
|---|---|---|
| `Call 'Detectar turnos afectados'` | `QQNHlE4sFH5Lt74l` | `waitForSubWorkflow`: no configurado (predeterminado: espera); Ejecuta Detectar por tramo; conserva resultados vacíos o errores para el resumen. |

## Estado actual del flujo

- **Implementados**: 14 nodos publicados y 14 conexiones contrastadas una por una.
- **En desarrollo**: N/A en este alcance documental.
- **Pendientes**: N/A para las conexiones de este lote. Los riesgos de comportamiento se conservan en las notas de nodo; no se modificó n8n.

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
- 2026-10-26: pase final del lote 45/52/53; notas vigentes por ID, numeración y todas las conexiones cotejadas contra la versión publicada.
