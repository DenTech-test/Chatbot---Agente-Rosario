> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 1. Planificar (diseño con opciones; espera las respuestas de la reunión del 28/10)
> - [ ] 1 Planificar (falta: valores de la reunión, revisión de Codex, OK de Dueño)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Cerebro del agente` (`5ap95dap1xBGUVTw`, borrador con v42 de recuperar pacientes sin publicar) · `Agendar turno` · `Agendar turno (dentista)` · `Sincronizar turno con Calendar` · `Consultar agenda propia` · workflow nuevo `Guardar obra social`. Los `updatedAt` se toman al arrancar la etapa 2, no ahora.

# Obra social: preguntarla una vez y recordarla

## Contexto

Tema 8 de `ideas-de-reuniones.md`, parte 8 (a) de `reunion-y-salida.md`.
Entra en la salida por decisión de Dueño (26/10). Hoy el bot no sabe nada de
obras sociales: si un paciente pregunta, deriva al dentista (pipeline 5,
caso P7 del plan de precios).

Idea de Dueño (20/10): el bot pregunta la obra social la primera vez, la
guarda en el paciente y en cada turno nuevo la menciona ("seguís con OSDE?")
en vez de volver a preguntarla. Si cambió, se actualiza y queda el cambio en
un historial.

Faltaba saber qué hace la clínica con la obra social. Eso se pregunta el
miércoles (A7-A8 del cuestionario). **Este plan deja todo construible con
parámetros**: la respuesta de la reunión solo elige valores (memoria
`feedback_clinica_elige_valores`).

## Qué se pregunta en la reunión y qué cambia cada respuesta

Ejemplo para todas: Juan escribe "quiero una limpieza el jueves", elige las
10 con Dentista A y dice "dale".

| # | Pregunta (A7-A8) | Opciones | Qué hace el bot con cada una | Dónde queda el valor |
|---|---|---|---|---|
| O1 | ¿Trabajan con obras sociales? | **no** / **sí, solo informar** / **sí, y pedirla** | **no:** si preguntan, "no trabajamos con obras sociales, se atiende como particular". **solo informar:** contesta si trabajan con la que le nombran, pero no pide nada. **pedirla:** además, antes de confirmar el turno de Juan, le pregunta "tenés obra social? cuál?" y la guarda | `obra_social_ajustes.modo` |
| O2 | ¿Con cuáles? ¿Cambia según el dentista? | lista; para cada una, todos o solo algunos dentistas | Si Juan dice IOMA y Dentista A no la toma: "con IOMA no te puede atender Dentista A; podés venir como particular o te busco con Dentista C, que sí la toma" | tabla `obras_sociales` (una fila por obra social, o por obra social y dentista) |
| O3 | ¿Se la piden a todos o solo para algunos tratamientos? | a todos / a algunos (cuáles) | Con "solo conductos y extracciones", a Juan (limpieza) no se la pregunta | `tratamientos.pide_obra_social` |
| O4 | ¿Es necesaria para dar el turno? | el turno se da igual / sin respuesta no se agenda | **se da igual:** si Juan no contesta, el turno se agenda igual y se la pregunta la próxima vez. **sin respuesta no:** el bot no confirma hasta que diga cuál o "particular" | `obra_social_ajustes.obligatoria` |
| O5 | ¿Para qué la usan? (A8) ¿Necesitan el número de afiliado? | facturación / autorización previa / otra; número sí / no | Con "número sí", el bot pide también el número de afiliado y lo guarda. Con "autorización previa", el aviso al dentista y la agenda muestran la obra social para que la tramiten | `obra_social_ajustes.pide_numero` |
| O6 | Si el paciente ya la dio, ¿cada cuánto se la vuelve a confirmar? | en cada turno nuevo / cada N meses | **cada turno:** "seguís con OSDE?" en cada turno nuevo (la idea de Dueño). **cada 6 meses:** solo si la confirmó hace más de 6 meses | `obra_social_ajustes.reconfirmar_dias` (0 = en cada turno) |

**Si no contestan o dicen "lo vemos":** queda `modo = 'sin_configurar'` y el
bot hace lo de hoy (deriva). Así se puede construir y publicar sin las
respuestas.

**Valores por defecto sugeridos** (si contestan a medias): pedirla, a todos los
tratamientos, el turno se da igual, sin número, reconfirmar en cada turno.
Por qué: es la idea de Dueño y es lo que menos traba al paciente; no
bloquear el turno evita perder a alguien por no saber el nombre exacto de su
obra social.

## Alcance

- Entra: migración (columnas en `clientes`, `tratamientos` y `turnos`; tablas
  `obras_sociales`, `obra_social_ajustes` y `obra_social_cambios`); workflow
  nuevo `Guardar obra social`; en el Cerebro, la consulta del paciente, el
  contexto y una tool nueva; prompt del Cerebro (pipelines 2 y 6); la obra
  social copiada al turno al agendar (paciente y dentista) y visible para el
  dentista (Calendar y agenda del Asesor).
- No entra: precios distintos por obra social (los precios siguen siendo los
  de `precios_tratamientos`; si una obra social cambia el precio, el bot
  deriva, como hoy); validar el número de afiliado contra la obra social;
  pedir autorizaciones; cartilla de coberturas por tratamiento; foto de la
  credencial. Todo eso, si la clínica lo pide, va a `futuras mejoras/`.
- No hay cambios en el Asesor salvo que su agenda muestre la obra social del
  turno.

## Decisiones (con el porqué)

### 1. La obra social vive en el paciente y se copia al turno

`clientes.obra_social` (texto, tal como queda normalizado; `'particular'` si
no tiene) + `obra_social_numero` + `obra_social_confirmada_at`. Al agendar,
`turnos.obra_social` copia el valor del paciente en ese momento.

Por qué: el paciente la dice una vez y el bot la recuerda (lo que pidió
Dueño). La copia en el turno es lo que le sirve a la clínica: si Juan cambia
de OSDE a IOMA en marzo, los turnos de enero siguen diciendo OSDE, que es lo
que se facturó o autorizó. Sin la copia, el historial de turnos mentiría.

### 2. Las obras sociales aceptadas son una tabla, con dentista opcional

`obras_sociales (nombre, alias[], dentista_id NULL = todos, activa)`. Mismo
patrón que `precios_tratamientos`: una fila sin dentista vale para todos; filas
con dentista solo donde cambia.

Por qué: es el mismo patrón que ya entiende quien carga precios, y responde a
"¿cambia según el dentista?" sin otra estructura. `alias` absorbe cómo lo
escribe la gente ("osde 210", "Osde"): el paciente escribe libre y el
workflow compara sin mayúsculas ni tildes (`unaccent`, ya instalado).

### 3. Una tool nueva, `Guardar obra social`, hace todo lo que es de la base

Recibe `cliente_id`, lo que dijo el paciente (`obra_social`), `numero`
(opcional) y `dentista_id` (opcional, el del turno que se está por agendar).
Normaliza, busca en `obras_sociales`, guarda en `clientes`, anota el cambio en
`obra_social_cambios` si cambió y devuelve:
`{ guardada, obra_social, es_particular, aceptada, acepta_este_dentista,
dentistas_que_la_aceptan }`.

Por qué: el bot nunca decide solo si una obra social se acepta (regla dura de
grounding: el dato sale de una herramienta). Es el mismo patrón que `Guardar
nombre completo`. Una sola llamada guarda y contesta, para no sumar otra vuelta
de OpenAI. Si el paciente dice una que no está en la lista, igual se guarda (le
sirve a la clínica saberlo) y vuelve `aceptada: false`.

El "seguís con OSDE? → sí" también llama a la tool (con el mismo nombre) para
renovar `obra_social_confirmada_at`; el historial solo anota cuando el valor
cambia.

### 4. El bot recibe en el contexto lo guardado y la lista

En "Contexto de esta conversación", dos líneas nuevas:
- `Obra social del paciente: OSDE (confirmada hace 40 días)` o `no la sabemos`.
- `Obras sociales de la clínica: modo pedirla · OSDE (todos), IOMA (solo
  Dentista C), Swiss Medical (todos) · obligatoria: no · número: no ·
  reconfirmar: en cada turno`.

Por qué: el contexto ya va al final del prompt (lo único que cambia entre
llamadas), así no rompe el caché. Con la lista ahí, "¿trabajan con IOMA?" se
contesta sin llamar a ninguna tool (pipeline 6), como los horarios. Es corta:
una clínica tiene de 5 a 20 obras sociales.

Sale de la misma consulta que ya busca al paciente (`Buscar cliente por
telefono`, se le suman 3 columnas) y de una consulta nueva chica, igual a
`Traer horarios de atención`.

### 5. Se pregunta al confirmar el turno, junto con el nombre

En el pipeline 2, paso 6 (cuando el paciente ya eligió el horario), en el
mismo mensaje en que hoy se pide el nombre completo si falta: "dale, antes de
confirmarte pasame tu nombre completo y decime si tenés obra social".

Por qué: preguntar antes molesta (el paciente todavía ni sabe si hay horario);
preguntar después de agendar no sirve si la obra social cambia con qué
dentista lo atienden. Juntarlo con el nombre evita un mensaje más.

**Excepción:** si la obra social ya está guardada y la clínica la acepta solo
con algunos dentistas, el bot la usa desde el paso 1 para ofrecer solo esos
dentistas, igual que hoy hace con los tratamientos que no hacen todos
(tabla de restricciones). Ejemplo: Juan tiene IOMA guardada → "con IOMA te
atiende Dentista C, te busco con ella?".

### 6. Si no la aceptan, el bot ofrece las dos salidas y sigue

"Con IOMA no trabaja Dentista A. Podés venir como particular, o te busco con
Dentista C, que sí la toma." Con "particular", se agenda. Con el cambio de
dentista, vuelve al paso 2 con Dentista C.

Por qué: nunca deja al paciente sin camino, y no inventa: la lista de quién la
toma sale de la tool (`dentistas_que_la_aceptan`).

### 7. El dentista la ve donde ya mira

La descripción del evento de Calendar suma "Obra social: OSDE (n.º 123)" y la
agenda del Asesor la incluye en cada turno. Si es particular o no se sabe, no
se muestra nada.

Por qué: si la clínica pide autorización previa o factura por obra social, la
necesita antes del turno sin abrir la base. No se manda un aviso aparte para
no sumar mensajes.

### 8. Nadie más escribe la obra social del paciente (por ahora)

Solo la tool del Cerebro la escribe. El dentista no la cambia por WhatsApp;
si hay que corregirla, se hace a mano en la base hasta que exista el panel
web.

Por qué: corregir datos de pacientes desde el Asesor es otra función, y no
la pidió nadie. `obra_social_cambios.origen` ya guarda quién la cambió
(`paciente`, `panel`), para cuando aparezca.

## Diseño de la base (borrador de la migración)

```sql
alter table public.clientes
  add column obra_social               text,          -- NULL = no la sabemos; 'particular' = no tiene
  add column obra_social_numero        text,
  add column obra_social_confirmada_at timestamptz;

alter table public.tratamientos
  add column pide_obra_social boolean not null default true;

alter table public.turnos
  add column obra_social text;                      -- copia del paciente al agendar

create table public.obras_sociales (
  id          bigint generated by default as identity primary key,
  nombre      text not null,
  alias       text[] not null default '{}',
  dentista_id bigint references public.clientes(id),   -- NULL = la toman todos
  activa      boolean not null default true,
  constraint obras_sociales_unica unique nulls not distinct (nombre, dentista_id)
);

create table public.obra_social_ajustes (
  id               smallint primary key default 1 check (id = 1),
  modo             text not null default 'sin_configurar'
                   check (modo in ('sin_configurar', 'no_trabaja', 'informa', 'pide')),
  obligatoria      boolean not null default false,
  pide_numero      boolean not null default false,
  reconfirmar_dias smallint not null default 0 check (reconfirmar_dias >= 0)
);
insert into public.obra_social_ajustes default values;

create table public.obra_social_cambios (
  id         bigint generated always as identity primary key,
  cliente_id bigint not null references public.clientes(id),
  anterior   text,
  nueva      text not null,
  origen     text not null check (origen in ('paciente', 'panel')),
  created_at timestamptz not null default now()
);
```

RLS prendido en las tablas nuevas, igual que el resto (sin políticas: solo
`service_role` y el rol de n8n). Va a `esquema-base.sql` y como migración
numerada (`000N`, plan `actualizar-clinicas.md`).

## Encargo para el constructor (borrador; se completa con los valores de la reunión)

1. **Migración** de arriba (la aplica Claude con OK, memoria
   `project_migraciones_con_permiso`).
2. **Workflow nuevo `Guardar obra social`**: trigger con `cliente_id`,
   `obra_social`, `numero`, `dentista_id` (los tres últimos como string, por el
   hallazgo de `$fromAI` con listas vacías) → Postgres en una sola consulta
   (CTE: normalizar, buscar coincidencia por `nombre` o `alias` con
   `unaccent(lower())`, `update clientes`, `insert` en `obra_social_cambios`
   solo si cambió, armar la respuesta) → Code con el ítem explícito
   (`alwaysOutputData`, patrón de `project_patron_subworkflow_sin_respuesta`).
3. **Cerebro**: `Buscar cliente por telefono` suma las 3 columnas; consulta
   nueva `Traer obras sociales` (texto armado como en `Traer horarios de
   atención`); `Preparar entrada` arma la línea del paciente con los días desde
   la confirmación; tool `Call 'Guardar obra social'`.
4. **`Agendar turno` y `Agendar turno (dentista)`**: `Insertar turno` y
   `Reactiva turno existente` copian `clientes.obra_social` al turno.
   **`Sincronizar turno con Calendar`**: la descripción del evento suma la
   línea si no es NULL ni `particular` (vale también para reagendar, que
   reusa el turno).
5. **`Consultar agenda propia`** (Asesor): devuelve `obra_social` por turno.
6. **Prompt del Cerebro** (lo arma Claude, no Codex): pipeline 2 pasos 1, 6 y
   7 nuevos (decisiones 5 y 6), pipeline 6 (contestar con la lista según el
   modo), quitar "obras sociales" de los ejemplos de derivación del pipeline 5,
   reglas por `modo` (con `sin_configurar` todo queda como hoy).

## Próximos pasos

1. Reunión 28/10: A7-A8 del cuestionario con las opciones O1-O6 de arriba.
2. Cargar los valores en este plan (tabla de arriba) y la lista de obras
   sociales en la semilla de la clínica.
3. Revisión del plan por Codex (alto, solo lectura).
4. OK de Dueño.
5. Etapa 2, **después de publicar Cerebro v42** (recuperar pacientes) o encima
   de su borrador, y **en la misma versión del Cerebro que
   `asignar-dentista.md`** si los dos están listos (una sola tanda de prueba
   con OpenAI). (28/10) En esa misma versión entra la regla de las fotos:
   `fotos-en-recepcion.md`, `## Alcance` ("No entra", primer punto).
6. Lo que pide al bot, a la prueba general (`casos.md`).

## Verificación (borrador)

Sin OpenAI (por `ZZ Probar sub-workflow` sobre `Guardar obra social`):
- G1 obra social de la lista, escrita distinto ("osde 210") → `aceptada: true`,
  guarda el nombre normalizado, una fila en `obra_social_cambios`.
- G2 la misma otra vez → no suma fila en `obra_social_cambios`, renueva
  `confirmada_at`.
- G3 una que no está → se guarda tal cual, `aceptada: false`.
- G4 una que solo toma Dentista C, con `dentista_id` de Dentista A →
  `acepta_este_dentista: false`, `dentistas_que_la_aceptan` = [C].
- G5 "particular" → `es_particular: true`.
- G6 `cliente_id` inexistente → respuesta con `guardada: false`, sin error.

Con OpenAI (prueba general), con `modo = 'pide'`:
- B1 paciente nuevo saca turno → pide nombre y obra social en el mismo mensaje;
  el turno queda con `obra_social` y el evento la muestra.
- B2 segundo turno → "seguís con OSDE?"; "sí" no suma fila al historial.
- B3 "ahora tengo IOMA" → cambia y suma fila.
- B4 obra social que su dentista no toma → ofrece particular u otro dentista.
- B5 "¿trabajan con Swiss Medical?" → contesta con la lista, sin derivar.
- B6 `modo = 'sin_configurar'` → igual que hoy (deriva).
- B7 tratamiento con `pide_obra_social = false` → no la pregunta.
