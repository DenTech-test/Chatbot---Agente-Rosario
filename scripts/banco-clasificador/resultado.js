// Banco del clasificador stock/agenda — nodo final "Resultado".
// Junta lo que contestó cada candidato caso por caso (mismo orden que "Casos")
// y aplica el criterio del plan: cero agenda→stock, al menos 95 % de aciertos,
// y entre los que pasan, el más barato. Los candidatos van ordenados por precio
// de entrada (más barato primero), así el primero que pasa es el elegido.
const casos = $('Casos').all().map(i => i.json);

const candidatos = [
  // Jev devuelve la respuesta dentro de "answers" (la guía de OpenRouter no lo muestra).
  { nombre: 'Jev', precio: 'US$0,042/M', leer: i => i.json.answers?.destino?.choice },
  { nombre: 'Luna', precio: 'US$0,20/M', leer: i => i.json.text },
  { nombre: 'Mini', precio: 'US$0,75/M', leer: i => i.json.text },
  { nombre: 'Terra', precio: 'US$2/M', leer: i => i.json.text },
];

// Los modelos de OpenAI contestan texto libre: se normaliza a stock/agenda.
// Cualquier otra cosa cuenta como "invalido" (es un error).
function normalizar(v) {
  const s = String(v ?? '').toLowerCase().replace(/[^a-z]/g, '');
  if (s === 'stock' || s === 'agenda') return s;
  return 'invalido';
}

const resumen = candidatos.map(c => {
  const salidas = $(c.nombre).all();
  let aciertos = 0, agendaAStock = 0, stockAAgenda = 0, invalidos = 0;
  const fallos = [];
  casos.forEach((caso, i) => {
    const pred = normalizar(c.leer(salidas[i]));
    if (pred === caso.esperado) { aciertos++; return; }
    if (pred === 'invalido') invalidos++;
    else if (caso.esperado === 'agenda') agendaAStock++;
    else stockAAgenda++;
    fallos.push(`#${caso.n} esperaba ${caso.esperado}, dio ${pred}: "${caso.msg}"`);
  });
  const pct = Math.round((aciertos / casos.length) * 1000) / 10;
  return {
    candidato: c.nombre,
    precio_entrada: c.precio,
    aciertos: `${aciertos}/${casos.length} (${pct} %)`,
    agenda_a_stock: agendaAStock,
    stock_a_agenda: stockAAgenda,
    invalidos,
    pasa: agendaAStock === 0 && invalidos === 0 && pct >= 95,
    fallos,
  };
});

// Costo real de Jev (lo devuelve OpenRouter en cada respuesta).
const costoJev = $('Jev').all().reduce((t, i) => t + (i.json.usage?.cost ?? 0), 0);

const elegido = resumen.find(r => r.pasa);
return [{
  json: {
    elegido: elegido ? elegido.candidato : 'ninguno pasa el criterio',
    costo_jev_del_banco_usd: costoJev,
    resumen,
  },
}];
