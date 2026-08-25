# Nodo 41: Calcular slots libres (Consultar disponibilidad)

- **ID en n8n**: `a2e6dcf6-e6c3-4a4c-98dd-f29ef16c98b8`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Calcular slots libres
- **Grupo funcional**: Extensión de "Consultar disponibilidad" — comparación determinística de hora puntual (bug 3 del paso 10)
- **Estado**: Productivo, probado el 2026-08-11 (ejecuciones `3041`-`3046`, `3061`-`3073`).

- **Descripción**:
  Calcula la lista de horarios libres del día (`slots`, sin cambios de
  lógica) y, desde el 2026-08-11, además calcula `hora_deseada_disponible`:
  si el input opcional `hora_deseada` está presente, determina en código si
  esa hora puntual está libre — en vez de dejar que el modelo lo infiera
  mirando la lista de `slots`.

- **Rol en el sistema**:
  Antes de este cambio, el `AI Agent` de "Cerebro del agente" tenía que
  comparar una hora puntual pedida contra una lista de hasta 35 `slots`
  devueltos por esta tool, y a veces se equivocaba (decía disponible una
  hora que no estaba en la lista, o se anclaba a una afirmación incorrecta
  ya presente en el historial). Mover esa comparación a código
  determinístico saca la ambigüedad — mismo principio que ya se aplicó al
  construir `slots` en sí (nunca dejarle al modelo calcular disponibilidad
  a ojo).

- **Credenciales**: N/A.

- **Entradas**: `{ hora_inicio, hora_fin }[]` (de `Turnos ocupados del día`,
  vía `Merge`) + `{ duracion_minutos }` (de `Duración del tratamiento`, vía
  `Merge`) + `{ fecha, hora_deseada? }` (del trigger, referenciado por
  nombre de nodo dentro del código).

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Constantes: `HORARIO_ATENCION` (horario de 9 a 18, lunes a viernes, por
    día de la semana 1-5), `PASO_MINUTOS = 15`.
  - Resumen del script:
    1. Lee `turnosOcupados` (de `Turnos ocupados del día`), `duracion` (de
       `Duración del tratamiento`), `fecha` y `hora_deseada` (del trigger
       `Consultar disponibilidad`, vía `$('Consultar disponibilidad').first().json...`).
    2. Si el día de la semana no tiene horario de atención (fin de semana
       salvo excepciones no cargadas), devuelve `slots: []` y
       `hora_deseada_disponible: hora_deseada ? false : null`.
    3. Si hay horario de atención, recorre el rango en pasos de 15 minutos,
       arma `slotsLibres` descartando los que se solapan con algún intervalo
       ocupado.
    4. Si se mandó `hora_deseada`, calcula `hora_deseada_disponible`
       (boolean) chequeando que el rango `[hora_deseada, hora_deseada +
       duración)` esté dentro del horario de atención y no se solape con
       ningún ocupado — misma lógica de solapamiento que usa para `slots`,
       aplicada puntualmente.

- **Expresiones clave**: N/A (código JS, no expresiones `{{ }}`).

- **Comportamiento**: Devuelve siempre los 4 campos: `fecha`,
  `hora_deseada` (eco del input, o `null` si no se mandó),
  `hora_deseada_disponible` (`true`/`false`/`null`), `slots`.

- **Salidas**: `{ fecha, hora_deseada, hora_deseada_disponible, slots: [{hora_inicio, hora_fin}, ...] }`.
  Nodo final del workflow — este objeto es la respuesta que reciben las
  tools `Call 'Consultar disponibilidad'` de ambos agentes.

- **Conexiones**:
  - Nodo(s) anterior(es): `Merge`.
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A. Si `Duración del tratamiento`
  no devolvió filas (`tratamiento_id` inválido), `.first().json.duracion_minutos`
  explota — riesgo ya conocido, ver bug 3 de `Archivo/cerebro del
  agente/nodes/09-ai-agent.md` (faltaba la tabla de `tratamiento_id` en el
  prompt del Asesor Dentista) y también aplicable acá si algún día
  `tratamiento_id` llega inválido desde `$fromAI`.

- **Notas / gotchas**:
  - **Fix del bug 3 (paso 10, 2026-08-11)**: un primer intento de resolver
    esto solo con texto de prompt (aclarar en el `systemMessage` que había
    que buscar la hora exacta en la lista) no alcanzó — se repitió el mismo
    error incluso con el historial de chat limpio. El fix real fue mover la
    comparación a este código. Confirmado correcto en las ejecuciones
    `3041`-`3046` (valores `hora_deseada_disponible` citados textualmente
    por el agente, coincidiendo con lo devuelto por la tool) y en la
    verificación limpia `3061`-`3073` (12 llamadas reconstruidas,
    respuesta final consistente con los 12 resultados).
  - **Incidente de pegado durante el fix**: al cargar el código nuevo en
    n8n, Dueño pegó por error parte del texto explicativo en español (no
    solo el JS) en el cuerpo del nodo, causando `SyntaxError: Unexpected
    identifier 'En'` en 3 ejecuciones seguidas (`3021`, `3022`, `3023`).
    Esto además hizo que el `AI Agent` fabricara una respuesta en vez de
    reportar la falla técnica de la tool — síntoma distinto de los bugs de
    diseño, causado por el incidente de pegado. Corregido pegando solo el
    código JS puro (confirmado en la ejecución `3040`).
  - **Consumidores de `hora_deseada_disponible` actualizados**: `Call
    'Consultar disponibilidad'` de "Cerebro del agente" (agendar/reagendar
    de paciente) ya tiene su `description` actualizada para citar este
    campo. **Pendiente**: `Call 'Consultar disponibilidad'` del workflow
    "Asesor dentista" (regla 4, reagendar turno de paciente) no mapea
    `hora_deseada` ni cita `hora_deseada_disponible` — ver
    `09-call-consultar-disponibilidad-asesor-dentista.md`.

- **Historial de cambios**:
  - 2026-07-25 (aprox.): nodo creado con la lógica de `slots` original (sin `hora_deseada`).
  - 2026-08-11: agregados `hora_deseada`/`hora_deseada_disponible` (bug 3 del paso 10).
