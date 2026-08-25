# Nodo 30: Actualizar turno

- **ID en n8n**: `83e4e970-a92b-4e95-a661-85251f322fdc`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `operation: update`)
- **Nombre visible**: Actualizar turno
- **Grupo funcional**: Persistencia del reagendado
- **Estado**: Productivo.

- **Descripción**:
  Actualiza `fecha`, `hora_inicio` y `hora_fin` del turno con los valores
  nuevos.

- **Rol en el sistema**:
  Es la escritura real que efectiviza el reagendado en `turnos`.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ nueva_hora_inicio, nueva_hora_fin }`. Viene de: `Calcular nueva_hora_fin`.

- **Parámetros técnicos**:
  - `schema`: `public`, `table`: `turnos`, `operation`: `update`.
  - Columnas mapeadas: `id = {{ $('Reagendar turno').item.json.turno_id }}`,
    `hora_inicio = {{ $json.nueva_hora_inicio }}`, `fecha = {{
    $('Reagendar turno').item.json.nueva_fecha }}`, `hora_fin = {{
    $json.nueva_hora_fin }}` (matching column: `id`).

- **Expresiones clave**:
  - `{{ $('Reagendar turno').item.json.turno_id }}` / `.nueva_fecha` →
    referencia directa al trigger.
  - `{{ $json.nueva_hora_inicio }}` / `.nueva_hora_fin` → del ítem actual
    (salida de `Calcular nueva_hora_fin`).

- **Comportamiento**: Actualiza las 3 columnas de fecha/hora del turno, sin tocar el resto.

- **Salidas**: `{ success: true }`. Va a: `Actualizar evento`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Calcular nueva_hora_fin`.
  - Nodo(s) siguiente(s): `Actualizar evento`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-09: nodo clonado tal cual del original.
