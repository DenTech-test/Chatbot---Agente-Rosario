# Bajar el consumo de tokens de OpenAI: evaluación de la idea del enrutador

> Evaluación del 2026-09-24, aprobada por Dueño. **Nada aplicado.** Se retoma
> por "Próximos pasos": primero Dueño pasa los números de OpenAI Usage.
> Cuando se arme la palanca 1, crear el hermano `reduccion-tokens-openai-proceso.md`.

## Relación con el plan anterior de tokens (2026-09-07)

`optimizacion-tokens-palanca-4.md` (y su plan padre, huérfano en
`.claude/plans/ya-est-puesto-el-shiny-candy.md`) ya había decidido:
`reasoningEffort: low` en Cerebro y Asesor, variables al final del prompt
(para el caching: US$0,20/M la parte repetida contra US$2/M la nueva), memoria
de 25 a 15 mensajes, y un recorte de prompts que rindió solo **2-6 %**.
Hoy en n8n: Asesor y Stock con `low` y memoria en 15 ✅. **El Cerebro sigue sin
`low`**: esa parte del plan anterior no llegó a n8n. Este plan no la repite,
la retoma (palanca 2).

## Contexto

Dueño vio **~US$2 en 2 días de pruebas** y teme que con una clínica real el
costo mensual de OpenAI se dispare. Su hipótesis: todo mensaje pasa por el
Cerebro (Terra + prompt enorme), incluso un "sí" o un "gracias", y un
enrutador barato adelante ahorraría mucho.

## Lo que muestra el sistema real (revisado hoy en n8n)

1. **El enrutador ya existe, y no gasta tokens.** El workflow "Cerebro del
   agente" es la puerta de entrada, pero antes de llamar a la IA hace 3
   chequeos por código: busca al cliente por teléfono → `If: ¿es dentista?` →
   `Buscar renegociación activa`. Un dentista **nunca** hace hablar a la IA
   del Cerebro: va directo al Asesor. La separación paciente/dentista que
   imaginaste está hecha y es gratis.
2. **El derroche real está del lado dentista → Stock.** Para llegar a Stock,
   el mensaje pasa primero por el Asesor (Terra, prompt de ~30 mil caracteres,
   ~8 mil tokens) **solo para que conteste la palabra `DERIVAR_STOCK`**, y
   después Stock (Terra, otro prompt grande) hace el trabajo de verdad. O sea:
   cada mensaje de stock paga **dos** agentes caros, y uno de los dos solo
   hace de cartero. Pasa en cada mensaje de la charla de stock, no solo en el
   primero.
3. **Tus $2 fueron casi todos eso.** El 22 y 23/09 hubo ~53 ejecuciones del
   Asesor y ~51 de Stock (prácticamente todas tus pruebas fueron de stock).
   Da ≈ **4 centavos de dólar por mensaje de dentista**, y cerca de la mitad
   es la llamada al Asesor que solo dice "DERIVAR_STOCK".
4. **El Cerebro tiene el razonamiento sin configurar.** Asesor y Stock tienen
   `reasoningEffort: low`; el `OpenAI Chat Model` del Cerebro tiene las
   opciones vacías (queda en el valor por defecto del modelo, que no es
   necesariamente "low"). El cambio v27 decía bajarlo a low: parece que no
   llegó a n8n. Importa porque el razonamiento se cobra como texto de salida
   (US$12 por millón, 6 veces más caro que la entrada).
5. **Los prompts ya están bien ordenados para el "descuento por repetición".**
   OpenAI cobra mucho menos la parte del prompt que se repite idéntica al
   principio (se llama *prompt caching*, lo aplica solo). En los 3 prompts las
   variables (nombre, fecha, mensaje) están al final, que es lo correcto.
   Falta **confirmar que el descuento se esté aplicando** (se ve en el panel
   de Usage de OpenAI como "cached input").

## Veredicto sobre el enrutador que propusiste

**Un enrutador con IA delante de todo: no conviene.** Motivos:

- La separación por *quién escribe* ya se hace gratis por código. Un
  clasificador con IA sumaría una llamada extra a **todos** los mensajes para
  decidir algo que hoy cuesta cero.
- Para pacientes, el ahorro sería filtrar los mensajes "de relleno". Pero un
  "sí" o un "dale" casi nunca es relleno: suele ser la confirmación de un
  turno. Ejemplo: el bot dice "¿Te agendo el jueves 26 a las 18?" y el
  paciente dice "sí". Si el clasificador lo toma como charla y no lo manda
  al Cerebro, **el turno no se agenda**. Para distinguirlo, el clasificador
  necesita leer la conversación… y ahí empieza a costar parecido a lo que
  querías ahorrar. El riesgo (turnos perdidos) es peor que el ahorro.
- Los mensajes que sí son relleno puro ("gracias", "👍", "chau") son pocos y
  se pueden atajar **sin IA** (ver palanca 5).

**Donde tu idea sí tiene razón: dentro del lado dentista.** Ahí el Asesor
está haciendo de enrutador con el modelo más caro. Reemplazar ese paso es la
palanca con mejor relación ahorro/riesgo (palanca 1).

## Palancas recomendadas, en orden

| # | Qué | Ahorro estimado | Riesgo |
|---|---|---|---|
| 0 | **Medir primero**: en OpenAI → Usage, ver tokens por modelo, cuánto es "cached input" y cuánto es salida/razonamiento | — (define todo lo demás) | Nulo |
| 1 | **Enrutador de stock sin el Asesor**: si el dentista está en medio de una charla de stock, ir directo a Stock (marca en la DB/Redis de "agente activo = stock" con vencimiento, ej. 30 min); si es tema nuevo, decidir con un clasificador chico (`gpt-5.6-luna`, prompt de ~20 líneas, solo contesta "stock" o "agenda") | ~40-50% de cada mensaje de stock | Medio: hay que cuidar el cambio de tema ("listo lo de guantes, ¿qué tengo mañana?") |
| 2 | **Poner `reasoningEffort: low` en el Cerebro** (lo que ya decía v27) | Grande si hoy está en medium; se ve en la palanca 0 | Bajo, pero re-probar fechas/grounding |
| 3 | **Stock con `gpt-5.6-luna`**: Stock es estructurado (las tools hacen el trabajo) y Renegociación ya usa luna | Fuerte en stock (luna es bastante más barato) | Medio: correr la batería de pruebas de stock |
| 4 | **Dieta de prompts**: cada vez que el agente usa una herramienta, se le reenvía el prompt entero (agendar un turno = 3-4 vueltas). El recorte "moderado" **ya se hizo el 07/09 y dio 2-6 %**; lo único que queda es el recorte "agresivo" (ver `optimizacion-tokens-palanca-4.md`) | 12-18 % como techo | Medio-alto: cada recorte puede reabrir un bug viejo |
| 5 | **Atajo sin IA para cierres puros**: si el mensaje es solo "gracias"/"chau"/emoji **y** el último mensaje del bot no terminó en pregunta, no llamar al Cerebro (no contestar o contestar fijo) | Chico | Bajo con esa doble condición |
| 6 | Bajar la memoria de 15 a ~10 mensajes (Cerebro/Asesor/Stock comparten la misma charla, y las listas largas de stock engordan la del Asesor) | Chico | Bajo-medio |
| 7 | **TOON en vez de JSON** (candidata del 2026-09-28, `toon-format/toon`, MIT): cuando una tool le devuelve al agente una lista de filas iguales (turnos, insumos, huecos libres), mandarla como tabla compacta (encabezado una vez + una fila por dato) en vez de JSON repetido. Se haría en el Code node que arma la respuesta de la tool | 30-60 % **de esa respuesta** según su benchmark; en el total, depende de cuánto pesan las listas (se ve en la palanca 0) | Medio: el modelo tiene que leer bien el formato nuevo; probar con la batería de stock antes de extenderlo |

A más largo plazo, el link de autogestión para elegir horario
(`evaluacion-arquitectura-2026-09-06.md`, capa 1) también ahorra: saca las
vueltas de "consultar disponibilidad" del agente.

## Puntos débiles a tener en cuenta

- **El descuento por repetición dura pocos minutos.** En una clínica con poco
  tráfico, un mensaje aislado a las 15:40 no lo aprovecha. Por eso la palanca
  0 es primero: si el "cached" es bajo, recortar prompts (4) vale más.
- **Cada agente nuevo es una pieza más para mantener** (otro prompt, otra
  memoria, otra forma de romperse). La palanca 1 es chica a propósito.
- **Cambiar de modelo obliga a re-probar todo** lo que ese agente hace; no se
  cambia sin la batería de pruebas.
- **Proyección gruesa para una clínica** (a confirmar con la palanca 0):
  30 charlas de pacientes por día × 6 mensajes × 30 días ≈ 5.400 mensajes;
  a 2-3 centavos cada uno ≈ **US$110-160/mes** hoy. Con las palancas 1-3
  debería bajar a algo del orden de la mitad.

## Próximos pasos (si Dueño aprueba)

Orden de Dueño para los días que vienen (24/09): documentación, zona
horaria, paso 47 de stock y **recién después este plan**.

1. Dueño mira el panel de Usage de OpenAI (palanca 0) y pasa los números de
   los últimos 2 días: gasto por modelo, input con descuento ("cached") y sin
   descuento, y output o razonamiento.
2. Palanca 2 (un dropdown) + retest corto del Cerebro.
3. Escribir el plan formal de la palanca 1 en `today's plan/` y armarlo en
   modo profesor.
4. Palanca 3 como experimento con la batería de pruebas de stock.

## Verificación

- Antes/después de cada palanca: costo por mensaje en OpenAI Usage (mismo
  guion de prueba, ej. 10 mensajes de stock y 10 de paciente).
- Que no se rompa nada de `resultados esperados/Comportamiento esperado del
  bot.md` (sobre todo confirmaciones "sí" de pacientes y cambio de tema del
  dentista entre stock y agenda).
