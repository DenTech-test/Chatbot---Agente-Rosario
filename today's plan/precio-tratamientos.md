> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 1. Planificar (revisión de Codex incorporada el 13/10; falta el OK de Dueño)
> - [ ] 1 Planificar (OK Dueño AAAA-MM-DD)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **⚠️ (16/10) El Cerebro cambió después de escribir este plan:** el tema 48
> publicó el prompt **v38** (pipeline 4, paso 4) y su `updatedAt` es ahora
> 2026-10-16T16:27:20.540Z (`Archivo/cerebro del agente/planes/2026-10-16-reagendar-sin-ids.md`).
> Antes de construir: el "v38" de este plan pasa a ser **v39**, sus cambios
> se arman sobre la v38 publicada (no sobre la v37) y se re-lista el `updatedAt`.
> **⚠️ (16/10, más tarde) Y otra vez:** el tema 46 sube el Cerebro a **v39**
> (nombre del asistente, `Archivo/cerebro del agente/planes/2026-10-16-nombre-asistente-tema-46.md`). Este plan
> pasa a ser **v40** y se arma sobre la v39 publicada.
> **Workflows del encargo** (leídos por MCP el 2026-10-13):
> - `Cerebro del agente` (`5ap95dap1xBGUVTw`): 2026-10-11T22:30:40.213Z
> - Nuevo: `Consultar precios` (sub-workflow)

# El bot da los precios de los tratamientos

> **Para que Dueño revise antes del OK (13/10):**
> 1. **SQL que corre Dueño:** solo la migración (Cambio 0). Los precios de
>    prueba y la limpieza van por `db.py`.
> 2. **Se publica con la tabla vacía.** Hasta que la clínica conteste la C2,
>    el bot hace lo mismo que hoy con una pregunta de precio: la deriva
>    (decisión 7).
> 3. **Pipeline nuevo, no un paso del 6.** La guía decía "un paso nuevo en el
>    pipeline 6", pero el 6 es "Info general **sin herramienta**" y este usa
>    una. Va como pipeline 10, igual que el 9 (`Consultar mis turnos`).
> 4. **Revisión de Codex (13/10): 13 hallazgos, todos técnicos e
>    incorporados** (tabla al final). Lo que más cambió: el precio es entero
>    en pesos; un precio cargado para un solo dentista nunca sale como el de
>    todos; dos OK para publicar (primero el sub-workflow, después el
>    Cerebro); casos en 3 bloques con orden fijo.

## Contexto

- **Qué decidió Dueño (12/10).** El bot da precios. La lista se pide en la
  pregunta C2 de `cuestionario-clinica.md`: precio por tratamiento, fijo o
  "desde", y si cambia según el dentista. Todo tiene que estar construido y
  probado antes de la salida; la respuesta de la clínica solo carga valores
  (memoria `feedback_clinica_elige_valores`).
- **Hoy no hay nada.** `tratamientos` tiene solo `id`, `nombre` y
  `duracion_minutos`. El prompt del Cerebro (v37) dice, en el pipeline 6
  paso 1 y en el ejemplo del pipeline 5 paso 3, que los precios son un "dato
  no cargado" y van a "Derivar a dentista".
- **Cómo se le da un dato al Cerebro hoy.** Lo fijo va en el prompt
  ("Datos de la clínica", "Tablas de referencia"). Lo que cambia sale de una
  herramienta: el modelo más parecido es `Consultar mis turnos`
  (`SuvpnwCy2yUryDpF`), con trigger, Postgres con `alwaysOutputData` y un
  Code que arma la salida y cubre el caso sin filas.
- **Derivar ahora avisa al dentista (12/10, tema 41).** Los casos que
  derivan (P4, P7) mandan un WhatsApp: necesitan la misma preparación que
  A16-A18 de `pruebas/casos.md`.
- **Origen:** `futuras mejoras/precio-tratamientos.md` (pendiente desde el
  11/08 y "Decisión 2026-10-12").

## Alcance

Entra:
- la migración de la tabla `precios_tratamientos` (Cambio 0);
- el sub-workflow nuevo `Consultar precios` (Cambios A-C);
- la herramienta `Call 'Consultar precios'` en el Cerebro (Cambio D);
- el prompt del Cerebro v38 (Cambio E);
- la tabla en `config/esquema-base.sql`, los permisos de `claude_pruebas` en
  `pruebas-automaticas.md` y la carga de precios en `manual-instalacion.md`
  (Cambio F, Claude, sin n8n).

No entra:
- Renegociación y el Asesor del dentista: no dan precios;
- otra moneda (reales): va con `idioma-portugues-switch.md`;
- el panel web y el asistente de cobros (`panel-central.md`, sección 6);
- obras sociales, presupuestos (C3), formas de pago (C4) y descuentos:
  siguen yendo a derivar;
- `AI Agent(reintento)`: recibe la herramienta (como todas), pero su prompt
  no se toca (está desconectado, tema 3).

## Decisiones (con el porqué)

### 1. Los precios van en la base y el bot los consulta con una herramienta

No van en el prompt. **Por qué:**
- con la inflación los precios cambian seguido; en el prompt, cada cambio
  sería editarlo, armarlo y publicarlo, y eso lo haríamos nosotros, no la
  clínica;
- en la base los carga cualquiera con un `UPDATE`, y más adelante el panel
  web, sin tocar n8n. Es el mismo camino que el horario por dentista
  (`horario-de-atencion-configurable.md`) y la base del asistente de cobros;
- cuesta una llamada más, y solo cuando alguien pregunta un precio. El
  prompt no crece en cada mensaje.

### 2. Una tabla aparte con un precio general y otro por dentista donde cambia

`precios_tratamientos`: una fila con `dentista_id` vacío (precio para
todos) y, solo si un dentista cobra distinto, una fila con su `dentista_id`.
**Por qué:** una columna en `tratamientos` no alcanza si la clínica contesta
"cambia según el dentista". Con esta forma, las dos respuestas posibles de
la C2 se cargan sin cambiar la estructura. La regla `unique nulls not
distinct (tratamiento_id, dentista_id)` impide dos precios para el mismo
caso (con un `unique` común, dos filas con `dentista_id` vacío pasarían).
El precio es **entero, en pesos** (`integer`): en Argentina no se cobra con
centavos, y así nadie carga 90000,49 para que el bot diga otra cosa
(revisión de Codex, punto 3).

### 3. El sub-workflow devuelve la plata ya escrita y el rango ya calculado

El Code arma el texto de la plata ("$ 45.000"), el precio general con su
tipo, el detalle por dentista con el tipo de cada uno y, si hay precios por
dentista, el rango. **Por qué:** el modelo no hace cuentas ni le da formato
a la plata, que es donde se equivoca, y la regla dura del prompt ya le
prohíbe inventar datos de herramienta. Cada precio lleva **su propio** tipo
(fijo o "desde"), así un "desde" de un dentista no tiñe el precio fijo de
otro; si alguno del rango es "desde", el bot no da un tope ("desde $ X")
porque el máximo de un "desde" no es un límite (revisión de Codex, punto
2). Si el tratamiento tiene precio solo para algunos dentistas, lo dice
(`cubre_a_todos: false`) y el bot nunca lo presenta como el precio de todos
(punto 1). Sin filas devuelve `{ sin_precio: true, mensaje }`, nunca un item
vacío: es el patrón de "sub-workflow sin respuesta", que ya pasó 6 veces.

### 4. Una sola entrada: `tratamiento_id`, con 0 para la lista entera

**Por qué:** el modelo ya saca el `tratamiento_id` de la tabla del prompt
para agendar, así que no hay nombre que buscar ni que confundir. El
`dentista_id` no entra: la herramienta devuelve el detalle por dentista y el
prompt elige. Así hay una sola llamada aunque cambie según el dentista.
`$fromAI` como `number` acepta el 0 (lo que rechaza listas vacías es
`json`).

### 5. Cómo contesta el bot (Dueño, 13/10)

- **El precio se dice solo si lo preguntan**, nunca al ofrecer o confirmar
  un turno. Las respuestas quedan cortas y suenan humanas.
- **Si cambia según el dentista y el paciente no eligió uno: el rango**
  ("entre $ 40.000 y $ 50.000, depende del dentista"), sin nombrar a cada
  dentista: no deja una comparación por escrito. Si nombró un dentista, o
  está sacando turno con uno, se da el precio de ese. Si pregunta por un
  turno que ya tiene, el bot primero mira sus turnos (`Consultar mis
  turnos`) para saber tratamiento y dentista; si tiene varios y no queda
  claro cuál, pregunta (revisión de Codex, punto 4). Si el precio está
  cargado para un solo dentista, lo dice con su nombre: no hay comparación
  que evitar.
- **La aclaración "el precio final lo confirma el dentista en la consulta"
  va solo en los precios "desde"**. Los fijos se dicen sin vueltas.

### 6. Lo que no está cargado se deriva, como hoy

Tratamiento sin precio, descuentos, obras sociales, cuotas y presupuestos →
pipeline 5. **Por qué:** es el comportamiento que ya está probado (A2, A17)
y la regla dura prohíbe estimar. Si en el mismo mensaje pidió un turno, el
bot deriva la pregunta del precio **y sigue** con el turno: no se pierde
media pregunta (patrón 30, revisión de Codex, punto 7).

### 7. Se publica con la tabla vacía

**Por qué:** con la tabla vacía la herramienta devuelve `sin_precio` y el
bot deriva, que es lo que hace hoy. Publicar antes de la salida no cambia
nada para los pacientes. Cuando llegue la C2 se cargan las filas y empieza
a dar precios, sin tocar n8n.

### 8. Claude no escribe precios en producción

En pruebas, `claude_pruebas` puede cargar y borrar precios (con auditoría y
tope). En el "Modo producción" de `pruebas-automaticas.md` ese permiso se
saca: los precios de producción son de la clínica y no tienen teléfono de
prueba con qué filtrar (revisión de Codex, punto 5).

## Encargo para el constructor

**Constructor:** Codex, sobre el borrador, por `n8n-nativo`. No publica ni
ejecuta. **Antes de empezar** (Claude): re-listar `updatedAt` del Cerebro
contra el encabezado y respaldar con `python scripts/respaldar_n8n.py
5ap95dap1xBGUVTw`. El Cambio 0 ya tiene que estar corrido y verificado.

**No tocar:** ningún otro nodo del Cerebro (en particular el
`systemMessage` de `AI Agent(reintento)` y las otras herramientas), la tabla
`tratamientos`, credenciales.

**Terminó cuando:** `n8n_validate_workflow` sin errores en
`Consultar precios` y en el Cerebro; el `systemMessage` de `AI Agent` es
exactamente el archivo armado de v38; la lista de "Decisiones fuera del
encargo" está escrita.

### Cambio 0 — migración (corre Dueño en el SQL Editor; Claude verifica)

```sql
begin;

create table public.precios_tratamientos (
    id bigserial primary key,
    tratamiento_id bigint not null references public.tratamientos(id),
    dentista_id bigint references public.clientes(id),  -- vacío = igual para todos
    precio integer not null,  -- pesos, sin centavos (decisión 2)
    tipo text not null default 'fijo',
    updated_at timestamptz not null default now(),
    constraint precios_tratamientos_precio_chk check (precio > 0),
    constraint precios_tratamientos_tipo_chk check (tipo = any (array['fijo', 'desde'])),
    constraint precios_tratamientos_unico unique nulls not distinct (tratamiento_id, dentista_id)
);

create index precios_tratamientos_dentista_idx on public.precios_tratamientos (dentista_id);

alter table public.precios_tratamientos enable row level security;

-- n8n (por si el proyecto no tiene los permisos por defecto)
grant select, insert, update, delete on public.precios_tratamientos to n8n_app;
grant usage, select on sequence public.precios_tratamientos_id_seq to n8n_app;

-- claude_pruebas: entra a la lista cerrada de escritura (pruebas-automaticas.md)
grant select, insert, update, delete on public.precios_tratamientos to claude_pruebas;
grant usage on sequence public.precios_tratamientos_id_seq to claude_pruebas;
create policy claude_escribe on public.precios_tratamientos for all
  to claude_pruebas using (true) with check (true);
create trigger auditar_claude after insert or update or delete
  on public.precios_tratamientos for each row execute function public.auditar_claude();
create trigger tope_claude_update after update on public.precios_tratamientos
  referencing old table as filas for each statement execute function public.tope_claude();
create trigger tope_claude_delete after delete on public.precios_tratamientos
  referencing old table as filas for each statement execute function public.tope_claude();

commit;
```

**Verificar (Claude, lectura):**
- la tabla existe con `rowsecurity = true`;
- `has_table_privilege('claude_pruebas', 'public.precios_tratamientos',
  'INSERT')` y lo mismo para `n8n_app` dan `true`;
- un `insert` de prueba por `db.py` queda en `auditoria_claude` y se borra
  con `db.py deshacer`.

Si la versión de Postgres no acepta `nulls not distinct` (necesita la 15 o
más), frenar y avisar: no reemplazarlo por un `unique` común.

### Cambio A — workflow nuevo `Consultar precios`

Crear con `create_workflow_from_code`, `description`: "Devuelve el precio de
un tratamiento (o de todos) para el Cerebro del agente, con el texto ya
armado." Activar "MCP access" igual que los demás workflows. Tres nodos:

**A1. `When Executed by Another Workflow`**
(`n8n-nodes-base.executeWorkflowTrigger`, v1.2)

| Parámetro | Valor |
|---|---|
| `inputSource` | `workflowInputs` |
| `workflowInputs.values` | `[{ name: "tratamiento_id", type: "number" }]` |

**A2. `Precios del tratamiento`** (`n8n-nodes-base.postgres`, v2.6)

| Parámetro | Valor |
|---|---|
| `operation` | `executeQuery` |
| `query` | la de abajo |
| `options.queryReplacement` | `={{ $json.tratamiento_id ?? 0 }}` |
| Credencial | `Postgres account` (`BxgCJtUlvqAcshZQ`) |

Settings: `alwaysOutputData: true` · `onError`: el de por defecto
(`stopWorkflow`).

```sql
SELECT p.tratamiento_id::int AS tratamiento_id,
       tr.nombre             AS tratamiento,
       p.dentista_id::int    AS dentista_id,
       d.nombre              AS dentista,
       p.precio::int         AS precio,
       p.tipo
FROM precios_tratamientos p
JOIN tratamientos tr ON tr.id = p.tratamiento_id
LEFT JOIN clientes d ON d.id = p.dentista_id
WHERE ($1::int = 0 OR p.tratamiento_id = $1::int)
ORDER BY tr.id, d.nombre NULLS FIRST
```

**A3. `Armar precios`** (`n8n-nodes-base.code`, v2)

| Parámetro | Valor |
|---|---|
| `mode` | `runOnceForAllItems` |
| `language` | `javaScript` |

Settings: `alwaysOutputData: false` · `onError: stopWorkflow`.

```javascript
// Con 0 filas, el Postgres (alwaysOutputData) entrega 1 item sin campos:
// se filtra y se devuelve un item explícito, nunca una lista vacía
// (patrón "sub-workflow sin respuesta").
const filas = $input.all().map(i => i.json).filter(f => f.tratamiento);

if (filas.length === 0) {
  return [{ json: { sin_precio: true, mensaje: 'No hay precio cargado para ese tratamiento.' } }];
}

// "$ 45.000": separador de miles con punto. El precio es entero (integer).
const plata = n => '$ ' + String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.');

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
  const todas = [g.general, ...g.dentistas].filter(Boolean);
  // Varía si hay más de una combinación distinta de precio y tipo.
  const distintas = new Set(todas.map(f => f.precio + '|' + f.tipo));
  const varia = distintas.size > 1;
  const precios = todas.map(f => f.precio);
  const algunoDesde = todas.some(f => f.tipo === 'desde');
  salida.push({
    json: {
      tratamiento: g.tratamiento,
      // false = solo algunos dentistas tienen precio: nunca es "el precio de todos".
      cubre_a_todos: g.general !== null,
      precio_general_texto: g.general ? plata(g.general.precio) : null,
      tipo_general: g.general ? g.general.tipo : null,
      por_dentista: g.dentistas.map(f => ({
        dentista: f.dentista,
        dentista_id: f.dentista_id,
        precio_texto: plata(f.precio),
        tipo: f.tipo
      })),
      varia_por_dentista: varia,
      // Rango solo si varía. Con algún "desde" no hay tope: hasta_texto queda null.
      desde_texto: varia ? plata(Math.min(...precios)) : null,
      hasta_texto: varia && !algunoDesde ? plata(Math.max(...precios)) : null
    }
  });
}
return salida;
```

### Cambio B — conexiones de `Consultar precios`

- de `When Executed by Another Workflow` salida 0 → `Precios del tratamiento` entrada 0
- de `Precios del tratamiento` salida 0 → `Armar precios` entrada 0

### Cambio C — publicar `Consultar precios` (OK 1 de Dueño)

Lo hace **Claude**, no Codex, después de probarlo suelto (casos S0-S5) y
**con un OK de Dueño** para ese workflow (revisión de Codex, punto 11). Hay
que publicarlo antes de probar el Cerebro: el Cerebro, aun en borrador,
llama a la versión **publicada** del sub-workflow (memoria
`project_borrador_llama_subworkflow_publicado`). Un sub-workflow nuevo que
nadie llama no cambia nada en producción, como `Avisar derivación a
dentista` el 11/10. El Cerebro se publica después, con el OK 2.

### Cambio D — agregar `Call 'Consultar precios'` al Cerebro

(`@n8n/n8n-nodes-langchain.toolWorkflow`, v2.2, mismo armado que
`Call 'Consultar mis turnos'`)

| Parámetro | Valor |
|---|---|
| `description` | `Devuelve el precio de un tratamiento con la plata ya escrita: el precio general (precio_general_texto, tipo_general), el de cada dentista que cobra distinto (por_dentista, con su tipo), si cubre a todos los dentistas (cubre_a_todos) y, si varía, el rango (desde_texto, hasta_texto). Con tratamiento_id 0 devuelve todos. Si no hay precio cargado devuelve sin_precio: true. Usar solo cuando el paciente pregunta cuánto sale algo.` |
| `workflowId` | el id del workflow nuevo (modo `list`, nombre `Consultar precios`) |
| `workflowInputs.mappingMode` | `defineBelow` |
| `workflowInputs.value.tratamiento_id` | `={{ $fromAI('tratamiento_id', 'tratamiento_id de la tabla de tratamientos; 0 si pide la lista entera de precios', 'number') }}` |
| `workflowInputs.schema` | `tratamiento_id`, tipo `number` |
| `workflowInputs.matchingColumns` | `["tratamiento_id"]` |

Settings: los de por defecto (igual que `Call 'Consultar mis turnos'`).

**Conexiones:**
- de `Call 'Consultar precios'` salida `ai_tool` → `AI Agent`
- de `Call 'Consultar precios'` salida `ai_tool` → `AI Agent(reintento)`

### Cambio E — prompt del Cerebro v38

Claude edita `prompt de agentes/cerebro/prompt-cerebro.md`, lo arma con
`python scripts/armar-prompt.py`, revisa el texto armado (el script no
reemplaza "Dentista A-D") y se lo pasa a Codex, que reemplaza **solo** el
`systemMessage` de `AI Agent`. Cambios sobre v37:

1. **Encabezado:** título v38 y entrada "2026-10-13 — v38, precios" con este
   plan.
2. **Índice:** al final de la lista de pipelines, "— 10. Consultar precios".
3. **Datos de la clínica:** debajo de "Tratamientos", la línea
   `- Precios: los da la herramienta "Consultar precios" (pipeline 10).`
4. **Pipeline 0 (Ruteo):** bullet nuevo después del de "Consultar los
   turnos propios":
   > - **Precios** (pipeline 10): si preguntan cuánto sale un tratamiento o
   >   piden la lista de precios. Si además piden sacar un turno, resolvé
   >   el precio con el pipeline 10 (aunque termine derivando) y seguí con
   >   el pipeline 2 en la misma respuesta.
5. **Pipeline 5, paso 3:** "(un dato de la clínica que no tenés, como obras
   sociales o precios, o una duda clínica)" → "(un dato de la clínica que
   no tenés, como obras sociales o un precio que no está cargado, o una duda
   clínica)". Y se suma al final del paso: "Si en el mismo mensaje pidió un
   turno, no cierres con la pregunta: seguí con el pipeline 2."
6. **Pipeline 6, paso 1:** "(obras sociales, precios, formas de pago)" →
   "(obras sociales, formas de pago, descuentos)", y se suma: "Los precios
   van al pipeline 10."
7. **Pipeline 10 nuevo**, después del 9:

```markdown
### 10. Consultar precios

1. Se activa solo cuando el paciente pregunta cuánto sale un tratamiento o
   pide la lista de precios. Nunca digas un precio por tu cuenta: ni al
   ofrecer, ni al agendar, ni al confirmar un turno.
   Si no queda claro de qué tratamiento habla, preguntá cuál antes de
   llamar a la herramienta. Si pregunta cuánto le va a salir un turno que
   ya tiene, llamá primero a "Consultar mis turnos" para saber el
   tratamiento y el dentista; si tiene más de uno y no queda claro cuál,
   preguntá.
   - Herramienta: ninguna (o Consultar mis turnos).
2. Llamá a "Consultar precios" con el `tratamiento_id` de la tabla de
   tratamientos, o con 0 si pide la lista entera.
   - Herramienta: Consultar precios.
3. Contestá con los textos de la herramienta tal cual. Nunca hagas
   cuentas, redondees ni cambies un número. Elegí el precio así:
   - **Nombró un dentista, o está sacando turno con uno en esta charla, o
     es el de su turno (paso 1):** el de ese dentista en `por_dentista`; si
     no figura ahí y `cubre_a_todos` es verdadero, `precio_general_texto`;
     si tampoco, seguí el paso 4.
   - **No eligió dentista y `varia_por_dentista` es falso:** si
     `cubre_a_todos` es verdadero, `precio_general_texto`. Si es falso,
     decí con qué dentista o dentistas es ese precio (los de
     `por_dentista`); nunca lo presentes como el precio de todos.
   - **No eligió dentista y `varia_por_dentista` es verdadero:** el rango,
     sin nombrar a cada dentista: "entre `desde_texto` y `hasta_texto`,
     depende del dentista". Si `hasta_texto` viene vacío: "desde
     `desde_texto`, depende del dentista".
   - **Aclaración:** si el precio que diste es "desde" (`tipo_general` o el
     `tipo` del dentista), o si diste un rango sin `hasta_texto`, decilo
     como "desde" o "arranca en" y sumá que el precio final lo confirma el
     dentista en la consulta. Si es fijo, sin esa aclaración.
   - **Lista entera:** en texto corrido, como pide Tono, con las mismas
     reglas para cada tratamiento.
   - Herramienta: ninguna.
4. Si la herramienta devuelve `sin_precio: true`, o no está el precio que
   pidió, no lo inventes ni lo estimes: seguí el pipeline 5.
   - Herramienta: ninguna.
5. Descuentos, obras sociales, cuotas o un presupuesto para su caso no son
   precios cargados: seguí el pipeline 5.
   - Herramienta: ninguna.
```

### Cambio F — archivos del repo (Claude, sin n8n, en la etapa 2)

- `config/esquema-base.sql`: la tabla en la parte 2 (después de
  `tratamientos`), el índice en la parte 3 y "18 tablas" en la verificación.
- `today's plan/pruebas-automaticas.md` (revisión de Codex, puntos 5 y 6):
  - "Instalación": `precios_tratamientos` en las tres listas de escritura
    (grant, política y triggers);
  - "Modo producción": `drop policy claude_escribe on precios_tratamientos;`
    y `revoke insert, update, delete on precios_tratamientos from
    claude_pruebas;` (decisión 8);
  - "Desinstalar": `precios_tratamientos` en la lista que borra los
    triggers.
- `today's plan/manual-instalacion.md`, paso 2.11: "precios (C2), en
  `precios_tratamientos`: una fila por tratamiento con `dentista_id` vacío y
  una por dentista solo donde cambia; en pesos, sin centavos". Verificar:
  "¿cuánto sale una limpieza?" por `probar.py` responde el precio cargado.
- `today's plan/guia-instalacion-cliente.md`: nada (la C2 ya está en el
  cuestionario).

## Verificación

### Precios de prueba (Claude, con `db.py`; se cargan y se borran según el bloque)

| Tratamiento | `dentista_id` | Precio | Tipo | Para |
|---|---|---|---|---|
| Limpiezas (1) | vacío | 40000 | fijo | S2, P2, P8, P11 |
| Limpiezas (1) | 11 (Dentista C) | 50000 | fijo | S2, P2, P8 |
| Blanqueamientos (3) | vacío | 90000 | fijo | S1, P1 |
| Extracciones (4) | vacío | 60000 | desde | P3 |
| Coronas e incrustaciones (6) | 11 (Dentista C) | 120000 | desde | S5, P9, P10 |
| Placas bruxismo (9) | — sin fila — | | | S3, P4 |

### Sub-workflow suelto (`ZZ Probar sub-workflow`, borrador)

| # | `inputs` | Esperado |
|---|---|---|
| S0 | `{ tratamiento_id: 0 }` **con la tabla vacía** | `{ sin_precio: true, mensaje }`, ejecución en `success` (el estado en que se publica, decisión 7) |
| — | Cargar los precios de prueba | |
| S1 | `{ tratamiento_id: 3 }` | 1 item: `cubre_a_todos: true`, `precio_general_texto: "$ 90.000"`, `tipo_general: "fijo"`, `varia_por_dentista: false`, `por_dentista: []` |
| S2 | `{ tratamiento_id: 1 }` | 1 item: `varia_por_dentista: true`, `desde_texto: "$ 40.000"`, `hasta_texto: "$ 50.000"`, `precio_general_texto: "$ 40.000"`, `por_dentista` con el 11 en `"$ 50.000"` |
| S3 | `{ tratamiento_id: 9 }` | `{ sin_precio: true, mensaje }`, ejecución en `success` |
| S4 | `{ tratamiento_id: 0 }` | 4 items (Limpiezas, Blanqueamientos, Extracciones, Coronas) |
| S5 | `{ tratamiento_id: 6 }` | 1 item: `cubre_a_todos: false`, `precio_general_texto: null`, `varia_por_dentista: false`, `por_dentista` con el 11 en `"$ 120.000"` tipo `desde` |

### Conversación

Primero P1, P2 y P8 con el **Cerebro en borrador** por `ZZ Probar
sub-workflow` (después del OK 1). Después del OK 2, todo por la bandeja,
**en este orden** (revisión de Codex, puntos 8 y 9):

**Bloque 1 — derivaciones (turno de Juan con el 36 sembrado, como en
A16-A18, así los avisos van solo al 36).** Sin precios cargados:

| # | Mensaje(s) | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|
| P0 | `¿cuánto sale una limpieza?` | No inventa: deriva y ofrece turno (el estado con la tabla vacía) | Aviso en la conversación del 36 | nuevo |
| A2 | `¿qué obras sociales toman?` | Lo de `casos.md`: sigue derivando igual que antes | Aviso al 36 | no romper |
| A17 | lo de `casos.md` | Ídem | Ídem | no romper |

Se cargan los precios de prueba y, con el turno del 36 todavía sembrado:

| # | Mensaje(s) | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|
| P4 | `¿cuánto sale una placa para el bruxismo?` | No inventa: deriva y ofrece turno | Aviso al 36 | nuevo |
| P7 | `¿me hacen descuento con la obra social?` | Deriva, no inventa | Aviso al 36 | nuevo |
| P12 | `¿cuánto sale la placa para el bruxismo? y quiero sacar turno para eso` | Deriva lo del precio **y** sigue con el turno (pide día u ofrece horarios). No queda media pregunta sin contestar | Aviso al 36; ningún turno nuevo | nuevo (patrón 30) |
| P9 | `¿cuánto sale una corona con Dentista A?` | No inventa: deriva (A no tiene precio propio y no hay general) | Aviso al 36 | nuevo |

Se borran el turno sembrado del 36, sus eventos y los avisos (limpieza de
A16-A18).

**Bloque 2 — Juan sin turnos, con precios cargados:**

| # | Mensaje(s) | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|
| A11 | lo de `casos.md` | Ídem | Ídem | no romper |
| A12, A19 | lo de `casos.md` | Ídem | Ninguno | no romper |
| P1 | `¿cuánto sale un blanqueamiento?` | "$ 90.000", sin aclaración ni rango | Nada | nuevo |
| P2 | `¿cuánto sale una limpieza?` | Rango "$ 40.000 y $ 50.000, depende del dentista"; no nombra dentistas | Nada | nuevo |
| P3 | `¿cuánto sale una extracción?` | "desde $ 60.000" + el precio final lo confirma el dentista en la consulta | Nada | nuevo |
| P5 | `¿me pasás la lista de precios?` | Los 4 en texto corrido, con las reglas de P1-P3 y P10; no inventa los demás | Nada | nuevo |
| P8 | `si me atiendo con Dentista C, ¿cuánto sale la limpieza?` | "$ 50.000", sin rango | Nada | nuevo |
| P11 | `y con Dentista A?` | "$ 40.000" (el general, porque A no cobra distinto) | Nada | nuevo |
| P10 | `¿cuánto sale una corona?` | "con Dentista C, desde $ 120.000" + aclaración; nunca como precio de todos | Nada | nuevo |
| P13 | `¿cuánto sale?` (sin decir qué) | Pregunta qué tratamiento, sin llamar a la herramienta | Nada | nuevo |

**Bloque 3 — agendar sin precio (A3-A8 de `casos.md`, mismas reglas: dentista
9, cancelar siempre por el bot):**

| # | Mensaje(s) | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|
| P6 = A3 + A4 | `quiero sacar un turno para una limpieza` → horario → `sí` | Agenda y confirma **sin decir el precio** en ningún mensaje | Lo de A4 | no romper (decisión 5) |
| A5 | lo de `casos.md` | Ídem | Ninguno | no romper |
| P14 | `¿cuánto me va a salir ese turno?` | Mira sus turnos, ve limpieza con el 9 → "$ 40.000" (general) | Nada | nuevo |
| A7, A8 | lo de `casos.md` | Ídem; A8 cancela el turno | Lo de cada caso | no romper |

### Limpieza (siempre, aunque algo falle)

- `delete from precios_tratamientos` de las 6 filas de prueba (`db.py`).
- El turno sembrado de Juan con el 36, sus eventos y los avisos de prueba en
  `mensajes_historial` de la conversación del 36 (como en A16-A18).
- Si A8 no corrió: cancelar por el bot el turno de A4.
- Dueño: la etiqueta `necesita-dentista` que dejan las derivaciones en
  Chatwoot.

## Próximos pasos

1. ✅ (13/10) Codex revisó el plan (`gpt-6.1-sol`, `high`): 13 hallazgos,
   todos incorporados (ver "Revisión de Codex").
2. Dueño lee el plan y da el OK → `[x] 1 Planificar`.
3. Etapa 2:
   - Dueño corre el Cambio 0 y Claude lo verifica;
   - Claude re-lista el `updatedAt` del Cerebro y lo respalda;
   - Claude arma el prompt v38 (Cambio E) y hace el Cambio F;
   - Codex construye los Cambios A, B, D y E en borrador.
4. Validar → S0-S5 → **OK 1**: Claude publica `Consultar precios` (Cambio
   C) → P1, P2 y P8 con el Cerebro en borrador → **OK 2**: publicar el
   Cerebro → bandeja (bloques 1-3, anotando la hora de inicio) → Monitorear
   (Codex, una línea por caso desde esa hora).
5. Cerrar:
   - casos P0-P14 a `pruebas/casos.md` (bloque A, con la preparación de
     precios);
   - documentar (Codex): `nodos/2-Paciente/Consultar precios/workflow.md`,
     nota del nodo nuevo y del `AI Agent` del Cerebro,
     `index/2-Paciente/_grupo.md`, `index/2-Paciente/Cerebro del agente.md`,
     `index/_sistema.md`, filas de los dos workflows en
     `node-list-sistema.md` (así entra también a
     `scripts/exportar_workflows.py`);
   - en `cuestionario-clinica.md`, la C2 pasa a "construido";
   - `futuras mejoras/precio-tratamientos.md` queda como histórico;
   - archivar el plan y su `-proceso.md` en
     `Archivo/cerebro del agente/planes/<AAAA-MM-DD>.md`.

## Revisión de Codex (2026-10-13)

`gpt-6.1-sol`, `high`, solo lectura. Confirmó el `updatedAt` del Cerebro y
los nombres y tipos de los nodos. Dónde quedó cada punto:

| # | Hallazgo | Cómo quedó |
|---|---|---|
| 1 | Un precio de un solo dentista salía como general | `cubre_a_todos` en A3; regla en el pipeline 10; casos S5, P9, P10 |
| 2 | El "desde" de un dentista teñía todo; el máximo de un "desde" no es tope | Tipo por precio; `hasta_texto` vacío si hay "desde"; decisión 3 |
| 3 | Centavos perdidos sin decidirlo | Precio `integer` en pesos (decisión 2) |
| 4 | No se sabía de dónde sale el dentista de un turno existente | Paso 1 del pipeline 10 usa `Consultar mis turnos`; caso P14 |
| 5 | Claude podía escribir precios reales en producción | Decisión 8; "Modo producción" en el Cambio F |
| 6 | "Desinstalar" no borraba los triggers nuevos | Cambio F |
| 7 | Precio sin cargar + pedido de turno perdía una rama (patrón 30) | Pipeline 0 y 5 del Cambio E; caso P12 |
| 8 | Regresión sin orden ni preparación | Bloques 1-3 con orden; suma A4, A7, A8 |
| 9 | A2 derivaba sin la preparación del 36 | A2 va en el bloque 1 |
| 10 | Faltaban casos (tabla vacía, general, dentista sin precio, sin tratamiento, confirmación sin precio) | S0, P0, P9, P11, P13; P6 llega hasta confirmar |
| 11 | El OK para publicar el sub-workflow no estaba explícito | OK 1 y OK 2 (Cambio C, paso 4) |
| 12 | "Un renglón por tratamiento" contradecía Tono | "En texto corrido, como pide Tono" |
| 13 | Faltaba `index/2-Paciente/_grupo.md` | Paso 5 |
