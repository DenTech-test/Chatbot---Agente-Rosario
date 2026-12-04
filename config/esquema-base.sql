-- =============================================================================
-- Esquema base de la base de cada clínica (pieza 0.1 de manual-instalacion.md)
-- =============================================================================
-- Sacado de la base actual el 2026-10-12 (catálogo de Postgres por el MCP de
-- Supabase, solo lectura). Sin datos: solo estructura.
--
-- Cómo se usa (paso 2.2 del manual):
--   1. Proyecto nuevo de Supabase → SQL Editor (entra como `postgres`).
--   2. Cambiar CAMBIAR-ESTA-CLAVE (parte 4) por una contraseña larga y
--      guardarla en el gestor. Nunca se commitea con la clave puesta.
--   3. Si la clínica no está en Argentina, cambiar la zona horaria de la vista
--      `ritmo_tratamientos_esperado` (marcada con ⚠ ZONA).
--   4. Correr el archivo entero de una vez.
--   5. Después, el usuario de pruebas de Claude
--      (`today's plan/pruebas-automaticas.md`, "Instalación"): crea
--      `claude_pruebas`, `auditoria_claude`, `auditar_claude`, `tope_claude`,
--      sus triggers y políticas. No está acá para no tener dos copias.
--
-- 12/11: puesto al día contra el catálogo de la base actual. Faltaban las
-- migraciones 0002 (obra social y asignación) y 0003 (recuperar pacientes e
-- idioma; el archivo de la 0003 se armó ese día desde la base).
--
-- Diferencias a propósito con la base actual:
--   - Los 17 índices de claves foráneas del tema 32 (parte 3).
--   - obras_sociales_sin_mezcla y turnos_copiar_obra_social sin EXECUTE para
--     anon/authenticated/PUBLIC (requisito del 03/10; en la actual lo tienen).
--   - RLS prendido también en `n8n_chat_histories` (en la actual está apagado,
--     pendiente de Dueño). No cambia nada para n8n: `n8n_app` tiene BYPASSRLS.
--   - `n8n_chat_histories` la crea este archivo (en la actual la creó el nodo
--     de memoria de n8n, que ahora la encuentra hecha y no hace nada).
--
-- Si cambia la estructura de la base (tabla, columna, función, permiso), se
-- actualiza este archivo en el mismo trabajo (manual, "Mantenimiento").
-- =============================================================================

begin;

-- -----------------------------------------------------------------------------
-- 1. Extensiones (las demás vienen con Supabase)
-- -----------------------------------------------------------------------------
create extension if not exists unaccent with schema public;

-- -----------------------------------------------------------------------------
-- 2. Tablas (en orden de dependencia)
-- -----------------------------------------------------------------------------

create table public.consultorios (
    id serial primary key,
    nombre text not null,
    frecuencia_recuento text not null default 'mensual',
    created_at timestamptz not null default now(),
    hora_cierre_dia time,
    dias_colchon_compra smallint not null default 7,
    fecha_inicio_stock date,
    proxima_compra date,
    dias_entre_compras smallint,
    -- Interruptor de avisos de Stock (lista de compra y críticos); arranca apagado.
    avisos_stock_activos boolean not null default false,
    -- Fecha de compra para la que ya salió la lista: evita mandarla dos veces.
    lista_enviada_para date,
    constraint consultorios_frecuencia_chk check (frecuencia_recuento = any (array['mensual', 'semanal'])),
    constraint consultorios_dias_entre_compras_chk check (dias_entre_compras > 0)
);

-- Pacientes y dentistas (rol). `numero` = teléfono de WhatsApp.
create table public.clientes (
    id bigserial primary key,
    numero text not null,
    nombre text,
    rol text not null,
    documento text,
    google_calendar_id text,
    nombre_completo text,
    consultorio_id integer,
    -- El horario de cada dentista está en horarios_atencion (una fila por franja).
    -- false = no aparece en los horarios que ven los pacientes (dentista de
    -- prueba, de licencia o que solo atiende derivados)
    mostrar_a_pacientes boolean not null default true,
    -- Id del usuario de Chatwoot del dentista: se le asignan las charlas
    -- derivadas (plan aviso-derivacion-chatwoot, 19/10). NULL en pacientes.
    chatwoot_agent_id integer,
    -- Solo dentistas: avisar cambios hechos por pacientes si el turno empieza
    -- dentro de estas horas. 0 = nunca (ni renegociación), 9999 = siempre
    -- (plan avisos-cambios-de-turno, 21/10).
    aviso_cambios_horas smallint not null default 24,
    -- Recuperar pacientes (migración 0003): permiso para mensajes de
    -- seguimiento ('si'/'no', NULL = no se preguntó) y "no me escriba el dentista".
    seguimiento_permiso text,
    seguimiento_permiso_at timestamptz,
    no_escribir_dentista boolean not null default false,
    -- Obra social (migración 0002). NULL = no la sabemos; 'particular' = no tiene.
    obra_social text,
    obra_social_numero text,
    obra_social_confirmada_at timestamptz,
    -- Idioma de las respuestas (migración 0003). En Brasil, default 'pt-BR'.
    idioma text not null default 'es-AR',
    -- Especialidad del dentista, texto libre (migración 0004). NULL = sin cargar.
    especialidad text,
    constraint clientes_numero_key unique (numero),
    constraint clientes_aviso_cambios_horas_check check (aviso_cambios_horas >= 0),
    constraint clientes_seguimiento_permiso_check check (seguimiento_permiso = any (array['si', 'no'])),
    constraint clientes_idioma_check check (idioma = any (array['es-AR', 'pt-BR'])),
    constraint clientes_rol_check check (rol = any (array['cliente', 'dentista', 'ex_dentista'])),  -- ex_dentista: migración 0006
    constraint clientes_consultorio_fk foreign key (consultorio_id) references public.consultorios(id)
);

create table public.tratamientos (
    id bigserial primary key,
    nombre text not null,
    duracion_minutos integer not null,
    -- Recuperar pacientes (migración 0003): cada cuántos meses vuelve
    -- (cuestionario, D10; sin dato, recuperacion_ajustes.meses_control_defecto)
    -- y la oferta para los mensajes de recuperación.
    meses_control smallint,
    oferta_recuperacion text,
    oferta_vence date,
    -- Obra social (migración 0002): false = el bot no la pide para este tratamiento.
    pide_obra_social boolean not null default true,
    constraint tratamientos_meses_control_check check (meses_control between 1 and 36)
);

-- Precios (plan Archivo/cerebro del agente/planes/2026-10-18-precios.md, 18/10). Una fila con
-- dentista_id vacío = precio para todos; una por dentista solo donde cobra
-- distinto. En pesos, sin centavos. La carga la clínica (cuestionario, C2).
-- Desde el 12/11 (today's plan/precios-rango-y-sin-precios.md): tipo `rango`
-- (con precio_hasta) y `a_evaluar` (sin precio, solo en el general).
create table public.precios_tratamientos (
    id bigserial primary key,
    tratamiento_id bigint not null references public.tratamientos(id),
    dentista_id bigint references public.clientes(id),
    precio integer,
    tipo text not null default 'fijo',
    updated_at timestamptz not null default now(),
    precio_hasta integer,
    -- los "is not null" van explícitos: un CHECK que da NULL pasa
    constraint precios_tratamientos_precio_chk check (
        (tipo in ('fijo', 'desde') and precio is not null and precio > 0
           and precio_hasta is null)
     or (tipo = 'rango' and precio is not null and precio > 0
           and precio_hasta is not null and precio_hasta > precio)
     or (tipo = 'a_evaluar' and precio is null and precio_hasta is null
           and dentista_id is null)),
    constraint precios_tratamientos_tipo_chk check (tipo in ('fijo', 'desde', 'rango', 'a_evaluar')),
    constraint precios_tratamientos_unico unique nulls not distinct (tratamiento_id, dentista_id)
);

-- Una sola fila: si el bot da precios por chat (cuestionario, C2b; 12/11).
-- Tiene que coincidir con MODO_PRECIOS de la ficha (armado del prompt).
create table public.precios_ajustes (
    id smallint primary key default 1 check (id = 1),
    modo text not null default 'mostrar' check (modo in ('mostrar', 'no_mostrar'))
);
insert into public.precios_ajustes default values;

-- Horario de atención (plan today's plan/horario-por-dentista.md, 18/10). Una fila
-- por franja: si el dentista corta al mediodía, dos filas ese día. Lo carga
-- la clínica (cuestionario, B4). Lo leen `Consultar disponibilidad` y los
-- agentes (vista `horarios_atencion_texto`, parte 6). El índice de
-- dentista_id lo da el unique.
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

-- Qué tratamiento hace cada dentista (migración 0004, plan
-- today's plan/dentistas-desde-la-base.md). Lista de lo que SÍ hace: un
-- tratamiento sin filas no lo ofrece nadie. La carga la clínica en el alta
-- (manual-instalacion.md 2.11) y al entrar un dentista (3.1).
create table public.dentistas_tratamientos (
    id bigint generated by default as identity primary key,
    dentista_id bigint not null references public.clientes(id) on delete cascade,
    tratamiento_id bigint not null references public.tratamientos(id) on delete cascade,
    unique (dentista_id, tratamiento_id)
);
create index dentistas_tratamientos_por_tratamiento
    on public.dentistas_tratamientos (tratamiento_id);

-- Baja de un dentista (migración 0006, today's plan/baja-de-dentista.md): quién
-- se va y su último día. La carga el técnico; la procesa `Procesar bajas de dentistas`.
create table public.bajas_dentistas (
    id bigint generated by default as identity primary key,
    dentista_id bigint not null references public.clientes(id),
    ultimo_dia date not null,
    estado text not null default 'programada',
    texto_aviso text,
    resumen jsonb not null default '[]'::jsonb,
    created_at timestamptz not null default now(),
    corte_at timestamptz,
    turnos_resueltos_at timestamptz,
    cerrada_at timestamptz,
    constraint bajas_dentistas_estado_check
        check (estado in ('programada', 'turnos_resueltos', 'cerrada', 'anulada'))
);
-- Una sola baja vigente por dentista.
create unique index bajas_dentistas_una_vigente
    on public.bajas_dentistas (dentista_id) where estado <> 'anulada';

create table public.proveedores (
    id bigserial primary key,
    consultorio_id integer not null references public.consultorios(id),
    nombre text not null
);

create table public.insumos (
    id bigserial primary key,
    consultorio_id integer not null references public.consultorios(id),
    nombre text not null,
    unidad_consumo text not null,
    unidad_compra text not null,
    consumo_por_compra numeric not null,
    proveedor_id bigint references public.proveedores(id),
    es_critico boolean not null default false,
    stock_actual numeric not null default 0,
    consumo_diario_estimado numeric,
    dias_alerta integer not null default 14,
    activo boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    stock_minimo numeric,
    -- Último aviso de crítico mandado; vuelve a NULL cuando sale de "Comprar ya".
    alerta_critico_at timestamptz,
    constraint insumos_consumo_por_compra_check check (consumo_por_compra > 0),
    constraint insumos_stock_minimo_check check (stock_minimo >= 0)
);

-- `modificado_por` lo completa todo escritor de turnos; el trigger de la parte
-- 5 lo pasa a turnos_eventos.origen y lo vuelve a NULL.
create table public.turnos (
    id bigserial primary key,
    cliente_id bigint not null references public.clientes(id),
    dentista_id bigint not null references public.clientes(id),
    tratamiento_id bigint not null references public.tratamientos(id),
    fecha date not null,
    hora_inicio time not null,
    hora_fin time not null,
    estado text not null default 'confirmado',
    google_event_id text,
    recordatorio_24h_enviado boolean not null default false,
    recordatorio_2h_enviado boolean not null default false,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    modificado_por text,
    -- Foto de la obra social al agendar (migración 0002; la copia el trigger
    -- turnos_copiar_obra_social de la parte 5). No cambia después.
    obra_social text,
    obra_social_numero text,
    constraint turnos_estado_check check (estado = any (array['confirmado', 'cancelado', 'reagendado', 'error', 'atendido', 'ausente'])),
    constraint turnos_modificado_por_chk check (modificado_por = any (array['paciente', 'dentista', 'sistema', 'panel']))
);

-- Historial de turnos. Sin clave foránea a turnos (igual que la base actual):
-- el historial no se borra con el turno.
create table public.turnos_eventos (
    id bigserial primary key,
    turno_id bigint not null,
    tipo text not null,
    estado_anterior text,
    estado_nuevo text not null,
    fecha_anterior date,
    hora_inicio_anterior time,
    fecha_nueva date not null,
    hora_inicio_nueva time not null,
    dentista_id bigint not null,
    origen text,
    created_at timestamptz not null default now(),
    constraint turnos_eventos_tipo_chk check (tipo = any (array['creado', 'cambio_estado', 'reprogramado']))
);

create table public.bloqueos_agenda (
    id bigint generated by default as identity primary key,
    dentista_id bigint not null references public.clientes(id),
    fecha date not null,
    hora_inicio time not null,
    hora_fin time not null,
    motivo text,
    created_at timestamptz not null default now(),
    google_event_id text
);

create table public.listas_compra (
    id bigserial primary key,
    consultorio_id integer not null references public.consultorios(id),
    proveedor_id bigint references public.proveedores(id),
    estado text not null default 'pendiente',
    motivo text not null,
    confirmada_por bigint references public.clientes(id),
    created_at timestamptz not null default now(),
    confirmada_at timestamptz,
    recordada_at timestamptz,
    constraint listas_estado_chk check (estado = any (array['pendiente', 'comprada', 'vencida'])),
    constraint listas_motivo_chk check (motivo = any (array['programada', 'critico']))
);

create table public.listas_compra_items (
    id bigserial primary key,
    lista_id bigint not null references public.listas_compra(id) on delete cascade,
    insumo_id bigint not null references public.insumos(id),
    cantidad_sugerida numeric not null,
    cantidad_recibida numeric
);

create table public.movimientos_stock (
    id bigserial primary key,
    insumo_id bigint not null references public.insumos(id),
    tipo text not null,
    cantidad numeric not null,
    turno_id bigint references public.turnos(id),
    dentista_id bigint references public.clientes(id),
    confirmado boolean not null default true,
    nota text,
    created_at timestamptz not null default now(),
    constraint movimientos_tipo_chk check (tipo = any (array['consumo', 'compra', 'ajuste', 'recuento']))
);

-- Kit base (tratamiento_id NULL) y extras por tratamiento.
create table public.recetas_consumo (
    id bigserial primary key,
    consultorio_id integer not null references public.consultorios(id),
    tratamiento_id bigint references public.tratamientos(id),
    insumo_id bigint not null references public.insumos(id),
    cantidad numeric not null,
    constraint recetas_consumo_cantidad_check check (cantidad > 0)
);

create table public.ritmo_tratamientos (
    consultorio_id integer not null references public.consultorios(id),
    tratamiento_id bigint not null references public.tratamientos(id),
    por_semana numeric not null,
    primary key (consultorio_id, tratamiento_id),
    constraint ritmo_tratamientos_por_semana_check check (por_semana >= 0)
);

create table public.renegociaciones_activas (
    id bigint generated by default as identity primary key,
    turno_id bigint not null references public.turnos(id),
    cliente_id bigint not null references public.clientes(id),
    dentista_id bigint not null references public.clientes(id),
    motivo text,
    estado text not null default 'pendiente',
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    conversation_id bigint,
    en_espera_primera_respuesta boolean not null default true,
    constraint renegociaciones_activas_estado_check check (estado = any (array['pendiente', 'resuelta', 'vencida', 'cancelada']))
);

create table public.mensajes_historial (
    id bigserial primary key,
    conversation_id text not null,
    telefono text not null,
    odontologo text,
    rol text not null,
    contenido text not null,
    created_at timestamptz not null default now(),
    constraint mensajes_historial_rol_check check (rol = any (array['user', 'assistant', 'system']))
);

create table public.resumenes_conversaciones (
    id bigserial primary key,
    conversation_id text not null,
    telefono text,
    resumen text not null,
    cantidad_mensajes_originales integer,
    fecha_generado timestamptz not null default now()
);

-- Memoria de los agentes (nodo "Postgres Chat Memory" de n8n).
create table public.n8n_chat_histories (
    id serial primary key,
    session_id varchar(255) not null,
    message jsonb not null
);

-- Recordatorios al paciente (plan archivado en Archivo/Recordatorios/planes/2026-10-16.md).
-- De 0 a 3 avisos; la clínica los elige en el cuestionario (D1). Quedan
-- apagados (activo = false) hasta la salida.
create table public.recordatorios_config (
    id bigint generated by default as identity primary key,
    orden smallint not null unique check (orden between 1 and 3),
    modo text not null check (modo in ('horas_antes', 'dia_anterior')),
    horas_antes smallint check (horas_antes between 1 and 72),
    hora_fija time,
    activo boolean not null default false,
    constraint recordatorios_config_dato_del_modo check (
      (modo = 'horas_antes'  and horas_antes is not null and hora_fija is null) or
      (modo = 'dia_anterior' and hora_fija is not null and horas_antes is null))
);

-- Una sola fila: franja en la que no sale ningún aviso y zona de la clínica.
create table public.recordatorios_ajustes (
    id smallint primary key default 1 check (id = 1),
    silencio_desde time not null default '21:00',
    silencio_hasta time not null default '08:00',
    zona_horaria text not null default 'America/Argentina/Buenos_Aires'
);
insert into public.recordatorios_ajustes default values;

-- Un aviso por turno, número de aviso y horario: la reserva se hace antes de
-- mandar, así una corrida repetida no lo manda dos veces.
create table public.recordatorios_enviados (
    id bigint generated always as identity primary key,
    turno_id bigint not null references public.turnos(id) on delete cascade,
    aviso_orden smallint not null,
    turno_inicio timestamptz not null,
    estado text not null default 'reservado'
        check (estado in ('reservado', 'enviado', 'fallido', 'sin_conversacion')),
    conversation_id text,
    created_at timestamptz not null default now(),
    unique (turno_id, aviso_orden, turno_inicio)
);

-- Obra social (migración 0002, planes obra-social.md y asignar-dentista.md).
-- Arranca apagada: modo 'sin_configurar' deja el bot como estaba. Las carga
-- la clínica (cuestionario). Una obra social va en UNA fila para todos
-- (dentista_id NULL) o en filas por dentista, nunca mezcladas (trigger de la
-- parte 5).
create table public.obras_sociales (
    id bigint generated by default as identity primary key,
    nombre text not null,
    alias text[] not null default '{}',
    dentista_id bigint references public.clientes(id),
    activa boolean not null default true,
    constraint obras_sociales_unica unique nulls not distinct (nombre, dentista_id)
);

create table public.obra_social_ajustes (
    id smallint primary key default 1 check (id = 1),
    modo text not null default 'sin_configurar'
        check (modo in ('sin_configurar', 'no_trabaja', 'informa', 'pide')),
    obligatoria boolean not null default false,
    pide_numero boolean not null default false,
    reconfirmar_dias smallint not null default 0 check (reconfirmar_dias >= 0)
);
insert into public.obra_social_ajustes default values;

create table public.obra_social_cambios (
    id bigint generated always as identity primary key,
    cliente_id bigint not null references public.clientes(id),
    anterior text,
    nueva text not null,
    origen text not null check (origen in ('paciente', 'panel')),
    created_at timestamptz not null default now()
);

-- Cómo se asigna el dentista (migración 0002). 'preguntar' = como antes.
create table public.asignacion_ajustes (
    id smallint primary key default 1 check (id = 1),
    modo text not null default 'preguntar'
        check (modo in ('preguntar', 'mismo_dentista', 'primero_libre')),
    modo_sin_historial text not null default 'preguntar'
        check (modo_sin_historial in ('preguntar', 'primero_libre')),
    ofrecer_otros boolean not null default true,
    habitual_meses smallint not null default 24 check (habitual_meses between 1 and 120)
);
insert into public.asignacion_ajustes default values;

-- Recuperar pacientes (migración 0003, plan recuperar-pacientes.md). Una sola
-- fila de ajustes, apagada (activo = false) hasta la salida.
create table public.recuperacion_ajustes (
    id smallint primary key default 1 check (id = 1),
    activo boolean not null default false,
    solo_cliente_id bigint references public.clientes(id),
    desde timestamptz not null default now(),
    zona_horaria text not null default 'America/Argentina/Buenos_Aires',
    silencio_desde time not null default '22:00',
    silencio_hasta time not null default '08:00',
    hora_envio time not null default '10:00',
    consulta_horas smallint not null default 8 check (consulta_horas between 6 and 10),
    cancelo_dias smallint[] not null default '{2,5}',
    falto_dias smallint[] not null default '{1,3}',
    inactivo_dias smallint[] not null default '{0,14,30}',
    meses_control_defecto smallint not null default 3 check (meses_control_defecto between 1 and 36),
    dias_retomar smallint not null default 30,
    dias_sin_respuesta smallint not null default 14,
    tope_diario smallint not null default 20,
    tope_mensual_usd numeric(8,2),
    costo_plantilla_usd numeric(6,4) not null default 0.07,
    costo_ventana_usd numeric(6,4) not null default 0.012
);
insert into public.recuperacion_ajustes default values;

-- Un caso por paciente, con sus intentos (decisión D1 del plan).
create table public.recuperacion_casos (
    id bigint generated by default as identity primary key,
    cliente_id bigint not null references public.clientes(id) on delete cascade,
    tipo text not null check (tipo in ('cancelo', 'falto', 'inactivo', 'consulta')),
    turno_id bigint references public.turnos(id) on delete set null,
    base_at timestamptz not null,
    estado text not null default 'activa' check (estado in
        ('activa', 'pausada', 'respondio', 'recuperado', 'sin_respuesta', 'cerrado', 'descartado')),
    intento_siguiente smallint not null default 1,
    proximo_envio_at timestamptz,
    ultimo_envio_at timestamptz,
    pausada_hasta timestamptz,
    es_retomo boolean not null default false,
    motivo_consulta text,
    tratamiento_consulta text,
    oferta text,
    motivo_cierre text,
    turno_recuperado_id bigint references public.turnos(id) on delete set null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    unique (cliente_id, tipo, base_at)
);

create table public.recuperacion_envios (
    id bigint generated by default as identity primary key,
    caso_id bigint not null references public.recuperacion_casos(id) on delete cascade,
    intento smallint not null,
    estado text not null default 'reservado'
        check (estado in ('reservado', 'enviado', 'fallido', 'sin_conversacion')),
    mensaje text not null,
    oferta text,
    costo_usd numeric(6,4) not null default 0,
    conversation_id text,
    created_at timestamptz not null default now(),
    unique (caso_id, intento)
);

-- -----------------------------------------------------------------------------
-- 3. Índices
-- -----------------------------------------------------------------------------

-- 3a. Los de la base actual
create index insumos_consultorio_idx on public.insumos (consultorio_id) where activo;
create unique index listas_una_pendiente_uq on public.listas_compra (consultorio_id, proveedor_id) where (estado = 'pendiente');
create index idx_mensajes_conversation on public.mensajes_historial (conversation_id);
create index movimientos_insumo_fecha_idx on public.movimientos_stock (insumo_id, created_at desc);
create unique index movimientos_turno_insumo_uq on public.movimientos_stock (turno_id, insumo_id) where ((tipo = 'consumo') and (turno_id is not null));
create unique index recetas_kit_base_uq on public.recetas_consumo (consultorio_id, insumo_id) where (tratamiento_id is null);
create unique index recetas_tratamiento_uq on public.recetas_consumo (consultorio_id, tratamiento_id, insumo_id) where (tratamiento_id is not null);
create unique index renegociaciones_activas_turno_pendiente_uk on public.renegociaciones_activas (turno_id) where (estado = 'pendiente');
create index precios_tratamientos_dentista_idx on public.precios_tratamientos (dentista_id);
create index idx_resumenes_conversation_id on public.resumenes_conversaciones (conversation_id);
create index turnos_eventos_fecha_idx on public.turnos_eventos (created_at);
create index turnos_eventos_turno_idx on public.turnos_eventos (turno_id, created_at);
create unique index recuperacion_un_caso_abierto on public.recuperacion_casos (cliente_id) where (estado = any (array['activa', 'pausada']));
create index recuperacion_casos_por_envio on public.recuperacion_casos (estado, proximo_envio_at);

-- 3b. Claves foráneas sin índice (tema 32 de hallazgos-documentacion.md; las
--     17 que marcaba el advisor de Supabase el 2026-10-12)
create index bloqueos_agenda_dentista_idx on public.bloqueos_agenda (dentista_id, fecha);
create index clientes_consultorio_idx on public.clientes (consultorio_id);
create index insumos_proveedor_idx on public.insumos (proveedor_id);
create index listas_compra_confirmada_por_idx on public.listas_compra (confirmada_por);
create index listas_compra_proveedor_idx on public.listas_compra (proveedor_id);
create index listas_compra_items_insumo_idx on public.listas_compra_items (insumo_id);
create index listas_compra_items_lista_idx on public.listas_compra_items (lista_id);
create index movimientos_stock_dentista_idx on public.movimientos_stock (dentista_id);
create index proveedores_consultorio_idx on public.proveedores (consultorio_id);
create index recetas_consumo_insumo_idx on public.recetas_consumo (insumo_id);
create index recetas_consumo_tratamiento_idx on public.recetas_consumo (tratamiento_id);
create index renegociaciones_activas_cliente_idx on public.renegociaciones_activas (cliente_id);
create index renegociaciones_activas_dentista_idx on public.renegociaciones_activas (dentista_id);
create index ritmo_tratamientos_tratamiento_idx on public.ritmo_tratamientos (tratamiento_id);
create index turnos_cliente_idx on public.turnos (cliente_id);
create index turnos_dentista_fecha_idx on public.turnos (dentista_id, fecha);  -- cubre la FK y la búsqueda de agenda
create index turnos_tratamiento_idx on public.turnos (tratamiento_id);

-- -----------------------------------------------------------------------------
-- 4. Rol de n8n
-- -----------------------------------------------------------------------------
-- BYPASSRLS: n8n no pasa por las políticas (no hay ninguna para él).
-- CREATE en el esquema: lo tiene en la base actual (el nodo de memoria crea
-- su tabla si no existe).
create role n8n_app login password 'CAMBIAR-ESTA-CLAVE'
  nosuperuser nocreatedb nocreaterole bypassrls inherit;

grant usage, create on schema public to n8n_app;
grant select, insert, update, delete on all tables in schema public to n8n_app;
grant all on public.n8n_chat_histories to n8n_app;
grant usage, select on all sequences in schema public to n8n_app;
grant update on sequence public.n8n_chat_histories_id_seq to n8n_app;

-- Lo que se cree después en el esquema (por postgres) también le llega a n8n.
alter default privileges for role postgres in schema public
  grant select, insert, update, delete on tables to n8n_app;
alter default privileges for role postgres in schema public
  grant usage, select on sequences to n8n_app;

-- -----------------------------------------------------------------------------
-- 5. Funciones y triggers del sistema
-- -----------------------------------------------------------------------------

-- Historial de turnos: cada alta, cambio de estado o reprogramación deja una
-- fila en turnos_eventos. Si falla, avisa y deja pasar el turno.
create function public.registrar_evento_turno()
 returns trigger
 language plpgsql
 security definer
 set search_path to 'public'
as $function$
DECLARE
  v_tipo text;
BEGIN
  IF TG_OP = 'INSERT' THEN
    v_tipo := 'creado';
  ELSIF NEW.estado IS DISTINCT FROM OLD.estado THEN
    v_tipo := 'cambio_estado';
  ELSIF NEW.fecha       IS DISTINCT FROM OLD.fecha
     OR NEW.hora_inicio IS DISTINCT FROM OLD.hora_inicio
     OR NEW.dentista_id IS DISTINCT FROM OLD.dentista_id THEN
    v_tipo := 'reprogramado';
  END IF;

  IF v_tipo IS NOT NULL THEN
    BEGIN
      INSERT INTO turnos_eventos (
        turno_id, tipo,
        estado_anterior, estado_nuevo,
        fecha_anterior, hora_inicio_anterior,
        fecha_nueva, hora_inicio_nueva,
        dentista_id, origen)
      VALUES (
        NEW.id, v_tipo,
        CASE WHEN TG_OP = 'UPDATE' THEN OLD.estado END, NEW.estado,
        CASE WHEN TG_OP = 'UPDATE' THEN OLD.fecha END,
        CASE WHEN TG_OP = 'UPDATE' THEN OLD.hora_inicio END,
        NEW.fecha, NEW.hora_inicio,
        NEW.dentista_id, NEW.modificado_por);
    EXCEPTION WHEN OTHERS THEN
      RAISE WARNING 'turnos_eventos: no se registró el evento del turno %: %',
        NEW.id, SQLERRM;
    END;
  END IF;

  NEW.modificado_por := NULL;
  RETURN NEW;
END;
$function$;

create trigger turnos_registrar_evento before insert or update on public.turnos
  for each row execute function public.registrar_evento_turno();

-- Permisos (plan Archivo/base de datos/planes/2026-10-03-permisos-funciones.md):
-- sin EXECUTE para anon, authenticated ni PUBLIC; explícito para n8n. El de
-- claude_pruebas se da en su instalación (pruebas-automaticas.md).
grant  execute on function public.registrar_evento_turno() to n8n_app;
revoke execute on function public.registrar_evento_turno() from anon, authenticated, public;

-- Obra social (migración 0002): una obra social va en una fila para todos o
-- en filas por dentista, nunca mezcladas.
create function public.obras_sociales_sin_mezcla()
 returns trigger
 language plpgsql
 set search_path to 'public'
as $function$
begin
    if exists (
        select 1 from public.obras_sociales o
        where lower(public.unaccent(o.nombre)) = lower(public.unaccent(new.nombre))
          and o.id <> coalesce(new.id, -1)
          and (o.dentista_id is null) <> (new.dentista_id is null)
    ) then
        raise exception 'obra social %: o una fila para todos o filas por dentista, no las dos', new.nombre;
    end if;
    return new;
end $function$;

create trigger obras_sociales_sin_mezcla before insert or update on public.obras_sociales
  for each row execute function public.obras_sociales_sin_mezcla();

-- La foto de la obra social en el turno: al crearlo o al reactivar uno en
-- 'error'. Si quien agenda ya puso un valor ('particular'), se respeta.
-- Reagendar no la toca.
create function public.turnos_copiar_obra_social()
 returns trigger
 language plpgsql
 set search_path to 'public'
as $function$
begin
    if new.estado = 'confirmado' and new.obra_social is null
       and (tg_op = 'INSERT' or old.estado = 'error') then
        select c.obra_social, c.obra_social_numero
          into new.obra_social, new.obra_social_numero
          from public.clientes c
         where c.id = new.cliente_id;
    end if;
    return new;
end $function$;

create trigger turnos_copiar_obra_social before insert or update of estado on public.turnos
  for each row execute function public.turnos_copiar_obra_social();

-- Mismo criterio de permisos que registrar_evento_turno (en la base actual
-- estas dos quedaron con EXECUTE para anon y authenticated: diferencia a
-- propósito, ver el encabezado).
grant  execute on function public.obras_sociales_sin_mezcla() to n8n_app;
grant  execute on function public.turnos_copiar_obra_social() to n8n_app;
revoke execute on function public.obras_sociales_sin_mezcla() from anon, authenticated, public;
revoke execute on function public.turnos_copiar_obra_social() from anon, authenticated, public;

-- -----------------------------------------------------------------------------
-- 6. Vistas (security_invoker: respetan los permisos de quien consulta)
-- -----------------------------------------------------------------------------

-- ⚠ ZONA: la zona horaria de la clínica (la de la ficha, sección "Instancia").
create view public.ritmo_tratamientos_esperado with (security_invoker = true) as
 WITH hoy AS (
         SELECT ((now() AT TIME ZONE 'America/Argentina/Buenos_Aires'::text))::date AS fecha_hoy
        ), base AS (
         SELECT co.id AS consultorio_id,
            t.id AS tratamiento_id,
                CASE
                    WHEN (co.fecha_inicio_stock IS NULL) THEN 0
                    ELSE LEAST(28, GREATEST(0, (h.fecha_hoy - co.fecha_inicio_stock)))
                END AS dias_historia,
            h.fecha_hoy
           FROM ((consultorios co
             CROSS JOIN tratamientos t)
             CROSS JOIN hoy h)
        ), conteos AS (
         SELECT b.consultorio_id,
            b.tratamiento_id,
            b.dias_historia,
            ( SELECT count(*) AS count
                   FROM (turnos tu
                     JOIN clientes den ON ((den.id = tu.dentista_id)))
                  WHERE ((den.consultorio_id = b.consultorio_id) AND (tu.tratamiento_id = b.tratamiento_id) AND (tu.estado = 'confirmado'::text) AND ((tu.fecha >= b.fecha_hoy) AND (tu.fecha <= (b.fecha_hoy + 13))))) AS agendados_14d,
            ( SELECT count(*) AS count
                   FROM (turnos tu
                     JOIN clientes den ON ((den.id = tu.dentista_id)))
                  WHERE ((den.consultorio_id = b.consultorio_id) AND (tu.tratamiento_id = b.tratamiento_id) AND (tu.estado = 'atendido'::text) AND (tu.fecha >= (b.fecha_hoy - b.dias_historia)) AND (tu.fecha < b.fecha_hoy))) AS atendidos
           FROM base b
        ), ritmos AS (
         SELECT c.consultorio_id,
            c.tratamiento_id,
            c.dias_historia,
            c.agendados_14d,
            c.atendidos,
                CASE
                    WHEN (c.dias_historia > 0) THEN (((c.atendidos)::numeric * 7.0) / (c.dias_historia)::numeric)
                    ELSE (0)::numeric
                END AS ritmo_historico,
            COALESCE(rt.por_semana, (0)::numeric) AS ritmo_estimado,
            ((c.agendados_14d)::numeric / 2.0) AS ritmo_agenda
           FROM (conteos c
             LEFT JOIN ritmo_tratamientos rt ON (((rt.consultorio_id = c.consultorio_id) AND (rt.tratamiento_id = c.tratamiento_id))))
        ), con_base AS (
         SELECT r.consultorio_id,
            r.tratamiento_id,
            r.dias_historia,
            r.agendados_14d,
            r.atendidos,
            r.ritmo_historico,
            r.ritmo_estimado,
            r.ritmo_agenda,
                CASE
                    WHEN (r.dias_historia >= 28) THEN r.ritmo_historico
                    ELSE GREATEST(r.ritmo_historico, r.ritmo_estimado)
                END AS ritmo_base
           FROM ritmos r
        )
 SELECT consultorio_id,
    tratamiento_id,
    dias_historia,
    agendados_14d,
    atendidos,
    ritmo_historico,
    ritmo_estimado,
    ritmo_agenda,
    GREATEST(ritmo_agenda, ritmo_base) AS esperados_por_semana,
        CASE
            WHEN (ritmo_agenda > ritmo_base) THEN 'agenda'::text
            WHEN (dias_historia >= 28) THEN 'historico'::text
            WHEN (ritmo_estimado > ritmo_historico) THEN 'estimado'::text
            ELSE 'historico'::text
        END AS fuente
   FROM con_base;

create view public.consumo_diario_insumos with (security_invoker = true) as
 SELECT id AS insumo_id,
    consultorio_id,
        CASE
            WHEN (EXISTS ( SELECT 1
               FROM recetas_consumo rc
              WHERE (rc.insumo_id = i.id))) THEN ( SELECT (COALESCE(sum((r.esperados_por_semana * (COALESCE(( SELECT rc.cantidad
                       FROM recetas_consumo rc
                      WHERE ((rc.insumo_id = i.id) AND (rc.consultorio_id = i.consultorio_id) AND (rc.tratamiento_id = r.tratamiento_id))), (0)::numeric) + COALESCE(( SELECT rc.cantidad
                       FROM recetas_consumo rc
                      WHERE ((rc.insumo_id = i.id) AND (rc.consultorio_id = i.consultorio_id) AND (rc.tratamiento_id IS NULL))), (0)::numeric)))), (0)::numeric) / 7.0)
               FROM ritmo_tratamientos_esperado r
              WHERE (r.consultorio_id = i.consultorio_id))
            ELSE consumo_diario_estimado
        END AS consumo_diario,
        CASE
            WHEN (EXISTS ( SELECT 1
               FROM recetas_consumo rc
              WHERE (rc.insumo_id = i.id))) THEN 'recetas'::text
            ELSE 'estimado_manual'::text
        END AS fuente
   FROM insumos i
  WHERE (activo AND ((consumo_diario_estimado IS NOT NULL) OR (EXISTS ( SELECT 1
           FROM recetas_consumo rc
          WHERE (rc.insumo_id = i.id)))));

grant select on public.ritmo_tratamientos_esperado, public.consumo_diario_insumos to n8n_app;

-- Una sola definición de "se está terminando" para la planilla, la lista de
-- compra y el aviso de críticos (Stock pasos 42 y 43).
create view public.estado_compra_insumos with (security_invoker = true) as
WITH co AS (
  SELECT id, proxima_compra, dias_entre_compras, dias_colchon_compra,
         (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date AS hoy
  FROM consultorios
),
base AS (
  SELECT i.id, i.consultorio_id, i.nombre, i.stock_actual, i.unidad_consumo,
         i.unidad_compra, i.es_critico, i.stock_minimo, i.dias_alerta,
         i.proveedor_id, c.consumo_diario,
         co.proxima_compra, co.dias_entre_compras, co.dias_colchon_compra, co.hoy,
         GREATEST(0, co.proxima_compra - co.hoy) AS dias_hasta_compra
  FROM insumos i
  JOIN co ON co.id = i.consultorio_id
  LEFT JOIN consumo_diario_insumos c ON c.insumo_id = i.id
  WHERE i.activo
)
SELECT b.id AS insumo_id, b.consultorio_id, b.nombre, b.stock_actual,
       b.unidad_consumo, b.unidad_compra, b.es_critico, b.proveedor_id,
       b.consumo_diario, b.hoy,
  CASE
    WHEN b.stock_actual <= 0 THEN 'Comprar ya'
    WHEN b.stock_minimo IS NOT NULL AND b.stock_actual <= b.stock_minimo THEN 'Comprar ya'
    WHEN b.consumo_diario IS NULL THEN 'Sin datos'
    WHEN b.consumo_diario = 0 THEN '—'
    WHEN b.proxima_compra IS NULL OR b.dias_entre_compras IS NULL THEN
      CASE WHEN b.stock_actual / b.consumo_diario <= b.dias_alerta
           THEN 'Sumar a la próxima compra' ELSE '—' END
    WHEN b.stock_actual <= b.consumo_diario
           * (b.dias_hasta_compra + CASE WHEN b.es_critico THEN b.dias_colchon_compra ELSE 0 END)
      THEN 'Comprar ya'
    WHEN b.consumo_diario * (b.dias_entre_compras + b.dias_colchon_compra)
           - GREATEST(0, b.stock_actual - b.consumo_diario * b.dias_hasta_compra) > 0
      THEN CASE WHEN b.proxima_compra < b.hoy
                THEN 'Comprar ya' ELSE 'Sumar a la próxima compra' END
    ELSE '—'
  END AS estado
FROM base b;

grant select on public.estado_compra_insumos to n8n_app;

-- Horario de cada dentista ya escrito en castellano, para los prompts
-- ("martes de 8:30 a 13 y 14 a 19:30, jueves de …").
create view public.horarios_atencion_texto with (security_invoker = true) as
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

grant select on public.horarios_atencion_texto to n8n_app;

-- -----------------------------------------------------------------------------
-- 7. RLS en todas las tablas
-- -----------------------------------------------------------------------------
-- Sin políticas para anon ni authenticated: no ven nada. n8n entra con
-- BYPASSRLS. Las políticas de claude_pruebas se crean en su instalación.
do $$
declare t text;
begin
  for t in select tablename from pg_tables where schemaname = 'public' loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- -----------------------------------------------------------------------------
-- 8. Tablas de versión (tanda A de actualizar-clinicas)
-- -----------------------------------------------------------------------------
-- Se crean después de los GRANT generales de la parte 4 y se revocan los
-- permisos heredados de ALTER DEFAULT PRIVILEGES al terminar de crearlas.
create table public.esquema_migraciones (
    numero int primary key,
    nombre text not null,
    hash text not null,
    aplicada_en timestamptz not null default now()
);

create table public.sistema_versiones (
    id bigint generated always as identity primary key,
    version text not null,
    paso text not null check (paso in ('ensayo', 'actual', 'resto', 'urgencia')),
    empezo timestamptz not null default now(),
    termino timestamptz,
    resultado text not null default 'en_curso'
        check (resultado in ('ok', 'fallo', 'en_curso')),
    motivo text,
    detalle text
);

-- Candado: una sola publicación en curso por base.
create unique index sistema_versiones_una_en_curso_uq
    on public.sistema_versiones ((true)) where resultado = 'en_curso';

create table public.sistema_versiones_pasos (
    id bigint generated always as identity primary key,
    version_id bigint not null references public.sistema_versiones(id),
    operacion text not null,
    objeto text not null,
    resultado text not null,
    en timestamptz not null default now(),
    detalle text
);

alter table public.esquema_migraciones enable row level security;
alter table public.sistema_versiones enable row level security;
alter table public.sistema_versiones_pasos enable row level security;

-- Se revoca DESPUÉS de crear las tablas: los privilegios por defecto de
-- postgres pueden haberles dado escritura a n8n_app al crearlas.
-- ALTER DEFAULT PRIVILEGES solo afecta objetos futuros; no repone permisos
-- sobre estas tablas. No se cambian los permisos de las demás tablas.
revoke all on table public.esquema_migraciones, public.sistema_versiones,
    public.sistema_versiones_pasos from anon, authenticated, PUBLIC, n8n_app;
grant select on table public.esquema_migraciones, public.sistema_versiones,
    public.sistema_versiones_pasos to n8n_app;

-- Las secuencias nuevas tampoco necesitan permisos para estos lectores.
revoke all on sequence public.sistema_versiones_id_seq,
    public.sistema_versiones_pasos_id_seq from anon, authenticated, PUBLIC, n8n_app;

-- Migraciones que ya incluye este esquema base. Hash del archivo final con LF.
insert into public.esquema_migraciones (numero, nombre, hash)
values (1, '0001-tablas-de-version.sql', 'f29af8796945b4572b12e60b8bf185f3ecf5587b8aed5a617fcecc6fa4509050'),
       (2, '0002-obra-social-y-asignacion.sql', '1feab90fd1b3b78f1f323966578e39fcc9b8f380a316f94204e9f02411426703'),
       (3, '0003-recuperar-pacientes-e-idioma.sql', 'c3ef5843a571e8f6869768203c1433746ebb9c01a75d724675d53e38ca2a8e62'),
       (4, '0004-dentistas-tratamientos.sql', '75854e7cdfa821205f7d72c8e4846ea11fb757cdc0e2a0c7e4610cb9a872eaa5'),
       (5, '0005-historias-clinicas.sql', 'dc5f7aa50a14383d402bfa198c306f65212108b7a13e85469ef59da23005c69f'),
       (6, '0006-bajas-dentistas.sql', 'f24c1037b117690d9a6cc252a65afe87acb67d36226823baf256b2cc10d47a63');

-- No se vuelve a insertar ni se consume un ID al repetir 0001.
insert into public.sistema_versiones (version, paso, resultado, termino)
select 'inicial', 'actual', 'ok', now()
where not exists (
    select 1 from public.sistema_versiones where version = 'inicial'
);

-- Verificación efectiva antes del COMMIT: si hay permisos heredados de
-- otro rol que permitan escribir, se aborta toda la transacción.
do $$
declare
    tabla text;
begin
    foreach tabla in array array[
        'public.esquema_migraciones',
        'public.sistema_versiones',
        'public.sistema_versiones_pasos'
    ] loop
        if not has_table_privilege('n8n_app', tabla, 'SELECT')
           or has_table_privilege('n8n_app', tabla, 'INSERT')
           or has_table_privilege('n8n_app', tabla, 'UPDATE')
           or has_table_privilege('n8n_app', tabla, 'DELETE') then
            raise exception 'Permisos inesperados de n8n_app sobre %', tabla;
        end if;
    end loop;
end $$;

-- -----------------------------------------------------------------------------
-- 9. Historias clínicas
-- -----------------------------------------------------------------------------

create extension if not exists unaccent with schema public;

create table if not exists public.hc_ajustes (
    id smallint primary key default 1 check (id = 1),
    pais text not null default 'AR' check (pais in ('AR','BR')),
    provincia text,
    zona_horaria text not null default 'America/Argentina/Buenos_Aires',
    anios_conservacion smallint not null default 10 check (anios_conservacion > 0),
    modelo_acceso text not null default 'compartida' check (modelo_acceso in ('compartida','independiente')),
    edad_mayoria smallint not null default 18 check (edad_mayoria between 14 and 21),
    updated_at timestamptz not null default now()
);
-- No consume identidad ni cambia ajustes al repetir.
insert into public.hc_ajustes default values on conflict do nothing;

create table if not exists public.hc_fichas (
    id bigint generated always as identity primary key,
    documento_tipo text not null check (documento_tipo in ('DNI','pasaporte','CPF','RG','otro')),
    documento_numero text not null check (documento_numero ~ '^[A-Z0-9]+$'),
    nombre_completo text not null check (btrim(nombre_completo) <> ''),
    fecha_nacimiento date not null,
    cliente_id bigint references public.clientes(id),
    dentista_titular_id bigint references public.clientes(id),
    datos_iniciales jsonb not null default '{}' check (jsonb_typeof(datos_iniciales) = 'object'),
    fecha_inicio date not null,
    creada_por bigint not null references public.clientes(id),
    canal text not null check (canal in ('whatsapp','panel','papel')),
    sesion text not null default session_user,
    created_at timestamptz not null,
    huella text not null
);
create unique index if not exists hc_fichas_documento_uq on public.hc_fichas
    (documento_tipo, documento_numero, coalesce(dentista_titular_id, 0));
create unique index if not exists hc_fichas_cliente_uq on public.hc_fichas
    (cliente_id, coalesce(dentista_titular_id, 0)) where cliente_id is not null;
create index if not exists hc_fichas_titular_idx on public.hc_fichas(dentista_titular_id);
create index if not exists hc_fichas_creada_idx on public.hc_fichas(creada_por);

create or replace function public.hc_normalizar(text) returns text
language sql immutable security definer set search_path = '' as $$
    select lower(public.unaccent('public.unaccent'::regdictionary, $1))
$$;
alter function public.hc_normalizar(text) owner to postgres;
-- Si cambian las reglas de unaccent, REINDEX de este índice.
create index if not exists hc_fichas_nombre_idx on public.hc_fichas(public.hc_normalizar(nombre_completo));

create table if not exists public.hc_entradas (
    id bigint generated always as identity primary key,
    ficha_id bigint not null references public.hc_fichas(id),
    tipo text not null check (tipo in ('consulta','hallazgo','plan','consentimiento','antecedentes','datos_paciente')),
    correccion text check (correccion in ('reemplaza','anula')),
    corrige_id bigint references public.hc_entradas(id),
    check ((correccion is null) = (corrige_id is null)),
    fecha_atencion date not null,
    dentista_id bigint not null references public.clientes(id),
    cargada_por bigint not null references public.clientes(id),
    canal text not null check (canal in ('whatsapp','panel','papel')),
    estado_inicial text not null check (estado_inicial in ('borrador_ia','firmada')),
    check (canal <> 'whatsapp' or estado_inicial = 'borrador_ia'),
    motivo text, diagnostico text, tratamiento text, materiales text,
    observaciones text, proxima_indicacion text,
    tratamiento_id bigint references public.tratamientos(id),
    datos jsonb not null default '{}' check (jsonb_typeof(datos) = 'object'),
    -- Sin FK: limpiar un turno de prueba no debe modificar su historia.
    turno_id bigint,
    sesion text not null default session_user,
    created_at timestamptz not null,
    huella_anterior text not null,
    huella text not null,
    unique (ficha_id, huella_anterior)
);
create unique index if not exists hc_entradas_corrige_uq on public.hc_entradas(corrige_id) where corrige_id is not null;
create index if not exists hc_entradas_ficha_idx on public.hc_entradas(ficha_id);
create index if not exists hc_entradas_dentista_idx on public.hc_entradas(dentista_id);
create index if not exists hc_entradas_cargada_idx on public.hc_entradas(cargada_por);
create index if not exists hc_entradas_tratamiento_idx on public.hc_entradas(tratamiento_id);

create table if not exists public.hc_piezas (
    id bigint generated always as identity primary key,
    entrada_id bigint not null references public.hc_entradas(id),
    pieza smallint not null check ((pieza / 10 between 1 and 4 and pieza % 10 between 1 and 8)
        or (pieza / 10 between 5 and 8 and pieza % 10 between 1 and 5)),
    cara text check (cara in ('oclusal','mesial','distal','vestibular','lingual_palatino')),
    estado text not null check (estado in ('hallazgo','a_realizar','realizado','ausente','corona','implante','endodoncia','extraccion_indicada')),
    detalle text,
    unique nulls not distinct (entrada_id, pieza, cara)
);
create table if not exists public.hc_firmas (
    id bigint generated always as identity primary key,
    entrada_id bigint not null unique references public.hc_entradas(id),
    firmada_por bigint not null references public.clientes(id),
    tipo_firma text not null check (tipo_firma in ('panel_login','certificado')),
    certificado jsonb,
    sesion text not null default session_user,
    created_at timestamptz not null,
    huella text not null
);
create index if not exists hc_firmas_actor_idx on public.hc_firmas(firmada_por);
create table if not exists public.hc_lecturas (
    id bigint generated always as identity primary key,
    ficha_id bigint references public.hc_fichas(id),
    actor_id bigint references public.clientes(id),
    accion text not null check (accion in ('busqueda','lectura','exportacion','denegada')),
    canal text not null check (canal in ('whatsapp','panel','papel')),
    detalle text,
    sesion text not null default session_user,
    created_at timestamptz not null default now()
);
create index if not exists hc_lecturas_ficha_idx on public.hc_lecturas(ficha_id);
create index if not exists hc_lecturas_actor_idx on public.hc_lecturas(actor_id);

create or replace function public.hc_no_se_modifica() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
    raise exception 'Las historias clínicas no se modifican ni se borran: corregí con una entrada nueva';
end $$;
create or replace function public.hc_ajustar() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
    if new.modelo_acceso is distinct from old.modelo_acceso
       and exists (select 1 from public.hc_fichas) then
        raise exception 'No se puede cambiar el modelo de acceso con fichas cargadas';
    end if;
    new.updated_at := now();
    return new;
end $$;
do $$
declare t text;
begin
    foreach t in array array['hc_fichas','hc_entradas','hc_piezas','hc_firmas','hc_lecturas'] loop
        execute format('drop trigger if exists hc_inmutable on public.%I', t);
        execute format('create trigger hc_inmutable before update or delete on public.%I for each row execute function public.hc_no_se_modifica()', t);
        execute format('drop trigger if exists hc_no_truncate on public.%I', t);
        execute format('create trigger hc_no_truncate before truncate on public.%I for each statement execute function public.hc_no_se_modifica()', t);
    end loop;
end $$;
drop trigger if exists hc_ajustar on public.hc_ajustes;
create trigger hc_ajustar before update on public.hc_ajustes for each row execute function public.hc_ajustar();
drop trigger if exists hc_inmutable on public.hc_ajustes;
create trigger hc_inmutable before delete on public.hc_ajustes for each row execute function public.hc_no_se_modifica();
drop trigger if exists hc_no_truncate on public.hc_ajustes;
create trigger hc_no_truncate before truncate on public.hc_ajustes for each statement execute function public.hc_no_se_modifica();

-- Receta v1: fechas explícitas; horas UTC con microsegundos; nulos JSON.
create or replace function public.hc_texto_hora(timestamptz) returns text
language sql immutable security definer set search_path = '' as $$
    select to_char($1 at time zone 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS.US"Z"')
$$;
create or replace function public.hc_sha(text) returns text
language sql immutable security definer set search_path = '' as $$
    select encode(sha256(convert_to($1, 'UTF8')), 'hex')
$$;
create or replace function public.hc_huella_ficha(f public.hc_fichas) returns text
language sql stable security definer set search_path = '' as $$
    select public.hc_sha(jsonb_build_array('ficha_v1', f.documento_tipo,
        f.documento_numero, f.nombre_completo, to_char(f.fecha_nacimiento, 'YYYY-MM-DD'),
        f.cliente_id, f.dentista_titular_id, f.datos_iniciales,
        to_char(f.fecha_inicio, 'YYYY-MM-DD'), f.creada_por, f.canal,
        f.sesion, public.hc_texto_hora(f.created_at))::text)
$$;
create or replace function public.hc_huella_entrada(e public.hc_entradas, p_anterior text, p_piezas jsonb) returns text
language sql stable security definer set search_path = '' as $$
    select public.hc_sha(jsonb_build_array('entrada_v1', p_anterior, e.ficha_id,
        e.tipo, e.correccion, e.corrige_id, to_char(e.fecha_atencion, 'YYYY-MM-DD'),
        e.dentista_id, e.cargada_por, e.canal, e.estado_inicial,
        e.motivo, e.diagnostico, e.tratamiento, e.materiales, e.observaciones,
        e.proxima_indicacion, e.tratamiento_id, e.datos, e.turno_id, e.sesion,
        public.hc_texto_hora(e.created_at), p_piezas)::text)
$$;
create or replace function public.hc_huella_firma(f public.hc_firmas, p_entrada text) returns text
language sql stable security definer set search_path = '' as $$
    select public.hc_sha(jsonb_build_array('firma_v1', p_entrada, f.entrada_id,
        f.firmada_por, f.tipo_firma, f.certificado, f.sesion,
        public.hc_texto_hora(f.created_at))::text)
$$;
create or replace function public.hc_lista_piezas(p_entrada bigint) returns jsonb
language sql stable security definer set search_path = '' as $$
    select coalesce(jsonb_agg(jsonb_build_array(p.pieza,p.cara,p.estado,p.detalle)
        order by p.pieza, p.cara nulls first), '[]'::jsonb)
    from public.hc_piezas p where p.entrada_id = p_entrada
$$;
create or replace function public.hc_vigente(p_entrada bigint) returns boolean
language sql stable security definer set search_path = '' as $$
    select exists (select 1 from public.hc_entradas e where e.id = p_entrada
        and e.correccion is distinct from 'anula'
        and not exists (select 1 from public.hc_entradas c where c.corrige_id = e.id))
$$;
create or replace function public.hc_puede_ver(p_actor bigint, p_ficha_id bigint) returns boolean
language sql stable security definer set search_path = '' as $$
    select exists (select 1 from public.hc_fichas f cross join public.hc_ajustes a
        where f.id = p_ficha_id and a.id = 1
          and exists (select 1 from public.clientes c where c.id = p_actor and c.rol = 'dentista')
          and (a.modelo_acceso = 'compartida' or f.dentista_titular_id = p_actor))
$$;
create or replace view public.hc_odontograma with (security_invoker = true) as
select distinct on (e.ficha_id, p.pieza, p.cara)
    e.ficha_id, p.pieza, p.cara,
    first_value(p.estado) over w as estado_inicial,
    first_value(e.id) over w as entrada_inicial_id,
    last_value(p.estado) over w as estado_actual,
    last_value(e.id) over w as entrada_actual_id,
    last_value(e.fecha_atencion) over w as fecha_actual
from public.hc_piezas p join public.hc_entradas e on e.id = p.entrada_id
where public.hc_vigente(e.id)
window w as (partition by e.ficha_id, p.pieza, p.cara order by e.fecha_atencion, e.id
    rows between unbounded preceding and unbounded following)
order by e.ficha_id, p.pieza, p.cara, e.fecha_atencion, e.id;

-- Acceso común: devuelve el rechazo, sin excepción que deshaga la auditoría.
create or replace function public.hc_acceso(p_actor bigint, p_canal text, p_ficha bigint default null) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare razon text; actor bigint;
begin
    if p_canal is null or p_canal not in ('whatsapp','panel','papel') then
        raise exception 'Canal inválido';
    end if;
    if session_user = 'n8n_app' and p_canal <> 'whatsapp' then
        raise exception 'n8n solo puede usar el canal whatsapp';
    end if;
    select c.id into actor from public.clientes c where c.id = p_actor;
    if not exists (select 1 from public.clientes c where c.id = p_actor and c.rol = 'dentista') then
        razon := 'Ese usuario no es un dentista';
    elsif p_ficha is not null then
        if not exists (select 1 from public.hc_fichas where id = p_ficha) then
            return jsonb_build_object('ok',false,'error','No existe esa ficha');
        end if;
        if not public.hc_puede_ver(p_actor,p_ficha) then
            razon := 'No tenés acceso a esta ficha';
        end if;
    end if;
    if razon is not null then
        insert into public.hc_lecturas(ficha_id,actor_id,accion,canal,detalle)
        values (case when exists (select 1 from public.hc_fichas where id = p_ficha) then p_ficha end,
            actor,'denegada',p_canal,razon);
        return jsonb_build_object('ok',false,'error',razon);
    end if;
    return jsonb_build_object('ok',true);
end $$;

create or replace function public.hc_crear_ficha(p_actor bigint, p_canal text, p_datos jsonb) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    acceso jsonb; a public.hc_ajustes; f public.hc_fichas;
    hoy date; duplicada bigint; tutor jsonb;
begin
    acceso := public.hc_acceso(p_actor,p_canal);
    if not (acceso->>'ok')::boolean then return acceso; end if;
    select * into a from public.hc_ajustes where id = 1 for share;
    hoy := (now() at time zone a.zona_horaria)::date;
    if jsonb_typeof(p_datos) is distinct from 'object' then raise exception 'Los datos de la ficha deben ser un objeto'; end if;
    f.documento_tipo := p_datos->>'documento_tipo';
    if f.documento_tipo is null or f.documento_tipo not in ('DNI','pasaporte','CPF','RG','otro') then raise exception 'Tipo de documento inválido'; end if;
    f.documento_numero := regexp_replace(upper(coalesce(p_datos->>'documento_numero','')), '[^A-Z0-9]', '', 'g');
    if f.documento_numero = '' then raise exception 'El documento es obligatorio'; end if;
    f.nombre_completo := btrim(p_datos->>'nombre_completo');
    if coalesce(f.nombre_completo,'') = '' then raise exception 'El nombre es obligatorio'; end if;
    if coalesce(p_datos->>'fecha_nacimiento','') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then raise exception 'La fecha de nacimiento debe ser AAAA-MM-DD'; end if;
    f.fecha_nacimiento := (p_datos->>'fecha_nacimiento')::date;
    if f.fecha_nacimiento > hoy or f.fecha_nacimiento < (hoy - interval '120 years')::date then raise exception 'Fecha de nacimiento fuera de rango'; end if;
    f.cliente_id := (p_datos->>'cliente_id')::bigint;
    if f.cliente_id is not null and not exists (select 1 from public.clientes where id = f.cliente_id and rol = 'cliente') then raise exception 'El paciente no existe'; end if;
    if p_datos->>'fecha_inicio' is not null and (p_datos->>'fecha_inicio') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then raise exception 'La fecha de inicio debe ser AAAA-MM-DD'; end if;
    f.fecha_inicio := coalesce((p_datos->>'fecha_inicio')::date,hoy);
    if f.fecha_inicio > hoy then raise exception 'La fecha de inicio no puede ser futura'; end if;
    f.datos_iniciales := coalesce(p_datos->'datos_iniciales','{}'::jsonb);
    if jsonb_typeof(f.datos_iniciales) is distinct from 'object' then raise exception 'Los datos iniciales deben ser un objeto'; end if;
    tutor := f.datos_iniciales->'tutor';
    if extract(year from age(hoy,f.fecha_nacimiento)) < a.edad_mayoria then
        if jsonb_typeof(tutor) is distinct from 'object'
           or coalesce(btrim(tutor->>'nombre'),'') = ''
           or coalesce(btrim(tutor->>'documento'),'') = ''
           or coalesce(btrim(tutor->>'vinculo'),'') = '' then
            raise exception 'Un menor necesita tutor con nombre, documento y vínculo';
        end if;
    end if;
    if tutor->>'cliente_id' is not null and not exists (select 1 from public.clientes where id = (tutor->>'cliente_id')::bigint) then raise exception 'El cliente del tutor no existe'; end if;
    f.dentista_titular_id := case when a.modelo_acceso = 'independiente' then p_actor end;
    select id into duplicada from public.hc_fichas
    where documento_tipo = f.documento_tipo and documento_numero = f.documento_numero
      and dentista_titular_id is not distinct from f.dentista_titular_id;
    if duplicada is not null then raise exception 'Ya existe una ficha con ese documento (ficha %)', duplicada; end if;
    if f.cliente_id is not null and exists (select 1 from public.hc_fichas
        where cliente_id = f.cliente_id and dentista_titular_id is not distinct from f.dentista_titular_id) then
        raise exception 'Ese paciente ya tiene una ficha';
    end if;
    f.creada_por := p_actor; f.canal := p_canal; f.sesion := session_user;
    f.created_at := clock_timestamp(); f.huella := public.hc_huella_ficha(f);
    begin
        insert into public.hc_fichas(documento_tipo,documento_numero,nombre_completo,fecha_nacimiento,
            cliente_id,dentista_titular_id,datos_iniciales,fecha_inicio,creada_por,canal,sesion,created_at,huella)
        values (f.documento_tipo,f.documento_numero,f.nombre_completo,f.fecha_nacimiento,
            f.cliente_id,f.dentista_titular_id,f.datos_iniciales,f.fecha_inicio,f.creada_por,f.canal,f.sesion,f.created_at,f.huella)
        returning id into f.id;
    exception when unique_violation then
        select id into duplicada from public.hc_fichas
        where documento_tipo = f.documento_tipo and documento_numero = f.documento_numero
          and dentista_titular_id is not distinct from f.dentista_titular_id;
        if duplicada is not null then raise exception 'Ya existe una ficha con ese documento (ficha %)', duplicada; end if;
        raise exception 'Ese paciente ya tiene una ficha';
    end;
    return jsonb_build_object('ok',true,'ficha_id',f.id,'huella',f.huella);
end $$;

create or replace function public.hc_buscar_paciente(p_actor bigint, p_canal text, p_texto text) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare acceso jsonb; limpio text; exacto boolean; candidatos jsonb;
begin
    acceso := public.hc_acceso(p_actor,p_canal);
    if not (acceso->>'ok')::boolean then return acceso; end if;
    if coalesce(btrim(p_texto),'') = '' then raise exception 'Escribí un documento o un nombre para buscar'; end if;
    limpio := regexp_replace(upper(p_texto),'[^A-Z0-9]','','g');
    exacto := limpio ~ '[0-9]' and exists (select 1 from public.hc_fichas f
        where f.documento_numero = limpio and public.hc_puede_ver(p_actor,f.id));
    select coalesce(jsonb_agg(to_jsonb(c) order by c.nombre_completo,c.ficha_id),'[]'::jsonb)
    into candidatos from (
        select f.id as ficha_id, f.nombre_completo, f.fecha_nacimiento, f.documento_tipo,
            right(f.documento_numero,3) as documento_final,
            extract(year from age((now() at time zone a.zona_horaria)::date,f.fecha_nacimiento)) < a.edad_mayoria as es_menor
        from public.hc_fichas f cross join public.hc_ajustes a
        where a.id = 1 and public.hc_puede_ver(p_actor,f.id)
          and case when exacto then f.documento_numero = limpio
              else public.hc_normalizar(f.nombre_completo) like '%' || public.hc_normalizar(p_texto) || '%' end
        order by f.nombre_completo,f.id limit 5
    ) c;
    insert into public.hc_lecturas(actor_id,accion,canal,detalle) values (p_actor,'busqueda',p_canal,p_texto);
    return jsonb_build_object('ok',true,'candidatos',candidatos);
end $$;

create or replace function public.hc_agregar_entrada(p_actor bigint, p_canal text, p_ficha_id bigint, p_entrada jsonb, p_piezas jsonb) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    acceso jsonb; f public.hc_fichas; e public.hc_entradas; anterior public.hc_entradas;
    a public.hc_ajustes; hoy date; x jsonb; piezas jsonb; n int;
begin
    acceso := public.hc_acceso(p_actor,p_canal,p_ficha_id);
    if not (acceso->>'ok')::boolean then return acceso; end if;
    if p_ficha_id is null then return jsonb_build_object('ok',false,'error','No existe esa ficha'); end if;
    select * into f from public.hc_fichas where id = p_ficha_id for update;
    -- La ficha se traba antes de consultar vigencia, firmas o cadena.
    select * into a from public.hc_ajustes where id = 1;
    hoy := (now() at time zone a.zona_horaria)::date;
    if jsonb_typeof(p_entrada) is distinct from 'object' then raise exception 'La entrada debe ser un objeto'; end if;
    if jsonb_typeof(p_piezas) is distinct from 'array' then raise exception 'Las piezas deben ser una lista, nunca nulo'; end if;
    e.ficha_id := p_ficha_id; e.tipo := p_entrada->>'tipo';
    if e.tipo is null or e.tipo not in ('consulta','hallazgo','plan','consentimiento','antecedentes','datos_paciente') then raise exception 'Tipo de entrada inválido'; end if;
    e.correccion := p_entrada->>'correccion'; e.corrige_id := (p_entrada->>'corrige_id')::bigint;
    if (e.correccion is null) <> (e.corrige_id is null) or (e.correccion is not null and e.correccion not in ('reemplaza','anula')) then raise exception 'Corrección y corrige_id deben venir juntos y ser válidos'; end if;
    if e.corrige_id is not null then
        select * into anterior from public.hc_entradas where id = e.corrige_id;
        if not found or anterior.ficha_id <> p_ficha_id then raise exception 'La entrada a corregir no pertenece a esta ficha'; end if;
        if not public.hc_vigente(e.corrige_id) then raise exception 'Esa entrada fue corregida o anulada'; end if;
        if anterior.tipo <> e.tipo then raise exception 'La corrección debe conservar el tipo de entrada'; end if;
    end if;
    if p_entrada->>'fecha_atencion' is not null and (p_entrada->>'fecha_atencion') !~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' then raise exception 'La fecha de atención debe ser AAAA-MM-DD'; end if;
    e.fecha_atencion := coalesce((p_entrada->>'fecha_atencion')::date,hoy);
    if e.fecha_atencion > hoy then raise exception 'La fecha de atención no puede ser futura'; end if;
    e.dentista_id := coalesce((p_entrada->>'dentista_id')::bigint,p_actor);
    if not exists (select 1 from public.clientes where id = e.dentista_id and rol = 'dentista') then raise exception 'Quien atendió debe ser un dentista'; end if;
    if a.modelo_acceso = 'independiente' and e.dentista_id <> p_actor then raise exception 'En modo independiente solo podés cargar tu propia atención'; end if;
    e.motivo := nullif(btrim(p_entrada->>'motivo'),'');
    e.diagnostico := nullif(btrim(p_entrada->>'diagnostico'),'');
    e.tratamiento := nullif(btrim(p_entrada->>'tratamiento'),'');
    e.materiales := nullif(btrim(p_entrada->>'materiales'),'');
    e.observaciones := nullif(btrim(p_entrada->>'observaciones'),'');
    e.proxima_indicacion := nullif(btrim(p_entrada->>'proxima_indicacion'),'');
    e.tratamiento_id := (p_entrada->>'tratamiento_id')::bigint;
    if e.tratamiento_id is not null and not exists (select 1 from public.tratamientos where id = e.tratamiento_id) then raise exception 'El tratamiento no existe'; end if;
    e.turno_id := (p_entrada->>'turno_id')::bigint;
    if e.turno_id is not null and not exists (select 1 from public.turnos where id = e.turno_id) then raise exception 'El turno no existe'; end if;
    e.datos := coalesce(p_entrada->'datos','{}'::jsonb);
    if jsonb_typeof(e.datos) is distinct from 'object' then raise exception 'Los datos de la entrada deben ser un objeto'; end if;
    if e.correccion = 'anula' then
        if e.observaciones is null or p_piezas <> '[]'::jsonb or e.motivo is not null
           or e.diagnostico is not null or e.tratamiento is not null or e.materiales is not null
           or e.proxima_indicacion is not null or e.tratamiento_id is not null
           or e.turno_id is not null or e.datos <> '{}'::jsonb then
            raise exception 'Una anulación requiere solo observaciones como motivo, sin piezas ni otros campos clínicos';
        end if;
    else
        if e.tipo = 'consulta' and e.motivo is null and e.tratamiento is null then raise exception 'Una consulta necesita motivo o tratamiento'; end if;
        if e.tipo = 'hallazgo' and e.diagnostico is null and p_piezas = '[]'::jsonb then raise exception 'Un hallazgo necesita diagnóstico o piezas'; end if;
        if e.tipo = 'plan' and e.tratamiento is null and p_piezas = '[]'::jsonb then raise exception 'Un plan necesita tratamiento o piezas'; end if;
        if e.tipo = 'consentimiento' and (coalesce(btrim(e.datos->>'tratamiento_texto'),'') = ''
            or jsonb_typeof(e.datos->'aceptado') is distinct from 'boolean') then raise exception 'El consentimiento necesita tratamiento_texto y aceptado booleano'; end if;
        if e.tipo in ('antecedentes','datos_paciente') and e.datos = '{}'::jsonb then raise exception 'Cargá la foto completa de los datos'; end if;
    end if;
    for x in select value from jsonb_array_elements(p_piezas) loop
        if jsonb_typeof(x) is distinct from 'object'
           or coalesce(x->>'pieza','') !~ '^[0-9]{2}$' then raise exception 'Pieza inválida'; end if;
        n := (x->>'pieza')::int;
        if not ((n / 10 between 1 and 4 and n % 10 between 1 and 8)
             or (n / 10 between 5 and 8 and n % 10 between 1 and 5)) then raise exception 'Pieza inválida'; end if;
        if x->>'cara' is not null and (x->>'cara') not in ('oclusal','mesial','distal','vestibular','lingual_palatino') then raise exception 'Cara inválida'; end if;
        if x->>'estado' is null or (x->>'estado') not in ('hallazgo','a_realizar','realizado','ausente','corona','implante','endodoncia','extraccion_indicada') then raise exception 'Estado de pieza inválido'; end if;
    end loop;
    if exists (select 1 from jsonb_array_elements(p_piezas) pz(valor)
        group by (pz.valor->>'pieza')::smallint,pz.valor->>'cara' having count(*) > 1) then raise exception 'La misma pieza y cara están repetidas'; end if;
    select coalesce(jsonb_agg(jsonb_build_array((pz.valor->>'pieza')::smallint,pz.valor->>'cara',pz.valor->>'estado',pz.valor->>'detalle')
        order by (pz.valor->>'pieza')::smallint, pz.valor->>'cara' nulls first),'[]'::jsonb)
    into piezas from jsonb_array_elements(p_piezas) pz(valor);
    select huella into e.huella_anterior from public.hc_entradas where ficha_id = p_ficha_id order by id desc limit 1;
    e.huella_anterior := coalesce(e.huella_anterior,f.huella);
    e.cargada_por := p_actor; e.canal := p_canal; e.estado_inicial := 'borrador_ia';
    e.sesion := session_user; e.created_at := clock_timestamp();
    e.huella := public.hc_huella_entrada(e,e.huella_anterior,piezas);
    insert into public.hc_entradas(ficha_id,tipo,correccion,corrige_id,fecha_atencion,dentista_id,
        cargada_por,canal,estado_inicial,motivo,diagnostico,tratamiento,materiales,observaciones,
        proxima_indicacion,tratamiento_id,datos,turno_id,sesion,created_at,huella_anterior,huella)
    values (e.ficha_id,e.tipo,e.correccion,e.corrige_id,e.fecha_atencion,e.dentista_id,
        e.cargada_por,e.canal,e.estado_inicial,e.motivo,e.diagnostico,e.tratamiento,e.materiales,e.observaciones,
        e.proxima_indicacion,e.tratamiento_id,e.datos,e.turno_id,e.sesion,e.created_at,e.huella_anterior,e.huella)
    returning id into e.id;
    insert into public.hc_piezas(entrada_id,pieza,cara,estado,detalle)
    select e.id,(pz.valor->>'pieza')::smallint,pz.valor->>'cara',pz.valor->>'estado',pz.valor->>'detalle'
    from jsonb_array_elements(p_piezas) pz(valor);
    return jsonb_build_object('ok',true,'entrada_id',e.id,'huella',e.huella);
end $$;

create or replace function public.hc_firmar(p_actor bigint, p_entrada_id bigint) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare e public.hc_entradas; f public.hc_firmas; acceso jsonb;
begin
    if session_user = 'n8n_app' then raise exception 'No se puede firmar desde WhatsApp'; end if;
    select * into e from public.hc_entradas where id = p_entrada_id;
    if not found then return jsonb_build_object('ok',false,'error','No existe esa entrada'); end if;
    perform 1 from public.hc_fichas where id = e.ficha_id for update;
    acceso := public.hc_acceso(p_actor,'panel',e.ficha_id);
    if not (acceso->>'ok')::boolean then return acceso; end if;
    if not public.hc_vigente(e.id) then raise exception 'Esa entrada fue corregida o anulada'; end if;
    if exists (select 1 from public.hc_firmas where entrada_id = e.id) then raise exception 'Ya está firmada'; end if;
    if p_actor <> e.dentista_id then raise exception 'Firma quien atendió'; end if;
    f.entrada_id := e.id; f.firmada_por := p_actor; f.tipo_firma := 'panel_login';
    f.sesion := session_user; f.created_at := clock_timestamp();
    f.huella := public.hc_huella_firma(f,e.huella);
    insert into public.hc_firmas(entrada_id,firmada_por,tipo_firma,certificado,sesion,created_at,huella)
    values (f.entrada_id,f.firmada_por,f.tipo_firma,f.certificado,f.sesion,f.created_at,f.huella) returning id into f.id;
    return jsonb_build_object('ok',true,'firma_id',f.id);
end $$;

create or replace function public.hc_leer_ficha(p_actor bigint, p_canal text, p_ficha_id bigint, p_motivo text, p_limite int default 20) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare acceso jsonb; ficha jsonb; dp jsonb; ant jsonb; entradas jsonb; odonto jsonb;
begin
    acceso := public.hc_acceso(p_actor,p_canal,p_ficha_id);
    if not (acceso->>'ok')::boolean then return acceso; end if;
    if p_ficha_id is null then return jsonb_build_object('ok',false,'error','No existe esa ficha'); end if;
    p_limite := greatest(1,least(100,coalesce(p_limite,20)));
    select to_jsonb(f) into ficha from public.hc_fichas f where id = p_ficha_id;
    select to_jsonb(e) into dp from public.hc_entradas e where e.ficha_id = p_ficha_id
        and e.tipo = 'datos_paciente' and public.hc_vigente(e.id) order by e.fecha_atencion desc,e.id desc limit 1;
    select to_jsonb(e) into ant from public.hc_entradas e where e.ficha_id = p_ficha_id
        and e.tipo = 'antecedentes' and public.hc_vigente(e.id) order by e.fecha_atencion desc,e.id desc limit 1;
    select coalesce(jsonb_agg(c.obj order by c.fecha_atencion desc,c.id desc),'[]'::jsonb) into entradas
    from (select e.id,e.fecha_atencion,to_jsonb(e) || jsonb_build_object('estado',
        case when e.estado_inicial = 'firmada' or exists (select 1 from public.hc_firmas f where f.entrada_id = e.id)
            then 'firmada' else 'borrador_ia' end) as obj
        from public.hc_entradas e where e.ficha_id = p_ficha_id
        and e.tipo not in ('datos_paciente','antecedentes') and public.hc_vigente(e.id)
        order by e.fecha_atencion desc,e.id desc limit p_limite) c;
    select coalesce(jsonb_agg(to_jsonb(o) order by o.pieza,o.cara nulls first),'[]'::jsonb) into odonto
        from public.hc_odontograma o where o.ficha_id = p_ficha_id;
    insert into public.hc_lecturas(ficha_id,actor_id,accion,canal,detalle) values(p_ficha_id,p_actor,'lectura',p_canal,p_motivo);
    return jsonb_build_object('ok',true,'ficha',ficha,'datos_paciente',dp,'antecedentes',ant,'entradas',entradas,'odontograma',odonto);
end $$;

create or replace function public.hc_exportar_ficha(p_actor bigint, p_canal text, p_ficha_id bigint) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare acceso jsonb; resultado jsonb;
begin
    acceso := public.hc_acceso(p_actor,p_canal,p_ficha_id);
    if not (acceso->>'ok')::boolean then return acceso; end if;
    if p_ficha_id is null then return jsonb_build_object('ok',false,'error','No existe esa ficha'); end if;
    select jsonb_build_object('ok',true,'ficha',to_jsonb(f),
        'entradas',coalesce((select jsonb_agg(to_jsonb(e) || jsonb_build_object('vigente',public.hc_vigente(e.id)) order by e.id)
            from public.hc_entradas e where e.ficha_id = f.id),'[]'::jsonb),
        'piezas',coalesce((select jsonb_agg(to_jsonb(p) order by p.id) from public.hc_piezas p
            join public.hc_entradas e on e.id = p.entrada_id where e.ficha_id = f.id),'[]'::jsonb),
        'firmas',coalesce((select jsonb_agg(to_jsonb(s) order by s.id) from public.hc_firmas s
            join public.hc_entradas e on e.id = s.entrada_id where e.ficha_id = f.id),'[]'::jsonb))
    into resultado from public.hc_fichas f where f.id = p_ficha_id;
    insert into public.hc_lecturas(ficha_id,actor_id,accion,canal,detalle) values(p_ficha_id,p_actor,'exportacion',p_canal,'Exportación completa');
    return resultado;
end $$;

create or replace function public.hc_verificar_cadena(p_ficha_id bigint) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
    f public.hc_fichas; e public.hc_entradas; s public.hc_firmas;
    anterior text; calculada text; rota text; n bigint := 0;
begin
    -- La traba compartida impide nuevas entradas y firmas mientras se verifica.
    select * into f from public.hc_fichas where id = p_ficha_id for share;
    if not found then return jsonb_build_object('ok',false,'primera_rota','ficha','entradas',0,'huella_final',null); end if;
    anterior := public.hc_huella_ficha(f);
    if anterior is distinct from f.huella then rota := 'ficha'; end if;
    for e in select * from public.hc_entradas where ficha_id = p_ficha_id order by id loop
        n := n + 1;
        calculada := public.hc_huella_entrada(e,anterior,public.hc_lista_piezas(e.id));
        if rota is null and (e.huella_anterior is distinct from anterior or e.huella is distinct from calculada) then rota := 'entrada ' || e.id; end if;
        anterior := calculada;
    end loop;
    -- Si una entrada está alterada, ya quedó señalada antes de revisar firmas.
    for s in select sig.* from public.hc_firmas sig join public.hc_entradas ent on ent.id = sig.entrada_id
        where ent.ficha_id = p_ficha_id order by sig.id loop
        select * into e from public.hc_entradas where id = s.entrada_id;
        calculada := public.hc_huella_firma(s,e.huella);
        if rota is null and s.huella is distinct from calculada then rota := 'firma ' || s.id; end if;
    end loop;
    return jsonb_build_object('ok',rota is null,'primera_rota',rota,'entradas',n,'huella_final',anterior);
end $$;

-- Dueño y permisos de TODAS las funciones hc_*; no se tocan funciones previas.
do $$
declare f record;
begin
    for f in select p.oid::regprocedure as firma from pg_proc p join pg_namespace n on n.oid = p.pronamespace
        where n.nspname = 'public' and left(p.proname,3) = 'hc_' loop
        execute format('alter function %s owner to postgres',f.firma);
        execute format('revoke all on function %s from public, anon, authenticated, n8n_app',f.firma);
        if exists (select 1 from pg_roles where rolname = 'claude_pruebas')
           and f.firma::oid not in (select p.oid from pg_proc p join pg_namespace n on n.oid = p.pronamespace
               where n.nspname = 'public' and p.proname in ('hc_buscar_paciente','hc_crear_ficha',
                   'hc_agregar_entrada','hc_leer_ficha','hc_exportar_ficha','hc_verificar_cadena','hc_firmar')) then
            execute format('revoke all on function %s from claude_pruebas',f.firma);
        end if;
    end loop;
end $$;
grant execute on function public.hc_buscar_paciente(bigint,text,text),
    public.hc_crear_ficha(bigint,text,jsonb),
    public.hc_agregar_entrada(bigint,text,bigint,jsonb,jsonb),
    public.hc_leer_ficha(bigint,text,bigint,text,int),
    public.hc_exportar_ficha(bigint,text,bigint),
    public.hc_verificar_cadena(bigint) to n8n_app;

-- Revoca también privilegios recibidos por ALTER DEFAULT PRIVILEGES.
do $$
declare o record; rol text;
begin
    foreach rol in array array['public','anon','authenticated','n8n_app','claude_pruebas'] loop
        if rol <> 'public' and not exists (select 1 from pg_roles where rolname = rol) then continue; end if;
        for o in select c.relname,c.relkind from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and left(c.relname,3) = 'hc_' and c.relkind in ('r','v','S') loop
            execute format('revoke all on %s public.%I from %s',
                case when o.relkind = 'S' then 'sequence' else 'table' end,o.relname,
                case when rol = 'public' then 'PUBLIC' else quote_ident(rol) end);
        end loop;
    end loop;
    for o in select tablename from pg_tables where schemaname = 'public' and left(tablename,3) = 'hc_' loop
        execute format('alter table public.%I enable row level security',o.tablename);
    end loop;
end $$;

-- Matriz efectiva: comprueba herencia, no solo GRANT directos.
do $$
declare r record; o record; p text; esperado boolean;
begin
    for r in select rolname from pg_roles where rolname in ('anon','authenticated','n8n_app','claude_pruebas') loop
        for o in select c.oid,c.relname,c.relkind from pg_class c join pg_namespace n on n.oid = c.relnamespace
            where n.nspname = 'public' and left(c.relname,3) = 'hc_' and c.relkind in ('r','v','S') loop
            if o.relkind = 'S' then
                if has_sequence_privilege(r.rolname,o.oid,'USAGE,SELECT,UPDATE') then
                    raise exception 'Permisos inesperados: % sobre %',r.rolname,o.relname;
                end if;
            else
                foreach p in array array['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER','MAINTAIN'] loop
                    if has_table_privilege(r.rolname,o.oid,p) then
                        raise exception 'Permisos inesperados: % % sobre %',r.rolname,p,o.relname;
                    end if;
                end loop;
                if has_any_column_privilege(r.rolname,o.oid,'SELECT,INSERT,UPDATE,REFERENCES') then
                    raise exception 'Permisos de columna inesperados: % sobre %',r.rolname,o.relname;
                end if;
            end if;
        end loop;
        for o in select pr.oid,pr.proname from pg_proc pr join pg_namespace n on n.oid = pr.pronamespace
            where n.nspname = 'public' and left(pr.proname,3) = 'hc_' loop
            -- Claude puede tener las siete públicas concedidas por su instalación.
            if r.rolname = 'claude_pruebas' and o.proname in ('hc_buscar_paciente','hc_crear_ficha',
                'hc_agregar_entrada','hc_leer_ficha','hc_exportar_ficha','hc_verificar_cadena','hc_firmar') then continue; end if;
            esperado := r.rolname = 'n8n_app' and o.proname in ('hc_buscar_paciente','hc_crear_ficha',
                'hc_agregar_entrada','hc_leer_ficha','hc_exportar_ficha','hc_verificar_cadena');
            if has_function_privilege(r.rolname,o.oid,'EXECUTE') <> esperado then
                raise exception 'EXECUTE inesperado: % sobre %',r.rolname,o.proname;
            end if;
        end loop;
    end loop;
end $$;


-- -- Matriz hc_*: tablas/vista/secuencias deben dar false; funciones: solo
-- -- las seis públicas para n8n_app y las siete para claude_pruebas en pruebas.
-- with roles as (
--     select rolname from pg_roles
--     where rolname in ('anon','authenticated','n8n_app','claude_pruebas')
-- ), objetos as (
--     select c.oid,c.relname,c.relkind from pg_class c
--     join pg_namespace n on n.oid = c.relnamespace
--     where n.nspname = 'public' and left(c.relname,3) = 'hc_' and c.relkind in ('r','v','S')
-- )
-- select r.rolname as rol, o.relname as objeto,
--     case when o.relkind = 'S' then 'secuencia' else 'tabla/vista' end as tipo,
--     case when o.relkind = 'S' then has_sequence_privilege(r.rolname,o.oid,'USAGE,SELECT,UPDATE')
--     else has_table_privilege(r.rolname,o.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER,MAINTAIN')
--       or has_any_column_privilege(r.rolname,o.oid,'SELECT,INSERT,UPDATE,REFERENCES') end as tiene_permiso
-- from roles r cross join objetos o
-- union all
-- select r.rolname,p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')',
--     'función EXECUTE',has_function_privilege(r.rolname,p.oid,'EXECUTE')
-- from roles r cross join pg_proc p join pg_namespace n on n.oid = p.pronamespace
-- where n.nspname = 'public' and left(p.proname,3) = 'hc_'
-- order by 1,3,2;

-- Vaciar antes de datos reales: correr UNA vez, a mano (decisión 18 del plan E1).
-- begin;
-- alter table public.hc_lecturas disable trigger user;
-- alter table public.hc_firmas disable trigger user;
-- alter table public.hc_piezas disable trigger user;
-- alter table public.hc_entradas disable trigger user;
-- alter table public.hc_fichas disable trigger user;
-- truncate public.hc_lecturas, public.hc_firmas, public.hc_piezas,
--          public.hc_entradas, public.hc_fichas restart identity;
-- alter table public.hc_lecturas enable trigger user;
-- alter table public.hc_firmas enable trigger user;
-- alter table public.hc_piezas enable trigger user;
-- alter table public.hc_entradas enable trigger user;
-- alter table public.hc_fichas enable trigger user;
-- commit;

commit;

-- =============================================================================
-- Verificación (correr después; el manual, paso 2.2, "Verificar")
-- =============================================================================
-- Tiene que dar 41 tablas, todas con rls = true (bajas_dentistas (0006) desde el 02/12; las 6 hc_* (0005); dentistas_tratamientos (0004) desde el 15/11; las 3 de recordatorios desde el 16/10; precios_tratamientos y horarios_atencion desde el 18/10; las 3 de versión de la parte 8 desde el 25/10; precios_ajustes desde el 12/11; las 4 de obra social y asignación (0002) y las 3 de recuperación (0003), sumadas al archivo el 12/11):
--   select tablename, rowsecurity as rls from pg_tables where schemaname = 'public' order by 1;
-- Tiene que dar anon/authenticated/public en false y n8n_app en true:
--   select has_function_privilege('anon', 'public.registrar_evento_turno()', 'EXECUTE') as anon,
--          has_function_privilege('authenticated', 'public.registrar_evento_turno()', 'EXECUTE') as authenticated,
--          has_function_privilege('public', 'public.registrar_evento_turno()', 'EXECUTE') as public,
--          has_function_privilege('n8n_app', 'public.registrar_evento_turno()', 'EXECUTE') as n8n_app;

-- Permisos de n8n_app sobre las tablas de versión (parte 8). Las tres filas deben dar: puede_select = true; el resto = false.
-- select tabla,
--        has_table_privilege('n8n_app', tabla, 'SELECT') as puede_select,
--        has_table_privilege('n8n_app', tabla, 'INSERT') as puede_insert,
--        has_table_privilege('n8n_app', tabla, 'UPDATE') as puede_update,
--        has_table_privilege('n8n_app', tabla, 'DELETE') as puede_delete
-- from (values ('public.esquema_migraciones'), ('public.sistema_versiones'),
--              ('public.sistema_versiones_pasos')) as tablas(tabla);

-- -- Matriz hc_*: tablas/vista/secuencias deben dar false; funciones: solo
-- -- las seis públicas para n8n_app y las siete para claude_pruebas en pruebas.
-- with roles as (
--     select rolname from pg_roles
--     where rolname in ('anon','authenticated','n8n_app','claude_pruebas')
-- ), objetos as (
--     select c.oid,c.relname,c.relkind from pg_class c
--     join pg_namespace n on n.oid = c.relnamespace
--     where n.nspname = 'public' and left(c.relname,3) = 'hc_' and c.relkind in ('r','v','S')
-- )
-- select r.rolname as rol, o.relname as objeto,
--     case when o.relkind = 'S' then 'secuencia' else 'tabla/vista' end as tipo,
--     case when o.relkind = 'S' then has_sequence_privilege(r.rolname,o.oid,'USAGE,SELECT,UPDATE')
--     else has_table_privilege(r.rolname,o.oid,'SELECT,INSERT,UPDATE,DELETE,TRUNCATE,REFERENCES,TRIGGER,MAINTAIN')
--       or has_any_column_privilege(r.rolname,o.oid,'SELECT,INSERT,UPDATE,REFERENCES') end as tiene_permiso
-- from roles r cross join objetos o
-- union all
-- select r.rolname,p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')',
--     'función EXECUTE',has_function_privilege(r.rolname,p.oid,'EXECUTE')
-- from roles r cross join pg_proc p join pg_namespace n on n.oid = p.pronamespace
-- where n.nspname = 'public' and left(p.proname,3) = 'hc_'
-- order by 1,3,2;
