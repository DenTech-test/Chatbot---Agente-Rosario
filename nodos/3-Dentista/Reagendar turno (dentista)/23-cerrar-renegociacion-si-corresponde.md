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

- **Entradas**: Resultado de ¿Sync exitosa? por true; obtiene `turno_id` del trigger Reagendar turno, no de `$json`.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):
  - Reintento: 3 intentos, 3 s entre intentos (tema 49, 16/10)

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Reagendar turno').item.json.turno_id] }}"
  }
}
```

`query` completo:

```sql
UPDATE renegociaciones_activas
SET estado = 'resuelta', updated_at = now()
WHERE turno_id = $1 AND estado = 'pendiente'
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
={{ [$('Reagendar turno').item.json.turno_id] }}
```

- **Comportamiento**: Tras la sincronización exitosa, marca resuelta la renegociación pendiente del turno; después salen la respuesta al Asesor y el aviso al paciente.

- **Salidas**: Filas devueltas por la consulta o resultado de escritura. Con 0 filas emite un ítem vacío y los sucesores pueden correr. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `¿Sync exitosa?` | `main` / 0 | `Cerrar renegociación si corresponde` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Cerrar renegociación si corresponde` | `main` / 0 | `Responder éxito` / 0 |
  | `Cerrar renegociación si corresponde` | `main` / 0 | `Buscar contacto en Chatwoot (reagendar dentista)` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput", "alwaysOutputData": true}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - No tiene RETURNING, pero `alwaysOutputData: true` mantiene el recorrido aun cuando no había renegociación pendiente. Si falla el cierre, continúa por `continueRegularOutput`.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Tras la sincronización exitosa, marca resuelta la renegociación pendiente del turno; después salen la respuesta al Asesor y el aviso al paciente. Decisión 2b: cerrar la renegociación impide que el cron cancele a las 72 h el turno que el dentista acaba de mover. Va en serie antes de la respuesta y del aviso; los sucesores leen el trigger y Traer turno, no dependen de su $json. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:40.784Z`.
