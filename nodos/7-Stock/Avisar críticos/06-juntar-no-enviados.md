# Nodo 06: Juntar no enviados

- **ID en n8n**: `7340169d-6ddc-4b0a-8697-e89eab7b9fc4`
- **Workflow / archivo**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Juntar no enviados
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:53.889Z`. Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Empareja avisos y respuestas por posición. Si enviados no es mayor que 0, junta todos sus insumo_ids para desmarcarlos; un destinatario exitoso alcanza para conservar la marca.
- **Rol en el sistema**: Empareja avisos y respuestas por posición. Si enviados no es mayor que 0, junta todos sus insumo_ids para desmarcarlos; un destinatario exitoso alcanza para conservar la marca.
- **Credenciales**: N/A.
- **Entradas**: `Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "mode": "runOnceForAllItems"
}
```

**`jsCode` literal:**

```javascript
const avisos = $('Armar aviso de críticos').all();
const res = $input.all();
const ids = [];
avisos.forEach((a, i) => {
  if (!a.json.consultorio_id) return;
  const enviados = res[i] && res[i].json ? res[i].json.enviados : 0;
  if (!(enviados > 0)) ids.push(...(a.json.insumo_ids || []));
});
return [{ json: {
  avisos: avisos.filter(a => a.json.consultorio_id).length,
  ids
} }];
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Empareja avisos y respuestas por posición. Si enviados no es mayor que 0, junta todos sus insumo_ids para desmarcarlos; un destinatario exitoso alcanza para conservar la marca.

## Salidas

Un ítem `{avisos, ids}`; ids son los insumos a reintentar. Sin críticos: `{avisos: 0, ids: []}`.

`Desmarcar no enviados` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Desmarcar no enviados` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

Se conserva el ítem vacío cuando no hay críticos para devolver un resumen a Sincronizar. Puede llamar al enviador con consultorio 0 sin mandar mensajes. Se deja así por decisión del 13/10. Un crítico incluido en la lista de mañana también puede producir su aviso urgente: ambos mensajes se conservan a propósito.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:53.889Z`.
