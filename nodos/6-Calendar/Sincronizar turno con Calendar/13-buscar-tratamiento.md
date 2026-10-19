# Nodo 13: Buscar tratamiento

- **ID en n8n**: `98930688-77cc-4013-aa91-18f018d7f215`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Buscar tratamiento
- **Grupo funcional**: sincronización con Google Calendar — creación de evento
- **Estado**: Productivo

- **Descripción**:
  Trae el nombre del tratamiento del turno, para completar el título
  (`summary`) del evento nuevo de Calendar junto con el nombre del
  paciente.

- **Rol en el sistema**:
  Segundo dato necesario para armar `summary: "<paciente> - <tratamiento>"`
  antes de crear el evento.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ tratamiento_id }` (de `Traer turno completo`,
  referenciado por nombre de nodo). Viene de: `Buscar nombre del paciente`.

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query.
  - Query: `SELECT nombre FROM tratamientos WHERE id = $1`.
  - Query Replacement: `={{ [$('Traer turno completo').item.json.tratamiento_id] }}`.

- **Expresiones clave**:
  - `{{ $('Traer turno completo').item.json.tratamiento_id }}` → parámetro
    posicional `$1`.

- **Comportamiento**: devuelve una fila con `nombre` (del tratamiento).

- **Salidas**: `{ nombre }`. Va a: `Crear turno en Google Calendar1`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Buscar nombre del paciente`.
  - Nodo(s) siguiente(s): `Crear turno en Google Calendar1`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  Mismo riesgo que `03-duracion-del-tratamiento.md` de "Consultar
  disponibilidad": si `tratamiento_id` no existe en `tratamientos`, esta
  query no devuelve filas y `Crear turno en Google Calendar1` fallaría al
  leer `.item.json.nombre` — sin manejo explícito de ese caso.

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
