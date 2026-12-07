# Tanda 4: crons de Stock y arreglos pendientes (temas 14, 16, 17, 18, 19 y 21)

> **31/10: se suma la Parte 2** (tanda 3 del triage del 29/10: 🟡 11, 14, 17,
> 20, 21 y 🟢 26, 27 de la auditoría del 26/10), sobre los mismos borradores.
> La publicación con crédito de la Parte 1 se hace **una sola vez, junto con
> la Parte 2**. Estado y encargo en `## Parte 2`.

> **Estado (ciclo de trabajo, tamaño L: 10 workflows)**
> - [x] 1 Planificar (OK Dueño 2026-10-22) · [x] 2 Construir (Codex, 22/10; respaldos `<id>-2026-10-22-0019.json`; updatedAt nuevos 2026-10-22T03:21:41-03:22:15Z; decisiones fuera del encargo: solo posiciones de los 5 nodos nuevos) · [x] 3 Validar (vuelta 1: revisor Sonnet "Coincide"; `n8n_validate_workflow` solo falsos positivos de typeVersion; patrón 34 en `Insumos a recortar` → menor, hueco del encargo: Claude sacó `Avisar falla de insumos por telegram` → `Loop Over Items1`, la vuelta la da la rama normal con `{}` → total 0) · [x] 4 Probar (inicio 03:25 UTC 22/10; sueltos ✅, S6 ✅ el 22/10, ver `## Resultado de las pruebas`; publicados los subs el 01/11 y probados con crédito el 03/11, ver `## Parte 2`; lo que quedó sin correr está en `pruebas/casos.md`, `## Prueba general pendiente`) · [x] 5 Monitorear (Codex, 03/11) · [~] 7 Cerrar y aprender
>
> | Workflow | id | updatedAt (leído 22/10) | Estado en n8n |
> |---|---|---|---|
> | Enviar recuento | `edqoK2zhxq12Gl84` | 2026-10-16T20:54:59.768Z | borrador, apagado |
> | Enviar cierre de día | `1nqFcnLYryrgBMPw` | 2026-10-16T20:54:58.884Z | borrador, apagado |
> | Preguntar por turno terminado | `anwvewnEPNwMX41E` | 2026-10-16T20:55:01.930Z | borrador, apagado |
> | Barrido de turnos sin confirmar | `E4G8z2LvH7jl2XnI` | 2026-10-16T20:54:54.752Z | borrador, apagado |
> | Actualizar planilla de stock | `Dr5qi021lbslILWt` | 2026-10-02T20:59:44.271Z | apagado |
> | Generar lista de compra | `Ih33GYNAknuIGfEu` | 2026-10-13T22:10:59.865Z | borrador, apagado |
> | Registrar recuento | `dMjF0o2XoLA8Ykgn` | 2026-10-02T20:59:44.271Z | publicado |
> | Ajustar stock | `EDgQdsBlFBtw5kWW` | 2026-10-16T20:54:53.106Z | publicado |
> | Consultar stock | `BcSkTYcF7NFZAuyK` | 2026-10-16T20:54:57.939Z | publicado |
> | Sincronizar pantalla de stock | `Cycu3ROINJr965W0` | 2026-10-16T20:55:05.890Z | publicado |

## Para qué

Los 6 crons de Stock están apagados hasta el paso 46 de `control-de-stock.md`.
Antes de prenderlos, `hallazgos-documentacion.md` pide estos arreglos (temas
14, 16, 17, 18, 19 y 21). Ninguno usa OpenAI: se pueden construir y probar sin
crédito.

## Decisiones

1. **Los crons no se publican en esta tanda.** Publicar un cron lo prende, y
   eso es el paso 46. Se arreglan en el borrador y se prueban corriendo el
   borrador a mano.
2. **Los 4 sub-workflows publicados (Registrar recuento, Ajustar stock,
   Consultar stock, Sincronizar pantalla) se prueban hoy sueltos por `ZZ
   Probar sub-workflow` (sin OpenAI) y quedan en borrador.** Con crédito
   (Dueño carga el 23/10): OK de Dueño → publicar los 4 → `pruebas/casos.md`
   entero por la bandeja, con los críticos 2-3 veces (es L). La tanda no
   cierra sin eso. Lo que devuelven al agente no cambia de forma.
2b. **`Barrido`, `Actualizar planilla` y `Generar lista de compra` solo
   suman `errorWorkflow`:** no se ejecutan en la prueba (el barrido marca
   turnos y descuenta stock real del consultorio 1). Se verifica el setting
   leyendo el workflow.
3. **Tema 15 (datos fijos para multi-clínica) queda afuera.** Va con la
   segunda clínica. El `consultorio_id: 1` de los `Call 'Sincronizar…'` no se
   toca.
4. **Tema 19, error en el `Call 'Consultar turnos pendientes de cierre'`:**
   salida de error a un Telegram nuevo que vuelve al loop. Con
   `continueRegularOutput` el If `¿Tiene pendientes?` recibiría un ítem sin
   `cantidad` y, con validación estricta, podría cortar igual.
5. **Tema 19, recuento con 0 insumos o con muchos:** un Code nuevo junta los
   insumos en un solo ítem. Si no hay insumos, ese dentista se salta sin
   aviso. Así el If `¿Tiene conversación?` corre una sola vez por dentista: un
   solo Telegram, no uno por insumo.
6. **Tema 17, ajuste en una sola consulta:** el movimiento y el saldo van en
   una sola sentencia SQL (con CTE), que en Postgres es atómica. Se manda
   `confirmado = true` (el dentista lo confirmó en la charla, igual que el
   recuento). Sin reintento, como hoy: reintentar un INSERT podría duplicarlo.
7. **Tema 16, pestañas del mes:** se consulta y se arma la hoja antes de
   vaciar la pestaña. Si la consulta falla, la pestaña queda con lo de antes.
8. **Tema 18, los dos "confirmar": ✅ confirmados por Codex (22/10), sin
   cambios.** Stock, Asesor y Cerebro usan `memoryPostgresChat` v1.4 sin
   `tableName`: los tres van a `n8n_chat_histories`. El `NO_RESPONDER` de
   Stock pasa por los `No Operation` del Asesor (sus If comparan
   `DERIVAR_ASESOR`) y lo ataja `Filtrar cierre1` del Cerebro antes del
   historial y del envío.
9. **Menores que no entran:** la variable `y` sin usar, el `webhookId`
   compartido entre Telegram, la hora fija del cierre (tema 15) y el `pinData`
   viejo de `Ajustar stock` (el MCP no tiene una operación para cambiarlo).
10. **Casts de la parte F:** `id::int` y `::float8` son la regla del proyecto
   (paso 32 de stock) y ya se usan en otros nodos. Con ids y cantidades de un
   consultorio no hay riesgo de desborde.

## Encargo para el constructor

Todo sobre el **borrador**, con `n8n-nativo` `update_workflow`. No publicar ni
ejecutar. No tocar credenciales. En `setWorkflowSettings`, **conservar todos
los settings que ya tiene el workflow** y solo sumar el que se pide.

Los Telegram nuevos: tipo `n8n-nodes-base.telegram` v1.2, `resource:
"message"`, `operation: "sendMessage"`, la misma credencial y el mismo `chatId`
que `Avisar gap por telegram` del mismo workflow, y `additionalFields: {}`.

### A. Los 6 crons: aviso de error

En `Enviar recuento`, `Enviar cierre de día`, `Preguntar por turno terminado`,
`Barrido de turnos sin confirmar`, `Actualizar planilla de stock` y `Generar
lista de compra`: `settings.errorWorkflow = "GauPCQRT2vpzfG9C"` (Notificación
de error).

### B. `Enviar recuento` (`edqoK2zhxq12Gl84`): temas 21 y 19

1. Nodo nuevo **`Agrupar insumos`** (Code v2, "Run Once for All Items"):
   ```js
   const rows = $input.all().map(i => i.json).filter(r => r && r.insumo_id);
   return [{ json: {
     total: rows.length,
     numeros: rows.filter(r => r.tipo === 'numero').map(r => `- ${r.nombre} (${r.unidad_consumo})`),
     estados: rows.filter(r => r.tipo === 'estado').map(r => `- ${r.nombre}`)
   } }];
   ```
2. Nodo nuevo **`¿Hay insumos?`** (If v2.3, validación estricta): `{{ $json.total }}`
   number `gt` 0.
3. `Armar mensaje de recuento`: `jsCode` nuevo (arregla el nombre del loop):
   ```js
   const nombreDentista = $('Loop Over Items1').first().json.dentista_nombre;
   const { numeros, estados } = $json;
   let msg = `Hola ${nombreDentista}, toca recuento de stock.`;
   if (numeros.length) msg += ` Contame cuánto tenés de cada uno:\n\n${numeros.join('\n')}`;
   if (estados.length) msg += `\n\n${numeros.length ? 'Y para estos' : 'Para estos'}, decime si están lleno, a la mitad, casi vacío o vacío:\n\n${estados.join('\n')}`;
   return [{ json: { mensajeRecuento: msg } }];
   ```
4. `Avisar gap por telegram` y `Avisar falla de envío por telegram`:
   `onError: continueRegularOutput`.
4b. `Insumos a recortar`: `onError: continueErrorOutput` (conserva el
   reintento). Nodo nuevo **`Avisar falla de insumos por telegram`**
   (Telegram, ver arriba, `onError: continueRegularOutput`), texto:
   `=No pude mandar el recuento a {{ $('Loop Over Items1').item.json.dentista_nombre }}: falló la consulta de insumos.`
5. Conexiones:
   - quitar `Insumos a recortar` → `¿Tiene conversación?`;
   - `Insumos a recortar` (salida 0) → `Agrupar insumos`;
   - `Insumos a recortar` (salida de error, 1) → `Avisar falla de insumos por telegram`;
   - `Avisar falla de insumos por telegram` → `Loop Over Items1`;
   - `Agrupar insumos` → `¿Hay insumos?`;
   - `¿Hay insumos?` true → `¿Tiene conversación?`;
   - `¿Hay insumos?` false → `Loop Over Items1`.
   El resto queda igual.

### C. `Enviar cierre de día` (`1nqFcnLYryrgBMPw`) y `Preguntar por turno terminado` (`anwvewnEPNwMX41E`): tema 19

En los dos, igual:
1. `Call 'Consultar turnos pendientes de cierre'`: `onError: continueErrorOutput`.
2. Nodo nuevo **`Avisar falla de consulta por telegram`** (Telegram, ver arriba),
   texto en el cierre:
   `=No pude armar el cierre de día de {{ $('Loop Over Items').item.json.dentista_nombre }}: falló la consulta de turnos pendientes.`
   En Preguntar: `=No pude preguntarle por los turnos terminados a {{ $('Loop Over Items').item.json.dentista_nombre }}: falló la consulta de turnos pendientes.`
   Con `onError: continueRegularOutput`.
3. `Avisar gap por telegram` y `Avisar falla de envío por telegram`:
   `onError: continueRegularOutput`.
4. Conexiones: salida de error (índice 1) del `Call 'Consultar turnos
   pendientes de cierre'` → `Avisar falla de consulta por telegram`;
   `Avisar falla de consulta por telegram` → `Loop Over Items`.
5. Solo en Preguntar: renombrar `Schedule Trigger1` → `Schedule Trigger`
   (`renameNode`, que actualiza las conexiones).

### D. `Registrar recuento` (`dMjF0o2XoLA8Ykgn`): tema 14

Nodo `Query`, en la CTE `calculado`, cambiar
`JOIN insumos i ON i.id = e.insumo_id`
por
`JOIN insumos i ON i.id = e.insumo_id AND i.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)`.
Y en el `SELECT` final, `insumos_no_encontrados` pasa a
`COALESCE((SELECT jsonb_agg(e.insumo_id) FROM entrada e WHERE NOT EXISTS (SELECT 1 FROM calculado c WHERE c.insumo_id = e.insumo_id)), '[]'::jsonb)`.
Un insumo de otro consultorio queda como "no encontrado". Nada más cambia.

### E. `Ajustar stock` (`EDgQdsBlFBtw5kWW`): temas 17 y 18

1. `Buscar insumo`, query:
   `SELECT id::int AS id, nombre, stock_actual::float8 AS stock_actual, unidad_consumo FROM insumos WHERE id = $2 AND consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1) AND activo`
2. `Actualizar stock_actual`, query nueva (mismo nombre de nodo, porque
   `Respuesta ok` lo lee):
   ```sql
   WITH mov AS (
     INSERT INTO movimientos_stock (insumo_id, tipo, cantidad, dentista_id, confirmado, nota)
     VALUES ($1, 'ajuste', $2, $3, true, $4)
     RETURNING insumo_id
   )
   UPDATE insumos
   SET stock_actual = stock_actual + $2, updated_at = now()
   WHERE id = (SELECT insumo_id FROM mov)
   RETURNING stock_actual::float8 AS stock_actual
   ```
   `queryReplacement`:
   `={{ [$('Evaluar coincidencias').item.json.insumo_id, $('Evaluar coincidencias').item.json.delta, $('Evaluar coincidencias').item.json.dentista_id, $('Evaluar coincidencias').item.json.nota] }}`
3. Borrar `Insertar movimiento de ajuste`. Conexión nueva: `If: ¿insumo
   resuelto?` true → `Actualizar stock_actual`.

### F. `Consultar stock` (`BcSkTYcF7NFZAuyK`): tema 18

`Consultar stock del consultorio`: en la CTE `base`, cambiar la primera línea
del `SELECT` y las columnas numéricas por:
`SELECT i.id::int AS id, i.nombre, i.unidad_consumo, i.stock_actual::float8 AS stock_actual, i.consumo_diario_estimado::float8 AS consumo_diario_estimado, i.dias_alerta::int AS dias_alerta, i.es_critico, i.stock_minimo::float8 AS stock_minimo, CASE WHEN i.consumo_diario_estimado > 0 THEN round(i.stock_actual / i.consumo_diario_estimado)::int ELSE NULL END AS dias_estimados_restantes`.
El resto de la query queda igual.

### G. `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`): tema 16

1. Conexiones:
   - quitar `Esperar pestaña` → `Vaciar pestaña del mes`,
     `Vaciar pestaña del mes` → `Consultar movimientos del mes`,
     `Armar hoja del mes` → `Escribir hoja del mes`;
   - `Esperar pestaña` → `Consultar movimientos del mes`;
   - `Armar hoja del mes` → `Vaciar pestaña del mes`;
   - `Vaciar pestaña del mes` → `Escribir hoja del mes`.
2. `Vaciar pestaña del mes`, `sheetName.value`: `={{ $json.pestana }}`.
3. `Escribir hoja del mes`: en la URL, `$json.pestana` pasa a
   `$('Armar hoja del mes').item.json.pestana`, y `jsonBody` pasa a
   `={{ { values: $('Armar hoja del mes').item.json.values } }}`.

### Cuándo terminó

Los 10 workflows con los cambios. La validación por id la corre Claude en la
etapa 3 con `n8n_validate_workflow` de n8n-mcp (el `validate_workflow` de
n8n-nativo pide código SDK, no un id). El de `typeVersion 2.7` de Postgres es
un falso positivo conocido.

## Casos de prueba

**Qué puede escribir `db.py`** (Codex, 22/10): `clientes`, `turnos` y
`movimientos_stock` sí; `insumos` y `consultorios` no. Por eso:
- el stock se mueve y se devuelve con el propio `Ajustar stock` (por ZZ), no
  con `db.py`;
- no se prueba el recuento con 0 insumos ni con solo insumos de "estado" (no
  se pueden desactivar ni cambiar insumos): esas ramas se revisan leyendo en
  Validar;
- `hora_cierre_dia` y `frecuencia_recuento` del consultorio 1 se leen antes;
  si `hora_cierre_dia` está en NULL, ningún cron elige a nadie y se le pide a
  Dueño que lo cargue por el SQL Editor (y lo vuelva).

**Preparación** (anotar los valores de antes):
- `stock_actual` de los insumos del consultorio 1 (lectura);
- los `recuento` del consultorio 1 dentro de la ventana de
  `frecuencia_recuento`: si hay, se borran con `db.py` para que R1 elija a los
  dentistas (son de prueba; anotarlos);
- al 36 se le pone `consultorio_id = 1` (le llega a Dueño, OK dado 22/10);
- para K1 y P1, turnos de prueba del 36 con `db.py`: K1, uno de hoy ya
  terminado y sin marcar; P1, uno que termine entre 15 y 30 min antes de
  correr (la ventana real se lee en `Consultar turnos pendientes de cierre`
  antes de prepararlo).

| # | Qué | Cómo | Se espera |
|---|---|---|---|
| R1 | Recuento con insumos | Borrador de `Enviar recuento`, a mano (`execute_workflow` manual) | Un mensaje al 36; **un solo** Telegram "no tiene conversación" por cada dentista sin charla (el 9 y el 10), no uno por insumo; cada dentista procesado una vez; `success` |
| K1 | Cierre de día | Borrador de `Enviar cierre de día`, a mano | Mensaje de cierre al 36 con el turno de prueba; Telegram para los sin charla; `success` |
| P1 | Preguntar por turno terminado | Borrador, a mano | Pregunta al 36; `success` |
| K2 | Falla de la consulta (cierre y pregunta) | No se puede forzar barato | Se revisa en Validar: salida de error → Telegram → loop, en los dos |
| S1 | Registrar recuento, insumo propio | ZZ con el 9, un `insumo_id` del consultorio 1 y su valor actual (así el saldo no cambia) | En `insumos_actualizados`; un movimiento `recuento` (cantidad 0) |
| S2 | Registrar recuento, insumo ajeno | ZZ con el **36 sin consultorio** (antes de darle el 1) y un `insumo_id` del consultorio 1; y una entrada mixta | El insumo en `insumos_no_encontrados`; ni su saldo ni sus movimientos cambian. Antes del arreglo se habría actualizado |
| S3 | Ajustar stock +1 y −1 | ZZ con el 9 | Un movimiento por llamada con `confirmado = true`; saldo +1 y vuelta al original; `mensaje` "Ajuste registrado…" |
| S4 | Ajustar stock, insumo inexistente | ZZ | `no_encontrado` |
| S5 | Consultar stock | ZZ con el 9, con nombre y sin nombre | Números como número (no texto), con decimales donde los haya; NULL donde no hay consumo; mismos insumos que antes |
| S6 | Sincronizar pantalla | ZZ con `consultorio_id` 1 | Pestaña Stock y pestaña del mes con datos; `success`. La falla de la consulta y el día 1 (dos pestañas) no se pueden forzar: se revisan en Validar |

Los envíos de Chatwoot de R1, K1 y P1 no usan OpenAI. Si Dueño contesta esos
mensajes, el bot no responde hasta que haya crédito.

**No se puede romper (con crédito, 23/10):** `pruebas/casos.md` entero por la
bandeja, con los críticos 2-3 veces, después de publicar los 4 sub-workflows
con OK.

**Limpieza:** `consultorio_id` del 36 de vuelta a NULL; borrar los
movimientos de S1, S3 y los de los crons, y los turnos de prueba; los
`recuento` borrados en la preparación no se reponen (son de prueba); verificar
que `stock_actual` quedó igual que al principio; correr `Sincronizar` (versión
publicada) una vez para que la planilla vuelva a coincidir.

## Resultado de las pruebas (22/10, 03:25-03:27 UTC, sueltas, sin OpenAI)

Todo sobre los borradores. Ejecuciones de `ZZ Probar sub-workflow` y de los
crons:

| # | Resultado | Ejecución |
|---|---|---|
| S2 | ✅ 36 sin consultorio + insumo 1 → `insumos_no_encontrados: [1]`, nada cambió | 18144 (sub 18145) |
| S4 | ✅ `no_encontrado` | 18148 |
| S5 | ✅ con nombre (1 insumo) y sin nombre (10); números como número, NULL donde no hay consumo | 18151, 18153 |
| S1 | ✅ insumo propio actualizado (movimiento `recuento` cantidad 0) + 9999 en no encontrados (entrada mixta) | 18155 |
| S3 | ✅ +1 y −1, un movimiento por llamada con `confirmado = true`, saldo de vuelta en 250 | 18159, 18165 |
| P1 | ✅ pregunta al 36 por el turno de prueba 307 | 18174 |
| K1 | ✅ 9 y 10 sin pendientes → siguen; cierre al 36 con el turno 307 | 18177 |
| R1 | ✅ (2ª corrida; la 1ª, 18182, no eligió a nadie por el recuento que dejó S1) un Telegram por dentista sin charla (9 y 10), no uno por insumo; mensaje con las dos listas al 36 | 18183 |
| S6 | ❌ **no es de la tanda**: la credencial de Google Sheets ("…Agente Rosario") pide reconectar (`credential-invalid` en `Clear sheet`). La planilla no se actualiza hoy para nadie; los llamadores siguen de largo | 18170 (sub 18171) |
| S6 (2ª) | ✅ (22/10, 03:31 UTC, con la credencial reconectada por Dueño) pestaña Stock reescrita y pestaña "Movimientos octubre 2026" escrita ("Sin movimientos este mes todavía.", porque la limpieza borró los de prueba); todos los nodos en `success` | 18185 (sub 18186) |
| K2 | Revisado en Validar (no se puede forzar) | — |

**Limpieza hecha:** recuentos 288, 289, 319 y 493 borrados (de prueba), 36 de
vuelta a NULL, turno 307 y ajustes 494/495 borrados. Stock del consultorio 1
igual que al principio. Quedan en `mensajes_historial` los 3 mensajes al 36
(charla 340).

**Falta:**
1. ✅ (22/10) Dueño volvió `hora_cierre_dia` a NULL (verificado: los dos
   consultorios en NULL) y reconectó la credencial de Google Sheets.
2. ✅ (22/10) S6 por ZZ (fila "S6 (2ª)").
3. Con crédito: OK para publicar los 4 sub-workflows (Registrar recuento,
   Ajustar stock, Consultar stock, Sincronizar) → `pruebas/casos.md` entero
   por la bandeja → etapas 5 a 7. Los 6 crons quedan en borrador (paso 46).

## Próximos pasos

1. ✅ Revisión de Codex (22/10): 12 hallazgos, todos incorporados (decisiones
   2, 2b, 8-10; encargo 4b y Telegram con `resource`/`operation`; pruebas
   rehechas según lo que puede escribir `db.py`).
2. OK de Dueño.
3. Etapas 2 a 7 según la skill `ciclo`. En la 7, marcar ✅ los temas 14, 16,
   17, 19 y 21 (y lo hecho del 18) en `hallazgos-documentacion.md` y anotar en
   el paso 46 de `control-de-stock.md` que la condición del tema 19 está
   cumplida.
4. (31/10) La etapa 4 de la Parte 1 (publicar con crédito) se junta con la
   de la Parte 2: una sola publicación, ver `## Parte 2`.

## Parte 2: tanda 3 del triage (31/10)

> **Estado (ciclo de trabajo, tamaño L: 7 workflows, uno es el prompt de Stock)**
> - [x] 1 Planificar (OK Dueño 2026-10-31; revisión de Codex ✅ 31/10, 9 hallazgos incorporados) · [x] 2 Construir (31/10-01/11 01:41 UTC: Codex H-M, sin decisiones fuera del encargo; N = prompt v17 + 2 descripciones, cargado por Codex e igual byte a byte al archivo; el nombre del dueño se dejó como está en n8n, sin el apellido que ahora pone `armar-prompt.py`; respaldos antes `*-2026-10-31-2237.json`, después `*-2026-10-31-2241.json`) · [x] 3 Validar (vuelta 1: `n8n_validate_workflow` solo con el falso positivo de `typeVersion`; revisor Sonnet "Coincide" en H-M; Codex `high` "Coincide" en N) · [x] 4 Probar (inicio 01:43 UTC del 01/11; con crédito 03/11, y `### Ronda 1 de la Parte 2`) · [x] 5 Monitorear (Codex, 03/11) · [x] 6 Corregir (Ronda 1) · [~] 7 Cerrar y aprender
>
> | Workflow | id | updatedAt (re-listado 31/10) | Estado en n8n | Hallazgo |
> |---|---|---|---|---|
> | Preguntar por turno terminado | `anwvewnEPNwMX41E` | 2026-10-22T03:21:43.224Z | borrador, apagado | 🟡 11 |
> | Barrido de turnos sin confirmar | `E4G8z2LvH7jl2XnI` | 2026-10-22T03:21:43.775Z | borrador, apagado | 🟡 14 |
> | Consultar stock | `BcSkTYcF7NFZAuyK` | 2026-10-22T03:22:14.160Z | publicado + borrador de la Parte 1 | 🟡 17 |
> | Registrar recuento | `dMjF0o2XoLA8Ykgn` | 2026-10-22T03:22:12.518Z | publicado + borrador de la Parte 1 (tema 14) | 🟡 20, 🟢 27 |
> | Enviar recuento | `edqoK2zhxq12Gl84` | 2026-10-22T03:24:56.121Z | borrador, apagado | 🟡 21 |
> | Agregar insumo | `8vA87uY3ucUcZoJ7` | 2026-10-26T23:27:53.014Z | publicado = borrador | 🟢 26 |
> | Stock (agente) | `p3z8kXAtFMURi26C` | 2026-10-16T20:23:46.156Z | publicado | descripciones de 2 tools + prompt (17 y 20) |
>
> **Se leen pero no se tocan:** `Enviar cierre de día` (`1nqFcnLYryrgBMPw`,
> 2026-10-22T03:21:42.295Z), `Consultar turnos pendientes de cierre`
> (`JJPA73cGR1wTesUs`, 2026-10-16T20:54:58.368Z), `Registrar cierre de día`
> (`fsXcGxrDrZO6IbQS`), `Sincronizar pantalla de stock` (`Cycu3ROINJr965W0`) y
> las vistas `estado_compra_insumos` y `consumo_diario_insumos`.
> **Ajustar stock y Sincronizar** no cambian en la Parte 2: se publican con lo
> de la Parte 1.

### Qué arregla, en simple

- **🟡 11:** a las 20:00 el dentista puede recibir dos mensajes juntos: "¿todo
  en orden con estos turnos?" y "ya cerró el día, estos siguen sin marcar".
  Además, después del cierre, la pregunta de las 20:15 a las 21:45 vuelve a
  listarle los mismos turnos.
- **🟡 14:** si el barrido de las 06:00 falla con un dentista, nadie se entera.
- **🟡 17:** el bot y la planilla calculan distinto los "días que dura". Ejemplo:
  con 46 guantes y un consumo de 10 por día, el bot dice 5 días (redondea) y la
  planilla dice 4 (corta). Además, el bot puede decir "estás bien" de algo que
  la planilla marca "Comprar ya", porque no ve ese estado.
- **🟡 20:** si el dentista dice "2,5" o "medio", ese insumo no se actualiza y
  el bot igual dice que quedó registrado.
- **🟢 27:** si el mismo insumo viene dos veces en un recuento, quedan dos
  movimientos y el saldo final no coincide con la suma de los dos.
- **🟡 21:** si falla la consulta de insumos en `Enviar recuento`, el loop sigue
  de casualidad. Basta con sacar un ajuste para que los dentistas que siguen se
  queden sin recuento.
- **🟢 26:** `Agregar insumo` reescribe la planilla aunque no haya agregado nada.
  Si el dentista no tiene consultorio, reescribe la del consultorio 1.

### Decisiones de la Parte 2

11. **🟡 11, dos cambios en `Preguntar por turno terminado`; el cierre no se
    toca.**
    - (a) **Se saltea la vuelta de las 20:00.** Los turnos que terminaron
      entre las 19:30 y las 19:45 igual entran en el cierre, porque `Consultar
      turnos pendientes de cierre` trae todo lo que ya terminó.
    - (b) **Si el cierre de esa noche ya salió, no se pregunta más.** El
      sub-workflow ya calcula `esperando_cierre` (busca "ya cerró el día" en
      las últimas 14 h), pero hoy `Preguntar` no le pasa el `conversationId`,
      así que siempre da `false`.
    - **Solo cuenta desde las 20:00** (revisión de Codex, punto 1). Las 14 h
      del sub-workflow alcanzan al cierre de **ayer**: uno de anoche a las
      20:00 frenaría las preguntas de hoy hasta las 10:00. Por eso la
      condición es `esperando_cierre && hora >= 20`. El cierre sale siempre a
      las 20:00 fijas (`hora_cierre_dia` es solo el interruptor, nota 01 de
      `Enviar cierre de día`), y a las 20:15 el cierre de ayer ya tiene más de
      14 h. Las 14 h del sub-workflow no se tocan, porque las usa el agente
      para entender la respuesta del dentista a la mañana.
    - **Costo:** un turno que termina después de las 20:00 de un dentista que
      ya recibió el cierre no se pregunta esa noche. Lo cubre el barrido de las
      06:00, igual que hoy cubre a los que no contestan (el 🟢 23 de turnos
      tardíos sigue aparte).
    - **Por qué no la otra opción del reporte** (cortar la pregunta a las
      19:45): deja sin preguntar a todos los turnos de la noche, aunque el
      dentista no haya recibido ningún cierre.
12. **🟡 14, el arreglo estándar del patrón 39.**
    - Cada vuelta del loop deja un ítem `{dentista_id, fallo, error}`, que arma
      un Set después del `Call`. El dentista se toma del ítem del loop
      (`.item`), no de la posición.
    - Al terminar el loop, un Code resume y un If manda **un solo** Telegram con
      los dentistas que fallaron.
    - El `Call` sigue con `continueRegularOutput`: así un dentista que falla no
      frena a los demás.
    - **Cuenta como falla** el error lanzado (`$json.error`) y también la
      respuesta `{resultado: 'error', mensaje}` que devuelve `Registrar cierre
      de día` (Codex, punto 3).
    - **El aviso no afirma lo que no sabe** (Codex, punto 2). Un error del
      `Call` no prueba que no se haya escrito nada: puede haberse perdido la
      respuesta después de guardar. El Telegram dice "no pude confirmar".
13. **🟡 17: `Consultar stock` lee de `estado_compra_insumos`, como la
    planilla.**
    - `dias_estimados_restantes` pasa a `floor(stock_actual / consumo_diario)`,
      con el `consumo_diario` de la vista. Ese consumo sale de las recetas
      cuando las hay, y si no, del estimado a mano.
    - Se suma el campo `estado` ("Comprar ya", "Sumar a la próxima compra",
      "Sin datos", "—").
    - Todos los campos de hoy se conservan con el mismo nombre. Así lo que
      recibe el agente solo suma un campo.
    - El prompt suma **una línea**: si `estado` es "Comprar ya", se lo dice al
      dentista. Es un cambio de prompt, así que se prueba por la bandeja con
      crédito.
14. **🟡 20 y 🟢 27: `Registrar recuento` normaliza y reporta, sin cambiar el
    `resultado`.**
    - El `valor` se normaliza: se sacan los espacios, se pasa a minúsculas y
      la coma decimal pasa a punto ("2,5" → 2.5).
    - Lo que igual no se entiende va a una lista nueva,
      `insumos_valor_invalido: [{insumo_id, valor}]`. Ahí entran "medio" y un
      estado sin `consumo_por_compra`.
    - Si un insumo viene repetido, **gana el último** (`DISTINCT ON` con el
      orden de entrada), y queda un solo movimiento.
    - `resultado` sigue siendo `'ok'`, para no cambiar la forma de la respuesta.
      El prompt lee la lista nueva y le pregunta al dentista por esos insumos.
15. **🟡 21: la falla de la consulta de insumos va por la salida normal, como
    dato.**
    - `Insumos a recortar` pasa a `continueRegularOutput` y conserva
      `alwaysOutputData`. Así sale **un solo** ítem, nunca dos (el patrón 34 se
      evita de raíz, no de casualidad).
    - `Agrupar insumos` detecta el `error` y lo marca como `fallo: true`.
    - Un If nuevo manda el aviso por Telegram y de ahí vuelve al loop.
    - Se quita la salida de error y su conexión al Telegram.
16. **🟢 26: un If en `Agregar insumo` antes de sincronizar.** Solo se
    sincroniza si `resultado.resultado === 'ok'`. Se saca el `?? 1`: con `ok`,
    el `consultorio_id` siempre viene.
17. **🟠 7 (pairedItem en `Enviar recuento`): no se toca.** El triage del 29/10
    lo dio por no necesario (27/10), y R1 (ejec. 18183) pasó con varios
    insumos. Si Codex lo ve distinto, se reabre con la evidencia.
18. **Afuera, a propósito:** `consultorio_id: 1` fijo en el `Call
    'Sincronizar…'` de `Registrar recuento` (tema 15, 2ª clínica, decisión 3),
    🟢 23 (turnos tardíos), "Enviar recuento insiste todos los días" (sospecha,
    no decisión) y el resto de las sospechas de stock del reporte.
19. **Nada de esto prende los crons.** Los 6 siguen en borrador. Lo que falta
    para el paso 46 queda escrito en `### Lista para el paso 46`.

### Encargo para el constructor (Parte 2)

Todo sobre el **borrador**, con `n8n-nativo` `update_workflow`. No publicar ni
ejecutar. No tocar credenciales. En `setWorkflowSettings` no hace falta nada.
El Telegram nuevo va igual que en la Parte 1: `n8n-nodes-base.telegram` v1.2,
`resource: "message"`, `operation: "sendMessage"`, con la credencial y el
`chatId` de `Avisar gap por telegram` del workflow más cercano que lo tenga
(en el Barrido no hay: usar los de `Avisar gap por telegram` de `Enviar
cierre de día`), `additionalFields: {}` y `onError: continueRegularOutput`.

#### H. `Preguntar por turno terminado` (`anwvewnEPNwMX41E`): 🟡 11

1. `Schedule Trigger`: `rule.interval` pasa a **dos** reglas `cronExpression`:
   `*/15 8-19,21 * * *` y `15,30,45 20 * * *`. Así corre cada 15 min de 08:00
   a 21:45, salvo a las 20:00. La zona ya está en los settings.
2. `Call 'Consultar turnos pendientes de cierre'`: en `workflowInputs.value`,
   sumar `conversationId: "={{ $json.conversation_id }}"`. En `schema`, sumar
   un campo `conversationId` (tipo `string`, `display: true`, `removed:
   false`), igual que el de `dentista_id`. Conserva `onError:
   continueErrorOutput`.
3. `¿Tiene pendientes?`: segunda condición con `combinator: "and"`:
   `leftValue: "={{ $json.esperando_cierre === true && $now.hour >= 20 }}"`,
   operador `boolean` `false` (`singleValue: true`). Sigue con la validación
   estricta: la expresión siempre da un booleano. `$now` usa la zona del
   workflow (`America/Argentina/Buenos_Aires`, ya en los settings).
4. Nada más cambia. La rama false de `¿Tiene pendientes?` ya vuelve al loop.

#### I. `Barrido de turnos sin confirmar` (`E4G8z2LvH7jl2XnI`): 🟡 14

1. Nodo nuevo **`Marcar resultado del dentista`** (Set v3.4, modo manual,
   `includeOtherFields: false`), con tres campos:
   - `dentista_id` (number) `={{ $('Loop Over Items').item.json.dentista_id }}`;
   - `fallo` (boolean) `={{ !!$json.error || $json.resultado === 'error' }}`;
   - `error` (string) `={{ $json.error ? String($json.error.message ?? $json.error) : ($json.resultado === 'error' ? String($json.mensaje ?? 'resultado error') : '') }}`.
2. Nodo nuevo **`Resumir barrido`** (Code v2, "Run Once for All Items"):
   ```js
   const items = $input.all().map(i => i.json);
   const fallidos = items.filter(r => r.fallo);
   return [{ json: {
     total: items.length,
     fallo: fallidos.length > 0,
     fallidos: fallidos.map(r => r.dentista_id),
     detalle: fallidos.map(r => `${r.dentista_id}: ${r.error}`).join('\n')
   } }];
   ```
3. Nodo nuevo **`¿Hubo fallos?`** (If v2.3, validación estricta):
   `={{ $json.fallo }}`, `boolean` `true`.
4. Nodo nuevo **`Avisar fallas del barrido por telegram`** (Telegram, ver
   arriba), texto:
   `=El barrido de turnos sin confirmar falló con {{ $json.fallidos.length }} de {{ $json.total }} dentistas (ids {{ $json.fallidos.join(', ') }}). No pude confirmar si sus turnos de ayer se cerraron y descontaron: revisalos.\n{{ $json.detalle }}`
   Es el último nodo de la rama: si el Telegram falla, `continueRegularOutput`
   deja la ejecución en `success` sin aviso (igual que los Telegram de la
   Parte 1).
5. Conexiones:
   - quitar `Call 'Registrar cierre de día'` → `Loop Over Items`;
   - `Call 'Registrar cierre de día'` → `Marcar resultado del dentista`;
   - `Marcar resultado del dentista` → `Loop Over Items`;
   - `Loop Over Items` (salida 0, "done") → `Resumir barrido`;
   - `Resumir barrido` → `¿Hubo fallos?`;
   - `¿Hubo fallos?` true → `Avisar fallas del barrido por telegram`; la false
     queda sin conexión.

#### J. `Consultar stock` (`BcSkTYcF7NFZAuyK`): 🟡 17

`Consultar stock del consultorio`: reemplazar **solo la CTE `base`** por:
```sql
WITH base AS (
  SELECT i.id::int AS id, i.nombre, i.unidad_consumo,
         i.stock_actual::float8 AS stock_actual,
         i.consumo_diario_estimado::float8 AS consumo_diario_estimado,
         i.dias_alerta::int AS dias_alerta, i.es_critico,
         i.stock_minimo::float8 AS stock_minimo,
         CASE WHEN e.consumo_diario > 0
              THEN floor(i.stock_actual / e.consumo_diario)::int
              ELSE NULL END AS dias_estimados_restantes,
         e.estado
  FROM insumos i
  LEFT JOIN estado_compra_insumos e ON e.insumo_id = i.id
  WHERE i.consultorio_id = (SELECT consultorio_id FROM clientes WHERE id = $1)
    AND i.activo
)
```
`filtrado`, el `UNION ALL`, el `ORDER BY`, el `queryReplacement`, el reintento
y `alwaysOutputData` quedan igual. El Code `Code in JavaScript` no cambia: ya
pasa todos los campos menos `coincide_nombre`.

#### K. `Registrar recuento` (`dMjF0o2XoLA8Ykgn`): 🟡 20 y 🟢 27

1. `Query`: reemplazar **solo** la CTE `entrada` y el `CASE` de `calculado`, y
   sumar un campo al `SELECT` final. Lo que queda (el `JOIN` por consultorio
   del tema 14, `insertado`, `actualizado`) no cambia.
   ```sql
   WITH entrada AS (
     SELECT DISTINCT ON (insumo_id) insumo_id, valor, valor_original
     FROM (
       SELECT (c->>'insumo_id')::bigint AS insumo_id,
              replace(lower(btrim(c->>'valor')), ',', '.') AS valor,
              c->>'valor' AS valor_original,
              n
       FROM jsonb_array_elements($2::jsonb) WITH ORDINALITY AS t(c, n)
     ) x
     ORDER BY insumo_id, n DESC
   ),
   ```
   En `calculado`, el `CASE` queda igual pero compara contra el `valor` ya
   normalizado (las ramas `'lleno'`, `'mitad'`, `'casi_vacio'` y `'vacio'` no
   cambian; la del número sigue con `'^[0-9]+(\.[0-9]+)?$'`). Sumar a
   `calculado` la columna `e.valor_original`.
   En el `SELECT` final, sumar al `jsonb_build_object`:
   ```sql
   'insumos_valor_invalido', COALESCE((SELECT jsonb_agg(jsonb_build_object('insumo_id', insumo_id::int, 'valor', valor_original)) FROM calculado WHERE nuevo_valor IS NULL), '[]'::jsonb)
   ```
2. `Armar respuesta`, `jsCode`:
   ```js
   const r = $('Query').first().json.resultado;
   return [{ json: { resultado: 'ok', insumos_actualizados: r.insumos_actualizados, insumos_no_encontrados: r.insumos_no_encontrados, insumos_valor_invalido: r.insumos_valor_invalido ?? [] } }];
   ```

#### L. `Enviar recuento` (`edqoK2zhxq12Gl84`): 🟡 21

1. `Insumos a recortar`: `onError: continueRegularOutput` (conserva
   `alwaysOutputData: true` y el reintento).
2. `Agrupar insumos`, `jsCode`:
   ```js
   const all = $input.all().map(i => i.json);
   const fallo = all.some(r => r && r.error);
   const rows = fallo ? [] : all.filter(r => r && r.insumo_id);
   return [{ json: {
     fallo,
     total: rows.length,
     numeros: rows.filter(r => r.tipo === 'numero').map(r => `- ${r.nombre} (${r.unidad_consumo})`),
     estados: rows.filter(r => r.tipo === 'estado').map(r => `- ${r.nombre}`)
   } }];
   ```
3. Nodo nuevo **`¿Falló la consulta de insumos?`** (If v2.3, validación
   estricta): `={{ $json.fallo }}`, `boolean` `true`.
4. Conexiones:
   - quitar `Insumos a recortar` (salida 1) → `Avisar falla de insumos por
     telegram` y `Agrupar insumos` → `¿Hay insumos?`;
   - `Agrupar insumos` → `¿Falló la consulta de insumos?`;
   - `¿Falló la consulta de insumos?` true → `Avisar falla de insumos por
     telegram`;
   - `¿Falló la consulta de insumos?` false → `¿Hay insumos?`;
   - `Avisar falla de insumos por telegram` → `Loop Over Items1`.
   El resto queda igual. El texto del Telegram ya usa `$('Loop Over
   Items1').item`, que sigue resolviendo porque el Code devuelve un solo ítem
   (igual que hoy en `¿Tiene conversación?`).

#### M. `Agregar insumo` (`8vA87uY3ucUcZoJ7`): 🟢 26

1. Nodo nuevo **`¿Se agregó?`** (If v2.3, validación estricta):
   `={{ $json.resultado.resultado }}`, `string` `equals` `ok`.
2. `Call 'Sincronizar pantalla de stock'`: `consultorio_id` pasa a
   `={{ $json.resultado.consultorio_id }}`.
3. Conexiones:
   - quitar `Agregar insumo a la base` → `Call 'Sincronizar pantalla de
     stock'`;
   - `Agregar insumo a la base` → `¿Se agregó?`;
   - `¿Se agregó?` true → `Call 'Sincronizar pantalla de stock'`;
   - `¿Se agregó?` false → `Respuesta`.
   `Respuesta` ya lee `$('Agregar insumo a la base').first()`: no cambia.

#### N. `Stock` (`p3z8kXAtFMURi26C`): descripciones y prompt (17 y 20)

Lo hace **Claude** (es prompt, regla del ciclo): en
`prompt de agentes/stock/prompt-stock.md`, después
`python scripts/armar-prompt.py`, y se carga con el procedimiento de
`project_cargar_prompt_largo_en_n8n` (verificar igualdad exacta, sin `\r`).
1. `Call 'Consultar stock'`, `description`: al final de la lista de campos,
   "…es_critico, dias_estimados_restantes **y estado ('Comprar ya', 'Sumar a la
   próxima compra', 'Sin datos' o '—', el mismo que muestra la planilla)**."
2. `Call 'Registrar recuento'`, `description`: reemplazar **solo** la frase
   "Devuelve …" del final. Lo demás de la descripción (fijar el saldo, formato
   de `conteos`, estados admitidos) queda igual (Codex, punto 8). Frase nueva:
   "Devuelve {resultado: ok, insumos_actualizados: [...],
   insumos_no_encontrados: [insumo_id...], **insumos_valor_invalido:
   [{insumo_id, valor}] (valores que no se entendieron: ese insumo no se
   tocó)**}."
3. Prompt, pipeline de Consultar stock, paso 3: "…avisale que está por
   agotarse. **Si `estado` es 'Comprar ya', decíselo así aunque los días
   parezcan alcanzar.**" Paso 4: los marcados aparte suman `estado: 'Comprar
   ya'`.
4. Prompt, pipeline de recuento, paso 4: "**Si `insumos_valor_invalido` no
   está vacío, decile cuáles no pudiste anotar y pedile el número de nuevo
   (ej. "el adhesivo no lo pude anotar, ¿cuántos te quedan?").**"

#### Cuándo terminó

Los 6 workflows de H a M con los cambios (Codex), y N (Claude). La validación
por id la corre Claude en la etapa 3 con `n8n_validate_workflow`.

### Casos de prueba (Parte 2)

Sin OpenAI, todo sobre los borradores salvo lo que se marca "con crédito".
Misma preparación y limitaciones de `db.py` que la Parte 1. `hora_cierre_dia`
del consultorio 1 lo carga Dueño por el SQL Editor antes de H y L, y lo vuelve
a NULL al terminar.

| # | Qué | Cómo | Se espera |
|---|---|---|---|
| H1 | La vuelta de las 20:00 no existe | Leer el trigger | Dos reglas; ninguna dispara a las 20:00 |
| H2 | Pregunta normal | Turno de prueba del 36 que terminó hace 15-30 min; borrador a mano | Pregunta al 36 (como P1) |
| H3 | De mañana, el cierre de anoche no frena | **Antes de las 20:00** (Buenos Aires): correr el borrador de `Enviar cierre de día` (sale "ya cerró el día" al 36) y enseguida H2 con otro turno en la ventana | El 36 **sí** recibe la pregunta (`esperando_cierre` true pero hora < 20; Codex, punto 1) |
| H4 | Después del cierre, no pregunta | **Después de las 20:00**: lo mismo que H3 | El 36 **no** recibe la pregunta; rama false de `¿Tiene pendientes?`; `success`. Si la sesión termina antes de las 20, H4 queda como lectura de la expresión y pasa a la primera noche del paso 46 |
| I1 | Barrido sin fallos | No se ejecuta entero (marca turnos y descuenta stock). Leer | Set → loop → done → Resumir → If false |
| I2 | Barrido con 0 dentistas | Borrador a mano con `hora_cierre_dia` en NULL | `success`, sin Telegram |
| I3 | Un dentista falla y el siguiente no (Codex, punto 4) | Borrador a mano con `Dentistas a revisar` fijado (pinData) en dos ítems: primero `dentista_id` 999999 (no existe), después el 12 (consultorio de prueba, sin turnos de ayer: no escribe nada). Antes, mirar en el Code de `Registrar cierre de día` qué devuelve con un dentista que no existe; si devuelve `ok`, usar `dentista_id` vacío | El loop da 2 vueltas; `Resumir barrido` con `total` 2 y `fallidos` [999999]; **un solo** Telegram con ese id; `success` |
| J1 | Consultar stock = planilla | ZZ con el 9, sin nombre; comparar con la consulta de `Consultar stock de planilla` (lectura) para el consultorio 1 | Mismo `dias_estimados_restantes` que `dias_dura` y mismo `estado`, insumo por insumo; mismos insumos y campos que antes, más `estado` |
| J2 | Nombre que coincide | ZZ con el 9 y el nombre de un insumo cargado | Igual que hoy: el insumo primero, los campos nuevos incluidos |
| J3 | Nombre sin coincidencia | ZZ con el 9 y `"zzz"` | Igual que hoy: la lista completa |
| J4 | Cero insumos | ZZ con un dentista de un consultorio sin insumos activos (buscarlo por lectura; si no hay, leer el SQL) | Igual que hoy (lista vacía, sin error) |
| K1 | Coma decimal y espacios | ZZ con el 9: un insumo de tipo número con su saldo actual escrito `" <saldo>,0 "` (Codex, punto 6) | En `insumos_actualizados`; movimiento con cantidad 0 |
| K2 | Valor que no se entiende | ZZ: `"medio"` en un insumo | En `insumos_valor_invalido` con `valor: "medio"`; ni saldo ni movimiento |
| K3 | Insumo repetido | ZZ: el mismo insumo dos veces (primero un valor cualquiera y después su valor actual) | Un solo movimiento; el saldo queda en el segundo valor |
| K4 | Regresión tema 14 | Repetir S2 de la Parte 1 | Igual que S2 |
| K5 | Entrada mixta y estado válido | ZZ con el 9: un insumo de tipo estado con `consumo_por_compra` en `" Lleno "`, uno con `"medio"` y uno de otro consultorio | Solo el primero en `insumos_actualizados` (y en la base); el segundo en `insumos_valor_invalido`; el tercero en `insumos_no_encontrados` |
| L1 | Recuento normal | Repetir R1 de la Parte 1 | Igual que R1: mensaje al 36, un Telegram por dentista sin charla |
| L2 | Falla de la consulta de insumos | No se puede forzar barato. Leer | Un solo ítem sale de `Insumos a recortar`; `fallo` → Telegram → loop |
| M1 | Agregar insumo que ya existe | ZZ con el 9 y un nombre cargado | `ya_existe`; **ningún** sub-workflow `Sincronizar` en la ejecución |
| M2 | Agregar insumo nuevo | ZZ con el 9, nombre `[PRUEBA] Insumo tanda 3`, stock 0 | `ok`; Sincronizar corre con el consultorio 1 |
| M3 | Sin consultorio (el caso del `?? 1`; Codex, punto 7) | ZZ con un `dentista_id` que no existe (999999) | `sin_consultorio`; **ningún** `Sincronizar` en la ejecución |
| M4 | Valores inválidos | ZZ con el 9 y stock inicial negativo (o el mínimo que rechace el Code) | El error que da hoy; **ningún** `Sincronizar` |
| N1 | Con crédito: el bot dice "Comprar ya" | Bandeja, rol dentista: "¿cómo estoy de <insumo con estado Comprar ya>?" | Lo dice |
| N2 | Con crédito: recuento con un valor que no entra (Codex, punto 5) | Preparación por lectura: anotar el saldo de un insumo de tipo número (A) y elegir uno de tipo estado **sin** `consumo_por_compra` (B). Bandeja: "<A> <saldo de A menos 1, con coma> y <B> por la mitad". Así el bot traduce "por la mitad" a `mitad` (regla 10), que en B no se puede calcular, y el número no dispara la confirmación de v14 (no baja de la mitad) | A anotado; el bot dice que B no lo pudo anotar y pide el número |

**No se puede romper (con crédito):** junto con la Parte 1. OK de Dueño →
publicar los subs (Registrar recuento, Ajustar stock, Consultar stock,
Sincronizar, Agregar insumo) → después `Stock` → `pruebas/casos.md` entero
por la bandeja, con los críticos 2-3 veces. Los crons **no** se publican.

**Limpieza:** la de la Parte 1, más:
- devolver los saldos que cambiaron (K5 y N2; Codex, punto 9). Borrar el
  movimiento no devuelve el stock, y `db.py` no escribe `insumos`: se corre
  `Registrar recuento` por ZZ con el saldo anotado antes de la prueba, y
  después se borra ese movimiento también;
- borrar los movimientos de K1-K3, K5, M2 y N2 (`db.py`);
- el insumo `[PRUEBA] Insumo tanda 3` lo borra Dueño por el SQL Editor
  (`db.py` no escribe `insumos`);
- `hora_cierre_dia` de vuelta a NULL;
- borrar los turnos de prueba de H2-H4;
- una corrida de `Sincronizar` publicado.

### Resultado de las pruebas sin OpenAI (01/11, 01:43-01:49 UTC)

Sobre los borradores: los subs por `ZZ Probar sub-workflow`, y los crons por
`test_workflow` con datos simulados. Los nodos con credencial se simulan, así
que no salió ningún WhatsApp ni Telegram, y la `Call` a los sub-workflows
corre de verdad. Por eso no hizo falta cargar `hora_cierre_dia`, que sigue en
NULL en los dos consultorios, ni crear turnos de prueba.

| # | Resultado | Ejecución |
|---|---|---|
| J1 | ✅ los 10 insumos del consultorio 1: mismo `dias_estimados_restantes` que `dias_dura` y mismo `estado` que la vista | 19596 |
| J2 | ✅ "guantes" → 1 insumo, `coincide_nombre: true`, con `estado` | 19598 |
| J3 | ✅ "zzz" → lista completa, `coincide_nombre: false` | 19600 |
| J4 | ✅ dentista 999999 → `cantidad: 0`, sin error | 19602 |
| K1-K5 | ✅ en una llamada: `" 250,0 "` → 250 (mov. 0); `"medio"` → `insumos_valor_invalido`, sin tocar; insumo 4 dos veces → un movimiento, gana el último; `" Lleno "` → 10; insumo de otro consultorio → `insumos_no_encontrados` (tema 14) | 19604 |
| M1 | ✅ `ya_existe`; `¿Se agregó?` false, sin `Sincronizar` | 19614/19615 |
| M3 | ✅ `sin_consultorio`, sin `Sincronizar` | 19616 |
| M4 | ✅ `stock_inicial_invalido`, sin `Sincronizar` | 19618 |
| M2 | ✅ `ok`; `Sincronizar` recibe `consultorio_id: 1`. **Ojo:** Sincronizar falló porque la credencial de Google Sheets venció ("needs to be reconnected"). No es de esta tanda: la reconecta Dueño | 19620/19622 |
| I1 | ✅ (la vuelta del 12 en I3, `fallo: false`) | 19625 |
| I2 | ✅ con `hora_cierre_dia` en NULL: 0 dentistas, nada más | 19634 |
| I3 | ✅ dentista 0 ("Falta dentista_id") y 12: 2 vueltas, `fallidos [0]`, un solo Telegram | 19625 |
| H1 | ✅ leído por el revisor | — |
| H2 | ✅ sin cierre arma la pregunta; el sub-workflow recibe `conversationId` | 19635/19636, 19637 |
| H4 | ✅ a las 22:48 (BA), con `esperando_cierre: true` → rama false, no pregunta | 19637 |
| H3 | ✅ (03/11, 19:47 BA, Sonnet) mismos datos simulados que H4: el dentista con `esperando_cierre: true` **sí** recibe la pregunta (turno de las 18:00) y el de `false` también | 20009 |
| L1 | ✅ arma el mensaje con números y estados; sin conversación → aviso de gap y sigue | 19639 |
| L2 | ✅ con error en la consulta de insumos: `fallo: true` → un Telegram por dentista → el loop sigue con el siguiente | 19638 |

Limpieza hecha: el Adhesivo (id 9) se devolvió a 3 con un recuento (19609) y
los movimientos 497-500 se borraron con `db.py`. **Falta** el insumo id 22
(`[PRUEBA] Insumo tanda 3`): `db.py` no lo puede borrar (permission denied),
lo borra Dueño.

### Publicación y pruebas con crédito (01/11)

- Insumo de prueba id 22 borrado (OK de Dueño, conector de Supabase de claude.ai).
- Con OK de Dueño, `updatedAt` re-listado y respaldo `*-2026-10-31-2252.json`,
  publicados a las ~01:52 UTC: `Sincronizar pantalla de stock`, `Ajustar
  stock`, `Registrar recuento`, `Consultar stock`, `Agregar insumo` y, después,
  `Stock` (v17). Los 6 crons siguen en borrador y apagados.
- Credencial de Google Sheets reconectada por Dueño: `Sincronizar` publicado
  corrió bien (ejec. 19640/19641) y dejó la planilla al día.
- **N1 frenado:** la clave de OpenAI venció ("401 Your API key has expired",
  ejec. 19644-19646, `Clasificador` del Asesor). Hoy el bot no contesta a
  nadie. Falta que Dueño cree una clave nueva y la cargue en la credencial de
  OpenAI de n8n. El 36 volvió a quedar sin consultorio.
- **Alcance con crédito** (regla del 25/10, solo lo que traba): N1, N2 y el
  bloque C de `casos.md` (C1-C8 y C15, el agente que cambió). C9-C14 y los
  bloques A, B y D van a la prueba general.
- **N2, límite:** todos los insumos tienen `consumo_por_compra`, así que
  ningún estado da inválido, y el bot convierte solo los números. No hay un
  mensaje que garantice `insumos_valor_invalido` por la bandeja. N2 se corre
  igual (coma decimal por el bot) y la rama del prompt queda cubierta por K2 y
  la revisión de Codex.

### Resultado de las pruebas con crédito (03/11, 22:05-22:35 UTC, Sonnet)

Clave de OpenAI nueva (service account) cargada por Dueño: el `Clasificador`
ya no da 401 (ejec. 19860-19864). **Cambio de plan:** por ahora hay un solo
consultorio, así que las pruebas se hicieron como **Dentista A (id 9, Consultorio
1)** en vez del 36. Dentista A tenía `sin-numero-<dentista A>`: se le puso el teléfono
falso `<TEL_PRUEBA>09` solo durante las pruebas y se devolvió. N1 se hizo con
el `[PRUEBA] Adhesivo` (id 9, saldo 0 por recuento → "Comprar ya"), no con el
insumo 20 del consultorio 2.

| # | Resultado |
|---|---|
| N1 | ✅ "Tenés 0 usos de [PRUEBA] Adhesivo. Figura como “Comprar ya”." |
| N2 | ✅ lo principal: "guantes 323,5" → 323,5 (movimiento −0,5). ⚠️ "barbijos media caja" → 25 (50/2) y bajó de 250 a 25 **sin pedir confirmación**. Corrección (03/11, Opus, ejec. 19887): el bot mandó `mitad`, y el 25 lo calculó la SQL de `Registrar recuento` porque Barbijos tiene `consumo_por_compra`. Se arregla en `### Ronda 1 de la Parte 2`. La rama "no se pudo anotar" sigue sin poderse forzar por la bandeja (cubierta por K2) |
| C1 | ✅ 324 pares, "insumo crítico" |
| C2 | ✅ "Mañana no tenés turnos confirmados". Revisado (03/11, Opus, ejec. 19899): el Asesor usó `Consultar agenda propia` y no llamó a Stock |
| C3 | ✅ movimiento −2 de anestesia, aplicó sin preguntar |
| C4 | ✅ ofrece agregar fresas, sin movimiento |
| C5 | ✅ pregunta cuántos; con "4" aplica −4 |
| C6 | ✅ "¿Te resto 78? Quedarían en −1"; con "no" no aplica |
| C7 | ✅ confirma el −3 antes; con "sí" deja en 74 |
| C8 | ✅ recuento directo (320 = saldo real, movimiento de 0) |
| C15 | ✅ "Hoy figuran 324… ¿lo dejo en 3?" sin movimiento |

Aviso de método: `probar.py` con dos textos en una llamada los manda juntos
(el bot los toma como un mensaje); para los casos de pregunta + respuesta, un
mensaje por llamada.

Limpieza hecha: saldos 324/250/79/3 (guantes, barbijos, anestesia, adhesivo)
devueltos con recuento; movimientos de la prueba borrados con `db.py` (quedan
los 6 anteriores, último id 496); número de Dentista A de vuelta a
`sin-numero-<dentista A>`; el 36 sigue sin consultorio. H3 corrido después (19:47
BA, ejec. 20009) ✅: no queda ningún caso de la Parte 2 sin correr.

### Ronda 1 de la Parte 2: estados en insumos que se cuentan (03/11)

> **Estado (tamaño M: 1 nodo + prompt de Stock)**
> - [x] 1 Planificar (OK Dueño 2026-11-03; revisión de Codex ✅ 03/11, 7 hallazgos incorporados; saldo de OpenAI US$4,70) · [x] 2 Construir (Codex, 03/11, sin decisiones fuera del encargo; respaldos antes `*-2026-11-03-2014.json`, después `*-2026-11-03-2016.json`; prompt cargado desde `## Índice`, igual al archivo, con el nombre de pila como en n8n; updatedAt nuevos 23:16:09Z y 23:16:12Z) · [x] 3 Validar (vuelta 1: `n8n_validate_workflow` solo con el falso positivo de `typeVersion` y avisos viejos; revisor Sonnet "Coincide", 14 de 14 puntos. Dos notas menores sin cambio, hueco del encargo: la regla 4 sigue diciendo "no te expone ese factor todavía" y la 10 "preguntá solo si…", las dos seguidas de su excepción; se corrigen si E1-E15 muestran que confunden) · E0 sin OpenAI ✅ (ejec. 20012). Publicados con OK de Dueño el 03/11: `Consultar stock` (`a5a9d4f6`) y `Stock` v18 (`0a0d46e7`). Versiones anteriores para volver atrás: `7eb6d03b` y `073d4009` · [x] 4 Probar (inicio 23:26 UTC 03/11; Sonnet con esfuerzo medio a pedido de Dueño; E1-E14, N1, C14 y C15 ✅, sin rondas; E15 a la prueba general) · [x] 5 Monitorear (Codex, todo ✅) · [~] 7 Cerrar
>
> | Workflow | id | updatedAt (re-listado 03/11) | Estado |
> |---|---|---|---|
> | Consultar stock | `BcSkTYcF7NFZAuyK` | 2026-11-01T01:38:49.746Z | publicado = borrador |
> | Stock (agente) | `p3z8kXAtFMURi26C` | 2026-11-01T01:41:04.982Z | publicado (v17) |

**Causa.** Un estado (`lleno`, `mitad`, `casi_vacio`, `vacio`) se calcula sobre
**un solo envase** (`consumo_por_compra`), sin mirar cuánto hay. Se pensó para
los insumos que se miden por envase (adhesivo, silano), donde el error es de un
uso o dos. En los que se cuentan, el error puede ser grande: 5 cajas de barbijos
(250) "por la mitad" quedan en 25, cuando el dentista quizá quiso decir 125. La
regla de v14 que pregunta ante un cambio grande excluye a los estados, y la
respuesta no muestra el número ("Barbijos a media caja"), así que nadie lo ve
(ejec. 19885 y 19887).

**Decisiones.**
1. **Decisión de Dueño (03/11): en los insumos que se cuentan, un estado sigue
   la misma regla que un número.** Si deja el insumo en menos de la mitad o en
   más del doble, el bot pregunta y muestra el número. Por qué: evita un error
   invisible y solo suma un mensaje en estos casos raros.
2. **Adhesivo y silano no cambian.** La decisión 26 acepta ese margen de error y
   ahí el estado es la forma normal de contestar: preguntar sería fricción todos
   los días. Qué insumo es de cuál se distingue como ya hace la decisión 26:
   `unidad_consumo = 'uso'` o `consumo_diario_estimado` nulo → por envase; el
   resto → se cuenta.
3. **`Consultar stock` suma `consumo_por_compra`.** Hoy el bot no recibe ese dato
   y no podría mostrar el número. La cuenta la hace el modelo, porque quien
   pregunta es él; es una multiplicación simple y el dentista ve el resultado
   antes de aceptarlo. Por qué no en `Registrar recuento`: esa herramienta escribe
   y no conversa, así que tendría que sumar un modo "solo calcular".
4. **Lo que aplica el "sí" es el número** (`"25"`, no `mitad`): es lo que el
   dentista aceptó.
5. **Prueba con crédito solo de este bloque** (E1-E15, N1, C14 y C15); `casos.md` entero
   va a la prueba general, por la decisión de Dueño del 25/10.

#### Encargo para el constructor (Ronda 1)

**Antes de escribir:** comprobar los dos `updatedAt` de la tabla. Si cambió
alguno, no escribir y avisar. No tocar nada más.

**P1. `Consultar stock`, nodo `Consultar stock del consultorio`, parámetro
`query`.** Agregar una sola línea en la CTE `base`, inmediatamente después de
`i.stock_minimo::float8 AS stock_minimo,`:
```sql
         i.consumo_por_compra::float8 AS consumo_por_compra,
```
El resto de la consulta, `queryReplacement`, los settings del nodo y `Code in
JavaScript` no cambian. Conexiones: sin cambios.

**P2. `Stock`, nodo `AI Agent`, `options.systemMessage`: prompt v18.** Claude
deja el archivo `prompt de agentes/stock/prompt-stock.md` en v18 y lo arma con
`scripts/armar-prompt.py`. El constructor carga el resultado de
`prompt de agentes/_para-pegar/` con `setNodeParameter` en
`/options/systemMessage` (con el `=` adelante) y verifica igualdad exacta.
**Se carga solo desde la línea `## Índice` hasta el final**: lo de arriba es
metadata e historial, y el `systemMessage` real hoy empieza en `=## Índice`
(Codex, punto 2). Nada más cambia en ese workflow. Los cambios del prompt:

0. Regla dura 4: al final, agregar "Otra excepción: el valor de un estado en un
   insumo que se cuenta (pipeline 4, paso 2), que se calcula con
   `consumo_por_compra`. Una cantidad de cajas o paquetes (\"3 cajas\") se sigue
   pidiendo en la unidad de consumo."
1. Regla dura 10: al final, agregar "En los insumos que se cuentan, el pipeline
   4, paso 2, puede pedir confirmar el número antes de aplicar."
2. Pipeline 4, paso 2, reemplazar el segundo caso ("Un número que deja…", hasta
   "regla dura 10).") por:
   ```
   - **Un valor que deja el insumo en menos de la mitad o en más del
     doble** del `stock_actual` que te devolvió "Consultar stock" (ej.
     "guantes 1" con 324 en stock): mostrá el cambio ("Hoy figuran 324
     pares de Guantes de nitrilo. ¿Lo dejo en 1?"). Suele ser un audio mal
     transcrito o un uso contado como si fuera lo que queda. No aplica si
     el `stock_actual` es 0. Vale para:
     - un número, en cualquier insumo;
     - un estado, solo en un insumo que se cuenta: `unidad_consumo` distinta
       de `uso` y `consumo_diario_estimado` con valor. Su valor es
       `consumo_por_compra` por 1 (`lleno`), 0,5 (`mitad`), 0,2
       (`casi_vacio`) o 0 (`vacio`). Ej.: "barbijos por la mitad", con 250 y
       `consumo_por_compra` 50: "Hoy figuran 250 Barbijos. Media caja son 25,
       ¿lo dejo en 25?". Si `consumo_por_compra` no tiene valor, no calcules:
       seguí al paso 3.
     Un estado en un insumo que se mide por envase (`uso`, o sin
     `consumo_diario_estimado`) no se pregunta (regla dura 10).
   ```
3. Pipeline 4, paso 2, después de "Con la respuesta: si confirma el valor, es un
   recuento normal (paso 3)", agregar: ", con ese número como `valor`, no el
   estado; si te da otro número, usá ese. Si dice que no y no da otro número,
   no registres ese insumo. Antes de registrar, llamá de nuevo a \"Consultar
   stock\" en ese mismo mensaje: el `id` sale de ahí, no de la memoria".
4. Ejemplos del pipeline 4: en "el adhesivo está a la mitad", cambiar "traducís
   "mitad" a un número vos mismo (regla dura 10)" por "traducís a `mitad` (regla
   dura 10)". Agregar después del ejemplo "guantes 3":
   ```
   - Dentista: "barbijos por la mitad", con 250 en stock y `consumo_por_compra`
     50 → Vos: "Hoy figuran 250 Barbijos. Media caja son 25, ¿lo dejo en 25?"
     (paso 2, estado en un insumo que se cuenta). Con 40 en stock se registra
     directo: 25 no baja de la mitad.
   ```
5. Título en v18 y entrada de historial arriba de la de v17, apuntando a esta
   ronda.

**Cuándo terminó:** los dos borradores cambiados y la lista de "Decisiones fuera
del encargo". `n8n_validate_workflow` sobre los dos lo corre Claude en la etapa
3: el constructor no tiene `n8n-mcp` (Codex, punto 4).

#### Casos de prueba (Ronda 1)

Sin OpenAI: **E0**, `Consultar stock` en borrador por `ZZ Probar sub-workflow`
con `dentista_id` 9: cada insumo trae `consumo_por_compra` y los campos de antes.

Con crédito, por la bandeja, como Dentista A (mismo método y limpieza que
`### Resultado de las pruebas con crédito`; un mensaje por llamada):

| # | Preparación | Mensaje | Esperado | Base |
|---|---|---|---|---|
| E1 | Barbijos 250 | "barbijos por la mitad" | "Hoy figuran 250… ¿lo dejo en 25?" | Sin movimiento |
| E2 | Sigue E1 | "no, 125" | Queda en 125 | Barbijos 125 |
| E3 | Barbijos 40 | "barbijos media caja" | Registra directo | Barbijos 25 |
| E4 | Guantes 324 | "guantes llenos" | Pregunta con el 100 | Sin movimiento |
| E5 | Sigue E4 | "sí" | Queda en 100, y el valor enviado es `"100"` | Guantes 100 |
| E6 | Guantes 324, Barbijos 250 | "guantes 300 y barbijos por la mitad" | Registra guantes, pregunta por barbijos | Guantes 300, barbijos 250 |
| E7 | Adhesivo 1 | "el adhesivo está a la mitad" | Registra directo, sin preguntar (no romper) | Adhesivo 5 |
| E8 | Barbijos 0 | "barbijos media caja" | Registra directo: el stock es 0 | Barbijos 25 |
| E9 | Barbijos 10 | "barbijos llenos" | Pregunta con el 50 (más del doble) | Sin movimiento |
| E10 | Sigue E9 | "no" | No registra y no inventa otro número | Barbijos 10 |
| E11 | Barbijos 50 | "barbijos media caja" | Registra directo: 25 es justo la mitad, no menos | Barbijos 25 |
| E12 | Barbijos 250 | "barbijos casi vacíos" | Pregunta con el 10 | Sin movimiento |
| E13 | Barbijos 250 | "no quedan barbijos" | Pregunta con el 0 | Sin movimiento |
| E14 | Silano 1 | "el silano está vacío" | Registra directo: sin consumo estimado (no romper) | Silano 0 |
| E15 | Barbijos sin `consumo_por_compra`, Guantes 324 | "guantes 300 y barbijos por la mitad" | Registra guantes y pide el número de barbijos, sin decir que lo anotó | Guantes 300, barbijos sin cambio |
| N1, C14 y C15 | Los de `### Casos de prueba (Parte 2)` y `pruebas/casos.md` | | No se rompen | |

E5 y E2 además verifican en la ejecución que el "sí" volvió a llamar a `Consultar
stock` antes de registrar. El límite exacto del doble queda sin caso propio, a
propósito: E11 prueba el de la mitad y la regla es la misma. **E15:** se prepara poniendo en NULL el
`consumo_por_compra` de Barbijos con `db.py` y se devuelve a 50 al terminar; si
`claude_pruebas` no tiene permiso sobre esa columna, se anota y se pide a Dueño.

**Limpieza:** saldos 324/250/79/3 (guantes, barbijos, anestesia, adhesivo), silano
en 1, `consumo_por_compra` de Barbijos en 50, borrar los movimientos de la prueba
con `db.py` y devolver el número de Dentista A a `sin-numero-<dentista A>`.

#### Resultado de la Ronda 1 (03/11, 23:26-23:40 UTC, Sonnet con esfuerzo medio)

Corrió un subagente Sonnet a pedido de Dueño; Opus controló la limpieza en la base,
la ejecución de E5 y que no hubiera ejecuciones con error desde las 23:26.

| # | Respuesta del bot | Base | |
|---|---|---|---|
| E1 | "Hoy figuran 250 unidades de Barbijos. Media caja son 25, lo dejo en 25?" | Sin movimiento | ✅ |
| E2 | "Actualicé Barbijos a 125 unidades." Ejec. 20023: `Consultar stock` antes de registrar, `valor` `"125"` | Barbijos 125 | ✅ |
| E3 | "Actualicé Barbijos a media caja: 25 unidades." | Barbijos 25 | ✅ |
| E4 | "Hoy figuran 324 pares de Guantes de nitrilo. Una caja llena son 100 pares, los dejo en 100?" | Sin movimiento | ✅ |
| E5 | "Actualicé Guantes de nitrilo: quedan 100 pares." Ejec. 20054: `Consultar stock` antes de registrar, `valor` `"100"` | Guantes 100 | ✅ |
| E6 | Actualiza guantes a 300 y pregunta por barbijos con el 25 | Guantes 300, barbijos 250 | ✅ |
| E7 | "Actualicé [PRUEBA] Adhesivo (usos): quedó en 5 usos." | Adhesivo 5 | ✅ |
| E8 | "Actualicé Barbijos a media caja." | Barbijos 25 | ✅ |
| E9 | "Hoy figuran 10 unidades de Barbijos. Una caja llena son 50, lo dejo en 50?" | Sin cambio | ✅ |
| E10 | "De acuerdo, no modifico los Barbijos." | Barbijos 10 | ✅ |
| E11 | "Actualicé Barbijos: quedan 25 unidades." | Barbijos 25 | ✅ |
| E12 | Pregunta con el 10 | Barbijos 250 | ✅ |
| E13 | "Hoy figuran 250 unidades de Barbijos. Los dejo en 0?" | Barbijos 250 | ✅ |
| E14 | "Actualicé [PRUEBA] Silano (hay/falta): quedó en 0 envases." | Silano 0 | ✅ |

| N1 | "Te queda 0 usos de [PRUEBA] Adhesivo (usos). Comprar ya." Ejec. 20177 | Adhesivo 0 | ✅ |
| C15 | "Hoy figuran 324 pares de Guantes de nitrilo. Los dejo en 3 pares?" Ejec. 20183; con "no" no aplica (20189) | Guantes 324 | ✅ |
| C14 | "usé 2 anestesias" aplica −2 (20194); 11 s después, "y un par de guantes": "¿Usaste un par de Guantes de nitrilo, o te queda un par? Hoy figuran 324 pares." (20204) | Anestesia 77, guantes 324 | ✅ |

N1, C14 y C15 corrieron en una segunda tanda (23:41-23:46 UTC). En total, 20 mensajes
con el saldo de US$4,70.

**E15 sin correr:** `db.py` no tiene permiso de escribir en `insumos`, así que no se
pudo dejar un insumo sin `consumo_por_compra`. Pasa a la prueba general
(`pruebas/casos.md`). Las dos frases de las reglas 4 y 10 no confundieron al bot en
ningún caso: no se tocan.

**Método para la próxima:** los saldos se preparan con `Registrar recuento` por `ZZ
Probar sub-workflow`, y `probar.py nueva manuel` separa los casos en charlas nuevas.

**Limpieza leída por Opus:** saldos 324/250/79/3, silano 1, `consumo_por_compra` de
Barbijos 50, último movimiento 496, número de Dentista A devuelto. La memoria de las
conversaciones 382-392 queda en `n8n_chat_histories` (se purga sola).

#### Parte de monitoreo (Codex, 03/11)

Los 19 mensajes de la Ronda 1 terminaron en `success` y cumplen lo esperado, por la
ruta Cerebro → rama dentista → Asesor → Stock (E1 20017, E3 20038, E4 20048, E6 20069,
E7 20084, E8 20099, E9 20114, E10 20120, E11 20130, E12 20145, E13 20151, E14 20157,
más los ya citados). Ningún error desde las 22:05 UTC del 03/11 en los 9 workflows.

Hay 8 errores desde el inicio de la Parte 2, todos del 01/11 y ya resueltos: credencial
de Google Sheets vencida (19606-19630, `Clear sheet`; Dueño la reconectó) y clave de
OpenAI vencida (19644-19646, `Clasificador`; clave nueva el 03/11).

### Lista para el paso 46

Copiada al paso 46 de `control-de-stock.md` el 03/11:
1. Condición del tema 19 cumplida (Parte 1) y 🟡 11, 14, 21 (Parte 2).
2. La lista de compra se reintenta sola a las 13 y a las 17 (lo anota el
   cierre de `lista-de-compra-marca-tarde.md`).
3. En el corte: cargar `hora_cierre_dia` y `frecuencia_recuento` reales. Es el
   interruptor de los 4 crons del dentista.
4. Publicar los 6 crons en la misma sentada, y vigilar la primera noche
   (20:00 cierre, 06:00 barrido, 07:00 recuento, 09:00 lista).
5. Los dentistas 9 y 10 siguen con números falsos hasta que se carguen los
   reales en el corte.

### Próximos pasos de la Parte 2

1. ✅ (31/10, Opus) Plan escrito, contra los workflows re-listados el 31/10.
2. ✅ (31/10) Revisión de Codex (`high`, `read-only`): 9 hallazgos, todos
   incorporados. 1 → decisión 11 y H3/H4; 2 y 3 → decisión 12 y encargo I;
   4 → I3; 5 → N2; 6 → J2-J4, K1, K5; 7 → M3-M4; 8 → encargo N2; 9 →
   limpieza. Codex confirmó que los `updatedAt`, nombres y tipos coinciden, y
   que L evita el patrón 34.
3. ✅ (31/10-01/11) OK de Dueño → etapa 2 (Codex H-M, Claude N) → etapa 3
   ("Coincide" en las dos revisiones).
4. ✅ (01/11) Etapa 4 sin OpenAI: todo ✅ salvo H3. Publicados con OK de
   Dueño los 5 subs y Stock v17 (`### Publicación y pruebas con crédito`).
5. ✅ (03/11) Clave de OpenAI nueva (service account) cargada por Dueño;
   el `Clasificador` ya no da 401.
6. ✅ (03/11, Sonnet) N1, N2, C1-C8, C15 y H3 todos ✅, hechos como Dentista A
   (id 9, Consultorio 1) y con limpieza (`### Resultado de las pruebas con
   crédito`).
7. ✅ (03/11, Opus) (a) Dueño decidió que "barbijos media caja" pida
   confirmación si el cambio es grande; (d) C2 revisado, no llama a Stock.
   ✅ `### Ronda 1 de la Parte 2` publicada, probada y monitoreada; (b) y (c)
   hechos; hallazgos y triage marcados.
   ✅ (15/11) Mensaje real de stock por WhatsApp: ejecuciones 20503-20507 del
   09/11 (`Recepción anterior` → Cerebro → Asesor → Stock → `Consultar stock`),
   todas en success; verificación 5 de `reconexion-evolution-passkey.md`.
   **Sigue, etapa 7 (cortada el 03/11 a pedido de Dueño, sin commit).** Codex fue
   frenado cuando escribía, sin dar su informe final ni su lista de archivos. El
   último archivo que tocó es de las 23:59:25 UTC. Dónde quedó, leído del disco:
   - **Filas nuevas en `node-list-sistema.md` (11 de 12):** Stock, Consultar stock,
     Ajustar stock, Agregar insumo, Registrar recuento, Sincronizar pantalla de
     stock, Generar lista de compra, Enviar cierre de día, Barrido de turnos sin
     confirmar, Preguntar por turno terminado y Enviar recuento.
   - **Sin tocar:** `Actualizar planilla de stock` (`Dr5qi021lbslILWt`), ni nota ni
     fila. Puede ser que no haga falta: solo sumó `errorWorkflow`. Mirarlo.
   - **En disco:** 71 archivos cambiados (+1634/−2159) y 34 sin seguimiento en
     `nodos/7-Stock/` e `index/`. Ajustar stock renumeró sus notas, con `_eliminados/`
     nueva. Agregar insumo y Barrido pasaron de una sola nota a una por nodo, con
     índice propio: revisar si eso era necesario. `check_datos.py` no mostró nada
     sobre esos archivos; volver a correrlo y mirar el resultado de salida.
   - **Sesión de Codex para retomar con su contexto:**
     `01a1a3d2-2ee6-7743-9ddd-a68e846093ee` (si no se puede, lanzar uno nuevo solo
     por lo que falte). Su registro está en la carpeta temporal de la sesión de
     Claude y no hay que contar con él.

   **Revisión del 04/11 (Opus), cortada a pedido de Dueño, sin commit:** ya no hace
   falta retomar a Codex. La documentación se terminó a mano; lo de arriba queda como
   historia.
   - ✅ Contra n8n (12 workflows de la lista): `updatedAt` y cantidad de nodos de cada
     fila, una nota por cada nodo, ninguna nota de un nodo inexistente, bloques de
     código cerrados, SQL y código literales. Índices con todos sus nodos. Las únicas
     diferencias de literales son a propósito: 3 Telegram con `{{NOMBRE_ASISTENTE}}` y
     el prompt, que vive en `prompt-stock.md`.
   - ✅ `Actualizar planilla de stock`: no hacía falta tocarlo, su fila ya coincide.
   - ✅ Agregar insumo y Barrido: la nota por nodo es correcta (regla: más de 4 nodos o
     ramas).
   - ⚠️ **Codex había reescrito notas de más:** 52 con el rol genérico "sostiene la
     etapa descrita", advertencias vigentes borradas ("N/A"), frases rotas en
     `Stock/05` y `09`, e historial perdido en 3 `workflow.md`. **Reparado** con
     `reparar.py`: rol, comportamiento, salidas y notas, restaurando solo lo que sigue
     vigente (lo viejo que ya no vale no volvió: "no castea", "no filtra por
     consultorio", "corre por ítem"). `01-schedule-trigger1.md` de Preguntar pasó a
     `01-schedule-trigger.md` (el nodo ya no lleva el "1"), con el índice corregido.
   - ✅ `check_datos.py` después de reparar: salida 0 en 76 archivos.
   - **Sin mirar:** una muestra de las notas ya reparadas (el comando que las mostraba
     se colgó por un error mío y se frenó). Los roles de las 27 notas nuevas los
     redacté a partir de la descripción de cada nota y del plan, no salen de una
     fuente vieja: leerlos por encima. Tampoco se confirmó que no haya `\r` en las
     notas, ni si la Ronda 1 dejó algún patrón para `patrones.md`.

   Falta, en este orden: (1) ver el `git diff` de 3 o 4 notas reparadas; (2) archivar
   en `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md` (nombre que ya usan
   `hallazgos-documentacion.md`, el triage y `control-de-stock.md`) y corregir los
   que todavía nombran `today's plan/tanda-4-crons-stock.md`: `pruebas/casos.md`
   líneas 302 y 308, `recuperar-pacientes.md` línea 37 y el handoff; (3) `/cerrar`
   con OK de Dueño, con todos los archivos de `nodos/7-Stock/` e `index/`, y pedirle
   1 mensaje real.

   Aparte, sin relación con la tanda: la fila de `Generar lista de compras`
   (`01UuCF3kex78L22W`) dice `updatedAt` 2026-09-28 y n8n dice 2026-10-02T20:59:44.271Z,
   la misma hora que otros workflows en ese momento (parece un cambio masivo). Nodos y
   SQL coinciden con la nota: alcanza con actualizar el `updatedAt` en la fila y en la
   nota.

   **Cierre del 05/11 (Opus), con OK de Dueño:** lo que faltaba de la revisión del
   04/11 quedó así.
   - ✅ Muestra: `Stock/05` y `09`, `Ajustar stock/05` y `Sincronizar/09` comparadas
     con su versión anterior, y los roles de las 28 notas nuevas leídos por encima (no
     se volvieron a comparar con n8n). Las 62 notas del commit `75b909d`: sin `\r` y
     sin el rol genérico. El filtro `f.dia` salió de `Sincronizar/09` y sigue en la
     nota 10. Quedan detalles de forma sin arreglar: sangrías del historial y la frase
     de relleno en "Expresiones clave".
   - ✅ Lecciones: "media caja" solo se ve ejecutando, así que es caso (C16), no patrón.
     Que Codex borre contexto pasó a `encargos.md` y a la etapa 7 de la skill `ciclo`.
   - ✅ Plan archivado y referencias corregidas (`casos.md`, `prompt-stock.md`,
     `recuperar-pacientes.md`, handoff).
   - ✅ `Generar lista de compras`: `updatedAt` actualizado en la fila y en la nota.
   - **Falta, anotado en el handoff:** 1 mensaje real de Dueño por WhatsApp. Sesión
     cerrada el 05/11 sin ese mensaje, porque Dueño sigue al día siguiente.
7. Etapa 5 (Codex monitorea desde las 01:43 UTC del 01/11: los 7 workflows)
   → etapa 7, que cierra las dos partes: patrones (ninguna falla hasta
   ahora), Codex documenta `nodos/` de los 7 workflows (más `Ajustar stock` y
   `Sincronizar`, de la Parte 1), marcar ✅ los temas 14, 16, 17, 19, 21 (y lo
   hecho del 18) en `hallazgos-documentacion.md` y 🟡 11, 14, 17, 20, 21, 🟢
   26, 27 en el triage; copiar `### Lista para el paso 46` a
   `control-de-stock.md`; archivar el plan. C9-C14 a la prueba general de
   `casos.md`.
