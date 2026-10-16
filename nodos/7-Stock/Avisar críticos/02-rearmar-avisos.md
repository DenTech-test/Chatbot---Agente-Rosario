# Nodo 02: Rearmar avisos

- **ID en n8n**: `f1c3a315-a332-414b-b311-0502be71e5b1`
- **Workflow / archivo**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Rearmar avisos
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:53.889Z`. Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Limpia alerta_critico_at de insumos que ya no están en Comprar ya según estado_compra_insumos; habilita un aviso futuro si vuelven a caer.
- **Rol en el sistema**: Limpia alerta_critico_at de insumos que ya no están en Comprar ya según estado_compra_insumos; habilita un aviso futuro si vuelven a caer.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `When Executed by Another Workflow` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "operation": "executeQuery",
  "options": {}
}
```

**`query` literal:**

```sql
UPDATE insumos i
SET alerta_critico_at = NULL
FROM estado_compra_insumos e
WHERE e.insumo_id = i.id
  AND i.alerta_critico_at IS NOT NULL
  AND e.estado <> 'Comprar ya'
RETURNING i.id
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Limpia alerta_critico_at de insumos que ya no están en Comprar ya según estado_compra_insumos; habilita un aviso futuro si vuelven a caer.

## Salidas

IDs desmarcados por RETURNING i.id; sin filas emite ítem vacío y sigue por alwaysOutputData.

`Marcar críticos nuevos` (main, output 0 → entrada 0)

Con 0 filas emite un ítem vacío por `alwaysOutputData: true` y deja correr el nodo siguiente.

## Conexiones

- **Nodo(s) anterior(es)**: `When Executed by Another Workflow` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Marcar críticos nuevos` (main, output 0 → entrada 0)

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
