# Nodo 16: Calcular hora_fin

- **ID en n8n**: `a37d456a-3b1c-454b-bcea-f107276932c7`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Calcular hora_fin
- **Grupo funcional**: Cálculo de horario del turno
- **Estado**: Productivo

- **Descripción**:
  Calcula la hora de fin del turno sumando la duración del tratamiento a
  la hora de inicio.

- **Rol en el sistema**:
  `hora_fin` es requerido para insertar el turno en la tabla `turnos` — no
  llega calculado desde ningún otro lado.

- **Credenciales**:
  N/A

- **Entradas**:
  - `duracion_minutos` — viene de `¿Tratamiento existe?` (Output 0, true), con los datos del SELECT.
  - `hora_inicio` — viene de `Agendar turno` (trigger), vía
    `$('Agendar turno')`.

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Convierte `hora_inicio` (string `HH:MM`) a minutos totales, suma
    `duracion_minutos`, y reconvierte el resultado a string `HH:MM`.

- **Expresiones clave**:
  - `$('Agendar turno').item.json.hora_inicio` → hora de inicio original
    del trigger.
  - `$json.duracion_minutos` → duración traída por el nodo anterior.

- **Comportamiento**:
  ```js
  function aMinutos(horaStr) {
    const [h, m] = horaStr.split(':').map(Number);
    return h * 60 + m;
  }
  function aHoraStr(minutos) {
    const h = Math.floor(minutos / 60).toString().padStart(2, '0');
    const m = (minutos % 60).toString().padStart(2, '0');
    return `${h}:${m}`;
  }

  const horaInicio = $('Agendar turno').item.json.hora_inicio;
  const duracion = $json.duracion_minutos;

  const finMin = aMinutos(horaInicio) + duracion;

  return [{ json: { hora_inicio: horaInicio, hora_fin: aHoraStr(finMin) } }];
  ```

- **Salidas**:
  - `{ hora_inicio: string, hora_fin: string }`
  - Va a `Insertar turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tratamiento existe?` (Output 0, true)
  - Nodo(s) siguiente(s): `Insertar turno`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  No maneja el caso en que `finMin` supere las 24hs (turno que termina "al
  otro día") — asume que ningún tratamiento cruza medianoche, razonable
  para una clínica dental pero no validado explícitamente en el código.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-23T17:03:30.179Z);
    movida a `nodos/2-Paciente/Agendar turno/`; sin cambios de contenido.
  - 2026-10-06 (tanda 1): Solo recibe la rama true de `¿Tratamiento existe?`; cálculo sin cambios. Verificado contra la versión publicada
    `8ab19472-3cc1-48eb-a8bd-fc61981d2eea` (updatedAt 2026-10-06T22:18:23.328Z).
