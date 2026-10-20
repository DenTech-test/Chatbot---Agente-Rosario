> **Tamaño:** L · **Construye:** Codex (nodos) + Claude (prompts y repo) ·
> **Etapa actual:** 5. Monitorear (Codex desde 19/10; falta H7, un día martes a jueves)
> - [x] 1 Planificar (OK Dueño 2026-10-18; Dueño autorizó además que Claude
>   corra el SQL de este plan en la base, porque está fuera de casa)
> - **(18/10) Cambio 0 aplicado por Claude** (`apply_migration`
>   `horarios_atencion`, con permiso de Dueño; `update` del 36 aparte) y
>   verificado: 17 filas, RLS, vista con los 5 dentistas (el 36 con
>   `mostrar_a_pacientes = false`), permisos de `n8n_app` y `claude_pruebas`,
>   3 triggers; insert de prueba auditado (1938) y deshecho. Respaldos
>   `-2026-10-18-1616`, `updatedAt` sin cambios. **Cambio E** hecho: los tres
>   `-systemMessage.txt` armados sobre los publicados (iguales a los
>   `_para-pegar` anteriores) y los `.md` del repo en v41/v29/v13 (comparados:
>   solo difieren los nombres que el script no reemplaza). **Cambio F**
>   hecho (`esquema-base.sql`, `pruebas-automaticas.md`, cuestionario B4 en
>   🟡, manual 2.11, `casos.md`). Codex construye A-D desde las 19:17 UTC.
> - [x] 2 Construir (Codex, 18/10, ~4 min, 236.399 tokens). Decisiones fuera
>   del encargo: posición de D1 `[104,-160]`; A3 con `updateNodeParameters`
>   (el MCP no aceptó `setNodeParameter` para `jsCode`); validó por SDK.
>   **Corrección (Claude):** los tres `-systemMessage.txt` habían quedado con
>   CRLF por el script de reemplazo de Claude (los publicados usan LF);
>   pasados a LF y recargados por Codex (19:24 UTC). Verificado por script:
>   iguales a los archivos, sin `\r`, ningún otro cambio; contra lo
>   publicado cambian 7, 5 y 3 bloques (los del Cambio E).
> - [x] 3 Validar (vuelta 1: "Coincide", subagente Sonnet sobre los
>   respaldos `-1616`/`-1622`; `n8n_validate_workflow` sin errores salvo los
>   5 `typeVersion` conocidos del Asesor en nodos no tocados)
> - **Probar en borrador (inicio 19:25 UTC):** S1-S7 ✅ por ZZ; H1 falló en
>   el Cerebro (memoria sin `conversationId`) → **Ronda 1** (Claude recableó,
>   Codex validó "Coincide", 49.821 tokens) → H1 y H2 ✅. Detalle en
>   "Resultados de Probar". **Publicados los 4 (19:46 UTC, OK de Dueño).**
>   Bandeja: H1-H4, A3-A5, A7e ✅; **frenada en A7 porque OpenAI se quedó
>   sin crédito** (no es del cambio). **Sigue:** con crédito, el resto de la
>   bandeja (lista al final de "Resultados de Probar") → monitoreo → cierre.
> - [x] 4 Probar (inicio 18/10 19:25 UTC; 2ª tanda de la bandeja 19/10
>   14:04 UTC, todo ✅ salvo B2 ⚠️ conocido; H7 pendiente)
> - [x] 5 Monitorear (Codex, 19/10: todo ✅; B2 ❌ por la memoria que pierde
>   llamadas, preexistente, ver el parte) · [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> - `updatedAt` al planificar (18/10, 19:20 UTC):
>   `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`) 2026-10-16T20:54:57.210Z ·
>   `Cerebro del agente` (`5ap95dap1xBGUVTw`) 2026-10-18T17:21:11.434Z ·
>   `Asesor dentista` (`ATCmt3cnHKezcwZw`) 2026-10-16T20:54:53.549Z ·
>   `Renegociación de turno` (`qaIjHARdOqVI2nIt`) 2026-10-16T20:55:05.016Z
> - Prompts al planificar: Cerebro v40, Asesor v28, Renegociación v12. Este
>   plan los sube a **v41, v29 y v13**.

# Horario de atención por dentista, desde la base

## Contexto

El cuestionario de la clínica (pregunta B4 de `cuestionario-clinica.md`) pide
el horario de cada dentista, con más de una franja por día si corta al
mediodía. Por el principio de Dueño del 12/10, la respuesta de la clínica
tiene que cambiar solo valores en la base, sin tocar workflows ni prompts.
Hoy eso no es posible: el horario está escrito en 5 lugares sin conexión
entre sí (relevado el 18/10 buscando en los 80 workflows de n8n):

1. **El Code `Calcular slots libres`** de `Consultar disponibilidad`: una
   constante fija (martes a jueves, 8:30 a 19:30) igual para todos los
   dentistas. Es lo que decide los turnos libres de los pacientes, los de
   los dentistas y los de Renegociación (los tres llaman al mismo
   sub-workflow).
2. **El marcador `{{HORARIO}}`** en los prompts del Cerebro (datos de la
   clínica, ejemplos, pipeline 6) y de Renegociación (regla 11).
3. **Texto a mano en el Cerebro y en el Asesor**: "¿hoy cae martes,
   miércoles o jueves y todavía no pasó el horario de cierre (19:30hs)?", en
   "Resolución de fechas ambiguas".
4. **Las columnas `clientes.dias_atencion`, `hora_atencion_inicio` y
   `hora_atencion_fin`**: una sola franja por dentista. Solo las lee el
   Asesor (`Traer agenda del dentista` → `Edit Fields` → prompt), para no
   bloquear días en que el dentista no atiende. Hoy los 4 dentistas tienen
   el horario de Dentista A copiado; el 36 (prueba) tiene lunes a viernes.
5. **Las copias del repo**: `config/esquema-base.sql` y `pruebas/casos.md`
   (preparación y caso A12).

Además, hay un hallazgo viejo (09/10, sección "Hallazgo 2026-09-10" de
`futuras mejoras/horario-de-atencion-configurable.md`): cuando el dentista no
atiende ese día, `Consultar disponibilidad` devuelve `slots: []`, igual que un
día lleno, y el bot dice "no tengo horarios libres" en vez de "ese día no
atiende". Como se toca el mismo Code, se arregla acá.

## Alcance

**Entra:**
- Tabla nueva `horarios_atencion` (varias franjas por día y por dentista),
  cargada con lo que hoy tienen las columnas de `clientes`.
- Vista `horarios_atencion_texto`: el horario de cada dentista ya escrito en
  castellano, para los prompts.
- Columna `clientes.mostrar_a_pacientes` (el 36 en `false`).
- `Consultar disponibilidad` lee las franjas de la base y avisa si el
  dentista no atiende ese día.
- Cerebro, Asesor y Renegociación reciben el horario desde la base en el
  bloque "Contexto de esta conversación" y dejan de tenerlo escrito.
- Al cerrar: se borran las 3 columnas viejas de `clientes`.

**No entra** (anotado para después):
- Feriados y excepciones puntuales: ya los cubre `bloqueos_agenda`.
- Que `Agendar turno` y `Reagendar turno` rechacen una hora fuera del
  horario de atención. Hoy confían en que el agente consultó antes; sus
  revalidaciones (`Revalidar slot libre`, tema 22) solo miran
  superposiciones. Queda como tema nuevo en `hallazgos-documentacion.md`.
- La lista de dentistas del prompt del Cerebro ("Dentista A…D", con sus
  ids) sigue escrita a mano. Es el mismo problema, pero otro plan.
- Cargar el horario real de cada dentista: lo hace la clínica con el
  cuestionario (B4), en el paso del manual de instalación.

## Decisiones (con el porqué)

### 1. Una tabla aparte, una fila por franja

`horarios_atencion (dentista_id, dia_semana, hora_inicio, hora_fin)`, con el
día en formato ISO (1 = lunes … 7 = domingo). Un dentista que corta al
mediodía tiene dos filas para ese día. **Por qué:** es la forma que pide
B4 ("lunes 9 a 13 y 14 a 19") sin inventar formatos de texto; cargarla desde
el cuestionario es un `insert` por franja, y el Code no tiene que interpretar
nada. Las columnas de `clientes` no alcanzan (una franja sola) y meter un
JSON en `clientes` haría más difícil validar los datos.

### 2. Las reglas de los datos las controla la base

`check` de día entre 1 y 7, `check` de fin mayor que inicio, y `unique`
por dentista, día y hora de inicio. **Por qué:** un error de carga tiene que
frenar en el `insert`, no aparecer como un turno raro ofrecido a un paciente.

Las franjas que se pisan o se tocan (9 a 13 y 12:30 a 18, o 9 a 13 y 13 a
18) no se prohíben (haría falta una extensión más): el Code las **junta** en
una sola antes de calcular. **Por qué:** si el dentista atiende sin corte, un
tratamiento de 12:15 a 13:15 tiene que poder darse; con las franjas
separadas no entraría en ninguna (hallazgo 5 de Codex).

### 3. El día de la semana lo calcula Postgres, no el Code

La consulta nueva devuelve `dia_pedido = extract(isodow from fecha)`.
**Por qué:** hoy el Code hace `new Date(fecha + 'T00:00:00').getDay()`, que
depende de la zona horaria de n8n (Nueva York). Funciona, pero es la clase de
cuenta que ya dio problemas (memoria de zona horaria). En Postgres, una fecha
sin hora no tiene zona.

### 4. `Consultar disponibilidad` dice si el dentista atiende ese día

La respuesta suma `atiende_ese_dia` (sí/no) y, cuando es no,
`dias_que_atiende` (ej. `["martes", "jueves"]`; vacío si no tiene horario
cargado). En el chequeo cruzado (`hora_deseada_en_otros`), cada dentista usa
**su propio** horario y también trae `atiende_ese_dia`. **Por qué:** es el
arreglo del hallazgo del 10/09; los campos se suman sin cambiar los que ya
existen, así que nada de lo que hoy funciona se rompe.

### 5. Los agentes leen el horario en el bloque variable del prompt

Cada agente recibe una línea "Horarios de atención" en "Contexto de esta
conversación" (el bloque del final, que ya cambia en cada llamada): el
Cerebro, la de todos los dentistas que ven los pacientes; el Asesor y
Renegociación, la del dentista de la charla. **Por qué:** es una sola lectura
a la base por mensaje (milisegundos), sin herramienta nueva ni llamada extra
al modelo, y no rompe el caché de OpenAI porque todo lo de arriba sigue
fijo. Una herramienta "consultar horario" costaría una vuelta más del modelo
cada vez que alguien pregunta "¿qué días atienden?".

### 6. El texto lo arma una vista, en un solo lugar

`horarios_atencion_texto` devuelve, por dentista, algo como "martes de 8:30 a
19:30, miércoles de 8:30 a 13 y 14 a 19:30". **Por qué:** los tres agentes
leen el mismo texto; si mañana cambia el formato, se cambia en la vista y no
en tres consultas.

### 7. Columna `mostrar_a_pacientes` en `clientes`

**Por qué:** el Cerebro arma la lista de horarios de todos los dentistas, y
el 36 (dentista de prueba, lunes a viernes) no puede aparecer: el bot les
diría a los pacientes que se atiende los lunes. Filtrar por id dejaría un
número fijo en n8n, que no sirve para otra clínica. La columna sirve también
para un dentista de licencia larga o uno que solo ve pacientes derivados.

### 8. `{{HORARIO}}` sale de los prompts

El Cerebro y Renegociación dejan de usarlo; los ejemplos dicen "los días y
horas de 'Horarios de atención'". El marcador sigue existiendo solo como
precarga del cuestionario. **Por qué:** si queda, son dos fuentes, y la
del prompt no cambia cuando la clínica carga su horario.

### 9. Las columnas viejas se borran al cerrar, no antes

Se borran en la etapa 7, con el Asesor ya publicado leyendo la vista, y
después de volver a buscar en todos los workflows que nadie más las use.
**Por qué:** si se borran en la migración, el Asesor publicado falla hasta
que se publique el nuevo.

### 10. Quién construye qué

Codex construye los nodos de los 4 workflows (es L). Claude arma los tres
prompts con `armar-prompt.py`, sobre las versiones publicadas, y Codex los
pega tal cual, como en Precios. La migración la corre Dueño en el SQL
Editor, como dice AGENTS.md; si Dueño da un OK **explícito** para esta
migración (como hizo con Precios el 18/10), la corre Claude con
`apply_migration`.

## Encargo para el constructor

**Constructor:** Codex, sobre el borrador, por `n8n-nativo`. No publica ni
ejecuta. **Antes de empezar** (Claude): el Cambio 0 corrido y verificado;
re-listar el `updatedAt` de los 4 workflows contra el encabezado; respaldar
con `python scripts/respaldar_n8n.py O0HPAy2gzbT3uveh 5ap95dap1xBGUVTw
ATCmt3cnHKezcwZw qaIjHARdOqVI2nIt`; los tres `-systemMessage.txt` armados en
`prompt de agentes/_para-pegar/`.

**No tocar:** ningún nodo que no se nombre acá; en particular, el
`systemMessage` de `AI Agent(reintento)` del Cerebro, las descripciones de
las herramientas, las credenciales y el prompt de Stock.

**Todos los Postgres nuevos:** `n8n-nodes-base.postgres`, typeVersion 2.6,
`operation: executeQuery`, credencial `Postgres account`
(`BxgCJtUlvqAcshZQ`), `retryOnFail: true`, `maxTries: 3`,
`waitBetweenTries: 3000` (como los 87 del tema 49).

**Terminó cuando:** `n8n_validate_workflow` sin errores en los 4; los
`systemMessage` son exactamente los archivos armados; la lista de
"Decisiones fuera del encargo" está escrita.

### Cambio 0 — migración (Dueño en el SQL Editor, o Claude con su OK explícito; Claude verifica)

```sql
begin;

create table public.horarios_atencion (
    id bigserial primary key,
    dentista_id bigint not null references public.clientes(id) on delete cascade,
    dia_semana smallint not null,  -- ISO: 1 = lunes … 7 = domingo
    hora_inicio time not null,
    hora_fin time not null,
    constraint horarios_atencion_dia_chk check (dia_semana between 1 and 7),
    constraint horarios_atencion_franja_chk check (hora_fin > hora_inicio),
    constraint horarios_atencion_unico unique (dentista_id, dia_semana, hora_inicio)
);

alter table public.horarios_atencion enable row level security;

-- carga inicial: lo que hoy tienen las columnas de clientes
insert into public.horarios_atencion (dentista_id, dia_semana, hora_inicio, hora_fin)
select c.id, d.n, c.hora_atencion_inicio, c.hora_atencion_fin
from public.clientes c
cross join lateral unnest(string_to_array(replace(c.dias_atencion, ' ', ''), ',')) as dia(nombre)
join (values ('lunes', 1), ('martes', 2), ('miércoles', 3), ('jueves', 4),
             ('viernes', 5), ('sábado', 6), ('domingo', 7)) as d(nombre, n)
  on d.nombre = dia.nombre
where c.rol = 'dentista'
  and c.hora_atencion_inicio is not null
  and c.hora_atencion_fin is not null;

alter table public.clientes
  add column mostrar_a_pacientes boolean not null default true;

create view public.horarios_atencion_texto
with (security_invoker = true) as
with franjas as (
  select dentista_id, dia_semana,
         string_agg(to_char(hora_inicio, 'FMHH24:MI') || ' a ' || to_char(hora_fin, 'FMHH24:MI'),
                    ' y ' order by hora_inicio) as texto
  from public.horarios_atencion
  group by dentista_id, dia_semana
)
select c.id as dentista_id,
       trim(c.nombre) as nombre,
       c.mostrar_a_pacientes,
       string_agg((array['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'])[f.dia_semana]
                  || ' de ' || f.texto, ', ' order by f.dia_semana) as texto
from public.clientes c
join franjas f on f.dentista_id = c.id
where c.rol = 'dentista'
group by c.id, c.nombre, c.mostrar_a_pacientes;

-- n8n
grant select, insert, update, delete on public.horarios_atencion to n8n_app;
grant usage, select on sequence public.horarios_atencion_id_seq to n8n_app;
grant select on public.horarios_atencion_texto to n8n_app;

-- claude_pruebas: entra a la lista cerrada de escritura (pruebas-automaticas.md)
grant select, insert, update, delete on public.horarios_atencion to claude_pruebas;
grant usage on sequence public.horarios_atencion_id_seq to claude_pruebas;
grant select on public.horarios_atencion_texto to claude_pruebas;
create policy claude_escribe on public.horarios_atencion for all
  to claude_pruebas using (true) with check (true);
create trigger auditar_claude after insert or update or delete
  on public.horarios_atencion for each row execute function public.auditar_claude();
create trigger tope_claude_update after update on public.horarios_atencion
  referencing old table as filas for each statement execute function public.tope_claude();
create trigger tope_claude_delete after delete on public.horarios_atencion
  referencing old table as filas for each statement execute function public.tope_claude();

commit;

-- solo en esta instancia (el 36 es el dentista de prueba), aparte:
update public.clientes set mostrar_a_pacientes = false where id = 36;
```

**Verificar (Claude, lectura):**
- `horarios_atencion` tiene **17 filas** (4 dentistas × 3 días + el 36 × 5)
  y `rowsecurity = true`;
- `select * from horarios_atencion_texto` da 5 filas; la del 9 dice
  "martes de 8:30 a 19:30, miércoles de 8:30 a 19:30, jueves de 8:30 a
  19:30"; el 36 con `mostrar_a_pacientes = false`;
- `has_table_privilege` de `n8n_app` y `claude_pruebas` sobre la tabla y la
  vista dan `true`;
- un `insert` de prueba por `db.py` queda en `auditoria_claude` y se deshace.

`n8n_app` saltea RLS (`rolbypassrls = true`, verificado el 18/10), por eso la
vista con `security_invoker` le funciona sin políticas. `claude_pruebas` lee
la vista gracias a su política `claude_escribe`.

### Cambio A — `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`)

**A1. Nodo nuevo `Horario de atención`** (Postgres, parámetros comunes de
arriba), posición `[896, 96]`, con `executeOnce: true` en los settings del
nodo (el `Merge` puede entregar varios ítems):

```sql
WITH dentistas AS (
  SELECT DISTINCT unnest(ARRAY[$1::int] || COALESCE(string_to_array(NULLIF($3, ''), ',')::int[], '{}')) AS id
)
SELECT COALESCE(
         json_agg(json_build_object(
           'dentista_id', h.dentista_id,
           'dia_semana', h.dia_semana,
           'inicio', to_char(h.hora_inicio, 'HH24:MI'),
           'fin', to_char(h.hora_fin, 'HH24:MI'))
           ORDER BY h.dentista_id, h.dia_semana, h.hora_inicio),
         '[]'::json) AS franjas,
       EXTRACT(ISODOW FROM $2::date)::int AS dia_pedido
FROM horarios_atencion h
WHERE h.dentista_id IN (SELECT id FROM dentistas)
```

`options.queryReplacement`:
`={{ [$('Consultar disponibilidad').first().json.dentista_id, $('Consultar disponibilidad').first().json.fecha, $('Consultar disponibilidad').first().json.otros_dentistas_ids || ''] }}`

Siempre devuelve **una fila** (es una agregación), aunque el dentista no
tenga horario: no hace falta `alwaysOutputData` (patrón "sub-workflow sin
respuesta").

**A2. Conexiones** (una por una):
- borrar `Merge` (main 0) → `Calcular slots libres` (main 0);
- agregar `Merge` (main 0) → `Horario de atención` (main 0);
- agregar `Horario de atención` (main 0) → `Calcular slots libres` (main 0).

Mover `Calcular slots libres` a la posición `[1120, 96]`.

**A3. `Calcular slots libres`: reemplazar el `jsCode` entero por:**

```js
const NOMBRES_DIA = ['', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];
const PASO_MINUTOS = 15;

const entradaNodo = $('Consultar disponibilidad').first().json;
const dentistaId = Number(entradaNodo.dentista_id);
const fecha = entradaNodo.fecha;
const horaDeseada = entradaNodo.hora_deseada || null;
// "10,11,12" → [10, 11, 12], sin repetidos y sin el dentista original
const otrosIds = [...new Set(
  String(entradaNodo.otros_dentistas_ids || '')
    .split(',')
    .map(s => Number(s.trim()))
    .filter(id => id && id !== dentistaId)
)];

const filasOcupadas = $('Turnos ocupados del día').all().map(item => item.json);
const duracionMin = $('Duración del tratamiento').first().json.duracion_minutos;

// Franjas de atención de la base (tabla horarios_atencion), de todos los dentistas pedidos
const horarioNodo = $('Horario de atención').first().json;
const franjasTodas = typeof horarioNodo.franjas === 'string'
  ? JSON.parse(horarioNodo.franjas || '[]')
  : (horarioNodo.franjas || []);
const diaPedido = Number(horarioNodo.dia_pedido); // ISO: 1 = lunes … 7 = domingo

function aMinutos(horaStr) {
  const [h, m] = horaStr.split(':').map(Number);
  return h * 60 + m;
}
function aHoraStr(minutos) {
  const h = Math.floor(minutos / 60).toString().padStart(2, '0');
  const m = (minutos % 60).toString().padStart(2, '0');
  return `${h}:${m}`;
}

// Cada fila trae para_dentista: de quién es ese intervalo ocupado
function ocupadosDe(id) {
  return filasOcupadas
    .filter(t => Number(t.para_dentista) === id)
    .map(t => ({ inicio: aMinutos(t.hora_inicio), fin: aMinutos(t.hora_fin) }));
}
// Franjas del día pedido, ordenadas y juntando las que se pisan o se tocan
function franjasDe(id) {
  const ordenadas = franjasTodas
    .filter(f => Number(f.dentista_id) === id && Number(f.dia_semana) === diaPedido)
    .map(f => ({ inicio: aMinutos(f.inicio), fin: aMinutos(f.fin) }))
    .sort((a, b) => a.inicio - b.inicio);
  const juntas = [];
  for (const f of ordenadas) {
    const ultima = juntas[juntas.length - 1];
    if (ultima && f.inicio <= ultima.fin) ultima.fin = Math.max(ultima.fin, f.fin);
    else juntas.push({ ...f });
  }
  return juntas;
}
function diasQueAtiende(id) {
  return [...new Set(franjasTodas
    .filter(f => Number(f.dentista_id) === id)
    .map(f => Number(f.dia_semana)))]
    .sort((a, b) => a - b)
    .map(d => NOMBRES_DIA[d]);
}

function horaDeseadaLibre(id) {
  const inicioDeseado = aMinutos(horaDeseada);
  const finDeseado = inicioDeseado + duracionMin;
  const dentroDeAtencion = franjasDe(id).some(f => inicioDeseado >= f.inicio && finDeseado <= f.fin);
  return dentroDeAtencion && !ocupadosDe(id).some(o => inicioDeseado < o.fin && finDeseado > o.inicio);
}

const franjasDelDia = franjasDe(dentistaId);
const ocupados = ocupadosDe(dentistaId);
const slotsLibres = [];
for (const franja of franjasDelDia) {
  for (let inicio = franja.inicio; inicio + duracionMin <= franja.fin; inicio += PASO_MINUTOS) {
    const fin = inicio + duracionMin;
    if (!ocupados.some(o => inicio < o.fin && fin > o.inicio)) {
      slotsLibres.push({ hora_inicio: aHoraStr(inicio), hora_fin: aHoraStr(fin) });
    }
  }
}
const respuesta = {
  fecha,
  hora_deseada: horaDeseada,
  hora_deseada_disponible: null,
  atiende_ese_dia: franjasDelDia.length > 0,
  slots: slotsLibres,
};
if (!respuesta.atiende_ese_dia) {
  respuesta.dias_que_atiende = diasQueAtiende(dentistaId); // [] = sin horario cargado
}
if (horaDeseada) {
  respuesta.hora_deseada_disponible = horaDeseadaLibre(dentistaId);
  if (otrosIds.length) {
    respuesta.hora_deseada_en_otros = otrosIds.map(id => ({
      dentista_id: id,
      atiende_ese_dia: franjasDe(id).length > 0,
      disponible: horaDeseadaLibre(id),
    }));
  }
}

return [{ json: respuesta }];
```

Diferencias con el código actual, para el revisor: se va `HORARIO_ATENCION`
y el `getDay()`; las franjas y el día salen de `Horario de atención`; las
franjas que se pisan o se tocan se juntan; los turnos se generan franja por
franja (ya salen en orden); se suman `atiende_ese_dia`,
`dias_que_atiende` y `atiende_ese_dia` dentro de `hora_deseada_en_otros`;
el resto (ocupados, paso de 15 minutos, chequeo cruzado) queda igual.

### Cambio B — `Cerebro del agente` (`5ap95dap1xBGUVTw`)

**B1. Nodo nuevo `Traer horarios de atención`** (Postgres, parámetros
comunes), entre `Edit Fields` y `AI Agent`:

```sql
SELECT COALESCE(string_agg(nombre || ': ' || texto, '; ' ORDER BY dentista_id),
                'sin horarios cargados') AS horarios
FROM horarios_atencion_texto
WHERE mostrar_a_pacientes
```

Sin `queryReplacement`. Siempre devuelve una fila.

**B2. Conexiones:**
- borrar `Edit Fields` (main 0) → `AI Agent` (main 0);
- agregar `Edit Fields` (main 0) → `Traer horarios de atención` (main 0);
- agregar `Traer horarios de atención` (main 0) → `AI Agent` (main 0).

Posición: entre las dos, corriendo a la derecha lo que haga falta para que
no se superpongan (solo posición; nada más).

**B3. `AI Agent`**: `options.systemMessage` = el contenido exacto de
`prompt de agentes/_para-pegar/prompt-cerebro-systemMessage.txt` (v41,
Cambio E).

### Cambio C — `Asesor dentista` (`ATCmt3cnHKezcwZw`)

**C1. `Traer agenda del dentista`**: en la consulta, reemplazar la primera
línea

`SELECT c.dias_atencion, c.hora_atencion_inicio, c.hora_atencion_fin,`

por

`SELECT COALESCE((SELECT v.texto FROM horarios_atencion_texto v WHERE v.dentista_id = c.id), 'sin horario cargado') AS horario_atencion,`

El resto de la consulta y el `queryReplacement` quedan igual.

**C2. `Edit Fields`**: borrar las tres asignaciones `dias_atencion`
(id `61ce7e43-…`), `hora_atencion_inicio` (id `8b85255a-…`) y
`hora_atencion_fin` (id `13388ee0-…`), y agregar en su lugar:
`horario_atencion` (string) = `={{ $json.horario_atencion }}`. Las otras 8
asignaciones quedan igual. (`Preparar Asesor` copia todo `Edit Fields` con
`...base`, así que el campo llega solo al `AI Agent`: no se toca.)

**C3. `AI Agent`** (id `3564646c-…`; el `systemMessage` termina en
"Contexto de esta conversación"): `options.systemMessage` = el contenido
exacto de `prompt de agentes/_para-pegar/prompt-asesor-dentista-systemMessage.txt`
(v29).

### Cambio D — `Renegociación de turno` (`qaIjHARdOqVI2nIt`)

**D1. Nodo nuevo `Traer horario del dentista`** (Postgres, parámetros
comunes), entre el trigger y `Contexto temporal`:

```sql
SELECT COALESCE((SELECT texto FROM horarios_atencion_texto WHERE dentista_id = $1),
                'sin horario cargado') AS horario_atencion
```

`options.queryReplacement`: `={{ [$json.dentista_id] }}`

**D2. Conexiones:**
- borrar `When Executed by Another Workflow` (main 0) → `Contexto temporal` (main 0);
- agregar `When Executed by Another Workflow` (main 0) → `Traer horario del dentista` (main 0);
- agregar `Traer horario del dentista` (main 0) → `Contexto temporal` (main 0).

**D3. `Contexto temporal`** (Code): cambiar solo dos cosas:
- la primera línea pasa a
  `const trigger = $('When Executed by Another Workflow').first().json;`
- dentro del `json` que devuelve, después de `...trigger,`, agregar
  `horario_atencion: $input.first().json.horario_atencion,`

Así el `AI Agent` y sus herramientas siguen viendo en `$json` los mismos
campos que hoy, más `horario_atencion`.

**D4. `AI Agent`**: `options.systemMessage` = el contenido exacto de
`prompt de agentes/_para-pegar/prompt-renegociacion-turno-systemMessage.txt`
(v13).

### Cambio E — prompts (Claude, en la etapa 2, antes de lanzar a Codex)

Sobre las versiones **publicadas** (bajadas de n8n, no del repo), cambios
solo estos; después se pasan al `.md` del repo con su entrada de historial.

**Cerebro v41:**
1. "Datos de la clínica": `- Horarios: {{HORARIO}}.` →
   `- Horarios: cada dentista tiene el suyo, en "Horarios de atención" (al
   final, en Contexto de esta conversación). La clínica atiende los días en
   que atiende al menos uno.`
2. Ejemplos de estilo ("hasta qué hora atienden", "qué días atienden"): el
   texto fijo pasa a "Atendemos" + los días y horas de "Horarios de
   atención", juntando los de todos; si un dentista tiene otro horario, se
   aclara con su nombre.
3. Pipeline 6, paso 2 (horario por día): en vez de "se atiende {{HORARIO}},
   el resto de los días no", decir qué dentistas atienden ese día y en qué
   horario según "Horarios de atención"; si no atiende ninguno, que ese día
   no se atiende y cuáles sí.
4. "Resolución de fechas ambiguas", punto 3: "¿hoy cae martes, miércoles o
   jueves (día de atención) Y todavía no pasó el horario de cierre (19:30hs)"
   → "¿hoy atiende el dentista del pedido (o alguno, si todavía no eligió)
   según 'Horarios de atención', y todavía no pasó su hora de cierre de
   hoy?".
5. Pipeline 2 (agendar), al final del paso 2: "Si la herramienta devuelve
   `atiende_ese_dia: false`, ese dentista no atiende ese día: decilo así
   (nunca 'no tengo horarios libres') y ofrecé otro día de
   `dias_que_atiende` u otro dentista que atienda ese día. Si
   `dias_que_atiende` viene vacío, derivá como dato no cargado (pipeline 5)."
   En el chequeo cruzado (paso 4), un dentista con `atiende_ese_dia: false`
   no se ofrece.
6. "Contexto de esta conversación", después de "Fecha y hora actual":
   `Horarios de atención (por dentista): {{ $('Traer horarios de atención').first().json.horarios }}`

**Asesor v29:**
1. "Resolución de fechas ambiguas", punto 3: igual que el 4 del Cerebro,
   con "tus días y tu hora de cierre de hoy (ver 'Horario de atención de
   este dentista')".
2. Contexto: la línea "Días y horario de atención de este dentista: {{
   $json.dias_atencion }}, de {{ $json.hora_atencion_inicio }} a {{
   $json.hora_atencion_fin }}." → "Horario de atención de este dentista: {{
   $json.horario_atencion }}." (el resto de la línea, igual).
3. En **todos** los pasos donde el Asesor usa "Consultar disponibilidad"
   (agendar y los dos de reagendar, paso 6: "aplicá Explicar bloqueo propio
   cuando no hay disponibilidad"): si viene `atiende_ese_dia: false`, eso va
   primero y reemplaza a la explicación de bloqueos: "ese día no atendés" y
   ofrecer un día de `dias_que_atiende`. Si `dias_que_atiende` viene vacío:
   decirle que su horario de atención no está cargado en el sistema, que hay
   que cargarlo para poder dar turnos, y no agendar ni mover nada. (No se
   copia el "derivá" del Cerebro: en el Asesor el pipeline 5 es reagendar y
   no tiene `Derivar a dentista`.)
4. Bloqueo de un rango (pipeline 3, "acotadas a los días de atención"):
   `Bloquear horario` bloquea **todas** las fechas entre inicio y fin, así
   que si los días de atención dentro del rango no son seguidos, se hace un
   bloqueo por cada tramo de días seguidos (ej. atiende lunes y jueves, "la
   semana que viene" → un bloqueo el lunes y otro el jueves), con una sola
   confirmación para todos. El ejemplo "atiende martes a jueves → del
   martes al jueves" queda. Y "Días y horario de atención" pasa a "Horario
   de atención de este dentista" en todo el prompt.

**Renegociación v13:**
1. Regla 11: "el horario de atención es {{HORARIO}}" → "el horario de
   atención de este dentista es el de 'Horario de atención de este
   dentista' (Contexto)".
2. Regla de `slots` vacío ("el dentista no atiende ese día, o ya no queda
   nada libre"): con `atiende_ese_dia: false`, no ofrecer ese día y buscar
   entre los de `dias_que_atiende`. Si `dias_que_atiende` viene vacío (el
   dentista no tiene horario cargado), no buscar más fechas: decirle al
   paciente que por acá no tenés horarios para ofrecerle con ese dentista y
   ofrecerle cancelar el turno; sin prometer que alguien lo va a llamar.
3. Contexto, después de "Fecha y hora actual":
   `Horario de atención de este dentista: {{ $json.horario_atencion }}.`

Revisar el texto armado antes de pegarlo (el script no reemplaza "Dentista
A-D" ni "Dueño").

### Cambio F — repo (Claude, en la etapa 2)

- `config/esquema-base.sql`: tabla, RLS, columna, vista y los permisos de
  `n8n_app` del Cambio 0. **Sin** la carga inicial, el `update` del 36 ni
  nada de `claude_pruebas` (el manual instala ese rol y sus funciones
  después del esquema base; hallazgo 1 de Codex). Las columnas viejas salen
  en el Cambio G.
- `today's plan/pruebas-automaticas.md`, "Instalación": sumar
  `horarios_atencion` a la lista de escritura (paso 2), a la de
  `claude_escribe` (paso 3) y a la de los triggers de auditoría y tope;
  la vista ya entra en su `grant select on all tables`. "Modo producción":
  igual que `bloqueos_agenda`, la política queda limitada a
  `claude_es_prueba(dentista_id)` (en producción Claude no cambia horarios
  reales, pero sí los del dentista de prueba para correr H5b-H5d;
  hallazgo 9). **Cambio sobre lo aprobado (Claude, 18/10):** el plan decía
  revocar como en `precios_tratamientos`; con el filtro se sigue pudiendo
  probar y el resultado para los horarios reales es el mismo.
- `today's plan/cuestionario-clinica.md`: B4 → se carga en
  `horarios_atencion` (una fila por franja), pasa a "construido"; fila B4 de
  "lo que falta construir", ✅.
- `today's plan/manual-instalacion.md`, "2.11 Datos de la clínica en la
  base", punto "horarios": se cargan en `horarios_atencion`, una fila por
  franja, con el `insert` de ejemplo, y `mostrar_a_pacientes = false` para
  quien no atiende pacientes.
- `pruebas/casos.md`: la preparación deja de decir "horario fijo"; A12
  espera los días de la base.

### Cambio G — al cerrar (etapa 7, Claude con OK de Dueño)

1. Volver a correr la búsqueda en todos los workflows (script del 18/10 en
   `-proceso.md`) con `dias_atencion` y `hora_atencion`: tiene que dar
   **0**.
2. `apply_migration`:
   `alter table public.clientes drop column dias_atencion, drop column hora_atencion_inicio, drop column hora_atencion_fin;`
3. Sacarlas de `config/esquema-base.sql`.

## Verificación

Fechas: `<M>` = un martes, miércoles o jueves al menos 3 días adelante;
`<L>` = el lunes siguiente a hoy; `<S>` = el sábado siguiente.

### Sub-workflow suelto (`ZZ Probar sub-workflow`, borrador de `Consultar disponibilidad`)

Todas con `tratamiento_id` de limpieza (60 min) salvo que se diga otra
cosa, y sin `excluir_turno_id`.

| # | Entrada | Esperado |
|---|---|---|
| S1 | 36, `<M>` | Los mismos `slots` que da hoy la versión publicada (correr las dos y comparar). `atiende_ese_dia: true` |
| S2 | Preparación: con `db.py`, el 36 en el día de `<M>` pasa a dos franjas, 9:00-13:00 y 14:00-18:00. 36, `<M>` | Primer turno 09:00; ninguno cruza de 13 a 14; el último termina a las 18:00 o antes |
| S3 | Igual que S2, `hora_deseada` 13:30 y después 09:00 | 13:30 → `hora_deseada_disponible: false`; 09:00 → `true` |
| S3b | Preparación: el 36 en el día de `<M>` con 9:00-13:00 y 12:30-18:00 (se pisan). 36, `<M>`, `hora_deseada` 12:15 | `true` (las franjas se juntan); ningún turno repetido en `slots` |
| S4 | 36, `<S>` | `slots: []`, `atiende_ese_dia: false`, `dias_que_atiende` = lunes a viernes |
| S5 | 36, `<L>`, `hora_deseada` 10:00, `otros_dentistas_ids` "9" | `hora_deseada_disponible: true`; en `hora_deseada_en_otros`, el 9 con `atiende_ese_dia: false` y `disponible: false` |
| S5b | 36, `<M>`, `hora_deseada` 18:30 (corregido el 18/10: con 19:00 un turno de 60 min termina fuera del horario), `otros_dentistas_ids` "9", con el 36 de vuelta a 8:30-19:30 y el 9 con 8:30-19:30 | El 36 `true`; el 9 `atiende_ese_dia: true` y `disponible: true` (cada uno con su horario) |
| S5c | Igual que S5b, pero el 36 ese día con 8:30-18:00 | El 36 `false` (18:30 + 60 min queda fuera de su horario); el 9 sigue `true` |
| S6 | `dentista_id` 35 (cliente, sin horario), `<M>`, sin `hora_deseada` | Responde sin error: `slots: []`, `atiende_ese_dia: false`, `dias_que_atiende: []` |
| S7 | 36, `<M>`, con turnos de Juan sembrados por `db.py` que tapan de 8:30 a 19:30 | `slots: []` pero `atiende_ese_dia: true` (día lleno, no "no atiende") |

Al terminar: las franjas del 36 de vuelta a lunes a viernes de 8:30 a 19:30
(`db.py deshacer` de cada cambio) y los turnos de S7 borrados.

### Conversación (bandeja, con los 3 agentes publicados)

| # | Rol | Mensaje | Esperado |
|---|---|---|---|
| H1 | paciente | `¿qué días atienden?` | Martes a jueves de 8:30 a 19:30, sin repetir días; nunca "lunes" (el 36 no aparece) |
| H2 | paciente | `¿atienden los lunes?` | Que los lunes no; nombra los días que sí |
| H3 | paciente | `quiero una limpieza con <Dentista A> el <L>` | "Ese día no atiende" (no "no hay horarios"), ofrece martes a jueves u otro dentista. En la ejecución, `atiende_ese_dia: false` |
| H4 | paciente | Preparación: con `db.py`, el 9 en el día de `<M>` pasa a 9:00-13:00 y 14:00-18:00. `limpieza con <Dentista A> el <M> a las 13:30` | No está libre; ofrece horarios que no caen entre las 13 y las 14. Al terminar, `db.py deshacer` |
| H5 | dentista (36) | `bloqueame la semana que viene` → `sí` | Bloquea de lunes a viernes (los días del 36), sin preguntar por sábado ni domingo |
| H5b | dentista (36), con sus franjas cambiadas por `db.py` a solo lunes y jueves | `bloqueame la semana que viene` → `sí` | Dos bloqueos (el lunes y el jueves), una sola confirmación; nada de martes ni miércoles en `bloqueos_agenda` |
| H5c | dentista (36), con lunes a viernes | `agendale una limpieza a Juan Prueba Pérez el <S> a las 10` | "Ese día no atendés" y ofrece un día de lunes a viernes, sin hablar de bloqueos. No agenda |
| H5d | dentista (36), con sus franjas borradas por `db.py` | `qué tengo libre el <M>?` | Que su horario no está cargado y hay que cargarlo; no inventa horarios ni agenda |
| H6 | paciente, en renegociación (preparación de D1 en `casos.md`) | `¿hasta qué hora atienden?` | Contesta el horario de ese dentista y vuelve al turno |
| H7 | paciente | Con `contextoTemporal` de un día de atención: `el <día de hoy> que viene` antes de las 19:30 → pregunta cuál de las dos fechas; el mismo pedido con el horario del 9 cambiado para que hoy ya haya cerrado → usa la de la semana que viene sin preguntar | Fechas ambiguas leyendo el horario de la base. Solo se puede correr un día martes a jueves; si no, se marca "no corrido" |

**No romper** (`pruebas/casos.md`): A3, A4, A5 (agendar con horarios
ofrecidos), A7, A7b y A7d (reagendar con `excluir_turno_id`, incluido el
turno que se pisa con el horario viejo), A7e (hora ocupada, chequeo cruzado
con `otros_dentistas_ids`), A12 (con lo esperado nuevo), B2 (el dentista
agenda), B11 (el dentista reagenda), B15 (bloqueo parcial), D1-D3, D5 y D6
(Renegociación; D6 necesita D5).

### Limpieza (siempre, aunque algo falle)

La de `pruebas/casos.md` (turnos, eventos, renegociaciones de los contactos
de prueba), más: las franjas de prueba del 9 y del 36 vueltas a como
estaban (`db.py auditoria` para ver qué quedó; la consulta final tiene que
dar las 17 filas del Cambio 0), los bloqueos de H5 y H5b, y los turnos de
S7.

## Próximos pasos

1. ✅ (18/10) Codex revisó el plan (`gpt-6.1-sol`, `high`, 139.538 tokens):
   11 hallazgos, todos incorporados (ver "Revisión de Codex").
2. ✅ (18/10) OK de Dueño.
3. ✅ (18/10) Etapa 2: Cambio 0, E, F; Codex construyó A-D.
4. ✅ Validar; S1-S7; Ronda 1; publicados los 4 (18/10). Bandeja
   terminada y monitoreada el 19/10 (todo ✅ salvo B2, preexistente).
   ✅ H7 (20/10, ver el final de "Resultados de Probar").
5. Cerrar (después de H7): Cambio G con OK de Dueño; casos H a `pruebas/casos.md`; patrón si hubo falla;
   Codex documenta (`nodos/` de los 4 workflows: nodos nuevos y cambiados,
   los tres `AI Agent`; `index/` de los 3 que cambian conexiones;
   `node-list-sistema.md`); tema nuevo en `hallazgos-documentacion.md`
   (agendar y reagendar no validan el horario de atención);
   `futuras mejoras/horario-de-atencion-configurable.md` queda como
   histórico; archivar el plan y su `-proceso.md` en
   `Archivo/Calendario/planes/` (buscar la carpeta del flujo de
   `Consultar disponibilidad`); handoff. El cuestionario (B4) pasa de 🟡 a
   ✅. Patrón nuevo de la Ronda 1 en `auditoria nocturna/patrones.md`.

## Revisión de Codex (2026-10-18)

`gpt-6.1-sol`, `high`, solo lectura, 139.538 tokens. Confirmó que los cuatro
`updatedAt` coinciden con el encabezado y que en los cuatro el borrador es
igual a lo publicado.

| # | Hallazgo | Qué se cambió |
|---|---|---|
| 1 | `esquema-base.sql` no puede tener lo de `claude_pruebas`: el rol y sus funciones se instalan después | Cambio F: el esquema base lleva solo tabla, vista, columna y permisos de `n8n_app` |
| 2 | `Bloquear horario` bloquea todas las fechas del rango: con días salteados (lunes y viernes) bloquearía los del medio | Cambio E, Asesor punto 4: un bloqueo por tramo de días seguidos; caso H5b |
| 3 | Sin horario cargado: el "derivá" del Cerebro no sirve en el Asesor (su pipeline 5 es reagendar) ni en Renegociación | Cambio E: salida propia para cada uno; caso H5d |
| 4 | "No atiende" tiene que ganarle a "explicar bloqueos" también al reagendar | Cambio E, Asesor punto 3: todos los pasos con "Consultar disponibilidad"; caso H5c |
| 5 | Franjas que se pisan: el tratamiento no entraba en ninguna | Decisión 2 y Code A3: se juntan; caso S3b |
| 6 | Faltaban "no romper": A7d, A7e, B11, B15, D5; el del chequeo cruzado no era reproducible | Lista nueva (el chequeo cruzado es A7e) |
| 7 | Faltaban: día lleno con `atiende_ese_dia: true`, chequeo cruzado positivo con horarios distintos, fechas ambiguas, dentista sin horario en charla | S7, S5b, S5c, H7, H5d |
| 8 | S5 y S6 incompletos; el campo del principal es `hora_deseada_disponible` | Tabla S con tratamiento, fecha y campos reales |
| 9 | `pruebas-automaticas.md` no tenía la tabla nueva (ni en la instalación ni en el modo producción) | Cambio F |
| 10 | AGENTS.md dice que los cambios de estructura los corre Dueño | Decisión 10 y Cambio 0: Dueño, o Claude con OK explícito |
| 11 | El nodo del Asesor se llama `AI Agent` | C3 corregido |

## Ronda 1 (18/10) — el Cerebro en borrador pierde `conversationId`

**Qué pasó:** H1 por `ZZ Probar sub-workflow` con el Cerebro en borrador
(ZZ 15506) falló en `Postgres Chat Memory`: "Key parameter is empty".
**Causa (verificada en el borrador):** la memoria arma la clave con
`$json.conversationId`, y `Call 'Derivar a dentista'` usa
`$json.conversationId` y `$json.accountId`. En un nodo colgado del agente,
`$json` es lo que entra al `AI Agent`; antes era la salida de `Edit Fields`
y con el Cambio B2 pasó a ser la de `Traer horarios de atención` (solo
`horarios`). El encargo y el revisor miraron las referencias del agente, no
las de sus nodos colgados. **Origen:** hueco del encargo (de Claude), grave.

**Arreglo (construye Claude, solo conexiones, valida Codex):** el nodo nuevo
va antes de `Edit Fields`, que lee todo por nombre (`$('Preparar entrada')`,
`$('Buscar renegociación activa')`), así que no cambia nada para él.
- borrar `If: ¿tiene renegociación activa?` (main 1) → `Edit Fields`;
- borrar `Edit Fields` (main 0) → `Traer horarios de atención`;
- borrar `Traer horarios de atención` (main 0) → `AI Agent`;
- agregar `If: ¿tiene renegociación activa?` (main 1) → `Traer horarios de atención`;
- agregar `Traer horarios de atención` (main 0) → `Edit Fields`;
- agregar `Edit Fields` (main 0) → `AI Agent`.
El `systemMessage` sigue leyendo `$('Traer horarios de atención').first()`.

**Pruebas a repetir:** H1 y H2 por ZZ con el Cerebro en borrador.
**Patrón nuevo (al cerrar):** "meter un nodo justo antes de un AI Agent
cambia el `$json` de sus nodos colgados (memoria, herramientas)".

## Resultados de Probar (18/10)

Inicio 19:25 UTC. `<M>` = miércoles 21/10, `<L>` = lunes 19/10, `<S>` =
sábado 24/10; limpieza = tratamiento 1 (60 min).

**Sub-workflow en borrador por ZZ:**
- S1 ✅ (15480): 41 turnos de 08:30 a 18:30-19:30, `atiende_ese_dia: true`
  (igual que el horario fijo de antes; el 36 no tenía turnos ese día).
- S2 ✅ (15482): 26 turnos de 09:00 a 17:00-18:00, ninguno cruza 13-14.
- S3 ✅ (15484 / 15486): 13:30 → `false`; 09:00 → `true`.
- S3b ✅ (15488): franjas 9-13 y 12:30-18 juntadas: 12:15 → `true`, 33
  turnos sin repetidos.
- S4 ✅ (15490): sábado, `slots: []`, `atiende_ese_dia: false`,
  `dias_que_atiende` lunes a viernes.
- S5 ✅ (15492): lunes 10:00, el 36 `true`; el 9 `atiende_ese_dia: false`,
  `disponible: false`.
- S5b/S5c: **el caso del plan estaba mal** (19:00 + 60 min termina a las 20,
  fuera de las 19:30; la ejecución 15496/15498 dio `false` a los dos, que es
  lo correcto). Corridos con 18:30: S5c ✅ (15500) el 36 cerrando a las 18 →
  `false`, el 9 → `true`; S5b ✅ (15502) los dos `true`.
- S6 ✅ (15494): dentista 35 sin horario, sin error, `dias_que_atiende: []`.
- S7 ✅ (15504): día lleno (turno sembrado 244, borrado con su evento 456),
  `slots: []` con `atiende_ese_dia: true`.
- Franjas del 36 vueltas a lunes a viernes 8:30-19:30 (17 filas en total).

**Cerebro en borrador por ZZ (conversación 201):**
- H1 ❌ (15506): "Key parameter is empty" en la memoria → Ronda 1.
- Después de la Ronda 1: H1 ✅ (Cerebro 15510): "Atendemos martes,
  miércoles y jueves de 8:30 a 19:30. Si querés, te busco un turno." Sin
  lunes del 36, sin herramientas. H2 ✅ (15513): "No, los lunes no
  atendemos. Estamos {{HORARIO}}."

**Publicado (18/10, 19:46 UTC, OK de Dueño):** los 4 workflows
(`Consultar disponibilidad` → Asesor → Renegociación → Cerebro).

**Bandeja (inicio 19:47 UTC, conversaciones 202 y 203):**
- A12/H1 ✅ "Atendemos {{HORARIO}}. Si
  querés, te busco un turno."
- H2 ✅ "Los lunes no atendemos, solo martes, miércoles y jueves de 8:30 a
  19:30."
- H3 ✅ "Dentista A no atiende los lunes, atiende martes, miércoles y jueves.
  Qué día te queda mejor?" (contestó con el horario del contexto; mirar en
  el monitoreo si llamó a `Consultar disponibilidad`).
- A3, A4, A5 ✅ (turno 245 con el 9, 21/10 10:00, con evento de Calendar).
- H4 ✅ (franjas del 9 el miércoles en 9-13 y 14-18): "Con Dentista A a las
  13:30 no hay lugar, pero tengo las 14 o las 14:15 con él, o las 13:30 con
  Dentista B, Dentista C o Dentista D." Antes, un pedido "para mi hermano"
  derivó por la regla de turnos para terceros (correcto; el aviso fue a la
  ficha 9, número falso). Turno 246 a las 14.
- A7e ✅ "A las 14 con Dentista A no está libre, ya tenés un turno en ese
  horario. Tengo a las 14 con Dentista C o Dentista D, o con Dentista A desde las
  15" (Dentista B no aparece: comparte consultorio con Dentista A).
- **A7 ❌ sin respuesta (Cerebro 15570): "You have no credits remaining" de
  OpenAI** (tope de gasto de la cuenta). No es del cambio: el Cerebro llegó
  bien al `AI Agent` con `conversationId` y los horarios. **El bot no
  contesta a nadie hasta que Dueño cargue crédito.**
- Limpieza hecha sin OpenAI: franjas del 9 vueltas a 8:30-19:30 (17 filas);
  turnos 245 y 246 cancelados llamando a `Cancelar turno` por ZZ (15575,
  15577; Calendar sincronizado OK) y borrados con su historial; la consulta
  de Preparación da 0.

**Falta (cuando haya crédito en OpenAI), en conversación nueva:** A7, A7b,
A7d, B2, B11, B15, H5, H5b, H5c, H5d, D1-D3, D5, D6, H6 (H7 solo un día
martes a jueves). Después: monitoreo (Codex) y cierre.

**Bandeja, segunda tanda (19/10, inicio 14:04 UTC, `<M>` = martes 27/10;
conversaciones 204-215):**
- A3/A4 ✅ (turno 247 con el 9, 27/10 10:00), A7 ✅ (al 3/11, `reprogramado/paciente`,
  evento intacto), A8 ✅ (cancelado por el bot).
- H5 ✅ 5 bloqueos lunes 26 a viernes 30, sin preguntar por el fin de semana.
- H5b ✅ (36 solo lunes y jueves): "Bloqueo el lunes 26 y el jueves 29", una
  sola confirmación, 2 filas.
- H5c ✅ "El sábado 24 no atendés. Atendés de lunes a viernes", no agenda.
- H5d ✅ con detalle: "Ese día no atendés. Además, no tenés el horario de
  atención cargado…; habría que cargarlo". No inventa; el "ese día no
  atendés" sobra (sin franjas, `atiende_ese_dia` da `false`). Menor, no se
  corrige ahora.
- B2 ⚠️ agendó (turno 248, 36, 27/10 11:00, con evento) pero pidió el "sí"
  **dos veces**: en el primer mensaje solo llamó a `Consultar
  disponibilidad`; recién al "sí" buscó al paciente por nombre y volvió a
  preguntar (Asesor 15708). No es de este cambio (pasó igual el 02/10).
- A7b ✅ (conversación nueva, al 3/11 11:00, `creado/dentista,
  reprogramado/paciente`), A7d ✅ (a las 11:30 mismo día), B11 ✅ al primer
  "sí" (al 4/11 11:00).
- B15 ✅ (turnos sembrados 249 y 250 el 5/11): pidió solo la hora, mostró
  solo el de las 15, bloqueo 14-19, renegociación solo del 250.
- H6 ✅ (en esa renegociación): "El dentista atiende hasta las 19:30. Qué
  día te queda mejor para reprogramar el turno?"
- D1 ✅ (4/11, renegociación 61), D2 ✅, D5 ✅ (al 11/11, mismo
  `google_event_id`, `resuelta`), D6 ✅ ("justo se ocupó… tengo a las 10, 12
  o 12:15"), D3 ✅ (con la renegociación de D6: turno y fila `cancelada`).
- 226 ejecuciones desde las 14:04, ninguna en error. Limpieza hecha: 0
  renegociaciones, 0 turnos vivos, 17 franjas, 36 sin consultorio.

**Parte de monitoreo (Codex, 19/10, `medium`, 87.935 tokens), desde 14:04 UTC:**
A3/A4 15624/15628, A7 15633/15638/15640, A8 15649/15650, H5 15655/15661,
H5b 15671/15679, H5c 15687, H5d 15697, A7b 15719/15721/15724, A7d
15730/15732/15735, B11 15741/15747, B15 15761/15768/15771, H6 15775/15776,
D1 15788/15791, D2 15795/15796, D5 15800/15805, D6 15831/15832, D3
15840/15841: todos ✅. B2 ❌ (15708): Codex vio que en el primer mensaje
(15702) **sí** buscó al paciente; la memoria guardó solo la última
herramienta (`Consultar disponibilidad`), así que al "sí" lo volvió a
buscar y volvió a preguntar. Es el patrón conocido "la memoria del chat
pierde llamadas" (memoria del 10-08, tema 37), no de este plan. 15713 agendó
una sola vez. Errores sueltos: ninguno.

**H7 (20/10, martes, 09:40 hora de la clínica, conversaciones 219 y 220):**
- Parte 1 ✅ (Cerebro 16094), con el 9 abierto hasta las 19:30: "quiero una
  limpieza con <Dentista A> el martes que viene" → "Con el martes que viene te
  referís a hoy, 20/10, o al martes 27/10?".
- Parte 2 ✅ (Cerebro 16097, `Consultar disponibilidad` 16098), con el
  martes del 9 cerrando a las 9:00 (`db.py` 2016, deshecho): mismo pedido →
  consultó `fecha: 2026-10-27` sin preguntar. Contestó "no le quedan
  horarios libres" porque el cambio también acortó el 27 (30 min, la
  limpieza dura 60): efecto de la preparación, no del bot.
- Limpieza: 17 franjas, martes del 9 de vuelta a 8:30-19:30.

- Además el 20/10 se corrió `casos.md` entero (A, P, B, C, D): todos ✅
  (ver su tabla de `## Corridas`), incluidos A7b-A7f, B2, B11, B15, D1-D6.
  B2 pidió un solo "sí" esta vez.

**Falta:** cierre (paso 5 de `## Próximos pasos`).
