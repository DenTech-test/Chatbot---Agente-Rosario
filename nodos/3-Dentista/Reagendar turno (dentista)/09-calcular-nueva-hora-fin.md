# Nodo 09: Calcular nueva_hora_fin

- **ID en n8n**: `7bcfee2b-aef3-4a9f-8c3b-38ac286a79fb`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Calcular nueva_hora_fin
- **Grupo funcional**: Cálculo de la nueva hora de fin del turno
- **Estado**: Productivo.

- **Descripción**:
  Suma la duración del tratamiento a `nueva_hora_inicio` para obtener
  `nueva_hora_fin`.

- **Rol en el sistema**:
  `turnos.hora_fin` es una columna real que hay que actualizar junto con
  `hora_inicio` — sin este cálculo, el turno reagendado quedaría con un
  `hora_fin` desactualizado (la del horario viejo).

- **Credenciales**: N/A.

- **Entradas**: `{ duracion_minutos }`. Viene de: `Duración del tratamiento`.

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Código completo (15 líneas):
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

    const horaInicio = $('Reagendar turno').item.json.nueva_hora_inicio;
    const duracion = $json.duracion_minutos;

    const finMin = aMinutos(horaInicio) + duracion;

    return [{ json: { nueva_hora_inicio: horaInicio, nueva_hora_fin: aHoraStr(finMin) } }];
    ```

- **Expresiones clave**: N/A (código JS, no expresiones `{{ }}`).

- **Comportamiento**: Devuelve `{ nueva_hora_inicio, nueva_hora_fin }`, ambos
  en formato `HH:MM`.

- **Salidas**: `{ nueva_hora_inicio: string, nueva_hora_fin: string }`. Va a: `Actualizar turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Duración del tratamiento`.
  - Nodo(s) siguiente(s): `Actualizar turno`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A — cálculo aritmético simple, sin casos borde
  conocidos (no valida cruce de medianoche, pero la clínica no atiende en
  ese horario).

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original "Reagendar turno" (sin cambios de lógica).
  - 2026-09-24 (L6): nota revisada contra n8n (updatedAt 2026-09-16T22:54:36.622Z); renumerada de 29 a 09; sin cambios de contenido.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido; el código se copió completo (antes solo un resumen).
