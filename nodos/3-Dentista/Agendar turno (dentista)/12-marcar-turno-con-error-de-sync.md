# Nodo 12: Marcar turno con error de sync

- **ID en n8n**: `c7509628-48c9-4422-a2ef-d67b841658da`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Marcar turno con error de sync
- **Grupo funcional**: Manejo de error de sincronización
- **Estado**: Productivo.

- **Descripción**:
  Marca el turno como `error` cuando la sincronización con Calendar falló.

- **Rol en el sistema**:
  Deja el turno en un estado que `Buscar turno error existente` puede
  reutilizar en un reintento, en vez de dejarlo `confirmado` sin evento real
  en Calendar.

- **Credenciales**:
  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**: ítem de `¿Sync exitosa?` (rama false). Viene de: `¿Sync exitosa?`.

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
  - `$('Preparar id para sync').item.json.id` → referencia al punto de
    fusión (nodo 08), no a `Insertar turno` directo — así funciona sin
    importar si el turno vino de la rama de inserción o de reactivación.

- **Comportamiento**: Actualiza `estado` a `error`.

- **Salidas**: `{ success: true }`. Va a: `Responder error de sincronización`
  **y**, en paralelo, `Send a text message`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Sync exitosa?` (rama false).
  - Nodo(s) siguiente(s): `Responder error de sincronización`, `Send a text message`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - `modificado_por = 'sistema'`: marcar el error tras fallar Calendar es una acción automática, aunque el agendado haya sido solicitado por una persona.

- **Historial de cambios**:
  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
