> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 4. Probar
> - [x] 1 Planificar (OK Dueño 2026-10-15)
> - [x] 2 Construir · [x] 3 Validar (vuelta 1) · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo** (leídos por MCP el 2026-10-12):
> - Nuevos (creados por Codex el 2026-10-16, borrador): `Avisar al paciente` (`JZEfWBgoX5MWKhxJ`): 2026-10-16T02:08:35.769Z · `Enviar recordatorios de turnos` (`I8WHgH3sbXWp5EE8`, inactivo): 2026-10-16T02:09:43.952Z
> - A archivar al cerrar: `Recordatorios de Turnos (Polling 24h y 2h)` (`UOo3hU205nVtblCs`, inactivo): 2026-03-13T19:29:51.000Z
> - Sin cambios (solo se copia su armado): `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`), nodos 10-14: 2026-10-11T22:30:41.586Z (leído por Codex el 13/10)

# Recordatorios al paciente con cantidad y horario configurables

> **Para que Dueño revise antes del OK (12/10):**
> 1. **El bot no ve los avisos que manda el sistema.** Por eso el aviso se
>    guarda también en la memoria del chat. Ver "Contexto" y la decisión 4.
>    Esto también les pasa a los avisos que ya existen (tema 47 nuevo en
>    `hallazgos-documentacion.md`).
> 2. **SQL que corre Dueño:** solo la migración (Cambio 0). La preparación y
>    la limpieza de las pruebas van por `db.py`, salvo las filas de prueba de
>    la memoria del chat, que borra Dueño.
> 3. **Queda apagado:** se publica, pero el workflow programado no se activa
>    y los avisos quedan con `activo = false` hasta la salida (decisión 7).
> 4. **Lo que cambió con la revisión de Codex (15/10):** no se le recuerda un
>    turno que está en renegociación (decisión 9); justo antes de mandar se
>    vuelve a mirar el turno (decisión 10); el aviso tampoco sale si **la hora
>    de envío** cae de noche, aunque el momento previsto fuera antes de las 21
>    (decisión 2); cada falla avisa por Telegram y el lote sigue; las pruebas
>    pasan de 12 a 19 casos más 7 de límites que solo consultan la base, sin
>    mandar nada. Detalle de cada hallazgo al final del plan.

## Contexto

- **Qué pide la clínica.** En la pregunta D1 de `cuestionario-clinica.md`
  elige cuántos avisos le llegan al paciente antes del turno (de 0 a 3) y
  cuándo sale cada uno: "X horas antes" o "el día anterior a tal hora". La
  regla es que todo esté construido y probado antes de preguntar, y que la
  respuesta solo cambie valores (memoria `feedback_clinica_elige_valores`).
- **El workflow viejo no sirve.** `Recordatorios de Turnos (Polling 24h y 2h)`
  es de marzo, lee una planilla de Google, manda por Twilio sin configurar y
  tiene casi todos los nodos sin conectar. Se hace de cero y el viejo se
  archiva al cerrar.
- **`turnos` hoy:** las columnas `recordatorio_24h_enviado` y
  `recordatorio_2h_enviado` son fijas y no alcanzan para N avisos. Las
  escriben los dos `Insertar turno`, así que no se tocan (quedan para sacar
  más adelante). `turnos.updated_at` **no se mueve nunca**: no hay trigger
  que lo actualice. Lo que sí registra cada alta y cada cambio de horario es
  `turnos_eventos` (`tipo` = `creado` / `reprogramado`, con `created_at`).
- **Cómo se le escribe hoy a un paciente:** como en `Cancelar turno
  (dentista)`, nodos 10-14. Se busca el contacto en Chatwoot por teléfono, se
  toma la conversación con actividad más reciente, se manda por HTTP y se
  guarda en `mensajes_historial`.
- **Hallazgo: el bot no ve esos avisos.** El modelo del Cerebro solo recibe
  `chatInput` y su memoria del chat (`n8n_chat_histories`, clave
  `conversationId`, ventana 15). `Traer historial de conversacion` lee
  `mensajes_historial`, pero solo lo usa `Preparar reintento`, que es parte
  del grounding apagado. Si el paciente contesta "no puedo ir" a un
  recordatorio guardado solo en `mensajes_historial`, el bot no sabe de qué
  turno le habla.
- **Plantillas de Meta:** con el integrador, todo aviso que sale fuera de la
  ventana de 24 h va como plantilla (`pase-a-produccion.md`, decisión 2), y
  Meta cobra cada uno desde el primero (`integrador-whatsapp.md`). Este plan
  no arma la plantilla, pero deja el envío en un solo nodo para que el cambio
  sea ahí.
- **No depende de Stock 42/43** (`stock-lista-y-criticos.md`): son otros
  destinatarios, otras tablas y otros workflows.

## Alcance

Entra:
- la migración de 3 tablas;
- el sub-workflow `Avisar al paciente`;
- el workflow programado `Enviar recordatorios de turnos`;
- las pruebas en borrador y la publicación sin activar.

No entra:
- la plantilla de Meta (va con el integrador);
- activar el workflow programado y cargar la respuesta de D1 (va con la
  salida);
- pasar los otros avisos al paciente a `Avisar al paciente`. Eso es el
  tema 47: se decide aparte, y este sub-workflow queda listo para eso;
- sacar las columnas viejas de `turnos`.

## Decisiones (con el porqué)

### 1. Solo avisa, no pide confirmación (Dueño, 12/10)

El mensaje termina con "si no podés venir avisame y lo movemos". **Por qué:**
el bot ya sabe cancelar y reagendar, así que no hace falta un estado nuevo
del turno, ni cambiar el prompt del Cerebro, ni decidir qué pasa si el
paciente no contesta.

### 2. De noche no sale (Dueño, 12/10)

Si el momento de un aviso cae entre `silencio_desde` (21:00) y
`silencio_hasta` (08:00), hora de la clínica, ese aviso no se manda: no se
corre a otra hora. Las dos horas son valores de la base.

Lo mismo con la **hora real de envío** (revisión de Codex, punto 9): por la
tolerancia de la decisión 6, un aviso previsto a las 20:50 podría salir a las
21:05. Por eso se miran las dos horas, la prevista y la de envío, y si
cualquiera de las dos cae en la franja, no sale. Ejemplo: previsto 20:50,
n8n corre 21:05 → no sale. Previsto 7:50, n8n corre 8:05 → tampoco, porque
el previsto ya era de noche.

### 3. La configuración vive en la base, una fila por aviso

Van en `recordatorios_config` (de 0 a 3 filas) y `recordatorios_ajustes`
(una sola fila, con la franja de silencio y la zona horaria). **Por qué:** la
respuesta de D1 se carga con un `INSERT` o un `UPDATE`, sin tocar n8n. Hay un
n8n y un Supabase por clínica, así que no hace falta una columna de clínica.
La zona horaria queda como dato porque las clínicas de Brasil la van a
cambiar (el resto del sistema la tiene escrita a mano; ver
`idioma-portugues-switch.md`).

### 4. Un solo enviador, que además guarda el aviso en la memoria del chat

Es el sub-workflow `Avisar al paciente`. Después de mandar el mensaje,
escribe en `mensajes_historial` **y** en `n8n_chat_histories` como mensaje
`ai`, con el mismo formato que guarda el agente (leído en la base:
`{"type":"ai","content":…,"tool_calls":[],…}`). **Por qué:** así, cuando el
paciente contesta, el Cerebro ve el recordatorio en su memoria y sabe de qué
turno se habla. Y cuando llegue el integrador, el cambio a plantilla se hace
en un solo nodo. Siempre devuelve un ítem `{ enviado, motivo,
conversation_id }` (patrón "sub-workflow sin respuesta").

### 5. Para no repetir un aviso, la fila se reserva antes de mandar

`recordatorios_enviados` tiene `UNIQUE (turno_id, aviso_orden,
turno_inicio)`. El workflow inserta con `ON CONFLICT DO NOTHING` y manda solo
si insertó. **Por qué:** Meta cobra cada aviso, y una corrida repetida o
superpuesta no puede mandar dos veces. La clave lleva el horario del turno:
si se reagenda, el horario nuevo vuelve a tener sus avisos, sin tocar los
workflows de reagendar. Si el envío falla, **no se reintenta**: queda
`fallido` y sale un Telegram. Así no hay riesgo de mandarlo dos veces.

Toda falla dentro del lote (reservar, mandar, guardar en la memoria, marcar
el resultado) **avisa por Telegram y sigue con el próximo paciente**
(revisión de Codex, puntos 7 y 8; patrón 8 de `auditoria nocturna/patrones.md`).
Si el mensaje salió pero no quedó en la memoria del chat, el resultado es
`enviado: true, motivo: ok_sin_memoria`: se cobró y llegó, pero el bot no lo
va a ver, y Dueño se entera.

### 6. Cuándo toca un aviso

Corre cada 15 minutos. Un aviso toca si se cumple todo esto:
- el turno está `confirmado` y todavía no empezó;
- el turno no tiene una renegociación `pendiente` (decisión 9);
- el aviso está `activo`;
- el momento del aviso ya pasó, pero hace menos de 1 hora (tolerancia por si
  n8n estuvo caído; pasada la hora, no sale);
- ni el momento del aviso ni la hora de envío caen en la franja de silencio
  (decisión 2);
- el turno se creó o se reprogramó **antes** de ese momento (último evento
  `creado`/`reprogramado` en `turnos_eventos`). **Por qué:** a quien reserva
  a las 9 un turno para las 11 no le sirve un "te recuerdo" a las 9:15. Se usa
  `turnos_eventos` porque `turnos.updated_at` no se mueve;
- no hay una fila para ese aviso en `recordatorios_enviados`.

El momento es `inicio del turno − horas_antes` o `(fecha del turno − 1 día) +
hora_fija`, siempre en la zona de la clínica (`AT TIME ZONE`).

"Ahora" entra a la consulta como parámetro (`$1`, la hora de n8n) y no como
`now()`. **Por qué:** así la misma consulta se puede correr en las pruebas
con una hora inventada (las 20:59, las 21:00, 59 o 61 minutos tarde) sin
mandar ningún mensaje.

### 7. Interruptor doble, apagado hasta la salida

El workflow programado se publica **sin activar** (igual que los crons de
Stock, paso 46) y los avisos quedan con `activo = false`. **Por qué:** sin
plantilla de Meta y sin la respuesta de D1, no tiene que salir nada a los
pacientes reales. En la salida: cargar D1, activar el workflow y probar con un
turno de Dueño.

### 8. Texto del aviso

Formato: "Hola Ana, te recuerdo tu turno de mañana jueves 16/10 a las 10:30
con Dentista A. Si no podés venir avisame y lo movemos". Sin ¿ ni ¡ y con el
estilo del bot (memoria `feedback_bot_lo_mas_humano_posible`). Lleva 4
variables (nombre, cuándo, hora y dentista), que son las mismas que tendría
la plantilla de Meta.

### 9. Turno en renegociación: no se recuerda (revisión de Codex, punto 1)

`Detectar turnos afectados` abre una renegociación cuando el dentista
bloquea el día, y el turno sigue `confirmado`. Si no se filtra, el paciente
recibe "tenemos que mover tu turno" y después "te recuerdo tu turno". Por
eso, si el turno tiene una fila `pendiente` en `renegociaciones_activas`, el
aviso no sale. Si la renegociación se resuelve reagendando, el horario nuevo
tiene sus avisos (decisión 5).

### 10. Justo antes de mandar se vuelve a mirar el turno (revisión de Codex, punto 2)

La consulta trae todos los avisos de una vez y el lote los manda de a uno.
Entre la consulta y el envío, un turno se puede cancelar, mover o entrar en
renegociación. Por eso la reserva (B4) solo se hace si el turno **sigue**
`confirmado`, con el mismo horario y sin renegociación pendiente, todo en la
misma sentencia. Si cambió, no se reserva y no sale. Queda una ventana de
milisegundos entre la reserva y el envío: se acepta.

## Encargo para el constructor

Va con marcadores; los valores reales están en `config/datos-clinica.local.md`.
**No tocar:** ningún workflow existente, ni las columnas
`recordatorio_24h_enviado`/`recordatorio_2h_enviado`. **Terminó cuando:** los
dos workflows nuevos pasan `validate_workflow` sin errores, `Avisar al
paciente` devuelve siempre un ítem `{ enviado, motivo, conversation_id }` y
`Enviar recordatorios de turnos` queda guardado sin activar.

### Cambio 0 — Migración (la corre Dueño en el SQL Editor; Claude la verifica)

```sql
begin;

-- `id` aparte de `orden`: `db.py deshacer` necesita una columna `id`
-- (revisión de Codex, punto 5). "by default" para que deshacer un DELETE
-- pueda volver a insertar la fila con su id.
create table public.recordatorios_config (
  id          bigint generated by default as identity primary key,
  orden       smallint not null unique check (orden between 1 and 3),
  modo        text not null check (modo in ('horas_antes', 'dia_anterior')),
  horas_antes smallint check (horas_antes between 1 and 72),
  hora_fija   time,
  activo      boolean not null default false,
  constraint recordatorios_config_dato_del_modo check (
    (modo = 'horas_antes'  and horas_antes is not null and hora_fija is null) or
    (modo = 'dia_anterior' and hora_fija is not null and horas_antes is null))
);

create table public.recordatorios_ajustes (
  id             smallint primary key default 1 check (id = 1),
  silencio_desde time not null default '21:00',
  silencio_hasta time not null default '08:00',
  zona_horaria   text not null default 'America/Argentina/Buenos_Aires'
);
insert into public.recordatorios_ajustes default values;

create table public.recordatorios_enviados (
  id              bigint generated always as identity primary key,
  turno_id        bigint not null references public.turnos(id) on delete cascade,
  aviso_orden     smallint not null,
  turno_inicio    timestamptz not null,
  estado          text not null default 'reservado'
                  check (estado in ('reservado', 'enviado', 'fallido', 'sin_conversacion')),
  conversation_id text,
  created_at      timestamptz not null default now(),
  unique (turno_id, aviso_orden, turno_inicio)
);

alter table public.recordatorios_config   enable row level security;
alter table public.recordatorios_ajustes  enable row level security;
alter table public.recordatorios_enviados enable row level security;

grant select, insert, update, delete on public.recordatorios_config,
  public.recordatorios_ajustes, public.recordatorios_enviados to n8n_app;
grant usage, select on sequence public.recordatorios_enviados_id_seq,
  public.recordatorios_config_id_seq to n8n_app;

-- Pruebas (pruebas-automaticas.md): escribir config y enviados; en ajustes,
-- leer y cambiar (caso 9 y la limpieza cambian la franja de silencio).
grant select, update on public.recordatorios_ajustes to claude_pruebas;
grant select, insert, update, delete on public.recordatorios_config,
  public.recordatorios_enviados to claude_pruebas;
grant usage, select on sequence public.recordatorios_enviados_id_seq,
  public.recordatorios_config_id_seq to claude_pruebas;
create policy claude_escribe on public.recordatorios_config for all
  to claude_pruebas using (true) with check (true);
create policy claude_escribe on public.recordatorios_enviados for all
  to claude_pruebas using (true) with check (true);
create policy claude_lee on public.recordatorios_ajustes for select
  to claude_pruebas using (true);
create policy claude_cambia on public.recordatorios_ajustes for update
  to claude_pruebas using (true) with check (true);

-- Auditoría y tope de 20 filas, igual que las otras tablas que escribe
-- Claude (pruebas-automaticas.md, "Instalación", parte 5).
do $$
declare t text;
begin
  foreach t in array array['recordatorios_config','recordatorios_ajustes',
    'recordatorios_enviados'] loop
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

commit;
```

Verificación (Claude, por MCP): las 3 tablas con `rowsecurity = true`, 1 fila
en `recordatorios_ajustes` y 0 en las otras dos, y los 3 triggers en cada
una. Prueba corta con `db.py`: un `insert` en `recordatorios_config` aparece
en `db.py auditoria` y `db.py deshacer` lo borra.

✅ **(16/10, 02:09 UTC) Corrido por Dueño y verificado con `db.py`:** las 3
tablas con RLS y 3 triggers cada una; `recordatorios_ajustes` con 1 fila
(21:00 / 08:00 / Buenos Aires), las otras dos vacías. Prueba de auditoría:
insert en `recordatorios_config` → cambio 1606 → `deshacer 1606` → 0 filas.

Al cerrar se actualizan (revisión de Codex, punto 3):
- `config/esquema-base.sql`: la sección de tablas, los grants a `n8n_app` y
  la cuenta de "17 tablas", que pasa a 20;
- `pruebas-automaticas.md`, "Instalación": los permisos de `claude_pruebas`
  y las 3 tablas en la lista del `do $$` de los triggers (y en "Desinstalar");
- `pruebas-automaticas.md`, "Modo producción": en producción Claude no
  cambia la configuración de la clínica ni escribe avisos de pacientes
  reales:

  ```sql
  drop policy claude_escribe on recordatorios_config;
  drop policy claude_cambia on recordatorios_ajustes;
  alter policy claude_escribe on recordatorios_enviados
    using (exists (select 1 from turnos t where t.id = turno_id
                   and (claude_es_prueba(t.cliente_id) or claude_es_prueba(t.dentista_id))))
    with check (exists (select 1 from turnos t where t.id = turno_id
                   and (claude_es_prueba(t.cliente_id) or claude_es_prueba(t.dentista_id))));
  ```

### Cambio A — workflow nuevo `Avisar al paciente` (sub-workflow)

Settings: `executionOrder: v1`, `errorWorkflow` = `Notificación de error`
(`GauPCQRT2vpzfG9C`). Credenciales que se reusan: `Header Auth - Agente
(chatwoot admin)` (`Go0HhtlskCjSC2sV`) para buscar, `Header Auth - Agent Bot
(Recepción Anterior)` (`FYcxpI51skYx27JV`) para mandar, `Postgres account`
(`BxgCJtUlvqAcshZQ`) y `Aviso de errores` (`MPve2V985WcfShFv`, Telegram).

**A1. `When Executed by Another Workflow`** (`executeWorkflowTrigger` v1.1).
Inputs "Define below": `telefono` (string), `mensaje` (string), `origen`
(string; hoy siempre `recordatorio`).

**A2. `Buscar contacto en Chatwoot`** (HTTP Request v4.5, GET).
URL `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/search?q={{ encodeURIComponent($json.telefono) }}`,
Header Auth `Go0HhtlskCjSC2sV`. Settings: `onError: continueRegularOutput`,
`alwaysOutputData: true`.

**A3. `Buscar conversaciones`** (HTTP Request v4.5, GET), igual que el nodo 11
de `Cancelar turno (dentista)`, pero **solo si hay contacto**: lo cubre A2b.
URL `=https://<CHATWOOT_HOST>/api/v1/accounts/1/contacts/{{ $('Buscar contacto en Chatwoot').item.json.payload[0].id }}/conversations`,
Header Auth `Go0HhtlskCjSC2sV`. Settings: `onError: continueRegularOutput`,
`alwaysOutputData: true`.

Orden: A2 → **A2b `¿Encontró contacto?`** (If v2.2, condición boolean
`={{ ($json.payload || []).length > 0 }}` es true) → true: A3 · false: A5.

**A4. `Elegir conversación`** (Code v2, `runOnceForAllItems`):

```js
const lista = $input.first().json.payload || [];
const ordenadas = [...lista].sort((a, b) => (b.last_activity_at || 0) - (a.last_activity_at || 0));
const id = ordenadas.length ? ordenadas[0].id : null;
return [{ json: { conversation_id: id ? String(id) : null } }];
```

**A4b. `¿Tiene conversación?`** (If v2.2): condición boolean
`={{ !!$json.conversation_id }}` es true. Se usa `!!` sobre el valor crudo
(nunca `Number(...)`, ver la fila de `¿Tiene conversación?` de Renegociación
en `node-list-sistema.md`) → true: A6 · false: A5.

**Todos los Telegram de los dos workflows** (A5, A10, A12, B9, B10):
Telegram v1.2, credencial `MPve2V985WcfShFv`, `chatId` = `<TELEGRAM_CHAT_ID>`
(el mismo de `Cancelar turno (dentista)`, nodo 08), settings
`onError: continueRegularOutput`: si Telegram falla, el resultado sale igual.

**A5. `Avisar sin conversación por Telegram`**, texto
`=No encontré la conversación de Chatwoot del {{ $('When Executed by Another Workflow').first().json.telefono }} para mandarle un aviso ({{ $('When Executed by Another Workflow').first().json.origen }}). No se mandó: avisarle a mano.`
→ A9.

**A6. `Mandar mensaje`** (HTTP Request v4.5, POST), igual que el nodo 13 de
`Cancelar turno (dentista)`.
URL `=https://<CHATWOOT_HOST>/api/v1/accounts/1/conversations/{{ $json.conversation_id }}/messages`,
Authentication `genericCredentialType` → `httpHeaderAuth` `FYcxpI51skYx27JV`;
`sendHeaders: true` con `Content-Type` = `application/json`; `sendBody: true`,
Body Parameters: `content` = `={{ $('When Executed by Another Workflow').first().json.mensaje }}`.
Settings: `onError: continueErrorOutput` → salida 0: A7 · salida 1: A10.

**A7. `Guardar aviso en historial y memoria`** (Postgres v2.7, executeQuery):

```sql
with h as (
  insert into mensajes_historial (conversation_id, telefono, rol, contenido)
  values ($1, $2, 'assistant', $3)
  returning 1
)
insert into n8n_chat_histories (session_id, message)
select $1, jsonb_build_object(
  'type', 'ai', 'content', $3::text, 'tool_calls', '[]'::jsonb,
  'additional_kwargs', '{}'::jsonb, 'response_metadata', '{}'::jsonb,
  'invalid_tool_calls', '[]'::jsonb)
from h;
```

Query Replacement:
`={{ [$('Elegir conversación').first().json.conversation_id, $('When Executed by Another Workflow').first().json.telefono, $('When Executed by Another Workflow').first().json.mensaje] }}`.
Settings: `onError: continueErrorOutput`, `alwaysOutputData: true` → salida
0: A8 · salida 1: A12. El mensaje ya salió: un fallo acá no puede tirar el
resultado (memoria `project_patron_error_no_capturado_tira_respuesta`), pero
tiene que avisar (revisión de Codex, punto 8).

**A8. `Respuesta enviado`** (Set v3.4, sin Include Other Fields):
`enviado` (Boolean) `true` · `motivo` (String) `ok` · `conversation_id`
(String) `={{ $('Elegir conversación').first().json.conversation_id }}`.

**A9. `Respuesta sin conversación`** (Set v3.4, sin Include Other Fields):
`enviado` (Boolean) `false` · `motivo` (String) `sin_conversacion` ·
`conversation_id` (String) `=` (vacío).

**A10. `Avisar falla de envío por Telegram`**, texto
`=Falló el envío de un aviso ({{ $('When Executed by Another Workflow').first().json.origen }}) al {{ $('When Executed by Another Workflow').first().json.telefono }}. No se reintenta: avisarle a mano.`
→ A11.

**A11. `Respuesta falló envío`** (Set v3.4, sin Include Other Fields):
`enviado` (Boolean) `false` · `motivo` (String) `fallo_envio` ·
`conversation_id` (String)
`={{ $('Elegir conversación').first().json.conversation_id }}`.

**A12. `Avisar falla de memoria por Telegram`**, texto
`=El aviso ({{ $('When Executed by Another Workflow').first().json.origen }}) al {{ $('When Executed by Another Workflow').first().json.telefono }} salió, pero no se guardó en el historial ni en la memoria del chat: si el paciente contesta, el bot no lo va a ver.`
→ A13.

**A13. `Respuesta enviado sin memoria`** (Set v3.4, sin Include Other
Fields): `enviado` (Boolean) `true` · `motivo` (String) `ok_sin_memoria` ·
`conversation_id` (String)
`={{ $('Elegir conversación').first().json.conversation_id }}`.

Conexiones:
- de `When Executed by Another Workflow` salida 0 → `Buscar contacto en Chatwoot` entrada 0
- de `Buscar contacto en Chatwoot` salida 0 → `¿Encontró contacto?` entrada 0
- de `¿Encontró contacto?` salida 0 (true) → `Buscar conversaciones` entrada 0
- de `¿Encontró contacto?` salida 1 (false) → `Avisar sin conversación por Telegram` entrada 0
- de `Buscar conversaciones` salida 0 → `Elegir conversación` entrada 0
- de `Elegir conversación` salida 0 → `¿Tiene conversación?` entrada 0
- de `¿Tiene conversación?` salida 0 (true) → `Mandar mensaje` entrada 0
- de `¿Tiene conversación?` salida 1 (false) → `Avisar sin conversación por Telegram` entrada 0
- de `Avisar sin conversación por Telegram` salida 0 → `Respuesta sin conversación` entrada 0
- de `Mandar mensaje` salida 0 → `Guardar aviso en historial y memoria` entrada 0
- de `Mandar mensaje` salida 1 (error) → `Avisar falla de envío por Telegram` entrada 0
- de `Guardar aviso en historial y memoria` salida 0 → `Respuesta enviado` entrada 0
- de `Guardar aviso en historial y memoria` salida 1 (error) → `Avisar falla de memoria por Telegram` entrada 0
- de `Avisar falla de envío por Telegram` salida 0 → `Respuesta falló envío` entrada 0
- de `Avisar falla de memoria por Telegram` salida 0 → `Respuesta enviado sin memoria` entrada 0

### Cambio B — workflow nuevo `Enviar recordatorios de turnos` (programado)

Settings: `executionOrder: v1`, `timezone: America/Argentina/Buenos_Aires`,
`errorWorkflow` = `GauPCQRT2vpzfG9C`. **Se guarda sin activar.**

**B1. `Schedule Trigger`** (v1.2): cada 15 minutos.

**B2. `Avisos que tocan`** (Postgres v2.7, executeQuery, `Postgres account`):

```sql
with aj as (
  select zona_horaria, silencio_desde, silencio_hasta
  from recordatorios_ajustes where id = 1
),
cand as (
  select t.id as turno_id, rc.orden as aviso_orden,
         ((t.fecha + t.hora_inicio) at time zone aj.zona_horaria) as turno_inicio,
         case rc.modo
           when 'horas_antes' then ((t.fecha + t.hora_inicio) at time zone aj.zona_horaria)
                                   - make_interval(hours => rc.horas_antes)
           else (((t.fecha - 1) + rc.hora_fija) at time zone aj.zona_horaria)
         end as momento,
         t.fecha::text as fecha_txt,
         to_char(t.hora_inicio, 'HH24:MI') as hora,
         (t.fecha - ($1::timestamptz at time zone aj.zona_horaria)::date) as dias_hasta,
         cli.numero as telefono, cli.nombre as nombre_paciente,
         den.nombre as nombre_dentista,
         coalesce((select max(e.created_at) from turnos_eventos e
                   where e.turno_id = t.id and e.tipo in ('creado', 'reprogramado')),
                  t.created_at) as ultimo_cambio,
         aj.zona_horaria, aj.silencio_desde, aj.silencio_hasta
  from turnos t
  join clientes cli on cli.id = t.cliente_id
  join clientes den on den.id = t.dentista_id
  cross join recordatorios_config rc
  cross join aj
  where rc.activo
    and t.estado = 'confirmado'
    and t.fecha between ($1::timestamptz at time zone aj.zona_horaria)::date
                    and ($1::timestamptz at time zone aj.zona_horaria)::date + 4
    and not exists (select 1 from renegociaciones_activas r
                    where r.turno_id = t.id and r.estado = 'pendiente')
)
select c.*
from cand c
where c.momento <= $1::timestamptz
  and $1::timestamptz < c.momento + interval '1 hour'
  and $1::timestamptz < c.turno_inicio
  and c.ultimo_cambio < c.momento
  -- decisión 2: ni la hora prevista ni la de envío en la franja de silencio
  and not exists (
        select 1
        from (values ((c.momento at time zone c.zona_horaria)::time),
                     (($1::timestamptz at time zone c.zona_horaria)::time)) v(h)
        where case
                when c.silencio_desde > c.silencio_hasta
                  then v.h >= c.silencio_desde or v.h < c.silencio_hasta
                else v.h >= c.silencio_desde and v.h < c.silencio_hasta
              end)
  and not exists (select 1 from recordatorios_enviados re
                  where re.turno_id = c.turno_id
                    and re.aviso_orden = c.aviso_orden
                    and re.turno_inicio = c.turno_inicio)
order by c.momento;
```

Query Replacement: `={{ [$now.toISO()] }}`. Settings: `alwaysOutputData:
false` (con 0 filas, la corrida termina ahí). En las pruebas de límites se
corre **este mismo texto** por MCP con `$1` reemplazado por una hora fija
(se copia del nodo, no de este plan).

**B3. `Loop Over Items`** (Split in Batches v3, batch 1).

**B4. `Reservar aviso`** (Postgres v2.7, executeQuery). Reserva solo si el
turno sigue igual (decisión 10):

```sql
insert into recordatorios_enviados (turno_id, aviso_orden, turno_inicio)
select t.id, $2, $3::timestamptz
from turnos t
cross join recordatorios_ajustes aj
where t.id = $1 and aj.id = 1
  and t.estado = 'confirmado'
  and ((t.fecha + t.hora_inicio) at time zone aj.zona_horaria) = $3::timestamptz
  and not exists (select 1 from renegociaciones_activas r
                  where r.turno_id = t.id and r.estado = 'pendiente')
on conflict do nothing
returning id;
```

Query Replacement `={{ [$json.turno_id, $json.aviso_orden, $json.turno_inicio] }}`.
Settings: `alwaysOutputData: true`, `onError: continueErrorOutput` → salida
0: B5 · salida 1: B9.

**B5. `¿Se reservó?`** (If v2.2): boolean `={{ Boolean($json.id) }}` es true.

**B6. `Armar recordatorio`** (Code v2, `runOnceForEachItem`):

```js
const a = $('Loop Over Items').item.json;
const dias = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];
const [y, m, d] = String(a.fecha_txt).split('-').map(Number);
const dia = dias[new Date(Date.UTC(y, m - 1, d)).getUTCDay()];
const faltan = Number(a.dias_hasta);
const cuando = faltan === 0 ? 'de hoy'
  : faltan === 1 ? `de mañana ${dia} ${d}/${m}`
  : `del ${dia} ${d}/${m}`;
const saludo = a.nombre_paciente ? `Hola ${a.nombre_paciente}` : 'Hola';
const mensaje = `${saludo}, te recuerdo tu turno ${cuando} a las ${a.hora} con ${a.nombre_dentista}. Si no podés venir avisame y lo movemos`;
return { json: { reserva_id: $json.id, telefono: a.telefono, mensaje } };
```

**B7. `Call 'Avisar al paciente'`** (Execute Workflow v1.2, `Avisar al
paciente` por id, `waitForSubWorkflow: true`). Inputs: `telefono`
`={{ $json.telefono }}`, `mensaje` `={{ $json.mensaje }}`, `origen`
`recordatorio`. Settings: `onError: continueRegularOutput`.

**B8. `Marcar resultado`** (Postgres v2.7, executeQuery):
`update recordatorios_enviados set estado = $2, conversation_id = nullif($3, '') where id = $1`
con Query Replacement
`={{ [$('Armar recordatorio').item.json.reserva_id, $json.enviado === true ? 'enviado' : ($json.motivo === 'sin_conversacion' ? 'sin_conversacion' : 'fallido'), $json.conversation_id || ''] }}`.
`enviado: true` (con `ok` o `ok_sin_memoria`) queda `enviado`. Si el
sub-workflow falla entero, `enviado` no viene y queda `fallido` (y avisa su
`errorWorkflow`). Settings: `alwaysOutputData: true`, `onError:
continueErrorOutput` → salida 0: B3 · salida 1: B10.

**B9. `Avisar falla al reservar por Telegram`**, texto
`=No pude reservar el aviso {{ $('Loop Over Items').item.json.aviso_orden }} del turno {{ $('Loop Over Items').item.json.turno_id }}: no se mandó. Error: {{ $json.error?.message || $json.message || 'sin detalle' }}`
→ B3.

**B10. `Avisar falla al marcar por Telegram`**, texto
`=El aviso de la reserva {{ $('Armar recordatorio').item.json.reserva_id }} (turno {{ $('Loop Over Items').item.json.turno_id }}) se procesó, pero no pude guardar el resultado: quedó como 'reservado'. Revisar a mano si salió.`
→ B3.

Conexiones:
- de `Schedule Trigger` salida 0 → `Avisos que tocan` entrada 0
- de `Avisos que tocan` salida 0 → `Loop Over Items` entrada 0
- de `Loop Over Items` salida 1 (loop) → `Reservar aviso` entrada 0
- de `Reservar aviso` salida 0 → `¿Se reservó?` entrada 0
- de `Reservar aviso` salida 1 (error) → `Avisar falla al reservar por Telegram` entrada 0
- de `Avisar falla al reservar por Telegram` salida 0 → `Loop Over Items` entrada 0
- de `¿Se reservó?` salida 0 (true) → `Armar recordatorio` entrada 0
- de `¿Se reservó?` salida 1 (false) → `Loop Over Items` entrada 0
- de `Armar recordatorio` salida 0 → `Call 'Avisar al paciente'` entrada 0
- de `Call 'Avisar al paciente'` salida 0 → `Marcar resultado` entrada 0
- de `Marcar resultado` salida 0 → `Loop Over Items` entrada 0
- de `Marcar resultado` salida 1 (error) → `Avisar falla al marcar por Telegram` entrada 0
- de `Avisar falla al marcar por Telegram` salida 0 → `Loop Over Items` entrada 0
- `Loop Over Items` salida 0 (done): sin destino.

### Construcción (16/10, Codex)

A con 15 nodos y B con 10, los dos sin publicar; B inactivo.
`validate_workflow` de n8n-nativo: los dos válidos, sin errores. Hay una
advertencia en B9 (`$json.error` sin un nodo anterior que lo dé), que es
esperable: el dato llega por la salida de error de `Reservar aviso`.

**Decisiones fuera del encargo (Codex):**
- Validó código armado a partir de lo guardado, porque el validador nativo
  no acepta ids.

**Validar (16/10, vuelta 1):** el revisor (Sonnet) dice **"Coincide"**:
los 15 nodos de A y los 10 de B, con sus conexiones, iguales al encargo, y
ningún patrón de `patrones.md` repetido. Fuera del encargo, solo valores por
defecto que no cambian nada (`mode: once` y `convertFieldsToString: true` en
el Execute Workflow, y opciones vacías).

**Publicado `Avisar al paciente` antes de probar (16/10, ~02:15 UTC, OK de
Dueño):** el programado, aunque corra en borrador, llama a la versión
**publicada** del sub-workflow (memoria
`project_borrador_llama_subworkflow_publicado`). No tiene riesgo: solo lo
llama el programado, que sigue sin publicar y apagado. `activeVersionId`
`01c3fa92-7c58-48ef-8624-fe44f02d4e6d`. Las pruebas quedan para otra sesión,
en una sola sentada.

## Verificación

### Preparación (Claude con `db.py`, dentro del tope de 20 filas)

- Paciente **35** y dentista **36**. Antes, confirmar que el 35 tiene
  conversación en Chatwoot (si no, mandar un mensaje con
  `scripts/probar.py`).
- Para el caso 15 se siembra con `db.py` una ficha aparte,
  `[PRUEBA] Sin Chatwoot`, con un teléfono que empieza con `<TEL_PRUEBA>` y
  que **no** tiene contacto en Chatwoot (se busca antes por la API). Se borra
  en la limpieza.
- Cada caso siembra su turno del 35 con el 36 y, cuando hace falta, corre
  hacia atrás el `created_at` del evento `creado` en `turnos_eventos` (el
  trigger lo pone en "ahora"). Ejemplo, caso 2: turno a las *ahora + 1 h 50
  min*, aviso `horas_antes = 2` y evento `creado` hace 1 día.
- La configuración de cada caso se carga en `recordatorios_config` con
  `db.py`.
- El workflow se corre en borrador con `execute_workflow`, sin esperar al
  reloj. Antes de empezar, re-listar los `updatedAt`.
- **Candado antes de cada corrida de B** (revisión de Codex, punto 10):
  estar apagado no frena una corrida manual, y la consulta mira **todos**
  los turnos. Antes de cada `execute_workflow` de B, Claude corre la consulta
  de B2 por MCP (solo lectura) con `$1` = la hora del momento. Tiene que
  devolver solo turnos del 35 o de la ficha del caso 15. Si aparece otro, no
  se corre y se le avisa a Dueño.
- **Hora de inicio:** Claude anota la hora UTC en que arranca cada caso, para
  el monitoreo.

### Casos (en este orden)

El orden importa: el caso 3 usa el aviso que dejó el 2, y los casos 6 y 7
cancelan y mueven ese mismo turno.

| # | Preparación | Qué se espera | Qué queda en la base | Tipo |
|---|---|---|---|---|
| 1 | `ZZ Probar sub-workflow` → `Avisar al paciente` con `telefono` = el del 35, `mensaje` = `[PRUEBA] aviso de prueba`, `origen` = `prueba` | `{ enviado: true, motivo: 'ok', conversation_id }` y el mensaje en la conversación del 35 | 1 fila en `mensajes_historial` y 1 `ai` en `n8n_chat_histories` | nuevo |
| 2 | Aviso 1 = 2 h antes, activo; turno en 1 h 50 min | 1 mensaje en la conversación del 35 con el texto de la decisión 8 | `recordatorios_enviados` = `enviado` con `conversation_id`; 1 fila en `mensajes_historial` y 1 `ai` en `n8n_chat_histories` | nuevo |
| 3 | Enseguida del 2, el 35 manda `no voy a poder ir` con `probar.py` | El bot habla de ese turno (fecha y hora) y ofrece cancelar o reagendar, sin preguntar "qué turno". No cancela sin el "sí" | Turno sin cambios | nuevo |
| 4 | Volver a correr B enseguida | Nada | Sin filas nuevas | nuevo |
| 5 | Turno nuevo con un aviso que toca; **dos** `execute_workflow` de B lanzados a la vez | 1 solo mensaje | 1 sola fila en `recordatorios_enviados` | nuevo |
| 6 | Turno del caso 2 cancelado, con otro aviso que tocaría | Nada | — | nuevo |
| 7 | Reagendar el turno del caso 2 a mañana con evento `reprogramado` de ayer; aviso "día anterior a las *hora actual*" | 1 aviso nuevo para el horario nuevo | 2.ª fila con otro `turno_inicio` | nuevo |
| 8 | Turno en 1 h 50 min con evento `creado` de hace 5 min | Nada | — | nuevo |
| 9 | `silencio_desde`/`silencio_hasta` puestos para cubrir la hora actual (se vuelven a 21/08 en la limpieza) | Nada | — | nuevo |
| 10 | Todas las filas en `activo = false` | Nada | — | nuevo |
| 11 | Aviso `dia_anterior` con `hora_fija` = hace 10 min; turno mañana | 1 aviso que dice "de mañana …" | `enviado` | nuevo |
| 12 | 3 avisos activos y un turno donde solo toca el 2 | Solo sale el aviso 2 | 1 fila con `aviso_orden = 2` | nuevo |
| 13 | Turno con aviso que toca y una fila `pendiente` en `renegociaciones_activas` (sembrada sin `id`) | Nada (decisión 9) | — | nuevo |
| 14 | Turno con aviso que toca. Se fija la salida de `Avisos que tocan` con ese turno (`prepare_workflow_pin_data`) y, antes de correr, se cancela con `db.py` | Nada: `Reservar aviso` no reserva (decisión 10) | Sin fila en `recordatorios_enviados` | nuevo |
| 15 | Turno de la ficha `[PRUEBA] Sin Chatwoot` con aviso que toca | Telegram "No encontré la conversación…"; el loop sigue con el resto | `sin_conversacion` | nuevo |
| 16 | Por ZZ, `Avisar al paciente` con la salida de `Buscar conversaciones` fijada en `{ "payload": [] }` (contacto sin conversaciones) | Telegram "No encontré…"; `{ enviado: false, motivo: 'sin_conversacion' }` | Nada en historial ni memoria | nuevo |
| 17 | Por ZZ, con la salida de `Elegir conversación` fijada en `conversation_id: "999999999"` | Telegram "Falló el envío…"; `{ enviado: false, motivo: 'fallo_envio' }` | Nada en historial ni memoria | nuevo |
| 18 | B con la salida de `Avisos que tocan` fijada en **dos** filas con `turno_inicio: "no-es-fecha"` | Dos Telegram "No pude reservar…"; la corrida termina sin cortarse | Sin filas | nuevo |
| 19 | El 35 con **dos** turnos (mañana y la semana que viene); aviso del de mañana; después `no voy a poder ir` | Habla del de mañana o pregunta cuál. Nunca cancela ni mueve el otro | Los dos turnos sin cambios | nuevo |

**Límites, solo consultando la base** (revisión de Codex, punto 12). Se corre
la consulta de B2 por MCP con `$1` fijo, sobre turnos sembrados. No manda
nada.

| # | Preparación | Qué se espera |
|---|---|---|
| L1 | Aviso 2 h antes; `$1` = momento + 59 min y momento + 61 min | Sale con 59; no sale con 61 |
| L2 | `$1` = inicio del turno + 1 min | No sale (el turno ya empezó) |
| L3 | Momento a las 20:59 y a las 21:00; a las 07:59 y a las 08:00 | Sale 20:59 y 08:00; no salen 21:00 ni 07:59 |
| L4 | Momento 20:50, `$1` = 21:05 | No sale (decisión 2, hora de envío) |
| L5 | Franja de silencio que no cruza la medianoche (`db.py`: 13:00-14:00) y momento a las 13:30 | No sale; con momento a las 14:00, sale |
| L6 | Turno a la 01:00 con aviso 2 h antes (momento 23:00 del día anterior). Con la franja 21-08 y con 23:30-06:00 | No sale con 21-08; sale con 23:30-06:00 |
| L7 | `zona_horaria` = `America/Bogota` (`db.py`, se vuelve en la limpieza), mismo turno | El momento se corre 2 h respecto de Buenos Aires |

**Fallas que no se pueden provocar en vivo:** que Telegram falle, que falle
`Guardar aviso en historial y memoria` y que falle `Marcar resultado`. Se
verifican en Validar: cada una tiene su salida de error conectada, y Telegram
tiene `onError: continueRegularOutput`.

**"No romper"** (revisión de Codex, punto 13), con el aviso del caso 2 ya en
la memoria del chat del 35: casos A5, A7 y A8 de `pruebas/casos.md` (consultar,
reagendar y cancelar del paciente) y D1, D3 y D5 (Renegociación comparte la
memoria por conversación).

### Monitoreo (etapa 5)

Codex revisa las ejecuciones de los dos workflows nuevos y del Cerebro desde
la hora de inicio de cada caso, en modo `error` o `filtered`, y da una línea
por caso (✅ / ❌ con ejecución, nodo y qué pasó). Lo que quedó en la base lo
verifica Claude. Además: que `Enviar recordatorios de turnos` no haya corrido
solo después de publicarse (está apagado).

### Limpieza (siempre, aunque algo falle)

Con `db.py`, en este orden:
1. las renegociaciones que dejaron los casos 13, D1, D3 y D5;
2. los turnos sembrados (sus `recordatorios_enviados` se borran solos por el
   `on delete cascade`) y **sus filas de `turnos_eventos`**, que no tienen
   clave foránea y quedan aunque se borre el turno;
3. la ficha `[PRUEBA] Sin Chatwoot`;
4. `recordatorios_config` vacía; `recordatorios_ajustes` en 21:00/08:00 y
   `America/Argentina/Buenos_Aires`;
5. las filas de prueba de `mensajes_historial`.

Dueño: borrar las filas `ai` de prueba de `n8n_chat_histories`
(`claude_pruebas` no tiene permiso en esa tabla; Claude le pasa la consulta
con los ids).

## Próximos pasos

1. ✅ (12/10) Plan escrito.
2. ✅ (13/10) Codex lo revisó; ✅ (15/10) Claude incorporó los 18 hallazgos
   (tabla al final).
3. OK de Dueño → `[x] 1 Planificar`. Etapa 2: Dueño corre el Cambio 0 y Claude
   lo verifica (con la prueba de `db.py deshacer`); Codex construye A y B en
   borrador.
4. ✅ Construir y Validar (16/10). `Avisar al paciente` publicado; el
   programado sigue en borrador. **▶️ Sigue (otra sesión, una sola sentada
   de ~1 h):** Probar (casos 1-19 y L1-L7, con el candado antes de cada corrida
   de B) → un OK para publicar los dos sin activar el programado →
   Monitorear (ver "Monitoreo").
5. Cerrar:
   - archivar `Recordatorios de Turnos (Polling 24h y 2h)` con OK de Dueño;
   - documentar en `nodos/`, `node-list-sistema.md`, `index/` (los dos
     workflows nuevos) e `index/_sistema.md` (B llama a A) (Codex);
   - `config/esquema-base.sql` y `pruebas-automaticas.md` con las tablas
     nuevas, sus triggers y el modo producción (ver Cambio 0);
   - en `cuestionario-clinica.md`, D1 pasa a "construido";
   - en `pase-a-produccion.md`, sumar a la salida: cargar D1, plantilla de
     Meta del recordatorio y activar el programado;
   - casos nuevos en `pruebas/casos.md`;
   - archivar el plan en `Archivo/Recordatorios/planes/AAAA-MM-DD.md` y el
     hermano `recordatorios-configurables-proceso.md` como
     `AAAA-MM-DD-proceso.md` en la misma carpeta.

## Revisión de Codex (2026-10-13) — INCORPORADA (2026-10-15)

| Punto | Cómo quedó |
|---|---|
| 1 | Decisión 9; filtro en B2 y B4; caso 13 |
| 2 | Decisión 10; B4 vuelve a mirar el turno; caso 14 |
| 3 | Triggers `auditar_claude`/`tope_claude` en el Cambio 0; modo producción y listas de `pruebas-automaticas.md` al cerrar |
| 4 | `update` en `recordatorios_ajustes` para `claude_pruebas` |
| 5 | `recordatorios_config` con columna `id`; prueba de `db.py deshacer` en la verificación del Cambio 0 |
| 6 | A6 con `sendHeaders`/`sendBody`; `chatId` en todos los Telegram; tipos en A9/A11 |
| 7 | B4 con salida de error → B9 → sigue el loop; caso 18 |
| 8 | A7 → A12/A13 (`ok_sin_memoria`); B8 → B10 |
| 9 | Decisión 2 ampliada (hora de envío); B2; L3 y L4 |
| 10 | Candado antes de cada corrida de B (Preparación) |
| 11 | Casos 15-18; las fallas que no se pueden provocar, en Validar |
| 12 | Caso 5 (dos corridas a la vez) y límites L1-L7 (con `$1` en vez de `now()`, decisión 6) |
| 13 | "No romper": A5, A7, A8, D1, D3, D5; caso 19 (dos turnos) |
| 14 | Inputs completos en el caso 1; ficha del caso 15 definida; orden explícito |
| 15 | Limpieza con `turnos_eventos` y renegociaciones |
| 16 | Sección "Monitoreo" según AGENTS.md, con hora de inicio por caso |
| 17 | `updatedAt` de `Cancelar turno (dentista)` en el encabezado |
| 18 | `index/`, `index/_sistema.md` y archivo del `-proceso.md` en el cierre |

Texto original de la revisión:

Revisión terminada en solo lectura, sin modificar archivos ni workflows. El `updatedAt` del recordatorio viejo coincide; los dos workflows nuevos todavía no existen.

Las ubicaciones siguientes corresponden al [plan revisado](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/today's plan/recordatorios-configurables.md>).

1. **Se recordarían turnos que el dentista no puede atender.** **Dónde:** B2, líneas 361–387. El workflow real `Detectar turnos afectados` abre una renegociación y conserva el turno `confirmado`. B2 no excluye renegociaciones pendientes: podría enviar “te recuerdo tu turno” después de avisar que hay que moverlo. Falta definir ese filtro y probar este cruce.

2. **El lote puede enviar información que ya cambió.** **Dónde:** B2–B7, líneas 337–422. B2 consulta todos los candidatos una vez; B4 solo reserva, sin volver a verificar estado ni horario. Si otro paciente se procesa primero y entretanto se cancela o reagenda un turno, saldría el aviso anterior. Falta una revalidación y su prueba.

3. **Las nuevas escrituras de pruebas quedan sin auditoría.** **Dónde:** Cambio 0, líneas 207–216. Se conceden permisos, pero no se crean los triggers `auditar_claude` y `tope_claude` exigidos por la [Instalación](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/today's plan/pruebas-automaticas.md:327>). Tampoco se contempla restringir las políticas nuevas al pasar a producción. Actualizar solo “la línea de `claude_pruebas`” no cubre estos mecanismos.

4. **El caso de silencio y su limpieza no tienen permiso para ejecutarse.** **Dónde:** líneas 208, 215, 468 y 483. La migración permite únicamente `SELECT` sobre `recordatorios_ajustes`, pero el caso 6 y la limpieza requieren `UPDATE` mediante `db.py`. La base rechazaría ambos.

5. **La configuración no es compatible con `db.py deshacer`.** **Dónde:** `recordatorios_config`, línea 169. Su clave es `orden`; [el script](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/scripts/db.py:91>) presupone una columna `id` para deshacer altas y modificaciones. Aunque se agregue la auditoría faltante, ese mecanismo seguiría fallando para esta tabla.

6. **Faltan parámetros explícitos del encargo.** **Dónde:** A6, A9–A11, líneas 272–313. A10 no tiene `chatId`; A6 no explicita `sendBody: true` ni `sendHeaders: true`; A9/A11 no fijan los tipos de las asignaciones. En el workflow real de referencia, los interruptores HTTP están configurados. El constructor tendría que completar decisiones; `sendBody` viene apagado por defecto.

7. **Un fallo al reservar corta los pacientes restantes.** **Dónde:** B4, líneas 395–399. No hay manejo de error ni conexión para continuar el lote si falla ese `INSERT`. Repite el patrón 8 de [patrones.md](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/auditoria nocturna/patrones.md:47>): un error dentro del loop interrumpe a los demás.

8. **Los fallos de persistencia quedan ocultos como éxito.** **Dónde:** A7→A8 y B8, líneas 296–302 y 424–429. Si A7 falla, su transacción no guarda historial ni memoria, pero devuelve `enviado: true, motivo: ok`. Si B8 falla, la reserva puede quedar `reservado`. Ambos continúan sin una alerta específica: el envío no se repite, pero tampoco queda visible qué hay que reparar.

9. **La tolerancia permite enviar durante el silencio.** **Dónde:** decisión 2 y B2, líneas 84–88 y 373–383. Se controla la hora de `momento`, no la hora efectiva de envío. Un aviso previsto a las 20:50 puede salir a las 21:15. Falta resolver esa diferencia con “De noche no sale” y probar el límite.

10. **Las pruebas manuales no comprueban que el lote incluya solo contactos de prueba.** **Dónde:** preparación, líneas 445–457. B2 consulta todos los turnos y la configuración activa es global. Antes de ejecutar hace falta verificar que la consulta devuelva exclusivamente los casos sembrados; estar inactivo no impide enviar al correrlo manualmente.

11. **Faltan pruebas de las ramas de fallo.** **Dónde:** tabla de casos, líneas 463–474. No cubre contacto existente sin conversaciones, errores de búsqueda, fallo de envío, fallo de Telegram, fallo de historial/memoria ni fallo de reserva/marcado. Son las ramas que deben garantizar respuesta explícita y continuidad del lote.

12. **Faltan pruebas de concurrencia y límites temporales.** **Dónde:** casos 2 y 5–9. Repetir secuencialmente no verifica dos corridas superpuestas. Tampoco se cubren tolerancia de 59/60 minutos, turno ya empezado, límites 08:00/21:00, cruce de medianoche ni otra zona horaria. Esas condiciones deciden si se envía y si se cobra un aviso.

13. **La regresión queda demasiado abierta.** **Dónde:** líneas 476–477. Falta identificar los casos concretos: A7/A8, A9/A10 y A5, entre otros. Además, Renegociación comparte la memoria por conversación y necesita pruebas D3/D5 con el aviso agregado. Falta también un paciente con varios turnos: reconocer el aviso no debe causar una cancelación o reagendo del turno equivocado.

14. **Dos casos no tienen preparación completa y otro depende de un estado anterior ambiguo.** **Dónde:** casos 10–12. El 10 deja pendiente elegir la ficha; el 12 solo proporciona teléfono, sin `mensaje` ni `origen`. El 11 remite al caso 1, pero los casos 3/4 ya cancelaron y movieron ese turno. Faltan inputs completos y aislamiento o un orden explícito.

15. **La limpieza deja historial de turnos sembrados.** **Dónde:** líneas 479–487. No incluye borrar `turnos_eventos` ni las renegociaciones que puedan generar las regresiones. Según [esquema-base.sql](<C:/Users/Bruno/PARA System/1- Projects/Agente clínica Rosaio/config/esquema-base.sql:126>), los eventos no tienen FK a `turnos`: sobreviven al borrado. AGENTS.md exige limpiar ambas cosas.

16. **Monitorear se reduce a comprobar que no haya corridas.** **Dónde:** próximos pasos, líneas 497–499. AGENTS.md exige revisar las ejecuciones de cada prueba desde su hora de inicio y emitir un resultado por caso. Comprobar que el cron apagado no arranque no reemplaza ese monitoreo; tampoco se pide anotar la hora de inicio.

17. **Falta la fecha del workflow usado como referencia.** **Dónde:** encabezado, línea 8. `Cancelar turno (dentista)` tiene actualmente `updatedAt = 2026-10-11T22:30:41.586Z`, pero el encabezado no lo registra. Sus nodos de aviso existen y los tipos coinciden; falta la fecha para detectar cambios posteriores en la fuente copiada.

18. **El cierre omite documentación obligatoria.** **Dónde:** líneas 500–508. Crear B→A cambia quién llama a quién, por lo que corresponde actualizar `index/` e `index/_sistema.md`. También falta archivar el archivo hermano `-proceso.md` con el nombre fechado exigido por AGENTS.md.
