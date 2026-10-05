# Nodo 05: Calcular slots libres

- **ID en n8n**: `a2e6dcf6-e6c3-4a4c-98dd-f29ef16c98b8`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Calcular slots libres
- **Grupo funcional**: consulta de disponibilidad
- **Estado**: Productivo, probado el 2026-08-11 (ejecuciones `3041`-`3046`, `3061`-`3073`).

- **Descripción**:
  Calcula `slots` y `hora_deseada_disponible` para el dentista principal.
  Con hora pedida y otros IDs agrega `hora_deseada_en_otros`, un booleano
  por dentista para resolver el chequeo cruzado en una llamada.

- **Rol en el sistema**:
  Antes de este cálculo en código, el `AI Agent` tenía que comparar una hora
  puntual pedida contra una lista de hasta ~35 `slots` devueltos por esta
  tool, y a veces se equivocaba (decía disponible una hora que no estaba en
  la lista, o se anclaba a una afirmación incorrecta ya presente en el
  historial). Mover esa comparación a código determinístico saca la
  ambigüedad — mismo principio que ya se aplicó al construir `slots` en sí
  (nunca dejarle al modelo calcular disponibilidad a ojo).

- **Credenciales**: N/A.

- **Entradas**:
  - `{ para_dentista, hora_inicio, hora_fin }` por intervalo de
    `Turnos ocupados del día`, y `{ duracion_minutos }` de
    `Duración del tratamiento`; `Merge` sincroniza ambas ramas.
  - Del trigger, leído por nombre: `{ dentista_id, fecha, hora_deseada?,
    otros_dentistas_ids? }`.

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Constantes: `HORARIO_ATENCION` (mapa día de la semana → `{ inicio, fin
    }`; días y horas reales que atiende la clínica: ver `{{HORARIO}}` en
    `config/datos-clinica.local.md`), `PASO_MINUTOS = 15`.
  - Código completo:
    ```js
    const HORARIO_ATENCION = {
      // {{HORARIO}}: días y horas de atención en config/datos-clinica.local.md
    };
    const PASO_MINUTOS = 15;

    const entradaNodo = $('Consultar disponibilidad').first().json;
    const dentistaId = Number(entradaNodo.dentista_id);
    const fecha = entradaNodo.fecha;
    const horaDeseada = entradaNodo.hora_deseada || null;
    // "10,11,12" → [10, 11, 12], sin repetidos y sin el dentista original
    const otrosIds = [...new Set(
      String(entradaNodo.otros_dentistas_ids || '')
        .split(',')
        .map(s => Number(s.trim()))
        .filter(id => id && id !== dentistaId)
    )];

    const filasOcupadas = $('Turnos ocupados del día').all().map(item => item.json);
    const duracionMin = $('Duración del tratamiento').first().json.duracion_minutos;

    function aMinutos(horaStr) {
      const [h, m] = horaStr.split(':').map(Number);
      return h * 60 + m;
    }
    function aHoraStr(minutos) {
      const h = Math.floor(minutos / 60).toString().padStart(2, '0');
      const m = (minutos % 60).toString().padStart(2, '0');
      return `${h}:${m}`;
    }

    // Cada fila trae para_dentista: de quién es ese intervalo ocupado
    function ocupadosDe(id) {
      return filasOcupadas
        .filter(t => Number(t.para_dentista) === id)
        .map(t => ({ inicio: aMinutos(t.hora_inicio), fin: aMinutos(t.hora_fin) }));
    }

    const diaSemana = new Date(fecha + 'T00:00:00').getDay();
    const horario = HORARIO_ATENCION[diaSemana];

    function horaDeseadaLibre(ocupados) {
      if (!horario) return false;
      const inicioDeseado = aMinutos(horaDeseada);
      const finDeseado = inicioDeseado + duracionMin;
      const dentroDeAtencion = inicioDeseado >= aMinutos(horario.inicio) && finDeseado <= aMinutos(horario.fin);
      return dentroDeAtencion && !ocupados.some(o => inicioDeseado < o.fin && finDeseado > o.inicio);
    }

    const slotsLibres = [];
    if (horario) {
      const ocupados = ocupadosDe(dentistaId);
      for (let inicio = aMinutos(horario.inicio); inicio + duracionMin <= aMinutos(horario.fin); inicio += PASO_MINUTOS) {
        const fin = inicio + duracionMin;
        if (!ocupados.some(o => inicio < o.fin && fin > o.inicio)) {
          slotsLibres.push({ hora_inicio: aHoraStr(inicio), hora_fin: aHoraStr(fin) });
        }
      }
    }

    const respuesta = { fecha, hora_deseada: horaDeseada, hora_deseada_disponible: null, slots: slotsLibres };
    if (horaDeseada) {
      respuesta.hora_deseada_disponible = horaDeseadaLibre(ocupadosDe(dentistaId));
      if (otrosIds.length) {
        respuesta.hora_deseada_en_otros = otrosIds.map(id => ({
          dentista_id: id,
          disponible: horaDeseadaLibre(ocupadosDe(id)),
        }));
      }
    }

    return [{ json: respuesta }];
    ```
    (el mapa `HORARIO_ATENCION` real está en `config/datos-clinica.local.md`,
    fuera de git — ver "Notas / gotchas").

- **Expresiones clave**: N/A (código JS, no expresiones `{{ }}`).

- **Comportamiento**:
  1. Lee la entrada y normaliza los IDs adicionales: separa por comas,
     convierte a número, quita repetidos, valores falsy y el ID principal.
  2. `ocupadosDe(id)` selecciona filas cuyo `para_dentista` coincide.
  3. Genera `slots` únicamente del principal, en pasos de 15 minutos,
     de la duración del tratamiento y sin solapamientos.
  4. Con `hora_deseada` comprueba que el tratamiento entero entre en
     atención y no se solape. La hora no necesita coincidir con la grilla.
  5. Si además quedan otros IDs, agrega `hora_deseada_en_otros` con
     `{ dentista_id, disponible }` por ID, en el orden normalizado.
     No genera slots alternativos para esos otros dentistas.
  Sin atención devuelve `slots: []` y, con hora pedida, los booleanos
  evaluados son `false`. Sin hora pedida, `hora_deseada_disponible` es
  `null` y no agrega `hora_deseada_en_otros`. Sin otros IDs tampoco agrega
  ese campo: conserva los cuatro campos originales.

- **Salidas**:
  - Siempre: `{ fecha, hora_deseada, hora_deseada_disponible, slots }`;
    hora es texto o `null`, disponibilidad es boolean o `null` y slots
    es un array de `{ hora_inicio, hora_fin }`.
  - Solo con hora pedida y otros IDs: `hora_deseada_en_otros`, array de
    `{ dentista_id, disponible }` (boolean).
  - Devuelve un ítem `{ json: respuesta }`. Nodo final: respuesta del
    sub-workflow para quien lo invocó.

- **Conexiones**:
  - Nodo(s) anterior(es): `Merge`, output `main` 0 → input 0.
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
  - 2026-10-01 (18:34 UTC): reescrito para separar ocupados por
    `para_dentista` y calcular `hora_deseada_en_otros`. Documentado el
    2026-10-05 contra la versión publicada
    `8317af12-b831-440e-aca1-a50003c58409`, igual al borrador;
    solo el mapa de atención se enmascara con `{{HORARIO}}`.
  - 2026-07-25 (aprox.): nodo creado con la lógica de `slots` original (sin
    `hora_deseada`).
  - 2026-08-11: agregados `hora_deseada`/`hora_deseada_disponible` (bug 3
    del paso 10).
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Consultar disponibilidad/`
    (estructura nueva del L4), renumerada de `41` a `05` y reescrita:
    `HORARIO_ATENCION` cambió (menos días, otro rango horario) respecto a lo
    que documentaba la nota vieja — se corrigió y se enmascaró como dato de
    la clínica. Verificada contra n8n (updatedAt 2026-08-23T17:02:46.951Z).
