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

  - Fecha exacta no registrada: nodo creado junto con la extracción de la
    sincronización a sub-workflow.
  - 2026-08-23 (aprox.): Query Replacement cambiada a `Preparar id para
    sync` como parte del fix de duplicados.
  - 2026-09-24: Nota creada por primera vez, verificada contra n8n.
  - 2026-10-08: escritura de `modificado_por` y motivo documentados contra la versión publicada.
  - 2026-10-25: documentado W1 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:19.238Z`.
