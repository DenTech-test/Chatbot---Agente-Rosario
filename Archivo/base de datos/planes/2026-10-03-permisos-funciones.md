> **Tamaño:** L (cambio en la base) · **Construye:** Dueño (decisión 2) · **Etapa actual:** ✅ cerrado 2026-10-03
> - [x] 1 Planificar (OK Dueño 2026-10-03)
> - [x] 2 Construir (Dueño, SQL Editor) · [x] 3 Validar (vuelta 1) · [x] 4 Probar (inicio 03:52 UTC) · [x] 5 Monitorear
> - [ ] 6 Corregir (no hizo falta) · [x] 7 Cerrar y aprender
> **Workflows del encargo:** ninguno. **Base:** funciones `public.auditar_claude()`, `public.tope_claude()`, `public.registrar_evento_turno()` (ACL al planificar: `anon`, `authenticated`, `service_role`, `PUBLIC` y `postgres` con `EXECUTE`; 2026-10-03 03:30 UTC)

# Plan — Sacarles el permiso público a las funciones de trigger (tema 31)

## Contexto

El aviso de seguridad de Supabase (lints 0028 y 0029) marca tres funciones
`SECURITY DEFINER` que los roles `anon` (sin login) y `authenticated` pueden
ejecutar por la API (`/rest/v1/rpc/<función>`). Tema 31 de
`today's plan/hallazgos-documentacion.md`, encontrado en la revisión del
servidor del 03/10.

Verificado en la base (`pg_proc` + `pg_trigger`, 03/10):

| Función | Devuelve | Dueña | La usan los triggers de |
|---|---|---|---|
| `auditar_claude()` | `trigger` | `postgres` | `turnos`, `turnos_eventos`, `clientes`, `renegociaciones_activas`, `bloqueos_agenda`, `movimientos_stock`, `mensajes_historial`, `resumenes_conversaciones` |
| `tope_claude()` | `trigger` | `postgres` | las mismas 8 tablas (update y delete) |
| `registrar_evento_turno()` | `trigger` | `postgres` | `turnos` (`turnos_registrar_evento`, historial de turnos) |

## Alcance

- Entra: quitar `EXECUTE` a `anon`, `authenticated` y `PUBLIC` en esas tres
  funciones, dárselo explícito a `n8n_app` y `claude_pruebas`, y dejarlo como
  requisito del esquema base del manual de instalación.
- No entra: la extensión `unaccent` en `public` (aviso menor, mismo tema 31;
  moverla puede romper consultas que la llaman sin esquema), los índices del
  tema 32, ni cambiar los permisos por defecto de funciones futuras (eso se
  decide con el panel web, decisión 4).

## Decisiones (con el porqué)

### 1. Revocar al público y dárselo explícito a quien escribe; no `SECURITY INVOKER`
- Las tres escriben en tablas a las que el rol que dispara el trigger no tiene
  que poder escribir directo (`auditoria_claude`, `turnos_eventos`). Con
  `SECURITY INVOKER` la auditoría de `claude_pruebas` y el historial de turnos
  dejarían de funcionar.
- `anon` y `authenticated` heredan `EXECUTE` de `PUBLIC`, así que hay que
  revocarlo también ahí, o el aviso sigue.
- **Reemplaza una decisión anterior:** `historial-de-turnos.md`,
  `## Próximos pasos`, punto 1, devolvió `EXECUTE` a `PUBLIC` (21/09) por si
  Postgres revisara ese permiso al disparar el trigger, porque entonces cada
  turno del bot fallaría. Según la documentación de Postgres, solo se exige al
  crear el trigger (fuente en `permisos-funciones-base-proceso.md`). Para no
  depender de eso, este plan **le da `EXECUTE` explícito** a los dos roles
  que escriben en esas tablas: `n8n_app` (n8n) y `claude_pruebas` (`db.py`).
  Así, aunque Postgres lo revisara, nada se rompe. Ese punto del plan del
  historial queda con una nota que apunta acá.

### 2. Construye Dueño, no Codex
Solo la dueña de las funciones (`postgres`) puede cambiar sus permisos.
`claude_pruebas` (la única vía de escritura de Claude, `scripts/db.py`) no
puede, y Codex no tiene acceso a la base. Dueño lo corre en el editor SQL de
Supabase, que entra como `postgres`. Es una excepción al "Codex construye L"
por permisos, no un cambio del ciclo.

### 3. Riesgo real hoy: bajo; se arregla igual
Llamar a una función de trigger por la API ya da error ("trigger functions
can only be called as triggers"), y la clave `anon` no está publicada en
ningún lado. Se arregla ahora porque con el panel web la clave `anon` va a
estar en el navegador, y porque cada clínica nueva copia esta base: mejor que
el esquema base nazca sin el aviso.

### 4. Permisos por defecto de funciones nuevas: se deja para el panel web
Supabase les da `EXECUTE` a `anon` y `authenticated` a toda función nueva en
`public`. Cambiarlo ahora (`ALTER DEFAULT PRIVILEGES`) puede romper funciones
que el panel web sí necesite llamar. Se anota en `defensa-de-seguridad.md`
para decidirlo cuando se diseñe el panel.

## Encargo para el constructor

**Dónde:** Supabase → proyecto de la clínica → SQL Editor (entra como
`postgres`). **No tocar:** las funciones en sí, los triggers, el permiso de
`postgres` y de `service_role`.
**Terminó cuando:** la consulta de verificación de abajo da `false` en las
columnas `anon`, `authenticated` y `public`, y `true` en `n8n_app`,
`claude_pruebas` y `service_role`, para las tres funciones.

### Cambio 1 — permisos (una sola corrida, todo junto; primero los `grant`)

```sql
grant  execute on function public.auditar_claude()         to n8n_app, claude_pruebas;
grant  execute on function public.tope_claude()            to n8n_app, claude_pruebas;
grant  execute on function public.registrar_evento_turno() to n8n_app, claude_pruebas;
revoke execute on function public.auditar_claude()         from anon, authenticated, public;
revoke execute on function public.tope_claude()            from anon, authenticated, public;
revoke execute on function public.registrar_evento_turno() from anon, authenticated, public;
```

### Verificación inmediata (en el mismo editor)

```sql
select p.proname,
       has_function_privilege('anon',           p.oid, 'EXECUTE') as anon,
       has_function_privilege('authenticated',  p.oid, 'EXECUTE') as authenticated,
       has_function_privilege('public',         p.oid, 'EXECUTE') as public,
       has_function_privilege('n8n_app',        p.oid, 'EXECUTE') as n8n_app,
       has_function_privilege('claude_pruebas', p.oid, 'EXECUTE') as claude_pruebas,
       has_function_privilege('service_role',   p.oid, 'EXECUTE') as service_role
from pg_proc p join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'public'
  and p.proname in ('auditar_claude', 'tope_claude', 'registrar_evento_turno');
```

Esperado, en las tres filas: `anon`, `authenticated` y `public` en `false`;
`n8n_app`, `claude_pruebas` y `service_role` en `true`. Se usa
`has_function_privilege` y no el texto del ACL, porque un ACL vacío significa
"permisos por defecto" (que incluyen a `PUBLIC`) y se leería mal.

### Vuelta atrás (si algo de la etapa 4 falla)

```sql
grant execute on function public.auditar_claude()         to anon, authenticated, public;
grant execute on function public.tope_claude()            to anon, authenticated, public;
grant execute on function public.registrar_evento_turno() to anon, authenticated, public;
```

### Cambio 2 — esquema base (lo hace Claude, en el repo)

El esquema base (`config/esquema-base.sql`) todavía no existe: está repartido
entre planes. Por eso, en `today's plan/manual-instalacion.md`,
`## Parte 0 — Lo que tiene que existir antes de la primera instalación`, en la
pieza del esquema base, sumar como requisito: "las funciones de trigger
(`auditar_claude`, `tope_claude`, `registrar_evento_turno`) sin `EXECUTE`
para `anon`, `authenticated` ni `PUBLIC`, y con `EXECUTE` explícito para el
rol de n8n y el de pruebas", apuntando a este plan. Cuando se arme el archivo,
el bloque del cambio 1 va ahí tal cual. Además, la nota en
`historial-de-turnos.md` (decisión 1).

## Próximos pasos

1. ✅ Codex revisó el plan en solo lectura (03/10, 8 hallazgos, todos
   incorporados; ver `permisos-funciones-base-proceso.md`).
2. OK de Dueño → Dueño corre el cambio 1 y pega el resultado de la
   verificación inmediata.
3. Claude valida (etapa 3: verificación + avisos de Supabase) y prueba
   (etapa 4).
4. Claude hace el cambio 2 y cierra (etapa 7).

## Verificación

**Validar (sin ejecutar):**
- La consulta de verificación del encargo, corrida por Claude en lectura.
- `get_advisors` (security): para **cada una** de las tres funciones,
  desaparecen los lints 0028 (`anon`) y 0029 (`authenticated`). Anotar
  función por función.

**Criterio:** `modificado_por` vacío en los casos P2 y P4 es el bug conocido
(`historial-de-turnos.md`) y no hace fallar este plan.

**Casos de prueba:**

| # | Rol | Acción | Esperado | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| P1 | — | `POST /rest/v1/rpc/<función>` con la clave `anon` (la publicable del proyecto), una vez por cada una de las tres | Las tres rechazadas por permiso (`permission denied for function`), ya no "trigger functions can only be called as triggers" | Nada | Nuevo |
| P2 | paciente | A4 de `pruebas/casos.md` (agendar) → A8 (cancelar) | Igual que siempre | `turnos_eventos`: filas nuevas del turno (el trigger `registrar_evento_turno` sigue andando con `n8n_app`) | No romper |
| P3 | Claude | Limpieza de `pruebas/casos.md` con `db.py` (borra el turno de P2) | `db.py` borra sin error | `auditoria_claude`: fila nueva del borrado (`auditar_claude` y `tope_claude` siguen andando) | No romper |
| P4 | dentista | B2 (agendar a Juan) → **no cancelar todavía** | Igual que siempre; el aviso al paciente se guarda | `mensajes_historial` con el aviso; `turnos_eventos` con la fila del alta | No romper |
| P5 | Claude | Con el turno de P4 `confirmado`: `db.py sql "update turnos set estado = 'cancelado' where id = <id>"` | `db.py` actualiza sin error | `turnos_eventos`: fila nueva del cambio de estado (`registrar_evento_turno` disparado por `claude_pruebas`); `auditoria_claude`: fila del update. Después, limpieza (el evento queda en el calendario de pruebas, que es descartable) | No romper |

## Resultado (2026-10-03)

**Validar:** `has_function_privilege` en las tres funciones: `anon`,
`authenticated` y `public` en `false`; `n8n_app`, `claude_pruebas` y
`service_role` en `true`. `get_advisors` (security): desaparecieron los lints
0028 y 0029 de `auditar_claude`, `tope_claude` y `registrar_evento_turno`;
queda solo `unaccent` en `public` (fuera de alcance).

| # | Resultado | Detalle |
|---|---|---|
| P1 | ✅ | Las tres por RPC con la clave `anon`: `PGRST202` "Could not find the function … in the schema cache". PostgREST ya no se las muestra a `anon` (más cerrado que el "permission denied" esperado) |
| P2 | ✅ | Paciente: turno 133 con Dentista A, agendado y cancelado por el bot. `turnos_eventos` 187 (`creado`) y 188 (`cambio_estado`), escritos con `n8n_app` |
| P3 | ✅ | `db.py` borró el turno 133; `auditoria_claude` 971 |
| P4 | ✅ | Dentista: turno 134 a Juan; aviso al paciente en `mensajes_historial` 2400 con la fecha legible; `turnos_eventos` 189 |
| P5 | ✅ | `db.py` pasó el 134 a `cancelado`: `turnos_eventos` 190 (`cambio_estado`) y `auditoria_claude` 972-973 |

**Monitorear:** sin ejecuciones en error en n8n desde las 03:52 UTC. Base
limpia al terminar (0 turnos y 0 renegociaciones de los contactos de prueba).

**Cerrar:** cambio 2 hecho (`manual-instalacion.md`, pieza 0.1); nota en
`historial-de-turnos.md`, punto 1 de `## Próximos pasos`; decisión 4 anotada
en `defensa-de-seguridad.md`; patrón 29 en `auditoria nocturna/patrones.md`;
tema 31 ✅ en `hallazgos-documentacion.md`. Sin workflows tocados: no hay notas
de `nodos/` ni filas del `node-list` que actualizar.
