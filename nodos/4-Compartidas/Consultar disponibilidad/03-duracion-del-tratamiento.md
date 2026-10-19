# Nodo 03: Duración del tratamiento

- **ID en n8n**: `7cc4ffbb-413d-4788-bb16-e530f7ebbbdc`
- **Workflow / archivo**: "Consultar disponibilidad" (`O0HPAy2gzbT3uveh`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Duración del tratamiento
- **Grupo funcional**: consulta de disponibilidad
- **Estado**: Productivo

- **Descripción**:
  Trae `duracion_minutos` del tratamiento solicitado, necesario para saber
  cuánto tiempo hay que reservar al calcular los slots libres.

- **Rol en el sistema**:
  Sin la duración no se puede calcular si un slot "entra" antes del cierre
  ni si se solapa con un turno ocupado — es un input obligatorio del cálculo
  en `Calcular slots libres`.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ tratamiento_id }`. Viene de: `Consultar disponibilidad`
  (trigger).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query.
  - Query: `SELECT duracion_minutos FROM tratamientos WHERE id = $1`.
  - Query Replacement: `={{ $json.tratamiento_id }}`.

- **Expresiones clave**:
  - `{{ $json.tratamiento_id }}` → parámetro posicional `$1`.

- **Comportamiento**: Corre en paralelo con `Turnos ocupados del día`, sobre
  el mismo item de entrada del trigger.

- **Salidas**: una fila con `duracion_minutos`. Va a: `Merge` (input 1).

- **Conexiones**:
  - Nodo(s) anterior(es): `Consultar disponibilidad` (trigger).
  - Nodo(s) siguiente(s): `Merge`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  Si `tratamiento_id` no existe en `tratamientos`, la query no devuelve
  filas y `Calcular slots libres` fallaría al leer `.first().json`
  (`duracion_minutos` undefined) — no hay manejo explícito de ese caso, se
  asume que quien llama siempre pasa un `tratamiento_id` válido.

- **Historial de cambios**:
  - 2026-08-07: Documentación inicial en
    `Archivo/Consultar disponibilidad/nodes/03-duracion-tratamiento.md`.
  - 2026-09-24: nota escrita en `nodos/4-Compartidas/Consultar disponibilidad/`
    (estructura nueva del L4), sin cambios de comportamiento respecto al
    borrador archivado. Verificada contra n8n (updatedAt
    2026-08-23T17:02:46.951Z).
