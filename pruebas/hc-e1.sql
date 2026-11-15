-- Historias clínicas E1, parte A. Ejecutar como dueño, antes de B.
-- No se aplica la migración aquí. Requiere 0005 instalada y HC sin fichas.
-- Datos obviamente falsos; los actores existentes se eligen solo por rol.
-- Cada caso revierte su preparación; al final se revierte toda la tanda.
-- Las secuencias pueden dejar huecos (nextval no se revierte en PostgreSQL).
begin;

create temporary table hc_actores on commit drop as
select (select id from public.clientes where rol = 'dentista' order by id limit 1) as a,
       (select id from public.clientes where rol = 'dentista' order by id offset 1 limit 1) as b,
       (select id from public.clientes where rol = 'cliente' order by id limit 1) as paciente;
do $$
begin
    if exists (select 1 from pg_temp.hc_actores where a is null or b is null) then
        raise exception 'Se necesitan al menos dos dentistas en clientes; se corta sin correr casos';
    end if;
    if exists (select 1 from pg_temp.hc_actores where paciente is null) then
        raise exception 'Se necesita un paciente con rol cliente; se corta sin correr casos';
    end if;
    if exists (select 1 from public.hc_fichas) then
        raise exception 'La parte A requiere historias sin fichas: correr A antes de B';
    end if;
    update public.hc_ajustes set modelo_acceso = 'compartida' where id = 1;
end $$;

-- Comprueba SQLSTATE y mensaje exactos; un éxito inesperado también falla.
create function pg_temp.hc_error(p_sql text, p_estado text, p_mensaje text, p_caso int) returns void
language plpgsql as $$
declare estado text; mensaje text;
begin
    begin
        execute p_sql;
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
    end;
    if estado is distinct from p_estado or mensaje is distinct from p_mensaje then
        raise exception 'FALLÓ caso %: esperado % / %, recibido % / %',
            p_caso,p_estado,p_mensaje,coalesce(estado,'éxito'),coalesce(mensaje,'sin error');
    end if;
end $$;
create function pg_temp.hc_exigir(p_condicion boolean, p_detalle text) returns void
language plpgsql as $$
begin
    if p_condicion is distinct from true then raise exception '%',p_detalle; end if;
end $$;
create function pg_temp.hc_datos(p_documento text) returns jsonb
language sql as $$
    select jsonb_build_object('documento_tipo','otro','documento_numero',p_documento,
        'nombre_completo','Paciente Falso E1',
        'fecha_nacimiento',to_char((now() at time zone a.zona_horaria)::date - interval '30 years','YYYY-MM-DD'))
    from public.hc_ajustes a where a.id = 1
$$;
create function pg_temp.hc_fixture() returns jsonb
language plpgsql as $$
declare a bigint; b bigint; paciente bigint; f bigint; f2 bigint; e1 bigint; e2 bigint; firma bigint; r jsonb;
begin
    select x.a,x.b,x.paciente into a,b,paciente from pg_temp.hc_actores x;
    r := public.hc_crear_ficha(a,'panel',pg_temp.hc_datos('FALSOHC10001'));
    perform pg_temp.hc_exigir((r->>'ok')::boolean,'Falló la preparación de ficha');
    f := (r->>'ficha_id')::bigint;
    r := public.hc_crear_ficha(a,'panel',pg_temp.hc_datos('FALSOHC10002'));
    perform pg_temp.hc_exigir((r->>'ok')::boolean,'Falló la preparación de segunda ficha');
    f2 := (r->>'ficha_id')::bigint;
    r := public.hc_agregar_entrada(a,'whatsapp',f,
        '{"tipo":"consulta","motivo":"Control falso","diagnostico":"Diagnóstico falso uno"}',
        '[{"pieza":16,"cara":"oclusal","estado":"a_realizar"},{"pieza":55,"estado":"hallazgo"}]');
    perform pg_temp.hc_exigir((r->>'ok')::boolean,'Falló la preparación de primera entrada');
    e1 := (r->>'entrada_id')::bigint;
    r := public.hc_agregar_entrada(a,'whatsapp',f,
        '{"tipo":"consulta","motivo":"Seguimiento falso","diagnostico":"Diagnóstico falso dos"}',
        '[{"pieza":16,"cara":"oclusal","estado":"realizado"}]');
    perform pg_temp.hc_exigir((r->>'ok')::boolean,'Falló la preparación de segunda entrada');
    e2 := (r->>'entrada_id')::bigint;
    r := public.hc_firmar(a,e1);
    perform pg_temp.hc_exigir((r->>'ok')::boolean,'Falló la preparación de firma');
    firma := (r->>'firma_id')::bigint;
    perform public.hc_leer_ficha(a,'panel',f,'Preparación falsa');
    return jsonb_build_object('a',a,'b',b,'paciente',paciente,'f',f,'f2',f2,'e1',e1,'e2',e2,'firma',firma);
end $$;

-- A1. UPDATE y DELETE de las cinco tablas protegidas.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        foreach t in array array['hc_fichas','hc_entradas','hc_piezas','hc_firmas','hc_lecturas'] loop
            -- Todas tienen al menos una fila de la preparación.
            foreach op in array array['update','delete'] loop
                -- No actualizar la identity ALWAYS: fallaría antes de llegar al trigger.
                q := case when op = 'update' then format('update public.%I set %I = %I',t,
                    case t when 'hc_fichas' then 'nombre_completo' when 'hc_entradas' then 'motivo'
                        when 'hc_firmas' then 'certificado' else 'detalle' end,
                    case t when 'hc_fichas' then 'nombre_completo' when 'hc_entradas' then 'motivo'
                        when 'hc_firmas' then 'certificado' else 'detalle' end)
                    else format('delete from public.%I',t) end;
                perform pg_temp.hc_error(q,'P0001',
                    'Las historias clínicas no se modifican ni se borran: corregí con una entrada nueva',1);
            end loop;
        end loop;
        raise exception using errcode = 'ZHC01', message = 'Caso 1 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 1 OK' then
            raise exception 'FALLÓ caso 1: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A2. TRUNCATE conjunto: error del trigger y no de las FK.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        perform pg_temp.hc_error(
            'truncate public.hc_lecturas, public.hc_firmas, public.hc_piezas, public.hc_entradas, public.hc_fichas',
            'P0001','Las historias clínicas no se modifican ni se borran: corregí con una entrada nueva',2);
        raise exception using errcode = 'ZHC01', message = 'Caso 2 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 2 OK' then
            raise exception 'FALLÓ caso 2: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A3. Alterar diagnóstico de la segunda entrada rompe la cadena.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        alter table public.hc_entradas disable trigger hc_inmutable;
        update public.hc_entradas set diagnostico = 'Diagnóstico adulterado falso' where id = e2;
        alter table public.hc_entradas enable trigger hc_inmutable;
        r := public.hc_verificar_cadena(f);
        perform pg_temp.hc_exigir(r->>'ok' = 'false' and r->>'primera_rota' = 'entrada ' || e2,'No detectó la segunda entrada adulterada');
        raise exception using errcode = 'ZHC01', message = 'Caso 3 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 3 OK' then
            raise exception 'FALLÓ caso 3: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A4. Alterar pieza y firma: localizar cada rotura.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        begin
            alter table public.hc_piezas disable trigger hc_inmutable;
            update public.hc_piezas set detalle = 'Pieza adulterada falsa' where entrada_id = e2;
            alter table public.hc_piezas enable trigger hc_inmutable;
            r := public.hc_verificar_cadena(f);
            perform pg_temp.hc_exigir(r->>'ok' = 'false' and r->>'primera_rota' = 'entrada ' || e2,'No detectó la pieza adulterada');
            raise exception using errcode = 'ZHC02',message = 'Pieza comprobada';
        exception when sqlstate 'ZHC02' then
            if sqlerrm <> 'Pieza comprobada' then raise; end if;
        end;
        -- La subtransacción anterior restaura la pieza y sus triggers.
        alter table public.hc_firmas disable trigger hc_inmutable;
        update public.hc_firmas set tipo_firma = 'certificado' where id = (c->>'firma')::bigint;
        alter table public.hc_firmas enable trigger hc_inmutable;
        r := public.hc_verificar_cadena(f);
        perform pg_temp.hc_exigir(r->>'ok' = 'false' and r->>'primera_rota' = 'firma ' || (c->>'firma'),'No detectó la firma adulterada');
        raise exception using errcode = 'ZHC01', message = 'Caso 4 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 4 OK' then
            raise exception 'FALLÓ caso 4: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A5. La huella no depende de la zona de sesión.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        set local timezone = 'America/New_York';
        r := public.hc_verificar_cadena(f);
        perform pg_temp.hc_exigir(r->>'ok' = 'true' and r->'primera_rota' = 'null'::jsonb
            and (r->>'entradas')::int = 2,'La zona de sesión alteró la cadena');
        raise exception using errcode = 'ZHC01', message = 'Caso 5 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 5 OK' then
            raise exception 'FALLÓ caso 5: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A6. Modelo independiente: aislamiento, auditoría y mismo documento por dentista.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        select x.a,x.b,x.paciente into a,b,paciente from pg_temp.hc_actores x;
        update public.hc_ajustes set modelo_acceso = 'independiente' where id = 1;
        r := public.hc_crear_ficha(a,'panel',pg_temp.hc_datos('FALSOHC20001'));
        perform pg_temp.hc_exigir(r->>'ok' = 'true','A no creó la ficha');
        f := (r->>'ficha_id')::bigint;
        select count(*) into n from public.hc_lecturas;
        r := public.hc_leer_ficha(b,'panel',f,'Intento falso B');
        perform pg_temp.hc_exigir(r->>'ok' = 'false' and r->>'error' = 'No tenés acceso a esta ficha','B vio la ficha de A');
        perform pg_temp.hc_exigir((select count(*) = n + 1 from public.hc_lecturas),'No registró el rechazo');
        perform pg_temp.hc_exigir(exists(select 1 from public.hc_lecturas where ficha_id = f
            and actor_id = b and accion = 'denegada' and canal = 'panel'),'Rechazo sin actor/canal/ficha');
        r := public.hc_buscar_paciente(b,'panel','FALSOHC20001');
        perform pg_temp.hc_exigir(r->>'ok' = 'true' and r->'candidatos' = '[]'::jsonb,'B encontró ficha ajena');
        r := public.hc_crear_ficha(b,'panel',pg_temp.hc_datos('FALSOHC20001'));
        perform pg_temp.hc_exigir(r->>'ok' = 'true' and (r->>'ficha_id')::bigint <> f,'B no pudo crear su propia ficha');
        perform pg_temp.hc_exigir((select dentista_titular_id = b from public.hc_fichas
            where id = (r->>'ficha_id')::bigint),'Titular incorrecto');
        raise exception using errcode = 'ZHC01', message = 'Caso 6 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 6 OK' then
            raise exception 'FALLÓ caso 6: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A7. No cambiar modelo con fichas cargadas.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        perform pg_temp.hc_error($sql$update public.hc_ajustes set modelo_acceso = 'independiente' where id = 1$sql$,
            'P0001','No se puede cambiar el modelo de acceso con fichas cargadas',7);
        raise exception using errcode = 'ZHC01', message = 'Caso 7 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 7 OK' then
            raise exception 'FALLÓ caso 7: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A8. Odontograma: primera y última atención; temporal 55.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        r := public.hc_leer_ficha(a,'panel',f,'Revisar odontograma falso');
        perform pg_temp.hc_exigir(jsonb_array_length(r->'odontograma') = 2,'Cantidad de piezas incorrecta');
        perform pg_temp.hc_exigir(exists(select 1 from jsonb_array_elements(r->'odontograma') x
            where x->>'pieza' = '16' and x->>'cara' = 'oclusal' and x->>'estado_inicial' = 'a_realizar'
            and x->>'estado_actual' = 'realizado' and (x->>'entrada_inicial_id')::bigint = e1
            and (x->>'entrada_actual_id')::bigint = e2),'Estado inicial/actual de 16 incorrecto');
        perform pg_temp.hc_exigir(exists(select 1 from jsonb_array_elements(r->'odontograma') x
            where x->>'pieza' = '55' and x->>'estado_inicial' = 'hallazgo' and x->>'estado_actual' = 'hallazgo'),'No conserva 55');
        raise exception using errcode = 'ZHC01', message = 'Caso 8 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 8 OK' then
            raise exception 'FALLÓ caso 8: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A9. FDI y repetición de pieza/cara, incluida cara nula.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        foreach n in array array[19,56] loop
            q := format('select public.hc_agregar_entrada(%s,%L,%s,%L::jsonb,%L::jsonb)',a,'panel',f,
                '{"tipo":"hallazgo"}',jsonb_build_array(jsonb_build_object('pieza',n,'estado','hallazgo')));
            perform pg_temp.hc_error(q,'P0001','Pieza inválida',9);
        end loop;
        r := public.hc_agregar_entrada(a,'panel',f,'{"tipo":"hallazgo"}','[{"pieza":85,"estado":"hallazgo"}]');
        perform pg_temp.hc_exigir(r->>'ok' = 'true','Rechazó la pieza 85');
        foreach t in array array['oclusal',null::text] loop
            v := jsonb_build_object('pieza',16,'cara',t,'estado','hallazgo');
            q := format('select public.hc_agregar_entrada(%s,%L,%s,%L::jsonb,%L::jsonb)',a,'panel',f,
                '{"tipo":"hallazgo"}',jsonb_build_array(v,v));
            perform pg_temp.hc_error(q,'P0001','La misma pieza y cara están repetidas',9);
        end loop;
        raise exception using errcode = 'ZHC01', message = 'Caso 9 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 9 OK' then
            raise exception 'FALLÓ caso 9: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A10. Reemplazo, anulación, lectura vigente y exportación completa.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        r := public.hc_agregar_entrada(a,'panel',f,jsonb_build_object('tipo','consulta','correccion','reemplaza',
            'corrige_id',e2,'motivo','Reemplazo falso'),'[]');
        perform pg_temp.hc_exigir(r->>'ok' = 'true','Falló reemplazo'); k := (r->>'entrada_id')::bigint;
        r := public.hc_agregar_entrada(a,'panel',f,jsonb_build_object('tipo','consulta','correccion','anula',
            'corrige_id',e1,'observaciones','Anulación falsa'),'[]');
        perform pg_temp.hc_exigir(r->>'ok' = 'true','Falló anulación');
        r := public.hc_leer_ficha(a,'panel',f,'Vigencia falsa');
        perform pg_temp.hc_exigir(jsonb_array_length(r->'entradas') = 1
            and (r->'entradas'->0->>'id')::bigint = k,'Leer no filtró corregidas/anulaciones');
        r := public.hc_exportar_ficha(a,'panel',f);
        perform pg_temp.hc_exigir(jsonb_array_length(r->'entradas') = 4,'Exportar perdió entradas');
        perform pg_temp.hc_exigir((select count(*) = 1 from jsonb_array_elements(r->'entradas') x
            where (x->>'vigente')::boolean),'Exportar no informa vigencia');
        q := format('select public.hc_agregar_entrada(%s,%L,%s,%L::jsonb,%L::jsonb)',a,'panel',f,
            jsonb_build_object('tipo','consulta','correccion','reemplaza','corrige_id',e2,'motivo','Falso'),'[]');
        perform pg_temp.hc_error(q,'P0001','Esa entrada fue corregida o anulada',10);
        q := format('select public.hc_agregar_entrada(%s,%L,%s,%L::jsonb,%L::jsonb)',a,'panel',f,
            jsonb_build_object('tipo','plan','correccion','reemplaza','corrige_id',k,'tratamiento','Falso'),'[]');
        perform pg_temp.hc_error(q,'P0001','La corrección debe conservar el tipo de entrada',10);
        raise exception using errcode = 'ZHC01', message = 'Caso 10 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 10 OK' then
            raise exception 'FALLÓ caso 10: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A11. No corregir una entrada de otra ficha.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        q := format('select public.hc_agregar_entrada(%s,%L,%s,%L::jsonb,%L::jsonb)',a,'panel',f2,
            jsonb_build_object('tipo','consulta','correccion','reemplaza','corrige_id',e2,'motivo','Falso'),'[]');
        perform pg_temp.hc_error(q,'P0001','La entrada a corregir no pertenece a esta ficha',11);
        raise exception using errcode = 'ZHC01', message = 'Caso 11 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 11 OK' then
            raise exception 'FALLÓ caso 11: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A12. Documento repetido con puntos informa la ficha existente.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        q := format('select public.hc_crear_ficha(%s,%L,%L::jsonb)',a,'panel',pg_temp.hc_datos('F.A.L.S.O.H.C.1.0.0.0.1'));
        perform pg_temp.hc_error(q,'P0001',format('Ya existe una ficha con ese documento (ficha %s)',f),12);
        raise exception using errcode = 'ZHC01', message = 'Caso 12 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 12 OK' then
            raise exception 'FALLÓ caso 12: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A13. Menor: tutor ausente, vacío y completo.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        v := pg_temp.hc_datos('FALSOMENOR10001') || jsonb_build_object('fecha_nacimiento',
            (select to_char((now() at time zone zona_horaria)::date - interval '10 years','YYYY-MM-DD') from public.hc_ajustes where id = 1));
        q := format('select public.hc_crear_ficha(%s,%L,%L::jsonb)',a,'panel',v);
        perform pg_temp.hc_error(q,'P0001','Un menor necesita tutor con nombre, documento y vínculo',13);
        v := v || '{"datos_iniciales":{"tutor":{}}}'::jsonb;
        q := format('select public.hc_crear_ficha(%s,%L,%L::jsonb)',a,'panel',v);
        perform pg_temp.hc_error(q,'P0001','Un menor necesita tutor con nombre, documento y vínculo',13);
        v := v || '{"datos_iniciales":{"tutor":{"nombre":"Tutor Falso","documento":"FALSOTUTOR10001","vinculo":"Responsable de prueba"}}}'::jsonb;
        r := public.hc_crear_ficha(a,'panel',v);
        perform pg_temp.hc_exigir(r->>'ok' = 'true','Rechazó tutor completo');
        raise exception using errcode = 'ZHC01', message = 'Caso 13 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 13 OK' then
            raise exception 'FALLÓ caso 13: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A14. Actor paciente: rechazo sin excepción y auditado.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        select count(*) into n from public.hc_lecturas;
        r := public.hc_leer_ficha(paciente,'whatsapp',f,'Intento falso de paciente');
        perform pg_temp.hc_exigir(r->>'ok' = 'false' and r->>'error' = 'Ese usuario no es un dentista','Aceptó actor paciente');
        perform pg_temp.hc_exigir((select count(*) = n + 1 from public.hc_lecturas),'Perdió auditoría del rechazo');
        perform pg_temp.hc_exigir(exists(select 1 from public.hc_lecturas where actor_id = paciente
            and ficha_id = f and accion = 'denegada' and canal = 'whatsapp'),'Registro de rechazo incorrecto');
        raise exception using errcode = 'ZHC01', message = 'Caso 14 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 14 OK' then
            raise exception 'FALLÓ caso 14: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A15. Una lectura registrada por búsqueda, lectura, exportación y rechazo.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        select coalesce(max(id),0) into k from public.hc_lecturas;
        r := public.hc_buscar_paciente(a,'whatsapp','FALSOHC10001');
        perform pg_temp.hc_exigir(r->>'ok' = 'true' and jsonb_array_length(r->'candidatos') = 1,'Búsqueda incorrecta');
        r := public.hc_leer_ficha(a,'panel',f,'Motivo falso A15');
        perform pg_temp.hc_exigir(r->>'ok' = 'true','Lectura incorrecta');
        r := public.hc_exportar_ficha(a,'papel',f);
        perform pg_temp.hc_exigir(r->>'ok' = 'true','Exportación incorrecta');
        r := public.hc_leer_ficha(paciente,'panel',f,'Rechazo falso A15');
        perform pg_temp.hc_exigir(r->>'ok' = 'false','No rechazó al paciente');
        perform pg_temp.hc_exigir((select count(*) = 4 from public.hc_lecturas where id > k),'No dejó exactamente cuatro filas');
        perform pg_temp.hc_exigir((select count(*) = 1 from public.hc_lecturas where id > k
            and actor_id = a and accion = 'busqueda' and canal = 'whatsapp' and ficha_id is null and detalle = 'FALSOHC10001'),'Búsqueda mal registrada');
        perform pg_temp.hc_exigir((select count(*) = 1 from public.hc_lecturas where id > k
            and actor_id = a and accion = 'lectura' and canal = 'panel' and ficha_id = f and detalle = 'Motivo falso A15'),'Lectura mal registrada');
        perform pg_temp.hc_exigir((select count(*) = 1 from public.hc_lecturas where id > k
            and actor_id = a and accion = 'exportacion' and canal = 'papel' and ficha_id = f),'Exportación mal registrada');
        perform pg_temp.hc_exigir((select count(*) = 1 from public.hc_lecturas where id > k
            and actor_id = paciente and accion = 'denegada' and canal = 'panel' and ficha_id = f),'Rechazo mal registrado');
        raise exception using errcode = 'ZHC01', message = 'Caso 15 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 15 OK' then
            raise exception 'FALLÓ caso 15: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A16. Firma: quien atendió, duplicada y corregida.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        q := format('select public.hc_firmar(%s,%s)',b,e2);
        perform pg_temp.hc_error(q,'P0001','Firma quien atendió',16);
        r := public.hc_firmar(a,e2);
        perform pg_temp.hc_exigir(r->>'ok' = 'true','No firmó quien atendió');
        perform pg_temp.hc_exigir((select firmada_por = a and tipo_firma = 'panel_login' and certificado is null
            from public.hc_firmas where id = (r->>'firma_id')::bigint),'Datos de firma incorrectos');
        r := public.hc_leer_ficha(a,'panel',f,'Firma falsa');
        perform pg_temp.hc_exigir(exists(select 1 from jsonb_array_elements(r->'entradas') x
            where (x->>'id')::bigint = e2 and x->>'estado' = 'firmada'),'Leer no muestra firmada');
        q := format('select public.hc_firmar(%s,%s)',a,e2);
        perform pg_temp.hc_error(q,'P0001','Ya está firmada',16);
        r := public.hc_agregar_entrada(a,'panel',f,jsonb_build_object('tipo','consulta','correccion','reemplaza',
            'corrige_id',e1,'motivo','Corrección falsa'),'[]');
        perform pg_temp.hc_exigir(r->>'ok' = 'true','Falló preparación de corrección');
        q := format('select public.hc_firmar(%s,%s)',a,e1);
        perform pg_temp.hc_error(q,'P0001','Esa entrada fue corregida o anulada',16);
        raise exception using errcode = 'ZHC01', message = 'Caso 16 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 16 OK' then
            raise exception 'FALLÓ caso 16: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A17. Nacimiento futuro, nombre vacío y consentimiento incompleto.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        v := pg_temp.hc_datos('FALSOHC30001') || jsonb_build_object('fecha_nacimiento',
            (select to_char((now() at time zone zona_horaria)::date + 1,'YYYY-MM-DD') from public.hc_ajustes where id = 1));
        q := format('select public.hc_crear_ficha(%s,%L,%L::jsonb)',a,'panel',v);
        perform pg_temp.hc_error(q,'P0001','Fecha de nacimiento fuera de rango',17);
        v := pg_temp.hc_datos('FALSOHC30001') || '{"nombre_completo":"   "}'::jsonb;
        q := format('select public.hc_crear_ficha(%s,%L,%L::jsonb)',a,'panel',v);
        perform pg_temp.hc_error(q,'P0001','El nombre es obligatorio',17);
        q := format('select public.hc_agregar_entrada(%s,%L,%s,%L::jsonb,%L::jsonb)',a,'panel',f,
            '{"tipo":"consentimiento","datos":{"tratamiento_texto":"Tratamiento falso"}}','[]');
        perform pg_temp.hc_error(q,'P0001','El consentimiento necesita tratamiento_texto y aceptado booleano',17);
        raise exception using errcode = 'ZHC01', message = 'Caso 17 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 17 OK' then
            raise exception 'FALLÓ caso 17: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

-- A18. Límite nulo, cero y excesivo con más de cien entradas.
do $caso$
declare
    c jsonb; r jsonb; v jsonb; a bigint; b bigint; paciente bigint;
    f bigint; f2 bigint; e1 bigint; e2 bigint; k bigint; n bigint;
    t text; op text; q text; estado text; mensaje text; 
begin
    begin
        c := pg_temp.hc_fixture();
        a := (c->>'a')::bigint; b := (c->>'b')::bigint; paciente := (c->>'paciente')::bigint;
        f := (c->>'f')::bigint; f2 := (c->>'f2')::bigint;
        e1 := (c->>'e1')::bigint; e2 := (c->>'e2')::bigint;
        for n in 1..105 loop
            r := public.hc_agregar_entrada(a,'panel',f,jsonb_build_object('tipo','consulta','motivo','Consulta falsa ' || n),'[]');
            perform pg_temp.hc_exigir(r->>'ok' = 'true','Falló preparación de entradas para límite');
        end loop;
        r := public.hc_leer_ficha(a,'panel',f,'Límite nulo',null);
        perform pg_temp.hc_exigir(jsonb_array_length(r->'entradas') = 20,'Límite nulo distinto de 20');
        r := public.hc_leer_ficha(a,'panel',f,'Límite cero',0);
        perform pg_temp.hc_exigir(jsonb_array_length(r->'entradas') = 1,'Límite cero distinto de 1');
        r := public.hc_leer_ficha(a,'panel',f,'Límite excesivo',500);
        perform pg_temp.hc_exigir(jsonb_array_length(r->'entradas') = 100,'Límite 500 distinto de 100');
        raise exception using errcode = 'ZHC01', message = 'Caso 18 OK';
    exception when others then
        get stacked diagnostics estado = returned_sqlstate, mensaje = message_text;
        if estado <> 'ZHC01' or mensaje <> 'Caso 18 OK' then
            raise exception 'FALLÓ caso 18: SQLSTATE %, %',estado,mensaje;
        end if;
    end;
end $caso$;

select 'A: todo OK';
rollback;
