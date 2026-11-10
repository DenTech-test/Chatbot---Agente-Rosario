# Nodo 05: Armar mensaje de lista

- **ID en n8n**: `ca627f4f-ce84-4170-9f4e-83b5f6dd69a9`
- **Workflow / archivo**: "Generar lista de compra" (`Ih33GYNAknuIGfEu`).
- **Tipo**: `n8n-nodes-base.code` (v2).
- **Nombre visible**: Armar mensaje de lista
- **Grupo funcional**: Generar lista de compra, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-10-28T16:32:54.652Z`.

- **Descripción**: Recupera el consultorio con itemMatching(i), arma la lista por proveedor y descarta resultados vacíos. Si no encuentra el consultorio, lanza un error en vez de asociarlo a otro ítem.
- **Rol en el sistema**: Es el texto que ve el dentista: lista por proveedor, en unidad de compra, y cómo confirmar con excepciones.
- **Credenciales**: N/A.
- **Entradas**: `Call 'Generar lista de compras'` (main, salida 0 → entrada 0)

## Parámetros técnicos

`jsCode` literal:

```js
const plural = (n, u) => {
  if (n === 1 || !u) return u;
  if (/[aeiou]$/i.test(u)) return u + 's';
  if (/[dlnr]$/i.test(u)) return u + 'es';
  return u;
};
return $input.all().map((it, i) => {
  const origen = $('Consultorios que compran mañana').itemMatching(i);
  const consultorio_id = origen && origen.json.consultorio_id;
  if (!consultorio_id) throw new Error(`Armar mensaje de lista: no encontré el consultorio del resultado ${i}`);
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

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "mode": "runOnceForAllItems"
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Recupera el consultorio con itemMatching(i), arma la lista por proveedor y descarta resultados vacíos. Si no encuentra el consultorio, lanza un error en vez de asociarlo a otro ítem.
- **Salidas**: `{consultorio_id: number, texto: string}` por consultorio con resultado; sin resultado no emite ítem.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Generar lista de compras'` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Call 'Avisar a dentistas del consultorio'` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: itemMatching(i) sigue el enlace del ítem, no la posición de una lista paralela: evita cruzar mensajes entre consultorios (🟡 16). Sin resultado descarta el ítem; con resultado y listas vacías emite el mensaje de que no hace falta comprar, que también pasa por la confirmación de entrega.

## Historial de cambios

- 2026-10-28: `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md` (🟠 6 / 🟡 16 de la auditoría del 26/10): Usa itemMatching(i) para no mezclar consultorios y falla si falta el origen.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T22:10:59.865Z`.
- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
