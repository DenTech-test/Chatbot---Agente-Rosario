# Nodo 05: Calcular slots libres

- **ID en n8n**: `a2e6dcf6-e6c3-4a4c-98dd-f29ef16c98b8`
- **Workflow / archivo**: `Consultar disponibilidad`
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Calcular slots libres
- **Grupo funcional**: consulta de disponibilidad
- **Estado**: Productivo

- **Descripción**:
  Calcula, en JavaScript, todos los horarios de inicio/fin libres para ese
  día y tratamiento, comparando el horario de atención de la clínica contra
  los turnos ya ocupados.

- **Rol en el sistema**:
  Es el nodo que realmente responde la pregunta "¿qué horarios tenés
  libres?" — arma la lista de slots que el agente le va a ofrecer al
  cliente por WhatsApp.

- **Credenciales**:
  N/A

- **Entradas**:
  - `Turnos ocupados del día` (todas las filas, vía `.all()`).
  - `Duración del tratamiento` (primera fila, vía `.first()`).
  - `Consultar disponibilidad` (trigger, primera fila, para `fecha`).

- **Parámetros técnicos**:
  - Mode: Run Once for All Items (código JS único, no por item).
  - `HORARIO_ATENCION`: objeto hardcodeado con horario 09:00–18:00 de lunes
    a viernes (claves 1–5, día de la semana con `Date.getDay()`; sin
    entrada para sábado/domingo).
  - `TIMEZONE`: `'America/Argentina/Buenos_Aires'` (declarada pero no usada
    en el cálculo — ver Notas/gotchas).
  - `PASO_MINUTOS`: `15` (granularidad de los slots ofrecidos).

- **Expresiones clave**:
  - `$('Turnos ocupados del día').all().map(item => item.json)`
  - `$('Duración del tratamiento').first().json.duracion_minutos`
  - `$('Consultar disponibilidad').first().json.fecha`

- **Comportamiento**:
  1. Calcula el día de la semana de `fecha` con `new Date(fecha +
     'T00:00:00').getDay()`.
  2. Si ese día no tiene horario definido en `HORARIO_ATENCION` (sábado o
     domingo), devuelve `{ slots: [] }` directamente.
  3. Convierte el horario de atención y los turnos ocupados a minutos desde
     medianoche.
  4. Recorre el horario de atención en pasos de `PASO_MINUTOS` (15 min),
     generando un slot candidato de `duracion` minutos en cada paso.
  5. Descarta los slots que se solapan con algún turno ocupado (`inicio <
     o.fin && fin > o.inicio`).
  6. Devuelve `{ fecha, slots: [...] }` con los slots libres restantes,
     cada uno como `{ hora_inicio, hora_fin }`.

- **Salidas**:
  - Un solo item: `{ fecha, slots: [{ hora_inicio, hora_fin }, ...] }`.
  - Es el output final del sub-workflow (sin nodos después).

- **Conexiones**:
  - Nodo(s) anterior(es): `Merge`
  - Nodo(s) siguiente(s): None (fin del workflow)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n; sin try/catch explícito en el
  código)

- **Notas / gotchas**:
  - `TIMEZONE` está declarada pero no se usa en ningún cálculo — todo el
    manejo de horas es aritmética simple sobre strings `HH:MM`, sin
    conversión de zona horaria real. Funciona porque `fecha` y
    `hora_inicio`/`hora_fin` en la base ya están en hora local de la
    clínica, pero si en algún momento se integran fechas en otro huso
    horario esto podría dar resultados incorrectos.
  - El horario de atención está hardcodeado en el código (no viene de una
    tabla de configuración). Si la clínica cambia sus horarios, hay que
    editar este nodo directamente en n8n.
  - No valida qué pasa si `duracion` es `undefined` (tratamiento
    inexistente, ver nota en `03-duracion-tratamiento.md`) — el bucle
    simplemente no generaría slots o lanzaría un error según el caso.
  - Sábados y domingos no tienen horario definido → siempre devuelve
    `slots: []` para esos días, sin mensaje explicativo (el agente tendría
    que inferir por el array vacío que la clínica no atiende ese día).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
