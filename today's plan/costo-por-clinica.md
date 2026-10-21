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

## Próximos pasos

Escalones encadenados (cada uno sigue al anterior sin pausa, salvo donde hace
falta un dato de Dueño):

0. **Dueño:** cargar crédito en OpenAI. Hace falta recién en el escalón 2 y
   para terminar las pruebas de los temas 50 y 54.
1. **Claude, sin gastar crédito:** un subagente Sonnet lee las ejecuciones del
   21/10 entre 15:11 y 17:17 UTC (`n8n_executions`, solo los nodos de modelo)
   y arma la tabla de tokens y costo por tipo de mensaje, con los precios de
   Terra del plan de tokens (entrada, caché leído, escritura al caché,
   salida). Los mensajes de cada caso se identifican con `mensajes_historial`
   y con las corridas anotadas en `today's plan/respuesta-subworkflows-y-horario.md`,
   `### Resultado por la bandeja`.
2. **Dueño:** en OpenAI → Usage, el gasto del 21/10 y el hit rate del caché de
   ese día. Claude compara contra la tabla.
3. **Claude:** suma a `cuestionario-clinica.md` las preguntas de volumen, con su
   fila en "Cruce con lo que usa el sistema". Dueño da el dato aproximado de la
   clínica actual.
4. **Claude:** arma la fórmula y la estimación (rango con y sin caché) para la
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
