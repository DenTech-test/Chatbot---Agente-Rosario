# Nodo 16: Calcular hora_fin

- **ID en n8n**: `8a510f89-a9ce-4942-a63d-9a30737db13d`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Calcular hora_fin
- **Grupo funcional**: Cálculo de `hora_fin`
- **Estado**: Productivo.

- **Descripción**:
  Suma la duración del tratamiento a `hora_inicio` para obtener `hora_fin`.

- **Rol en el sistema**:
  `turnos.hora_fin` es una columna real; sin este cálculo el turno quedaría
  sin fin definido.

- **Credenciales**: N/A.

- **Entradas**: `{ duracion_minutos }`. Viene de: `¿Tratamiento existe?` (Output 0, true).

- **Parámetros técnicos**:
  - Lenguaje: JavaScript. Código completo (18 líneas):
    ```javascript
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

- **Expresiones clave**: N/A (código JS, no expresiones `{{ }}`).

- **Comportamiento**: Devuelve `{ hora_inicio, hora_fin }`, ambos en formato `HH:MM`.

- **Salidas**: `{ hora_inicio: string, hora_fin: string }`. Va a: `Insertar turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tratamiento existe?` (Output 0, true).
  - Nodo(s) siguiente(s): `Insertar turno`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: Idéntico en lógica al nodo homónimo de "Agendar turno"
  (paciente) y a "Calcular nueva_hora_fin" de "Reagendar turno (dentista)" —
  sin guarda de cruce de medianoche (la clínica no atiende en ese horario).

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-06 (tanda 1): Solo recibe la rama true de `¿Tratamiento existe?`; cálculo sin cambios. Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
