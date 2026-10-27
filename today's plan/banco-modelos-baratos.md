> **Tamaño:** M (workflow de banco aparte, no toca producción; cambiar el modelo de un agente después es otro cambio S por agente) · **Construye:** Codex · **Etapa actual:** 1. Planificar (registrado 2026-10-27, sin OK de Dueño)
> - [ ] 1 Planificar · [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender

# Banco de modelos baratos (Cerebro primero)

## Contexto

Terra (`gpt-5.6-terra`) gasta mucho: la proyección de
`reduccion-tokens-openai.md` da ~US$136 por mes por clínica. Dueño vio un
reel de alguien que dice que con US$5 de crédito "sobra", y se acordó de que
con `gpt-4.1-mini` pasaba eso. Preguntó (27/10) si se puede volver a 4.1 mini
con reglas más estrictas, o usar otro modelo barato (DeepSeek, Kimi, Qwen,
Gemini, OpenCode).

Lo que ya se sabe:
- **Los US$5 no alcanzan para una clínica real.** Con ~5.400 mensajes por mes,
  hasta el más barato de los razonables cuesta unos dólares por mes, y 4.1 mini
  ~US$30. Los US$5 sirven para una demo o muy poco uso. Lo que vació el
  crédito el 21/10 fueron ~150 pruebas seguidas por la bandeja.
- **El gasto es leer, no escribir.** La salida es el 0,7 % de los tokens. Lo
  que pesa es el prompt entero, que se reenvía en cada vuelta de herramienta
  (agendar un turno = 3-4 vueltas). El caché acierta 41 %.
- **4.1 mini se dejó por motivos concretos** (`modelo-por-agente.md`): corría
  las fechas un día, no notaba "martes 31" cuando era miércoles, usaba mal
  las herramientas, inventaba datos y entendía mal el "sí". Más reglas no lo
  arreglaron.

Este plan arma un **banco de prueba** que mide, con los casos difíciles del
Cerebro, qué modelo barato acierta igual que Terra. Es la versión concreta del
escalón 6 de `reduccion-tokens-openai.md`. Si ninguno pasa, el Cerebro sigue
en Terra y la decisión queda respaldada por la prueba.

## Alcance

**Incluido:**
- Banco del Cerebro del agente, con Terra como techo y los candidatos de la
  decisión 1.
- Después, el mismo banco para el Asesor del dentista (mismas piezas, sus
  casos).

**Explícitamente fuera:**
- Cambiar el modelo de un agente en producción. Si un candidato gana, es otro
  cambio (S por agente), con su prueba.
- El arreglo de fechas por código (`fix-fechas-dia-semana.md`). Ayuda a que
  gane un modelo barato, pero es otro plan.
- OpenCode como forma de conectar el bot (decisión 1).

## Decisiones (con el porqué)

### 1. Candidatos

Precios en US$ por millón de tokens, de comparadores de octubre 2026 (salvo
los de Anthropic, que salen de su lista oficial). **Se verifican en la página
oficial el día de la corrida.** Costo por mes: cuenta gruesa con ~108 M de
tokens de entrada por mes por clínica y 41 % de caché, sin la salida.

| Modelo | Entrada / caché / salida | Costo/mes aprox. | Veredicto |
|---|---|---|---|
| `gpt-5.6-terra` (hoy) | 2 / 0,20 / 12 | ~US$136 | Techo del banco |
| `gpt-6-luna` | 0,10 / 0,01 / 0,50 | ~US$7 | ✅ Primer candidato: mismo nodo de OpenAI, mantiene caché y razonamiento |
| `claude-haiku-5-5` | 0,10 / a confirmar / 0,50 (hasta 100K de prompt) | ~US$7-11 | ✅ Candidato: Anthropic no entrena con su API. Otro nodo; ver si deja marcar caché |
| `gpt-5.6-luna` | 0,20 / 0,02 / 1,20 | ~US$14 | 🟡 Control: como Cerebro anduvo peor que 4.1 mini (decisión 5 de `modelo-por-agente.md`) |
| `gpt-4.1-mini` | 0,40 / 0,10 / 1,60 | ~US$30 | 🟡 Plan B: el doble que 5.6 Luna y fallas de fechas conocidas |
| Qwen3.8 Flash | ~0,15 / — / ~0,47 | ~US$16 sin caché | 🟡 Solo por un proveedor sin retención (OpenRouter) |
| DeepSeek V4.1 Flash | ~0,10-0,30 según proveedor | ~US$11-32 | 🟡 Igual que Qwen. La API directa procesa en China: afuera |
| Gemini 3.8 Flash | 0,75, sube a 1,50 el 1/1/2027 | ~US$80, después ~US$160 | ❌ Con la suba queda como Terra o peor |
| Kimi K2.6 / K3 | 0,95 / 3 | ~US$100 o más | ❌ Casi no ahorra o sale más caro |
| GPT-6 Sol | 2 / — / 10 | ~igual que Terra | ❌ No baja la entrada |
| `claude-sonnet-5-5` | 2 / 0,20 / 10 | ~igual que Terra | ❌ Mismo precio de entrada. Sigue como reserva del Cerebro |
| Jev (OpenRouter) | — | — | ❌ 76/86 como clasificador; no puede hacer de Cerebro |
| OpenCode (Zen / Go) | precio del modelo + comisión | — | ❌ Como vía: comisión de tarjeta, modelos gratis que rotan y algunos entrenan con lo recibido, Go es para programar |

**Por qué**: lo que mueve el gasto es el precio de leer, sobre todo lo que
vuelve del caché. Un modelo que no baja la entrada no ahorra aunque escriba
más barato. Los modelos de OpenAI van primero porque el cambio es elegir otro
modelo en el mismo nodo, sin perder caché ni razonamiento.

### 2. Privacidad antes que precio
Queda afuera cualquier proveedor que guarde o entrene con lo que recibe. Los
modelos chinos (DeepSeek, Qwen) se prueban solo por un endpoint sin retención
de OpenRouter, nunca por su API directa.

**Por qué**: son datos de salud (Ley 25.326, datos sensibles). Un modelo
barato que no lo garantiza no sirve para producción, aunque gane la prueba.

### 3. Criterio para elegir
Un candidato pasa solo si **no falla ningún caso que Terra acierta** en fechas
o confirmaciones. Entre los que pasan, gana el más barato. Los casos donde un
candidato difiere de Terra se corren 3 veces; si falla 1 de 3, cuenta como
falla.

**Por qué**: es la regla de Dueño del 29/09 (primero el resultado, después el
costo). El bot no responde siempre igual, así que una sola corrida puede
engañar.

### 4. Cómo se arma el banco
Se reusa el diseño de `modelo-por-agente.md`,
`## Banco del Asesor: low contra high`, adaptado al Cerebro:
- herramientas **falsas** con el mismo nombre, descripción y `$fromAI` que las
  reales, que devuelven la respuesta preparada en cada caso (no tocan la
  base ni mandan mensajes);
- cada caso fija su fecha de "hoy" y siembra su historial; al final se borra;
- `AI Agent` con Return Intermediate Steps, para comparar qué herramientas
  llamó y con qué datos;
- `Casos` y `Resultado` en Code, como `scripts/banco-clasificador/casos.js` y
  `resultado.js` (carpeta nueva `scripts/banco-cerebro/`);
- el prompt real del Cerebro, armado con `scripts/armar-prompt.py`.

**Por qué**: el banco tiene que ver exactamente lo mismo que producción, ser
repetible y no tener efectos. El diseño del Asesor ya resolvió esas tres cosas.

### 5. Orden de prueba
1. OpenAI: Terra, GPT-6 Luna, 5.6 Luna, 4.1 mini (mismo nodo, cambia el
   modelo).
2. Claude Haiku 5.5 (nodo de Anthropic).
3. Qwen o DeepSeek por OpenRouter, solo si ninguno de los anteriores pasa (el
   nodo de OpenRouter pierde caché y nivel de razonamiento).

**Por qué**: de menor a mayor cambio en n8n. Si gana uno de OpenAI, no hace
falta tocar credenciales ni nodos.

### 6. Costo del banco
Antes de correr se estima (casos × candidatos × tokens por caso) y se anota.
Después se anota lo gastado. La mayor parte la pone Terra; los baratos cuestan
centavos.

**Por qué**: el crédito de OpenAI ya se agotó una vez con pruebas (21/10).

## Próximos pasos

1. **Dueño:** OK al plan y a la lista de candidatos.
2. **Claude:** verificar los precios en las páginas oficiales; que
   `gpt-6-luna` aparezca para la cuenta de OpenAI; qué permite el nodo de
   Anthropic de n8n (caché, nivel de razonamiento).
3. **Dueño:** si Haiku 5.5 sigue en carrera, crear una key de Anthropic con
   tope de gasto y la credencial en n8n.
4. **Claude:** escribir `today's plan/banco-cerebro-casos.md` (~36 casos):
   fechas relativas y contradicciones día/número ("el martes 31" cuando es
   miércoles), el "sí" a "¿te agendo…?", reagendar, cancelar un turno que no
   existe, tratamientos con dentistas restringidos, no inventar horarios ni
   datos. Salen de `pruebas/casos.md` y de errores reales ya documentados,
   con nombres genéricos. Dueño revisa los marcados ⚠️.
5. **Codex:** revisión del plan (solo lectura, tamaño M) → OK de Dueño.
6. **Codex:** arma el workflow `ZZ Banco Cerebro` en borrador; validar
   (etapa 3), correr (etapa 4) y anotar los resultados acá.
7. Con el ganador, un plan S por agente para cambiarle el modelo. Después,
   el mismo banco para el Asesor.

## Verificación

- El banco corre sin efectos: 0 filas nuevas en `turnos` y
  `mensajes_historial`, 0 mensajes enviados, historial sembrado borrado al
  final.
- Terra acierta todos los casos. Si falla uno, el caso está mal escrito y se
  corrige antes de comparar.
- Tabla de resultados en este plan: aciertos, errores graves (fecha, hora o
  paciente equivocado; escribir sin confirmación; dato inventado), latencia y
  costo por candidato.
