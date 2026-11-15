-- tipo: agrega
-- Historias clínicas E1. Requiere migraciones.hash_0005 en la misma sesión.
-- SHA-256 del archivo intacto con LF; ver migraciones/README.md.
begin;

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

-- Registro de la migración (mismo mecanismo que 0004).
do $$
declare
    hash_archivo text := current_setting('migraciones.hash_0005', true);
begin
    if hash_archivo is null or hash_archivo !~ '^[0-9a-f]{64}$' then
        raise exception 'Falta migraciones.hash_0005 con el SHA-256 real de 0005 (64 hex minúsculas)';
    end if;
    if exists (
        select 1 from public.esquema_migraciones where numero = 5
          and (nombre <> '0005-historias-clinicas.sql' or hash <> hash_archivo)
    ) then
        raise exception '0005 ya está registrada con otro nombre o hash; no se modifica';
    end if;
    insert into public.esquema_migraciones (numero,nombre,hash)
    select 5,'0005-historias-clinicas.sql',hash_archivo
    where not exists (select 1 from public.esquema_migraciones where numero = 5);
end $$;

commit;
