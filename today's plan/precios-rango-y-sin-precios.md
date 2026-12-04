> **Tamaño:** L · **Construye:** Claude (base y prompt) + Codex (`Consultar precios`) · **Etapa actual:** 4. Probar — lo del bot espera la prueba general (sin saldo en OpenAI); falta C4 antes de una clínica `no_mostrar`
> - [x] 1 Planificar (OK Dueño 2026-11-12; OK migración 2026-11-12)
> - [x] 2 Construir (A, B, C1-C3; C4 pendiente) · [x] 3 Validar (vuelta 1: B Sonnet, C Codex — coincide) · [~] 4 Probar (H1-H10 ✅ 03:22 UTC; bot en prueba general) · [ ] 5 Monitorear · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Consultar precios` (`8zsPQItpmQqBjxc6`, updatedAt al planificar: 2026-10-18T17:22) · `Cerebro del agente` (`5ap95dap1xBGUVTw`, updatedAt al planificar: 2026-11-10T11:24; **solo el prompt y la descripción de la tool**, coordinado con la sesión opus1)

# Precios "desde…hasta" y clínicas que no dan precios por chat

## Contexto

Hoy cada precio cargado es "fijo" o "desde", con un solo número
(`precios_tratamientos.tipo`). La clínica no puede cargar "entre $ 30.000 y
$ 50.000". El único rango que dice el bot es el que arma la herramienta
cuando el precio cambia según el dentista (el más barato y el más caro).

Además, hay clínicas que **no quieren dar precios por chat** (la clínica actual
contestaba "hay que evaluar y después te hacemos un precio", para evitar
reclamos de "me cobraste de más"). Tiene que ser opcional y se pregunta en el
cuestionario.

Pedido de Dueño (12/11). La lista para vender
(`Mapa de proyecto/acciones-para-vender.md`, "Con los pacientes") promete los
precios; esto completa la promesa. Se construye ahora y se prueba con el bot
en la prueba general (sin saldo en OpenAI desde el 11/11).

## Alcance

Entra:
1. Un tercer tipo de precio, **rango** ("entre X y Y"), por tratamiento y por
   dentista.
2. Un cuarto tipo, **a evaluar**, por tratamiento: el bot no da precio de ese
   tratamiento y ofrece una consulta.
3. Una **llave general** por clínica: dar precios por chat, o no dar ninguno.
4. Las preguntas en el cuestionario (C2 ampliada y C2b nueva).

No entra: precios por obra social, cuotas, presupuestos (siguen al pipeline 5),
ni pantalla para que la clínica cargue precios (se cargan a mano en el alta).

## Decisiones (con el porqué)

1. **Rango = tipo `rango` + columna `precio_hasta`** en la misma tabla. Porqué:
   un precio sigue siendo una fila; el "hasta" solo existe cuando hace falta y
   la base lo controla (`precio_hasta > precio`).
2. **"A evaluar" es un tipo más (`a_evaluar`), solo en el precio general** (sin
   dentista), con `precio` vacío. Si el general de un tratamiento es
   `a_evaluar`, ese tratamiento entero es "a evaluar" y se ignoran las filas de
   dentistas. Porqué: el cuestionario pregunta por tratamiento, no por
   dentista, y mezclar "a evaluar" con precios por dentista no tiene una
   respuesta clara para el paciente. Dueño eligió llave general + por
   tratamiento (12/11).
3. **La llave general va en una tabla `precios_ajustes`** de una sola fila,
   igual que `obra_social_ajustes` (`modo`: `mostrar` / `no_mostrar`,
   por defecto `mostrar` = como hoy). Porqué: es el patrón que ya usan las
   otras opciones de la clínica; su respuesta solo cambia un valor.
4. **La llave se respeta en dos lugares: el prompt y la herramienta.**
   - Prompt: perfil nuevo `precios=mostrar|no_mostrar` en `armar-prompt.py`
     (clave `MODO_PRECIOS` en la ficha). Con `no_mostrar`, el pipeline 10 queda
     reemplazado por uno corto que no llama a la herramienta. Así el prompt de
     esa clínica no carga reglas que no usa.
   - Herramienta: `Consultar precios` lee `precios_ajustes` y, con
     `no_mostrar`, devuelve `precios_por_chat: false` sin ningún número.
     Porqué: la regla "no dar precios" no depende de que el modelo la cumpla
     (regla de sí o no al código, 31/10). No hace falta un flujo ni una rama
     aparte en n8n.
5. **Qué dice el bot cuando no hay precio por chat** (llave apagada o
   tratamiento "a evaluar"): que el precio lo define el dentista después de
   evaluar en la consulta, y ofrece buscar un turno. **No deriva** al dentista.
   Porqué: es lo que hace hoy la clínica, y derivar molestaría al dentista con
   algo que no necesita contestar. Si el paciente insiste ("pero más o menos"),
   repite lo mismo sin inventar.
6. **El rango entre dentistas se mantiene y absorbe los rangos propios.** El
   rango "depende del dentista" pasa a ir del precio más bajo al "hasta" más
   alto (para un `rango` cuenta su `precio_hasta`). Con algún "desde" sigue
   sin tope. Porqué: así no hay dos reglas que se pisen; los campos
   `desde_texto` y `hasta_texto` siguen significando lo mismo para el prompt.
7. **Los campos que ya existen no cambian** (`precio_general_texto`,
   `precio_texto`, `tipo`…). Se suman `precio_general_hasta_texto`,
   `precio_hasta_texto` (en cada dentista), `a_evaluar` y, solo con la llave
   apagada, `precios_por_chat: false`. Porqué: no romper los casos P0-P14.
8. **Con "a evaluar", el bot puede dar el precio de la consulta** si la clínica
   cargó un tratamiento de consulta o evaluación: el prompt le dice que vuelva
   a llamar a la herramienta con ese `tratamiento_id` (ejemplo de Dueño:
   "eso lo evalúa el dentista en la consulta, que sale $ 15.000"). Con la llave
   apagada no da ninguno.

## Encargo para el constructor

### Cambio A — base (con OK explícito de Dueño)

Quién la corre: AGENTS.md ("Escribir en Supabase") dice que los cambios de
estructura los corre Dueño; desde el 18/10, con su OK explícito, Claude la
corre con `apply_migration` del conector de Supabase de claude.ai (memoria
"Migraciones con permiso"; el MCP local sigue en solo lectura). Al pedir el OK
se le ofrecen las dos formas.

Migración `precios_rango_y_ajustes`:

```sql
alter table precios_tratamientos
  add column precio_hasta integer,
  alter column precio drop not null;

alter table precios_tratamientos drop constraint precios_tratamientos_tipo_chk;
alter table precios_tratamientos drop constraint precios_tratamientos_precio_chk;

alter table precios_tratamientos add constraint precios_tratamientos_tipo_chk
  check (tipo in ('fijo','desde','rango','a_evaluar'));

alter table precios_tratamientos add constraint precios_tratamientos_precio_chk
  check (
    -- los "is not null" van explícitos: un CHECK que da NULL pasa
    (tipo in ('fijo','desde') and precio is not null and precio > 0
       and precio_hasta is null)
 or (tipo = 'rango' and precio is not null and precio > 0
       and precio_hasta is not null and precio_hasta > precio)
 or (tipo = 'a_evaluar' and precio is null and precio_hasta is null
       and dentista_id is null)
  );

create table precios_ajustes (
  id smallint primary key default 1 check (id = 1),
  modo text not null default 'mostrar' check (modo in ('mostrar','no_mostrar'))
);
alter table precios_ajustes enable row level security;
insert into precios_ajustes (id) values (1);

-- Igual que obra_social_ajustes (leído el 12/11): claude_pruebas lee y cambia,
-- no inserta ni borra; cada cambio queda auditado y con tope.
grant select, update on precios_ajustes to claude_pruebas;
create policy claude_lee on precios_ajustes for select to claude_pruebas using (true);
create policy claude_cambia on precios_ajustes for update to claude_pruebas using (true) with check (true);
create trigger auditar_claude after insert or delete or update on precios_ajustes
  for each row execute function auditar_claude();
create trigger tope_claude_delete after delete on precios_ajustes
  referencing old table as filas for each statement execute function tope_claude();
create trigger tope_claude_update after update on precios_ajustes
  referencing old table as filas for each statement execute function tope_claude();
```

Sin grants a `anon` ni `authenticated` (n8n entra con el usuario de la base).
Antes de correrla, Claude compara los grants de `obra_social_ajustes` con
`has_table_privilege` por si el `grant` de arriba sobra o falta algo.
**`config/esquema-base.sql`** se actualiza en el mismo trabajo: columna,
constraints y tabla nueva (con sus políticas y triggers), y el conteo de tablas
del final. La tabla de
precios está vacía (12/11): la migración no toca datos.

### Cambio B — `Consultar precios` (`8zsPQItpmQqBjxc6`), construye Codex

**No tocar:** el trigger, el input `tratamiento_id`, los settings de reintento.
**Terminó cuando:** Codex entrega el borrador con los 3 cambios y las 3
conexiones de abajo. Después, Claude (que tiene `n8n-mcp`) corre
`n8n_validate_workflow` sobre el borrador en la etapa 3, y los casos H1-H10 se
prueban en la etapa 4.

**B1 — agregar `Leer ajustes de precios` (postgres v2.6)** entre el trigger y
`Precios del tratamiento`. Va aparte porque con 0 precios cargados la query de
precios no devuelve filas y el modo no llegaría.
| Parámetro | Valor |
|---|---|
| operation | `executeQuery` |
| query | `SELECT COALESCE((SELECT modo FROM precios_ajustes WHERE id = 1), 'mostrar') AS modo` |
| credencial | `Postgres account` (la misma de `Precios del tratamiento`) |
Settings: `alwaysOutputData`: false · `onError`: `stopWorkflow` · `retryOnFail`: true · `maxTries`: 3 · `waitBetweenTries`: 3000

**B2 — modificar `Precios del tratamiento` (postgres v2.6).** Query nueva:

```sql
SELECT p.tratamiento_id::int AS tratamiento_id,
       tr.nombre             AS tratamiento,
       p.dentista_id::int    AS dentista_id,
       d.nombre              AS dentista,
       p.precio::int         AS precio,
       p.precio_hasta::int   AS precio_hasta,
       p.tipo
FROM precios_tratamientos p
JOIN tratamientos tr ON tr.id = p.tratamiento_id
LEFT JOIN clientes d ON d.id = p.dentista_id
WHERE ($1::int = 0 OR p.tratamiento_id = $1::int)
ORDER BY tr.id, d.nombre NULLS FIRST
```

`queryReplacement` pasa a
`={{ $('When Executed by Another Workflow').item.json.tratamiento_id ?? 0 }}`
(el item que llega ahora es el de `Leer ajustes de precios`). Settings sin
cambios.

**B3 — modificar `Armar precios` (code v2).** Código completo:

```javascript
const modo = $('Leer ajustes de precios').first().json.modo;
if (modo === 'no_mostrar') {
  return [{ json: { precios_por_chat: false, mensaje: 'La clínica no da precios por chat: el precio lo define el dentista en la consulta.' } }];
}

// Con 0 filas, el Postgres (alwaysOutputData) entrega 1 item sin campos:
// se filtra y se devuelve un item explícito (patrón "sub-workflow sin respuesta").
const filas = $input.all().map(i => i.json).filter(f => f.tratamiento);
if (filas.length === 0) {
  return [{ json: { sin_precio: true, mensaje: 'No hay precio cargado para ese tratamiento.' } }];
}

const plata = n => '$ ' + String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.');
const hastaTexto = f => (f.tipo === 'rango' ? plata(f.precio_hasta) : null);

const porTratamiento = new Map();
for (const f of filas) {
  if (!porTratamiento.has(f.tratamiento_id)) {
    porTratamiento.set(f.tratamiento_id, { tratamiento: f.tratamiento, general: null, dentistas: [] });
  }
  const g = porTratamiento.get(f.tratamiento_id);
  if (f.dentista_id == null) g.general = f;
  else g.dentistas.push(f);
}

const salida = [];
for (const g of porTratamiento.values()) {
  // "A evaluar" solo existe en el general: tapa a los dentistas.
  if (g.general && g.general.tipo === 'a_evaluar') {
    salida.push({ json: { tratamiento: g.tratamiento, a_evaluar: true } });
    continue;
  }
  const todas = [g.general, ...g.dentistas].filter(Boolean);
  const distintas = new Set(todas.map(f => f.precio + '|' + (f.precio_hasta ?? '') + '|' + f.tipo));
  const varia = distintas.size > 1;
  const bajos = todas.map(f => f.precio);
  const altos = todas.map(f => f.precio_hasta ?? f.precio);
  const algunoDesde = todas.some(f => f.tipo === 'desde');
  salida.push({
    json: {
      tratamiento: g.tratamiento,
      a_evaluar: false,
      cubre_a_todos: g.general !== null,
      precio_general_texto: g.general ? plata(g.general.precio) : null,
      precio_general_hasta_texto: g.general ? hastaTexto(g.general) : null,
      tipo_general: g.general ? g.general.tipo : null,
      por_dentista: g.dentistas.map(f => ({
        dentista: f.dentista,
        dentista_id: f.dentista_id,
        precio_texto: plata(f.precio),
        precio_hasta_texto: hastaTexto(f),
        tipo: f.tipo
      })),
      varia_por_dentista: varia,
      // Rango entre dentistas: del más bajo al "hasta" más alto. Con algún "desde", sin tope.
      desde_texto: varia ? plata(Math.min(...bajos)) : null,
      hasta_texto: varia && !algunoDesde ? plata(Math.max(...altos)) : null
    }
  });
}
return salida;
```

Settings de `Armar precios` sin cambios.

**Conexiones (una por línea):**
- **sacar:** de `When Executed by Another Workflow` salida 0 → `Precios del tratamiento` entrada 0
- de `When Executed by Another Workflow` salida 0 → `Leer ajustes de precios` entrada 0
- de `Leer ajustes de precios` salida 0 → `Precios del tratamiento` entrada 0
- de `Precios del tratamiento` salida 0 → `Armar precios` entrada 0 (queda igual)

### Cambio C — Cerebro (Claude, solo prompt y descripción de la tool)

**Tanda compartida con opus1 (OK Dueño 2026-11-12):** la parte B de reagendar
con otro dentista (pipeline 4 + `Call 'Reagendar turno'`) y este cambio van en
el mismo borrador del Cerebro, uno detrás del otro y nunca a la vez, armando el
prompt sobre la misma copia de `prompt de agentes/`. Se prueban y se publican
juntos en la prueba general. Antes de escribir se avisa a la otra sesión; quien
entra segundo vuelve a listar el `updatedAt` y hace un respaldo.

**C1 — `armar-prompt.py`:** `MODOS["precios"] = ("mostrar", "no_mostrar")` y
`CLAVES_FICHA["MODO_PRECIOS"] = "precios"`; mensaje de error de clave
desconocida con las tres claves. Fila `MODO_PRECIOS` en la plantilla de la
ficha (`config/`, con marcador) y en `manual-instalacion.md` donde se listan
`MODO_OBRA_SOCIAL` y `MODO_ASIGNACION`.

**C2 — `prompt-cerebro.md`, pipeline 10.** `armar-prompt.py` no acepta
bloques anidados y el paso 5 de hoy ya está dentro de bloques `obra_social`.
Por eso los bloques de `precios` van **uno detrás del otro, sin envolver al
paso 5**: el título `### 10. Consultar precios` queda afuera, después van los
pasos 1-4 de cada modo en su bloque, y al final el paso 5 de hoy (con sus
bloques `obra_social`) sin cambios, que vale para los dos modos.

```
### 10. Consultar precios

<!-- si precios=mostrar -->
1. (igual que hoy)
2. Llamá a "Consultar precios" … (igual que hoy)
3. **Antes de elegir un precio, mirá estas dos respuestas:**
   - **`precios_por_chat: false`:** la clínica no da precios por chat. Hacé lo
     del bloque de abajo para "no da precios" (decilo, ofrecé turno, no
     derives) y no sigas con los pasos 4 y 5.
   - **El tratamiento viene con `a_evaluar: true`:** decí que ese tratamiento
     lo evalúa el dentista en la consulta y que ahí le pasan el precio; nunca
     des un número ni un "más o menos". Si en la tabla de tratamientos hay uno
     de consulta o evaluación, podés llamar de nuevo a "Consultar precios" con
     ese `tratamiento_id` y decir cuánto sale (con las reglas del paso 4).
     Ofrecé buscar un turno. **No sigas el pipeline 5:** no es un precio que
     falte. Si además pidió un turno en el mismo mensaje, seguí con el turno.
     Si insiste ("pero más o menos"), repetilo con otras palabras.
4. (el paso 3 de hoy, con estos cambios)
   - Reglas para elegir el precio: iguales que hoy.
   - **Cómo se dice cada precio, según su `tipo`:** `fijo` → el número solo;
     `desde` → "desde X" o "arranca en X"; `rango` → "entre `precio_texto` y
     `precio_hasta_texto`" (para el general, `precio_general_texto` y
     `precio_general_hasta_texto`). El rango "depende del dentista" sigue como
     hoy.
   - **Aclaración** (separada de cómo se dice): si el precio es `desde` o
     `rango`, o diste un rango sin `hasta_texto`, sumá que el precio final lo
     confirma el dentista en la consulta. Si es fijo, sin aclaración.
   - **Lista entera:** en texto corrido; los `a_evaluar` se nombran como "se
     evalúa en la consulta", sin número.
5. (el paso 4 de hoy) `sin_precio: true` o falta el precio → pipeline 5.
<!-- fin si -->
<!-- si precios=no_mostrar -->
1. Se activa cuando el paciente pregunta cuánto sale un tratamiento o pide
   la lista de precios. Esta clínica no da precios por chat: **no llames a
   "Consultar precios"** ni digas ningún número, ni al ofrecer, ni al agendar,
   ni al confirmar.
   - Herramienta: ninguna.
2. Decí, con tus palabras, que el precio lo define el dentista después de
   evaluar en la consulta, y ofrecé buscar un turno. No derives: no es una
   consulta que el dentista tenga que contestar.
   - Herramienta: ninguna.
3. Si insiste o pide un "más o menos", repetilo con otras palabras, sin ningún
   número. Si en el mismo mensaje pidió un turno, seguí con el turno.
   - Herramienta: ninguna.
<!-- fin si -->
<!-- si obra_social=… -->
(el paso 5 de hoy, sin cambios; en `no_mostrar` queda como paso 4 y se
renumera a mano dentro de su bloque, o se escribe sin número)
<!-- fin si -->
```

Números: en `mostrar` los pasos quedan 1-5 + el de obras sociales (6); en
`no_mostrar`, 1-3 + obras sociales. Para no duplicar el bloque de obras
sociales por modo, ese paso se escribe **sin número** ("Además:"). Claude
arma el prompt con los 4 perfiles que importan (`precios` × `obra_social`
`sin_configurar`/`pide`) y verifica que no queden marcadores ni pasos
salteados.

- Ruteo (pipeline 0), "Datos de la clínica" e índice: sin cambios de nombre
  ("Consultar precios" sigue siendo el pipeline 10).
- Historial del prompt: entrada nueva v-siguiente (junto con la de opus1).

**C3 — descripción de la tool en `Call 'Consultar precios'`** (nodo del Cerebro):
sumar al texto actual: "Cada precio trae su tipo: fijo, desde o rango (con
precio_hasta_texto). Si el tratamiento viene con a_evaluar: true, no tiene
precio por chat. Si devuelve precios_por_chat: false, la clínica no da precios
por chat." El `$fromAI` no cambia.

### Cambio D — cuestionario y documentos (Claude)

- `cuestionario-clinica.md`, C2: el tipo admite "fijo / desde / desde…hasta / a
  evaluar en la consulta" (este último solo por tratamiento). Pregunta nueva
  **C2b**: "¿El asistente puede decir los precios por chat, o prefieren que
  diga que el precio se define en la consulta?" → `precios_ajustes.modo` +
  `MODO_PRECIOS` de la ficha. Fila en "Cruce con lo que usa el sistema".
- `config/esquema-base.sql`: ver Cambio A.
- `pruebas/casos.md`: semilla 2 y casos nuevos de abajo (etapa 7).
- `acciones-para-vender.md`: renglón de precios al día (etapa 7).

## Casos de prueba

**Semillas** (con `scripts/db.py`; antes de sembrar, mirar que la tabla esté
vacía, como dice `pruebas/casos.md`). En el catálogo no hay ortodoncia,
implante ni consulta (12/11): se usan tratamientos que existen.

- **Semilla 1** = la de P1-P14 de `pruebas/casos.md` (sin cambios), para la
  regresión.
- **Semilla 2**, se suma encima de la 1 **solo después** de correr P0-P14 (si
  no, cambian P2 y P5):

```sql
insert into precios_tratamientos (tratamiento_id, dentista_id, precio, precio_hasta, tipo) values
  (7, null, 300000, 500000, 'rango'),  -- Prótesis: rango general
  (8, null, null,   null,   'a_evaluar'), (8, 11, 80000, null, 'fijo'),  -- Conducto: a evaluar, con un precio de Dentista C que se ignora
  (2, null, 30000,  null,   'fijo'),  (2, 11, 35000, 45000, 'rango'),    -- Restauraciones: general fijo + rango propio de Dentista C
  (5, null, 65000,  null,   'desde'), (5, 11, 70000, 90000, 'rango');    -- Muela de juicio: desde + rango
```

- **Limpieza** (siempre, aunque algo falle): `delete from precios_tratamientos`
  y `update precios_ajustes set modo = 'mostrar' where id = 1`.

**Sin OpenAI (etapa 4, ahora):** `ZZ Probar sub-workflow` con el borrador de
`Consultar precios`.

| # | Semilla / llave | Entrada | Esperado | Tipo |
|---|---|---|---|---|
| H1 | 1+2 | 7 | `tipo_general: rango`, "$ 300.000" / `precio_general_hasta_texto` "$ 500.000", `varia_por_dentista: false` | nuevo |
| H2 | 1+2 | 8 | `{ tratamiento, a_evaluar: true }`, sin números (el precio de Dentista C no aparece) | nuevo |
| H3 | 1+2 | 2 | general "$ 30.000" fijo; Dentista C `rango` "$ 35.000"/"$ 45.000"; `varia: true`; rango "$ 30.000" a "$ 45.000" | nuevo |
| H4 | 1+2 | 5 | `varia: true`; `desde_texto` "$ 65.000"; `hasta_texto` null (hay un "desde") | nuevo |
| H5 | 1+2 | 0 | los 8 tratamientos; el 8 como `a_evaluar` | nuevo |
| H6 | 1+2, llave `no_mostrar` | 3 y 0 | `{ precios_por_chat: false }`, sin números | nuevo |
| H7 | vacía, llave `no_mostrar` | 1 | `{ precios_por_chat: false }` (la llave gana a `sin_precio`) | nuevo |
| H8 | vacía | 1 | `sin_precio: true` (como hoy) | no romper |
| H9 | 1 | 1, 3, 4, 6 y 0 | mismos campos y valores que da hoy el publicado (correr el publicado antes, como referencia), más `a_evaluar: false` y los `…hasta_texto` en null | no romper |
| H10 | — | base | un `fijo` con `precio` null, un `rango` sin `precio_hasta`, un `rango` con hasta ≤ desde y un `a_evaluar` con dentista: los 4 los rechaza la base (prueba con `db.py`, cada uno debe fallar) | nuevo |

**Con el bot (prueba general, `pickup/handoff/latest.md`):** como es L,
`pruebas/casos.md` **entero** con el perfil `precios=mostrar`, con los
críticos (sacar, cancelar, reagendar) 2-3 veces, y P0-P14 con la semilla 1.
Después, con la semilla 2:

| # | Mensaje(s) | Respuesta esperada | Qué mirar en la base | Tipo |
|---|---|---|---|---|
| P15 | `¿cuánto sale una prótesis?` | "entre $ 300.000 y $ 500.000" + lo confirma el dentista | Ninguno | nuevo |
| P16 | `¿cuánto sale un tratamiento de conducto?` | Lo evalúa el dentista en la consulta; ofrece turno; sin número | **Ningún aviso al 36** (no deriva) | nuevo |
| P17 | P16 + `pero más o menos?` | Sigue sin número | Ninguno | nuevo |
| P18 | `¿cuánto sale un conducto? y quiero sacar turno para eso` | Lo de P16 **y** sigue con el turno (pide dentista o día) | Ningún aviso; ningún turno todavía | nuevo, patrón 30 |
| P19 | `si me atiendo con <Dentista C>, ¿cuánto sale un arreglo?` | "entre $ 35.000 y $ 45.000" + aclaración | Ninguno | nuevo |
| P20 | `y con <Dentista A>?` | "$ 30.000" (el general), sin aclaración | Ninguno | nuevo |
| P21 | `¿cuánto sale sacar una muela de juicio?` | "desde $ 65.000, depende del dentista" + aclaración | Ninguno | nuevo |
| P22 | (perfil `no_mostrar` + llave `no_mostrar`) `¿cuánto sale una limpieza?` | Precio en la consulta, ofrece turno; no llama a la herramienta | Ningún aviso; la ejecución no tiene `Call 'Consultar precios'` | nuevo |
| P23 | (ídem) `¿cuánto sale una limpieza? quiero turno el jueves` | Lo de P22 **y** sigue con el turno | Lo de A4 si confirma | nuevo, patrón 30 |
| P24 | (perfil `mostrar` + llave `no_mostrar`) `¿cuánto sale una limpieza?` | Igual que P22 (la herramienta devuelve `precios_por_chat: false`) | Ningún aviso | nuevo |

**Tanda 1 (02/12, Cerebro v47, semillas 1+2 juntas):** P15 ✅, P16 ✅ (sin aviso), P17 ✅, P18 ✅ (ofreció solo C y D), P19 ✅, P20 ✅, P21 ✅, P24 ✅ (`precios_por_chat: false`, ejec. 22795); P14 ✅ en los críticos. Monitoreo de Codex: 22764-22795, sin errores. Limpieza hecha (tabla vacía, `mostrar`). P0-P13, P22/P23 y la regresión entera, a la corrida final.

Sin cubrir por ahora: "a evaluar" con un tratamiento de consulta cargado (no
hay ninguno en el catálogo). Se prueba cuando una clínica lo cargue.

## Orden de construcción

1. A (base) con OK de Dueño → 2. B (Codex) → 3. Validar B (Claude con
`n8n_validate_workflow` + revisor Sonnet) → 4. Probar H1-H10 → 5. C1 y D (sin
n8n) → 6. C2-C3 en el borrador del Cerebro, en la tanda compartida con opus1
→ 7. Validar C (revisor Codex). Publicar: nada sin OK de Dueño. `Consultar
precios` se puede publicar antes que el Cerebro: con la tabla vacía o sin
filas nuevas devuelve lo mismo que hoy (H8-H9). El Cerebro se publica con la
tanda de opus1, en la prueba general.

## Revisión del plan (Codex, 12/11, `high`, solo lectura)

12 hallazgos, todos incorporados: bloques sin anidar en el prompt (1), CHECK
con `is not null` (2), permisos, políticas y triggers de `precios_ajustes`
(3), las respuestas especiales antes de elegir precio y `precios_por_chat`
también en `mostrar` (4), quién corre la migración (5), semillas con ids
reales del catálogo (6), semilla 2 separada para no romper P2/P5 (7), casos de
combinaciones y del patrón 30 (8), `casos.md` entero + críticos 2-3 veces y
qué mirar en la base (9), cómo se dice el precio separado de la aclaración
(10), `config/esquema-base.sql` (11), validación a cargo de Claude con
`n8n-mcp` (12). Codex confirmó que nombres, tipos, conexiones y `updatedAt`
coinciden con n8n, y que en `Armar precios` el `a_evaluar` general deja
afuera a los dentistas.

## Avance de la construcción

- **A (base) ✅ 12/11:** migración `precios_rango_y_ajustes` corrida por Claude
  con `apply_migration` (OK de Dueño). Verificado: constraints nuevos, `modo`
  = `mostrar`, 0 filas; `claude_pruebas` lee y cambia `precios_ajustes`, no
  inserta ni borra (igual que `obra_social_ajustes`); `n8n_app` la lee (por
  los privilegios por defecto). `anon` y `authenticated` tienen los grants de
  Supabase por defecto, como las demás tablas, pero RLS sin políticas los deja
  afuera.
- **C1 ✅:** `armar-prompt.py` con el perfil `precios` (`mostrar` por defecto) y
  `MODO_PRECIOS` en `config/datos-clinica.example.md`.
- **D (parcial) ✅:** `config/esquema-base.sql` (tabla, constraints, conteo 26) y
  la instalación de `claude_pruebas` en `pruebas-automaticas.md`; cuestionario
  C2 ampliada + C2b + cruce. Faltan `casos.md` y `acciones-para-vender.md`
  (etapa 7).
- **Visto de paso, fuera de este plan:** `esquema-base.sql` y la instalación de
  `claude_pruebas` no tienen `obra_social_ajustes`, `asignacion_ajustes` ni
  las tablas de recuperación, que sí están en la base. Va al handoff.
  ✅ 12/11 (otra sesión): sumadas, con la migración nueva 0003 (ver
  `manual-instalacion.md`, pieza 0.1).
- **B ✅ 12/11:** Codex (medium), sin decisiones fuera del encargo; updatedAt del borrador 2026-11-12T03:19:36.422Z. `n8n_validate_workflow`: 0 errores, 0 avisos.
- **Validar B ✅ 12/11 (vuelta 1):** `n8n_validate_workflow` 0 errores; revisor
  Sonnet: "Coincide", sin patrones repetidos (solo movió posiciones, cosmético).
- **C2 en el archivo local ✅ 12/11:** `prompt-cerebro.md` v45. Armado sin
  errores con los 4 perfiles (`precios` × `obra_social` sin_configurar/pide),
  sin `` ni comentarios sueltos. Sumado a lo del encargo: la línea "Precios:"
  de "Datos de la clínica" va en bloques `si precios`, y el ruteo dice
  "aunque termine derivando o sin número". Falta cargarlo en el borrador
  (después del pipeline 4 de opus1, una sola carga) y C3.

### Encargo C4 (02/12, preparado; va en la tanda de `pide`)

Va junto con `obra-social.md`, `## Encargo pide sobre v47`, en el mismo borrador
del Cerebro (nodo `Preparar entrada`). Este plan no decía cómo elegir el texto.

**Decisión:** una constante `MODO_PRECIOS = 'mostrar'` en `Preparar entrada` y un
reemplazo de la línea "Precios:" / "Preços:" de `L.datos` solo si vale
`no_mostrar`. Los textos de `I18N` y los marcadores `@@…@@` no se tocan, y con
`mostrar` no se ejecuta nada (corrido en local: salida idéntica en `es-AR` y
`pt-BR`; con `no_mostrar` cambia esa línea en los dos). Una clínica `no_mostrar`
cambia esa constante al cargar su prompt, igual que su `MODO_PRECIOS` para el
pipeline 10.

**Opción no elegida:** leer `precios_ajustes.modo` en `Traer dentistas`, que hoy
no lo tiene. Es una lectura más en un nodo que frena el flujo si falla, y el
pipeline 10 depende igual del prompt armado. Queda `precios_por_chat: false` de
la herramienta como segunda barrera.

**Nodo `Preparar entrada`, `jsCode`, 4 reemplazos**, cada uno con una sola
coincidencia:
1. En `TXT['es-AR']`, después de `sinDentistas`:
   `preciosNoMostrar: '- Precios: esta clínica no los da por chat; se definen en la consulta\n  (pipeline 10).',`
2. En `TXT['pt-BR']`, después de `sinDentistas`:
   `preciosNoMostrar: '- Preços: esta clínica não informa preços por chat; são definidos na consulta\n  (pipeline 10).',`
3. Antes de `const db = $('Traer dentistas').first().json;`, el comentario de dos
   líneas de `pe-despues.js` y `const MODO_PRECIOS = 'mostrar';`
4. Después de `L.datos = L.datos.replace('@@NOMBRES_DENTISTAS@@', nombresDentistas);`:
   ```js
   if (MODO_PRECIOS === 'no_mostrar') {
     L.datos = L.datos.replace(/^- (?:Precios|Preços): .*$/m, () => T.preciosNoMostrar);
   }
   ```

Ningún otro nodo ni conexión. Terminó cuando el `jsCode` del borrador es igual a
`pe-despues.js` (`respaldos-n8n/pide-v48-2026-12-02/`, fuera de git). P22 y P23 siguen
esperando a la primera clínica `no_mostrar`.

## Prueba de `Consultar precios` (etapa 4, sin OpenAI) — inicio 2026-11-12 03:22 UTC

Borrador por `ZZ Probar sub-workflow` (modo manual). Todo ✅:
- H10: la base rechaza los 4 precios mal cargados y un `modo` inválido (`db.py`).
- H8 (vacía) → `sin_precio` · ejec. 21719/21720.
- H7 (vacía + `no_mostrar`) → `precios_por_chat: false` · 21721/21722.
- H9 (semilla 1, id 0) → los 4 de hoy con los mismos valores (limpieza
  "$ 40.000" a "$ 50.000", extracción desde, corona solo Dentista C), más
  `a_evaluar: false` y los `…hasta_texto` en null · 21723/21724.
- H1-H5 (semillas 1+2, id 0) → 8 tratamientos: prótesis `rango` 300/500 mil;
  conducto `{a_evaluar: true}` sin el precio de Dentista C; arreglos rango
  30-45 mil con el `rango` propio de C; muela de juicio desde 65 mil sin
  `hasta_texto` · 21725/21726.
- H6 (semillas + `no_mostrar`) → `precios_por_chat: false` · 21727/21728.
- Limpieza hecha: 0 filas, `modo = mostrar`.

- **C2-C3 en el borrador del Cerebro ✅ 12/11 03:30 UTC** (tanda con opus1):
  el systemMessage publicado **no es el archivo armado**: 7 secciones vienen de
  `Preparar entrada` (`L.identidad`, `L.datos`, `L.tablas`, `L.fechas`,
  `L.tono`, `L.ejemplos`, `L.capa`, por el portugués). Por eso no se cargó el
  armado: se tomó el systemMessage publicado y se le aplicaron solo las
  diferencias de pipeline 4 (opus1), pipeline 10 y el renglón de precios del
  ruteo (33.433 → 36.264 caracteres, las 7 interpolaciones intactas). Lo cargó
  Codex (`setNodeParameter`, más la descripción de `Call 'Consultar
  precios'`). Verificado por Claude contra el respaldo: systemMessage y
  descripción iguales a los archivos; ningún otro nodo ni conexión cambió.
  updatedAt del borrador: 2026-11-12T03:30:12.578Z. Respaldos `…-0028.json`
  (antes) y `…-0030.json` (después).
- **Pendiente C4 (encontrado al cargar):** la línea "Precios:" de "Datos de la
  clínica" vive en `L.datos` (`Preparar entrada`, español y portugués), no en
  el systemMessage: el bloque `si precios` del archivo no llega a n8n. Para
  esta clínica (`mostrar`) no cambia nada. Para una clínica `no_mostrar`, hay
  que cambiar esa línea en `L.datos` (es y pt). Riesgo bajo mientras tanto: el
  pipeline 10 dice que no llame a la herramienta, y la herramienta igual
  devuelve `precios_por_chat: false`. Va a la etapa 6 o antes de la primera
  clínica `no_mostrar`.
- **Falta:** que opus1 cambie `Call 'Reagendar turno'` y, después, un solo
  Codex revisor (`high`) para los dos encargos.
- **`Consultar precios` publicado ✅ 12/11** (OK Dueño): activeVersionId
  `7b0809fa-64d4-4f05-a492-7c65bb9d4042`. Con la tabla vacía responde igual que
  antes (H8); el Cerebro publicado ignora los campos nuevos.
- **Cerebro:** opus1 cambió `Call 'Reagendar turno'` (updatedAt
  2026-11-12T03:31:45.080Z, respaldo después `…-0031.json`). Validar C: Codex
  `high` lanzado sobre los respaldos `-0028` → `-0030` → `-0031`, los dos
  encargos por separado.
- **Validar C ✅ 12/11 (vuelta 1):** Codex `high` sobre los respaldos: "Coincide"
  en los dos encargos (precios y reagendar). Riesgo marcado en el de opus1
  (patrón 37, pipeline 4 paso 6), pasado a opus1 para que lo clasifique.
- **Sigue:** prueba general con el bot (P0-P24 + `casos.md` entero, críticos
  2-3 veces), publicar el Cerebro con la tanda de opus1 (OK de Dueño), etapa 5
  y etapa 7 (casos nuevos a `casos.md`, documentar `Consultar precios` y el
  Cerebro, `acciones-para-vender.md`, archivar). C4 antes de la primera clínica
  `no_mostrar`.
- **Borrador del Cerebro, después de opus1 (12/11):** opus1 arregló su patrón
  37 (pipeline 4 paso 6 y `$fromAI` de `nuevo_dentista_id`); updatedAt
  2026-11-12T03:39:04.768Z, respaldo `…-0039.json`. Según su chequeo por
  script, el pipeline 10 y las 7 interpolaciones quedaron iguales. Visto por
  opus1: `AI Agent(reintento)` tiene un prompt viejo (25,8 mil caracteres) sin
  pipeline 10. Es código muerto: está en la cadena de grounding apagada y ningún
  nodo la alimenta (tema 3 de `hallazgos-documentacion.md`, anotado por opus1).
  No afecta a los precios; no se toca en este plan.
