# Nodo 02: Renegociaciones a vencer

- **ID en n8n**: `4ad0476a-bb00-4eb1-80a9-2e79f3a9bd3b`
- **Workflow / archivo**: "Vencer renegociaciones" (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7, `executeQuery`)
- **Nombre visible**: Renegociaciones a vencer
- **Grupo funcional**: Barrido de mantenimiento (`renegociacion-vencida.md`, Parte A)
- **Estado**: Productivo.

- **Descripción**:
  Busca todas las renegociaciones `pendiente` que ya vencieron: pasaron 72 h desde que se crearon (plazo fijo: no se reinicia si el paciente contesta), o la fecha/hora del turno afectado ya pasó.

- **Rol en el sistema**:
  Es el chequeo central del barrido — si esta query devuelve 0 filas, el resto del workflow no tiene nada que procesar (`Loop Over Items` termina ahí).

- **Credenciales**: `Postgres account` (`BxgCJtUlvqAcshZQ`).

- **Entradas**: ítem vacío de `Schedule Trigger`.

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `3b76ac1f-7786-4d0b-b957-fcf8577ad75c`; `updatedAt: 2026-11-09T17:36:08.407Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

- Reintento: 3 intentos, 3000 ms entre intentos.

```json
{
  "operation": "executeQuery",
  "options": {}
}
```

**`query` literal:**

```sql
SELECT r.id            AS renegociacion_id,
       r.turno_id,
       r.cliente_id,
       r.conversation_id,
       to_char(t.fecha, 'YYYY-MM-DD') AS turno_fecha,
       t.hora_inicio    AS turno_hora,
       cli.nombre       AS paciente_nombre,
       cli.numero       AS paciente_telefono,
       cli.idioma       AS paciente_idioma,
       den.nombre       AS dentista_nombre
FROM renegociaciones_activas r
JOIN turnos    t   ON t.id  = r.turno_id
JOIN clientes  cli ON cli.id = r.cliente_id
JOIN clientes  den ON den.id = r.dentista_id
WHERE r.estado = 'pendiente'
  AND (
        now() - r.created_at > interval '72 hours'
     OR (t.fecha + t.hora_inicio) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
  )
```

- **Expresiones clave**:

N/A.

- **Comportamiento**: Devuelve una fila por cada renegociación vencida, con todos los datos que necesitan los nodos siguientes (turno, paciente, dentista) para no tener que volver a consultarlos.

- **Salidas**: `{ renegociacion_id, turno_id, cliente_id, conversation_id, turno_fecha, turno_hora, paciente_nombre, paciente_telefono, paciente_idioma, dentista_nombre }` (0 o más filas) → `Loop Over Items`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Schedule Trigger`.
  - Nodo(s) siguiente(s): `Loop Over Items`.

- **Manejo de errores (configuración)**: N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  - `cli.numero` es la columna de teléfono — mismo alias que usa `Turnos afectados` en "Detectar turnos afectados" (nota 02).
  - Zona horaria: la comparación usa `AT TIME ZONE 'America/Argentina/Buenos_Aires'` a propósito (ver `Archivo/Reagendar turno/planes/2026-09-28.md`) — n8n corre en hora de Nueva York, Supabase en UTC, y esta query ya corrige explícitamente contra la hora de {{CIUDAD}}.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
  - 2026-09-08 (`renegociacion-vencida.md`, Parte A): nodo creado con la query completa (las dos condiciones de vencimiento).
  - 2026-09-24: primera documentación (L7).
