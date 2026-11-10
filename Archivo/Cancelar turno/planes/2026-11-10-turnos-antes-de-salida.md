> **Tamaño:** L (4 workflows) · **Construye:** Codex · **Etapa actual:** ✅ Cerrado el 10/11 (etapa 7: patrones 40 y 41, tema 60 de `hallazgos-documentacion.md`, documentación por Codex revisada, triage y reporte marcados). Parte A ✅ y A11-A12 ✅; **publicados los 4 el 01/11 ~00:00 UTC** con OK de Dueño, en el orden de la decisión 6 (versiones activas: PG4C `833959b6`, QQNH `b302af48`, Tg36 `f9ce8506`, D13jo `c1759c01`). Monitoreo: 0 ejecuciones con error desde 23:50 UTC. La parte B (con crédito) quedó en `pruebas/casos.md`, `## Prueba general pendiente`. **Sigue:** etapa 7 (patrones, documentación por Codex, archivar). La tanda ya no está abierta. Construido por Codex el 31/10 (decisiones fuera del encargo: ninguna); `updatedAt` del borrador: D13jo 23:49:36.387Z, PG4C 23:49:47.689Z, QQNH 23:49:54.595Z, Tg36 23:49:55.122Z. Validar: `n8n_validate_workflow` sin errores reales (solo el falso positivo de `typeVersion`); revisor Sonnet "Coincide" en la vuelta 1. Respaldos previos `respaldos-n8n/<id>-2026-10-31-2048.json`. Tanda abierta avisada a Dueño
> - [x] 1 Planificar (OK Dueño 2026-10-31) · revisión de Codex hecha e incorporada (31/10, 11 puntos, `## Revisión de Codex`)
> - [x] 2 Construir · [x] 3 Validar (vuelta 1) · [x] 4 Probar (inicio 23:52 UTC 31/10; parte B en la prueba general) · [x] 5 Monitorear (0 errores)
> - [ ] 6 Corregir (no hizo falta) · [x] 7 Cerrar y aprender (10/11)
> **Workflows del encargo** (`updatedAt` al planificar, 31/10; en los 4 el borrador = lo publicado, `versionId` = `activeVersionId`):
> - `Cancelar turno (renegociación)` (`D13joDImr3hO0bnL`, 2026-10-02T20:59:46.986Z)
> - `Cancelar turno` (`PG4C3sSwatVgIMjx`, 2026-10-25T22:53:14.246Z)
> - `Detectar turnos afectados` (`QQNHlE4sFH5Lt74l`, 2026-10-21T23:38:10.485Z)
> - `Buscar paciente por nombre` (`Tg36zktXWXiLjkjT`, 2026-10-16T20:54:55.262Z)

# Tanda 1 del triage: turnos, antes de la salida

## Contexto

Es la tanda 1 de `today's plan/triage-pendientes-2026-10-29.md` (`## 5`):
hallazgos 🟡 18, 19, 12, 13 y 🟠 5 (solo el texto vacío) del reporte
`auditoria nocturna/reportes/2026-10-26.md`, más la sospecha de que Reagendar
no reinicia los recordatorios. Todo lo de abajo se leyó en n8n y en Supabase
el 31/10, no en planes viejos.

**Choque con tandas abiertas: ninguno.** Ninguno de los 4 workflows está en
`arreglos-auditoria-26-10.md` (Agendar, Reagendar, los de dentista), en
`obra-social.md` / `asignar-dentista.md` (Cerebro, Agendar, Sincronizar,
Consultar agenda propia, Consultar disponibilidad, Guardar obra social) ni en
`fotos-en-recepcion.md`. `reagendar-con-otro-dentista.md` usa `Cancelar turno`
sin cambiarlo, y lo que cambia acá no le afecta (allá se cancela siempre un
turno futuro). Se puede construir sin esperar a que se publiquen las otras.

## Alcance

| # | Qué pasa hoy | Arreglo | Workflow |
|---|---|---|---|
| 🟡 18 | El paciente en renegociación pide cancelar, el turno ya no estaba vigente: `Cancelar turno` contesta `cancelado: false`, pero el wrapper cierra la renegociación y le dice al agente `cancelado: true`. El bot confirma algo que no pasó | Un If después de la llamada: si no se canceló, devolver `cancelado: false` con el `motivo` y el `mensaje` tal como vinieron, sin cerrar la renegociación | `Cancelar turno (renegociación)` |
| 🟡 19 | El cierre de la renegociación no tiene reintento: con un microcorte, el turno queda cancelado, la renegociación sigue `pendiente` y el bot dice "no se pudo" | `retryOnFail` (patrón 36) | Ídem |
| 🟡 12 | Un paciente puede cancelar un turno de hoy que ya pasó: queda fuera del cierre y del stock, y se borra su evento de Calendar | Calcular si se puede cancelar en `Traer turno` y cortar con un mensaje, igual que Reagendar | `Cancelar turno` |
| 🟡 13 | Un turno que cruza dos bloqueos vuelve a salir en la 2ª detección. El índice único `renegociaciones_activas_turno_pendiente_uk` **existe** (verificado), así que el INSERT falla y el loop se corta: los pacientes que siguen no reciben aviso | Excluir de `Turnos afectados` los turnos que ya tienen una renegociación `pendiente` | `Detectar turnos afectados` |
| 🟠 5 | Con un nombre vacío devuelve todos los pacientes; sin tope | Si el nombre tiene menos de 2 letras, no buscar. `LIMIT` y aviso de que hay más. `id` con `::int` (patrón 23) | `Buscar paciente por nombre` |
| Sospecha | Reagendar no reinicia los recordatorios | **Descartada, no se toca nada** (decisión 5) | — |

**Fuera de esta tanda:** el filtro por consultorio del 🟠 5 queda para la tanda
de la 2ª clínica (triage, tanda 4).

## Decisiones (con el porqué)

### 1. El chequeo de "turno ya pasado" en Cancelar no frena al sistema ni a una renegociación abierta

`Cancelar turno` lo llaman tres workflows: el Cerebro (paciente), el wrapper de
renegociación y `Vencer renegociaciones` (con `origen = 'sistema'`). Vencer
cancela **justamente** turnos cuya hora ya pasó: su consulta elige las
renegociaciones de más de 72 h **o con el turno ya pasado**. Si el chequeo
también lo frenara, el turno quedaría `confirmado` en el pasado aunque no se
atendió, porque el dentista había bloqueado ese horario, y llegaría un
Telegram falso de "turno no vigente". Pasa lo mismo si el paciente contesta la
renegociación después de la hora del turno, antes de que corra Vencer (cada
hora). Por eso se puede cancelar si el turno es futuro, **o** si
`origen = 'sistema'`, **o** si tiene una renegociación `pendiente`. Solo se
frena al paciente que cancela por su cuenta un turno que ya pasó, que es el
caso del hallazgo. No se pregunta porque hay una sola opción correcta: un
turno afectado por un bloqueo no se atendió, y cancelarlo es el registro
verdadero.

### 2. Si el wrapper no canceló, la renegociación no se cierra

Si `Cancelar turno` contesta `cancelado: false`, el wrapper no cambia la fila
de `renegociaciones_activas`: no toca un estado que no cambió. Si el turno ya
no está vigente, `Vencer renegociaciones` cierra esa fila sola (a las 72 h o a
la hora del turno) y avisa por Telegram. Cerrarla igual como `cancelada`
volvería a mentir en la base, que es el mismo error del 🟡 18.

### 3. En Detectar se filtra en la consulta, no se tapa el error del INSERT

Se suma un `NOT EXISTS` sobre las renegociaciones `pendiente` en
`Turnos afectados`. Ese turno ya tiene su aviso en curso: el paciente ya está
negociando, y un segundo aviso lo confundiría. Es lo que sugiere el reporte y
lo que ya hace `Enviar recordatorios de turnos` con la misma tabla.
`ON CONFLICT DO NOTHING` saltearía el turno con un ítem vacío que seguiría por
Chatwoot y por la llamada al agente: es más frágil.

**Riesgo que queda (revisión de Codex, punto 3):** si dos bloqueos del mismo
dentista y el mismo día corren en el mismo segundo, las dos consultas pueden
pasar el filtro antes de insertar, y el segundo INSERT falla como hoy. No hay
un candado que lo impida. Se acepta porque hace falta que el dentista mande
dos bloqueos superpuestos casi a la vez, y si pasa, el Telegram de error lo
muestra. El caso que sí pasa en la práctica, el de dos bloqueos uno después
del otro, queda cubierto.

### 4. Buscar paciente: mínimo 2 letras, tope de 10, sin cambiar el prompt

- Con menos de 2 **letras** no se busca. Se cuentan solo letras, así que
  espacios, `%` o `_` no cuentan. Se devuelve `cantidad: 0` con
  `motivo: "nombre_muy_corto"` y un `mensaje`. Además, `%` y `_` se escapan en
  la búsqueda, para que no funcionen como comodín.
- `LIMIT 11`: si vuelven 11 filas se muestran 10 y `hay_mas: true`, con un
  `mensaje` que pide nombre y apellido. Se ordena primero por la última
  consulta, para que el tope deje afuera a los menos activos.
- No se toca el prompt del Asesor. **Lo que va a pasar de verdad** (revisión
  de Codex, punto 1):
  - con `cantidad: 0`, el prompt le hace decir al dentista que no encuentra
    al paciente y que lo gestione como siempre;
  - con más de uno, le muestra las coincidencias y le pide elegir.

  Para un nombre vacío alcanza: lo importante es que no salga la base entera,
  y con 11 o más coincidencias el dentista ve 10 y elige. `motivo`, `hay_mas`
  y `mensaje` son una ayuda extra; no se garantiza que el agente los use.
  Tocar el prompt haría la tanda más grande por un caso que casi no pasa.

### 5. Reagendar no rompe los recordatorios: no se toca

`Enviar recordatorios de turnos` (`I8WHgH3sbXWp5EE8`) no usa las columnas
`recordatorio_24h_enviado` ni `recordatorio_2h_enviado`. Registra cada aviso
en `recordatorios_enviados` con la clave (turno, aviso, **hora de inicio del
turno**), así que un turno movido tiene una clave nueva y vuelve a recibir sus
avisos. Además exige que el último cambio (`creado` o `reprogramado` en
`turnos_eventos`, que llena el trigger) sea anterior al momento del aviso.
Ejemplo: un turno del martes a las 10 se pasa al jueves a las 10; el aviso de
24 h del martes ya estaba registrado para "martes 10:00", y el del jueves es
otra clave y sale el miércoles a las 10. Esto describe cómo va a funcionar
cuando se prenda: hoy el workflow está apagado y sin publicar (lo prende la
salida, `project_plan_recordatorios`). Las dos columnas viejas de `turnos`
quedaron sin uso: se anota en la etapa 7 para borrarlas con la próxima
migración, no ahora.

### 6. Orden de publicación

Primero `Cancelar turno`, `Detectar turnos afectados` y `Buscar paciente por
nombre`. Al final `Cancelar turno (renegociación)`, que llama a `Cancelar turno`
publicado. Ninguno es el Cerebro ni un agente, así que no hace falta la pasada
previa por la bandeja.

## Encargo para el constructor

**Reglas para Codex:** solo `n8n-nativo` (`update_workflow`) sobre el
borrador, cambios chicos por operación; no publicar ni ejecutar; no tocar
credenciales ni nodos que no se nombren; rutas con números en formato JSON
Pointer (`/assignments/assignments/0/value`). Al terminar, correr
`n8n_validate_workflow` en los 4 y entregar "Decisiones fuera del encargo".

### Workflow 1 — `Cancelar turno (renegociación)` (`D13joDImr3hO0bnL`)

**No tocar:** el trigger, `Call 'Cancelar turno'`, el SQL de
`Cerrar renegociación (cancelada)`.
**Terminó cuando:** valida sin errores y el flujo es Trigger → Call →
`¿Se canceló?` → (true) Cerrar → Respuesta OK / (false) Respuesta no cancelado.

#### Cambio 1.1 — agregar `¿Se canceló?` (`n8n-nodes-base.if`, v2.3)
| Parámetro | Valor |
|---|---|
| Posición | [432, 0]; correr `Cerrar renegociación (cancelada)` a [656, -96], `Respuesta OK` a [880, -96] |
| conditions.options | `caseSensitive: true`, `typeValidation: "strict"`, `version: 3` |
| Condición única | leftValue `={{ $json.cancelado === true }}`, operator `{ type: "boolean", operation: "true", singleValue: true }` |
| combinator | `and` |

#### Cambio 1.2 — agregar `Respuesta no cancelado` (`n8n-nodes-base.set`, v3.5)
| Parámetro | Valor |
|---|---|
| Posición | [656, 160] |
| assignments[0] | `cancelado` (boolean) = `false` |
| assignments[1] | `motivo` (string) = `={{ $json.motivo \|\| 'no_cancelado' }}` |
| assignments[2] | `mensaje` (string) = `={{ $json.mensaje \|\| 'No pude cancelar ese turno.' }}` |
| includeOtherFields | `false` |
| options | `{}` |

#### Cambio 1.3 — modificar `Cerrar renegociación (cancelada)` (settings)
Settings: `alwaysOutputData: true` (queda) · `retryOnFail: true` ·
`maxTries: 3` · `waitBetweenTries: 3000`. Sin `onError` (si falla tres veces,
que falle: el agente dice "no se pudo" y Vencer lo levanta después).
Riesgo que queda (patrón 20, revisión de Codex punto 7): cancelar el turno y
cerrar la renegociación siguen siendo dos escrituras separadas. Si el cierre
falla 3 veces, el turno queda `cancelado` con la fila `pendiente`. Se
recupera sola: en su próxima corrida (cada hora), Vencer la marca `vencida`.
Al intentar cancelar, `Cancelar turno` devuelve "no encontrado" (el turno ya
está cancelado) y sale el Telegram "turno no vigente", que no rompe nada. Lo
cubre el caso A12.

#### Cambio 1.4 — modificar `Respuesta OK` (`n8n-nodes-base.set`, v3.5)
Se agrega un segundo assignment; el de `cancelado = true` queda igual.
| Parámetro | Valor |
|---|---|
| assignments[1] | `mensaje` (string) = `={{ $("Call 'Cancelar turno'").item.json.mensaje \|\| 'Listo, tu turno quedó cancelado.' }}` |

En las tablas de este encargo, `\|\|` es `||` (escapado por el markdown).

#### Conexiones
- **sacar:** de `Call 'Cancelar turno'` salida 0 → `Cerrar renegociación (cancelada)`
- de `Call 'Cancelar turno'` salida 0 → `¿Se canceló?` entrada 0
- de `¿Se canceló?` salida 0 (true) → `Cerrar renegociación (cancelada)` entrada 0
- de `¿Se canceló?` salida 1 (false) → `Respuesta no cancelado` entrada 0
- queda: de `Cerrar renegociación (cancelada)` salida 0 → `Respuesta OK` entrada 0

### Workflow 2 — `Cancelar turno` (`PG4C3sSwatVgIMjx`)

**No tocar:** el trigger, `If`, `Edit Fields`, `Update rows in a table` y todo
lo que viene después (Sincronizar, avisos, respuesta).
**Terminó cuando:** valida sin errores; `If` (true) ya no va directo a
`Update rows in a table`, sino por `¿Se puede cancelar?`.

#### Cambio 2.1 — modificar `Traer turno` (`n8n-nodes-base.postgres`, v2.6)
Settings sin cambios (`alwaysOutputData: true`, `retryOnFail: true`, 3, 3000).
| Parámetro | Valor |
|---|---|
| query | el SQL de abajo |
| options.queryReplacement | `={{ [ $json.turno_id, $json.cliente_id, $json.origen \|\| '' ] }}` |

```sql
SELECT t.id, t.dentista_id, t.google_event_id, c.google_calendar_id,
  to_char(t.fecha, 'YYYY-MM-DD') AS fecha,
  to_char(t.hora_inicio, 'HH24:MI') AS hora,
  (
    (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
    OR $3 = 'sistema'
    OR EXISTS (SELECT 1 FROM renegociaciones_activas r
               WHERE r.turno_id = t.id AND r.estado = 'pendiente')
  ) AS puede_cancelar
FROM turnos t JOIN clientes c ON c.id = t.dentista_id
WHERE t.id = $1 AND t.cliente_id = $2 AND t.estado = 'confirmado'
```
(La zona horaria es la misma literal que usa `Traer turno` de Reagendar.)

#### Cambio 2.2 — agregar `¿Se puede cancelar?` (`n8n-nodes-base.if`, v2.3)
| Parámetro | Valor |
|---|---|
| Posición | [520, -120]; correr `Update rows in a table` y lo que sigue si se superponen (solo posición) |
| conditions.options | `caseSensitive: true`, `typeValidation: "strict"`, `version: 3` |
| Condición única | leftValue `={{ $json.puede_cancelar === true }}`, operator `{ type: "boolean", operation: "true", singleValue: true }` |
| combinator | `and` |
| options | `{}` |

#### Cambio 2.3 — agregar `Responder turno ya pasado` (`n8n-nodes-base.set`, v3.4)
| Parámetro | Valor |
|---|---|
| Posición | [744, -260] |
| assignments[0] | `cancelado` (boolean) = `false` |
| assignments[1] | `motivo` (string) = `turno_ya_paso` |
| includeOtherFields | `false` |
| options | `{}` |
| assignments[2] | `mensaje` (string) = `=Ese turno ya pasó (era el {{ (f => { const d = new Date(String(f).slice(0, 10)); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Traer turno').item.json.fecha) }} a las {{ $('Traer turno').item.json.hora }}), así que no lo puedo cancelar.` |

#### Conexiones
- **sacar:** de `If` salida 0 → `Update rows in a table`
- de `If` salida 0 (true) → `¿Se puede cancelar?` entrada 0
- de `¿Se puede cancelar?` salida 0 (true) → `Update rows in a table` entrada 0
- de `¿Se puede cancelar?` salida 1 (false) → `Responder turno ya pasado` entrada 0
- quedan igual: `If` salida 1 → `Edit Fields`; todo lo que sigue a `Update rows in a table`

### Workflow 3 — `Detectar turnos afectados` (`QQNHlE4sFH5Lt74l`)

**No tocar:** nada más que la query de `Turnos afectados` (ni queryReplacement,
ni settings, ni conexiones).
**Terminó cuando:** valida sin errores y la query tiene el `NOT EXISTS`.

#### Cambio 3.1 — modificar `Turnos afectados` (`n8n-nodes-base.postgres`, v2.6), solo `query`
```sql
SELECT t.id AS turno_id, t.cliente_id, t.tratamiento_id, t.hora_inicio, t.hora_fin,
       c.numero AS telefono, c.nombre AS nombre_paciente,
       tr.nombre AS tratamiento
FROM turnos t
JOIN clientes c ON c.id = t.cliente_id
JOIN tratamientos tr ON tr.id = t.tratamiento_id
WHERE t.dentista_id = $1
  AND t.fecha = $2
  AND t.estado = 'confirmado'
  AND t.hora_inicio < $4
  AND t.hora_fin > $3
  AND NOT EXISTS (SELECT 1 FROM renegociaciones_activas r
                  WHERE r.turno_id = t.id AND r.estado = 'pendiente')
```

### Workflow 4 — `Buscar paciente por nombre` (`Tg36zktXWXiLjkjT`)

**No tocar:** el trigger, settings de los nodos, conexiones, `pinData`.
**Terminó cuando:** valida sin errores; con `nombre_buscado` vacío la query
no trae filas y el Code devuelve `motivo: "nombre_muy_corto"`.

#### Cambio 4.1 — modificar `Execute a SQL query` (`n8n-nodes-base.postgres`, v2.6), solo `query`
```sql
SELECT c.id::int AS id, c.nombre, c.nombre_completo, c.numero,
       (SELECT t.fecha FROM turnos t
        WHERE t.cliente_id = c.id
        ORDER BY t.fecha DESC LIMIT 1) AS ultima_fecha
FROM clientes c
CROSS JOIN LATERAL (
  SELECT replace(replace(replace(btrim(coalesce($1, '')), '\', '\\'), '%', '\%'), '_', '\_') AS patron,
         length(regexp_replace(coalesce($1, ''), '[^[:alpha:]]', '', 'g')) AS letras
) b
WHERE c.rol = 'cliente'
  AND b.letras >= 2
  AND (unaccent(c.nombre) ILIKE unaccent('%' || b.patron || '%')
   OR  unaccent(c.nombre_completo) ILIKE unaccent('%' || b.patron || '%'))
ORDER BY ultima_fecha DESC NULLS LAST, c.nombre
LIMIT 11
```
(`\` es el carácter de escape por defecto de `ILIKE`, con
`standard_conforming_strings` en `on`, que es lo normal en Supabase.)

#### Cambio 4.2 — modificar `Code in JavaScript` (`n8n-nodes-base.code`, v2), `jsCode`
```js
const buscado = String($('When Executed by Another Workflow').first().json.nombre_buscado ?? '').trim();
if ((buscado.match(/\p{L}/gu) || []).length < 2) {
  return [{ json: { cantidad: 0, encontrados: [], motivo: 'nombre_muy_corto',
    mensaje: 'Necesito al menos el nombre del paciente para buscarlo.' } }];
}
const rows = $input.all().map(i => i.json).filter(r => r && r.id);
const hayMas = rows.length > 10;
const encontrados = rows.slice(0, 10);
const out = { cantidad: encontrados.length, encontrados, hay_mas: hayMas };
if (hayMas) out.mensaje = 'Hay más de 10 pacientes con ese nombre: pedile nombre y apellido para achicar la búsqueda.';
return [{ json: out }];
```

## Próximos pasos

1. ✅ (31/10) Revisión de Codex, incorporada (`## Revisión de Codex`).
2. ✅ (31/10-01/11) OK de Dueño, construido, validado, parte A y A11-A12 ✅, publicado. Texto original: OK de Dueño → etapa 2: aviso de tanda abierta (4
   workflows), re-listar `updatedAt`, respaldo, Codex construye.
3. ✅ (10/11) Etapa 7 hecha. Texto original: **Sigue (en otra conversación, decisión de Dueño 01/11): etapa 7.** Antes de documentar, re-listar `updatedAt` (los publicados son los de la etapa 2 del encabezado). Etapa 7: anotar en `patrones.md` "cancelar sin
   mirar si el turno ya pasó" y "un wrapper que no lee el `ok` del
   sub-workflow"; borrar las columnas `recordatorio_*_enviado` en la próxima
   migración; marcar el triage y el reporte.

### Observación sin arreglar (para Dueño)
El wrapper llama a `Cancelar turno` sin `origen`, así que el aviso al dentista
sale con `es_renegociacion: false` y `modificado_por = 'paciente'`. Es correcto
(el que decidió cancelar fue el paciente) y queda como está.

## Revisión de Codex (31/10, `high`, solo lectura)

Los 4 `updatedAt`, nombres y tipos coinciden con n8n. Qué se hizo con cada punto:

| # | Punto | Qué se hizo |
|---|---|---|
| 1 | El prompt del Asesor con `cantidad: 0` no pide el nombre de nuevo | Decisión 4 corregida: se describe lo que va a pasar de verdad; alcanza para el hallazgo |
| 2 | "2 letras" contaba caracteres; `%%` funcionaba como comodín | Se cuentan solo letras en SQL y JS; `%`, `_` y `\` se escapan (4.1 y 4.2); casos A9 y A10e |
| 3 | El argumento "Bloquear corre de a uno" no está demostrado | Decisión 3 corregida: queda como riesgo aceptado, con el porqué |
| 4 | A8 sin `account_id` | Agregado, y se exige que Chatwoot salga sin error |
| 5 | Falta probar Vencer completo | Casos A11, A11b y A12, después de publicar `Cancelar turno` |
| 6 | No se prueba el tope ni los homónimos | Casos A10-A10e |
| 7 | Patrón 20: dos escrituras separadas | Aceptado; recuperación por Vencer explicada en 1.3; caso A12 |
| 8 | Vencer corre cada hora, no cada 15 min | Corregido en la decisión 1 |
| 9 | Recordatorios apagado: la decisión 5 describe lo previsto | Aclarado en la decisión 5 |
| 10 | Faltaban `combinator` y `includeOtherFields` explícitos | Agregados en 1.2, 2.2 y 2.3 |
| 11 | Críticos 2-3 veces: faltaban sacar y reagendar | Agregados en la parte B |

## Verificación

Hora de inicio: se anota al arrancar la etapa 4. Contactos de prueba:
paciente 35, dentista 36 (`casos.md`, `## Preparación`). Datos sembrados con
`db.py`.

### Parte A — sin OpenAI (borrador, `ZZ Probar sub-workflow` con `{workflowId, inputs}`)

| # | Pieza | Preparación | Inputs | Esperado | Qué queda en la base | Tipo |
|---|---|---|---|---|---|---|
| A1 | Cancelar turno | turno del 35 `confirmado`, mañana 11:00, con evento | `turno_id`, `cliente_id: 35` | `cancelado: true`, "Listo, tu turno quedó cancelado." | turno `cancelado`; evento `cambio_estado` origen `paciente`; evento de Calendar borrado | no romper |
| A2 | Cancelar turno | turno del 35 `confirmado`, **hoy** con `hora_inicio` ya pasada, sin renegociación | ídem | `cancelado: false`, `motivo: turno_ya_paso`, mensaje con fecha legible | turno sigue `confirmado`; no corre Sincronizar | nuevo (🟡 12) |
| A3 | Cancelar turno | el turno de A2 | ídem + `origen: "sistema"` | `cancelado: true` | turno `cancelado`, origen `sistema` | nuevo (decisión 1) |
| A4 | Cancelar turno | turno pasado como A2 + fila `pendiente` en `renegociaciones_activas` | sin `origen` | `cancelado: true` | turno `cancelado` | nuevo (decisión 1) |
| A5 | Cancelar turno | — | `turno_id` inexistente | `cancelado: false`, `motivo: turno_no_encontrado` | nada | no romper |
| A6 | Cancelar (renegociación) | turno ya `cancelado` + fila `pendiente` de ese turno | `turno_id`, `cliente_id: 35` | `cancelado: false`, `motivo: turno_no_encontrado`, con `mensaje` | la fila sigue `pendiente` | nuevo (🟡 18) |
| A7 | Cancelar (renegociación) | turno futuro `confirmado` + fila `pendiente` | ídem | `cancelado: true` con `mensaje` | turno `cancelado`, fila `cancelada` | no romper |
| A8 | Detectar turnos afectados | paciente de prueba **sin conversación en Chatwoot** (rama Telegram, sin OpenAI) con dos turnos del 36 el mismo día: 10:30-11:30 con fila `pendiente`, y 15:00-16:00 sin fila | `dentista_id: 36`, fecha, 11:00-18:00, motivo, `account_id: <CHATWOOT_ACCOUNT_ID>` (valor en `config/datos-clinica.local.md`; sin él, Chatwoot falla y cae a Telegram por error, no por "sin conversación"). En la ejecución, `Buscar contacto en Chatwoot` tiene que salir sin error | Termina sin error; 1 sola fila nueva (la del de las 15) | `renegociaciones_activas`: la vieja intacta + 1 nueva `pendiente` del turno de las 15 | nuevo (🟡 13) |
| A9 | Buscar paciente | — | `nombre_buscado`: `""`, `"a"`, `"  a  "`, `"%%"`, `"_%"` | todos `cantidad: 0`, `motivo: nombre_muy_corto` | nada | nuevo (🟠 5) |
| A10 | Buscar paciente | — | `"Juan"`, `"juan"`, `"JUAN"`, `"  Juan  "` | los 4 encuentran al 35; `id` es número | nada | no romper |
| A10b | Buscar paciente | paciente de prueba con tilde (`José Prueba`) | `"jose"` | lo encuentra (unaccent) | nada | no romper (fix v12 del 07/09) |
| A10c | Buscar paciente | 11 pacientes de prueba `Homonimo Prueba 01..11` (`db.py`, teléfono 549000…) | `"Homonimo"` | `cantidad: 10`, `hay_mas: true`, con `mensaje` | nada | nuevo (tope) |
| A10d | Buscar paciente | 10 de esos 11 (borrar uno) | `"Homonimo"` | `cantidad: 10`, `hay_mas: false` | nada | nuevo (borde) |
| A10e | Buscar paciente | ídem | `"100%"` | `cantidad: 0` sin error (el `%` no es comodín) | nada | nuevo |

#### Resultado de la parte A (31/10, inicio 23:52 UTC, borrador por `ZZ Probar sub-workflow`)
Todo ✅, sin OpenAI. Ejecuciones de ZZ: A1 19530, A2 19532, A3 19546, A4 19537, A5 19541, A6 19548, A7 19554, A8 19576 (Detectar 19577), A9 19562/19564/19566, A10 19568, A10b 19570, A10c 19572, A10d 19578, A10e 19574.
- Cancelar: A1 cancela; A2 `turno_ya_paso` ("era el sábado 31 de octubre a las 10:00"); A3 con `sistema` cancela (evento `cambio_estado:sistema`); A4 con renegociación pendiente cancela; A5 `turno_no_encontrado`.
- Wrapper: A6 devuelve `cancelado: false` + `turno_no_encontrado` + mensaje, y la fila 75 siguió `pendiente`; A7 cancela y la fila 76 quedó `cancelada`.
- Detectar (A8): `Turnos afectados` trajo solo el turno de las 15; 1 sola fila nueva (78); `Buscar contacto en Chatwoot` salió sin error (`count: 0`); llegó el Telegram "sin conversación". (La rama "sin conversación" entra por el 404 de `Buscar conversación vigente`, que es como funciona hoy; no es de esta tanda.)
- Buscar: `""`, `"  a  "`, `"%%"`, `"100%"` → `nombre_muy_corto`; `"  JUAN  "` encuentra al 35 con `id` numérico; `"jose"` encuentra al de tilde; 11 homónimos → 10 + `hay_mas: true`; 10 → 10 + `hay_mas: false`. (`"a"` y `"_%"` no se corrieron aparte: `"  a  "` y `"%%"` cubren lo mismo.)
- Limpieza hecha con `db.py` (turnos 349-354, sus eventos, renegociaciones 74-78, clientes de prueba 49-60); la consulta de `## Preparación` da 0.

**Después de publicar `Cancelar turno`** (Vencer llama a lo publicado; se corre `Vencer renegociaciones` en modo `manual`, con pacientes sin conversación en Chatwoot para no mandar mensajes):

| # | Pieza | Preparación | Esperado | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| A11 | Vencer | turno del 35 de hoy, ya pasado, `confirmado`, con fila `pendiente` creada hace 1 h | Cancela por "turno pasado" | fila `vencida`; turno `cancelado`, evento con origen `sistema`; no sale "turno no vigente" | nuevo (decisión 1) |
| A11b | Vencer | turno futuro con fila `pendiente` creada hace 73 h (`created_at` con `db.py`) | Cancela por 72 h | fila `vencida`; turno `cancelado` | no romper |
| A12 | Vencer | turno ya `cancelado` con fila `pendiente` (como si el cierre del wrapper hubiera fallado 3 veces) | Telegram "turno no vigente"; el loop sigue | fila `vencida`; el turno no cambia | nuevo (patrón 20) |

#### Resultado de A11-A12 (01/11, 00:00 UTC, con todo publicado; Vencer en `manual`, ejecución 19582)
Todo ✅. A11 (turno 355, pasado, fila 79 de 1 h): `vencida` + turno `cancelado` con origen `sistema`. A11b (turno 356, futuro, fila 80 de 73 h): ídem. A12 (turno 357 ya `cancelado`, fila 81): `vencida`, el turno no cambia, Telegram "turno no vigente" y el loop siguió. Los avisos al paciente fueron por la rama "sin conversation_id" (Telegram), sin escribirle a nadie. Limpieza hecha (filas 79-81, turnos 355-357 y sus eventos).

### Parte B — por la bandeja (con crédito; va a `casos.md`, `## Prueba general pendiente`, salvo que algo trabe)
- Regresión entera de `casos.md` (tamaño L). Críticos 2-3 veces (AGENTS.md):
  **sacar, cancelar y reagendar turno** (Cerebro), y además D3 (cancelar en
  renegociación).
- Nuevo B-1: paciente con un turno de hoy ya pasado: "cancelame el turno de
  hoy" → el bot dice que ya pasó, sin "error del sistema"; el turno sigue
  `confirmado`.
- B2, B3, B15 y D1 cubren Buscar paciente y Detectar de punta a punta.

### Limpieza (siempre)
Con `db.py`: borrar los turnos, `turnos_eventos`, filas de
`renegociaciones_activas` y el paciente sin Chatwoot sembrados (bloque
`## Limpieza (al terminar, siempre)` de `casos.md`). Ninguna fila `pendiente`
puede quedar viva.
