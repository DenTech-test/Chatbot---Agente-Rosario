# Nodo 09: Calcular nueva_hora_fin

- **ID en n8n**: `02dd6c44-1640-4f96-8618-ca715674aeef`
- **Workflow / archivo**: `Reagendar turno`
- **Tipo**: Code (`n8n-nodes-base.code`, v2)
- **Nombre visible**: Calcular nueva_hora_fin
- **Grupo funcional**: cálculo y persistencia del nuevo horario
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
  - `nueva_hora_inicio` (del trigger), `duracion_minutos` (de `Duración del
    tratamiento`).

- **Parámetros técnicos**:
  - Mode: Run Once for All Items.
  - Funciones helper `aMinutos`/`aHoraStr` para convertir `HH:MM` ↔ minutos.

- **Expresiones clave**:
  - `$('Reagendar turno').item.json.nueva_hora_inicio`
  - `$json.duracion_minutos` (de `Duración del tratamiento`, nodo anterior
    directo)

- **Comportamiento**:
  Convierte `nueva_hora_inicio` a minutos, suma `duracion_minutos`,
  reconvierte a `HH:MM`. Devuelve `nueva_hora_inicio` (sin modificar) y
  `nueva_hora_fin` calculada.

- **Salidas**:
  - `{ nueva_hora_inicio, nueva_hora_fin }`.
  - Va a `Actualizar turno`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Duración del tratamiento`
  - Nodo(s) siguiente(s): `Actualizar turno`

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n)

- **Notas / gotchas**:
  No maneja el caso de que la nueva hora de fin cruce medianoche
  (`finMin >= 1440`) — asume que todos los tratamientos empiezan y terminan
  el mismo día, consistente con el horario de atención de la clínica
  (09:00–18:00).

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial.
