# Nodo 12: Marcar turno con error de sync

- **ID en n8n**: `0316850f-95c9-4e5c-bd38-076bcd5c1134`
- **Workflow / archivo**: `"Agendar turno"` (`mzjO31ZGj9opz0d4`)
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Marcar turno con error de sync
- **Grupo funcional**: Sincronización con Google Calendar — manejo de error
- **Estado**: Productivo

- **Descripción**:
  Marca el turno como `estado = 'error'` cuando la sincronización con
  Google Calendar falló.

- **Rol en el sistema**:
  Deja registrado en base que el turno no quedó realmente confirmado en
  Calendar, para que un reintento posterior del paciente pueda ser
  detectado y reutilizado por `Buscar turno error existente` (nodo 05) en
  vez de crear un duplicado.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`)

- **Entradas**:
  - Viene de `¿Sync exitosa?` (rama false).

- **Parámetros técnicos**:
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)
  - `operation`: `executeQuery`.
  - Query completa:

```sql
UPDATE turnos SET estado = 'error', modificado_por = 'sistema' WHERE id = $1
```

  - `options.queryReplacement`:

```
={{ [$('Preparar id para sync').item.json.id] }}
```

- **Expresiones clave**:
  - `$('Preparar id para sync').item.json.id` → id del turno, tomado del
    nodo de fusión (nodo 08), no del item actual — así funciona sin
    importar si el turno vino de `Insertar turno` o de `Reactiva turno
    existente`.

- **Comportamiento**:
  Update simple sobre una sola fila.

- **Salidas**:
  - Confirmación del update.
  - Va a `Responder error de sincronización` y a `Send a text message` (dos
    salidas en paralelo).

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama false)
  - Nodo(s) siguiente(s): `Responder error de sincronización`, `Send a text
    message` (ambos reciben el mismo output)

- **Manejo de errores (configuración)**:
  N/A (comportamiento por defecto de n8n).

- **Notas / gotchas**:
  - `modificado_por = 'sistema'`: marcar el error tras fallar Calendar es una acción automática, aunque el agendado haya sido solicitado por una persona.
  Antes del fix de duplicados, la Query Replacement usaba
  `$('Insertar turno').item.json.id` directamente. Se cambió a
  `$('Preparar id para sync').item.json.id` (decisión 4 del plan) porque,
  si la ejecución venía por la rama de "fila reactivada", `Insertar turno`
  nunca corría y esa referencia se rompía.

- **Historial de cambios**:
  - Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-08-23 (aprox.): Query Replacement cambiada a `Preparar id para
    sync` como parte del fix de duplicados.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
