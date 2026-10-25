> **Tamaño:** L (el escalón 5 toca la base y varios workflows) · **Construye:** — (escalones 1-4 son mediciones y cuentas; el 5 se asigna al diseñarlo) · **Etapa actual:** 1. Planificar (registrado 2026-10-21, sin OK de Dueño)
> - [ ] 1 Planificar · [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender

# Costo de OpenAI por clínica

## Contexto

Las pruebas del 21/10 por la bandeja (~150 mensajes entre 15:11 y 17:17 UTC,
temas 50 y 54) agotaron el crédito de OpenAI. Dueño quiere aprovecharlas para
algo más que la regresión:

- **Estimar cuánto gasta por mes cada clínica**, para fijar el abono y el tope
  de gasto de OpenAI.
- **Medir el gasto real de cada clínica** en producción, aunque todas usen la
  misma credencial de OpenAI.

Hoy la única estimación es ~US$135 por mes por clínica, en
`today's plan/reduccion-tokens-openai.md`. El mismo plan dice que sale de
números sin medir: ~20 mil tokens por mensaje de paciente y ~5.400 mensajes
por mes. Ese plan trata de **bajar** tokens; este trata de **medir y
repartir** el gasto por clínica. Allá queda solo un puntero a este.

La cuenta es:

```
gasto por mes = Σ (mensajes de cada tipo por mes × costo de un mensaje de ese tipo)
```

Ejemplo con números inventados: 300 turnos por mes × 8 mensajes por turno =
2.400 mensajes de paciente a 2,5 centavos (US$60), más 4 dentistas × 5
mensajes por día × 22 días = 440 mensajes de dentista a 4 centavos (US$17,60).
Total ≈ **US$78 por mes**.

## Alcance

Entra:
- La estimación por clínica (escalones 1-4).
- La medición real por clínica en producción (escalón 5, se diseña más
  adelante).

Queda afuera:
- Bajar el gasto: `today's plan/reduccion-tokens-openai.md`.
- El costo del integrador de WhatsApp: `today's plan/integrador-whatsapp.md`.

## Decisiones (con el porqué)

### 1. El costo de cada tipo de mensaje se mide, no se supone

Sale de las ejecuciones reales de n8n del 21/10, que guardan los tokens de
cada llamada a OpenAI. **Por qué:** el ~US$135 actual se basa en un número
supuesto, y el gasto cambia mucho según el tipo de mensaje: uno de stock pasa
por dos agentes (~34 mil tokens), una consulta simple usa mucho menos.

### 2. Cinco tipos de mensaje

Paciente con consulta simple; paciente sacando, reagendando o cancelando;
paciente que deriva; dentista con agenda; dentista con stock. **Por qué:** son
los caminos con distinta cantidad de agentes y de vueltas de herramienta, que
es lo que mueve el gasto.

### 3. Dos precios por tipo: con caché y sin caché

**Por qué:** el caché de OpenAI dura 30 minutos. En las pruebas los mensajes
van seguidos y el caché rinde al máximo. Una clínica chica, con mensajes
espaciados, aprovecha menos el caché y paga más por mensaje. La estimación es
un rango entre los dos precios.

### 4. Se valida contra lo que cobró OpenAI el 21/10

Si la suma por ejecución se parece al gasto del día en el panel de OpenAI, la
tabla es confiable. El hit rate del caché de ese día dice cuánto pesa cada
precio.

### 5. El volumen sale de la clínica, no de las pruebas

Datos: turnos por mes, cantidad de dentistas y, a ojo, cuánto le escribe cada
dentista al bot. Entran como preguntas en `today's plan/cuestionario-clinica.md`.
**Por qué:** las pruebas miden cuánto cuesta un mensaje, no cuántos mensajes
hay.

### 6. Medición por clínica con la misma credencial: los tokens quedan en la base de cada clínica

Cada respuesta del bot deja sus tokens en una tabla de la base de esa clínica.
Cada clínica ya tiene su propio Supabase (decisión 1 de
`today's plan/pase-a-produccion.md`), así que una consulta por mes da su gasto.
**Por qué no las otras vías:** el panel de OpenAI no separa por clínica si
comparten la key, y las ejecuciones de n8n se borran por retención. Queda por
confirmar en el diseño si el nodo `OpenAI Chat Model` devuelve también los
tokens leídos del caché; si no, se reparte con el hit rate del mes.

## Resultado del escalón 1 (21/10, sin gastar crédito)

**Cómo se midió.** Un script de solo lectura (GET a la API de n8n, con la
misma llave que `scripts/n8n_foto.py`) bajó las 994 ejecuciones del 21/10
entre 15:00 y 17:20 UTC. 176 tienen llamadas al modelo. Cada llamada se sumó
al mensaje de WhatsApp que la originó, subiendo por la ejecución padre hasta
`Recepción anterior`, y cada mensaje se clasificó por los workflows que
corrieron. Quedaron 147 mensajes. El script y los datos crudos (tienen texto
de las conversaciones) quedaron fuera del repo, en el scratchpad de la sesión.

**Hallazgo: n8n no guarda lo que cobra OpenAI.** En cada llamada guarda
`tokenUsageEstimate`, una cuenta propia, y no el `usage` real. Eso trae tres
huecos:
- **No separa el caché.** No se sabe qué parte de la entrada costó US$0,20/M
  (leída del caché), US$2/M (nueva) o US$2,50/M (escritura al caché).
- **No cuenta el razonamiento.** Terra en `low` razona antes de contestar,
  y esos tokens se cobran como salida (US$12/M). La salida que se ve es de
  ~25 tokens por mensaje, pero la real es más.
- **Las llamadas que solo piden una herramienta figuran con salida 0.**

Por eso esta tabla mide bien **cuánta entrada** usa cada tipo de mensaje,
que es casi todo el gasto, y el escalón 2 (panel de OpenAI) pasa a ser
obligatorio para calibrar el caché y la salida.

**Entrada por mensaje, según el tipo** (estimación de n8n, suma de todos los
agentes y de las vueltas de herramienta de ese mensaje):

| Tipo | Mensajes | Entrada promedio | Mediana | Rango | Llamadas al modelo | Costo de la entrada: todo leído del caché / todo nuevo |
|---|---|---|---|---|---|---|
| 1. Paciente, consulta simple | 34 | 19,0 mil | 21,3 mil | 10,6-40,2 mil | 1,6 | US$0,004 / US$0,038 |
| 2. Paciente saca, mueve o cancela | 7 | 34,7 mil | 26,1 mil | 22,8-54,1 mil | 2,7 | US$0,007 / US$0,069 |
| 3. Paciente que deriva | 10 | 25,5 mil | 21,2 mil | 21,2-32,1 mil | 2,4 | US$0,005 / US$0,051 |
| 4. Dentista con agenda | 59 | 24,0 mil | 21,9 mil | 9,6-43,8 mil | 2,3 | US$0,005 / US$0,048 |
| 5. Dentista con stock | 27 | 32,7 mil | 35,1 mil | 12,3-48,2 mil | 2,7 | US$0,007 / US$0,065 |
| 6. Renegociación (paciente que responde) | 10 | 14,0 mil | 11,8 mil | 4,8-27,9 mil | 2,0 | US$0,003 / US$0,028 |

Ejemplo de cómo leer la fila 4: un mensaje de dentista con agenda manda en
promedio 24 mil tokens a OpenAI, en 2,3 llamadas (el agente pide una
herramienta, recibe el resultado y contesta). Si todo viniera del caché
costaría medio centavo; si todo fuera nuevo, casi 5 centavos. El costo real
está en el medio, y el escalón 2 dice dónde.

**Total del día medido:** ~3,59 millones de tokens de entrada (el
`Clasificador` del Asesor suma solo 28 mil). Solo la entrada costó entre
US$0,72 (todo del caché) y US$7,17 (todo nuevo), o hasta ~US$9 si todo fuera
escritura al caché. Falta sumarle la salida con razonamiento.

**Notas:**
- El tipo 6 (renegociación) no estaba en la decisión 2. Se suma porque pasa
  por otro agente y cuesta distinto.
- El tipo 1 junta mensajes sueltos de un trámite largo. Por ejemplo, el
  paciente pide horarios en un mensaje y el turno se crea en el "sí"
  siguiente, que cae en el tipo 2. Para la fórmula sirve más **costo por
  turno sacado** (≈ 3-4 mensajes de tipo 1 + 1 de tipo 2) que por mensaje
  suelto.
- El tipo 2 tiene 7 mensajes. Llega al mínimo de 3 de la verificación, pero
  es el más chico.

**Lo que cambia en la decisión 6.** El plan contaba con guardar los tokens de
cada respuesta en la base de la clínica, y el nodo no da los reales. Camino
recomendado para el escalón 5: **un proyecto de OpenAI por clínica**, con su
propia key, dentro de la misma organización y del mismo pago. OpenAI separa el
uso por proyecto en el panel y en su API de uso, con caché y razonamiento
incluidos. Se decide en el diseño del escalón 5.

## Resultado del escalón 2 (21/10, panel de OpenAI)

**Lo que cobró OpenAI el 21/10 (UTC):** US$4,92 en total.

| Concepto (Terra) | US$ | Precio | Tokens que salen |
|---|---|---|---|
| Escritura al caché | 4,25 | 2,50/M | ~1,70 M |
| Entrada leída del caché | 0,46 | 0,20/M | ~2,30 M |
| Entrada nueva sin caché | <0,01 | 2,00/M | ~0 |
| Salida (con razonamiento) | 0,20 | 12/M | ~16,7 mil |
| Luna (`Clasificador`), todo junto | ~0,01 | — | — |

La escritura al caché de 12 horas dio US$0, o sea que no se usa (era la
palanca del caché largo de `reduccion-tokens-openai.md`).

**Contra n8n:** todas las llamadas al modelo del 21/10 cayeron en la ventana
de las pruebas (el día entero da lo mismo que 15:00-17:20). n8n estimó
**3,56 M** de entrada en Terra y OpenAI cobró **4,00 M**: n8n se queda ~11 %
corto, dentro del ±20 % de la verificación. En salida, n8n vio 3,7 mil
tokens y OpenAI cobró ~16,7 mil: el razonamiento multiplica la salida por
~4,5. Igual pesa poco: US$0,20 de 4,92.

**Tres cosas que salen de acá:**
1. **El gasto es casi todo escritura al caché (86 %).** Lo que no se lee del
   caché no se cobra como entrada normal (US$2/M) sino como escritura
   (US$2,50/M). Con mensajes seguidos, el caché acertó **57 %** de la
   entrada.
2. **Precio efectivo medido:** US$1,32 por millón de tokens que estima n8n
   (ya corregido por el 11 %), más ~US$0,0006 de salida por cada llamada al
   modelo (327 llamadas, ~51 tokens cada una).
3. **Peor caso, mensajes espaciados sin caché:** todo como escritura,
   US$2,81 por millón estimado por n8n. Más o menos el doble.

**Costo por mensaje, calibrado:**

| Tipo | Ritmo de pruebas (caché 57 %) | Sin caché (peor caso) |
|---|---|---|
| 1. Paciente, consulta simple | US$0,026 | US$0,054 |
| 2. Paciente saca, mueve o cancela | US$0,047 | US$0,099 |
| 3. Paciente que deriva | US$0,035 | US$0,073 |
| 4. Dentista con agenda | US$0,033 | US$0,069 |
| 5. Dentista con stock | US$0,045 | US$0,094 |
| 6. Renegociación | US$0,020 | US$0,040 |

Control: los 147 mensajes a la columna del medio suman ~US$4,9, lo que cobró
OpenAI.

Una clínica real va a quedar entre las dos columnas, más cerca de la de la
derecha en las horas tranquilas. El caché dura 30 minutos, así que solo
ayuda si hay otro mensaje (de cualquier paciente, porque el prompt es el
mismo) dentro de esa media hora.

## Resultado del escalón 4 (22/10, provisorio, con supuestos)

Dueño todavía no tiene los datos de la clínica (B7 y A9). Pidió calcular con
**15 pacientes por día** en total, "como para tener una idea", sabiendo que
puede ser mucho. Todo lo que no es ese número es un supuesto mío, anotado
abajo para cambiarlo cuando llegue el dato real.

**Supuestos** (22 días hábiles por mes → 330 turnos por mes):

| Qué | Supuesto | Mensajes por mes (tipo) |
|---|---|---|
| Turnos que se piden por WhatsApp (A9) | la mitad: 165 | cada uno ≈ 3,5 de tipo 1 + 1 de tipo 2 → 578 (1) + 165 (2) |
| Reagendan o cancelan | 1 de cada 5 turnos: 66 | cada uno ≈ 1,5 de tipo 1 + 1 de tipo 2 → 99 (1) + 66 (2) |
| Contestan el recordatorio | todos los turnos: 330 | 1 de tipo 1 cada uno → 330 (1) |
| Consultas sin turno (precio, dirección) | 2 por día, de 2 mensajes | 88 (1) |
| Derivan a un humano | 1 por día | 22 (3) |
| Dentistas | 4, cada uno 4 mensajes de agenda y 2 de stock por día | 352 (4) + 176 (5) |
| Renegociaciones | 10 por mes, de 2 mensajes | 20 (6) |

Total ≈ **1.900 mensajes por mes** (~86 por día hábil).

**Cuenta** (precios por mensaje del escalón 2):

| Tipo | Mensajes | Con caché (57 %) | Sin caché |
|---|---|---|---|
| 1. Paciente, consulta simple | 1.095 | US$28,5 | US$59,1 |
| 2. Paciente saca, mueve o cancela | 231 | US$10,9 | US$22,9 |
| 3. Paciente que deriva | 22 | US$0,8 | US$1,6 |
| 4. Dentista con agenda | 352 | US$11,6 | US$24,3 |
| 5. Dentista con stock | 176 | US$7,9 | US$16,5 |
| 6. Renegociación | 20 | US$0,4 | US$0,8 |
| **Total** | **~1.900** | **~US$60** | **~US$125** |

**Cómo leerlo:**
- Con ~86 mensajes por día repartidos en ~10 horas, cae uno cada ~7 minutos.
  El caché dura 30 minutos, así que la mayor parte del día queda "caliente":
  lo más probable es **US$60-80 por mes**, y US$125 si casi nunca pega el
  caché. Coincide con el ~US$80-135 que se venía usando.
- **Lo que más pesa son los pacientes** (~2/3). Cada paciente por día suma
  ~US$2,7 por mes con caché (~US$5,6 sin caché). Con 8 pacientes por día en
  vez de 15: ~US$40-85.
- **Los dentistas son un piso fijo** de ~US$20-40 por mes con 4 dentistas,
  aunque haya pocos pacientes.
- El supuesto que más mueve el número es el de los recordatorios: si solo
  contesta 1 de cada 3, baja ~US$6 con caché (~US$12 sin).

**Para el tope de gasto de OpenAI** (escalón 0 de
`reduccion-tokens-openai.md`): con el tope actual de US$20 por mes, el bot
se cortaría en la primera semana. Con esta estimación: **tope de ~US$150
por mes por clínica** y alertas en US$60 y US$100. Se ajusta con la primera
semana de producción (escalón 6).

## Próximos pasos

Escalones encadenados (cada uno sigue al anterior sin pausa, salvo donde hace
falta un dato de Dueño):

0. **Dueño:** cargar crédito en OpenAI. Hace falta recién en el escalón 2 y
   para terminar las pruebas de los temas 50 y 54.
1. ✅ (21/10) Hecho con un script en vez de un subagente: ver `## Resultado
   del escalón 1`. Era: **Claude, sin gastar crédito:** un subagente Sonnet lee las ejecuciones del
   21/10 entre 15:11 y 17:17 UTC (`n8n_executions`, solo los nodos de modelo)
   y arma la tabla de tokens y costo por tipo de mensaje, con los precios de
   Terra del plan de tokens (entrada, caché leído, escritura al caché,
   salida). Los mensajes de cada caso se identifican con `mensajes_historial`
   y con las corridas anotadas en `Archivo/Agendar turno/planes/2026-10-25-respuesta-y-horario.md`,
   `### Resultado por la bandeja`.
2. ✅ (21/10) Ver `## Resultado del escalón 2`. Era: **Dueño:** en OpenAI → Usage, del 21/10: el gasto en dólares y, si lo
   muestra, los tokens separados en entrada nueva, entrada del caché y
   salida. Claude compara contra los ~3,59 millones de la tabla y de ahí
   saca el hit rate del caché y la salida real (con razonamiento) por
   mensaje. Ahora es obligatorio (ver el hallazgo del escalón 1).
3. 🟡 (21/10) Preguntas sumadas a `cuestionario-clinica.md`: B7 (pacientes
   por día de cada dentista, ya estaba) y A9 nueva (de cada 10 turnos,
   cuántos se piden por WhatsApp), con su fila en "Cruce con lo que usa el
   sistema". Lo que le escribe cada dentista al bot no se pregunta: hoy no lo
   saben; sale de la primera semana de producción y, mientras tanto, de un
   supuesto. **Falta Dueño:** el dato aproximado de la clínica actual (B7 y
   A9).
4. 🟡 (22/10) Estimación provisoria con 15 pacientes por día y supuestos
   míos: ver `## Resultado del escalón 4`. Se rehace con B7 y A9 reales
   (cambiar los supuestos de la tabla). Era: **Claude:** arma la fórmula y la estimación (rango con y sin caché) para la
   clínica actual y para una clínica tipo. Sirve para el abono y para el tope
   de gasto de OpenAI (escalón 0 de `reduccion-tokens-openai.md`).
5. **Medición real por clínica** (decisión 6): diseño de nodos y tabla en la
   etapa 1 del ciclo, con revisión de Codex y OK de Dueño, antes de la segunda
   clínica.
6. **Con la primera semana de producción:** estimación contra medición; ajustar
   la fórmula y el tope.

## Verificación

- La suma de la tabla del escalón 1 da ±20 % del gasto que muestra OpenAI para
  el 21/10.
- Cada tipo de mensaje tiene al menos 3 mensajes medidos.
- La estimación del escalón 4 dice de dónde sale cada número.
