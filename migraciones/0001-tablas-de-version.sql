-- tipo: agrega
-- Tablas de versión para bases existentes. Aplicar como dueño de la base.
-- Requiere migraciones.hash_0001 en la misma sesión; ver README.md.

begin;

create table if not exists public.esquema_migraciones (
    numero int primary key,
    nombre text not null,
    hash text not null,
    aplicada_en timestamptz not null default now()
);

create table if not exists public.sistema_versiones (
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
create unique index if not exists sistema_versiones_una_en_curso_uq
    on public.sistema_versiones ((true)) where resultado = 'en_curso';

create table if not exists public.sistema_versiones_pasos (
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

-- El aplicador calcula el SHA-256 de los bytes LF de este archivo y lo
-- pasa en migraciones.hash_0001, en la misma sesión (ver README.md).
-- No se incrusta el hash propio ni se modifica el archivo al aplicarlo.
do $$
declare
    hash_archivo text := current_setting('migraciones.hash_0001', true);
begin
    if hash_archivo is null or hash_archivo !~ '^[0-9a-f]{64}$' then
        raise exception 'Falta migraciones.hash_0001 con el SHA-256 real de 0001 (64 hex minúsculas)';
    end if;

    if exists (
        select 1 from public.esquema_migraciones
        where numero = 1
          and (nombre <> '0001-tablas-de-version.sql' or hash <> hash_archivo)
    ) then
        raise exception '0001 ya está registrada con otro nombre o hash; no se modifica';
    end if;

    insert into public.esquema_migraciones (numero, nombre, hash)
    select 1, '0001-tablas-de-version.sql', hash_archivo
    where not exists (
        select 1 from public.esquema_migraciones where numero = 1
    );
end $$;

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

commit;

-- Las tres filas deben dar: puede_select = true; el resto = false.
-- select tabla,
--        has_table_privilege('n8n_app', tabla, 'SELECT') as puede_select,
--        has_table_privilege('n8n_app', tabla, 'INSERT') as puede_insert,
--        has_table_privilege('n8n_app', tabla, 'UPDATE') as puede_update,
--        has_table_privilege('n8n_app', tabla, 'DELETE') as puede_delete
-- from (values ('public.esquema_migraciones'), ('public.sistema_versiones'),
--              ('public.sistema_versiones_pasos')) as tablas(tabla);
