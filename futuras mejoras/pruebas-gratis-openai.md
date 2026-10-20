> **Estado (19/10): en futuras mejoras (camino B).** La cuenta **es elegible**,
> pero el cupo gratis no cubre `gpt-5.6-terra`, que es el modelo de los
> agentes. Ver "Resultado del paso 0". No se prendió nada en Data Controls
> (sigue en "Disabled").

# Pruebas gratis con OpenAI (tokens diarios por compartir datos)

## Resultado del paso 0 (19/10)

Data Controls → Sharing muestra el aviso *"You're eligible for free daily
usage on traffic shared with OpenAI"*, pero solo para estos modelos:
- 250 mil tokens por día: gpt-5.4, 5.2, 5.1, 5, 4.1, 4o, o1 y o3;
- 2,5 millones por día: gpt-5.4-mini, 5.4-nano, 5-mini, 5-nano, 4.1-mini,
  4.1-nano, 4o-mini, o3-mini y o4-mini.

**Terra (familia 5.6) no está en la lista**: lo que diga el foro de julio no
se ve en esta cuenta. Lo que no está en la lista se cobra a precio normal.
Usar estos tokens obligaría a probar con otro modelo, y eso va contra la
decisión 1. Además, 250 mil por día no alcanzan ni para media ronda de 25
casos (gasta ~700-900 mil).

Sobre volver atrás: el ajuste se puede apagar cuando quieras ("You can change
your settings at any time"). Desde ahí deja de compartirse, pero lo que ya se
mandó queda compartido. Por eso se usaría solo "Enabled for selected
projects", con un proyecto aparte.

**Se reabre si** `gpt-5.6-terra` (o el modelo que usen los agentes en ese
momento) aparece en esa tarjeta de Data Controls. Mirarlo de vez en cuando,
por ejemplo al revisar el gasto de OpenAI. Si aparece, se sigue por el camino A
de abajo.

## Contexto
El 18/10 la bandeja del plan de horarios se frenó porque OpenAI se quedó sin
crédito. Dueño propuso probar con un modelo gratis (Qwen, Kimi, DeepSeek, por
Free LLM API, OpenCode, etc.) y dejar Terra solo para producción.

**Por qué se descartó un modelo gratis para probar:**
- La prueba mide el prompt **junto con** el modelo. Los bugs más caros
  (grounding, fechas) eran propios del modelo: otro puede fallar donde Terra no,
  o al revés. Cada cambio se terminaría probando dos veces.
- Los planes gratis no aguantan ~9 mil tokens por vuelta del Cerebro. Groq: 8K
  tokens por minuto y 200K por día (≈20 vueltas). OpenRouter `:free`: 50 pedidos
  por día. NVIDIA NIM: 40 por minuto, pero no publica qué modelos son gratis y
  los cambia. OpenCode Zen: los modelos gratis rotan y algunos entrenan con lo
  que les mandás.
- Se pierden `reasoningEffort` y `promptCacheKey`, que son propios de OpenAI. Ya
  lo habíamos visto el 07/09 con OpenRouter.
- Hay que cambiar el modelo en 3 agentes y acordarse de volverlo a Terra.
- Los proveedores gratis registran o entrenan con lo que les mandás.

**La alternativa:** OpenAI regala tokens diarios a las cuentas que comparten su
tráfico ("complimentary daily tokens"). Según el foro de OpenAI (julio 2026):
- gpt-5.6-terra y luna: 2,5M por día en los tiers 1-2, 10M en los tiers 3-5.
- gpt-5.6-sol: 250K en los tiers 1-2, 1M en los tiers 3-5.

Una ronda de 25 casos gasta ~700-900 mil tokens, así que entra en el cupo, con
el **mismo modelo y las mismas perillas** que producción.

**Letra chica:**
- No todas las cuentas califican: lo dice la página Data Controls.
- Hace falta saldo positivo, aunque no se use.
- El cupo se reinicia a las 00:00 UTC (21:00 en Argentina).
- Lo que se pasa del cupo se cobra a precio normal.
- En el foro hay quejas de cobros a pesar del cupo: el primer día hay que mirar
  Usage.
- Se prende por proyecto: el tráfico de un proyecto que comparte se usa para
  entrenar. **Nunca con pacientes reales.**

Fuentes:
- [Foro OpenAI: GPT-5.6 en los tokens gratis](https://community.openai.com/t/are-gpt-5-6-sol-terra-and-luna-enrolled-for-complimentary-daily-tokens/1386167)
- [Ayuda de OpenAI: compartir datos](https://help.openai.com/en/articles/10306912-sharing-feedback-evaluation-and-fine-tuning-data-and-api-inputs-and-outputs-with-openai)
- [Foro: cobros a pesar del cupo](https://community.openai.com/t/im-being-charged-for-free-tokens/1367889)
- [Planes gratis, octubre 2026](https://dev.to/tariqnasser/free-llm-api-tiers-in-october-2026-whats-left-and-how-i-chain-them-227l)
- [OpenRouter: APIs gratis comparadas](https://openrouter.ai/blog/tutorials/free-llm-apis-compared/)

## Decisiones (con el porqué)

### 1. Probar siempre con el mismo modelo que producción
Las pruebas de conversación van con Terra (o con el modelo que use cada agente
en producción). Las de plomería, que son sub-workflows sin IA, se corren directo
con `ZZ Probar sub-workflow` y no gastan tokens.

**Por qué**: una prueba con otro modelo no dice nada de lo que va a pasar con
los pacientes.

### 2. Los tokens gratis solo en un proyecto de pruebas
Las pruebas usan la key de un proyecto de OpenAI que comparte datos. Producción
usa la key de un proyecto que no comparte.

**Por qué**: el ahorro es solo para datos inventados. Los datos de pacientes no
pueden ir a entrenamiento de OpenAI.

## Próximos pasos

0. **Dueño:** entrar a platform.openai.com → Settings → Data Controls → Sharing
   y fijarse:
   a. si dice que la cuenta es elegible para tokens diarios gratis;
   b. en qué tier está la cuenta (Settings → Limits);
   c. aparte: si la base que prestaron los dentistas tiene pacientes reales
      (nombres o teléfonos de gente de verdad, aunque sean viejos). Si los
      tiene, compartirla con OpenAI no da igual: decidir si se anonimiza
      antes o si se acepta.

**Camino A, es elegible:**
1. Dueño crea el proyecto "pruebas" en OpenAI, prende la opción de compartir en
   ese proyecto, saca una key nueva y deja ≥US$5 de saldo.
2. Claude lista qué workflows usan la credencial de OpenAI actual. Con el OK de
   Dueño, crea o cambia la credencial en n8n por `n8n-nativo` (o lo hace Dueño
   en la UI si la key no se puede pasar por el MCP).
3. Retomar la bandeja del plan de horarios (`Archivo/Consultar disponibilidad/planes/2026-10-20.md`, cerrado 20/10).
4. Al otro día, mirar en Usage que el proyecto "pruebas" dio US$0, o que el
   campo payer de las respuestas dice OPENAI.
5. Sumar a `today's plan/pase-a-produccion.md` el paso de cambiar a una key de
   un proyecto que no comparte antes del primer paciente real. Con DEV/PROD:
   DEV usa la que comparte, PROD la que no.
6. Cerrar: archivar el plan y actualizar la memoria.

**Camino B, no es elegible (o no cubre el modelo) — ✅ tomado el 19/10:**
1. ✅ Plan movido a `futuras mejoras/pruebas-gratis-openai.md`, con la condición
   para reabrirlo (arriba, "Resultado del paso 0").
2. Mientras tanto, seguir con Terra pagando. Dueño cargó crédito el 19/10.
   Falta la recarga automática y el tope con margen (escalón 0 de
   `reduccion-tokens-openai.md`).
3. ✅ Renglón sacado del handoff.

## Verificación
- Camino A: una ronda corta por la bandeja contesta igual que antes, y en Usage
  el costo del proyecto "pruebas" queda en US$0 después del reinicio de las
  00:00 UTC.
- Camino B: el plan está en `futuras mejoras/` y el handoff ya no lo nombra.
