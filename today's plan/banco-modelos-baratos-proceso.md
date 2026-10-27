# Banco de modelos baratos — proceso

Bitácora de cómo se llegó a cada decisión de `banco-modelos-baratos.md`. No se
lee por defecto.

### 1. Candidatos
- Charla con Dueño del 27/10. Pidió buscar un modelo barato, no gratis ("lo
  gratis puede ser malo"), que compita con Terra, y descartar uno por uno.
- Precios de Terra y 5.6 Luna: baja de precio del 30/07
  ([foro de OpenAI](https://community.openai.com/t/announcing-a-major-price-drop-for-5-6-terra-and-luna-and-fast-mode-for-5-6-sol/1388484)).
- GPT-6 Luna y GPT-6 Sol: [eesel](https://www.eesel.ai/blog/gpt-6-luna-pricing),
  [ComputingForGeeks](https://computingforgeeks.com/gpt-6-sol-luna-released-features-benchmarks/).
  El caché de 0,01 sale de una sola fuente.
- DeepSeek, Qwen, Kimi, Gemini: [morphllm](https://www.morphllm.com/llm-api-pricing),
  [OpenRouter](https://openrouter.ai/deepseek/deepseek-v4.1-flash),
  [Requesty (endpoints sin retención)](https://www.requesty.ai/model/deepseek/deepseek-v4.1-flash-1017).
  Las fuentes no coinciden en el precio de DeepSeek: por eso el rango.
- Claude Sonnet 5.5 y Haiku 5.5: lista oficial de Anthropic (cargada el 06/10).
  Dueño preguntó por Sonnet 5.5 porque "decían que era más barato": es más
  barato que Sonnet 4.6, pero igual que Sonnet 5 y que Terra en la entrada.
- OpenCode: [usagebox](https://usagebox.com/articles/opencode-zen-go-pricing-2026),
  [qcode](https://qcode.cc/en/opencode-zen-vs-go). Ya se había descartado
  como vía para pruebas (`futuras mejoras/pruebas-gratis-openai.md`).
- Antecedentes: 5.6 Luna como Cerebro anduvo peor que 4.1 mini
  (`modelo-por-agente.md`, decisión 5); Jev sacó 76/86 en el banco del
  clasificador (`banco-clasificador-casos.md`).

### 2. Privacidad antes que precio
- Mismo filtro que ya pedía el escalón 6 de `reduccion-tokens-openai.md`.

### 3. Criterio para elegir
- Regla de Dueño del 29/09 y "casos inestables" del 18/10
  (`auditoria-nocturna.md`, `## Que lo nuevo no rompa lo viejo`, punto 2).

### 4. Cómo se arma el banco
- Diseño del banco del Asesor (`modelo-por-agente.md`), nunca armado, y banco
  del clasificador (`scripts/banco-clasificador/`), corrido el 29/09.

### 5. Orden de prueba
- Límites del nodo `OpenRouter Chat Model`: `reduccion-tokens-openai.md`,
  `### Junto con OpenRouter`.

### 6. Costo del banco
- Pruebas del 21/10 que agotaron el crédito: `costo-por-clinica.md`.
