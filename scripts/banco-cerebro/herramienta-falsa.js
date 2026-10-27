// Banco del Cerebro — nodo `Devolver respuesta preparada` de `ZZ Banco Cerebro — herramienta falsa`.
// Devuelve la respuesta que el caso trae para esta herramienta (ver casos.js). No toca la base.
const p = $input.first().json;
const herramienta = p.banco_herramienta;
let todas = {};
try { todas = JSON.parse(p.banco_respuestas || '{}'); } catch (e) {}
let r = todas[herramienta];
if (r && r.variantes) {
  const otros = !!String(p.otros_dentistas_ids || '').trim();
  const v = r.variantes.find(x => Object.entries(x.cuando).every(([k, val]) =>
    k === '_otros' ? otros === val : String(p[k]) === String(val)));
  r = v ? v.respuesta : r.defecto;
}
if (r === undefined) r = { error: `banco: sin respuesta preparada para ${herramienta}` };
return (Array.isArray(r) ? r : [r]).map(json => ({ json }));
