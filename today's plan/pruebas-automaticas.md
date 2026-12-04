# Pruebas automáticas: que Claude pruebe el bot

*Abierto 2026-10-01. Detalle de la investigación: `pruebas-automaticas-proceso.md`.*

## Para qué es esto

Probar a mano por WhatsApp lleva mucho tiempo. La idea es que Claude le
escriba al bot, lea la respuesta y revise los datos solo, y que Dueño reciba
el resultado ("✅" o "❌ falló en tal nodo por tal cosa").

## Por qué se puede sin WhatsApp

El bot no habla con WhatsApp: habla con **Chatwoot**. Un mensaje entra así:
celular → Evolution → Chatwoot → n8n. La respuesta vuelve por el mismo
camino. Si Claude escribe en una **bandeja de Chatwoot sin WhatsApp detrás**,
n8n recibe exactamente el mismo aviso y contesta igual. La respuesta queda en
Chatwoot y no sale a ningún celular.

Lo único que no se prueba así es el tramo Chatwoot → Evolution → celular.
Ese lo chequea Dueño con 1 mensaje real antes de cada pase a producción.
(El 2º chip "probador" quedó fuera por ahora, decisión de Dueño del 01/10.)

## Escalones

### E1 — Bandeja de pruebas (sobre la instancia actual)

**Lo hace Dueño en Chatwoot (~15 min):**
1. Ajustes → Bandejas de entrada → Agregar bandeja → **API**. Nombre:
   `Pruebas Claude`. Dejar vacía la "URL de webhook". Agregarse como agente
   y, en Collaborators, **apagar "Enable auto assignment"**.
2. Fijarse cómo le llegan hoy los mensajes a n8n:
   - Si en Ajustes → **Bots** hay un bot (el de "Recepción Anterior") conectado
     a la bandeja de WhatsApp: entrar a la bandeja nueva → pestaña **Bot** →
     elegir ese mismo bot. Así la bandeja nueva le pega al mismo webhook.
   - Si en Ajustes → **Integraciones → Webhooks** está la URL de n8n: no hay
     que hacer nada, ese webhook ya recibe los mensajes de todas las bandejas.
   - Pasarle a Claude cuál de los dos casos es.
3. En la bandeja nueva → Configuración, copiar el **identificador de la
   bandeja** (una cadena larga) y pasárselo a Claude, junto con la dirección
   de Chatwoot.
4. **Calendario de pruebas:** crear en Google Calendar un calendario
   `Pruebas Claude` con la misma cuenta que usa n8n y pasarle a Claude su ID
   (Configuración del calendario → "ID del calendario"). Es para el dentista
   falso, así sus turnos no ensucian el calendario de un dentista real.

**Lo hace Claude:**
5. Guardar la configuración en `config/pruebas.local.json` (no se sube a git).
6. Dar de alta los contactos falsos con `scripts/probar.py alta`: `paciente`
   `<TEL_PRUEBA>01` y `dentista` `<TEL_PRUEBA>02`. **Nunca teléfonos
   reales.** Los contactos de Chatwoot son de toda la cuenta, y los avisos
   del bot buscan "la conversación más reciente de ese teléfono". Con un
   número real, un aviso podría salir por WhatsApp.
7. Cargar el dentista falso en `clientes` (`rol = 'dentista'`, el número
   falso, el calendario de pruebas). Es un cambio aditivo.
8. Primera prueba: `probar.py paciente "hola"`. Verificar que contesta, que la
   ejecución aparece en n8n y que en el WhatsApp real no llegó nada.
9. Armar `pruebas/casos.md` con los casos de `pruebas-restantes.md` y de
   los `-pruebas.md` abiertos: mensajes a mandar, respuesta esperada y qué
   tiene que quedar en Supabase/Calendar.
10. Limpieza después de cada tanda: borrar turnos, eventos y filas de
    `renegociaciones_activas` de los contactos falsos. Una fila `pendiente`
    olvidada se queda con los mensajes, el bug de
    `fix-enrutamiento-renegociacion.md`.

### E1b — Ejecutar sub-workflows en borrador (sumado 2026-10-03, nada armado)

> **Tamaño:** S (workflows nuevos de prueba, ninguno de producción se toca) · **Construye:** Claude · **Etapa actual:** cerrado salvo el estreno en un cambio real · [x] 1 Planificar (OK Dueño 2026-10-03) · [x] 2 Construir · [x] 4 Probar (inicio 00:08 UTC 04/10)

**Problema.** Desde el 02/10 Claude cambia n8n en borrador y lo prueba antes de
publicar (`execute_workflow` en modo `manual`). Pero ese comando solo arranca
workflows con trigger Schedule, Webhook, Form o Chat. Casi todo el sistema son
sub-workflows y agentes con trigger "When Executed by Another Workflow"
(`Stock`, `Asesor dentista`, `Ajustar stock`, `Cancelar turno`…), así que
**su borrador no se puede probar**. `test_workflow` tampoco sirve: simula los
nodos con credenciales, incluido el modelo de OpenAI y Postgres. Hoy se publica
con OK de Dueño y se prueba con `probar.py` (pasó con Stock v12, tema 24): si
algo sale mal, quedó publicado un rato.

**Decisión: un solo workflow de prueba genérico, sin tocar los de producción.**
`ZZ Probar sub-workflow`: Webhook (recibe `{workflowId, inputs}`) → Execute
Workflow (`workflowId` por expresión) → devuelve lo que contestó el
sub-workflow. Por qué así:
- sirve para los 30 y pico sub-workflows con un solo workflow nuevo;
- no suma nodos ni direcciones públicas a los de producción (descartado: un
  Webhook extra en cada sub-workflow);
- **nunca se publica**: Claude lo corre solo en modo `manual`, así que su
  Webhook no queda escuchando en producción;
- DEV sigue siendo la solución de fondo (E2), pero está diferida.

**Lo que hay que verificar primero (decide si sirve):** cuando el workflow de
prueba corre en `manual` y llama a otro con Execute Workflow, ¿corre el
**borrador** del sub-workflow o su **versión publicada**? Si corre la
publicada, este camino no sirve para probar antes de publicar (solo sirve
para probar lo publicado sin pasar por Chatwoot), y se vuelve a pensar.

**Pasos (etapa 2 en adelante):**
1. Buscar en la documentación de n8n (Context7) cómo resuelve Execute Workflow
   la versión del sub-workflow desde que existen borradores (n8n 2.x), y si el
   nodo tiene una opción para elegirla. Si la documentación lo dice claro, igual
   se comprueba con el paso 2.
2. Prueba con dos workflows descartables (`create_workflow_from_code` de
   `n8n-nativo`):
   - `ZZ Sub prueba`: trigger "When Executed by Another Workflow" → Set
     `{version: "publicada"}`. Publicarlo. Después cambiar el borrador a
     `{version: "borrador"}` **sin publicar**.
   - `ZZ Probar sub-workflow` como en la decisión, sin publicar.
   - `execute_workflow` `manual` del segundo con `{workflowId: <ZZ Sub prueba>,
     inputs: {}}` → mirar qué `version` volvió.
   - Ojo: un workflow nuevo puede necesitar que Dueño le active "MCP access"
     (el auto-expose está apagado) para que `n8n-nativo` lo vea y lo ejecute.
3. **Si vuelve "borrador":**
   - resolver cómo pasar `inputs` genéricos: los sub-workflows definen sus
     inputs uno por uno ("Define Below") y el Execute Workflow los mapea por
     nombre. Probar si el mapeo acepta el objeto entero por expresión; si no,
     ver otra forma, por ejemplo un modo de entrada distinto en el nodo;
   - probarlo con un sub-workflow simple de lectura (`Consultar stock`, dentista 36
     en consultorio 1) y después con `Stock` (agente: usar un `conversationId`
     de prueba propio, porque la memoria del chat queda guardada por esa clave);
   - sumar el paso "probar el borrador con `ZZ Probar sub-workflow`" en la skill
     `ciclo` (etapa 4), AGENTS.md ("Escribir en n8n") y la memoria de escritura
     en n8n.
4. **Si vuelve "publicada":** anotarlo acá, borrar los dos `ZZ` (Dueño, a mano)
   y dejar el camino actual (publicar con OK + `probar.py`) hasta DEV.
5. Borrar `ZZ Sub prueba` al terminar (Dueño). `ZZ Probar sub-workflow` queda
   si sirvió, siempre sin publicar.

**Terminó cuando:** se sabe qué versión corre, y si es el borrador, Claude
probó el borrador de un sub-workflow real antes de publicarlo y las reglas
(skill `ciclo`, AGENTS.md) lo dicen.

**Resultado (2026-10-03/04, inicio 00:08 UTC del 04/10):**
- La documentación no lo decía explícito (solo que en manual el sub-workflow
  no necesita estar publicado). Se comprobó con la prueba.
- `ZZ Sub prueba` (`htLCDmkOMrhPkFmA`) publicado con `version: "publicada"`,
  borrador cambiado a `"borrador"` sin publicar → `ZZ Probar sub-workflow`
  (`nnW5koHzNnL3h356`) en `manual` devolvió **`"borrador"`** (ejec. 11239). ✅
- Inputs genéricos: nodo `Sacar inputs` (Set en modo raw,
  `={{ $json.body.inputs }}`) y después el Execute Workflow sin
  `workflowInputs` (`workflowId` por expresión desde `Recibir pedido`). El
  sub-workflow con inputs declarados recibe los campos por nombre y descarta
  los que no declara (ejec. 11241). ✅
- `Consultar stock`: con dentista 36 devuelve 0 insumos porque **el 36 no tiene
  consultorio** (dato del plan corregido). Con dentista 9 (solo lectura):
  anestesia 78, igual a la base (ejec. 11245). ✅
- Agente `Stock` (dentista 9, `conversationId: zz-prueba-e1b`, "cuánta anestesia
  queda?") → "Te quedan 78 unidades de Anestesia (carpule)…" (ejec. 11247). ✅
- Limpieza: las 4 filas de `n8n_chat_histories` de `zz-prueba-e1b` no se pueden
  borrar con `db.py` (`claude_pruebas` sin permiso en esa tabla). Quedan; no
  molestan (sesión que nadie usa). Si Dueño quiere, las borra a mano.
- Hecho de paso: `setNodeParameter` sí acepta la ruta en formato JSON Pointer
  (`/assignments/assignments/0/value`).
- Reglas al día: AGENTS.md ("Escribir en n8n"), skill `ciclo` (etapa 4),
  memoria de escritura en n8n.
- Falta: que Dueño borre `ZZ Sub prueba` (está publicado, no hace nada);
  `ZZ Probar sub-workflow` queda, sin publicar. Lo que todavía no está
  comprobado es usarlo en un cambio real antes de publicar: el próximo cambio
  a un sub-workflow lo estrena.

### E2 — Armar DEV

Seguir el checklist de `estrategia-entornos-dev-prod.md` §3.2, guiado
(~30-40 min en Easypanel). Suma una 2ª entrada `n8n-mcp-dev` en `.mcp.json`,
también en solo lectura.

### E3 — La bandeja de pruebas apunta a DEV

Que la bandeja `Pruebas Claude` le pegue al webhook de DEV:
- con bot por bandeja: un bot nuevo `Bot pruebas` con la URL de DEV,
  conectado solo a esa bandeja;
- con webhook de cuenta: un filtro por bandeja en `Recepción anterior`
  (PROD ignora `Pruebas Claude`, DEV atiende solo esa). Es un nodo If después
  del Webhook, por `body.inbox.id`; lo arma Dueño en la UI.

Desde ahí, **WhatsApp real → PROD y pruebas de Claude → DEV, al mismo
tiempo**. Ya no hace falta el "swap" de webhook de la estrategia §4 punto 4,
que dejaba a PROD sin atender. Actualizar esa estrategia y `AGENTS.md`.

## Qué queda fuera

- **Flujos programados** (cierre del día, vencer renegociaciones, recuento).
  El MCP de n8n es de solo lectura y Claude no los puede disparar. En DEV los
  ejecuta Dueño a mano, o más adelante se les suma un disparador por webhook
  solo en DEV.
- Claude sigue sin editar workflows: los cambios los hace Dueño en la UI.

## Estado

- [x] `scripts/probar.py` escrito y probado.
- [x] Paso 1: bandeja `Pruebas Claude` (inbox id 3), con la asignación
  automática **apagada**. Si queda prendida, Chatwoot asigna la conversación a
  Dueño y el bot se calla (gate `Verificar label humano`).
- [x] Paso 2: es **webhook de cuenta** (`/webhook/93cec9c5-…`), así que la
  bandeja nueva le llega sola a `Recepción anterior`. En E3 hace falta el
  filtro por `body.inbox.id`.
- [x] Pasos 3, 5 y 6: config en `config/pruebas.local.json`; contactos
  `paciente` (<TEL_PRUEBA>01) y `dentista` (<TEL_PRUEBA>02).
- [x] Paso 8: `probar.py paciente "hola"` → el bot contestó en 22 s (conv. 16).
- [x] Paso 4: calendario `Pruebas Claude` creado (el ID va en el INSERT del
  dentista falso).
- [x] Paso 7: dentista falso cargado (`clientes` id 36; el paciente falso
  quedó como id 35, registrado por el bot). `probar.py dentista "hola"`: el
  bot lo trata como dentista.
- [x] Escritura de Claude en Supabase (02/10): instalada y probada. Rechaza
  borrar, vaciar o cambiar tablas, crear tablas, tocar el catálogo y
  `n8n_chat_histories`, escribir o borrar la auditoría, apagar triggers y
  hacerse admin. El tope corta en 21 filas y deja pasar 20. Deshacer anda
  para UPDATE, DELETE e INSERT. Lo que escribe n8n no entra en la auditoría
  (se comprobó con el nombre del paciente falso).
- [x] Pasos 9-10 (02/10): `pruebas/casos.md` armado y corrido una vez
  (23 ✅ y 2 ❌), con la limpieza escrita en el mismo archivo.
- [ ] E1b (03/10): ejecutar sub-workflows en borrador; planificado, nada armado.
- [ ] E2, E3.

## Escritura de Claude en Supabase

*Decidido con Dueño el 01/10: Claude escribe en Supabase (opción B), pero
nunca puede borrar una tabla ni hacer borrados masivos, y todo lo que cambia
por fuera de n8n queda auditado.*

### Cómo funciona

- **El MCP de Supabase sigue en solo lectura.** Entra como administrador:
  sin `--read-only` podría hacer `DROP TABLE` y no hay forma de recortarlo.
- **Claude escribe solo con `scripts/db.py`**, que entra con un usuario de
  base propio, `claude_pruebas`. Los límites los pone la base de datos, no
  la buena conducta de Claude:
  1. **No puede tocar la estructura.** No es dueño de ninguna tabla: no hay
     `DROP`, `ALTER`, `TRUNCATE` ni `CREATE`. Puede escribir solo en `turnos`,
     `turnos_eventos`, `clientes`, `renegociaciones_activas`,
     `bloqueos_agenda`, `movimientos_stock`, `mensajes_historial` y
     `resumenes_conversaciones`. El resto solo lo lee (catálogo de stock,
     tratamientos, consultorios). `n8n_chat_histories` no lo toca: para
     resetear la memoria de un contacto falso se abre otra conversación.
  2. **Tope de 20 filas.** Si un `UPDATE` o `DELETE` de Claude toca más de 20
     filas de una vez, la base lo rechaza y no cambia nada.
  3. **Auditoría.** Cada fila que Claude cambia queda en `auditoria_claude`,
     con su versión anterior, la nueva y el motivo. Lo que hace n8n no se
     anota ahí. Claude puede leer la auditoría pero no puede tocarla.
  4. **Deshacer.** `db.py deshacer <n>` vuelve una fila a como estaba usando
     la auditoría.
  5. **Modo producción.** Al pasar a producción se corre el SQL de abajo:
     desde ahí Claude solo puede ver y tocar filas de los teléfonos de prueba
     (`<TEL_PRUEBA>…`).

### Instalación (Dueño, SQL Editor de Supabase)

Cambiar `CAMBIAR-ESTA-CLAVE` por una contraseña larga antes de correrlo.

```sql
-- 1. Usuario de Claude
create role claude_pruebas login password 'CAMBIAR-ESTA-CLAVE'
  nosuperuser nocreatedb nocreaterole nobypassrls noinherit;
grant usage on schema public to claude_pruebas;

-- 2. Lectura de todo; escritura solo en la lista cerrada
grant select on all tables in schema public to claude_pruebas;
grant insert, update, delete on
  turnos, turnos_eventos, clientes, renegociaciones_activas, bloqueos_agenda,
  movimientos_stock, mensajes_historial, resumenes_conversaciones,
  recordatorios_config, recordatorios_enviados, precios_tratamientos,
  horarios_atencion, obras_sociales, obra_social_cambios,
  recuperacion_casos, recuperacion_envios, dentistas_tratamientos,
  bajas_dentistas
  to claude_pruebas;
-- recordatorios_ajustes: solo leer y cambiar (la franja de silencio en las
-- pruebas de recordatorios; plan archivado en Archivo/Recordatorios/planes/2026-10-16.md)
grant update on recordatorios_ajustes to claude_pruebas;
-- precios_ajustes: solo leer y cambiar la llave de precios (12/11,
-- today's plan/precios-rango-y-sin-precios.md)
grant update on precios_ajustes to claude_pruebas;
-- Ajustes de obra social, asignación y recuperación (migraciones 0002 y
-- 0003): solo leer y cambiar, igual que la base actual (sumado el 12/11)
grant update on obra_social_ajustes, asignacion_ajustes, recuperacion_ajustes
  to claude_pruebas;
grant usage on all sequences in schema public to claude_pruebas;

-- 3. RLS: n8n entra como administrador y no lo ve; claude_pruebas necesita
--    una política por tabla. Hoy abiertas (todo es de prueba).
do $$
declare t text;
begin
  foreach t in array array['turnos','turnos_eventos','clientes',
    'renegociaciones_activas','bloqueos_agenda','movimientos_stock',
    'mensajes_historial','resumenes_conversaciones',
    'recordatorios_config','recordatorios_enviados',
    'precios_tratamientos','horarios_atencion',
    'obras_sociales','obra_social_cambios',
    'recuperacion_casos','recuperacion_envios','dentistas_tratamientos',
    'bajas_dentistas'] loop
    execute format('create policy claude_escribe on public.%I for all
      to claude_pruebas using (true) with check (true)', t);
  end loop;
  foreach t in array array['recordatorios_ajustes','precios_ajustes',
    'obra_social_ajustes','asignacion_ajustes','recuperacion_ajustes'] loop
    execute format('create policy claude_lee on public.%I for select
      to claude_pruebas using (true)', t);
    execute format('create policy claude_cambia on public.%I for update
      to claude_pruebas using (true) with check (true)', t);
  end loop;
  foreach t in array array['tratamientos','consultorios','proveedores',
    'insumos','recetas_consumo','listas_compra','listas_compra_items',
    'ritmo_tratamientos'] loop
    execute format('create policy claude_lee on public.%I for select
      to claude_pruebas using (true)', t);
  end loop;
end $$;

-- 4. Auditoría
create table public.auditoria_claude (
  id bigint generated always as identity primary key,
  cuando timestamptz not null default now(),
  tabla text not null,
  operacion text not null,
  fila_antes jsonb,
  fila_despues jsonb,
  motivo text
);
alter table public.auditoria_claude enable row level security;
create policy claude_lee on public.auditoria_claude for select
  to claude_pruebas using (true);
grant select on public.auditoria_claude to claude_pruebas;

create function public.auditar_claude() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if session_user <> 'claude_pruebas' then
    return null;
  end if;
  insert into auditoria_claude (tabla, operacion, fila_antes, fila_despues, motivo)
  values (TG_TABLE_NAME, TG_OP,
    case when TG_OP <> 'INSERT' then to_jsonb(OLD) end,
    case when TG_OP <> 'DELETE' then to_jsonb(NEW) end,
    nullif(current_setting('app.motivo', true), ''));
  return null;
end $$;

-- 5. Tope de 20 filas por sentencia
create function public.tope_claude() returns trigger
language plpgsql security definer set search_path = public as $$
declare n int;
begin
  if session_user <> 'claude_pruebas' then
    return null;
  end if;
  select count(*) into n from filas;
  if n > 20 then
    raise exception 'Claude no puede cambiar % filas de % de una vez (tope 20)',
      n, TG_TABLE_NAME;
  end if;
  return null;
end $$;

do $$
declare t text;
begin
  foreach t in array array['turnos','turnos_eventos','clientes',
    'renegociaciones_activas','bloqueos_agenda','movimientos_stock',
    'mensajes_historial','resumenes_conversaciones',
    'recordatorios_config','recordatorios_ajustes','recordatorios_enviados',
    'precios_tratamientos','precios_ajustes','horarios_atencion',
    'obras_sociales','obra_social_ajustes','obra_social_cambios',
    'asignacion_ajustes','recuperacion_ajustes','recuperacion_casos',
    'recuperacion_envios','dentistas_tratamientos','bajas_dentistas'] loop
    execute format('create trigger auditar_claude after insert or update or delete
      on public.%I for each row execute function public.auditar_claude()', t);
    execute format('create trigger tope_claude_update after update on public.%I
      referencing old table as filas for each statement
      execute function public.tope_claude()', t);
    execute format('create trigger tope_claude_delete after delete on public.%I
      referencing old table as filas for each statement
      execute function public.tope_claude()', t);
  end loop;
end $$;

-- 6. Permisos de las funciones de trigger (plan
--    Archivo/base de datos/planes/2026-10-03-permisos-funciones.md, cambio 1;
--    sumado acá el 2026-10-12 al armar config/esquema-base.sql)
grant  execute on function public.auditar_claude()         to n8n_app, claude_pruebas;
grant  execute on function public.tope_claude()            to n8n_app, claude_pruebas;
grant  execute on function public.registrar_evento_turno() to claude_pruebas;
grant  execute on function public.obras_sociales_sin_mezcla() to claude_pruebas;
grant  execute on function public.turnos_copiar_obra_social() to claude_pruebas;
revoke execute on function public.auditar_claude()         from anon, authenticated, public;
revoke execute on function public.tope_claude()            from anon, authenticated, public;

-- 7. Historias clínicas (E1): solo funciones, sin acceso directo.
-- Sin políticas, auditoría extra ni tope: cada fila ya registra session_user.
grant execute on function public.hc_buscar_paciente(bigint,text,text),
    public.hc_crear_ficha(bigint,text,jsonb),
    public.hc_agregar_entrada(bigint,text,bigint,jsonb,jsonb),
    public.hc_leer_ficha(bigint,text,bigint,text,int),
    public.hc_exportar_ficha(bigint,text,bigint),
    public.hc_verificar_cadena(bigint), public.hc_firmar(bigint,bigint) to claude_pruebas;
revoke all on table public.hc_ajustes, public.hc_fichas, public.hc_entradas,
    public.hc_piezas, public.hc_firmas, public.hc_lecturas,
    public.hc_odontograma from claude_pruebas;
revoke all on sequence public.hc_fichas_id_seq, public.hc_entradas_id_seq,
    public.hc_piezas_id_seq, public.hc_firmas_id_seq, public.hc_lecturas_id_seq
    from claude_pruebas;
-- Todo GRANT general posterior termina con este REVOKE y la matriz.
-- Matriz hc_*: tablas/vista/secuencias deben dar false; funciones: solo
-- las seis públicas para n8n_app y las siete para claude_pruebas en pruebas.
with roles as (
    select rolname from pg_roles
    where rolname in ('anon','authenticated','n8n_app','claude_pruebas')
), objetos as (
    select c.oid,c.relname,c.relkind from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and left(c.relname,3) = 'hc_' and c.relkind in ('r','v','S')
)
select r.rolname as rol, o.relname as objeto,
    case when o.relkind = 'S' then 'secuencia' else 'tabla/vista' end as tipo,
    case when o.relkind = 'S' then has_sequence_privilege(r.rolname,o.oid,'USAGE,SELECT,UPDATE')
    else has_table_privilege(r.rolname,o.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER,MAINTAIN')
      or has_any_column_privilege(r.rolname,o.oid,'SELECT,INSERT,UPDATE,REFERENCES') end as tiene_permiso
from roles r cross join objetos o
union all
select r.rolname,p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')',
    'función EXECUTE',has_function_privilege(r.rolname,p.oid,'EXECUTE')
from roles r cross join pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public' and left(p.proname,3) = 'hc_'
order by 1,3,2;

```

En una clínica nueva, esto se corre **después** de `config/esquema-base.sql`
(paso 2.2 de `manual-instalacion.md`), que crea las tablas y `n8n_app`.

En la base actual, el punto 7 se corre aparte, con el mismo OK que la
migración 0005. **Todo `grant` general posterior termina con el `revoke`
y la matriz del punto 7.**

Notas:
- Los triggers miran `session_user`, no `current_user`. Así también se
  auditan los cambios que Claude provoca de rebote (ej. el evento que el
  trigger del historial escribe en `turnos_eventos` cuando Claude toca un
  turno).
- Para n8n los triggers salen enseguida (`session_user` es el administrador):
  no cambia nada de cómo anda el bot.

### Modo producción (correr el día del pase)

```sql
-- Con datos reales Claude pierde también las siete funciones hc_*.
revoke execute on function public.hc_buscar_paciente(bigint,text,text),
    public.hc_crear_ficha(bigint,text,jsonb),
    public.hc_agregar_entrada(bigint,text,bigint,jsonb,jsonb),
    public.hc_leer_ficha(bigint,text,bigint,text,int),
    public.hc_exportar_ficha(bigint,text,bigint),
    public.hc_verificar_cadena(bigint), public.hc_firmar(bigint,bigint) from claude_pruebas;

create function public.claude_es_prueba(p_cliente bigint) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from clientes
                 where id = p_cliente and numero like '<TEL_PRUEBA>%')
$$;

alter policy claude_escribe on clientes
  using (numero like '<TEL_PRUEBA>%') with check (numero like '<TEL_PRUEBA>%');
alter policy claude_escribe on turnos
  using (claude_es_prueba(cliente_id) or claude_es_prueba(dentista_id))
  with check (claude_es_prueba(cliente_id) or claude_es_prueba(dentista_id));
alter policy claude_escribe on turnos_eventos
  using (exists (select 1 from turnos t where t.id = turno_id
                 and (claude_es_prueba(t.cliente_id) or claude_es_prueba(t.dentista_id))))
  with check (true);
alter policy claude_escribe on renegociaciones_activas
  using (claude_es_prueba(cliente_id)) with check (claude_es_prueba(cliente_id));
alter policy claude_escribe on bloqueos_agenda
  using (claude_es_prueba(dentista_id)) with check (claude_es_prueba(dentista_id));
-- Horarios: solo los de los dentistas de prueba (plan horario-por-dentista)
alter policy claude_escribe on horarios_atencion
  using (claude_es_prueba(dentista_id)) with check (claude_es_prueba(dentista_id));
-- Tratamientos de cada dentista: igual que los horarios (tema 11, 15/11)
alter policy claude_escribe on dentistas_tratamientos
  using (claude_es_prueba(dentista_id)) with check (claude_es_prueba(dentista_id));
-- Bajas de dentistas: igual que los horarios (tema 11 b, 02/12). En producción
-- Claude solo carga bajas de dentistas de prueba; la real la carga el técnico.
alter policy claude_escribe on bajas_dentistas
  using (claude_es_prueba(dentista_id)) with check (claude_es_prueba(dentista_id));
alter policy claude_escribe on movimientos_stock
  using (claude_es_prueba(dentista_id)) with check (claude_es_prueba(dentista_id));
alter policy claude_escribe on mensajes_historial
  using (telefono like '<TEL_PRUEBA>%') with check (telefono like '<TEL_PRUEBA>%');
alter policy claude_escribe on resumenes_conversaciones
  using (telefono like '<TEL_PRUEBA>%') with check (telefono like '<TEL_PRUEBA>%');
-- Recordatorios: en producción Claude no cambia la configuración de la
-- clínica ni escribe avisos de pacientes reales.
drop policy claude_escribe on recordatorios_config;
drop policy claude_cambia on recordatorios_ajustes;
alter policy claude_escribe on recordatorios_enviados
  using (exists (select 1 from turnos t where t.id = turno_id
                 and (claude_es_prueba(t.cliente_id) or claude_es_prueba(t.dentista_id))))
  with check (exists (select 1 from turnos t where t.id = turno_id
                 and (claude_es_prueba(t.cliente_id) or claude_es_prueba(t.dentista_id))));
-- Precios: son de la clínica y no tienen teléfono de prueba con qué filtrar
-- (decisión 8 de Archivo/cerebro del agente/planes/2026-10-18-precios.md).
drop policy claude_escribe on precios_tratamientos;
revoke insert, update, delete on precios_tratamientos from claude_pruebas;
-- Obra social, asignación y recuperación (sumado el 12/11, mismo criterio):
-- la lista de obras sociales y los ajustes son de la clínica; los cambios,
-- casos y envíos, solo de pacientes de prueba.
drop policy claude_escribe on obras_sociales;
revoke insert, update, delete on obras_sociales from claude_pruebas;
drop policy claude_cambia on obra_social_ajustes;
drop policy claude_cambia on asignacion_ajustes;
drop policy claude_cambia on recuperacion_ajustes;
alter policy claude_escribe on obra_social_cambios
  using (claude_es_prueba(cliente_id)) with check (claude_es_prueba(cliente_id));
alter policy claude_escribe on recuperacion_casos
  using (claude_es_prueba(cliente_id)) with check (claude_es_prueba(cliente_id));
alter policy claude_escribe on recuperacion_envios
  using (exists (select 1 from recuperacion_casos c where c.id = caso_id
                 and claude_es_prueba(c.cliente_id)))
  with check (exists (select 1 from recuperacion_casos c where c.id = caso_id
                 and claude_es_prueba(c.cliente_id)));
```

### Desinstalar (si algún día hace falta)

```sql
do $$
declare t text;
begin
  foreach t in array array['turnos','turnos_eventos','clientes',
    'renegociaciones_activas','bloqueos_agenda','movimientos_stock',
    'mensajes_historial','resumenes_conversaciones',
    'recordatorios_config','recordatorios_ajustes','recordatorios_enviados',
    'precios_tratamientos','precios_ajustes','horarios_atencion',
    'obras_sociales','obra_social_ajustes','obra_social_cambios',
    'asignacion_ajustes','recuperacion_ajustes','recuperacion_casos',
    'recuperacion_envios','dentistas_tratamientos','bajas_dentistas',
    'tratamientos'] loop
    execute format('drop trigger if exists auditar_claude on public.%I', t);
    execute format('drop trigger if exists tope_claude_update on public.%I', t);
    execute format('drop trigger if exists tope_claude_delete on public.%I', t);
  end loop;
end $$;
drop owned by claude_pruebas;  -- saca permisos y políticas del rol
drop role claude_pruebas;
drop function if exists public.auditar_claude, public.tope_claude, public.claude_es_prueba;
-- auditoria_claude se deja: es el registro de lo que hizo Claude.
```
