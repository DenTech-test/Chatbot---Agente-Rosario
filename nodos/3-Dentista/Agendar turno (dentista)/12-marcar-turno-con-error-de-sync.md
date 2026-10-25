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

- **Entradas**:

  - Ítem de `¿Sync exitosa?` → `Marcar turno con error de sync` (`main`, output 1 → input 0).

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Preparar id para sync').item.json.id] }}"
  }
}
```

`query` completa:

```sql
UPDATE turnos SET estado = 'error', modificado_por = 'sistema' WHERE id = $1
```

- **Expresiones clave**:

```text
={{ [$('Preparar id para sync').item.json.id] }}
```

- **Comportamiento**:

  - Marca el turno como `error` y `modificado_por = 'sistema'`, usando el ID de `Preparar id para sync`. Después intenta Telegram y termina en `Responder error de sincronización`.

- **Salidas**:

  - Resultado del UPDATE dirigido a `Send a text message`; la respuesta de negocio se arma después de Telegram.
  - Sigue por `Marcar turno con error de sync` → `Send a text message` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 1 | `Marcar turno con error de sync` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Marcar turno con error de sync` | `main` / 0 | `Send a text message` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: no configurado; un error detiene el workflow.
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: no configurado.

- **Notas / gotchas**:

  - El ID viene del punto común a inserción y reactivación; no depende de que se haya ejecutado `Insertar turno`.

- **Historial de cambios**:

  - 2026-09-12: nodo clonado del original.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
  - 2026-10-25: documentado W2 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
