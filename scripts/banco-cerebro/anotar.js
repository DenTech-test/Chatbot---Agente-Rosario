// Banco del Cerebro — nodo `Anotar resultado` (Run Once for Each Item).
const caso = $('Preparar entrada').item.json;
const pasos = ($json.intermediateSteps || []).map(s => {
  const args = { ...(s.action && s.action.toolInput || {}) };
  return { herramienta: String(s.action && s.action.tool || '').replace(/^Call_/, '').replace(/_$/, '').replace(/_/g, ' '), args };
});
return { json: {
  casoId: caso.casoId, grupo: caso.grupo, modelo: caso.modelo, corrida: caso.corrida,
  mensaje: caso.chatInput, respuesta: $json.output || null, error: $json.error ? String($json.error.message || $json.error) : null,
  llamadas: pasos, espera: caso.espera,
} };
