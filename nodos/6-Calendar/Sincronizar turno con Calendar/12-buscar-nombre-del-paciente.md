# Nodo 12: Buscar nombre del paciente

- **ID en n8n**: `9beaa816-54ea-48d6-b9ed-df46a1e7e706`
- **Workflow / archivo**: "Sincronizar turno con Calendar" (`EiYAShjmkhLNSSpj`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Buscar nombre del paciente
- **Grupo funcional**: sincronización con Google Calendar — creación de evento
- **Estado**: Productivo

- **Descripción**:
  Trae el nombre del paciente dueño del turno, para armar el título
  (`summary`) del evento nuevo de Calendar.

- **Rol en el sistema**:
  Es el primer paso del sub-flujo "crear evento nuevo", al que convergen
  dos caminos distintos: un turno que nunca tuvo evento, y un turno cuya
  actualización (`PATCH`) falló (ver "Conexiones").

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: `{ cliente_id }` (de `Traer turno completo`, referenciado
  por nombre de nodo). Viene de: `¿tiene google_event_id? (confirmado)`
  (rama false) **y** de `Actualizar evento` (salida de error).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - Operation: Execute Query.
  - Query: `SELECT nombre FROM clientes WHERE id = $1`.
  - Query Replacement: `={{ [$('Traer turno completo').item.json.cliente_id] }}`.

- **Expresiones clave**:
  - `{{ $('Traer turno completo').item.json.cliente_id }}` → parámetro
    posicional `$1`.

- **Comportamiento**: devuelve una fila con `nombre`. Corre exactamente
  igual sin importar por cuál de los dos caminos llegó (no distingue "sin
  evento previo" de "falló la actualización").

- **Salidas**: `{ nombre }`. Va a: `Buscar tratamiento`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿tiene google_event_id? (confirmado)` (rama
    false); `Actualizar evento` (salida de error).
  - Nodo(s) siguiente(s): `Buscar tratamiento`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  Nodo de convergencia (dos caminos de entrada distintos) — un patrón
  equivalente al de `Preparar id para sync` en "Agendar turno"
  (`nodos/2-Paciente/Agendar turno/08-preparar-id-para-sync.md`), aunque
  acá no hace falta un nodo intermedio de normalización porque ambos
  caminos ya llegan con el mismo shape (el ítem de `Traer turno completo`,
  sin transformar).

- **Historial de cambios**:
  - Fecha exacta no registrada en el proyecto (workflow creado 2026-08-14):
    documentación inicial.
  - 2026-09-24: nota creada por primera vez en
    `nodos/6-Calendar/Sincronizar turno con Calendar/` (L4), verificada
    contra n8n (updatedAt 2026-09-06T20:49:08.954Z).
