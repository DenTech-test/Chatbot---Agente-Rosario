# Nodo 05: Armar mensaje de lista

- **ID en n8n**: `ca627f4f-ce84-4170-9f4e-83b5f6dd69a9`
- **Workflow / archivo**: Generar lista de compra (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar mensaje de lista
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

**Fuente**: `n8n-nativo.get_workflow_details`, leído el 2026-10-15; `updatedAt: 2026-10-13T22:10:59.865Z`. **Borrador sin publicar** (`active: false`, `activeVersionId: null`), versión `6fe9413b-d386-4b04-9c49-f9c7b011b4ab`. No se publica porque publicarlo prende el cron; la activación corresponde al paso 46 de `today's plan/control-de-stock.md`.

- **Descripción**: Arma lista por proveedor con cantidades en unidad de compra y cómo confirmar con excepciones. Si hay consultorio y cero listas dice que mañana no hace falta comprar; sin resultado o consultorio descarta el ítem y no envía.
- **Rol en el sistema**: Arma lista por proveedor con cantidades en unidad de compra y cómo confirmar con excepciones. Si hay consultorio y cero listas dice que mañana no hace falta comprar; sin resultado o consultorio descarta el ítem y no envía.
- **Credenciales**: N/A.
- **Entradas**: `Call 'Generar lista de compras'` (main, output 0 → entrada 0)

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
const cons = $('Consultorios que compran mañana').all();
return $input.all().map((it, i) => {
  const consultorio_id = cons[i] ? cons[i].json.consultorio_id : 0;
  const r = it.json.resultado;
  if (!r || !consultorio_id) return null;
  const listas = r.listas || [];
  if (!listas.length) {
    return { json: { consultorio_id, texto: 'Mañana es día de compras. Por ahora no hace falta comprar nada.' } };
  }
  const bloques = listas.map(l =>
    `*${l.proveedor}*\n` +
    (l.items || []).map(x => `- ${x.insumo}: ${x.cantidad} ${plural(x.cantidad, x.unidad)}`).join('\n'));
  return { json: { consultorio_id, texto:
    'Mañana es día de compras. Esto es lo que hay que comprar:\n\n' +
    bloques.join('\n\n') +
    '\n\nCuando compren, avisame "compré todo" y lo que haya cambiado (por ejemplo: "de guantes traje 3 cajas" o "no había gasas"). Con que me avise uno alcanza.'
  } };
}).filter(Boolean);
```

## Expresiones clave

Las expresiones se copian completas en los parámetros anteriores (incluidos `queryReplacement`, mappings y `$fromAI` cuando aplican); se evalúan sobre el ítem o sobre el nodo nombrado. Si no hay expresiones: N/A.

## Comportamiento

Arma lista por proveedor con cantidades en unidad de compra y cómo confirmar con excepciones. Si hay consultorio y cero listas dice que mañana no hace falta comprar; sin resultado o consultorio descarta el ítem y no envía.

## Salidas

Por consultorio válido `{consultorio_id, texto}`; si no hay resultado o consultorio, `[]`. Sin compras necesarias pero con consultorio válido, texto que lo informa.

`Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0)

N/A; ver código/condiciones y destino de cada salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Call 'Generar lista de compras'` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Call 'Avisar a dentistas del consultorio'` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (falla y detiene el workflow con el comportamiento por defecto; sin reintentos explícitos).

- **Error del workflow**: Sin `settings.errorWorkflow`.

## Notas / gotchas

N/A; ver código/condiciones y destino de cada salida.

El cambio está **en borrador sin publicar**. No confundir estado de documentación completo con cron activado. Falta configurar `errorWorkflow` antes del paso 46. `lista_enviada_para` y `recordada_at` se marcan antes del envío: un fallo de envío no libera esas reservas automáticamente.

## Historial de cambios

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
