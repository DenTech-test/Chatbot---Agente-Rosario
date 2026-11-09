# Nodo 04: Armar aviso de críticos

- **ID en n8n**: `6c73dae2-b4fb-4003-91d7-c40840fa2ba3`
- **Workflow / archivo**: Avisar críticos (`GQnLCLDo45VTzuBd`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar aviso de críticos
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo.


- **Descripción**: Arma un mensaje por consultorio con stock y días estimados. Sin críticos devuelve un ítem de consultorio 0, texto vacío e insumo_ids vacío para conservar la respuesta del sub-workflow.
- **Rol en el sistema**: Arma un mensaje por consultorio con stock y días estimados. Sin críticos devuelve un ítem de consultorio 0, texto vacío e insumo_ids vacío para conservar la respuesta del sub-workflow.
- **Credenciales**: N/A.
- **Entradas**: `Marcar críticos nuevos` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `b17ca4fb-77d3-4089-ad39-5dbe5f9c4d05`; `updatedAt: 2026-11-09T17:35:03.583Z`; leído el 2026-11-09. Publicado = borrador.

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
const INSUMOS_PT = {'Guantes de nitrilo':'Luvas de nitrilo','Barbijos':'Máscaras','Campos descartables':'Campos descartáveis','Eyectores':'Sugadores','Anestesia (carpule)':'Anestesia (tubete)','Agujas dentales':'Agulhas odontológicas','Gel de blanqueamiento':'Gel clareador','Hipoclorito de sodio':'Hipoclorito de sódio'};
const UNIDADES_PT = {unidad:['unidade','unidades'],par:['par','pares'],ml:['ml','ml'],uso:['uso','usos'],envase:['embalagem','embalagens']};
const unidadPt = (n, u) => { const p = UNIDADES_PT[u]; return p ? p[n === 1 ? 0 : 1] : u; };
const lineaPt = (x) => {
  const nombre = INSUMOS_PT[x.insumo] || x.insumo;
  if (x.stock <= 0) return `- ${nombre}: acabou`;
  const dura = x.dias === null || x.dias === undefined ? ''
    : x.dias <= 1 ? ' (dá até hoje ou amanhã)' : ` (dá para cerca de ${x.dias} dias)`;
  return `- ${nombre}: restam ${x.stock} ${unidadPt(x.stock, x.unidad)}${dura}`;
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
    texto_pt: 'Aviso que está acabando algo de que você precisa para atender:\n\n' + a.json.insumos.map(lineaPt).join('\n') + '\n\nÉ recomendável comprar antes do dia de compras. Se você já comprou, me informe a quantidade e eu acrescento ao estoque.',
    texto: 'Te aviso que se está por terminar algo que necesitás para atender:\n\n'
      + lineas.join('\n')
      + '\n\nConviene comprarlo antes del día de compras. Si ya lo compraste, avisame cuánto y lo sumo.'
  } };
});
```

## Expresiones clave

N/A.

## Comportamiento

Genera y pasa texto_pt además de texto. Traduce insumos conocidos y unidades; conserva los nombres desconocidos y el camino sin críticos.

Arma un mensaje por consultorio con stock y días estimados. Sin críticos devuelve un ítem de consultorio 0, texto vacío e insumo_ids vacío para conservar la respuesta del sub-workflow.

## Salidas

`{consultorio_id, insumo_ids, texto, texto_pt}` por consultorio. Sin críticos: `{consultorio_id: 0, texto: "", insumo_ids: []}`.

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

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T15:56:53.889Z`.
