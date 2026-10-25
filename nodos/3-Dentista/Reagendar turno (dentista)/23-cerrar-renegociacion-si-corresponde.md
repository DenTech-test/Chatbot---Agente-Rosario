# Nodo 23: Cerrar renegociación si corresponde

- **ID en n8n**: `c4bae241-4fa4-4e8f-a23c-555c053d13cb`

- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).

- **Tipo**: `n8n-nodes-base.postgres`, v2.6.

- **Nombre visible**: Cerrar renegociación si corresponde

- **Grupo funcional**: 3-Dentista — Reagendar turno (dentista).

- **Estado**: Productivo.

- **Descripción**: Tras la sincronización exitosa, marca resuelta la renegociación pendiente del turno; después salen la respuesta al Asesor y el aviso al paciente.

- **Rol en el sistema**: Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json.

- **Credenciales**:

  - `Postgres account` (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).

- **Entradas**:

  - Ítem de `¿Sync exitosa?` → `Cerrar renegociación si corresponde` (`main`, output 0 → input 0).

- **Parámetros técnicos**:

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Reagendar turno').item.json.turno_id] }}"
  }
}
```

`query` completa:

```sql
UPDATE renegociaciones_activas
SET estado = 'resuelta', updated_at = now()
WHERE turno_id = $1 AND estado = 'pendiente'
```

- **Expresiones clave**:

```text
={{ [$('Reagendar turno').item.json.turno_id] }}
```

- **Comportamiento**:

  - Marca la renegociación pendiente del turno como `resuelta` y actualiza `updated_at`. Continúa en serie a `Buscar contacto en Chatwoot (reagendar dentista)`.

- **Salidas**:

  - Resultado del UPDATE; con 0 filas `alwaysOutputData: true` mantiene la salida y permite seguir.
  - Sigue por `Cerrar renegociación si corresponde` → `Buscar contacto en Chatwoot (reagendar dentista)` (`main`, output 0 → input 0).

- **Conexiones**:

  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 0 | `Cerrar renegociación si corresponde` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Cerrar renegociación si corresponde` | `main` / 0 | `Buscar contacto en Chatwoot (reagendar dentista)` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `continueRegularOutput`.
  - `retryOnFail`: `true`; `maxTries: 3`, `waitBetweenTries: 3000` ms.
  - `alwaysOutputData`: `true`; mantiene la salida con 0 filas.

- **Notas / gotchas**:

  - Sin `RETURNING`; `alwaysOutputData: true` y `onError: continueRegularOutput` mantienen la cadena aun sin renegociación pendiente o si falla el cierre.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Tras la sincronización exitosa, marca resuelta la renegociación pendiente del turno; después salen la respuesta al Asesor y el aviso al paciente. Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:40.784Z`.
  - 2026-10-25: documentado W4 de respuesta-subworkflows-y-horario (publicado el 2026-10-21 15:07 UTC); parámetros, settings y conexiones verificados con n8n-nativo, publicado = borrador; `updatedAt` `2026-10-20T23:01:44.963Z`.
