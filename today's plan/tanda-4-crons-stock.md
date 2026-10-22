# Tanda 4: crons de Stock y arreglos pendientes (temas 14, 16, 17, 18, 19 y 21)

> **Estado (ciclo de trabajo, tamaño L: 10 workflows)**
> - [x] 1 Planificar (OK Dueño 2026-10-22) · [x] 2 Construir (Codex, 22/10; respaldos `<id>-2026-10-22-0019.json`; updatedAt nuevos 2026-10-22T03:21:41-03:22:15Z; decisiones fuera del encargo: solo posiciones de los 5 nodos nuevos) · [x] 3 Validar (vuelta 1: revisor Sonnet "Coincide"; `n8n_validate_workflow` solo falsos positivos de typeVersion; patrón 34 en `Insumos a recortar` → menor, hueco del encargo: Claude sacó `Avisar falla de insumos por telegram` → `Loop Over Items1`, la vuelta la da la rama normal con `{}` → total 0) · [~] 4 Probar (inicio 03:25 UTC 22/10; sueltos ✅ salvo S6; falta S6 y la bandeja con crédito, ver `## Resultado de las pruebas`) · [ ] 5 Monitorear · [ ] 7 Cerrar y aprender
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
