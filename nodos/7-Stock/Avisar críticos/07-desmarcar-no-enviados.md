# Nodo 07: Desmarcar no enviados

- **ID en n8n**: `0742d5fa-8dac-47ac-ade5-e5aa967afc69`
- **Workflow / archivo**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Desmarcar no enviados
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:53.889Z`. Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Limpia alerta_critico_at de los IDs cuyo aviso no recibió nadie: se reintentan en la próxima sincronización o cron.
- **Rol en el sistema**: Limpia alerta_critico_at de los IDs cuyo aviso no recibió nadie: se reintentan en la próxima sincronización o cron.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `Juntar no enviados` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [JSON.stringify($json.ids)] }}"
  }
}
```

**`query` literal:**

```sql
UPDATE insumos
SET alerta_critico_at = NULL
WHERE id IN (SELECT x::bigint FROM jsonb_array_elements_text($1::jsonb) x)
RETURNING id
```

## Expresiones clave

**`options.queryReplacement`**:

```text
={{ [JSON.stringify($json.ids)] }}
```

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Limpia alerta_critico_at de los IDs cuyo aviso no recibió nadie: se reintentan en la próxima sincronización o cron.

## Salidas

IDs desmarcados por RETURNING id; sin filas conserva un ítem para que Resumen responda.

`Resumen` (main, output 0 → entrada 0)

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Conexiones

- **Nodo(s) anterior(es)**: `Juntar no enviados` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Resumen` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "alwaysOutputData": true,
  "executeOnce": true
}
```


- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

Se conserva el ítem vacío cuando no hay críticos para devolver un resumen a Sincronizar. Puede llamar al enviador con consultorio 0 sin mandar mensajes. Se deja así por decisión del 13/10. Un crítico incluido en la lista de mañana también puede producir su aviso urgente: ambos mensajes se conservan a propósito.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:53.889Z`.
