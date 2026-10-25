# Nodo 18: Traer datos de contacto

- **ID en n8n**: `baadc5cd-01c9-46da-9703-dacebeb2ea20`

- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).

- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.7)

- **Nombre visible**: Traer datos de contacto

- **Grupo funcional**: Aviso al paciente (dentista agendó) — datos de contacto

- **Estado**: Productivo.

- **Descripción**:

  Trae el teléfono/nombre del paciente y el nombre del dentista, para armar
  el mensaje de aviso.

- **Rol en el sistema**:

  El workflow original ("Agendar turno", paciente) nunca necesitó estos
  datos, solo trabaja con los `id` numéricos — este nodo es el primero de la
  Función 1 de `today's plan/notificacion-acciones-dentista.md` (aviso al
  paciente cuando el dentista le agenda un turno).

- **Credenciales**:

  - `Postgres account` (id `BxgCJtUlvqAcshZQ`).

- **Entradas**:

  - Ítem de `¿Sync exitosa?` → `Traer datos de contacto` (`main`, output 0 → input 0).
  - Lee `cliente_id` y `dentista_id` del trigger `Agendar turno`.

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Agendar turno').item.json.cliente_id, $('Agendar turno').item.json.dentista_id] }}"
  }
}
```

`query` completa:

```sql
SELECT cli.numero AS telefono_paciente, cli.nombre AS nombre_paciente,
       den.nombre AS nombre_dentista
FROM clientes cli, clientes den
WHERE cli.id = $1 AND den.id = $2
```

- **Expresiones clave**:

```text
={{ [$('Agendar turno').item.json.cliente_id, $('Agendar turno').item.json.dentista_id] }}
```

- **Comportamiento**:

  - Consulta en `clientes` teléfono y nombre del paciente y nombre del dentista. Inicia el aviso tras sincronizar; `Responder éxito` se ejecuta después del historial.

- **Salidas**:

  - `{ telefono_paciente, nombre_paciente, nombre_dentista }`. Con 0 filas, `alwaysOutputData: true` permite seguir con un ítem vacío.
  - Sigue por `Traer datos de contacto` → `Buscar contacto en Chatwoot (agendar dentista)` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 0 | `Traer datos de contacto` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Traer datos de contacto` | `main` / 0 | `Buscar contacto en Chatwoot (agendar dentista)` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: `true`; mantiene la salida con 0 filas.

- **Notas / gotchas**:

  - `alwaysOutputData: true` mantiene la cadena con 0 filas; `onError: continueRegularOutput` la mantiene tras un error. Los datos se leen del trigger, no de la respuesta de Calendar.

- **Historial de cambios**:

  - 2026-09-12: nodo creado (`today's plan/notificacion-acciones-dentista.md`, Función 1).
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-06 (tanda 1): Cadena de aviso completa con `onError: continueRegularOutput` (nodos 18-23). Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
  - 2026-10-25: documentado W2 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:29.582Z`.
