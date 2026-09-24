# Nodo 17: Insertar turno

- **ID en n8n**: `33bc2602-3d1f-4146-b481-d2379edbefc4`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6, `operation: insert`)
- **Nombre visible**: Insertar turno
- **Grupo funcional**: Persistencia del turno nuevo
- **Estado**: Productivo.

- **Descripción**:
  Inserta la fila nueva del turno en `turnos`, con `estado = 'confirmado'`.

- **Rol en el sistema**:
  Es la escritura real que efectiviza el agendado cuando no había ninguna
  fila `error` reutilizable.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ hora_inicio, hora_fin }` (de `Calcular hora_fin`), más
  `cliente_id`/`dentista_id`/`tratamiento_id`/`fecha` del trigger.

- **Parámetros técnicos**:
  - `schema`: `public`, `table`: `turnos`, `operation`: insert (por
    `matchingColumns: ["id"]` sin dato de `id` mapeado, n8n inserta).
  - Columnas mapeadas: `cliente_id = {{$('Agendar turno').item.json.cliente_id}}`,
    `tratamiento_id = {{$('Agendar turno').item.json.tratamiento_id}}`,
    `dentista_id = {{$('Agendar turno').item.json.dentista_id}}`,
    `fecha = {{$('Agendar turno').item.json.fecha}}`,
    `hora_inicio = {{$json.hora_inicio}}`, `hora_fin = {{$json.hora_fin}}`,
    `estado = "confirmado"`, `recordatorio_24h_enviado = false`,
    `recordatorio_2h_enviado = false`.

- **Expresiones clave**:
  - `$('Agendar turno').item.json.<campo>` → datos del trigger.
  - `$json.hora_inicio` / `.hora_fin` → salida de `Calcular hora_fin`.

- **Comportamiento**: Inserta la fila nueva.

- **Salidas**: `{ id: number, ... }` (fila insertada). Va a: `Preparar id para sync`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Calcular hora_fin`.
  - Nodo(s) siguiente(s): `Preparar id para sync`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - No completa `modificado_por` (`today's plan/historial-de-turnos.md`,
    paso 4 — sigue sin aplicarse en este workflow).

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
