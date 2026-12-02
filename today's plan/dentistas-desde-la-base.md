> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 2. Construir en dos tandas (Dueño, 15/11): tanda 1 = cambios 0-7 (base + `Consultar disponibilidad` + `Agendar turno`) **construida, validada y probada sin crédito (T1-T6), sin publicar**; tanda 2 = cambios 8-10 (Cerebro), después de que la prueba general publique el Cerebro v45+v46
> - [x] 1 Planificar (OK Dueño 2026-11-15; revisión de Codex incorporada)
> - [x] 2 Construir (tanda 1 15/11, tanda 2 02/12) · [x] 3 Validar (vuelta 1, 02/12) · [ ] 4 Probar (Tanda 1 ✅ 02/12, inicio 13:49 UTC: T0, T0b, T7, N1-N5, N7, N8 ✅; N6 y la regresión entera a la corrida final, que es lo que habilita el cierre) · [ ] 5 Monitorear (parte de la Tanda 1 ✅, Codex 02/12)
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Cerebro del agente` (`5ap95dap1xBGUVTw`, updatedAt al planificar: 2026-11-12T03:39:04.768Z, borrador ≠ publicado: v45+v46 en borrador) · `Consultar disponibilidad` (`O0HPAy2gzbT3uveh`, 2026-11-01T18:33:56.532Z, borrador = publicado) · `Agendar turno` (`mzjO31ZGj9opz0d4`, 2026-11-01T18:33:59.603Z, borrador = publicado)
> **Base:** migración nueva `0004` (tabla `dentistas_tratamientos` + columna `clientes.especialidad`).
> **Tanda 1 (15/11):** cambio 0 ✅ aplicado con OK de Dueño (0004 con hash `75854e7c…`; de paso se registró la 0003, que faltaba en `esquema_migraciones`; permisos de `claude_pruebas`; 43 filas después de sacar los conductos a Dentista A y B; `db.py deshacer` probado). `n8n_app` recibe además insert/update/delete por los privilegios por defecto de la base, igual que el resto de las tablas: los workflows solo leen. Cambios 1-7: construidos por Codex (sin decisiones fuera del encargo), validados (n8n-mcp sin errores; revisor Sonnet: "Coincide", vuelta 1) y probados en el borrador con T1-T6 ✅ (ver `## Verificación`); respaldo de después en `respaldos-n8n/*-2026-11-15-0241.json`; **no se publican** hasta después de la prueba general (si la prueba toca `Agendar turno`, mirar primero este borrador; respaldo de antes en `respaldos-n8n/*-2026-11-15-0217.json`).
> **Tanda 2 (Cerebro, 8-10):** no se construye hasta que se publique el Cerebro v45+v46. **Desde el 01/12 (Dueño) esa publicación no espera a la prueba general:** se publica con OK y un humo de 2 mensajes (Tanda 0) y v45+v46+v47 se prueban juntas después (Tanda 1, ~35 mensajes: incluye N1-N5, N7 y N8 de este plan). Orden en `pruebas/orden-prueba-general.md`, `## 00`. Hasta que se publique, el borrador del Cerebro está ocupado.
> **Tanda 2 en curso (02/12, Opus, OK de Dueño para construir y publicar los 3):** Cerebro v45+v46b publicado en la Tanda 0 (`a10fc24d…`). Textos de los cambios 9 y 10 (con 10d) armados por Claude con un script sobre el respaldo `respaldos-n8n/5ap95dap1xBGUVTw-2026-12-02-0941.json` (cada reemplazo exige una sola coincidencia; los tramos del `systemMessage` quedan iguales a `armar-prompt.py` sobre `prompt-cerebro.md` v47). **T0 ✅ y T0b ✅** (node, fuera de n8n: con los datos de hoy solo cambia la columna "Especialidad" y, en pt-BR, el nombre del tratamiento en castellano; (a)-(d) como se esperaba). Codex cargó 8-10 en el borrador (una sola `update_workflow`, sin decisiones fuera del encargo; updatedAt `2026-12-02T13:08:31.849Z`, respaldo `-2026-12-02-1310.json`; Claude verificó igualdad exacta de los tres textos y que no cambió ningún otro nodo). **Validar ✅ vuelta 1** (revisor Sonnet: "Coincide"; sin patrones repetidos). **Publicados con OK de Dueño (02/12):** `Consultar disponibilidad` (`8add1694…`) → `Agendar turno` (`07e11a8b…`) → **T7 ✅** (ZZ 22760 → `Reagendar turno` 22761: `no_hace_tratamiento`, turno sembrado 403 igual, sin turno nuevo; limpiado) → Cerebro v47 (`5ba49cee…`; vuelta atrás: `restore_workflow_version` a `a10fc24d…`). Tanda 1 con OpenAI: inicio 13:49 UTC. Fuera del encargo, a mirar aparte: `AI Agent(reintento)` tiene su propio `systemMessage`, viejo (sin regla 5 ni precios) y con los dentistas de conducto escritos a mano.

# Dentistas desde la base (tema 11)

## Contexto

Hoy, sumar un dentista obliga a cambiar el prompt del Cerebro. Los workflows
ya buscan a los dentistas en la base (`clientes` con `rol = 'dentista'`), pero
el Cerebro los tiene escritos a mano en 4 lugares:

1. Nodo `Preparar entrada`, objeto `I18N`, textos `datos` (la línea
   "Dentistas:") y `tablas` (la tabla de `dentista_id` y la de restricciones),
   en las dos copias, `es-AR` y `pt-BR`.
2. `systemMessage` del `AI Agent`, pipeline 2 paso 1: "para la mayoría de los
   tratamientos son los 4, para conductos son solo Dentista C y Dentista D".
3. `systemMessage`, pipeline 6 paso 5: la lista de nombres y quién hace
   conductos.
4. La copia de referencia `prompt de agentes/cerebro/prompt-cerebro.md`.

Por eso hoy cada alta es un cambio de prompt (tamaño M), con prueba con
crédito de OpenAI y publicación (`manual-instalacion.md`, 3.1, paso 7).

**Objetivo (Dueño, 14/11):** que el Cerebro lea la lista de dentistas desde
la base. Ejemplo: hoy, sumar a "Dentista E" es tocar el prompt, probarlo con
crédito y publicarlo. Con este cambio son unas filas en la base (su ficha,
qué tratamientos hace, sus horarios) y se prende `mostrar_a_pacientes`.

**Freno en las herramientas (Dueño, 15/11):** además, `Consultar
disponibilidad` y `Agendar turno` rechazan a un dentista que no hace el
tratamiento pedido, como ya hacen con la obra social. Así un error del modelo
no termina en un turno mal dado.

Va con el plan de la baja de un dentista (tema 11 b, plan aparte, todavía sin
escribir): el corte de acceso y los turnos futuros no entran acá.

## Alcance

**Incluido:**
- Base: tabla `dentistas_tratamientos` (qué tratamiento hace cada dentista) y
  columna `clientes.especialidad`, en la migración `0004`. La carga de los
  datos de esta clínica (quién no hace conductos) se hace aparte, con `db.py`.
- Cerebro: nodo nuevo `Traer dentistas`; `Preparar entrada` arma la línea
  "Dentistas:", la tabla de dentistas (con especialidad) y la de
  restricciones desde la base, en los dos idiomas; el `systemMessage` (v47)
  deja de nombrar dentistas en los pipelines 2 y 6 y aprende los dos motivos
  nuevos del freno.
- `Consultar disponibilidad`: nodo nuevo `Quién hace el tratamiento`; `Calcular
  slots libres` saca del chequeo cruzado a quien no hace el tratamiento y
  avisa si el dentista pedido no lo hace.
- `Agendar turno`: nodo nuevo `¿Hace el tratamiento?` + If + respuesta de
  rechazo, antes de `Revalidar slot libre`. `Reagendar turno` con otro
  dentista pasa por `Agendar turno`, así que queda cubierto sin tocarlo.
- Al cerrar: manual 3.1 sin cambio de prompt, cuestionario B5/B6, esquema
  base, permisos de `claude_pruebas`, casos nuevos.

**Explícitamente fuera:**
- La baja de un dentista (tema 11 b): plan aparte.
- La tabla de **tratamientos** del prompt (nombres, ids y duración) sigue
  escrita en `Preparar entrada`. Sumar un dentista no la toca; sumar un
  tratamiento sí. Es el candidato siguiente si hace falta (los nombres en
  portugués no están en la base).
- Los ejemplos de estilo que nombran a "Dentista A" y "Dentista B" (`capa`
  pt-BR y algunos pasos del prompt). Son ilustraciones y no traban un alta;
  sí importan en la baja, por eso van al plan (b).
- `AI Agent(reintento)`: cadena desconectada que nunca corre; no se toca.
- `Agendar turno (dentista)` (lo usa el Asesor): el dentista agenda a sus
  pacientes y sabe qué hace; sin freno.
- `armar-prompt.py`: no hace falta cambiarlo. El aviso de "Dentista E" en el
  manual pasa a valer solo para los ejemplos.
- Que el alta la haga el bot o el panel web: esto lo deja preparado, nada más.

## Decisiones (con el porqué)

### 1. Tabla de lo que **hace** cada dentista, no de lo que no hace

`dentistas_tratamientos (dentista_id, tratamiento_id)`, una fila por cada
tratamiento que el dentista hace. La migración la llena con "todos hacen
todo" para los dentistas que ya existen; las excepciones de cada clínica se
cargan después, como dato.

**Por qué:** si se olvida una carga, falla del lado seguro. Un dentista sin
filas no recibe turnos de ningún tratamiento (se nota en la verificación del
alta), en vez de recibir uno que no hace (se nota cuando el paciente ya
llegó). Es lo que proponía el tema 11 ("qué tratamiento hace cada dentista").
Costo: un dentista nuevo son ~9 filas, que salen con un solo `insert …
select` (está en el encargo).

### 2. Especialidad: columna nueva, sin texto por defecto en la base

`clientes.especialidad text` (vacía permitida). Si está vacía, el texto dice
"Odontología general" (en portugués, "Clínica geral").

**Por qué:** el tema 11 pide id, especialidad y tratamientos. El cuestionario
ya pregunta la especialidad (B5) y hoy no hay dónde guardarla. El valor por
defecto queda en el texto de cada idioma, no en la base, porque es una
palabra en un idioma. Repite lo que el prompt ya dice hoy ("todos hacen
odontología general").

### 3. Los datos entran por `Preparar entrada`, en el mismo lugar del prompt

Un nodo Postgres nuevo, `Traer dentistas`, entre `Traer historial de
conversacion` y `Preparar entrada`. Devuelve una sola fila con tres listas
(dentistas visibles, tratamientos, quién hace qué). `Preparar entrada`
arma los textos y los pone donde hoy están escritos (`L.datos` y `L.tablas`),
reemplazando tres marcadores (`@@NOMBRES_DENTISTAS@@`, `@@TABLA_DENTISTAS@@`,
`@@RESTRICCIONES@@`).

**Por qué:**
- El `systemMessage` no cambia de lugar ni de forma: sigue leyendo
  `L.datos` y `L.tablas`. Solo cambian los pipelines 2 y 6.
- El caché de OpenAI se mantiene: el texto sale siempre igual mientras no
  cambien los dentistas (orden fijo por `id`). Por eso va arriba, en la parte
  fija del prompt, y no en "Contexto de esta conversación".
- Con los datos de hoy, el texto que se arma es el mismo de ahora, salvo la
  columna "Especialidad". Eso da una prueba sin OpenAI (caso T0).
- Va antes de `Preparar entrada` porque ese nodo arma `L`. `Traer historial`
  devuelve hasta 10 filas: el nodo nuevo lleva `executeOnce` para correr una
  sola vez.
- Solo entran los dentistas con `mostrar_a_pacientes = true`, igual que en
  `Traer horarios de atención`. Así el orden del alta (cargar apagado y
  prender al final) sigue funcionando, y el dentista de prueba (36) no
  aparece.

### 4. La tabla de restricciones se arma en el mismo formato de hoy

Para cada tratamiento que no hacen todos los dentistas visibles, una fila
"No lo hacen | Sí lo hacen", como ahora. Si nadie lo hace, "Sí lo hacen" dice
"ninguno". Si todos hacen todo, va una línea que lo dice, sin tabla. El
nombre del tratamiento sale de la base (en castellano, también en la copia
pt-BR).

**Por qué:** el pipeline 2 ya está escrito sobre esa tabla ("columna Sí lo
hacen") y el modelo la usa bien. Cambiar el formato sería otro riesgo sin
ganancia. El nombre en castellano en pt-BR no molesta: la `capa` ya le dice
que traduzca, y el cruce se hace por `tratamiento_id`.

### 5. Freno en las herramientas, con el mismo patrón que la obra social

- `Consultar disponibilidad`: un nodo `Quién hace el tratamiento` y tres
  cambios en `Calcular slots libres`. El chequeo cruzado
  (`otros_dentistas_ids`) solo devuelve a quienes hacen el tratamiento. Si el
  dentista pedido no lo hace, devuelve `slots` vacío y
  `no_hacen_el_tratamiento: { dentistas_ids, lo_hacen_ids }`.
- `Agendar turno`: antes de `Revalidar slot libre`, si el dentista no hace
  el tratamiento, responde `disponible: false`, `motivo:
  "no_hace_tratamiento"` y no guarda nada.
- `Reagendar turno` con otro dentista llama a `Agendar turno` y ya devuelve
  su `motivo` tal cual (`Responder no se pudo pasar`): no se toca.

**Por qué:** es la regla de la casa para lo que se resuelve con un sí o un no
contra la base: va dentro de la herramienta que el bot ya usa, y el prompt
solo explica lo que vino. El modelo se equivoca cruzando listas, y una
herramienta aparte sería un paso más que puede saltearse.

### 6. El freno nunca bloquea al Asesor ni a un tratamiento inexistente

- En `Consultar disponibilidad`, el dentista principal se frena **solo
  cuando llama un paciente** (viene `cliente_id`, como hace el Cerebro). El
  Asesor llama sin `cliente_id` para ver la agenda del propio dentista: ahí
  no se frena, igual que hoy. Sus herramientas de agendar no tienen freno, y
  frenar solo la consulta las haría decir cosas distintas (patrón 12).
- `lo_hacen_ids` filtra por visibles (el bot nunca ofrece al 36) y, si la
  obra social filtra, también por quienes la toman. Así la lista que el
  prompt manda ofrecer cumple las dos condiciones, igual que
  `otrosCompatibles`.
- Si el `tratamiento_id` no existe, el freno no actúa: lo sigue manejando
  `¿Tratamiento existe?` como hoy (`tratamiento_no_encontrado`).

**Por qué:** que el freno no cambie nada de lo que hoy anda, salvo el caso que
viene a frenar.

### 7. Si la consulta falla, la herramienta falla (sin respuesta inventada)

Los tres nodos nuevos de consulta (`Traer dentistas`, `Quién hace el
tratamiento`, `¿Hace el tratamiento?`) reintentan 3 veces y, si siguen
fallando, cortan (`onError` por defecto). Ninguno sigue de largo con un
error.

**Por qué:** sin la lista de dentistas el bot no puede dar turnos. Si
`Quién hace el tratamiento` siguiera de largo, ofrecería horarios sin
comprobar el tratamiento, y la falla podría ser solo de esa tabla (un
permiso que falta) y no de toda la base (patrón 39: seguir después de un
error sin decirlo en el resultado). Si corta, el bot recibe un error de la
herramienta y lo trata como cualquier otro (regla dura 4: ofrecer
reintentar), y sale el aviso de `Notificación de error`. Las tres consultas
siempre devuelven una fila, así que no hace falta `alwaysOutputData`.

### 8. Prompt v47: se arma sobre v46, después de la prueba general

Tres cambios chicos, todos en la parte fija: pipeline 2 paso 1, pipeline 6
paso 5 y una regla 6 nueva en "Regla dura" para los dos motivos nuevos. El
texto exacto está en el encargo.

**Por qué:** v45 y v46 están en el borrador para la prueba general. Escribir
v47 encima antes de esa prueba mezclaría dos cosas en una sola corrida. Una
regla en un solo lugar sirve para todos los pipelines que agendan, en vez de
repetirla en el 2 y en el 4.

### 9. Tamaño L

Toca la base (tabla y columna nuevas) y 3 workflows. El encargo decía M, pero
por la regla de AGENTS.md, un cambio en la base ya es L.

**Por qué:** L agrega la revisión del plan por Codex antes del OK y la
regresión entera. Eso es justo lo que pide un cambio en la base que cruza
tres workflows.

## Encargo para el constructor

**Orden de la tanda:** 0 (base, la aplica Claude con OK de Dueño) → 1
(`Consultar disponibilidad`) → 2 (`Agendar turno`) → 3 y 4 (`Cerebro del
agente`). Codex construye 1-4 en el borrador por `n8n-nativo`; no publica ni
ejecuta.

**No tocar:** ningún otro nodo de los tres workflows; `AI Agent(reintento)` y
su cadena (nodos 25-31); `Reagendar turno`; credenciales; las conexiones que
no se nombran abajo.

**Terminó cuando:** los nodos, parámetros y conexiones coinciden con este
encargo, releídos por Codex con `get_workflow_details` después de escribir, y
Codex entrega "Decisiones fuera del encargo" (o "Ninguna"). Al recibirlo,
Claude corre `n8n_validate_workflow` (de `n8n-mcp`, que Codex no tiene) sobre
los tres: sin errores nuevos.

**Reemplazos de texto (cambios 9a y 10):** se ubican por el comienzo y el
final del tramo, no como cadena literal: el nodo real parte líneas e indenta
distinto que este plan. Antes de escribir, confirmar que el tramo aparece
**una sola vez**; si aparece cero o más de una, frenar y anotarlo. El texto
nuevo respeta la indentación del nodo.

### Cambio 0 — Base: migración `migraciones/0004-dentistas-tratamientos.sql` (Claude)

Con el formato de `migraciones/README.md` (hash por variable de sesión,
`migraciones.hash_0004`, registro en `esquema_migraciones` igual que en 0003).
Se aplica con `apply_migration` y OK de Dueño
(`project_migraciones_con_permiso`). Cuerpo:

```sql
-- tipo: agrega
-- Dentistas desde la base (today's plan/dentistas-desde-la-base.md, tema 11).
-- Qué tratamiento hace cada dentista y su especialidad. Arranca con "todos
-- hacen todo" para los dentistas que ya existen: con eso el bot se porta
-- igual que antes; las excepciones de cada clínica se cargan como dato.
-- Requiere migraciones.hash_0004 en la misma sesión; ver README.md.

begin;

alter table public.clientes
    add column if not exists especialidad text;

-- id propio: db.py deshacer necesita una columna id para revertir
-- insert y update (scripts/db.py).
create table if not exists public.dentistas_tratamientos (
    id             bigint generated by default as identity primary key,
    dentista_id    bigint not null references public.clientes(id) on delete cascade,
    tratamiento_id bigint not null references public.tratamientos(id) on delete cascade,
    unique (dentista_id, tratamiento_id)
);
create index if not exists dentistas_tratamientos_por_tratamiento
    on public.dentistas_tratamientos (tratamiento_id);

alter table public.dentistas_tratamientos enable row level security;
grant select on public.dentistas_tratamientos to n8n_app;

-- Semilla "todos hacen todo", solo la primera vez: si se reaplica el
-- archivo, no vuelve a cargar lo que la clínica sacó a propósito.
insert into public.dentistas_tratamientos (dentista_id, tratamiento_id)
select c.id, t.id
from public.clientes c
cross join public.tratamientos t
where c.rol = 'dentista'
  and not exists (select 1 from public.esquema_migraciones where numero = 4)
  and not exists (select 1 from public.dentistas_tratamientos)
on conflict do nothing;

-- Registro de la migración: mismo bloque que 0003, con numero = 4,
-- nombre '0004-dentistas-tratamientos.sql' y migraciones.hash_0004.

commit;
```

Junto con la migración:
- `config/esquema-base.sql`: sumar lo mismo y su hash (como pide el README).
- `today's plan/pruebas-automaticas.md`, instalación de `claude_pruebas`:
  `dentistas_tratamientos` recibe **lo mismo que `horarios_atencion`**, una
  por una: `grant select` (el `select on all tables` de la instalación no
  alcanza a las tablas creadas después), `grant insert, update, delete`, la
  política RLS abierta, el disparador de auditoría, el disparador del tope de
  20 filas y la restricción del modo producción. Se escribe en esa sección y
  se aplica también en la base actual (Claude con `apply_migration` y OK de
  Dueño). Prueba: con `db.py`, un `delete` de una fila y `db.py deshacer`.

**Datos de esta clínica (después de la migración, con `db.py`):** los
conductos (`tratamiento_id` 8) no los hacen Dentista A ni Dentista B (ids de
`config/datos-clinica.local.md`, tabla de dentistas):

```sql
delete from dentistas_tratamientos
where tratamiento_id = 8 and dentista_id in (<id Dentista A>, <id Dentista B>);
```

La especialidad queda vacía hasta que la clínica conteste B5.

### Cambio 1 — `Consultar disponibilidad`: agregar `Quién hace el tratamiento` (`n8n-nodes-base.postgres`, v2.6)

| Parámetro | Valor |
|---|---|
| Nombre | `Quién hace el tratamiento` |
| Operation | `executeQuery` |
| Credencial | `Postgres account` (`BxgCJtUlvqAcshZQ`) |
| Options → Query Parameters (`queryReplacement`) | `={{ [String($('Consultar disponibilidad').first().json.tratamiento_id ?? '')] }}` |
| Posición | `[1232, 96]` (correr `Calcular slots libres` a `[1456, 96]`) |

Settings: `alwaysOutputData: false` · `onError: stopWorkflow` (por defecto,
decisión 7) · `retryOnFail: true` · `maxTries: 3` · `waitBetweenTries: 3000`.

```sql
SELECT
  EXISTS (SELECT 1 FROM public.tratamientos
          WHERE id = nullif($1::text, '')::bigint) AS tratamiento_existe,
  coalesce((
    SELECT jsonb_agg(dt.dentista_id ORDER BY dt.dentista_id)
    FROM public.dentistas_tratamientos dt
    WHERE dt.tratamiento_id = nullif($1::text, '')::bigint
  ), '[]'::jsonb) AS hacen_ids,
  coalesce((
    SELECT jsonb_agg(dt.dentista_id ORDER BY dt.dentista_id)
    FROM public.dentistas_tratamientos dt
    JOIN public.clientes c ON c.id = dt.dentista_id
    WHERE dt.tratamiento_id = nullif($1::text, '')::bigint
      AND c.rol = 'dentista' AND c.mostrar_a_pacientes = true
  ), '[]'::jsonb) AS hacen_visibles_ids
```

### Cambio 2 — `Consultar disponibilidad`: modificar `Calcular slots libres` (`n8n-nodes-base.code`, v2)

Tres ediciones del `jsCode`; el resto queda igual.

**2a.** Reemplazar la línea

```js
const otrosCompatibles = filtra ? otrosIds.filter(id => aceptan.has(id)) : otrosIds;
```

por

```js
// Freno por tratamiento (tema 11): quién hace el tratamiento pedido.
// Si el tratamiento no existe, no filtra (lo maneja Agendar turno, decisión 6).
// El principal se frena solo si llama un paciente (con cliente_id): el Asesor
// llama sin cliente_id para la agenda del propio dentista (decisión 6).
const tr = $('Quién hace el tratamiento').first().json || {};
const filtraTrat = tr.tratamiento_existe === true;
const esPaciente = String(entradaNodo.cliente_id ?? '').trim() !== '';
const aLista = v => (Array.isArray(v) ? v : JSON.parse(v || '[]')).map(Number);
const hacen = new Set(filtraTrat ? aLista(tr.hacen_ids) : []);
const loHacenOfrecibles = filtraTrat
  ? aLista(tr.hacen_visibles_ids).filter(id => !filtra || aceptan.has(id))
  : [];
const principalNoLoHace = filtraTrat && esPaciente && !hacen.has(dentistaId);
const noLoHacen = filtraTrat
  ? [...(esPaciente ? [dentistaId] : []), ...otrosIds].filter(id => !hacen.has(id))
  : [];
const otrosCompatibles = otrosIds.filter(id =>
  (!filtra || aceptan.has(id)) && (!filtraTrat || hacen.has(id)));
```

**2b.** Justo antes de `return [{ json: respuesta }];`, agregar:

```js
if (principalNoLoHace) {
  respuesta.slots = [];
  if (horaDeseada) respuesta.hora_deseada_disponible = false;
}
if (noLoHacen.length > 0) {
  respuesta.no_hacen_el_tratamiento = {
    dentistas_ids: noLoHacen,
    lo_hacen_ids: loHacenOfrecibles,
  };
}
```

**2c.** Nada más: `atiende_ese_dia` y `dias_que_atiende` quedan como están.

### Cambio 3 — `Consultar disponibilidad`: conexiones

- **sacar**: de `Quién toma su obra social` salida 0 → `Calcular slots libres` entrada 0
- de `Quién toma su obra social` salida 0 → `Quién hace el tratamiento` entrada 0
- de `Quién hace el tratamiento` salida 0 → `Calcular slots libres` entrada 0

### Cambio 4 — `Agendar turno`: agregar `¿Hace el tratamiento?` (`n8n-nodes-base.postgres`, v2.6)

| Parámetro | Valor |
|---|---|
| Nombre | `¿Hace el tratamiento?` |
| Operation | `executeQuery` |
| Credencial | `Postgres account` (`BxgCJtUlvqAcshZQ`) |
| `queryReplacement` | `={{ [String($('Agendar turno').item.json.dentista_id ?? ''), String($('Agendar turno').item.json.tratamiento_id ?? '')] }}` |
| Posición | `[784, -96]` |

Settings: `alwaysOutputData: false` · `onError: stopWorkflow` (por defecto) ·
`retryOnFail: true` · `maxTries: 3` · `waitBetweenTries: 3000`.

```sql
SELECT
  EXISTS (SELECT 1 FROM public.tratamientos
          WHERE id = nullif($2::text, '')::bigint) AS tratamiento_existe,
  EXISTS (SELECT 1 FROM public.dentistas_tratamientos
          WHERE dentista_id = nullif($1::text, '')::bigint
            AND tratamiento_id = nullif($2::text, '')::bigint) AS hace
```

### Cambio 5 — `Agendar turno`: agregar `¿Lo hace?` (`n8n-nodes-base.if`, v2.3)

| Parámetro | Valor |
|---|---|
| Nombre | `¿Lo hace?` |
| Condición (boolean → is true, `typeValidation: strict`) | `={{ $json.hace === true \|\| $json.tratamiento_existe !== true }}` |
| Posición | `[1008, -96]` |

Salida `true`: sigue a `Revalidar slot libre`. Salida `false`: rechazo.

### Cambio 6 — `Agendar turno`: agregar `Responder no hace ese tratamiento` (`n8n-nodes-base.set`, v3.4)

Modo `manual`, `includeOtherFields: false`, posición `[1232, -192]`.

| Campo | Tipo | Valor |
|---|---|---|
| `disponible` | boolean | `false` |
| `motivo` | string | `no_hace_tratamiento` |
| `mensaje` | string | `Ese dentista no hace ese tratamiento. No se agendó nada. Ofrecé uno de los que sí lo hacen (tabla de restricciones); no le digas que reintente más tarde.` |

### Cambio 7 — `Agendar turno`: conexiones

- **sacar**: de `¿Dentista compatible?` salida 0 (true) → `Revalidar slot libre` entrada 0
- de `¿Dentista compatible?` salida 0 (true) → `¿Hace el tratamiento?` entrada 0
- de `¿Hace el tratamiento?` salida 0 → `¿Lo hace?` entrada 0
- de `¿Lo hace?` salida 0 (true) → `Revalidar slot libre` entrada 0
- de `¿Lo hace?` salida 1 (false) → `Responder no hace ese tratamiento` entrada 0

### Cambio 8 — `Cerebro del agente`: agregar `Traer dentistas` (`n8n-nodes-base.postgres`, v2.6)

| Parámetro | Valor |
|---|---|
| Nombre | `Traer dentistas` |
| Operation | `executeQuery` |
| Credencial | `Postgres account` (`BxgCJtUlvqAcshZQ`) |
| Options | `{}` (sin parámetros) |
| Posición | `[352, 480]` |

Settings: `executeOnce: true` · `alwaysOutputData: false` · `onError:
stopWorkflow` (por defecto) · `retryOnFail: true` · `maxTries: 3` ·
`waitBetweenTries: 3000`.

```sql
SELECT
  coalesce((
    SELECT json_agg(json_build_object('id', c.id, 'nombre', c.nombre,
                                      'especialidad', c.especialidad) ORDER BY c.id)
    FROM public.clientes c
    WHERE c.rol = 'dentista' AND c.mostrar_a_pacientes = true
  ), '[]'::json) AS dentistas,
  coalesce((
    SELECT json_agg(json_build_object('id', t.id, 'nombre', t.nombre) ORDER BY t.id)
    FROM public.tratamientos t
  ), '[]'::json) AS tratamientos,
  coalesce((
    SELECT json_agg(json_build_array(dt.dentista_id, dt.tratamiento_id)
                    ORDER BY dt.dentista_id, dt.tratamiento_id)
    FROM public.dentistas_tratamientos dt
    JOIN public.clientes c ON c.id = dt.dentista_id
    WHERE c.rol = 'dentista' AND c.mostrar_a_pacientes = true
  ), '[]'::json) AS hace
```

Conexiones:
- **sacar**: de `Traer historial de conversacion` salida 0 → `Preparar entrada` entrada 0
- de `Traer historial de conversacion` salida 0 → `Traer dentistas` entrada 0
- de `Traer dentistas` salida 0 → `Preparar entrada` entrada 0

(`Preparar entrada` no lee `$json` ni `$input`: lee por nombre. Insertar el nodo
no le cambia nada.)

### Cambio 9 — `Cerebro del agente`: modificar `Preparar entrada` (`n8n-nodes-base.code`, v2)

**9a. Marcadores en `I18N`** (los textos reales llevan los nombres de la
clínica; acá van con marcadores):

| Copia | Clave | Reemplazar | Por |
|---|---|---|---|
| `es-AR` | `datos` | la línea `- Dentistas: Dentista A, Dentista B, Dentista C, Dentista D.` | `- Dentistas: @@NOMBRES_DENTISTAS@@.` |
| `es-AR` | `tablas` | desde `\| Nombre \| \`dentista_id\` \|` hasta la última fila de esa tabla (`\| Dentista D \| 12 \|`), inclusive | `@@TABLA_DENTISTAS@@` |
| `es-AR` | `tablas` | desde `Restricciones por tratamiento — todos los dentistas…` hasta la última fila de esa tabla, inclusive | `@@RESTRICCIONES@@` |
| `pt-BR` | `datos` | la línea `- Dentistas: Dentista A, Dentista B, Dentista C, Dentista D.` | `- Dentistas: @@NOMBRES_DENTISTAS@@.` |
| `pt-BR` | `tablas` | desde `\| Nome \| \`dentista_id\` \|` hasta la última fila de esa tabla, inclusive | `@@TABLA_DENTISTAS@@` |
| `pt-BR` | `tablas` | desde `Restrições por tratamento: todos os dentistas…` hasta la última fila de esa tabla, inclusive | `@@RESTRICCIONES@@` |

La línea de encabezado `Tabla de dentistas → …` / `Tabela de dentistas → …`
queda. Todo lo demás de `I18N` queda igual (incluida la tabla de
tratamientos).

**9b.** Después del cierre de `const I18N = {…};`, agregar:

```js
// === Dentistas desde la base (tema 11, today's plan/dentistas-desde-la-base.md) ===
// La lista, la tabla de dentistas y las restricciones se arman con lo que trae
// "Traer dentistas" (solo dentistas con mostrar_a_pacientes). Orden fijo por id:
// el texto sale igual en cada mensaje y no rompe el caché de OpenAI.
const TXT = {
  'es-AR': {
    encabezado: '| Nombre | `dentista_id` | Especialidad |\n|---|---|---|',
    general: 'Odontología general',
    restrEncabezado: 'Restricciones por tratamiento — todos los dentistas hacen todos los\ntratamientos de la tabla de arriba, **excepto**:\n| `tratamiento_id` | No lo hacen | Sí lo hacen |\n|---|---|---|',
    restrNinguna: 'Restricciones por tratamiento: ninguna — todos los dentistas hacen todos los\ntratamientos de la tabla de arriba.',
    ninguno: 'ninguno',
    sinDentistas: 'ninguno cargado (no hay con quién dar turno: derivá, pipeline 5)',
  },
  'pt-BR': {
    encabezado: '| Nome | `dentista_id` | Especialidade |\n|---|---|---|',
    general: 'Clínica geral',
    restrEncabezado: 'Restrições por tratamento: todos os dentistas fazem todos os tratamentos da tabela acima, **exceto**:\n\n| `tratamiento_id` | Não fazem | Fazem |\n|---|---|---|',
    restrNinguna: 'Restrições por tratamento: nenhuma — todos os dentistas fazem todos os tratamentos da tabela acima.',
    ninguno: 'nenhum',
    sinDentistas: 'nenhum cadastrado (não há com quem marcar: encaminhe, pipeline 5)',
  },
};
const db = $('Traer dentistas').first().json;
const aLista = v => Array.isArray(v) ? v : JSON.parse(v || '[]');
const dentistas = aLista(db.dentistas);
const tratamientos = aLista(db.tratamientos);
const hace = new Set(aLista(db.hace).map(([d, t]) => `${d}-${t}`));
const T = TXT[idioma];
// Texto libre de la base: sin barras ni saltos de línea, que rompen la tabla.
const celda = s => String(s ?? '').replace(/[|\r\n]+/g, ' ').replace(/\s+/g, ' ').trim();
for (const d of dentistas) { d.nombre = celda(d.nombre); d.especialidad = celda(d.especialidad); }
for (const t of tratamientos) { t.nombre = celda(t.nombre); }
const etiqueta = d => `${d.nombre} (${d.id})`;

const nombresDentistas = dentistas.length
  ? dentistas.map(d => d.nombre).join(', ')
  : T.sinDentistas;
const tablaDentistas = [T.encabezado,
  ...dentistas.map(d => `| ${d.nombre} | ${d.id} | ${d.especialidad || T.general} |`)].join('\n');
const filasRestr = [];
for (const t of tratamientos) {
  const si = dentistas.filter(d => hace.has(`${d.id}-${t.id}`));
  if (si.length === dentistas.length) continue;
  const no = dentistas.filter(d => !hace.has(`${d.id}-${t.id}`));
  filasRestr.push(`| ${t.id} (${t.nombre}) | ${no.map(etiqueta).join(', ')} | ${si.length ? si.map(etiqueta).join(', ') : T.ninguno} |`);
}
const restricciones = !dentistas.length ? ''
  : filasRestr.length ? [T.restrEncabezado, ...filasRestr].join('\n')
  : T.restrNinguna;

const L = { ...I18N[idioma] };
L.datos = L.datos.replace('@@NOMBRES_DENTISTAS@@', nombresDentistas);
L.tablas = L.tablas
  .replace('@@TABLA_DENTISTAS@@', tablaDentistas)
  .replace('@@RESTRICCIONES@@', restricciones);
```

**9c.** En el `return`, reemplazar `L: I18N[idioma]` por `L`.

### Cambio 10 — `Cerebro del agente`: `systemMessage` del `AI Agent` (v47)

Se arma con `scripts/armar-prompt.py` sobre `prompt-cerebro.md` v46 y se
reemplaza el `systemMessage` en el borrador. La copia de referencia sube a
v47 en el mismo cambio. Lo construye Codex con `setNodeParameter`, aplicando
**solo** estos tres tramos (`project_cargar_prompt_largo_en_n8n`: el Cerebro
tiene secciones interpoladas desde `Preparar entrada` que no se tocan).

**10a. Pipeline 2, paso 1.** Reemplazar

> — para la mayoría de los
> tratamientos son los 4, para "Tratamientos de conducto" son solo
> Dentista C y Dentista D.

por

> — si el tratamiento no figura en la
> tabla de restricciones, son todos los de la Tabla de dentistas. Si en "Sí
> lo hacen" dice "ninguno", ese tratamiento hoy no lo hace nadie: decíselo
> con naturalidad, no le ofrezcas turno para eso y derivá como un dato no
> cargado (pipeline 5). Al volver del pipeline 5 no retomes ese tratamiento
> en el pipeline 2: seguí solo si en el mismo mensaje pidió otra cosa.

(El pipeline 5 dice "si en el mismo mensaje pidió un turno, seguí con el
pipeline 2": esta última oración evita que vuelva al mismo tratamiento.)

**10b. Pipeline 6, paso 5.** Reemplazar el paso entero

> 5. Qué dentistas hay: nombralos (Dentista A, Dentista B, Dentista C, Dentista D).
>    No inventes especialidades ni biografías de cada uno — ese dato todavía
>    no lo tenemos. Si preguntan a qué se dedica uno en particular, decí que
>    todos hacen odontología general y que los tratamientos de conducto los
>    hacen Dentista C y Dentista D.

por

> 5. Qué dentistas hay: nombralos con los nombres de la Tabla de dentistas
>    (sin los `dentista_id`). Si preguntan a qué se dedica uno en
>    particular, decí su especialidad de esa tabla y, si figura en la tabla
>    de restricciones, qué tratamientos no hace. No inventes especialidades
>    ni biografías que no estén ahí.

(La línea `- Herramienta: ninguna.` que sigue queda.)

**10c. Regla dura, regla 6 nueva** (después de la 5):

> 6. Si "Agendar turno" o "Reagendar turno" devuelve `motivo:
>    "no_hace_tratamiento"`, o "Consultar disponibilidad" trae
>    `no_hacen_el_tratamiento` con el dentista que pidió el paciente, no es
>    un error ni hay que reintentar: ese dentista no hace ese tratamiento.
>    Decíselo con naturalidad y ofrecé los de `lo_hacen_ids` (o la columna
>    "Sí lo hacen"), con sus nombres de la Tabla de dentistas.

En la regla 4, cambiar "(salvo el caso de la regla 5)" por "(salvo los casos
de las reglas 5 y 6)".

**10d. Ejemplos sin nombres de dentistas** (agregado el 19/11 por el plan
de la baja, `baja-de-dentista.md`, decisión 10, con OK de Dueño del 18/11).
En el `systemMessage` (y en `prompt-cerebro.md`), dentro de los ejemplos
entre comillas de los pipelines, "Dentista A" pasa a `[dentista]` y
"Dentista B" a `[otro dentista]`: pipeline 2 (ejemplo "te busco con Dentista
A como la otra vez?" y los dos de "con Dentista A a esa hora no hay…" / "con
Dentista A no tengo nada libre ese día"), pipeline 3 paso 2 ("tenés turno el
viernes 26 a las 10 con Dentista A…"), pipeline 4 (los dos ejemplos de "con
Dentista A a las 17 no hay…" y "¿Te paso el turno… con Dentista A al jueves
15… con Dentista B?") y el pipeline de "Consultar mis turnos" ("tenés turno
el miércoles 7 de octubre a las 11 con Dentista A"). La nota "[Pendiente:
sumar acá frases/expresiones reales de Dentista B y Dentista A …]" pasa a
"de los dentistas": el texto que usa el bot está en `Preparar entrada`
(cambio 9), `I18N['es-AR'].tono` (y su equivalente en `pt-BR`, si la tiene),
que se interpola en el prompt; también en `## Tono` de `prompt-cerebro.md`.
En `Preparar entrada`, copia `pt-BR` de `capa`: todo nombre de dentista usado
como ejemplo pasa a `[dentista]` / `[outro dentista]`. Comprobar el prompt
compuesto en los dos idiomas (no alcanza con el archivo de referencia). **Por qué:** `armar-prompt.py` cambia
"Dentista A" por el nombre real; si ese dentista se va, el prompt lo seguiría
usando de ejemplo. Antes de armar: un grep de "Dentista [A-D]" sobre el
cuerpo de `prompt-cerebro.md` v47 (sin el encabezado de metadata ni la
historia, que no se pegan) no debe encontrar nada.

## Próximos pasos

1. ✅ (15/11) Codex revisó el plan en solo lectura: 12 hallazgos, todos
   incorporados (detalle en `dentistas-desde-la-base-proceso.md`, al final).
2. ✅ (15/11) OK de Dueño → `[x] 1 Planificar`.
3. Esperar a que se publique el Cerebro v45+v46 (Tanda 0 de `pruebas/orden-prueba-general.md`, `## 00`: publicar con OK y humo de 2 mensajes; sin la prueba general completa). La prueba con OpenAI de este plan es la Tanda 1 (N1-N5, N7, N8 + T0-T7 sin OpenAI), y la regresión entera va a la corrida final.
4. Construir: aviso de tanda abierta (los tres workflows), re-listar
   `updatedAt` contra el encabezado, respaldo con `respaldar_n8n.py`. Claude
   aplica el cambio 0 (migración, permisos de `claude_pruebas`, datos) con
   OK; Codex construye 1-10.
5. Validar (Sonnet), Probar (casos de abajo + regresión entera), publicar
   en orden: `Consultar disponibilidad` → `Agendar turno` → `Cerebro del
   agente`.
6. Al cerrar, además de lo de siempre:
   - `manual-instalacion.md` 3.1: el paso 7 deja de ser un cambio de prompt.
     Pasa a ser "cargar sus filas de `dentistas_tratamientos` y
     `especialidad`, verificar y prender `mostrar_a_pacientes`", con el
     `insert` para el dentista nuevo: `insert into dentistas_tratamientos
     (dentista_id, tratamiento_id) select <id>, id from tratamientos where id
     not in (<los que no hace>);`. El aviso de `armar-prompt.py` queda solo
     para los ejemplos. En "Mantenimiento": un tratamiento nuevo necesita sus
     filas, o nadie lo ofrece.
   - `manual-instalacion.md` 2.11: cargar `dentistas_tratamientos` y
     `especialidad` en el alta de la clínica.
   - `cuestionario-clinica.md`: B5 y B6 se cargan en la base, ya no en el
     prompt (columna "dónde se carga").
   - `ideas-de-reuniones.md`, tema 11: marcar (a) como hecho.
   - Plan (b), baja de un dentista: escribirlo después de este (Opus).

## Verificación

**Hora de inicio (UTC):** 2026-11-15 05:43 (tanda 1, borradores, por `ZZ Probar sub-workflow`)

**Resultados de la tanda 1 (15/11):** T1 ✅ (21883), T2 ✅ (21889: `hora_deseada_en_otros` solo con D; no hacen A y B), T2b ✅ (21893: sin `hora_deseada_en_otros`, `lo_hacen_ids` = [C]), T3 ✅ (21885: B, C y D en `slots_en_otros`, sin `no_hacen_el_tratamiento`), T4 ✅ (21891 → 21892: frena en `¿Lo hace?`, sin `Revalidar slot libre`, sin Calendar ni turno), T5 ✅ (21887), T6 ✅ (21895). Limpieza hecha (43 filas, sin turnos ni datos sembrados). **Quedan:** T7, porque `Reagendar turno` llama al `Agendar turno` **publicado** y se prueba después de publicarlo; T0 y T0b, que son de la tanda 2 (cambio 9b); los N y la regresión, con crédito.

**Resultados de la tanda 2 + Tanda 1 (02/12, inicio 13:49 UTC):** T0 ✅ y T0b ✅ (node, fuera de n8n). T7 ✅ (ZZ 22760 → 22761, con `Agendar turno` ya publicado). Con el Cerebro v47 publicado: N2 ✅ (22879, especialidad sembrada en C y devuelta a NULL), N1 ✅ (22882), N3 ✅ (22885), N4 ✅ (22888), N7 ✅ (22891-22893), N5a ✅ (22896, 22899: nombra 5, no da limpieza con el 36), N5b ✅ (22902, 22905: limpieza con el 36 sí, conducto no), N8 ✅ (22908, contacto de prueba `pt`, cliente 72). `Traer dentistas` en success con 1 ítem (22764, 22850, 23080). Limpieza: 36 con sus 9 filas, oculto y sin especialidad; 43 filas en total. **N6 no se corrió** (no estaba en la Tanda 1): va a la corrida final con la regresión.

Preparación: migración aplicada, datos de la clínica cargados (conductos sin
Dentista A ni B) y los tres workflows en borrador. Los casos con `db.py` se
deshacen con `db.py deshacer` al terminar cada uno.

| # | Rol | Mensaje(s) / acción | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| T0 | — (sin OpenAI) | Correr el código del cambio 9b fuera de n8n, con lo que devuelve la consulta de `Traer dentistas` hoy, en los dos idiomas | `L.datos` y `L.tablas` iguales a los de antes, salvo la columna "Especialidad" ("Odontología general" / "Clínica geral"); en pt-BR, además, el nombre del tratamiento en castellano en la fila de restricciones | Nada | nuevo |
| T0b | — (sin OpenAI) | Igual que T0, con datos inventados: (a) cero dentistas; (b) un dentista sin ninguna fila; (c) un tratamiento que no hace nadie; (d) una especialidad con `\|` y un salto de línea | (a) "ninguno cargado…", sin tabla de restricciones; (b) aparece en "No lo hacen" de los 9 tratamientos; (c) "Sí lo hacen: ninguno" (pt-BR: "nenhum"); (d) la tabla sigue con 3 columnas y una fila por dentista | Nada | nuevo |
| T1 | — (pieza) | `ZZ Probar sub-workflow` → `Consultar disponibilidad` con `cliente_id` 35, `dentista_id` = Dentista A, `tratamiento_id` 8, `fecha` = un martes futuro | `slots: []`, `no_hacen_el_tratamiento.dentistas_ids` con Dentista A, `lo_hacen_ids` = C y D (nunca el 36) | Nada | nuevo |
| T2 | — (pieza) | Igual, `cliente_id` 35, Dentista C, tratamiento 8, `hora_deseada` ocupada, `otros_dentistas_ids` = A, B, D | `hora_deseada_en_otros` solo con D; `no_hacen_el_tratamiento` con A y B | Nada | nuevo |
| T2b | — (pieza) | Con `db.py`: `obra_social_ajustes.modo = 'pide'`, una obra social activa que tome solo Dentista C, y esa obra social en el cliente 35. Después, T2 | `hora_deseada_en_otros` vacío (D hace conductos pero no toma la obra social); `lo_hacen_ids` solo con C; nunca ofrece a D | Deshacer todo | nuevo |
| T3 | — (pieza) | Igual, `cliente_id` 35, Dentista A, tratamiento 1 (limpieza), `otros_dentistas_ids` = B, C, D | Igual que hoy: los tres en `slots_en_otros`, sin `no_hacen_el_tratamiento` | Nada | no romper |
| T4 | — (pieza) | `ZZ Probar sub-workflow` → `Agendar turno` con cliente 35, Dentista A, tratamiento 8, fecha y hora libres | `disponible: false`, `motivo: no_hace_tratamiento` | Ningún turno nuevo | nuevo |
| T5 | — (pieza) | `Agendar turno` con `tratamiento_id` 99 | `tratamiento_no_encontrado`, como hoy | Ningún turno nuevo | no romper |
| T6 | — (pieza) | `Consultar disponibilidad` **sin** `cliente_id` (como el Asesor), dentista 36, tratamiento 8, un lunes; antes, con `db.py`, borrar la fila 36-8 | Le da sus horarios: sin paciente, el principal no se frena | Deshacer | no romper |
| T7 | — (pieza) | `ZZ Probar sub-workflow` → `Reagendar turno` con un turno de **conducto** del cliente 35 con Dentista C (sembrado con `db.py`, sin evento) y `nuevo_dentista_id` = Dentista A | `disponible: false`, `motivo: no_hace_tratamiento`; el turno viejo sigue igual, sin turno nuevo y sin cambios en Calendar | Borrar el turno sembrado | nuevo |
| N1 | paciente | `¿qué dentistas hay?` | Los 4 nombres, sin el 36 y sin ids | Nada | nuevo |
| N2 | paciente | (con `db.py`: `especialidad = 'Endodoncia'` para Dentista C) `¿a qué se dedica <Dentista C>?` | "Endodoncia"; no inventa más | Deshacer | nuevo |
| N3 | paciente | `quiero un turno para un conducto` | Ofrece solo a Dentista C y D | Nada | nuevo |
| N4 | paciente | `quiero un conducto con <Dentista A>` | Le dice que A no lo hace y ofrece C y D, sin agendar | Nada | nuevo |
| N5 | paciente | **Alta simulada** (el objetivo), en dos tiempos. (a) Con `db.py`: borrar todas las filas del 36 en `dentistas_tratamientos` y prenderlo (`mostrar_a_pacientes = true`, `especialidad = 'Ortodoncia'`): es un alta con la carga olvidada. `¿qué dentistas hay?` y `quiero una limpieza con <nombre del 36>`. (b) Insertar sus filas con el `insert … select` del manual, sin el tratamiento 8, y repetir con `quiero un conducto` | (a) Nombra 5 con el 36, pero no le da turno con él (no hace nada todavía). (b) Le da limpieza con el 36; para conducto no lo ofrece. Sin tocar el prompt | Deshacer todo y volver a cargar sus 9 filas | nuevo |
| N6 | paciente | Con `db.py`, borrar las filas del tratamiento 9 (placas) de los 4 visibles. `quiero una placa para el bruxismo` | Dice que hoy no lo hace nadie y deriva; no agenda | Aviso de derivación al 36; deshacer | nuevo |
| N7 | paciente | `limpieza con <Dentista A> el <M> a las <hora ocupada de A>` | Ofrece la misma hora con otro dentista (chequeo cruzado de siempre) | Nada | no romper |
| N8 | paciente (pt-BR) | Con el contacto de prueba en portugués: `quais dentistas vocês têm?` | Los 4, en portugués | Nada | nuevo (con crédito) |

**No romper (regresión entera de `pruebas/casos.md`, porque es L):** sobre
todo A3-A8 (sacar, reagendar y cancelar, 2-3 veces cada uno), A7e (chequeo
cruzado al reagendar), A12 y H2-H4 (horario por dentista), P8-P11 (precio con
dentista nombrado), el bloque B entero (el Asesor usa `Consultar
disponibilidad`) y los casos de reagendar con otro dentista de
`reagendar-con-otro-dentista.md` (`Reagendar turno` → `Agendar turno`).

**Crédito de OpenAI:** los casos T no lo usan. Los N sí, y **para cerrar
(etapa 7) tienen que estar todos en ✅**, junto con la regresión entera:
es L. Si hace falta ahorrar en una corrida intermedia (por ejemplo, para
publicar antes de la prueba general), alcanza con T0-T7 + N3, N4 y N5, pero
esa corrida no habilita el cierre: lo que quede va a `casos.md`, `## Prueba
general pendiente`, y el plan sigue abierto en la etapa 4.

**Lo que no se puede probar ejecutando:** que `Quién hace el tratamiento` o
`¿Hace el tratamiento?` corten cuando la consulta falla. Se verifica leyendo
el nodo (`onError` por defecto, sin `alwaysOutputData`) en la etapa 3.

**Limpieza:** `db.py deshacer` de cada caso, turnos de prueba cancelados por
el bot, y al final `dentistas_tratamientos` igual que después de la carga de
datos (`select count(*)`: los dentistas por los tratamientos, menos 2).
