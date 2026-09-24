# Nodo 05: Calcular slots libres

- **ID en n8n**: `a2e6dcf6-e6c3-4a4c-98dd-f29ef16c98b8`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Calcular slots libres
- **Grupo funcional**: consulta de disponibilidad
- **Estado**: Productivo, probado el 2026-08-11 (ejecuciones `3041`-`3046`, `3061`-`3073`).

- **Descripción**:
  Calcula la lista de horarios libres del día (`slots`) y, si se manda el
  input opcional `hora_deseada`, además calcula `hora_deseada_disponible`:
  determina en código si esa hora puntual está libre, en vez de dejar que el
  modelo lo infiera mirando la lista de `slots`.

- **Rol en el sistema**:
  Antes de este cálculo en código, el `AI Agent` tenía que comparar una hora
  puntual pedida contra una lista de hasta ~35 `slots` devueltos por esta
  tool, y a veces se equivocaba (decía disponible una hora que no estaba en
  la lista, o se anclaba a una afirmación incorrecta ya presente en el
  historial). Mover esa comparación a código determinístico saca la
  ambigüedad — mismo principio que ya se aplicó al construir `slots` en sí
  (nunca dejarle al modelo calcular disponibilidad a ojo).

- **Credenciales**: N/A.

- **Entradas**: `{ hora_inicio, hora_fin }[]` (de `Turnos ocupados del día`,
  vía `Merge`) + `{ duracion_minutos }` (de `Duración del tratamiento`, vía
  `Merge`) + `{ fecha, hora_deseada? }` (del trigger, referenciado por
  nombre de nodo dentro del código).

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Constantes: `HORARIO_ATENCION` (mapa día de la semana → `{ inicio, fin
    }`; días y horas reales que atiende la clínica: ver `{{HORARIO}}` en
    `config/datos-clinica.local.md`), `PASO_MINUTOS = 15`.
  - Código completo:
    ```js
    const HORARIO_ATENCION = {
      // 0 = Domingo ... 6 = Sábado
      // días abiertos y horario real: ver {{HORARIO}}
    };
    const PASO_MINUTOS = 15;

    const turnosOcupados = $('Turnos ocupados del día').all().map(item => item.json);
    const duracion = $('Duración del tratamiento').first().json.duracion_minutos;
    const fecha = $('Consultar disponibilidad').first().json.fecha;
    const horaDeseada = $('Consultar disponibilidad').first().json.hora_deseada || null;

    function aMinutos(horaStr) {
      const [h, m] = horaStr.split(':').map(Number);
      return h * 60 + m;
    }
    function aHoraStr(minutos) {
      const h = Math.floor(minutos / 60).toString().padStart(2, '0');
      const m = (minutos % 60).toString().padStart(2, '0');
      return `${h}:${m}`;
    }

    const diaSemana = new Date(fecha + 'T00:00:00').getDay();
    const horario = HORARIO_ATENCION[diaSemana];

    if (!horario) {
      return [{ json: { fecha, slots: [], hora_deseada: horaDeseada, hora_deseada_disponible: horaDeseada ? false : null } }];
    }

    const inicioAtencion = aMinutos(horario.inicio);
    const finAtencion = aMinutos(horario.fin);

    const ocupados = turnosOcupados.map(t => ({
      inicio: aMinutos(t.hora_inicio),
      fin: aMinutos(t.hora_fin),
    }));

    const slotsLibres = [];
    for (let inicio = inicioAtencion; inicio + duracion <= finAtencion; inicio += PASO_MINUTOS) {
      const fin = inicio + duracion;
      const seSolapa = ocupados.some(o => inicio < o.fin && fin > o.inicio);
      if (!seSolapa) {
        slotsLibres.push({ hora_inicio: aHoraStr(inicio), hora_fin: aHoraStr(fin) });
      }
    }

    let horaDeseadaDisponible = null;
    if (horaDeseada) {
      const inicioDeseado = aMinutos(horaDeseada);
      const finDeseado = inicioDeseado + duracion;
      const dentroDeAtencion = inicioDeseado >= inicioAtencion && finDeseado <= finAtencion;
      const seSolapaDeseado = ocupados.some(o => inicioDeseado < o.fin && finDeseado > o.inicio);
      horaDeseadaDisponible = dentroDeAtencion && !seSolapaDeseado;
    }

    return [{ json: { fecha, hora_deseada: horaDeseada, hora_deseada_disponible: horaDeseadaDisponible, slots: slotsLibres } }];
    ```
    (el mapa `HORARIO_ATENCION` real está en `config/datos-clinica.local.md`,
    fuera de git — ver "Notas / gotchas").

- **Expresiones clave**: N/A (código JS, no expresiones `{{ }}`).

- **Comportamiento**:
  1. Lee `turnosOcupados`, `duracion`, `fecha` y `hora_deseada`.
  2. Si el día de la semana no tiene horario de atención en
     `HORARIO_ATENCION`, devuelve `slots: []` y `hora_deseada_disponible:
     hora_deseada ? false : null`.
  3. Si hay horario de atención, recorre el rango en pasos de 15 minutos,
     arma `slotsLibres` descartando los que se solapan con algún intervalo
     ocupado.
  4. Si se mandó `hora_deseada`, calcula `hora_deseada_disponible` (boolean)
     chequeando que el rango `[hora_deseada, hora_deseada + duración)` esté
     dentro del horario de atención y no se solape con ningún ocupado.
  Devuelve siempre los 4 campos: `fecha`, `hora_deseada` (eco del input, o
  `null` si no se mandó), `hora_deseada_disponible` (`true`/`false`/`null`),
  `slots`.

- **Salidas**: `{ fecha, hora_deseada, hora_deseada_disponible, slots:
  [{hora_inicio, hora_fin}, ...] }`. Nodo final del workflow — este objeto
  es la respuesta que reciben las tools `Call 'Consultar disponibilidad'` de
  todos los agentes que la invocan.

- **Conexiones**:
  - Nodo(s) anterior(es): `Merge`.
  - Nodo(s) siguiente(s): `None` (nodo final).

- **Manejo de errores (configuración)**: N/A. Si `Duración del tratamiento`
  no devolvió filas (`tratamiento_id` inválido), `.first().json.duracion_minutos`
  explota — riesgo conocido, ver `03-duracion-del-tratamiento.md`.

- **Notas / gotchas**:
  - **Dato de la clínica enmascarado**: el código real en n8n tiene
    `HORARIO_ATENCION` con los días y horarios reales hardcodeados (número
    de día de la semana → `{ inicio, fin }` en formato `HH:MM`), distintos
    de lo que documentaba la nota archivada (`Archivo/Consultar
    disponibilidad/nodes/05-calcular-slots-libres.md` decía "9 a 18, lunes a
    viernes" — ver "Discrepancias" del node-list). Por la regla de datos de
    la clínica de `AGENTS.md`, el valor real no se copia acá: vive en
    `config/datos-clinica.local.md`, marcador `{{HORARIO}}`.
  - **Fix del bug 3 (paso 10, 2026-08-11)**: un primer intento de resolver
    la comparación de `hora_deseada` solo con texto de prompt no alcanzó —
    se repitió el mismo error incluso con el historial de chat limpio. El
    fix real fue mover la comparación a este código. Confirmado correcto en
    las ejecuciones `3041`-`3046` y en la verificación limpia `3061`-`3073`
    (12 llamadas reconstruidas, respuesta final consistente con los 12
    resultados).
  - **Incidente de pegado durante el fix**: al cargar el código nuevo en
    n8n, Dueño pegó por error parte del texto explicativo en español (no
    solo el JS) en el cuerpo del nodo, causando `SyntaxError: Unexpected
    identifier 'En'` en 3 ejecuciones seguidas (`3021`-`3023`). Corregido
    pegando solo el código JS puro (confirmado en la ejecución `3040`).
  - **Consumidores de `hora_deseada_disponible`**: `Call 'Consultar
    disponibilidad'` de "Cerebro del agente" (agendar/reagendar de
    paciente) ya tiene su `description` actualizada para citar este campo.
    `Call 'Consultar disponibilidad'` del workflow "Asesor dentista" no
    mapea `hora_deseada` ni cita `hora_deseada_disponible` — pendiente,
    documentado en `nodos/3-Dentista/Asesor dentista/` (L5).

- **Historial de cambios**:
  - 2026-07-25 (aprox.): nodo creado con la lógica de `slots` original (sin
    `hora_deseada`).
  - 2026-08-11: agregados `hora_deseada`/`hora_deseada_disponible` (bug 3
    del paso 10).
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Consultar disponibilidad/`
    (estructura nueva del L4), renumerada de `41` a `05` y reescrita:
    `HORARIO_ATENCION` cambió (menos días, otro rango horario) respecto a lo
    que documentaba la nota vieja — se corrigió y se enmascaró como dato de
    la clínica. Verificada contra n8n (updatedAt 2026-08-23T17:02:46.951Z).
