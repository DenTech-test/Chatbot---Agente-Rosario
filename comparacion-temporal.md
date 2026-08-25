# Comparación temporal — baseline documentado vs. estado real en n8n

## 1. Qué es este documento y cómo usarlo

Este es un documento de **solo lectura y solo comparación** — no diagnostica causas raíz ni propone fixes. Compara, para un conjunto de workflows de n8n, (a) el diseño **documentado/archivado** más reciente que se sabe que funcionaba bien, contra (b) el **estado real actual** de esos mismos workflows en n8n (consultado directo vía API el 2026-08-15).

Contexto de por qué existe: el dueño del proyecto (Dueño) aplicó un cambio ayer/hoy (2026-08-14/15) para resolver un bug de desincronización entre la base de datos y Google Calendar. Al hacerlo, tocó piezas que ya andaban bien, y ahora algunas cosas básicas que el bot ya sabía hacer funcionan peor que antes. Dueño va a pegar, a continuación de este documento, una lista separada de los problemas puntuales que quiere resolver. Tu tarea (quien lea esto en la otra conversación) es usar la comparación de abajo + esa lista de problemas para recomendar el mejor camino: revertir algo puntual, seguir iterando sobre lo ya construido, o una combinación.

Todos los IDs de workflow citados son los reales de la instancia de n8n de Dueño (confirmados con `n8n_list_workflows`/`n8n_get_workflow` el 2026-08-15).

## 2. Contexto del proyecto

Es un bot de WhatsApp para una clínica dental ({{CIUDAD}}, Argentina) que agenda, cancela y reprograma turnos, distinguiendo entre pacientes y dentistas (los dentistas actúan como "administradores": consultan su agenda, bloquean horarios, gestionan turnos de sus pacientes). Usa Supabase/Postgres como fuente de verdad del calendario y Google Calendar como espejo visual para cada dentista (un calendario por dentista, credencial OAuth2 compartida a nivel clínica).

Arquitectura: cada pieza es un **workflow n8n separado**, no ramas de un mismo canvas. Un "Cerebro del agente" atiende a pacientes; un "Asesor dentista" atiende a dentistas; ambos usan sub-workflows como "tools" de un AI Agent (LangChain) para agendar/cancelar/reagendar turnos, consultar disponibilidad, etc. Esto significa que un bug en un sub-workflow (ej. "Agendar turno") se propaga automáticamente a cualquier agente que lo use como tool, sin que ese agente haya sido tocado directamente.

## 3. Qué pasó — narrativa de los cambios recientes (fuente: `today's plan/latest.md` + `latest-proceso.md`)

**Incidente original (14/08):** Dueño agendó un turno; el sub-workflow "Agendar turno" falló por una credencial de Google Calendar vencida. El turno ya había quedado insertado en la tabla `turnos` (estado `confirmado`) porque el INSERT en base de datos corre **antes** de crear el evento en Google Calendar — sin retry ni rollback. Al reintentar el mismo horario después de arreglar la credencial, el bot dijo "ese horario ya está ocupado": el slot estaba tomado por un turno fantasma que nunca llegó a Calendar.

**Segundo incidente, mismo día, causa distinta:** mismo síntoma (turno fantasma bloqueando el slot), pero esta vez la causa fue un error de tipo: el nodo `Call 'Sincronizar turno con Calendar'` en "Agendar turno" mapeaba `turno_id: {{ $json.id }}` desde el resultado de `Insertar turno` (Postgres siempre devuelve `id` como **string**), pero el input `turno_id` del sub-workflow "Sincronizar turno con Calendar" está tipado `number` con conversión automática desactivada — la validación de tipos revienta **antes** de que el sub-workflow ejecute nada.

**Decisión de diseño:** Dueño eligió "todo-o-nada con reintentos" (retry automático + rollback si Calendar sigue fallando tras los reintentos) en vez de "DB como fuente de verdad + reconciliación por cron". Se creó un workflow nuevo, **"Sincronizar turno con Calendar"**, que concentra todo el manejo de Google Calendar (antes repetido en cada uno de los tres flujos de turnos) y que los tres llamadores (Agendar/Reagendar/Cancelar turno) invocan vía `Execute Workflow`. Este sub-workflow siempre termina de forma prolija y devuelve `sync_exitosa: true/false` — cada llamador decide qué hacer con su propia base de datos según ese resultado.

El tratamiento no es simétrico entre los tres flujos:
- **Agendar/Reagendar turno**: si Calendar sigue fallando tras los reintentos, se hace **rollback** (Agendar: marca el turno insertado con un estado que lo excluya del conteo de ocupados; Reagendar: revierte el `UPDATE` a los valores previos) y se responde error al agente.
- **Cancelar turno**: si el borrado en Calendar falla, el turno **queda cancelado igual** en la DB (revertir reactivaría un turno que el paciente ya no quiere) y se dispara un aviso por Telegram para borrar el evento a mano.

**Explícitamente fuera de alcance de este fix:** los clones "(dentista)" de Cancelar y Reagendar turno — mismo riesgo latente (DB antes que Calendar, sin retry/rollback), pero no tocados.

**Hallazgo adicional (15/08, sesión de debugging de un "Bad Request" intermitente en Crear evento):** se encontró que el nodo `Actualizar evento` (PATCH, dentro de "Sincronizar turno con Calendar") arma mal el `dateTime` — agrega un `:00` de más porque `hora_inicio`/`hora_fin` ya llegan `HH:MM:SS` completos desde Postgres, dando un `dateTime` inválido (`...T10:00:00:00-03:00`). El nodo POST (`Crear turno en Google Calendar`) arma esto bien; el patrón a copiar era sacar el `:00` extra en `Actualizar evento`. **Este bug es un hallazgo aparte, no la causa del "Bad Request" intermitente que sí está pasando** (esa apunta a la credencial OAuth2 / posible "Testing" publishing status con refresh token de 7 días).

## 4. Comparación por flujo

### 4.1 Cerebro del agente (`5ap95dap1xBGUVTw`)

**Baseline documentado:** `Archivo/cerebro del agente/index.md` (archivado 2026-07-25, fuente de verdad `Cerebro del agente(7).json`) documenta 16 nodos "de flujo" — resolución de identidad, historial, generación de respuesta, envío multi-mensaje — sin enrutamiento a dentista ni herramientas de renegociación (no existían todavía). La capa activa (`index/index-Cerebro del agente.md`, `nodos/nodos-Cerebro del agente/`, `project status/node-list-Cerebro del agente.md`) documenta **solo** el agregado puntual de "Filtrar cierre" (detección de fin de conversación, 2026-08-10) y dice explícitamente que en esa fecha el flujo real ya tenía 28 nodos sin documentar en detalle.

**Estado real:** 33 nodos, `updatedAt: 2026-08-15T01:29` (modificado hoy). Incluye, sin documentación al día: enrutamiento paciente/dentista (`If: ¿es dentista?` → `Call 'Asesor dentista'`), 7 tools del AI Agent (`Call 'Agendar turno'`, `Call 'Consultar mis turnos'`, `Call 'Cancelar turno'`, `Call 'Consultar disponibilidad'`, `Call 'Reagendar turno'`, `Call 'Derivar a dentista'`, `Call 'Guardar nombre completo'`), y todo el bloque de renegociación de turnos (`Buscar renegociación activa`, `If: ¿tiene renegociación activa?`, `Call 'Renegociación de turno'`, `Filtrar cierre1`).

**Relación con los cambios de ayer/hoy:** `latest.md` no dice tocar "Cerebro del agente" directamente. La conexión es indirecta: Cerebro llama a "Agendar turno"/"Reagendar turno"/"Cancelar turno" como tools — cualquier cambio de comportamiento ahí (ver 4.3-4.7) llega al paciente a través de Cerebro sin que Cerebro mismo haya cambiado. El `updatedAt` de hoy (01:29) no tiene ningún cambio correspondiente documentado en `latest.md` — no se pudo determinar qué se tocó puntualmente sin consultar el historial de versiones/ejecuciones (fuera del alcance de esta comparación).

### 4.2 Asesor del dentista (`ATCmt3cnHKezcwZw`)

**Baseline documentado:** `index/index-Asesor dentista.md` (2026-08-11) documenta el agente con 5 tools: `Consultar agenda propia`, `Bloquear horario`, `Cancelar turno (dentista)`, `Reagendar turno (dentista)`, `Consultar disponibilidad`. No hay versión archivada en `Archivo/asesor dentista/` (solo `planes/`, sin `index.md`/`node-list.md`/`nodes/`) — este es el único baseline disponible.

**Estado real:** 12 nodos, incluye **8 tools** conectadas al AI Agent — las 5 de arriba más **`Call 'Consultar bloqueos propios'`, `Call 'Buscar paciente por nombre'` y `Call 'Agendar turno'`**, no reflejadas en el índice ni en `project status/node-list-Asesor dentista.md`.

Estas 3 tools nuevas corresponden a dos planes en `today's plan/` que **no** son `latest.md` y que quedaron sin archivar ni documentar:

- **`agendar-turno-nuevo-dentista.md`** (habilita que el dentista agende turnos nuevos para sus pacientes): pasos 1-7 marcados ✅ en el plan, incluyendo conectar `Call 'Agendar turno'` y `Call 'Buscar paciente por nombre'` en "Asesor dentista", y `Call 'Guardar nombre completo'` en "Cerebro del agente". El paso 8 ("probar por chat y documentar") **no** está marcado. El paso 9, "Decisión 6 (ajuste post-prueba, 14/08)", tiene **5 sub-ítems, todos ⬜ sin aplicar**: agregar `nombre_completo` al `SELECT` de `Buscar cliente por telefono` (Cerebro del agente), al `RETURNING` de `Crear cliente nuevo` (Cerebro del agente), un campo nuevo `tieneNombreCompleto` en `Preparar entrada` (Cerebro del agente), y pegar la variable + ajuste de reglas en el System Message del AI Agent de Cerebro. **Es decir: la mitad de la lógica de "nombre completo" está construida y conectada (el workflow "Guardar nombre completo" y su tool), pero la otra mitad — que "Cerebro del agente" sepa leer y usar ese dato — está documentada como pendiente sin aplicar.**
- **`bloqueos-dentista.md`** (consulta de bloqueos + prevención de duplicados): los 7 pasos del plan figuran **todos ⬜** (incluida la limpieza de 12 filas duplicadas en `bloqueos_agenda` y la construcción de "Consultar bloqueos propios"). Sin embargo, el workflow **"Consultar bloqueos propios" (`939oGHOgnuYil45K`) ya existe en n8n** (creado 2026-08-11) y ya está conectado como tool en "Asesor dentista" — **contradicción entre lo que dice el plan (nada hecho) y lo que muestra n8n (tool ya conectada)**. No se pudo confirmar si el resto de los pasos de ese plan (chequeo de solapamiento en "Bloquear horario", limpieza de los 12 duplicados) se aplicó, porque "Bloquear horario" está fuera del alcance de esta comparación.

**Relación con los cambios de `latest.md`:** "Asesor dentista" usa `Call 'Agendar turno'` como tool — cualquier cambio de comportamiento en "Agendar turno" (ver 4.3) también le llega al dentista, no solo al paciente.

### 4.3 Agendar turno (`mzjO31ZGj9opz0d4`)

**Baseline archivado:** `Archivo/Agendar turno/` (flow.json + index.md + node-list.md + nodes/). Flujo simple: trigger → revalidar slot → insertar turno → buscar calendario del dentista → buscar nombre del paciente → crear turno en Google Calendar (nodo nativo, con bug conocido) → guardar `google_event_id`. Sin retry, sin rollback, sin sub-workflow de sync separado.

**Especificación del cambio (`latest.md`):** reemplazar la parte de Calendar por una llamada a "Sincronizar turno con Calendar", cast de `turno_id` a `Number`, nodo `¿Sync exitosa?`, rama TRUE → `Responder éxito` (nodo terminal), rama FALSE → `Marcar turno con error de sync` (`UPDATE turnos SET estado = 'error' WHERE id = $1`) → `Responder error de sincronización` (nodo terminal, mismo shape que "horario no disponible": `disponible: false` + `mensaje`).

**Estado real — checklist de los "Próximos pasos" de `latest.md`:**

| # | Cambio especificado | Estado real |
|---|---|---|
| 0 | Cast `turno_id` a `Number` en `Call 'Sincronizar turno con Calendar'` | ✅ Aplicado exacto: `turno_id: "={{Number($json.id)}}"` |
| 2 | Nodo `¿Sync exitosa?` después de `Call 'Sincronizar turno con Calendar'` | ✅ Presente, misma condición |
| 2 | `Marcar turno con error de sync` (Postgres) | ⚠️ **Presente pero con la query cambiada**: es `UPDATE turnos SET estado = 'cancelado' WHERE id = $1`, **no** `estado = 'error'` como especifica la Decisión 4 de `latest.md`. La Decisión 4 explica que se eligió `'error'` en vez de `DELETE` justamente para poder distinguir un turno fallido de una cancelación real y dejar rastro de diagnóstico — con `'cancelado'` esa distinción se pierde: un turno que falló por un problema de sincronización queda indistinguible en la base de datos de un turno que el paciente canceló a propósito. |
| 2 | `Responder error de sincronización` (Set, terminal) | ⚠️ **Presente con los campos correctos** (`disponible: false`, mismo mensaje que especifica el plan) **pero no es terminal**: tiene una conexión de salida hacia un nodo Telegram nuevo, `Send a text message` (ver abajo), que no estaba en la especificación. |
| 2 | `Responder éxito` (Set, terminal) | ✅ Presente, campos coinciden (`disponible: true`, "Turno agendado con éxito.") |
| — | (no especificado) `Send a text message` (Telegram) | **Nodo nuevo no documentado en `latest.md`.** Conectado después de `Responder error de sincronización`. Credencial `Aviso de errores` (misma que usa "Notificación de error" y "Cancelar turno"), avisa por Telegram el fallo de sync con `turno_id`, `dentista_id`, fecha y hora. **Efecto mecánico observado**: como este nodo pasó a ser el último de esa rama, el output que devuelve el sub-workflow "Agendar turno" en caso de fallo de sync ya no es necesariamente el de `Responder error de sincronización` — depende de qué data devuelva n8n al llamador cuando el último nodo ejecutado de esa rama es un nodo Telegram en vez del `Set` con el shape `disponible`/`mensaje` que el AI Agent espera para interpretar el error. |
| 5 | Documentación (notas de nodo, node-list, index) de los 4 workflows tocados | ⬜ No aplicado — no existen `nodos/nodos-Agendar turno/`, `index/index-Agendar turno.md` ni `project status/node-list-Agendar turno.md` activos; el único material escrito es el baseline archivado (desactualizado) y el propio `latest.md`. |
| 6 | Archivar el plan | ⬜ Correctamente no archivado (según la regla dura del proyecto, no corresponde archivar hasta que la documentación del paso 5 esté completa) |

### 4.4 Sincronizar turno con Calendar (`EiYAShjmkhLNSSpj`) — workflow nuevo

No tiene baseline archivado propio (es nuevo). Su "baseline" es la especificación completa de `latest.md`.

**Especificación:** 3 nodos Set nuevos —`Marcar sync exitosa` (`sync_exitosa: true`), `Marcar sync fallida` (`sync_exitosa: false`, motivo), `Marcar borrado fallido` (`sync_exitosa: false`, motivo)— como los **únicos puntos terminales** del sub-workflow, reutilizados desde varias ramas de éxito/error. Retry On Fail (3 intentos, 2000ms) + On Error "Continue (using error output)" en los 3 HTTP Request (`Crear turno en Google Calendar`, `Actualizar evento`, `Borrar turno en Google Calendar`).

**Estado real:**

- **Retry + On Error**: ✅ los 3 HTTP Request tienen `retryOnFail: true`, `waitBetweenTries: 2000`, `onError: "continueErrorOutput"`. No se pudo confirmar el valor de `maxTries` (no aparece explícito en la config devuelta por la API — puede estar en el default de n8n, que no necesariamente es 3).
- **Nodos Set de resultado**: ⚠️ **desviación estructural respecto a la especificación**. En vez de 1 solo nodo `Marcar sync exitosa` recibiendo las 4 conexiones de éxito que describe el plan, hay **4 nodos Set separados**: `Marcar sync exitosa`, `Marcar sync exitosa1`, `Marcar sync exitosa2`, `Marcar sync exitosa3` — uno por cada rama de éxito (desde `Guardar google_event_id`, desde `Actualizar evento` éxito, desde `¿tiene google_event_id?` rama FALSE en la cancelación, desde `Borrar turno en Google Calendar` éxito, respectivamente). Se verificó la configuración de los 4: **todos setean el mismo campo `sync_exitosa: true`, de forma consistente entre sí** — no hay bug de valores distintos entre las copias. `Marcar sync fallida` y `Marcar borrado fallido` sí están únicos, tal como especifica el plan.
- **Bug del `dateTime` en `Actualizar evento` (Decisión 6 de `latest.md`)**: ⬜ **NO corregido**. El `jsonBody` real sigue siendo `"...T{{ hora_inicio }}:00-03:00"` (con el `:00` extra que produce un `dateTime` inválido tipo `...T10:00:00:00-03:00`), idéntico al bug que el propio `latest.md` diagnosticó el 15/08 y cuyo fix quedó anotado como paso 8 de "Próximos pasos" ("aplicar antes de la próxima prueba de Reagendar turno"). El nodo `Crear turno en Google Calendar` sí arma bien el `dateTime` (`"...T{{ hora_inicio }}-03:00"`, sin el `:00` extra) — confirma que el patrón correcto para copiar sigue disponible sin usar.

### 4.5 Reagendar turno (`ffX2QZ5G98mx0J4U`)

**Baseline archivado:** `Archivo/Reagendar turno/` — trigger → traer turno → revalidar slot → actualizar turno → actualizar evento (nodo directo, sin sync separado).

**Estado real vs. especificación de `latest.md`:** ✅ coincide en su totalidad con lo especificado — `¿Sync exitosa?` presente, rama TRUE → `Cerrar renegociación si corresponde` (camino de éxito preexistente, sin cambios), rama FALSE → `Revertir turno a horario anterior` (query Postgres idéntica a la especificada, revierte `fecha`/`hora_inicio`/`hora_fin` a los valores que trajo `Traer turno`) → `Responder error de sincronización` (campos `disponible: false` + mensaje, coincide con el plan salvo un espacio doble sin impacto funcional: "no se  movió de horario"). No se encontró ningún nodo Telegram ni desviación estructural como en "Agendar turno".

### 4.6 Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`)

**Confirmado como workflow separado** (clon), no nodos dentro de "Asesor dentista" — resuelto contra la ambigüedad que podía sugerir la documentación de `nodos/nodos-Asesor dentista/`.

**Estado real:** 11 nodos, mismo esqueleto que "Reagendar turno" hasta `Actualizar turno` → `Call 'Sincronizar turno con Calendar'`, pero **sin ningún nodo posterior**: no tiene `¿Sync exitosa?`, ni rollback, ni respuesta de error diferenciada. Confirma textualmente lo que dice `latest.md`: este clon quedó **fuera del alcance** del fix de retry/rollback — mantiene el mismo riesgo que tenía "Reagendar turno" antes de ayer (turno actualizado en DB sin garantía de que el evento de Calendar se haya actualizado, sin manejo de error alguno más allá de lo que el propio `Execute Workflow` propague).

### 4.7 Cancelar turno (`PG4C3sSwatVgIMjx`)

**Baseline archivado:** `Archivo/Cancelar turno/` — trigger → traer turno → cancelar en DB → borrar evento de Calendar (nodo directo).

**Estado real vs. especificación de `latest.md`:** ✅ coincide con lo especificado. `¿Sync exitosa?` presente; rama TRUE → `Responder cancelación confirmada` (campos `cancelado: true`, "Listo, tu turno quedó cancelado.", coincide); rama FALSE → **ambos en paralelo**, `Responder cancelación confirmada` **y** `Avisar fallo de borrado en Calendar` (Telegram, misma credencial `Aviso de errores`, mismo chat id, texto casi idéntico al especificado salvo que no lleva el emoji ⚠️ inicial que proponía el plan — diferencia cosmética, no funcional).

### 4.8 Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`)

**Confirmado como workflow separado** (clon), mismo criterio que 4.6.

**Estado real:** 6 nodos — el mismo esqueleto de "Cancelar turno" hasta `Call 'Sincronizar turno con Calendar'`, **sin ningún nodo posterior**: no tiene `¿Sync exitosa?` ni manejo de error/notificación. Igual que "Reagendar turno (dentista)", confirma que este clon quedó fuera del alcance del fix — mismo riesgo latente que tenía antes de ayer.

## 5. Qué NO se tocó en esta comparación

No se inspeccionaron en profundidad (solo se mencionan donde aparecen como dependencia directa de los flujos de arriba): "Consultar disponibilidad", "Bloquear horario", "Renegociación de turno", "Consultar mis turnos", "Consultar agenda propia", "Derivar a dentista", "Guardar nombre completo", "Buscar paciente por nombre", "Notificación de error", "Limpieza de historial"/"Limpieza de memoria". Si alguno de los problemas que Dueño va a listar involucra estos flujos, hace falta una pasada de comparación aparte — no asumir que están cubiertos acá.

Nota al margen, sin investigar: existe un workflow **"Limpieza de turnos sin calendario"** (`o7DqMpzd02H9Fklp`), creado hoy 2026-08-15 a las 00:32, inactivo, que no aparece mencionado en `latest.md` ni en ningún plan de `today's plan/`. Se menciona solo porque su fecha de creación coincide con la ventana de esta comparación — no se investigó su contenido ni su propósito.

## 6. Cierre

Esto es la comparación técnica. A continuación, Dueño va a agregar la lista de problemas puntuales que está viendo ahora en producción — cruzá esa lista contra las desviaciones señaladas arriba (especialmente 4.2, 4.3 y 4.4, que son las que tienen diferencias concretas respecto a lo que se planeó) antes de recomendar un camino.
