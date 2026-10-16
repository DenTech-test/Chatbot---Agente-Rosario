# Nodo 04: Armar aviso de críticos

- **ID en n8n**: `6c73dae2-b4fb-4003-91d7-c40840fa2ba3`
- **Workflow / archivo**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar aviso de críticos
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T15:56:53.889Z`. Productivo; versión publicada `aeddb877-5424-4ab0-b777-912fe3dfd097`, idéntica al borrador (`activeVersion.sameAsDraft: true`).

- **Descripción**: Arma un mensaje por consultorio con stock y días estimados. Sin críticos devuelve un ítem de consultorio 0, texto vacío e insumo_ids vacío para conservar la respuesta del sub-workflow.
- **Rol en el sistema**: Arma un mensaje por consultorio con stock y días estimados. Sin críticos devuelve un ítem de consultorio 0, texto vacío e insumo_ids vacío para conservar la respuesta del sub-workflow.
- **Credenciales**: N/A.
- **Entradas**: `Marcar críticos nuevos` (main, output 0 → entrada 0)

## Parámetros técnicos


```json
{
  "mode": "runOnceForAllItems"
}
```

**`jsCode` literal:**

```javascript
const plural = (n, u) => {
  if (n === 1 || !u) return u;
  if (/[aeiou]$/i.test(u)) return u + 's';
  if (/[dlnr]$/i.test(u)) return u + 'es';
  return u;
};
const avisos = $input.all().filter(i => i.json.consultorio_id);
if (!avisos.length) return [{ json: { consultorio_id: 0, texto: '', insumo_ids: [] } }];
return avisos.map(a => {
  const lineas = a.json.insumos.map(x => {
    if (x.stock <= 0) return `- ${x.insumo}: no queda`;
    const dura = x.dias === null || x.dias === undefined ? ''
      : x.dias <= 1 ? ' (alcanza para hoy o mañana)' : ` (alcanza para unos ${x.dias} días)`;
    return `- ${x.insumo}: quedan ${x.stock} ${plural(x.stock, x.unidad)}${dura}`;
  });
  return { json: {
    consultorio_id: a.json.consultorio_id,
    insumo_ids: a.json.insumo_ids || [],
    texto: 'Te aviso que se está por terminar algo que necesitás para atender:\n\n'
      + lineas.join('\n')
      + '\n\nConviene comprarlo antes del día de compras. Si ya lo compraste, avisame cuánto y lo sumo.'
  } };
});
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Arma un mensaje por consultorio con stock y días estimados. Sin críticos devuelve un ítem de consultorio 0, texto vacío e insumo_ids vacío para conservar la respuesta del sub-workflow.

## Salidas

`{consultorio_id, insumo_ids, texto}` por consultorio. Sin críticos: `{consultorio_id: 0, texto: "", insumo_ids: []}`.

`Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Marcar críticos nuevos` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

Se conserva el ítem vacío cuando no hay críticos para devolver un resumen a Sincronizar. Puede llamar al enviador con consultorio 0 sin mandar mensajes. Se deja así por decisión del 13/10. Un crítico incluido en la lista de mañana también puede producir su aviso urgente: ambos mensajes se conservan a propósito.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:53.889Z`.
