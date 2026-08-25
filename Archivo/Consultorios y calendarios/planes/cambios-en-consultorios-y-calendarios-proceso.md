# Proceso de investigación — 2026-08-22

### 1. El fix es un cambio de datos en Supabase, no un cambio de flujo n8n
Fuente: `n8n_get_workflow` (modo `filtered`) sobre el workflow "Sincronizar
turno con Calendar" (`EiYAShjmkhLNSSpj`) — el nodo `Traer turno completo`
(Postgres) hace `JOIN clientes c ON c.id = t.dentista_id` y selecciona
`c.google_calendar_id`; los nodos `httpRequest` que crean/actualizan/borran
eventos (`Crear turno en Google Calendar1`, `Actualizar evento`, `Borrar
turno en Google Calendar`) arman la URL con
`{{ $('Traer turno completo').item.json.google_calendar_id }}`. Mismo
patrón confirmado en el nodo `Buscar calendario del dentista` del workflow
"Bloquear horario" (`pysarHA4RAN2DVit`): `SELECT google_calendar_id FROM
clientes WHERE id = $1`.

Confirmé además, con `n8n_get_workflow` (modo `structure`), que "Agendar
turno" (`mzjO31ZGj9opz0d4`), "Cancelar turno" (`PG4C3sSwatVgIMjx`),
"Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`), "Reagendar turno"
(`ffX2QZ5G98mx0J4U`) y "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`)
no tienen lógica propia de calendario — todos llaman al sub-workflow
"Sincronizar turno con Calendar" vía nodo `executeWorkflow`. Ninguno de los
6 flujos tiene un `google_calendar_id` hardcodeado.

### 2. Fusionar calendarios no afecta el chequeo de disponibilidad
Fuente: `n8n_get_workflow` (modo `filtered`) sobre "Consultar
disponibilidad" (`O0HPAy2gzbT3uveh`), nodo `Turnos ocupados del día`:

```sql
SELECT hora_inicio, hora_fin FROM turnos
WHERE dentista_id = $1 AND fecha = $2 AND estado = 'confirmado' ...
UNION ALL
SELECT hora_inicio, hora_fin FROM bloqueos_agenda
WHERE dentista_id = $1 AND fecha = $2
```

Filtra solo por `dentista_id`, sin ninguna referencia a
`google_calendar_id` ni llamada a la API de Google Calendar en todo el
workflow (confirmado con `n8n_get_workflow` modo `structure`: solo 5
nodos, ninguno `httpRequest` hacia `googleapis.com`).

### 3. Reusar el calendario de Dentista A como "Consultorio 1"
Fuente: `mcp__supabase__execute_sql` (modo lectura) sobre `clientes` (rol
`dentista`) y `turnos`:

```sql
SELECT id, nombre, rol, google_calendar_id, numero FROM clientes WHERE rol = 'dentista' ORDER BY id;
SELECT dentista_id, estado, count(*) AS total, count(google_event_id) AS con_evento_google FROM turnos GROUP BY dentista_id, estado ORDER BY dentista_id, estado;
```

Resultado: Dentista A (`dentista_id` 9) tiene 20 turnos (18 confirmados con
`google_event_id`, 2 cancelados); Dentista B (10), Dentista C (11) y
Dentista D (12) tienen 0 filas en `turnos` — confirma que no hay nada que
migrar del lado de Dentista B, y que crear un calendario nuevo implicaría
mover a mano los 18 eventos reales de Dentista A.

### 4. Dentista D queda solo en "Consultorio 2" por ahora
Fuente: `AskUserQuestion` a Dueño (2026-08-22), presentando la lista de 4
dentistas confirmada en la decisión 3 de arriba. Opciones planteadas:
"Dentista D solo por ahora" / "Dentista D + Dentista C" / "falta un dentista en
el sistema". Dueño eligió "Dentista D solo, por ahora".

También se revisó `futuras mejoras/derivacion-a-dentistas.md` y `futuras
mejoras/compartir-calendarios-con-dentistas.md` para contexto de decisiones
previas sobre los 4 calendarios (creados 2026-07-25) y la política de
compartir calendarios con los dentistas — ninguna de las dos afecta esta
decisión puntual, pero explican por qué existían 4 calendarios separados
en primer lugar.
