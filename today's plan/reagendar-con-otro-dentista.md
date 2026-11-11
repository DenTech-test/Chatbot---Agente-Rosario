> **Tamaño:** M · **Construye:** Codex · **Etapa actual:** 1. Planificar (31/10: revisión de Codex, 14 puntos, incorporada; falta OK de Dueño al encargo)
> - [ ] 1 Planificar (falta: OK de Dueño al encargo; OK de Dueño a la secuencia 31/10; revisión de Codex 31/10 ✅)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Reagendar turno` (`ffX2QZ5G98mx0J4U`, `updatedAt` 2026-10-28T02:48:35.015Z, re-listado 31/10 sin cambios; el borrador tiene el 🟠 4 sin publicar) · `Cerebro del agente` (`5ap95dap1xBGUVTw`, solo prompt y la tool `Call 'Reagendar turno'`, parte B). Se usan sin cambios `Agendar turno` (`mzjO31ZGj9opz0d4`, `updatedAt` 2026-10-29T05:23:23.589Z, borrador de obra social con `como_particular` sin publicar) y `Cancelar turno` (`PG4C3sSwatVgIMjx`, `updatedAt` 2026-10-25T22:53:14.246Z, sin borrador). Los `updatedAt` se re-listan al arrancar la etapa 2.

## Secuencia (OK de Dueño, 31/10)

Dueño pidió dejarlo listo como "plantilla", aunque obra social no esté
publicada. **Este arreglo no depende de valores de la clínica**: no hay
nada que la clínica tenga que contestar. Vale para todas las clínicas con
más de un dentista. Por eso "plantilla" acá significa dejarlo construido y
probado sin que el bot lo use, y prenderlo publicando el prompt.

- **Parte A, `Reagendar turno`:** ahora se planifica y revisa. Se construye
  cuando estén publicadas las tandas que ya tienen borrador o tocan este
  workflow: 🟠 4 de `Archivo/Agendar turno/planes/2026-11-11-arreglos-auditoria-26-10.md` (borrador de este mismo
  workflow) y tanda 1 de turnos de `triage-pendientes-2026-10-29.md`
  (toca `Cancelar turno`, que este plan llama), y la tanda de obra social
  publicada en `Agendar turno` (el input `como_particular` solo existe en
  su borrador; sin publicarlo, el `Call` no lo puede mapear). n8n tiene un solo borrador
  por workflow: construir encima de un borrador ajeno mezcla dos tandas.
  El cambio es aditivo: con `nuevo_dentista_id` vacío hace lo de hoy.
  Publicado, no cambia nada para el bot hasta la parte B.
- **Parte B, Cerebro:** se arma encima de v43 cuando esté publicada (si no,
  entra como v44 sobre el borrador de v43, en la misma tanda de prueba con
  OpenAI). Es la que "prende" la función.

# Reagendar un turno pasándolo a otro dentista

## Contexto

Salió en la revisión de Codex de `obra-social.md` / `asignar-dentista.md`
(29/10, punto 4) y lo confirmé leyendo n8n el mismo día. **Es un problema
que ya existe hoy**, no lo trae la tanda nueva.

- El prompt del Cerebro, pipeline 4, paso 5: si la hora nueva está ocupada,
  hace el chequeo cruzado con los otros dentistas y ofrece todo junto ("a
  las 17 con Dentista A no hay, pero está Dentista B").
- `Reagendar turno` recibe solo `cliente_id`, `turno_id`, `nueva_fecha` y
  `nueva_hora_inicio`. `Revalidar slot libre` revisa con
  `$('Traer turno').item.json.dentista_id` (el dentista original) y
  `Actualizar turno` cambia solo fecha y horas.

Ejemplo: Juan tiene turno con Dentista A el martes a las 10 y pide pasarlo
al jueves a las 17. Dentista A está ocupado, el bot ofrece "las 17 con
Dentista B" y Juan dice "dale". La herramienta revisa las 17 del jueves
**con Dentista A**, ve que está ocupado y vuelve "ese horario ya no está
disponible": el bot se disculpa por algo que él mismo ofreció. No vi una
ejecución real con este caso; sale de cómo está armado el workflow.

**Mientras tanto** (decidido el 29/10 con Dueño): en la tanda de obra
social + asignar dentista, el pipeline 4 deja de ofrecer otro dentista
(`obra-social.md`, `## Encargo conjunto`, paso 5). Este plan es el arreglo
completo, para después.

## Alcance

- Entra: que el paciente pueda mover su turno a otro dentista desde el
  chat, con un solo "sí"; los dos dentistas avisados; los dos calendarios
  bien; la renegociación cerrada si venía de un bloqueo.
- No entra: lo mismo del lado del dentista (`Reagendar turno (dentista)`);
  cambiar de tratamiento al reagendar.

## Decisiones (con el porqué)

### 1. Pasar a otro dentista = sacar el turno nuevo y cancelar el viejo, dentro de `Reagendar turno`

Con un input nuevo opcional `nuevo_dentista_id` (string, vacío = como hoy):
si viene y es distinto del dentista del turno, el workflow llama a
`Agendar turno` (mismo paciente y tratamiento, el dentista nuevo, la fecha
y hora nuevas) y, **solo si salió bien**, llama a `Cancelar turno` con el
viejo. Si no viene, el camino de hoy queda igual.

Por qué, frente a cambiar el `dentista_id` del mismo turno:
- El evento de Calendar vive en el calendario del dentista viejo.
  `Sincronizar turno con Calendar` solo conoce el calendario del dentista
  actual: un `PATCH` con el id del evento viejo en el calendario nuevo
  falla. Habría que borrar en uno y crear en otro, y deshacer todo eso si
  algo falla a mitad de camino.
- `Agendar turno` y `Cancelar turno` ya revalidan el horario, sincronizan
  Calendar, avisan al dentista y dejan el historial en `turnos_eventos`.
  Se reusan tal cual, sin tocarlos.
- El orden (primero sacar, después cancelar) hace que si algo falla el
  paciente nunca se quede sin turno: lo peor es tener los dos un momento.

### 2. Si se saca el nuevo pero falla cancelar el viejo

El workflow reintenta la cancelación (los reintentos que ya tiene
`Cancelar turno`) y, si igual falla, avisa por Telegram (mismo canal que
"Falló la sincronización con Calendar") y le devuelve al bot `disponible: true`
con `aviso: 'quedaron_dos_turnos'`. El bot le dice al paciente que el turno
nuevo quedó y que el viejo lo da de baja la clínica.

Por qué: el turno nuevo existe de verdad; decir "no se pudo" sería falso
(patrón "error no capturado tira la respuesta"). Que queden dos turnos es
raro y lo arregla una persona con el aviso.

### 3. El bot lo pide con un solo "sí"

Pipeline 4, paso 6: "¿te paso el turno del martes 10 con Dentista A al
jueves 17 con Dentista B?". Con el "sí", una sola llamada a `Reagendar
turno` con `nuevo_dentista_id`. El paso 5 vuelve a ofrecer otros dentistas
(y en `mismo_dentista`, en el orden de la decisión 4 de
`asignar-dentista.md`).

### 4. Los avisos

Salen solos de las dos llamadas: el dentista nuevo recibe "sacó turno con
vos" (`Agendar turno`) y el viejo "canceló su turno" (`Cancelar turno`), con
la regla de las 24 h de `Avisar cambio al dentista`. Queda como mejora
opcional que el mensaje diga "lo pasó a Dentista B"; no hace falta para
que funcione.

### 5. Renegociación

**Verificado 31/10 en n8n:** `Cancelar turno` **no toca**
`renegociaciones_activas`. Además marca `es_renegociacion` solo si
`origen === 'sistema'`, y ese mismo `origen` va a `modificado_por`. Por
eso no se le pasa `sistema`. El camino nuevo cierra la renegociación del
turno viejo con la misma consulta de `Cerrar renegociación si corresponde`
(`UPDATE ... WHERE turno_id = <viejo> AND estado = 'pendiente'`), después
de cancelar el viejo. Así, si el bot vuelve a hablar, no hay una
renegociación abierta sobre un turno cancelado. El dentista viejo recibe
"canceló", no "renegoció". Es aceptable porque el bloqueo lo hizo él.

### 6. Lo que salió de leer `Agendar turno` y `Cancelar turno` (31/10, con la revisión de Codex)

- **Obra social del turno nuevo = la ficha actual del paciente.** No se
  copia la del turno viejo. El trigger `turnos_copiar_obra_social`, ya
  aplicado en la base, completa la obra social al insertar o reactivar un
  turno con la que tiene hoy el paciente. `Sincronizar turno con Calendar`
  (borrador de obra social) pone esa misma en la descripción del evento.
  Copiar la del viejo después dejaría la base y Calendar con datos
  distintos, y la copia corre recién después de sincronizar. Solo cambia
  algo si el paciente cambió de obra social después de sacar el turno, y
  en ese caso la actual es la correcta: el turno nuevo es un turno nuevo.
  `particular` sí se respeta, pasando `como_particular` a `Agendar turno`.
  Así no queda nada que copiar ni que pueda fallar, y con obra social
  apagada no cambia nada. Cuando se prenda, funciona sin construir de nuevo.
- **Quién filtra por obra social:** hoy el prompt (verificado por Codex).
  Dueño decidió el 31/10 pasarlo al código: Ronda 1 de `obra-social.md`.
  `Consultar disponibilidad` filtra y `Agendar turno` rechaza un dentista
  incompatible, los dos contra la obra social **actual** del paciente (la
  misma que va a tener el turno nuevo, punto anterior). Este plan lo
  hereda sin hacer nada: llama a `Agendar turno`. Va como caso R12 (con
  obra social prendida, dentista nuevo que no la toma →
  `no_toma_obra_social`, el viejo sigue igual).
- **`Agendar turno` no devuelve el id del turno nuevo.** El camino nuevo
  lo busca (`Buscar turno nuevo`) antes de cancelar el viejo: si no lo
  encuentra, **no cancela**. La búsqueda va por paciente, dentista nuevo,
  tratamiento, fecha, hora y `confirmado`. Que aparezca otro turno que no
  sea el recién creado es casi imposible: `Agendar turno` no deja dos
  turnos confirmados para el mismo dentista a la misma hora. Si
  `Agendar turno` reactivó un turno en `error` (`Reactiva turno
  existente`), ese turno es justamente el nuevo, y la búsqueda lo
  encuentra igual. No se toca `Agendar turno` porque tiene la tanda de
  obra social abierta.
- **Fallas a mitad de camino, comprobando qué quedó guardado.** Si un
  sub-workflow falla, falla el nodo que lo llama, y sin `onError` cae
  todo `Reagendar turno` (patrón "error no capturado tira la
  respuesta"). Una falla puede llegar **después** de guardar: `Agendar
  turno` puede haber insertado el turno y `Cancelar turno` puede haber
  cancelado el viejo. Por eso, en cada salida de error, el camino nuevo
  mira la base antes de contestar:
  - falla `Agendar turno` → busca el turno nuevo. Si no está, contesta
    "no se movió nada". Si está, no cancela el viejo: avisa por Telegram
    para que una persona revise y contesta como "quedaron dos turnos";
  - falla `Cancelar turno` → mira el estado del viejo. Si quedó
    `cancelado`, sigue como éxito y avisa por Telegram (puede quedar un
    evento de Calendar sin borrar). Si no, avisa "quedaron dos turnos";
  - falla cerrar la renegociación → avisa por Telegram (una renegociación
    `pendiente` sobre un turno cancelado secuestra mensajes) y contesta
    éxito, porque el turno sí se movió (patrones 20 y 39).
- **El sillón compartido.** El `Revalidar slot libre` de `Agendar turno`
  cuenta los turnos de todo el consultorio y no excluye el turno viejo
  (el de `Reagendar turno` sí). Si el turno nuevo pisa el horario del
  viejo y los dos dentistas comparten consultorio, `Agendar turno`
  contesta "no disponible". Ejemplo: Juan tiene las 10 con Dentista A y
  pide las 10:30 con Dentista B, del mismo sillón. Se acepta como límite:
  es raro, y la respuesta es correcta del lado seguro (no se pierde el
  turno). Va como caso R7.
- **Recordatorios:** si `Agendar turno` inserta, el turno nace con los
  dos `recordatorio_*` en `false`. Si reactiva un turno en `error`, no los
  toca. Igual quedan en `false`, porque un turno en `error` nunca estuvo
  confirmado y no recibió recordatorios. Va como caso R10. El pendiente
  "Reagendar no reinicia los recordatorios" (triage, tanda 1) es del
  camino de hoy, no de este.
- **Avisos:** `Agendar turno` avisa "agendó" al nuevo y `Cancelar turno`
  "canceló" al viejo, los dos con `waitForSubWorkflow: false` y
  `onError: continue`. No hay que agregar avisos al dentista.

## Encargo, parte A: `Reagendar turno` (31/10, revisado por Codex)

Se construye sobre el borrador **cuando estén publicados el 🟠 4, la
tanda 1 de turnos y `Agendar turno` de la tanda de obra social** (ver
`## Secuencia`). Todo nodo nuevo va **abajo** de los de hoy en el lienzo
(y ≥ 0; los de hoy están entre y = -688 y y = -224), de izquierda a
derecha desde x = 1120.

Ajustes comunes:
- **Postgres** (2.6, `executeQuery`): credencial `Postgres account` (la de
  los nodos de hoy), `retryOnFail: true`, `maxTries: 3`,
  `waitBetweenTries: 3000`.
- **Telegram** (1.2, `resource: message`, `operation: sendMessage`):
  credencial `Aviso de errores` y el mismo `chatId` que `Avisar fallo de
  borrado en Calendar` de `Cancelar turno` (copiarlo de ahí, no escribirlo
  a mano), `onError: continueRegularOutput`.
- **Execute Workflow** (1.3): `source: database`, `workflowId` en modo
  `id`, `mode: once`, `options.waitForSubWorkflow: true`,
  `onError: continueErrorOutput`, `mappingMode: defineBelow`.
- **Set** (3.4): `mode: manual`, `includeOtherFields: false`.
- Abreviaturas de esta lista: `T` = `$('Reagendar turno').item.json` (el
  trigger) y `V` = `$('Traer turno').item.json`.

**Cambios en nodos de hoy**
1. Trigger `Reagendar turno`: suma el input `nuevo_dentista_id`, tipo
   `string`. Los 4 de hoy quedan igual.
2. `Traer turno`: suma `t.obra_social` al `SELECT`. Nada más cambia.
3. Conexión: la salida true de `¿Turno es futuro?` ya **no** va a
   `Revalidar slot libre`: va a `¿Cambia de dentista?`.

**Nodos nuevos**
4. `¿Cambia de dentista?` (If 2.3, `typeValidation: strict`; Codex
   verificó que acepta la expresión). Condición booleana `true` sobre
   `={{ String($('Reagendar turno').item.json.nuevo_dentista_id ?? '').trim() !== '' && Number($('Reagendar turno').item.json.nuevo_dentista_id) !== Number($('Traer turno').item.json.dentista_id) }}`.
   - false → `Revalidar slot libre` (camino de hoy, sin cambios).
   - true → `Call 'Agendar turno'`.
5. `Call 'Agendar turno'` (Execute Workflow), `workflowId` =
   `mzjO31ZGj9opz0d4`. Inputs:
   - `cliente_id` = `={{ T.cliente_id }}`;
   - `dentista_id` = `={{ Number(T.nuevo_dentista_id) }}`;
   - `tratamiento_id` = `={{ V.tratamiento_id }}`;
   - `fecha` = `={{ T.nueva_fecha }}`;
   - `hora_inicio` = `={{ T.nueva_hora_inicio }}`;
   - `como_particular` = `={{ V.obra_social === 'particular' ? 'true' : '' }}`.
   - Salida normal → `¿Agendó?`. Salida de error → `Comprobar turno nuevo tras error`.
6. `¿Agendó?` (If 2.3): `={{ $json.disponible === true }}` booleano `true`.
   - true → `Buscar turno nuevo`.
   - false → `Responder no se pudo pasar`.
7. `Responder no se pudo pasar` (Set): `disponible` = false (boolean),
   `mensaje` = `={{ $json.mensaje }}`, `motivo` =
   `={{ $json.motivo || 'no_disponible' }}`. Fin.
8. `Responder error al pasar` (Set): `disponible` = false, `motivo` =
   `error_agendar`, `mensaje` = "Tuve un problema para sacar el turno con
   el otro dentista, no se movió nada. Probá de nuevo en un momento." Fin.
9. `Buscar turno nuevo` (Postgres, `alwaysOutputData: true`,
   `onError: continueErrorOutput`):
   `SELECT id FROM turnos WHERE cliente_id = $1 AND dentista_id = $2 AND tratamiento_id = $3 AND fecha = $4::date AND hora_inicio = $5::time AND estado = 'confirmado' ORDER BY created_at DESC LIMIT 1`.
   `queryReplacement` =
   `={{ [$('Reagendar turno').item.json.cliente_id, Number($('Reagendar turno').item.json.nuevo_dentista_id), $('Traer turno').item.json.tratamiento_id, $('Reagendar turno').item.json.nueva_fecha, $('Reagendar turno').item.json.nueva_hora_inicio] }}`.
   - Salida normal → `¿Encontró el turno nuevo?`. Salida de error → `Avisar quedaron dos turnos`.
10. `¿Encontró el turno nuevo?` (If 2.3): `={{ Number.isInteger(Number($json.id)) && Number($json.id) > 0 }}` booleano `true`.
    - true → `Call 'Cancelar turno'`.
    - false → `Avisar quedaron dos turnos` (`Agendar turno` dijo que sí y
      no se encuentra el turno: no se cancela el viejo).
11. `Call 'Cancelar turno'` (Execute Workflow), `workflowId` =
    `PG4C3sSwatVgIMjx`. Inputs: `turno_id` = `={{ T.turno_id }}`,
    `cliente_id` = `={{ T.cliente_id }}`, `origen` = `paciente`.
    - Salida normal → `Cerrar renegociación del turno viejo`. No lleva If:
      `Cancelar turno` solo devuelve `cancelado: false` cuando el viejo ya
      no estaba vigente, y en ese caso el paciente también queda con un
      solo turno.
    - Salida de error → `Comprobar turno viejo`.
12. `Cerrar renegociación del turno viejo` (Postgres, `alwaysOutputData:
    true`, `onError: continueErrorOutput`): la misma consulta que `Cerrar
    renegociación si corresponde` (`UPDATE renegociaciones_activas SET
    estado = 'resuelta', updated_at = now() WHERE turno_id = $1 AND estado =
    'pendiente' RETURNING id`), `queryReplacement` =
    `={{ [$('Reagendar turno').item.json.turno_id] }}`.
    - Salida normal → `Responder éxito con otro dentista`. Salida de error → `Avisar renegociación abierta`.
13. `Responder éxito con otro dentista` (Set): `disponible` = true,
    `mensaje` = "Turno pasado al otro dentista con éxito.", `dentista_id`
    = `={{ Number($('Reagendar turno').item.json.nuevo_dentista_id) }}`
    (number), `turno_id` = `={{ $('Buscar turno nuevo').item.json.id }}`
    (number). Fin.
14. `Comprobar turno viejo` (Postgres, `alwaysOutputData: true`,
    `onError: continueErrorOutput`): `SELECT estado FROM turnos WHERE id = $1`,
    `queryReplacement` = `={{ [$('Reagendar turno').item.json.turno_id] }}`.
    - Salida normal → `¿Viejo cancelado?`. Salida de error → `Avisar quedaron dos turnos`.
15. `¿Viejo cancelado?` (If 2.3): `={{ $json.estado === 'cancelado' }}` booleano `true`.
    - true → `Avisar cancelación a medias`.
    - false → `Avisar quedaron dos turnos`.
16. `Avisar cancelación a medias` (Telegram), texto:
    `=Reagendar turno: el turno {{ $('Reagendar turno').item.json.turno_id }} quedó cancelado al pasarlo a otro dentista, pero Cancelar turno falló después. Revisá si quedó su evento en Calendar.`
    → `Cerrar renegociación del turno viejo`.
17. `Avisar renegociación abierta` (Telegram), texto:
    `=Reagendar turno: el turno {{ $('Reagendar turno').item.json.turno_id }} se pasó a otro dentista, pero no se pudo cerrar su renegociación pendiente. Cerrala a mano en renegociaciones_activas.`
    → `Responder éxito con otro dentista`.
18. `Avisar quedaron dos turnos` (Telegram), texto:
    `=Reagendar turno: un paciente pasaba el turno {{ $('Reagendar turno').item.json.turno_id }} al dentista {{ $('Reagendar turno').item.json.nuevo_dentista_id }} ({{ $('Reagendar turno').item.json.nueva_fecha }} {{ $('Reagendar turno').item.json.nueva_hora_inicio }}) y quedó a mitad. Puede tener dos turnos confirmados: revisá la base y Calendar y dejá uno solo.`
    → `Responder éxito con aviso`.
19. `Responder éxito con aviso` (Set): `disponible` = true, `aviso` =
    `quedaron_dos_turnos`, `mensaje` = "El turno nuevo quedó confirmado.
    El anterior no se pudo dar de baja todavía: decile al paciente que la
    clínica lo revisa y lo da de baja." Fin.
20. `Comprobar turno nuevo tras error` (Postgres): la misma consulta,
    `queryReplacement` y ajustes que `Buscar turno nuevo` (punto 9).
    - Salida normal → `¿Quedó el turno nuevo?`. Salida de error → `Avisar estado desconocido`.
21. `¿Quedó el turno nuevo?` (If 2.3): la misma condición que el punto 10.
    - true → `Avisar quedaron dos turnos` (el nuevo existe, el viejo no se
      cancela: lo resuelve una persona).
    - false → `Responder error al pasar`.
22. `Avisar estado desconocido` (Telegram), texto:
    `=Reagendar turno: falló Agendar turno al pasar el turno {{ $('Reagendar turno').item.json.turno_id }} al dentista {{ $('Reagendar turno').item.json.nuevo_dentista_id }} y no se pudo comprobar si se creó el nuevo. Revisá la base.`
    → `Responder error al pasar`.

En el encargo, `T.` y `V.` se escriben completos
(`$('Reagendar turno').item.json.` y `$('Traer turno').item.json.`).

**Qué no tocar:** el camino de hoy (de `Revalidar slot libre` a `Responder
éxito`), `Agendar turno`, `Cancelar turno`, `Avisar cambio al dentista`,
`Sincronizar turno con Calendar`. No publicar.

**Terminó cuando:** `n8n_validate_workflow` no da errores reales, toda
rama del camino nuevo termina en uno de los 5 Set de respuesta (7, 8, 13,
19 o el de hoy por la rama false del punto 4) y las 22 piezas están como
dice la lista.

## Encargo, parte B: Cerebro (después, encima de v43)

1. Tool `Call 'Reagendar turno'`: suma `nuevo_dentista_id` con
   `$fromAI('nuevo_dentista_id', '<descripción>', 'string', '')`. String
   y vacío por defecto, por la regla de `$fromAI`.
2. Prompt (Claude): pipeline 4, pasos 5-7, y la descripción de la tool.
   El paso 5 vuelve a ofrecer otros dentistas con la regla de asignación
   del pipeline 2. Sin regla propia de obra social: desde la Ronda 1 de
   `obra-social.md` (31/10) `Consultar disponibilidad` ya deja afuera a
   los que no toman la obra social del paciente, y `Agendar turno` rechaza
   un incompatible con `motivo: no_toma_obra_social`. `Responder no se pudo
   pasar` (punto 7) le pasa ese motivo al bot. El paso 6 pide un solo "sí" nombrando a los dos
   dentistas. El paso 7 lee `aviso: quedaron_dos_turnos` y lo dice en
   palabras simples.

## Verificación

**Parte A, sin OpenAI** (`ZZ Probar sub-workflow` sobre el borrador de
`Reagendar turno`):
- R1 sin `nuevo_dentista_id` → igual que hoy.
- R2 con otro dentista libre → turno nuevo confirmado con ese dentista,
  evento en su calendario, viejo cancelado y su evento borrado, avisos a
  los dos (si caen en 24 h). En `turnos_eventos`: un `creado` del nuevo y
  un `cambio_estado` del viejo, los dos con `origen = 'paciente'`. Los
  `recordatorio_*` del nuevo en `false`.
- R3 con otro dentista ocupado → "no disponible", el viejo sigue igual.
- R3b con otro dentista en un horario bloqueado, fuera de su horario de
  atención o ya pasado → "no disponible", el viejo igual.
- R4 con el mismo dentista en `nuevo_dentista_id` → camino de hoy.
- R5 falla de la cancelación → Telegram + `quedaron_dos_turnos`, el nuevo
  queda. Se fuerza en una **copia temporal** del workflow, con `Call
  'Cancelar turno'` apuntando a un `workflowId` que no existe. La copia
  se archiva al terminar.
- R6 turno viejo con renegociación `pendiente` → queda `resuelta`.
- R7 turno nuevo que pisa el horario del viejo, con los dos dentistas en
  el mismo consultorio → "no disponible", el viejo igual (límite aceptado,
  decisión 6). R7b lo mismo con dentistas de consultorios distintos →
  éxito.
- R8 obra social: paciente con una obra social en la ficha y el turno
  viejo con otra (o vacío) → el nuevo queda con la de la ficha, igual que
  la descripción del evento. Turno viejo `particular` → el nuevo queda
  `particular`.
- R9 falla de `Agendar turno` → `nueva_hora_inicio` = `25:99`: la consulta
  de `Revalidar slot libre` de `Agendar turno` tira error de tipo, sale por
  la salida de error, `Comprobar turno nuevo tras error` no encuentra nada
  → `error_agendar`, nada cambió.
- R10 reactivación: se siembra un turno en `error` con el mismo paciente,
  dentista nuevo, tratamiento, fecha y hora → `Agendar turno` lo reactiva,
  `Buscar turno nuevo` lo encuentra, el viejo se cancela y los
  `recordatorio_*` del reactivado están en `false`.
- R11 turno viejo inexistente o de otro paciente, con
  `nuevo_dentista_id` → "No encontré ese turno" (camino de hoy, antes de
  `¿Cambia de dentista?`).
- R12 (con la Ronda 1 de `obra-social.md` publicada, perfil `pide`):
  dentista nuevo que no toma la obra social del paciente →
  `no_toma_obra_social`, nada cambió; el mismo con turno viejo
  `particular` → se pasa.
- No romper: **`pruebas/casos.md` entero** (M), con los críticos 2-3
  veces, y los casos 3, 3b y 4 de `Archivo/Agendar turno/planes/2026-11-11-arreglos-auditoria-26-10.md` (🟠 4).
- Limpieza de `casos.md` al final: turnos de prueba, eventos de Calendar,
  renegociaciones sembradas y la copia temporal de R5.

**Parte B, con OpenAI** (prueba general): Juan mueve su turno a otra
hora que solo tiene otro dentista, dice "sí" una vez, y queda con el nuevo;
dentista que no toma su obra social → no se ofrece (con obra social
prendida); reagendar común (mismo dentista) igual que hoy; los críticos
2-3 veces.

## Revisión de Codex (31/10)

14 puntos, todos incorporados:
- obra social: trigger y Calendar (1, 2) → la ficha actual en vez de copiar;
- fallas silenciadas y comprobación de lo guardado (3, 4, 5) → ramas de
  error que miran la base y avisan;
- recordatorios al reactivar (6) → R10;
- búsqueda del turno nuevo (7) → suma `tratamiento_id` y explicación;
- filtro de obra social en el prompt (8) → parte B;
- `como_particular` sin publicar (9) → secuencia;
- parámetros incompletos (10) → encargo completo;
- regresión entera y casos faltantes (11) → R3b, R7b, R11 y `casos.md`
  entero;
- R9 que no fallaba (12) → hora inválida, y R5 con copia temporal;
- columna `origen` de `turnos_eventos` (13) → R2;
- If estricto (14) → confirmado, sin cambio.

## Próximos pasos

1. OK de Dueño al encargo.
2. Parte A: construir cuando estén publicados el 🟠 4, la tanda 1 de
   turnos (✅ publicada 31/10-01/11; re-listar el `updatedAt` de `Cancelar
   turno`, que cambió) y `Agendar turno` con obra social y su Ronda 1. Validar y probar R1-R11 sin
   OpenAI. Se puede publicar sola: el bot no la usa todavía.
3. Parte B: encima de v43 publicado (o como v44), en la tanda de prueba
   con OpenAI. Al publicarla, el pipeline 4 vuelve a ofrecer otros
   dentistas.
