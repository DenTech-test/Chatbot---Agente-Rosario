# Nodo 09: Calcular nueva_hora_fin

- **ID en n8n**: `02dd6c44-1640-4f96-8618-ca715674aeef`
- **Workflow / archivo**: `"Reagendar turno"` (`ffX2QZ5G98mx0J4U`)
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Calcular nueva_hora_fin
- **Grupo funcional**: Cálculo y persistencia del nuevo horario
- **Estado**: Productivo

- **Descripción**:
  Calcula la nueva `hora_fin` sumando la duración del tratamiento a la
  `nueva_hora_inicio` solicitada.

- **Rol en el sistema**:
  Es lógica pura, no requiere otra consulta a DB — mismo patrón que
  `Calcular hora_fin` de "Agendar turno".

- **Credenciales**:
  N/A

- **Entradas**:
  - `nueva_hora_inicio` (del trigger), `duracion_minutos` (de `Duración
    del tratamiento`).

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Funciones helper `aMinutos`/`aHoraStr` para convertir `HH:MM` ↔
    minutos.

- **Expresiones clave**:
  - `$('Reagendar turno').item.json.nueva_hora_inicio`
  - `$json.duracion_minutos` (de `Duración del tratamiento`, nodo anterior
    directo)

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

  const horaInicio = $('Reagendar turno').item.json.nueva_hora_inicio;
  const duracion = $json.duracion_minutos;

  const finMin = aMinutos(horaInicio) + duracion;

  return [{ json: { nueva_hora_inicio: horaInicio, nueva_hora_fin: aHoraStr(finMin) } }];
  ```

- **Salidas**:
  - `{ nueva_hora_inicio, nueva_hora_fin }`.
  - Va a `Actualizar turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Duración del tratamiento`
  - Nodo(s) siguiente(s): `Actualizar turno`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  No maneja el caso de que la nueva hora de fin cruce medianoche
  (`finMin >= 1440`) — asume que todos los tratamientos empiezan y
  terminan el mismo día.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-16T21:06:56.442Z);
    movida a `nodos/2-Paciente/Reagendar turno/`; sin cambios de contenido.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:02.827Z); sin cambios.
  - 2026-11-11: revisada contra n8n (`updatedAt` `2026-10-28T02:48:35.015Z`, versión publicada `5efcb4f5-d7d0-43d0-81f9-2763fbc2aa5c` = borrador); código sin cambios.
