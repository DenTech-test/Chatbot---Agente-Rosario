> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 2. Construir (29/10: paso 1, la migración, ✅; siguen los pasos 2-5 del `## Encargo conjunto`)
> - [x] 1 Planificar (OK Dueño 2026-10-29; los valores se cargan cuando la clínica conteste)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo (conjunto con `asignar-dentista.md`):** tabla de `## Encargo conjunto`, con su `updatedAt` del 29/10 (Cerebro, `Agendar turno`, `Sincronizar turno con Calendar`, `Consultar agenda propia`, `Consultar disponibilidad` y el nuevo `Guardar obra social`). `Agendar turno (dentista)` sale de la lista: lo cubre el trigger de la base.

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

### 9. Se construye sin las respuestas, sin agente aparte y sin cargar el prompt (29/10, Dueño)

La reunión del 28/10 no dejó valores. Se construye igual: esta clínica queda
en `modo = 'sin_configurar'` (lo de hoy) y, cuando conteste, solo se cargan
los valores y la lista. Si nunca la usa, queda armado para la próxima clínica.

Se evaluó un agente aparte "de obras sociales" que el Cerebro llamara como
tool, y se descartó: son dos llamadas a OpenAI en vez de una (más caro y más
lento), y la obra social está metida en la charla del turno (se pregunta con
el nombre; si no la aceptan, se ofrece otro dentista según los horarios), que
la sigue llevando el Cerebro porque es el que ve la conversación.

Lo que sí se pide al diseño:
- **Quién toma qué lo decide la base, no el prompt:** la aceptación por
  dentista sale de `Guardar obra social` (decisión 3). El prompt no lleva
  reglas por obra social.
- **Con la función apagada no se gasta:** con `sin_configurar` o
  `no_trabaja`, el contexto no trae la línea de la lista y las instrucciones
  de obra social no cargan al bot. Cómo se logra (texto condicionado por
  clínica al armar el prompt, o una regla corta "sin línea de obras sociales,
  lo de hoy") lo propone la revisión de Codex, cuidando el caché (el prompt
  tiene que ser el mismo en cada mensaje de una clínica).
- La prueba cubre las dos posiciones: apagada (igual que hoy) y prendida con
  valores de ejemplo (B1-B7 con marcadores).

## Revisión de Codex (29/10) y qué se decidió

Revisó este plan y `asignar-dentista.md` juntos (alto, solo lectura; no pudo
leer la base en vivo, solo `esquema-base.sql` y las consultas de n8n). Vale
para los dos planes; `asignar-dentista.md` apunta acá. Cada punto, con lo
que se hace:

1. **Base de la tanda:** el borrador actual del Cerebro
   (`ea745856-ced6-490e-ba19-1c751ea19d9e`, 27/10 22:38 UTC: v42 + Luna) y
   los borradores actuales de los dos `Agendar turno`. "Encima de v42" no es
   restaurar nada. Respaldo y comparación de versiones antes de construir.
2. **Un solo encargo conjunto, completo:** SQL, parámetros, tipos de nodo,
   mapeos, conexiones una por una, respuestas de error y cuándo terminó. Sin
   "depende de la reunión" ni "`Preparar entrada` o `Edit Fields`".
   `Insertar turno` usa mapeo de columnas: el encargo dice de dónde sale la
   obra social.
3. **Orden de las reglas:** primero quién puede atender (hace el
   tratamiento, se muestra a pacientes, toma la obra social si corresponde) y
   recién después la preferencia (dentista nombrado, el de siempre, primero
   libre). Si el elegido no toma la obra social, el bot lo explica y ofrece
   particular u otro dentista; nunca lo cambia sin decirlo. La base devuelve
   los ids que pueden atender.
4. **Reagendar no cambia de dentista** (`Reagendar turno` no puede: no recibe
   `dentista_id`). En esta tanda el pipeline 4 deja de ofrecer otro dentista;
   si el paciente lo pide, se le dice que con otro dentista es un turno
   nuevo. El problema ya existe hoy (confirmado en n8n el 29/10): el
   arreglo completo tiene su plan, `today's plan/reagendar-con-otro-dentista.md`.
5. **Prompt por clínica, armado con módulos:** `armar-prompt.py` recibe la
   configuración de la clínica y arma una sola versión con el módulo que
   corresponde a cada modo (`sin_configurar` = lo de hoy, `no_trabaja`,
   `informa`, `pide`; `preguntar` = lo de hoy, `mismo_dentista`,
   `primero_libre`). Queda fijo por clínica, así el caché sigue andando.
   **Consecuencia:** prender o cambiar un modo no es solo un `UPDATE` en la
   base; es cambiar la fila y volver a armar y cargar el prompt (paso
   "activar perfil", lo hace Claude). Con un n8n por clínica, cada una ya
   tiene su prompt.
6. **Con obra social apagada (`sin_configurar` o `no_trabaja`) la tool no se
   conecta:** su descripción también carga al bot. Es parte del mismo paso
   de activar.
7. **Sin la lista entera en el contexto:** reemplaza la decisión 4. La tool
   pasa a ser una sola con tres operaciones: `consultar` (no escribe; busca
   una o lista las aceptadas), `guardar` y `reconfirmar`. "¿Trabajan con
   IOMA?" no guarda nada en el paciente. En el contexto va solo la obra
   social del paciente con su resultado ya calculado (si la toman y qué
   dentistas). Cuesta una llamada más cuando preguntan, a cambio de que
   siempre conteste la base.
8. **`no_trabaja` no es `sin_configurar`:** el primero contesta "no
   trabajamos con obras sociales, se atiende como particular"; el segundo
   deriva, como hoy.
9. **Cómo se cargan las aceptadas:** cada obra social va en una fila para
   todos **o** en filas por dentista, nunca mezcladas (se controla al
   cargar). Los alias apuntan a un nombre único; si lo que escribió el
   paciente coincide con dos, la tool lo devuelve para preguntar. Los
   resultados traen ids y dejan afuera a los dentistas que no se muestran a
   pacientes.
10. **La obra social del paciente no es la del turno:** venir como
    particular a un turno no borra la del paciente. El encargo define qué
    pasa con el número al cambiar de obra social o si viene vacío, la
    respuesta a "sí" cuando ya estaba guardada, entrada vacía, ambigua y
    cliente inexistente. `cliente_id` y `origen` los fija el workflow, no el
    modelo.
11. **El turno guarda la obra social y el número** (los dos, como quedaron
    al agendar), y los usan los dos caminos de Calendar (crear y
    actualizar; hoy el de actualizar solo cambia fecha y hora). Se definen
    también reactivar un turno en `error`, los vacíos y particular, y que
    reagendar no los pise.
12. **"Dentista de siempre" con la consulta exacta escrita:** próximo turno
    confirmado por un lado, último turno pasado válido por el otro (hoy un
    turno futuro cancelado puede ganar), el límite de 24 meses aplicado al
    último, y qué pasa si el elegido no se muestra a pacientes. Deja de ser
    idéntica a la de derivación, que no se toca.
13. **"Primero libre":** el encargo fija cómo se elige el dentista principal
    (sin preguntarle al paciente), qué pasa si ese no atiende ese día y los
    otros sí, y si ninguno tiene lugar. Los campos de hoy de `Consultar
    disponibilidad` quedan iguales.
14. **Una sola consulta de contexto para los dos planes,** antes de `Edit
    Fields`, sin pisar `conversationId` ni `accountId` (patrón 38), con una
    fila siempre y guardas si falta algo (patrones 1-2). Tiene que andar
    también para el paciente que entra por `Crear cliente nuevo`.
15. **`Guardar obra social` siempre contesta:** guardado e historial en una
    sola operación, ids convertidos, error de la base distinto de "no la
    aceptan", y reintentos según el patrón 36. El grounding sigue
    desconectado: no se cuenta con él.
16. **Pruebas de obra social:** se suman `no_trabaja`, `informa` sin
    escritura, obligatoria sí y no, número pedido, reconfirmar antes, justo
    y después del plazo, cambio con número viejo, alias ambiguo, obra social
    inactiva, consultar sin guardar, particular sin perder la afiliación,
    error al guardar, turno viejo que conserva la de antes, los dos
    `Agendar` (insertar y reactivar) y los dos caminos de Calendar. Cada uno
    con preparación, mensaje, respuesta, estado esperado y limpieza.
17. **Pruebas cruzadas:** las dos apagadas, una sola prendida, las dos
    prendidas; el de siempre que no toma la obra social; dentista nombrado
    que no la toma; nuevos en primero libre; principal sin horario y otros
    con lugar; nadie con lugar; los límites de antigüedad y visibilidad;
    pedir otro dentista al reagendar. Más `casos.md` entero (con precios,
    nombre, renegociación y el pipeline 11 de v42) y los críticos 2-3 veces.
18. **Cierre:** la tanda conjunta es **L** (las dos crean tablas). Las
    migraciones las corre Claude con apply_migration y OK explícito de Dueño
    (memoria `project_migraciones_con_permiso`, aunque AGENTS.md diga que
    las corre Dueño). La regla de las fotos entra en el mismo prompt solo si
    su texto ya está escrito en `fotos-en-recepcion.md`. La validación la
    corre Claude con `n8n_validate_workflow` antes de probar.

## Encargo conjunto: obra social + asignar dentista (29/10)

Reemplaza los borradores de encargo de este plan y de `asignar-dentista.md`
(que apunta acá). Leído contra n8n y la base el 29/10.

### Workflows y `updatedAt` (se re-listan al arrancar la etapa 2; si cambió alguno, frenar)

| Workflow | Id | `updatedAt` | Qué se toca |
|---|---|---|---|
| Cerebro del agente | `5ap95dap1xBGUVTw` | 2026-10-27T22:38:48.690Z | 2 nodos nuevos de contexto, `Edit Fields`, tool nueva, 2 tools existentes, prompt |
| Agendar turno | `mzjO31ZGj9opz0d4` | 2026-10-28T02:48:34.437Z | input nuevo, `Insertar turno`, `Reactiva turno existente` |
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | 2026-10-16T20:55:06.872Z | `Traer turno completo`, `Actualizar evento`, `Crear turno en Google Calendar1` |
| Consultar agenda propia | `OiYh8KSPIoyxcnIX` | 2026-10-16T20:54:56.614Z | `Turnos agendados del dentista` |
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` | 2026-10-18T19:19:52.205Z | `Calcular slots libres` |
| Guardar obra social | nuevo | — | todo |

**Base de cada uno: su borrador actual** (en el Cerebro, v42 + Luna; en
`Agendar turno`, el borrador difiere de lo publicado y se conserva). Ningún
cambio restaura versiones. `Agendar turno (dentista)`, `Reagendar turno` y
las versiones del dentista **no se tocan**: la obra social del turno la
completa un trigger de la base (paso 1), que vale para cualquiera que
agende.

**Lo que no se toca:** `Avisar derivación a dentista` (su consulta queda
como está), el grounding (sigue desconectado), `Postgres Chat Memory`,
`Llamada de recepción`, todo lo que no está en la tabla.

### Paso 1. Migración `0002-obra-social-y-asignacion.sql` (Claude, con OK explícito de Dueño)

> ✅ (29/10 05:05 UTC, OK de Dueño) Aplicada con apply_migration, hash
> `1feab90f…6703` registrado como número 2 en `esquema_migraciones`.
> Verificado: 5 columnas nuevas, las 4 tablas con RLS, los dos ajustes en
> `sin_configurar` / `preguntar`, triggers `turnos_copiar_obra_social` y
> `obras_sociales_sin_mezcla` puestos, `n8n_app` lee y escribe.
> ✅ Permisos de `claude_pruebas` (29/10, con permiso explícito de Dueño;
> el primer intento lo había frenado el clasificador): SQL de abajo,
> aplicado y verificado (lee y escribe donde corresponde, políticas y los 3
> triggers de auditoría en las 5 tablas; en `tratamientos` solo puede
> cambiar `pide_obra_social`).
> **Pendiente 2:** sumar 0002 a `config/esquema-base.sql` con su hash (en la
> etapa 7, con la documentación).
>
> **Permisos de pruebas** (mismo patrón que recordatorios y precios):
>
> ```sql
> grant select, insert, update, delete on public.obras_sociales, public.obra_social_cambios to claude_pruebas;
> grant select, update on public.obra_social_ajustes, public.asignacion_ajustes to claude_pruebas;
> grant update (pide_obra_social) on public.tratamientos to claude_pruebas;
> grant usage, select on sequence public.obras_sociales_id_seq, public.obra_social_cambios_id_seq to claude_pruebas;
> create policy claude_escribe on public.obras_sociales for all to claude_pruebas using (true) with check (true);
> create policy claude_escribe on public.obra_social_cambios for all to claude_pruebas using (true) with check (true);
> create policy claude_lee on public.obra_social_ajustes for select to claude_pruebas using (true);
> create policy claude_cambia on public.obra_social_ajustes for update to claude_pruebas using (true) with check (true);
> create policy claude_lee on public.asignacion_ajustes for select to claude_pruebas using (true);
> create policy claude_cambia on public.asignacion_ajustes for update to claude_pruebas using (true) with check (true);
> create policy claude_cambia on public.tratamientos for update to claude_pruebas using (true) with check (true);
> do $$
> declare t text;
> begin
>   foreach t in array array['obras_sociales','obra_social_cambios','obra_social_ajustes','asignacion_ajustes','tratamientos'] loop
>     if not exists (select 1 from pg_trigger g join pg_class c on c.oid = g.tgrelid
>                    where c.relname = t and g.tgname = 'auditar_claude') then
>       execute format('create trigger auditar_claude after insert or update or delete
>         on public.%I for each row execute function public.auditar_claude()', t);
>       execute format('create trigger tope_claude_update after update on public.%I
>         referencing old table as filas for each statement execute function public.tope_claude()', t);
>       execute format('create trigger tope_claude_delete after delete on public.%I
>         referencing old table as filas for each statement execute function public.tope_claude()', t);
>     end if;
>   end loop;
> end $$;
> ```

Va a `migraciones/` (número siguiente libre) y a `esquema-base.sql`. RLS
prendido en las tablas nuevas, sin políticas, con los mismos `grant` que
las tablas de ajustes existentes (`recuperacion_ajustes` como modelo).

```sql
alter table public.clientes
  add column obra_social               text,        -- NULL = no la sabemos; 'particular' = no tiene
  add column obra_social_numero        text,
  add column obra_social_confirmada_at timestamptz;

alter table public.tratamientos
  add column pide_obra_social boolean not null default true;

alter table public.turnos                          -- foto al agendar, no cambia después
  add column obra_social        text,              -- 'particular' si vino así a este turno
  add column obra_social_numero text;

create table public.obras_sociales (
  id          bigint generated by default as identity primary key,
  nombre      text not null,                       -- nombre único con que se muestra
  alias       text[] not null default '{}',
  dentista_id bigint references public.clientes(id), -- NULL = la toman todos
  activa      boolean not null default true,
  constraint obras_sociales_unica unique nulls not distinct (nombre, dentista_id)
);

-- Una obra social va en UNA fila para todos o en filas por dentista, nunca mezcladas
create function public.obras_sociales_sin_mezcla() returns trigger
language plpgsql as $$
begin
  if exists (select 1 from public.obras_sociales o
             where lower(public.unaccent(o.nombre)) = lower(public.unaccent(new.nombre))
               and o.id <> coalesce(new.id, -1)
               and (o.dentista_id is null) <> (new.dentista_id is null)) then
    raise exception 'obra social % : o una fila para todos o filas por dentista, no las dos', new.nombre;
  end if;
  return new;
end $$;
create trigger obras_sociales_sin_mezcla before insert or update on public.obras_sociales
  for each row execute function public.obras_sociales_sin_mezcla();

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

create table public.asignacion_ajustes (
  id                 smallint primary key default 1 check (id = 1),
  modo               text not null default 'preguntar'
                     check (modo in ('preguntar', 'mismo_dentista', 'primero_libre')),
  modo_sin_historial text not null default 'preguntar'
                     check (modo_sin_historial in ('preguntar', 'primero_libre')),
  ofrecer_otros      boolean not null default true,
  habitual_meses     smallint not null default 24 check (habitual_meses between 1 and 120)
);
insert into public.asignacion_ajustes default values;

-- La foto de la obra social en el turno: al crearlo o al reactivar uno en 'error'.
-- Si quien agenda ya puso un valor ('particular'), se respeta. Reagendar no la toca.
create function public.turnos_copiar_obra_social() returns trigger
language plpgsql as $$
begin
  if new.estado = 'confirmado' and new.obra_social is null
     and (tg_op = 'INSERT' or old.estado = 'error') then
    select c.obra_social, c.obra_social_numero
      into new.obra_social, new.obra_social_numero
      from public.clientes c where c.id = new.cliente_id;
  end if;
  return new;
end $$;
create trigger turnos_copiar_obra_social before insert or update of estado on public.turnos
  for each row execute function public.turnos_copiar_obra_social();
```

`unaccent` ya está instalado (decisión 2). El trigger nuevo de `turnos`
corre antes que `turnos_registrar_evento` (orden alfabético) y no le
cambia nada.

### Paso 2. Workflow nuevo `Guardar obra social` (Codex)

Nodos, en orden: `Recibir pedido` (executeWorkflowTrigger 1.2) →
`Resolver obra social` (Postgres 2.6, executeQuery) → `Armar respuesta`
(Code 2, runOnceForEachItem). Settings `executionOrder: v1`.

- **Inputs del trigger** (todos los que vienen del modelo, string; patrón
  de `$fromAI` con vacíos): `cliente_id` (number, lo fija el Cerebro),
  `operacion` (string), `obra_social` (string), `numero` (string),
  `dentista_id` (string).
- **`Resolver obra social`:** una sola consulta con CTEs, parámetros
  `[$json.cliente_id, $json.operacion, $json.obra_social, $json.numero,
  $json.dentista_id]` (`dentista_id` como `nullif($5,'')::bigint`).
  `alwaysOutputData: true`, `retryOnFail: true`, `maxTries: 3`,
  `waitBetweenTries: 3000`, `onError: continueRegularOutput` (patrón 36:
  la escritura es idempotente, repetirla no duplica). **Siempre devuelve
  exactamente una fila** (`select ... from (select 1) uno left join ...`).
  Reglas:
  1. **Normalizar** lo que escribió: `lower(unaccent(trim(texto)))`, espacios
     repetidos a uno.
  2. **Particular:** si queda en `particular`, `no tengo`, `ninguna`, `no` o
     `sin obra social` → `es_particular = true`.
  3. **Buscar** en `obras_sociales` activas: coincide si el normalizado es
     igual al nombre normalizado, a un alias normalizado, o empieza por el
     nombre normalizado + espacio ("osde 210" → OSDE). Se agrupa por
     `nombre`: 0 nombres = no está en la lista; 1 = encontrada; 2 o más =
     ambigua.
  4. **Quién la toma** (si hay 1 nombre): los `dentista_id` de sus filas;
     si la fila es para todos (`dentista_id` NULL), todos los
     `clientes.rol = 'dentista'`. Siempre filtrando `mostrar_a_pacientes`.
     Devuelve ids y nombres.
  5. **Por operación:**
     - `consultar`: no escribe nada. Con texto vacío, devuelve la lista de
       nombres activos (para "¿con cuáles trabajan?").
     - `guardar`: no escribe si es ambigua o si el texto viene vacío
       (vuelve `guardada: false` con el motivo). Si no, en una sola
       sentencia (CTE con `update ... returning` + `insert ... select`):
       `clientes.obra_social` = nombre de la lista si se encontró, el texto
       tal cual si no está en la lista, `'particular'` si es particular;
       `obra_social_confirmada_at = now()`; `obra_social_numero` = el
       número si vino, **se conserva** si no vino y la obra social no
       cambió, **se borra** si cambió de obra social y no vino número; fila
       en `obra_social_cambios` (`origen = 'paciente'`, fijo) solo si el
       valor nuevo es distinto del anterior (comparando normalizado).
     - `reconfirmar`: solo `obra_social_confirmada_at = now()` del valor
       guardado; no toca el historial. Si el paciente no tiene nada
       guardado, `guardada: false`, `motivo: 'sin_obra_social_guardada'`.
     - Cualquier otro valor de `operacion`: `motivo: 'operacion_invalida'`,
       sin escribir.
  6. **Cliente inexistente:** `guardada: false`, `motivo:
     'cliente_inexistente'`, sin error.
- **`Armar respuesta`:** si el Postgres falló (`$json.error` presente o sin
  `operacion`), devuelve `{ ok: false, motivo: 'error_base', mensaje: 'No
  se pudo guardar la obra social. No digas que quedó guardada.' }`. Si no:
  `{ ok: true, operacion, guardada, motivo, obra_social, es_particular,
  en_lista, ambigua, opciones_ambiguas: [nombres], aceptada,
  acepta_este_dentista (null si no vino dentista_id), dentistas_que_la_aceptan:
  [{dentista_id, nombre}], lista_aceptadas: [nombres] (solo en consultar
  sin texto) }`. `aceptada = en_lista && !es_particular`. Ids como número.

### Paso 3. Los otros sub-workflows (Codex)

- **`Consultar disponibilidad` → `Calcular slots libres`:** sacar el bucle
  de slots a una función `slotsDe(id)` (misma cuenta: franjas de
  `franjasDe(id)`, ocupados de `ocupadosDe(id)`, paso 15, duración del
  tratamiento) y usarla para `respuesta.slots` (resultado idéntico al de
  hoy). Nuevo: si **no** hay `horaDeseada` y `otrosIds.length > 0`,
  `respuesta.slots_en_otros = otrosIds.map(id => ({ dentista_id: id,
  atiende_ese_dia: franjasDe(id).length > 0, slots: slotsDe(id) }))`. Con
  `horaDeseada`, nada cambia. Los campos de hoy, las exclusiones
  (`excluir_turno_id`), los bloqueos y el cruce por consultorio compartido
  quedan como están (vienen de `Turnos ocupados del día`, que no se toca).
- **`Agendar turno`:** trigger suma el input `como_particular` (string).
  `Insertar turno`: refrescar el esquema de columnas (aparecen
  `obra_social` y `obra_social_numero`) y mapear `obra_social` =
  `={{ $('Agendar turno').item.json.como_particular === 'true' ?
  'particular' : null }}`; `obra_social_numero` sin mapear. Con NULL, el
  trigger copia la del paciente. `Reactiva turno existente`: query
  `UPDATE turnos SET estado = 'confirmado', modificado_por = 'paciente',
  obra_social = CASE WHEN $2 = 'true' THEN 'particular' END,
  obra_social_numero = NULL WHERE id = $1 RETURNING id`, parámetros `={{
  [$json.id, $('Agendar turno').item.json.como_particular || ''] }}`. Nada
  más en este workflow.
- **`Sincronizar turno con Calendar`:** `Traer turno completo` suma
  `t.obra_social, t.obra_social_numero` al `SELECT`. En
  `Crear turno en Google Calendar1` y en `Actualizar evento`, el
  `jsonBody` suma `"description": {{ JSON.stringify(<línea>) }}`, con
  `<línea>` = `'Obra social: ' + obra_social + (numero ? ' (n.º ' + numero
  + ')' : '')` si `obra_social` no es NULL ni `'particular'`, y `''` si
  no. Las dos leen de `$('Traer turno completo').item.json`. El resto del
  body queda igual.
- **`Consultar agenda propia` → `Turnos agendados del dentista`:** suma
  `t.obra_social, t.obra_social_numero` al `SELECT`. El Code ya pasa todo
  con `...$json`.

### Paso 4. Cerebro (Codex)

1. **Conexiones:** quitar `Armar nota de seguimiento` → `Edit Fields`.
   Agregar `Armar nota de seguimiento` → `Traer contexto de turno` →
   `Armar contexto de turno` → `Edit Fields`. Así sigue andando para el
   paciente que entra por `Crear cliente nuevo` (todo lee
   `$('Preparar entrada').item.json.clienteId`) y `Edit Fields` sigue
   siendo el último antes del `AI Agent` (patrón 38: `conversationId` y
   `accountId` no se pierden).
2. **`Traer contexto de turno`** (Postgres 2.6, executeQuery,
   `alwaysOutputData: true`, `onError: continueRegularOutput`, retry 3 ×
   3000). Parámetro `={{ [$('Preparar entrada').item.json.clienteId] }}`.
   Una fila siempre (`from (select 1) uno left join ...`), con:
   - de `obra_social_ajustes` (id 1): `os_modo`, `os_obligatoria`,
     `os_pide_numero`, `os_reconfirmar_dias`;
   - del paciente: `obra_social`, `obra_social_numero`,
     `os_dias_desde_confirmada` (días enteros desde
     `obra_social_confirmada_at`, en la zona de `recuperacion_ajustes`
     como `Buscar seguimiento`);
   - `os_dentistas_que_la_aceptan` (json `[{dentista_id, nombre}]`): misma
     regla 3-4 del paso 2 aplicada al valor guardado; `[]` si es NULL o
     particular; `os_en_lista` (bool);
   - de `asignacion_ajustes` (id 1): `as_modo`, `as_modo_sin_historial`,
     `as_ofrecer_otros`, `as_habitual_meses`;
   - **dentista de siempre** (decisión 1 de `asignar-dentista.md`, con la
     consulta exacta): `proximo` = turno `confirmado` con `fecha +
     hora_inicio` > ahora (zona Argentina), el más cercano; si no hay,
     `ultimo` = turno `confirmado` o `atendido` con `fecha + hora_inicio`
     ≤ ahora y `fecha` ≥ hoy − `habitual_meses` meses, el más reciente
     (desempate: `hora_inicio` desc, `id` desc). El elegido se cruza con
     `clientes` (`rol = 'dentista'`, `mostrar_a_pacientes`); si no se
     muestra a pacientes, **ninguno** (no se busca otro). Devuelve
     `habitual_id`, `habitual_nombre`, `habitual_visitas` (turnos
     `atendido` o `confirmado` pasados con ese dentista) y
     `habitual_ultima` (`DD/MM` del último turno pasado con él, NULL si no
     hay).
3. **`Armar contexto de turno`** (Code 2, runOnceForEachItem). Guarda: si
   `$json` viene vacío o con `error`, devuelve `{ notaObraSocial: '',
   notaAsignacion: '' }` (lo de hoy). Si no:
   - `notaObraSocial`: `''` si `os_modo` es `sin_configurar` o
     `no_trabaja`. Si es `informa` o `pide`: `Obra social del paciente:
     <valor | "no la sabemos" | "particular">` + (si hay valor en lista)
     `· la toman: <Nombre (id)>, ...` o (si no está en la lista) `· no
     está entre las que acepta la clínica` + (solo `pide`) `· confirmarla
     en este turno: sí|no` (sí si hay valor y `reconfirmar_dias = 0` o
     `os_dias_desde_confirmada >= reconfirmar_dias`) + una segunda línea
     `Ajustes de obra social: <modo> · obligatoria: sí|no · número de
     afiliado: sí|no`.
   - `notaAsignacion`: `''` si `as_modo = 'preguntar'`. Si no:
     `Asignación de dentista: <mismo de siempre | primero libre> · nuevos:
     <preguntar | primero libre> · ofrecer otros: sí|no` + segunda línea
     `Dentista de siempre: <Nombre (id), N visitas, último turno DD/MM |
     ninguno>` (la segunda solo en `mismo_dentista`).
4. **`Edit Fields`:** dos asignaciones nuevas, string,
   `notaObraSocial = {{ $('Armar contexto de turno').item.json.notaObraSocial
   || '' }}` y `notaAsignacion` igual. Las 5 de hoy quedan iguales.
5. **Tool nueva `Call 'Guardar obra social'`** (toolWorkflow 2.2, workflow
   del paso 2, `defineBelow`): `cliente_id = {{ $('Preparar
   entrada').item.json.clienteId }}`; `operacion`, `obra_social`, `numero`,
   `dentista_id` con `$fromAI(..., 'string', '')`. Descripción: la escribe
   Claude (va con el prompt). **Queda sin conectar** (esta clínica está en
   `sin_configurar`); se conecta como `ai_tool` a `AI Agent` y a `AI
   Agent(reintento)` solo al activar el perfil (abajo).
6. **`Call 'Agendar turno'`:** suma `como_particular` =
   `$fromAI('como_particular', 'true solo si el paciente eligió venir como
   particular a este turno aunque tenga obra social; vacío si no', 'string',
   '')`, y el esquema lo suma como string.
7. **`Call 'Consultar disponibilidad'`:** la descripción suma una oración
   (texto de Claude) sobre `slots_en_otros`. Los parámetros no cambian.

### Paso 5. Prompt con módulos por clínica

- **`scripts/armar-prompt.py`** (Codex, `workspace-write`): acepta bloques
  `<!-- si obra_social=pide,informa -->` … `<!-- fin si -->` (y lo mismo
  con `asignacion=`) y deja solo los que coinciden con el perfil. El perfil
  sale de `config/datos-clinica.local.md` (claves nuevas
  `MODO_OBRA_SOCIAL`, `MODO_ASIGNACION`; por defecto `sin_configurar` y
  `preguntar`) o de `--perfil obra_social=...,asignacion=...`. Los
  marcadores nunca quedan en la salida. Bloques mal cerrados o modos
  desconocidos → error, sin escribir. **Prueba del script:** con el perfil
  por defecto, la salida es igual, byte a byte, al `systemMessage` del
  borrador actual más solo las 2 líneas nuevas del contexto (`{{
  $('Edit Fields').item.json.notaObraSocial }}` y `notaAsignacion`).
  Sigue el cuidado de saltos de línea (memoria del CRLF).
- **Texto del prompt** (Claude): módulos `obra_social=no_trabaja`
  (pipeline 6: "no trabajamos con obras sociales, se atiende como
  particular"), `informa` (pipeline 6 con la tool en `consultar`; nunca
  guarda), `pide` (pipeline 2: excepción del paso 1, pasos 6-7 con nombre y
  obra social juntos, reconfirmar, no aceptada → particular u otro
  dentista con `como_particular`, obligatoria/número según el contexto);
  `asignacion=mismo_dentista` y `primero_libre` (pipeline 2, pasos 1, 4 y
  5). Con `sin_configurar` y `preguntar` el texto es el de hoy. **Siempre**
  (fuera de módulos): pipeline 4, paso 5 deja de ofrecer otro dentista (si
  lo pide, es un turno nuevo con otro dentista: se cancela este y se saca
  otro, con su confirmación). Orden de las reglas en todos los módulos:
  primero quién puede atender (tabla de restricciones del prompt + quién
  toma la obra social), después la preferencia (dentista nombrado, el de
  siempre, primero libre); un incompatible se explica, nunca se cambia sin
  decirlo. En `primero_libre`, el dentista principal de la llamada es el
  primero de "Tabla de dentistas" entre los que pueden atender, y los demás
  van en `otros_dentistas_ids`; si nadie tiene lugar ese día, se dice y se
  ofrece otro día.
- **Cargar** en el borrador con el procedimiento de la memoria "cargar un
  prompt largo" y verificar igualdad exacta.
- **Regla de las fotos:** entra en esta misma carga solo si su texto ya
  está escrito en `fotos-en-recepcion.md`; si no, va aparte.

### Activar un perfil (cuando la clínica conteste; lo hace Claude)

1. `UPDATE` de `obra_social_ajustes` / `asignacion_ajustes` y carga de
   `obras_sociales` (y `tratamientos.pide_obra_social` si no es a todos),
   con `db.py`.
2. Claves `MODO_*` en `config/datos-clinica.local.md` → `armar-prompt.py` →
   cargar el prompt.
3. Si obra social queda en `informa` o `pide`: conectar `Call 'Guardar
   obra social'` a los dos agentes; si vuelve a `sin_configurar` o
   `no_trabaja`, desconectarla.
4. Una pasada por la bandeja con el caso del perfil nuevo. Cambiar de
   perfil renueva el caché una vez; después queda fijo.

### Orden de construcción

Paso 1 (Claude, OK) → paso 2 → paso 3 → paso 4 (Codex, una tanda, de a un
Codex por vez) → `armar-prompt.py` (Codex) → texto del prompt (Claude) →
carga. Validar: `n8n_validate_workflow` en los 6 (Claude) + revisor Sonnet
contra este encargo. Probar: sección de abajo. Terminó cuando los 6
workflows validan, el revisor dice "Coincide" y el script pasa su prueba.

## Próximos pasos

1. ✅ Reunión 28/10: sin respuestas para A7-A8 (decisión 9).
2. Cargar los valores en este plan (tabla de arriba) y la lista de obras
   sociales en la semilla de la clínica **cuando la clínica conteste** (no
   traba la construcción).
3. ✅ Revisión del plan por Codex (29/10), incorporada; encargo conjunto
   escrito (29/10).
4. ✅ OK de Dueño (29/10); migración 0002 y permisos de pruebas aplicados.
   **Sigue: etapa 2, pasos 2-5 del `## Encargo conjunto`** (aviso de tanda
   abierta, `updatedAt` re-listados, respaldo, Codex de a uno).
5. Etapa 2, **después de publicar Cerebro v42** (recuperar pacientes) o encima
   de su borrador, y **en la misma versión del Cerebro que
   `asignar-dentista.md`** si los dos están listos (una sola tanda de prueba
   con OpenAI). (28/10) En esa misma versión entra la regla de las fotos:
   `fotos-en-recepcion.md`, `## Alcance` ("No entra", primer punto).
6. Lo que pide al bot, a la prueba general (`casos.md`).

## Verificación (conjunta con `asignar-dentista.md`, 29/10)

**Datos de ejemplo** (con `db.py`, tope 20 filas; al final se borran):
`obras_sociales` = OSDE (para todos, alias `osde 210`, `osde 310`), IOMA
(solo Dentista C, id 11), Swiss Medical (para todos), y para el caso
ambiguo dos nombres que compartan el alias `medical`. Paciente de prueba
`P` (el de `pruebas.local.json`, por nombre; nunca imprimir el archivo
entero). Turnos de prueba armados como en `pruebas/casos.md`.
**Limpieza, siempre, aunque algo falle:** borrar esas `obras_sociales` y
las filas de `obra_social_cambios` de `P`; `clientes.obra_social*` de `P` a
NULL; los dos `*_ajustes` a sus valores por defecto; cancelar los turnos de
prueba; memoria del chat por `Limpieza manual - n8n_chat_histories`; volver
el borrador a perfil apagado (prompt por defecto, tool desconectada).

### A. Sin OpenAI (`ZZ Probar sub-workflow` y `execute_workflow` manual)

| # | Qué | Entrada | Esperado |
|---|---|---|---|
| G1 | guardar, escrita distinto | `guardar`, "osde 210" | `aceptada: true`, `obra_social: 'OSDE'`, 1 fila en `obra_social_cambios` |
| G2 | la misma otra vez | `guardar`, "OSDE" | sin fila nueva; `confirmada_at` renovada |
| G3 | no está en la lista | `guardar`, "Galeno" | se guarda "Galeno", `en_lista: false`, `aceptada: false` |
| G4 | la toma solo C, turno con A | `guardar`, "IOMA", `dentista_id` 9 | `acepta_este_dentista: false`, `dentistas_que_la_aceptan` = [11] |
| G5 | particular | `guardar`, "no tengo" | `es_particular: true`, `obra_social: 'particular'` |
| G6 | cliente inexistente | `cliente_id` 999999 | `guardada: false`, `motivo: 'cliente_inexistente'`, sin error |
| G7 | consultar no escribe | `consultar`, "swiss medical" | `aceptada: true`; `clientes` y `obra_social_cambios` sin cambios |
| G8 | consultar la lista | `consultar`, "" | `lista_aceptadas` con las 3 (+ las 2 del caso ambiguo) |
| G9 | ambigua | `guardar`, "medical" | `ambigua: true`, `opciones_ambiguas` con 2, no escribe |
| G10 | inactiva | `activa = false` en Swiss Medical, `consultar` | `en_lista: false` |
| G11 | número | `guardar`, "OSDE", número "123"; después `guardar` "IOMA" sin número | primero guarda el número; al cambiar, el número queda NULL |
| G12 | reconfirmar | `reconfirmar` con valor guardado / sin valor | renueva fecha sin historial / `sin_obra_social_guardada` |
| G13 | operación inválida y vacío | `borrar`; `guardar` con "" | `operacion_invalida`; `guardada: false`, sin escribir |
| D1 | `slots_en_otros` | `Consultar disponibilidad` con `otros_dentistas_ids`, sin hora | un elemento por dentista; sus `slots` = los de llamarlo solo |
| D2 | con hora | lo mismo con `hora_deseada` | idéntico a hoy, sin `slots_en_otros` |
| D3 | sin otros | sin `otros_dentistas_ids` | idéntico a hoy |
| D4 | principal no atiende | principal sin franja ese día, otros con | `atiende_ese_dia: false` en el principal, `slots_en_otros` con lugar |
| T1 | foto al insertar | `Agendar turno` para `P` con OSDE guardada | turno con `obra_social = 'OSDE'` y número; evento con la descripción |
| T2 | particular para este turno | igual con `como_particular = 'true'` | turno `particular`; `clientes.obra_social` sigue OSDE; evento sin descripción |
| T3 | reactivar `error` | turno de `P` en `error`, `Agendar turno` al mismo horario | reactivado con la foto de ahora |
| T4 | foto que no cambia | cambiar la de `P` a IOMA después de T1 | el turno de T1 sigue OSDE |
| T5 | dentista agenda | `Agendar turno (dentista)` para `P` | foto copiada por el trigger (sin tocar ese workflow) |
| T6 | Calendar actualizar | reagendar el turno de T1 | el `PATCH` mantiene la descripción; la foto no cambia |
| T7 | agenda del Asesor | `Consultar agenda propia` del dentista de T1 | el turno trae `obra_social` |
| C1 | contexto apagado | `Traer contexto de turno` + `Armar contexto de turno` con ajustes por defecto | `notaObraSocial` y `notaAsignacion` vacías |
| C2 | contexto prendido | `pide` + `mismo_dentista` | las líneas del paso 4.3, con los días y el habitual correctos |
| C3 | dentista de siempre | `P` con turno futuro; solo pasados; último hace 30 meses; habitual oculto; turno futuro cancelado; sin turnos | el futuro; el último pasado; ninguno; ninguno; no gana el cancelado; ninguno |
| C4 | paciente nuevo | primer mensaje (pasa por `Crear cliente nuevo`) | las dos notas sin error |
| S1 | script | `armar-prompt.py` con perfil por defecto | igual al `systemMessage` actual + 2 líneas de contexto; sin `\r`; sin marcadores |

### B. Con OpenAI (por la bandeja, prueba general)

Perfil **apagado** (el de esta clínica): `pruebas/casos.md` entero, con
precios, nombre completo, renegociación, derivación + pedido de turno y el
pipeline 11 de v42; los críticos (sacar, cancelar, reagendar) 2-3 veces.
Más:
- B6 "¿trabajan con OSDE?" → deriva, como hoy.
- AD-B1 sacar turno → "con cuál preferís?", como hoy.
- AD-B8 reagendar y pedir otro dentista → no lo ofrece; si lo pide, explica
  que es otro turno (cambio del pipeline 4 que vale para todos).

Perfil **prendido** (activar en el borrador con el procedimiento de arriba,
datos de ejemplo):
- `pide`: B1 paciente nuevo saca turno → nombre y obra social en un mensaje,
  foto en el turno y en el evento; B2 segundo turno → "seguís con OSDE?" y
  "sí" no suma historial; B3 "ahora tengo IOMA" → cambia y suma fila; B4
  su dentista no la toma → ofrece particular u otro dentista; B7
  tratamiento con `pide_obra_social = false` → no la pregunta; B8
  obligatoria sí → no confirma sin respuesta; obligatoria no → agenda igual;
  B9 número pedido → lo pide y lo guarda; B10 reconfirmar cada 180 días con
  valor de hace 10 → no la pregunta; B11 error forzado de `Guardar obra
  social` → no dice que la guardó.
- `informa`: B5 "¿trabajan con Swiss Medical?" → contesta con la tool, no
  guarda nada ni la pide al agendar.
- `no_trabaja`: B12 "¿trabajan con OSDE?" → "no trabajamos con obras
  sociales, se atiende como particular", sin derivar ni pedir.
- Asignación: AD-B2 `mismo_dentista` con historial → propone al de siempre;
  AD-B3 hora ocupada, `ofrecer_otros` sí → primero el suyo, después otro;
  AD-B4 `ofrecer_otros` no → solo el suyo, y otro si lo pide; AD-B5
  `primero_libre` → varios dentistas en orden de hora, una sola llamada;
  AD-B5b nuevo con `modo_sin_historial = 'primero_libre'`; AD-B6 nombra un
  dentista → con ese; AD-B7 conducto con habitual que no lo hace → los que
  sí; AD-B9 nadie con lugar ese día → lo dice y ofrece otro día.
- Cruzadas (`pide` + `mismo_dentista`): X1 el de siempre no toma su obra
  social → lo explica y ofrece particular o uno que la tome; X2 nombra un
  dentista que no la toma → lo mismo; X3 solo obra social prendida; X4 solo
  asignación prendida.

Al terminar, volver al perfil apagado y comprobar con una pasada de
`casos.md` (bloque de agendar) que el borrador quedó como al principio.
