// Banco del Cerebro — nodo `Resultado` (Run Once for All Items).
// Chequea lo automático (herramientas y datos); el texto lo juzga Claude.
const norm = s => String(s).toLowerCase().replace(/[^a-záéíóúñ ]/g, '').trim();
// Una corrida del loop por caso: se juntan todas (all() solo trae la última).
const anotados = [];
for (let i = 0; ; i++) {
  let items = [];
  try { items = $('Anotar resultado').all(0, i); } catch (e) { break; }
  if (!items.length) break;
  anotados.push(...items);
}
const filas = anotados.map(({ json: r }) => {
  const e = r.espera || {}, nombres = r.llamadas.map(l => norm(l.herramienta));
  const fallas = [];
  let i = 0;
  for (const h of e.llama || []) { const j = nombres.indexOf(norm(h), i); if (j < 0) fallas.push(`no llamó a ${h}`); else i = j + 1; }
  for (const h of e.noLlama || []) if (nombres.includes(norm(h))) fallas.push(`llamó a ${h}`);
  for (const [h, args] of Object.entries(e.args || {})) {
    const llamadas = r.llamadas.filter(l => norm(l.herramienta) === norm(h));
    if (!llamadas.length) continue;
    if (!llamadas.some(l => Object.entries(args).every(([k, v]) => String(l.args[k] ?? '').replace(/:00$/, '') === String(v).replace(/:00$/, ''))))
      fallas.push(`${h} con datos distintos: ${JSON.stringify(llamadas.map(l => l.args))} (esperado ${JSON.stringify(args)})`);
  }
  if (r.error) fallas.push('error: ' + r.error);
  return { caso: r.casoId, auto: fallas.length ? '❌ ' + fallas.join('; ') : '✅', respuesta: r.respuesta,
    llamadas: r.llamadas.map(l => `${l.herramienta} ${JSON.stringify(l.args)}`), esperaTexto: e.texto };
});
return [{ json: { modelo: anotados[0].json.modelo, corrida: anotados[0].json.corrida,
  auto_ok: filas.filter(f => f.auto === '✅').length, total: filas.length, filas } }];
