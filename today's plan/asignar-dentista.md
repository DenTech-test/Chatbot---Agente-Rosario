> **Tamaño:** L (29/10: se construye junto con `obra-social.md`; crea tabla) · **Construye:** Codex · **Etapa actual (al 11/11):** 2-3 construida y validada con `obra-social.md`; falta probar y publicar (el estado de la tanda lo lleva `obra-social.md`, encabezado: ronda 1 construida y validada el 01/11; `Consultar disponibilidad` y `Agendar turno` publicados el 03/11; falta la parte B, en la prueba general). La tabla `asignacion_ajustes` ya existe con los valores por defecto (`modo` `preguntar`, `modo_sin_historial` `preguntar`, `ofrecer_otros` true, 24 meses); la D14 (M1-M3) sigue sin respuesta de la clínica, así que el bot se queda en `preguntar` (decisión 7).
> - [x] 1 Planificar (OK Dueño 2026-10-29; se construye con `obra-social.md`, que lleva el estado de la tanda)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Cerebro del agente` (`5ap95dap1xBGUVTw`, borrador con v42 de recuperar pacientes sin publicar) · `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`, compartido con el Asesor y Renegociación). Los `updatedAt` se toman al arrancar la etapa 2.

# Con qué dentista se da el turno (clínica familiar o comercial)

> **Nombre:** en las listas figura como "derivar a otro dentista" (tema 3 de
> `ideas-de-reuniones.md`, parte 8 (d) de `reunion-y-salida.md`). Acá se
> llama "asignar dentista" para no confundirlo con el pipeline 5 del Cerebro,
> "Derivar a dentista", que es pasarle una **consulta** al dentista y no se
> toca en este plan.

## Contexto

Tema 3, que entra en la salida por decisión de Dueño (26/10). La pregunta es
a qué dentista le toca el turno de un paciente, y eso depende del tipo de
clínica:

- **Familiar:** el paciente tiene "su" dentista y quiere volver con él. A
  otro dentista se lo pasa solo si el suyo no puede o si lo pide.
- **Comercial:** al paciente le da igual con quién; quiere el primer horario
  libre.

**Hoy** (pipeline 2 del Cerebro) el bot hace siempre lo mismo: pregunta "con
cuál preferís atenderte?" (solo entre los que hacen el tratamiento), aunque el
paciente haya venido diez veces con el mismo. Si la hora pedida está ocupada,
cruza con los otros dentistas y ofrece las dos cosas **sin priorizar**. No
recuerda quién atendió antes al paciente. Lo único que ya usa "su dentista"
es el aviso de derivación (`Avisar derivación a dentista`: el dentista del
próximo turno o, si no hay, del último).

## Qué se pregunta en la reunión y qué cambia cada respuesta

Ejemplo para todas: Juan vino tres veces con Dentista A y escribe "quiero una
limpieza el jueves".

| # | Pregunta | Opciones | Qué contesta el bot a Juan | Dónde queda el valor |
|---|---|---|---|---|
| M1 | Cuando un paciente que ya vino pide turno, ¿con quién se lo damos? | **con el mismo dentista de siempre** (familiar) / **con el primero que tenga lugar** (comercial) / **le preguntamos** (como hoy) | **mismo:** "te busco con Dentista A como la otra vez? el jueves tiene 10, 11:30 o 17". **primero libre:** "el jueves tengo 9 con Dentista B, 10 con Dentista A o 11 con Dentista C". **preguntar:** "con cuál preferís atenderte? Dentista A, B, C o D" | `asignacion_ajustes.modo` |
| M2 | Y a un paciente **nuevo**, ¿con quién? (solo si M1 = mismo dentista) | le preguntamos / el primero que tenga lugar | Ana escribe por primera vez: **preguntamos:** "con cuál preferís?"; **primero libre:** le ofrece los horarios de todos | `asignacion_ajustes.modo_sin_historial` |
| M3 | Si el dentista de siempre no tiene lugar ese día, ¿le ofrecemos otro? (solo si M1 = mismo dentista) | sí, como segunda opción / no, solo otro día con el suyo | **sí:** "con Dentista A el jueves no hay. Tiene el viernes a las 10, o si preferís, el jueves a las 11 está Dentista B". **no:** "con Dentista A el jueves no hay, tiene el viernes a las 10 o el lunes a las 9" (otro dentista solo si Juan lo pide) | `asignacion_ajustes.ofrecer_otros` |

**Siempre, en cualquier modo:** si el paciente nombra un dentista, se le da
con ese. Si el dentista no hace el tratamiento (conductos), el bot ofrece los
que sí, como hoy.

**Si no contestan o dicen "lo vemos":** `modo = 'preguntar'` (lo de hoy). Se
puede construir y publicar sin las respuestas.

**Sugerencia para la reunión:** en una clínica donde cada dentista tiene sus
pacientes, "mismo dentista + preguntamos a los nuevos + sí, como segunda
opción". Es lo que esperaría el paciente y no le cierra la puerta a otro
horario.

## Alcance

- Entra: tabla `asignacion_ajustes`; en el Cerebro, el "dentista de siempre"
  del paciente y los ajustes en el contexto; un campo nuevo en la respuesta de
  `Consultar disponibilidad` (horarios de varios dentistas en una llamada);
  prompt del Cerebro (pipeline 2 y, para reagendar, el paso 5 del pipeline 4).
- No entra: buscar "lo antes posible" en varios días (el bot sigue pidiendo
  el día; si la clínica lo pide, es otro plan, porque cambia mucho la tool);
  repartir pacientes nuevos parejo entre dentistas; elegir dentista por
  especialidad (sigue en `futuras mejoras/derivacion-a-dentistas.md`); el
  Asesor y Renegociación (Renegociación ya reprograma con el dentista del
  turno).
- No hay cambios en el aviso de derivación: ya avisa al dentista del paciente.

## Decisiones (con el porqué)

### 1. "El dentista de siempre" se calcula igual que en el aviso de derivación

El del próximo turno confirmado; si no hay, el del último turno que no sea
`error`. Se ignora si ese dentista tiene `mostrar_a_pacientes = false`
(licencia, prueba) o si el último turno tiene más de `habitual_meses` (24 por
defecto).

Por qué: el paciente que recibe la respuesta a una consulta de Dentista A
espera que el turno también sea con Dentista A. Si el sistema tuviera dos
definiciones de "su dentista", el aviso iría a uno y el turno a otro. Los 24
meses evitan proponer a alguien que el paciente ya ni recuerda. La
`mostrar_a_pacientes` evita ofrecer a un dentista de licencia.

No se guarda en `clientes`: se calcula en cada mensaje desde `turnos`, así
no hay que mantenerlo cuando un turno se cancela o se reagenda con otro.

### 2. Llega al bot como un dato del contexto, no como una tool

Línea nueva en "Contexto de esta conversación": `Dentista de siempre:
Dentista A (9), último turno 12/09` o `ninguno`. Más una línea con los
ajustes: `Asignación de dentista: mismo de siempre · nuevos: preguntar ·
ofrecer otros: sí`.

Por qué: el bot lo necesita en el paso 1 de agendar, antes de llamar a
cualquier herramienta, y con una tool sería una vuelta más de OpenAI en cada
turno. Va al final del prompt (no rompe el caché). Sale de una consulta chica
que se suma a la que ya trae al paciente.

### 3. "Primero libre" usa la misma tool con un campo nuevo

`Consultar disponibilidad` ya trae los turnos ocupados y los horarios de
todos los `otros_dentistas_ids` (los usa para `hora_deseada_en_otros`). Si se
llama con `otros_dentistas_ids` y **sin** `hora_deseada`, la respuesta suma
`slots_en_otros: [{ dentista_id, atiende_ese_dia, slots }]`. Solo cambia el
nodo `Calcular slots libres`.

Por qué: una sola llamada en vez de una por dentista (lo mismo que se decidió
el 01/10 para el chequeo cruzado), y el campo es nuevo, así que el Asesor y
Renegociación, que no lo piden, no cambian.

El bot ordena los horarios de todos por hora y ofrece 2 o 3 nombrando al
dentista de cada uno.

### 4. En modo familiar, el chequeo cruzado se mantiene pero cambia el orden

Hoy el paso 4 del pipeline 2 (cruzar la hora pedida con los otros dentistas)
es obligatorio y ofrece todo "sin priorizar". En modo "mismo dentista":
- con `ofrecer_otros = sí`: primero las alternativas del dentista de siempre y,
  después, "si preferís, a esa hora está Dentista B";
- con `ofrecer_otros = no`: no se hace el chequeo cruzado; se ofrecen otros
  horarios u otro día del mismo dentista, y otro dentista solo si el paciente
  lo pide.

Por qué: el chequeo cruzado nació por un error de grounding (el bot decía
"no hay" sin mirar a los otros), así que no se saca en los modos donde
ofrecer a otro está permitido. Solo cambia el orden en que se dice. Donde la
clínica eligió no ofrecer a otros, cruzar sería gastar una llamada para no
usarla.

### 5. Reagendar respeta el dentista del turno

Al mover un turno (pipeline 4), el dentista sigue siendo el del turno, como
hoy. El paso 5 (hora ocupada → chequeo cruzado) sigue la misma regla de la
decisión 4 según el modo.

Por qué: cambiar de dentista al reagendar sería una sorpresa para el
paciente y para el dentista que lo tenía en la agenda.

### 6. Los ajustes van en una tabla de una fila, como recordatorios y recuperar pacientes

```sql
create table public.asignacion_ajustes (
  id                  smallint primary key default 1 check (id = 1),
  modo                text not null default 'preguntar'
                      check (modo in ('preguntar', 'mismo_dentista', 'primero_libre')),
  modo_sin_historial  text not null default 'preguntar'
                      check (modo_sin_historial in ('preguntar', 'primero_libre')),
  ofrecer_otros       boolean not null default true,
  habitual_meses      smallint not null default 24 check (habitual_meses between 1 and 120)
);
insert into public.asignacion_ajustes default values;
```

Por qué: es el patrón de `recordatorios_ajustes` y `recuperacion_ajustes`, y
el panel web va a poder editarla sin migración. RLS prendido, sin políticas.

### 7. Se construye sin las respuestas (29/10, Dueño)

La reunión del 28/10 no dejó valores. Se construye igual con esta clínica en
`modo = 'preguntar'` (lo de hoy); cuando conteste, se cambian los valores de
`asignacion_ajustes`. Mismo pedido que la decisión 9 de `obra-social.md`:
con `preguntar`, las instrucciones de los otros modos no cargan al bot, sin
romper el caché (el mecanismo lo propone la revisión de Codex, igual para los
dos planes).

## Encargo

Va junto con obra social, en `obra-social.md`, `## Encargo conjunto`
(29/10): migración (paso 1, con `asignacion_ajustes`), `Calcular slots
libres` (paso 3), contexto del Cerebro con la consulta exacta del dentista
de siempre (paso 4) y prompt con módulos (paso 5). Las pruebas también
están allá (`## Verificación`, casos D1-D4, C1-C4 y AD-B*). Cambios contra
este plan, por la revisión de Codex: la consulta del dentista de siempre
ya no es la de derivación (decisión 1, que no se toca), y **reagendar deja
de ofrecer otro dentista** en todos los modos (corrige la decisión 5).

## Próximos pasos

0. ✅ **Duda del 05/11 resuelta (11/11):** el estado real lo lleva `obra-social.md`
   (encabezado). Está hecho: migración con `asignacion_ajustes` (valores por
   defecto), construcción y validación (29/10 y ronda 1 del 01/11),
   `Consultar disponibilidad` y `Agendar turno` publicados el 03/11. Falta: la
   parte B (casos D*, AD-B* y C*, en la prueba general con OpenAI) y publicar el
   Cerebro con el resto. D14 sin respuesta de la clínica: no traba nada.
1. ✅ Reunión 28/10: sin respuestas para M1-M3 (decisión 7).
2. Cargar los valores en este plan **cuando la clínica conteste** (no traba
   la construcción). M1-M3 son la D14 de `cuestionario-clinica.md`; al 06/11
   la clínica no la contestó todavía (A7-A8 de obra social, sí).
3. ✅ Revisión de Codex (29/10), incorporada en `obra-social.md`.
4. OK de Dueño.
5. Etapa 2 en la **misma versión del Cerebro que `obra-social.md`**, encima de
   v42 (una sola tanda de prueba con OpenAI). El cambio de `Consultar
   disponibilidad` se puede construir y probar antes, sin OpenAI (es aditivo).
6. Lo que pide al bot, a la prueba general (`casos.md`).
7. **S aparte: el aviso de derivación con la misma regla** (pendiente que dejó
   la validación del paso 4 de `obra-social.md`; va antes de prender
   `mismo_dentista`). Tamaño **S** (1 nodo, sin conexiones ni prompt) ·
   construye Claude · workflow `Avisar derivación a dentista`
   (`pU7IB0AHZpsh0brO`, updatedAt al planificar 2026-11-09T17:35:43.630Z,
   borrador = publicado). `mismo_dentista` sigue apagado (`modo` `preguntar`).
   - [x] 1 Planificar (encargo de Dueño por el orquestador, 18/11; sin
     decisiones de gusto: la regla ya la aprobó Dueño en la decisión 1)
   - [x] 2 Construir (18/11, Claude: 1 operación `setNodeParameter` `/query`
     en el borrador; respaldo `respaldos-n8n/pU7IB0AHZpsh0brO-2026-11-18-2335.json`;
     borrador updatedAt 2026-11-19T02:35:54.379Z; publicada sigue `5271e18d`)
   - [x] 3 Validar (vuelta 1): `n8n_validate_workflow` sin errores propios
     (solo los 6 falsos positivos de `typeVersion` de siempre); la consulta
     nueva pasa `EXPLAIN` en Supabase (solo lectura); comparada línea a línea
     contra `Traer contexto de turno`: misma regla. Revisor aparte salteado
     (S de un solo parámetro). Settings del nodo y `queryReplacement` iguales.
   - [x] 4 Probar (inicio 20:02 UTC, 02/12): 6/6 ✅ sin OpenAI, con
     `test_workflow` y pinData en el trigger y en los 7 nodos que envían o
     escriben afuera (`Buscar dentistas a avisar` corrió de verdad, solo
     lectura). Ejecuciones: 1 futuro → 10 solo (23110); 2 atendido pasado → 11
     (23111); 3 atendido 11 + cancelado posterior 12 → 11 (23112); 4 último
     de hace más de 24 meses → todos (23113); 5 dentista oculto (id 36) →
     todos (23114); 6 sin turnos → todos (23115). Limpieza hecha: paciente de
     prueba y sus turnos borrados con `db.py`; `asignacion_ajustes` y
     `mostrar_a_pacientes` sin tocar. Claude cotejó 23112 y 23114 y la base
     (sin filas en `mensajes_historial`). · [x] publicado (02/12, OK de Dueño):
     versión `0f82f71a-7d77-44a7-b40c-22d09e143898`; vuelta atrás con
     `restore_workflow_version` a `5271e18d`
   - **Encargo:** en el nodo `Buscar dentistas a avisar`, solo el parámetro
     `query`, cambiar las CTE `proximo`/`ultimo`/`elegido` por la regla de
     `Traer contexto de turno` del Cerebro: `proximo` = turno `confirmado`
     futuro más cercano (desempate `id`); si no hay, `ultimo` = turno
     `confirmado` o `atendido` pasado, con `fecha` dentro de
     `asignacion_ajustes.habitual_meses` (24 si falta la fila), el más
     reciente (desempate `hora_inicio` desc, `id` desc); el elegido vale solo
     si es `rol = 'dentista'` y `mostrar_a_pacientes = true`, si no, ninguno
     (no se busca otro) y el aviso va a todos, como hoy sin dentista. Zona
     `America/Argentina/Buenos_Aires`, como hoy. El `SELECT` final, las
     columnas de salida, el `queryReplacement` y los settings no cambian.
     Nada más del workflow se toca.
   - **Casos (sin OpenAI, por `ZZ Probar sub-workflow` con `cliente_id`):**
     paciente con turno futuro → solo ese dentista; con solo un turno
     `atendido` pasado → ese; con un `atendido` con Dentista A y uno
     posterior `cancelado` con Dentista B → A (hoy da B); último turno de hace
     más de 24 meses → todos; dentista de siempre con
     `mostrar_a_pacientes = false` → todos; sin turnos → todos (como hoy).
     Ojo: corre los envíos de verdad (WhatsApp al dentista, nota privada,
     asignación): usar contactos de prueba o fijar datos en los nodos de envío.

## Verificación (borrador, reemplazada por la conjunta de `obra-social.md`)

Sin OpenAI (por `ZZ Probar sub-workflow`):
- S1 `Consultar disponibilidad` con `otros_dentistas_ids` y sin
  `hora_deseada` → `slots_en_otros` con un elemento por dentista, slots
  correctos (comparar con llamar uno por uno).
- S2 la misma llamada con `hora_deseada` → igual que hoy, sin
  `slots_en_otros`.
- S3 sin `otros_dentistas_ids` → igual que hoy.
- S4 `Traer dentista de siempre`: paciente con turno futuro, con solo turnos
  pasados, con el último de hace 30 meses (→ ninguno), con dentista de
  `mostrar_a_pacientes = false` (→ ninguno), sin turnos (→ ninguno).

Con OpenAI (prueba general), usando el cliente 35 y el dentista 36:
- B1 `preguntar`: igual que hoy (pregunta con cuál).
- B2 `mismo_dentista`, paciente con historial → propone al de siempre sin
  preguntar.
- B3 `mismo_dentista`, hora ocupada, `ofrecer_otros = sí` → primero su
  dentista, después el otro.
- B4 `mismo_dentista`, `ofrecer_otros = no` → solo su dentista; con "y con
  otro?", ofrece otro.
- B5 `primero_libre` → ofrece horarios de varios dentistas, en orden de hora,
  nombrando a cada uno, con una sola llamada a la tool.
- B6 cualquier modo, el paciente nombra a un dentista → con ese.
- B7 conducto con dentista de siempre que no lo hace → ofrece los que sí.
- B8 reagendar en `mismo_dentista` → mantiene el dentista del turno.
