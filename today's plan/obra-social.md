> **Tamaño:** L · **Construye:** Codex · **Etapa actual:** 2. Construir, **Ronda 1** (31/10: el filtro de obra social pasa del prompt a `Consultar disponibilidad` y `Agendar turno`; ver `## Ronda 1`; encargo revisado por Codex; OK de Dueño 2026-11-01). **Etapas 2-3 y parte A de la ronda ✅ 01/11** (`#### Resultado de la ronda 1`). **Publicada el 03/11 con OK de Dueño:** `Consultar disponibilidad` y `Agendar turno` (`## Próximos pasos` paso 4); falta la parte B. Antes: 4. Probar, parte A ✅ (29/10, 05:55-06:07 UTC; `#### Resultado de la parte A`). **Después de la ronda sigue:** OK de Dueño para publicar (primero los 5 de abajo, el Cerebro al final) y la parte B en la prueba general (`casos.md`). Construido y validado el 29/10, en borrador y sin publicar. Detalle por paso en las notas ✅ de `## Encargo conjunto`. `updatedAt` de la tanda:
>   - `Guardar obra social` `ylvu7DtlZ2iRpja2` 05:16:03.245Z
>   - `Consultar disponibilidad` 2026-11-01T18:33:56.532Z
>   - `Agendar turno` 2026-11-01T18:33:59.603Z
>   - `Sincronizar turno con Calendar` 05:23:38.145Z
>   - `Consultar agenda propia` 05:23:46.429Z
>   - Cerebro 2026-11-01T18:34:04.617Z (prompt cargado igual al armado de v44 con perfil apagado; respaldo `respaldos-n8n/5ap95dap1xBGUVTw-2026-11-01-1537.json`)
>
>   **Tanda abierta:** no editar esos 6 en la pantalla de n8n hasta publicar.
> - [x] 1 Planificar (OK Dueño 2026-10-29; los valores se cargan cuando la clínica conteste)
> - [x] 2 Construir (29/10) · [x] 3 Validar (pasos 2-4 vuelta 1; prompt vuelta 2 + revisión de Claude) · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda 1, 31/10: cambio de diseño, no falla) · [ ] 7 Cerrar y aprender
> **Workflows del encargo (conjunto con `asignar-dentista.md`):** tabla de `## Encargo conjunto`, con su `updatedAt` del 29/10 (Cerebro, `Agendar turno`, `Sincronizar turno con Calendar`, `Consultar agenda propia`, `Consultar disponibilidad` y el nuevo `Guardar obra social`). `Agendar turno (dentista)` sale de la lista: lo cubre el trigger de la base.

# Obra social: preguntarla una vez y recordarla

## Contexto

Tema 8 de `ideas-de-reuniones.md`, parte 8 (a) de `reunion-y-salida.md`.
Entra en la salida por decisión de Dueño (26/10). Hoy el bot no sabe nada de
obras sociales: si un paciente pregunta, deriva al dentista (pipeline 5,
caso P7 del plan de precios).

Idea de Dueño (20/10): el bot pregunta la obra social la primera vez, la
guarda en el paciente y en cada turno nuevo la menciona ("seguís con OSDE?")
en vez de volver a preguntarla. Si cambió, se actualiza y queda el cambio en
un historial.

Faltaba saber qué hace la clínica con la obra social. Eso se pregunta el
miércoles (A7-A8 del cuestionario). **Este plan deja todo construible con
parámetros**: la respuesta de la reunión solo elige valores (memoria
`feedback_clinica_elige_valores`).

## Qué se pregunta en la reunión y qué cambia cada respuesta

Ejemplo para todas: Juan escribe "quiero una limpieza el jueves", elige las
10 con Dentista A y dice "dale".

| # | Pregunta (A7-A8) | Opciones | Qué hace el bot con cada una | Dónde queda el valor |
|---|---|---|---|---|
| O1 | ¿Trabajan con obras sociales? | **no** / **sí, solo informar** / **sí, y pedirla** | **no:** si preguntan, "no trabajamos con obras sociales, se atiende como particular". **solo informar:** contesta si trabajan con la que le nombran, pero no pide nada. **pedirla:** además, antes de confirmar el turno de Juan, le pregunta "tenés obra social? cuál?" y la guarda | `obra_social_ajustes.modo` |
| O2 | ¿Con cuáles? ¿Cambia según el dentista? | lista; para cada una, todos o solo algunos dentistas | Si Juan dice IOMA y Dentista A no la toma: "con IOMA no te puede atender Dentista A; podés venir como particular o te busco con Dentista C, que sí la toma" | tabla `obras_sociales` (una fila por obra social, o por obra social y dentista) |
| O3 | ¿Se la piden a todos o solo para algunos tratamientos? | a todos / a algunos (cuáles) | Con "solo conductos y extracciones", a Juan (limpieza) no se la pregunta | `tratamientos.pide_obra_social` |
| O4 | ¿Es necesaria para dar el turno? | el turno se da igual / sin respuesta no se agenda | **se da igual:** si Juan no contesta, el turno se agenda igual y se la pregunta la próxima vez. **sin respuesta no:** el bot no confirma hasta que diga cuál o "particular" | `obra_social_ajustes.obligatoria` |
| O5 | ¿Para qué la usan? (A8) ¿Necesitan el número de afiliado? | facturación / autorización previa / otra; número sí / no | Con "número sí", el bot pide también el número de afiliado y lo guarda. Con "autorización previa", el aviso al dentista y la agenda muestran la obra social para que la tramiten | `obra_social_ajustes.pide_numero` |
| O6 | Si el paciente ya la dio, ¿cada cuánto se la vuelve a confirmar? | en cada turno nuevo / cada N meses | **cada turno:** "seguís con OSDE?" en cada turno nuevo. **cada 6 meses:** solo si la confirmó hace más de 6 meses (**sugerido por defecto**, Dueño 31/10) | `obra_social_ajustes.reconfirmar_dias` (0 = en cada turno) |

**Si no contestan o dicen "lo vemos":** queda `modo = 'sin_configurar'` y el
bot hace lo de hoy (deriva). Así se puede construir y publicar sin las
respuestas.

**Valores por defecto sugeridos** (si contestan a medias): pedirla, a todos los
tratamientos, el turno se da igual, sin número, **reconfirmar cada 180 días**
(`reconfirmar_dias = 180`; cambiado el 31/10 con Dueño, antes era "en cada
turno"). Por qué 180: preguntar en cada turno molesta al que viene seguido,
y dejarlo solo en manos del paciente falla cuando se olvida de avisar (el
problema aparece en recepción, con otra credencial). Con 180, al que saca
turno seguido no se le pregunta nunca (cada confirmación reinicia la
cuenta), y cuando toca va dentro de la confirmación del turno ("te lo dejo
con IOMA como siempre?"). Si el paciente avisa un cambio en cualquier
momento, se guarda igual. **Ojo:** la migración 0002 dejó el `default` de la
columna en 0; al prender la obra social en una clínica se carga 180 en la
fila de `obra_social_ajustes` (o se cambia el `default` en la próxima
migración). Sobre el resto: es lo que menos traba al paciente; no
bloquear el turno evita perder a alguien por no saber el nombre exacto de su
obra social.

### Respuestas de la clínica (A7-A8, confirmadas el 04/11)

| # | Respuesta | Valor |
|---|---|---|
| O1 | Sí, la usan para facturación y autorización previa → **pedirla** | `modo = 'pide'` |
| O2 | Swiss Medical, Federada Salud, Avalian, Alianza Médica, Jerárquicos Salud, Iapos ("etc.": se cargan estas 6 y se suman las que falten). No cambia según el dentista | 6 filas con `dentista_id` NULL |
| O3 | Solo para algunos tratamientos: odontología general, arreglos, consultas, limpiezas, conductos y extracciones sencillas | `pide_obra_social = true` en 1 Limpiezas, 2 Restauraciones (arreglos), 4 Extracciones, 8 Conducto; `false` en 3, 5, 6, 7 y 9 |
| O4 | El turno se da igual | `obligatoria = false` |
| O5 | Número de afiliado: no | `pide_numero = false` |
| O6 | Se confirma en cada turno (la clínica eligió esto en vez de los 180 días sugeridos) | `reconfirmar_dias = 0` |

**Dudas para la próxima charla con la clínica (no traban nada):**
"consultas" y "odontología general" no son tratamientos de la tabla. Hoy el
bot agenda con alguno de los 9; si la clínica quiere un tratamiento
"Consulta", se suma a `tratamientos` con `pide_obra_social = true`.
"Extracciones muela de juicio" (5) queda en `false` porque no es una
extracción sencilla. Hay que confirmarlo.

**Cuándo se carga (Dueño, 05/11, opción b):** en la prueba general, junto con
el Cerebro v44, no antes. Mientras la base esté en `sin_configurar`, el bot hace
lo de siempre. Cargar las filas antes no cambia nada pero deja la base
distinta de lo que se probó. En producción va en la semilla de la clínica
(no existe todavía; se arma con el alta de `manual-instalacion.md`). Lo que
hay que correr:

```sql
insert into public.obras_sociales (nombre, alias) values
  ('Swiss Medical', '{swiss}'),
  ('Federada Salud', '{federada}'),
  ('Avalian', '{}'),
  ('Alianza Médica', '{alianza}'),
  ('Jerárquicos Salud', '{jerarquicos}'),
  ('Iapos', '{}');
update public.tratamientos set pide_obra_social = (id in (1, 2, 4, 8));
update public.obra_social_ajustes
   set modo = 'pide', obligatoria = false, pide_numero = false, reconfirmar_dias = 0;
```

Los ids de `tratamientos` son los de DEV y el ensayo. En otra base, hay que
buscarlos por nombre.

## Alcance

- Entra: migración (columnas en `clientes`, `tratamientos` y `turnos`; tablas
  `obras_sociales`, `obra_social_ajustes` y `obra_social_cambios`); workflow
  nuevo `Guardar obra social`; en el Cerebro, la consulta del paciente, el
  contexto y una tool nueva; prompt del Cerebro (pipelines 2 y 6); la obra
  social copiada al turno al agendar (paciente y dentista) y visible para el
  dentista (Calendar y agenda del Asesor).
- No entra: precios distintos por obra social (los precios siguen siendo los
  de `precios_tratamientos`; si una obra social cambia el precio, el bot
  deriva, como hoy); validar el número de afiliado contra la obra social;
  pedir autorizaciones; cartilla de coberturas por tratamiento; foto de la
  credencial. Todo eso, si la clínica lo pide, va a `futuras mejoras/`.
- No hay cambios en el Asesor salvo que su agenda muestre la obra social del
  turno.

## Decisiones (con el porqué)

### 1. La obra social vive en el paciente y se copia al turno

`clientes.obra_social` (texto, tal como queda normalizado; `'particular'` si
no tiene) + `obra_social_numero` + `obra_social_confirmada_at`. Al agendar,
`turnos.obra_social` copia el valor del paciente en ese momento.

Por qué: el paciente la dice una vez y el bot la recuerda (lo que pidió
Dueño). La copia en el turno es lo que le sirve a la clínica: si Juan cambia
de OSDE a IOMA en marzo, los turnos de enero siguen diciendo OSDE, que es lo
que se facturó o autorizó. Sin la copia, el historial de turnos mentiría.

### 2. Las obras sociales aceptadas son una tabla, con dentista opcional

`obras_sociales (nombre, alias[], dentista_id NULL = todos, activa)`. Mismo
patrón que `precios_tratamientos`: una fila sin dentista vale para todos; filas
con dentista solo donde cambia.

Por qué: es el mismo patrón que ya entiende quien carga precios, y responde a
"¿cambia según el dentista?" sin otra estructura. `alias` absorbe cómo lo
escribe la gente ("osde 210", "Osde"): el paciente escribe libre y el
workflow compara sin mayúsculas ni tildes (`unaccent`, ya instalado).

### 3. Una tool nueva, `Guardar obra social`, hace todo lo que es de la base

Recibe `cliente_id`, lo que dijo el paciente (`obra_social`), `numero`
(opcional) y `dentista_id` (opcional, el del turno que se está por agendar).
Normaliza, busca en `obras_sociales`, guarda en `clientes`, anota el cambio en
`obra_social_cambios` si cambió y devuelve:
`{ guardada, obra_social, es_particular, aceptada, acepta_este_dentista,
dentistas_que_la_aceptan }`.

Por qué: el bot nunca decide solo si una obra social se acepta (regla dura de
grounding: el dato sale de una herramienta). Es el mismo patrón que `Guardar
nombre completo`. Una sola llamada guarda y contesta, para no sumar otra vuelta
de OpenAI. Si el paciente dice una que no está en la lista, igual se guarda (le
sirve a la clínica saberlo) y vuelve `aceptada: false`.

El "seguís con OSDE? → sí" también llama a la tool (con el mismo nombre) para
renovar `obra_social_confirmada_at`; el historial solo anota cuando el valor
cambia.

### 4. El bot recibe en el contexto lo guardado y la lista

En "Contexto de esta conversación", dos líneas nuevas:
- `Obra social del paciente: OSDE (confirmada hace 40 días)` o `no la sabemos`.
- `Obras sociales de la clínica: modo pedirla · OSDE (todos), IOMA (solo
  Dentista C), Swiss Medical (todos) · obligatoria: no · número: no ·
  reconfirmar: en cada turno`.

Por qué: el contexto ya va al final del prompt (lo único que cambia entre
llamadas), así no rompe el caché. Con la lista ahí, "¿trabajan con IOMA?" se
contesta sin llamar a ninguna tool (pipeline 6), como los horarios. Es corta:
una clínica tiene de 5 a 20 obras sociales.

Sale de la misma consulta que ya busca al paciente (`Buscar cliente por
telefono`, se le suman 3 columnas) y de una consulta nueva chica, igual a
`Traer horarios de atención`.

### 5. Se pregunta al confirmar el turno, junto con el nombre

En el pipeline 2, paso 6 (cuando el paciente ya eligió el horario), en el
mismo mensaje en que hoy se pide el nombre completo si falta: "dale, antes de
confirmarte pasame tu nombre completo y decime si tenés obra social".

Por qué: preguntar antes molesta (el paciente todavía ni sabe si hay horario);
preguntar después de agendar no sirve si la obra social cambia con qué
dentista lo atienden. Juntarlo con el nombre evita un mensaje más.

**Excepción:** si la obra social ya está guardada y la clínica la acepta solo
con algunos dentistas, el bot la usa desde el paso 1 para ofrecer solo esos
dentistas, igual que hoy hace con los tratamientos que no hacen todos
(tabla de restricciones). Ejemplo: Juan tiene IOMA guardada → "con IOMA te
atiende Dentista C, te busco con ella?".

### 6. Si no la aceptan, el bot ofrece las dos salidas y sigue

"Con IOMA no trabaja Dentista A. Podés venir como particular, o te busco con
Dentista C, que sí la toma." Con "particular", se agenda. Con el cambio de
dentista, vuelve al paso 2 con Dentista C.

Por qué: nunca deja al paciente sin camino, y no inventa: la lista de quién la
toma sale de la tool (`dentistas_que_la_aceptan`).

### 7. El dentista la ve donde ya mira

La descripción del evento de Calendar suma "Obra social: OSDE (n.º 123)" y la
agenda del Asesor la incluye en cada turno. Si es particular o no se sabe, no
se muestra nada.

Por qué: si la clínica pide autorización previa o factura por obra social, la
necesita antes del turno sin abrir la base. No se manda un aviso aparte para
no sumar mensajes.

### 8. Nadie más escribe la obra social del paciente (por ahora)

Solo la tool del Cerebro la escribe. El dentista no la cambia por WhatsApp;
si hay que corregirla, se hace a mano en la base hasta que exista el panel
web.

Por qué: corregir datos de pacientes desde el Asesor es otra función, y no
la pidió nadie. `obra_social_cambios.origen` ya guarda quién la cambió
(`paciente`, `panel`), para cuando aparezca.

### 9. Se construye sin las respuestas, sin agente aparte y sin cargar el prompt (29/10, Dueño)

La reunión del 28/10 no dejó valores. Se construye igual: esta clínica queda
en `modo = 'sin_configurar'` (lo de hoy) y, cuando conteste, solo se cargan
los valores y la lista. Si nunca la usa, queda armado para la próxima clínica.

Se evaluó un agente aparte "de obras sociales" que el Cerebro llamara como
tool, y se descartó: son dos llamadas a OpenAI en vez de una (más caro y más
lento), y la obra social está metida en la charla del turno (se pregunta con
el nombre; si no la aceptan, se ofrece otro dentista según los horarios), que
la sigue llevando el Cerebro porque es el que ve la conversación.

Lo que sí se pide al diseño:
- **Quién toma qué lo decide la base, no el prompt:** la aceptación por
  dentista sale de `Guardar obra social` (decisión 3). El prompt no lleva
  reglas por obra social.
- **Con la función apagada no se gasta:** con `sin_configurar` o
  `no_trabaja`, el contexto no trae la línea de la lista y las instrucciones
  de obra social no cargan al bot. Cómo se logra (texto condicionado por
  clínica al armar el prompt, o una regla corta "sin línea de obras sociales,
  lo de hoy") lo propone la revisión de Codex, cuidando el caché (el prompt
  tiene que ser el mismo en cada mensaje de una clínica).
- La prueba cubre las dos posiciones: apagada (igual que hoy) y prendida con
  valores de ejemplo (B1-B7 con marcadores).

## Revisión de Codex (29/10) y qué se decidió

Revisó este plan y `asignar-dentista.md` juntos (alto, solo lectura; no pudo
leer la base en vivo, solo `esquema-base.sql` y las consultas de n8n). Vale
para los dos planes; `asignar-dentista.md` apunta acá. Cada punto, con lo
que se hace:

1. **Base de la tanda:** el borrador actual del Cerebro
   (`ea745856-ced6-490e-ba19-1c751ea19d9e`, 27/10 22:38 UTC: v42 + Luna) y
   los borradores actuales de los dos `Agendar turno`. "Encima de v42" no es
   restaurar nada. Respaldo y comparación de versiones antes de construir.
2. **Un solo encargo conjunto, completo:** SQL, parámetros, tipos de nodo,
   mapeos, conexiones una por una, respuestas de error y cuándo terminó. Sin
   "depende de la reunión" ni "`Preparar entrada` o `Edit Fields`".
   `Insertar turno` usa mapeo de columnas: el encargo dice de dónde sale la
   obra social.
3. **Orden de las reglas:** primero quién puede atender (hace el
   tratamiento, se muestra a pacientes, toma la obra social si corresponde) y
   recién después la preferencia (dentista nombrado, el de siempre, primero
   libre). Si el elegido no toma la obra social, el bot lo explica y ofrece
   particular u otro dentista; nunca lo cambia sin decirlo. La base devuelve
   los ids que pueden atender.
4. **Reagendar no cambia de dentista** (`Reagendar turno` no puede: no recibe
   `dentista_id`). En esta tanda el pipeline 4 deja de ofrecer otro dentista;
   si el paciente lo pide, se le dice que con otro dentista es un turno
   nuevo. El problema ya existe hoy (confirmado en n8n el 29/10): el
   arreglo completo tiene su plan, `today's plan/reagendar-con-otro-dentista.md`.
5. **Prompt por clínica, armado con módulos:** `armar-prompt.py` recibe la
   configuración de la clínica y arma una sola versión con el módulo que
   corresponde a cada modo (`sin_configurar` = lo de hoy, `no_trabaja`,
   `informa`, `pide`; `preguntar` = lo de hoy, `mismo_dentista`,
   `primero_libre`). Queda fijo por clínica, así el caché sigue andando.
   **Consecuencia:** prender o cambiar un modo no es solo un `UPDATE` en la
   base; es cambiar la fila y volver a armar y cargar el prompt (paso
   "activar perfil", lo hace Claude). Con un n8n por clínica, cada una ya
   tiene su prompt.
6. **Con obra social apagada (`sin_configurar` o `no_trabaja`) la tool no se
   conecta:** su descripción también carga al bot. Es parte del mismo paso
   de activar.
7. **Sin la lista entera en el contexto:** reemplaza la decisión 4. La tool
   pasa a ser una sola con tres operaciones: `consultar` (no escribe; busca
   una o lista las aceptadas), `guardar` y `reconfirmar`. "¿Trabajan con
   IOMA?" no guarda nada en el paciente. En el contexto va solo la obra
   social del paciente con su resultado ya calculado (si la toman y qué
   dentistas). Cuesta una llamada más cuando preguntan, a cambio de que
   siempre conteste la base.
8. **`no_trabaja` no es `sin_configurar`:** el primero contesta "no
   trabajamos con obras sociales, se atiende como particular"; el segundo
   deriva, como hoy.
9. **Cómo se cargan las aceptadas:** cada obra social va en una fila para
   todos **o** en filas por dentista, nunca mezcladas (se controla al
   cargar). Los alias apuntan a un nombre único; si lo que escribió el
   paciente coincide con dos, la tool lo devuelve para preguntar. Los
   resultados traen ids y dejan afuera a los dentistas que no se muestran a
   pacientes.
10. **La obra social del paciente no es la del turno:** venir como
    particular a un turno no borra la del paciente. El encargo define qué
    pasa con el número al cambiar de obra social o si viene vacío, la
    respuesta a "sí" cuando ya estaba guardada, entrada vacía, ambigua y
    cliente inexistente. `cliente_id` y `origen` los fija el workflow, no el
    modelo.
11. **El turno guarda la obra social y el número** (los dos, como quedaron
    al agendar), y los usan los dos caminos de Calendar (crear y
    actualizar; hoy el de actualizar solo cambia fecha y hora). Se definen
    también reactivar un turno en `error`, los vacíos y particular, y que
    reagendar no los pise.
12. **"Dentista de siempre" con la consulta exacta escrita:** próximo turno
    confirmado por un lado, último turno pasado válido por el otro (hoy un
    turno futuro cancelado puede ganar), el límite de 24 meses aplicado al
    último, y qué pasa si el elegido no se muestra a pacientes. Deja de ser
    idéntica a la de derivación, que no se toca.
13. **"Primero libre":** el encargo fija cómo se elige el dentista principal
    (sin preguntarle al paciente), qué pasa si ese no atiende ese día y los
    otros sí, y si ninguno tiene lugar. Los campos de hoy de `Consultar
    disponibilidad` quedan iguales.
14. **Una sola consulta de contexto para los dos planes,** antes de `Edit
    Fields`, sin pisar `conversationId` ni `accountId` (patrón 38), con una
    fila siempre y guardas si falta algo (patrones 1-2). Tiene que andar
    también para el paciente que entra por `Crear cliente nuevo`.
15. **`Guardar obra social` siempre contesta:** guardado e historial en una
    sola operación, ids convertidos, error de la base distinto de "no la
    aceptan", y reintentos según el patrón 36. El grounding sigue
    desconectado: no se cuenta con él.
16. **Pruebas de obra social:** se suman `no_trabaja`, `informa` sin
    escritura, obligatoria sí y no, número pedido, reconfirmar antes, justo
    y después del plazo, cambio con número viejo, alias ambiguo, obra social
    inactiva, consultar sin guardar, particular sin perder la afiliación,
    error al guardar, turno viejo que conserva la de antes, los dos
    `Agendar` (insertar y reactivar) y los dos caminos de Calendar. Cada uno
    con preparación, mensaje, respuesta, estado esperado y limpieza.
17. **Pruebas cruzadas:** las dos apagadas, una sola prendida, las dos
    prendidas; el de siempre que no toma la obra social; dentista nombrado
    que no la toma; nuevos en primero libre; principal sin horario y otros
    con lugar; nadie con lugar; los límites de antigüedad y visibilidad;
    pedir otro dentista al reagendar. Más `casos.md` entero (con precios,
    nombre, renegociación y el pipeline 11 de v42) y los críticos 2-3 veces.
18. **Cierre:** la tanda conjunta es **L** (las dos crean tablas). Las
    migraciones las corre Claude con apply_migration y OK explícito de Dueño
    (memoria `project_migraciones_con_permiso`, aunque AGENTS.md diga que
    las corre Dueño). La regla de las fotos entra en el mismo prompt solo si
    su texto ya está escrito en `fotos-en-recepcion.md`. La validación la
    corre Claude con `n8n_validate_workflow` antes de probar.

## Encargo conjunto: obra social + asignar dentista (29/10)

Reemplaza los borradores de encargo de este plan y de `asignar-dentista.md`
(que apunta acá). Leído contra n8n y la base el 29/10.

### Workflows y `updatedAt` (se re-listan al arrancar la etapa 2; si cambió alguno, frenar)

| Workflow | Id | `updatedAt` | Qué se toca |
|---|---|---|---|
| Cerebro del agente | `5ap95dap1xBGUVTw` | 2026-10-27T22:38:48.690Z | 2 nodos nuevos de contexto, `Edit Fields`, tool nueva, 2 tools existentes, prompt |
| Agendar turno | `mzjO31ZGj9opz0d4` | 2026-10-28T02:48:34.437Z | input nuevo, `Insertar turno`, `Reactiva turno existente` |
| Sincronizar turno con Calendar | `EiYAShjmkhLNSSpj` | 2026-10-16T20:55:06.872Z | `Traer turno completo`, `Actualizar evento`, `Crear turno en Google Calendar1` |
| Consultar agenda propia | `OiYh8KSPIoyxcnIX` | 2026-10-16T20:54:56.614Z | `Turnos agendados del dentista` |
| Consultar disponibilidad | `O0HPAy2gzbT3uveh` | 2026-10-18T19:19:52.205Z | `Calcular slots libres` |
| Guardar obra social | nuevo | — | todo |

**Base de cada uno: su borrador actual** (en el Cerebro, v42 + Luna; en
`Agendar turno`, el borrador difiere de lo publicado y se conserva). Ningún
cambio restaura versiones. `Agendar turno (dentista)`, `Reagendar turno` y
las versiones del dentista **no se tocan**: la obra social del turno la
completa un trigger de la base (paso 1), que vale para cualquiera que
agende.

**Lo que no se toca:** `Avisar derivación a dentista` (su consulta queda
como está), el grounding (sigue desconectado), `Postgres Chat Memory`,
`Llamada de recepción`, todo lo que no está en la tabla.

### Paso 1. Migración `0002-obra-social-y-asignacion.sql` (Claude, con OK explícito de Dueño)

> ✅ (29/10 05:05 UTC, OK de Dueño) Aplicada con apply_migration, hash
> `1feab90f…6703` registrado como número 2 en `esquema_migraciones`.
> Verificado: 5 columnas nuevas, las 4 tablas con RLS, los dos ajustes en
> `sin_configurar` / `preguntar`, triggers `turnos_copiar_obra_social` y
> `obras_sociales_sin_mezcla` puestos, `n8n_app` lee y escribe.
> ✅ Permisos de `claude_pruebas` (29/10, con permiso explícito de Dueño;
> el primer intento lo había frenado el clasificador): SQL de abajo,
> aplicado y verificado (lee y escribe donde corresponde, políticas y los 3
> triggers de auditoría en las 5 tablas; en `tratamientos` solo puede
> cambiar `pide_obra_social`).
> **Pendiente 2:** sumar 0002 a `config/esquema-base.sql` con su hash (en la
> etapa 7, con la documentación).
>
> **Permisos de pruebas** (mismo patrón que recordatorios y precios):
>
> ```sql
> grant select, insert, update, delete on public.obras_sociales, public.obra_social_cambios to claude_pruebas;
> grant select, update on public.obra_social_ajustes, public.asignacion_ajustes to claude_pruebas;
> grant update (pide_obra_social) on public.tratamientos to claude_pruebas;
> grant usage, select on sequence public.obras_sociales_id_seq, public.obra_social_cambios_id_seq to claude_pruebas;
> create policy claude_escribe on public.obras_sociales for all to claude_pruebas using (true) with check (true);
> create policy claude_escribe on public.obra_social_cambios for all to claude_pruebas using (true) with check (true);
> create policy claude_lee on public.obra_social_ajustes for select to claude_pruebas using (true);
> create policy claude_cambia on public.obra_social_ajustes for update to claude_pruebas using (true) with check (true);
> create policy claude_lee on public.asignacion_ajustes for select to claude_pruebas using (true);
> create policy claude_cambia on public.asignacion_ajustes for update to claude_pruebas using (true) with check (true);
> create policy claude_cambia on public.tratamientos for update to claude_pruebas using (true) with check (true);
> do $$
> declare t text;
> begin
>   foreach t in array array['obras_sociales','obra_social_cambios','obra_social_ajustes','asignacion_ajustes','tratamientos'] loop
>     if not exists (select 1 from pg_trigger g join pg_class c on c.oid = g.tgrelid
>                    where c.relname = t and g.tgname = 'auditar_claude') then
>       execute format('create trigger auditar_claude after insert or update or delete
>         on public.%I for each row execute function public.auditar_claude()', t);
>       execute format('create trigger tope_claude_update after update on public.%I
>         referencing old table as filas for each statement execute function public.tope_claude()', t);
>       execute format('create trigger tope_claude_delete after delete on public.%I
>         referencing old table as filas for each statement execute function public.tope_claude()', t);
>     end if;
>   end loop;
> end $$;
> ```

Va a `migraciones/` (número siguiente libre) y a `esquema-base.sql`. RLS
prendido en las tablas nuevas, sin políticas, con los mismos `grant` que
las tablas de ajustes existentes (`recuperacion_ajustes` como modelo).

```sql
alter table public.clientes
  add column obra_social               text,        -- NULL = no la sabemos; 'particular' = no tiene
  add column obra_social_numero        text,
  add column obra_social_confirmada_at timestamptz;

alter table public.tratamientos
  add column pide_obra_social boolean not null default true;

alter table public.turnos                          -- foto al agendar, no cambia después
  add column obra_social        text,              -- 'particular' si vino así a este turno
  add column obra_social_numero text;

create table public.obras_sociales (
  id          bigint generated by default as identity primary key,
  nombre      text not null,                       -- nombre único con que se muestra
  alias       text[] not null default '{}',
  dentista_id bigint references public.clientes(id), -- NULL = la toman todos
  activa      boolean not null default true,
  constraint obras_sociales_unica unique nulls not distinct (nombre, dentista_id)
);

-- Una obra social va en UNA fila para todos o en filas por dentista, nunca mezcladas
create function public.obras_sociales_sin_mezcla() returns trigger
language plpgsql as $$
begin
  if exists (select 1 from public.obras_sociales o
             where lower(public.unaccent(o.nombre)) = lower(public.unaccent(new.nombre))
               and o.id <> coalesce(new.id, -1)
               and (o.dentista_id is null) <> (new.dentista_id is null)) then
    raise exception 'obra social % : o una fila para todos o filas por dentista, no las dos', new.nombre;
  end if;
  return new;
end $$;
create trigger obras_sociales_sin_mezcla before insert or update on public.obras_sociales
  for each row execute function public.obras_sociales_sin_mezcla();

create table public.obra_social_ajustes (
  id               smallint primary key default 1 check (id = 1),
  modo             text not null default 'sin_configurar'
                   check (modo in ('sin_configurar', 'no_trabaja', 'informa', 'pide')),
  obligatoria      boolean not null default false,
  pide_numero      boolean not null default false,
  reconfirmar_dias smallint not null default 0 check (reconfirmar_dias >= 0)
);
insert into public.obra_social_ajustes default values;

create table public.obra_social_cambios (
  id         bigint generated always as identity primary key,
  cliente_id bigint not null references public.clientes(id),
  anterior   text,
  nueva      text not null,
  origen     text not null check (origen in ('paciente', 'panel')),
  created_at timestamptz not null default now()
);

create table public.asignacion_ajustes (
  id                 smallint primary key default 1 check (id = 1),
  modo               text not null default 'preguntar'
                     check (modo in ('preguntar', 'mismo_dentista', 'primero_libre')),
  modo_sin_historial text not null default 'preguntar'
                     check (modo_sin_historial in ('preguntar', 'primero_libre')),
  ofrecer_otros      boolean not null default true,
  habitual_meses     smallint not null default 24 check (habitual_meses between 1 and 120)
);
insert into public.asignacion_ajustes default values;

-- La foto de la obra social en el turno: al crearlo o al reactivar uno en 'error'.
-- Si quien agenda ya puso un valor ('particular'), se respeta. Reagendar no la toca.
create function public.turnos_copiar_obra_social() returns trigger
language plpgsql as $$
begin
  if new.estado = 'confirmado' and new.obra_social is null
     and (tg_op = 'INSERT' or old.estado = 'error') then
    select c.obra_social, c.obra_social_numero
      into new.obra_social, new.obra_social_numero
      from public.clientes c where c.id = new.cliente_id;
  end if;
  return new;
end $$;
create trigger turnos_copiar_obra_social before insert or update of estado on public.turnos
  for each row execute function public.turnos_copiar_obra_social();
```

`unaccent` ya está instalado (decisión 2). El trigger nuevo de `turnos`
corre antes que `turnos_registrar_evento` (orden alfabético) y no le
cambia nada.

### Paso 2. Workflow nuevo `Guardar obra social` (Codex)

Nodos, en orden: `Recibir pedido` (executeWorkflowTrigger 1.2) →
`Resolver obra social` (Postgres 2.6, executeQuery) → `Armar respuesta`
(Code 2, runOnceForEachItem). Settings `executionOrder: v1`.

- **Inputs del trigger** (todos los que vienen del modelo, string; patrón
  de `$fromAI` con vacíos): `cliente_id` (number, lo fija el Cerebro),
  `operacion` (string), `obra_social` (string), `numero` (string),
  `dentista_id` (string).
- **`Resolver obra social`:** una sola consulta con CTEs, parámetros
  `[$json.cliente_id, $json.operacion, $json.obra_social, $json.numero,
  $json.dentista_id]` (`dentista_id` como `nullif($5,'')::bigint`).
  `alwaysOutputData: true`, `retryOnFail: true`, `maxTries: 3`,
  `waitBetweenTries: 3000`, `onError: continueRegularOutput` (patrón 36:
  la escritura es idempotente, repetirla no duplica). **Siempre devuelve
  exactamente una fila** (`select ... from (select 1) uno left join ...`).
  Reglas:
  1. **Normalizar** lo que escribió: `lower(unaccent(trim(texto)))`, espacios
     repetidos a uno.
  2. **Particular:** si queda en `particular`, `no tengo`, `ninguna`, `no` o
     `sin obra social` → `es_particular = true`.
  3. **Buscar** en `obras_sociales` activas: coincide si el normalizado es
     igual al nombre normalizado, a un alias normalizado, o empieza por el
     nombre normalizado + espacio ("osde 210" → OSDE). Se agrupa por
     `nombre`: 0 nombres = no está en la lista; 1 = encontrada; 2 o más =
     ambigua.
  4. **Quién la toma** (si hay 1 nombre): los `dentista_id` de sus filas;
     si la fila es para todos (`dentista_id` NULL), todos los
     `clientes.rol = 'dentista'`. Siempre filtrando `mostrar_a_pacientes`.
     Devuelve ids y nombres.
  5. **Por operación:**
     - `consultar`: no escribe nada. Con texto vacío, devuelve la lista de
       nombres activos (para "¿con cuáles trabajan?").
     - `guardar`: no escribe si es ambigua o si el texto viene vacío
       (vuelve `guardada: false` con el motivo). Si no, en una sola
       sentencia (CTE con `update ... returning` + `insert ... select`):
       `clientes.obra_social` = nombre de la lista si se encontró, el texto
       tal cual si no está en la lista, `'particular'` si es particular;
       `obra_social_confirmada_at = now()`; `obra_social_numero` = el
       número si vino, **se conserva** si no vino y la obra social no
       cambió, **se borra** si cambió de obra social y no vino número; fila
       en `obra_social_cambios` (`origen = 'paciente'`, fijo) solo si el
       valor nuevo es distinto del anterior (comparando normalizado).
     - `reconfirmar`: solo `obra_social_confirmada_at = now()` del valor
       guardado; no toca el historial. Si el paciente no tiene nada
       guardado, `guardada: false`, `motivo: 'sin_obra_social_guardada'`.
     - Cualquier otro valor de `operacion`: `motivo: 'operacion_invalida'`,
       sin escribir.
  6. **Cliente inexistente:** `guardada: false`, `motivo:
     'cliente_inexistente'`, sin error.
- **`Armar respuesta`:** si el Postgres falló (`$json.error` presente o sin
  `operacion`), devuelve `{ ok: false, motivo: 'error_base', mensaje: 'No
  se pudo guardar la obra social. No digas que quedó guardada.' }`. Si no:
  `{ ok: true, operacion, guardada, motivo, obra_social, es_particular,
  en_lista, ambigua, opciones_ambiguas: [nombres], aceptada,
  acepta_este_dentista (null si no vino dentista_id), dentistas_que_la_aceptan:
  [{dentista_id, nombre}], lista_aceptadas: [nombres] (solo en consultar
  sin texto) }`. `aceptada = en_lista && !es_particular`. Ids como número.

> ✅ (29/10, Codex) Construido en borrador: `ylvu7DtlZ2iRpja2`, sin
> publicar ni ejecutar, credencial `Postgres account`. Decisiones fuera del
> encargo: motivos `obra_social_vacia` y `obra_social_ambigua`; en
> `reconfirmar`, la aceptación se resuelve con la obra social guardada; si
> la operación es inválida y el cliente no existe, gana
> `operacion_invalida`; `motivo: null` sin impedimentos y
> `lista_aceptadas: []` fuera de `consultar` sin texto.
> ✅ Validado (29/10): `n8n_validate_workflow` con 0 errores y 0 avisos; el
> revisor Sonnet dijo "Coincide". Observaciones menores, que no traban nada
> (Claude): `trim` no saca tabs ni saltos de línea, y el número no se
> recorta (el modelo casi nunca los manda); `acepta_este_dentista` da
> `false`, no `null`, si es particular, no está en la lista o es ambigua
> (el Cerebro decide con `aceptada`); `lista_aceptadas` no filtra por
> `mostrar_a_pacientes`; un `dentista_id` no numérico termina en
> `error_base`. Se ven en la parte A de `## Verificación`.

### Paso 3. Los otros sub-workflows (Codex)

- **`Consultar disponibilidad` → `Calcular slots libres`:** sacar el bucle
  de slots a una función `slotsDe(id)` (misma cuenta: franjas de
  `franjasDe(id)`, ocupados de `ocupadosDe(id)`, paso 15, duración del
  tratamiento) y usarla para `respuesta.slots` (resultado idéntico al de
  hoy). Nuevo: si **no** hay `horaDeseada` y `otrosIds.length > 0`,
  `respuesta.slots_en_otros = otrosIds.map(id => ({ dentista_id: id,
  atiende_ese_dia: franjasDe(id).length > 0, slots: slotsDe(id) }))`. Con
  `horaDeseada`, nada cambia. Los campos de hoy, las exclusiones
  (`excluir_turno_id`), los bloqueos y el cruce por consultorio compartido
  quedan como están (vienen de `Turnos ocupados del día`, que no se toca).
- **`Agendar turno`:** trigger suma el input `como_particular` (string).
  `Insertar turno`: refrescar el esquema de columnas (aparecen
  `obra_social` y `obra_social_numero`) y mapear `obra_social` =
  `={{ $('Agendar turno').item.json.como_particular === 'true' ?
  'particular' : null }}`; `obra_social_numero` sin mapear. Con NULL, el
  trigger copia la del paciente. `Reactiva turno existente`: query
  `UPDATE turnos SET estado = 'confirmado', modificado_por = 'paciente',
  obra_social = CASE WHEN $2 = 'true' THEN 'particular' END,
  obra_social_numero = NULL WHERE id = $1 RETURNING id`, parámetros `={{
  [$json.id, $('Agendar turno').item.json.como_particular || ''] }}`. Nada
  más en este workflow.
- **`Sincronizar turno con Calendar`:** `Traer turno completo` suma
  `t.obra_social, t.obra_social_numero` al `SELECT`. En
  `Crear turno en Google Calendar1` y en `Actualizar evento`, el
  `jsonBody` suma `"description": {{ JSON.stringify(<línea>) }}`, con
  `<línea>` = `'Obra social: ' + obra_social + (numero ? ' (n.º ' + numero
  + ')' : '')` si `obra_social` no es NULL ni `'particular'`, y `''` si
  no. Las dos leen de `$('Traer turno completo').item.json`. El resto del
  body queda igual.
- **`Consultar agenda propia` → `Turnos agendados del dentista`:** suma
  `t.obra_social, t.obra_social_numero` al `SELECT`. El Code ya pasa todo
  con `...$json`.

> ✅ (29/10, Codex) Construido en los borradores, sin decisiones fuera del
> encargo. Respaldos `respaldos-n8n/<id>-2026-10-29-0221.json`. `updatedAt`
> nuevos: disponibilidad 2026-10-29T05:23:09.101Z, `Agendar turno`
> 05:23:23.589Z, Calendar 05:23:38.145Z, agenda propia 05:23:46.429Z.
> `n8n_validate_workflow`: 0 errores en los 4 (el aviso de `executeOnce` en
> `Horario de atención` ya estaba). **A mirar en la parte A:** que el
> `null` de `obra_social` en `Insertar turno` llegue como NULL y no como
> `''`; si llega `''`, el trigger no copia la obra social del paciente.
> ✅ Validado (29/10): revisor Sonnet "Coincide" en la vuelta 1 (48 nodos;
> nada fuera del encargo). Riesgo anotado, no diferencia: `Actualizar
> evento` siempre manda `description`, así que pisa una descripción
> escrita a mano en Calendar (lo pide el encargo).

### Paso 4. Cerebro (Codex)

1. **Conexiones:** quitar `Armar nota de seguimiento` → `Edit Fields`.
   Agregar `Armar nota de seguimiento` → `Traer contexto de turno` →
   `Armar contexto de turno` → `Edit Fields`. Así sigue andando para el
   paciente que entra por `Crear cliente nuevo` (todo lee
   `$('Preparar entrada').item.json.clienteId`) y `Edit Fields` sigue
   siendo el último antes del `AI Agent` (patrón 38: `conversationId` y
   `accountId` no se pierden).
2. **`Traer contexto de turno`** (Postgres 2.6, executeQuery,
   `alwaysOutputData: true`, `onError: continueRegularOutput`, retry 3 ×
   3000). Parámetro `={{ [$('Preparar entrada').item.json.clienteId] }}`.
   Una fila siempre (`from (select 1) uno left join ...`), con:
   - de `obra_social_ajustes` (id 1): `os_modo`, `os_obligatoria`,
     `os_pide_numero`, `os_reconfirmar_dias`;
   - del paciente: `obra_social`, `obra_social_numero`,
     `os_dias_desde_confirmada` (días enteros desde
     `obra_social_confirmada_at`, en la zona de `recuperacion_ajustes`
     como `Buscar seguimiento`);
   - `os_dentistas_que_la_aceptan` (json `[{dentista_id, nombre}]`): misma
     regla 3-4 del paso 2 aplicada al valor guardado; `[]` si es NULL o
     particular; `os_en_lista` (bool);
   - de `asignacion_ajustes` (id 1): `as_modo`, `as_modo_sin_historial`,
     `as_ofrecer_otros`, `as_habitual_meses`;
   - **dentista de siempre** (decisión 1 de `asignar-dentista.md`, con la
     consulta exacta): `proximo` = turno `confirmado` con `fecha +
     hora_inicio` > ahora (zona Argentina), el más cercano; si no hay,
     `ultimo` = turno `confirmado` o `atendido` con `fecha + hora_inicio`
     ≤ ahora y `fecha` ≥ hoy − `habitual_meses` meses, el más reciente
     (desempate: `hora_inicio` desc, `id` desc). El elegido se cruza con
     `clientes` (`rol = 'dentista'`, `mostrar_a_pacientes`); si no se
     muestra a pacientes, **ninguno** (no se busca otro). Devuelve
     `habitual_id`, `habitual_nombre`, `habitual_visitas` (turnos
     `atendido` o `confirmado` pasados con ese dentista) y
     `habitual_ultima` (`DD/MM` del último turno pasado con él, NULL si no
     hay).
3. **`Armar contexto de turno`** (Code 2, runOnceForEachItem). Guarda: si
   `$json` viene vacío o con `error`, devuelve `{ notaObraSocial: '',
   notaAsignacion: '' }` (lo de hoy). Si no:
   - `notaObraSocial`: `''` si `os_modo` es `sin_configurar` o
     `no_trabaja`. Si es `informa` o `pide`: `Obra social del paciente:
     <valor | "no la sabemos" | "particular">` + (si hay valor en lista)
     `· la toman: <Nombre (id)>, ...` o (si no está en la lista) `· no
     está entre las que acepta la clínica` + (solo `pide`) `· confirmarla
     en este turno: sí|no` (sí si hay valor y `reconfirmar_dias = 0` o
     `os_dias_desde_confirmada >= reconfirmar_dias`) + una segunda línea
     `Ajustes de obra social: <modo> · obligatoria: sí|no · número de
     afiliado: sí|no`.
   - `notaAsignacion`: `''` si `as_modo = 'preguntar'`. Si no:
     `Asignación de dentista: <mismo de siempre | primero libre> · nuevos:
     <preguntar | primero libre> · ofrecer otros: sí|no` + segunda línea
     `Dentista de siempre: <Nombre (id), N visitas, último turno DD/MM |
     ninguno>` (la segunda solo en `mismo_dentista`).
4. **`Edit Fields`:** dos asignaciones nuevas, string,
   `notaObraSocial = {{ $('Armar contexto de turno').item.json.notaObraSocial
   || '' }}` y `notaAsignacion` igual. Las 5 de hoy quedan iguales.
5. **Tool nueva `Call 'Guardar obra social'`** (toolWorkflow 2.2, workflow
   del paso 2, `defineBelow`): `cliente_id = {{ $('Preparar
   entrada').item.json.clienteId }}`; `operacion`, `obra_social`, `numero`,
   `dentista_id` con `$fromAI(..., 'string', '')`. Descripción: la escribe
   Claude (va con el prompt). **Queda sin conectar** (esta clínica está en
   `sin_configurar`); se conecta como `ai_tool` a `AI Agent` y a `AI
   Agent(reintento)` solo al activar el perfil (abajo).
6. **`Call 'Agendar turno'`:** suma `como_particular` =
   `$fromAI('como_particular', 'true solo si el paciente eligió venir como
   particular a este turno aunque tenga obra social; vacío si no', 'string',
   '')`, y el esquema lo suma como string.
7. **`Call 'Consultar disponibilidad'`:** la descripción suma una oración
   (texto de Claude) sobre `slots_en_otros`. Los parámetros no cambian.

> ✅ (29/10, Codex) Construido en el borrador (lote atómico de 11
> operaciones), updatedAt 2026-10-29T05:30:24.636Z; respaldo
> `respaldos-n8n/5ap95dap1xBGUVTw-2026-10-29-0226.json`. Tool nueva sin
> conectar. Decisiones fuera del encargo: "sin turno pasado" cuando el
> dentista de siempre sale de un turno futuro y no hay uno pasado;
> desempate de turnos futuros por `id` ascendente. `n8n_validate_workflow`:
> 0 errores (avisos de siempre + la tool sin conectar).
> **Validado (29/10), vuelta 1:** el revisor Sonnet encontró 1 diferencia y
> el resto coincide (diff de versiones: solo los 3 nodos nuevos, los 3
> modificados y las conexiones pedidas).
> - **1. "Dentista de siempre" ≠ aviso de derivación.** El encargo (punto 2)
>   pide `ultimo` = turno `confirmado` o `atendido`, pasado y dentro de
>   `habitual_meses`. La decisión 1 de `asignar-dentista.md` y el nodo
>   `Buscar dentistas a avisar` (`pU7IB0AHZpsh0brO`) usan "último que no sea
>   `error`", sin tope de fecha y sin `mostrar_a_pacientes`. Ejemplo: un
>   paciente con un turno `atendido` con el 9 y uno posterior `cancelado`
>   con el 10. El contexto dice el 9 y el aviso va al 10. **Clasificación
>   (Claude): hueco del encargo, menor**, porque hoy la asignación está en
>   `preguntar` y la línea no se usa. Se queda lo del encargo, que es más
>   correcto: un turno cancelado no hace "dentista de siempre". Para cumplir
>   la decisión 1 (el aviso y el turno van al mismo dentista), queda
>   pendiente pasar `Buscar dentistas a avisar` a la misma regla. Ese
>   workflow no se toca en esta tanda: es un S aparte, antes de prender
>   `mismo_dentista` en alguna clínica.
> - Observaciones menores: "1 visitas"; "la toman:" vacío si no queda
>   ningún dentista mostrable.

### Paso 5. Prompt con módulos por clínica

- **`scripts/armar-prompt.py`** (Codex, `workspace-write`): acepta bloques
  `<!-- si obra_social=pide,informa -->` … `<!-- fin si -->` (y lo mismo
  con `asignacion=`) y deja solo los que coinciden con el perfil. El perfil
  sale de `config/datos-clinica.local.md` (claves nuevas
  `MODO_OBRA_SOCIAL`, `MODO_ASIGNACION`; por defecto `sin_configurar` y
  `preguntar`) o de `--perfil obra_social=...,asignacion=...`. Los
  marcadores nunca quedan en la salida. Bloques mal cerrados o modos
  desconocidos → error, sin escribir. **Prueba del script:** con el perfil
  por defecto, la salida es igual, byte a byte, al `systemMessage` del
  borrador actual más solo las 2 líneas nuevas del contexto (`{{
  $('Edit Fields').item.json.notaObraSocial }}` y `notaAsignacion`).
  Sigue el cuidado de saltos de línea (memoria del CRLF).
- **Texto del prompt** (Claude): módulos `obra_social=no_trabaja`
  (pipeline 6: "no trabajamos con obras sociales, se atiende como
  particular"), `informa` (pipeline 6 con la tool en `consultar`; nunca
  guarda), `pide` (pipeline 2: excepción del paso 1, pasos 6-7 con nombre y
  obra social juntos, reconfirmar, no aceptada → particular u otro
  dentista con `como_particular`, obligatoria/número según el contexto);
  `asignacion=mismo_dentista` y `primero_libre` (pipeline 2, pasos 1, 4 y
  5). Con `sin_configurar` y `preguntar` el texto es el de hoy. **Siempre**
  (fuera de módulos): pipeline 4, paso 5 deja de ofrecer otro dentista (si
  lo pide, es un turno nuevo con otro dentista: se cancela este y se saca
  otro, con su confirmación). Orden de las reglas en todos los módulos:
  primero quién puede atender (tabla de restricciones del prompt + quién
  toma la obra social), después la preferencia (dentista nombrado, el de
  siempre, primero libre); un incompatible se explica, nunca se cambia sin
  decirlo. En `primero_libre`, el dentista principal de la llamada es el
  primero de "Tabla de dentistas" entre los que pueden atender, y los demás
  van en `otros_dentistas_ids`; si nadie tiene lugar ese día, se dice y se
  ofrece otro día.
- **Cargar** en el borrador con el procedimiento de la memoria "cargar un
  prompt largo" y verificar igualdad exacta.
- **Regla de las fotos:** entra en esta misma carga solo si su texto ya
  está escrito en `fotos-en-recepcion.md`; si no, va aparte.

> ✅ (29/10) Script construido por Codex. Pruebas: A, salida idéntica
> byte a byte con el perfil por defecto; B, 4 perfiles de 4; C, 11 errores
> de 11. Sin decisiones fuera del encargo. Revisor Sonnet: "Coincide",
> con riesgos. Por el riesgo 1 (un `<!-- si -->` mal escrito quedaría en el
> prompt sin aviso), Claude sumó un aviso "Ojo, quedaron comentarios
> <!--" para las líneas que empiezan con `<!--`. Con el prompt real no
> salta. Los demás riesgos son errores estrictos y quedan como están.
> Claves en `config/datos-clinica.example.md`.
> ✅ (29/10, Claude) Texto v43 en `prompt de agentes/cerebro/prompt-cerebro.md`.
> Con el perfil por defecto, la diferencia contra el borrador es la
> esperada: las 2 líneas de contexto y el pipeline 4 paso 5. Además cambia
> una palabra: el script cambia "Dueño" por el nombre completo de la ficha y
> en el borrador estaba solo el nombre de pila (una nota interna del
> prompt). Decisión de Claude en el pipeline 4 paso 5: con otro dentista,
> **primero se agenda el nuevo y recién después se cancela el viejo**. Así,
> si el nuevo falla, el paciente no se queda sin turno. Los 3 perfiles
> prendidos arman sin error. **Validación del texto, vuelta 1 (Codex,
> high):** 15 hallazgos. Todos, salvo el 15 y parte del 14, son de módulos
> apagados. Claude los corrigió en el texto:
> - en `otros_dentistas_ids` van solo los que toman la obra social;
> - salidas cuando no hay nadie compatible o la obra social no está en la
>   lista;
> - elegir particular no saltea la fecha;
> - "no tengo" no es una incompatibilidad;
> - "lo pago particular" usa `como_particular` sin cambiar la afiliación;
> - el número se pide solo junto con la pregunta de la obra social;
> - prioridad del dentista nombrado sobre el de siempre;
> - "primero libre" reemplaza los pasos 2-5 y no se frena con
>   `atiende_ese_dia: false` del primero;
> - pipeline 6 aclara la excepción de herramienta;
> - pipeline 10 paso 5 tiene módulo;
> - pipeline 4 paso 5 arma el turno nuevo desde el paso 1.
> Con el perfil por defecto siguen siendo las mismas 3 diferencias.
> **Vuelta 2 (Codex):** 3 puntos a medias y 6 nuevos. Como es la segunda
> vuelta, Claude los corrigió y revisó el pipeline 2 en persona:
> - "primero libre" vuelve a consultar si elige en otro mensaje, y con hora
>   puntual usa los mismos ids;
> - ambigua: se frena hasta que conteste (también en el pipeline 6);
> - "sigo con la misma + número" usa `guardar`;
> - "lo pago particular" no vuelve a ofrecer las salidas;
> - pipeline 4 paso 5 cancela con el `turno_id` de "Consultar mis turnos"
>   de ese mismo mensaje;
> - la excepción de "ofrecer otros: no" vale también en el pipeline 11.
> **Límite que queda:** el contexto no dice si ya tenemos el número de
> afiliado. El número se pide solo junto con la pregunta de la obra social,
> así que un paciente con la obra social guardada sin número y sin
> reconfirmación pendiente no lo va a dar. Se arregla sumando el dato a
> `notaObraSocial` si la clínica pide número.
> **Hueco para activar un perfil:** `tratamientos.pide_obra_social` no lo
> lee ningún nodo (ni el contexto ni la tool). Mientras se pida a todos los
> tratamientos (por defecto) no cambia nada. Si la clínica contesta "solo
> algunos tratamientos", hay que sumarlo al contexto o a la tool antes de
> prender `pide`.

### Activar un perfil (cuando la clínica conteste; lo hace Claude)

1. `UPDATE` de `obra_social_ajustes` / `asignacion_ajustes` y carga de
   `obras_sociales` (y `tratamientos.pide_obra_social` si no es a todos),
   con `db.py`.
2. Claves `MODO_*` en `config/datos-clinica.local.md` → `armar-prompt.py` →
   cargar el prompt.
3. Si obra social queda en `informa` o `pide`: conectar `Call 'Guardar
   obra social'` a los dos agentes; si vuelve a `sin_configurar` o
   `no_trabaja`, desconectarla.
4. Una pasada por la bandeja con el caso del perfil nuevo. Cambiar de
   perfil renueva el caché una vez; después queda fijo.

### Orden de construcción

Paso 1 (Claude, OK) → paso 2 → paso 3 → paso 4 (Codex, una tanda, de a un
Codex por vez) → `armar-prompt.py` (Codex) → texto del prompt (Claude) →
carga. Validar: `n8n_validate_workflow` en los 6 (Claude) + revisor Sonnet
contra este encargo. Probar: sección de abajo. Terminó cuando los 6
workflows validan, el revisor dice "Coincide" y el script pasa su prueba.

## Ronda 1 (31/10): el filtro de obra social pasa del prompt al código

**Origen:** pregunta de Dueño al planificar
`reagendar-con-otro-dentista.md`. No es una falla vista en una ejecución:
es un cambio de diseño, decidido con Dueño el 31/10 (sigue la
recomendación de Claude). Vuelve a la etapa 2. Revisión de Codex del
encargo (31/10, 15 puntos) incorporada; resumen al final de la ronda.

**Hoy (lo construido el 29/10):** `Consultar disponibilidad` no sabe de
obras sociales. El contexto le dice al bot "la toman: Dentista B (id),
Dentista C (id)", y el prompt (módulo `pide`) le pide que meta en
`otros_dentistas_ids` solo a esos y que no ofrezca al principal si no la
toma. El cruce lo hace el modelo.

**Por qué cambiarlo:**
1. Es una regla de sí o no: un dentista toma IOMA o no la toma. Una
   consulta a la base la resuelve siempre bien. El modelo puede
   equivocarse al cruzar dos listas, y ya hubo fallas de ese tipo (el bot
   dice algo que no sale de lo que devolvieron las herramientas).
2. La misma regla hace falta en el pipeline 2 (sacar turno) y en el 4
   (reagendar con otro dentista, plan aparte). En código se arregla en un
   solo lugar.
3. El prompt queda más corto: solo explica lo que la herramienta devolvió.

**Por qué dentro de `Consultar disponibilidad` y no una herramienta
aparte:** una herramienta más es un paso más que el modelo puede saltearse.
Con el filtro adentro, los horarios que ve el bot ya son solo de dentistas
compatibles. Además, `Agendar turno` rechaza un dentista incompatible, por
si el bot lo pide igual.

### Decisiones de la ronda

1. **Cuándo filtra** (la misma regla en los dos workflows): `modo` de
   `obra_social_ajustes` es **`pide`** (no `informa`: en `informa` el bot
   solo informa, nunca guarda ni filtra, igual que el prompt de hoy), la
   obra social del paciente se resuelve a un `nombre` activo de
   `obras_sociales`, y el turno **no** es como particular. Si no se cumple
   todo eso, no filtra:
   - sin obra social guardada → como hoy (en `pide` el bot la pregunta antes);
   - `particular` → la atiende cualquiera;
   - obra social que no está en la lista → la clínica no la toma con nadie,
     y el bot ofrece particular (eso ya lo dice el prompt y se queda).
2. **Qué obra social se mira:**
   - Si la llamada trae `excluir_turno_id` (reagendar), la del **turno**
     (`turnos.obra_social`, la "foto" que el turno conserva al reagendar,
     migración 0002). Si ese turno es `particular`, no filtra. Si la foto
     está vacía, la de la ficha.
   - Si no, la de la **ficha** (`clientes.obra_social`).
   - `Agendar turno` siempre mira la ficha, porque crea un turno nuevo y el
     trigger le pone la de la ficha. Solo difieren si el paciente cambió de
     obra social después de sacar el turno y lo pasa a otro dentista. Ahí
     manda la ficha, que es la que el turno nuevo va a tener.
3. **Resolver el texto igual que `Guardar obra social`:** minúsculas, sin
   tildes, espacios, alias y "nombre + plan" ("osde 210" → OSDE). Una
   ficha corregida a mano tiene que dar lo mismo en las dos herramientas.
   Se copia la misma lógica en la consulta común (abajo).
4. **Quién la toma:** filas activas con ese `nombre`; `dentista_id` NULL =
   todos los `rol = 'dentista'`. Siempre con `mostrar_a_pacientes = true`,
   igual que `Guardar obra social`.
5. **Si falla la consulta:**
   - `Consultar disponibilidad` no filtra (lo de hoy): un horario mostrado
     de más no saca un turno, porque `Agendar turno` vuelve a comprobar.
   - `Agendar turno` **no agenda**: contesta `motivo:
     'error_obra_social'`, "No pude comprobar la obra social, probá de
     nuevo en un momento". No es fail-open: si `Agendar turno` deja pasar
     un error, la garantía de la ronda no existe (patrón 39). Con obra
     social apagada también corta, pero una base que falla aquí también
     falla en `Revalidar slot libre`, así que no cambia lo que vive el
     paciente.
6. **Principal incompatible y sin otros:** `Consultar disponibilidad`
   devuelve `slots: []` y, en `no_toman_su_obra_social`, la lista
   `la_toman_ids` (los que sí la toman). El prompt le indica volver a
   llamar con `dentista_id` = el primero de esa lista que haga el
   tratamiento y `otros_dentistas_ids` = el resto. Si nadie la toma y hace
   el tratamiento, ofrecer particular.
7. **Otros llamadores** (Codex: 70 workflows mirados): `Consultar
   disponibilidad` la llaman el Cerebro, el Asesor dentista y
   `Renegociación de turno`. Los dos últimos no mandan `cliente_id`: no
   filtran, como hoy. `Agendar turno` lo llama solo el Cerebro (y
   `Reagendar turno` con el plan aparte, que le pasa `cliente_id`).

### Encargo de la ronda 1 (Codex)

`updatedAt` a re-listar antes de construir (leídos 31/10, coinciden):
`Consultar disponibilidad` 2026-10-29T05:23:09.101Z, `Agendar turno`
2026-10-29T05:23:23.589Z, Cerebro 05:50:54.911Z. Se construye sobre los
borradores de esta tanda. Credencial de todo Postgres nuevo: `Postgres
account` (la de los nodos vecinos). Todo Postgres nuevo: `operation:
executeQuery`, `alwaysOutputData: true`, retry 3 × 3000,
`onError: continueRegularOutput`.

**Consulta común** (`$1` = `cliente_id` como texto, `$2` =
`como_particular`, `$3` = `excluir_turno_id` como texto o `''`). La
normalización y el cruce con alias son los de `Resolver obra social` de
`Guardar obra social`, copiados tal cual:

```sql
WITH aj AS (SELECT modo FROM public.obra_social_ajustes WHERE id = 1),
turno AS (
  SELECT t.obra_social FROM public.turnos t
  WHERE t.id = nullif($3::text, '')::bigint
    AND t.cliente_id = nullif($1::text, '')::bigint
),
pac AS (
  SELECT coalesce(nullif((SELECT obra_social FROM turno), ''), c.obra_social) AS valor
  FROM public.clientes c WHERE c.id = nullif($1::text, '')::bigint
),
norm AS (
  SELECT nullif(regexp_replace(lower(public.unaccent(trim(valor))),
                '[[:space:]]+', ' ', 'g'), '') AS n
  FROM pac
),
activas AS (
  SELECT o.nombre, o.alias, o.dentista_id,
         regexp_replace(lower(public.unaccent(trim(o.nombre))),
                        '[[:space:]]+', ' ', 'g') AS nombre_normalizado
  FROM public.obras_sociales o WHERE o.activa = true
),
os AS (
  SELECT DISTINCT a.nombre FROM activas a, norm
  WHERE norm.n IS NOT NULL
    AND norm.n NOT IN ('particular', 'no tengo', 'ninguna', 'no', 'sin obra social')
    AND (norm.n = a.nombre_normalizado
         OR left(norm.n, length(a.nombre_normalizado) + 1) = a.nombre_normalizado || ' '
         OR EXISTS (SELECT 1 FROM unnest(a.alias) AS al(texto)
                    WHERE norm.n = regexp_replace(lower(public.unaccent(trim(al.texto))),
                                                  '[[:space:]]+', ' ', 'g')))
)
SELECT
  coalesce((SELECT modo FROM aj) = 'pide', false)
    AND coalesce($2::text, '') <> 'true'
    AND (SELECT count(*) FROM os) = 1 AS filtra,
  (SELECT min(nombre) FROM os) AS obra_social,
  coalesce((
    SELECT jsonb_agg(DISTINCT c.id)
    FROM public.clientes c
    WHERE c.rol = 'dentista' AND c.mostrar_a_pacientes = true
      AND EXISTS (SELECT 1 FROM activas a, os
                  WHERE a.nombre = os.nombre
                    AND (a.dentista_id IS NULL OR a.dentista_id = c.id))
  ), '[]'::jsonb) AS aceptan_ids
```

(Con 2 o más nombres, o sea ambigua, no filtra: lo resuelve el bot con
`Guardar obra social`. Cliente inexistente → `filtra = false`. Un
`cliente_id` no numérico hace fallar la consulta: lo cubre la decisión 5.)

**`Consultar disponibilidad`** (`O0HPAy2gzbT3uveh`)
1. Trigger: suma los inputs `cliente_id` (string) y `como_particular`
   (string). Los 6 de hoy quedan igual.
2. Nodo nuevo `Quién toma su obra social` (Postgres 2.6, la consulta
   común, `executeOnce: true`), `queryReplacement` =
   `={{ [String($('Consultar disponibilidad').first().json.cliente_id ?? ''), $('Consultar disponibilidad').first().json.como_particular || '', String($('Consultar disponibilidad').first().json.excluir_turno_id ?? '')] }}`.
   Conexiones: quitar `Horario de atención` → `Calcular slots libres`;
   agregar `Horario de atención` → `Quién toma su obra social` y
   `Quién toma su obra social` → `Calcular slots libres`. Posición
   [1120, 96]; `Calcular slots libres` pasa a [1344, 96].
3. `Calcular slots libres`:
   - inmediatamente después de la línea que arma `otrosIds`:
     ```js
     const os = $('Quién toma su obra social').first().json || {};
     const filtra = os.filtra === true;
     const aceptan = new Set((Array.isArray(os.aceptan_ids) ? os.aceptan_ids : JSON.parse(os.aceptan_ids || '[]')).map(Number));
     const principalNoLaToma = filtra && !aceptan.has(dentistaId);
     const noLaToman = filtra ? [dentistaId, ...otrosIds].filter(id => !aceptan.has(id)) : [];
     const otrosCompatibles = filtra ? otrosIds.filter(id => aceptan.has(id)) : otrosIds;
     ```
   - en los **dos** bloques que hoy usan `otrosIds` (`hora_deseada_en_otros`
     y `slots_en_otros`), `otrosIds` pasa a `otrosCompatibles`, incluidas
     sus condiciones `otrosIds.length`;
   - justo antes de `return [{ json: respuesta }];`:
     ```js
     if (principalNoLaToma) {
       respuesta.slots = [];
       if (horaDeseada) respuesta.hora_deseada_disponible = false;
     }
     if (filtra && noLaToman.length > 0) {
       respuesta.no_toman_su_obra_social = {
         obra_social: os.obra_social,
         dentistas_ids: noLaToman,
         la_toman_ids: [...aceptan],
       };
     }
     ```
   - nada más cambia (franjas, ocupados, bloqueos y consultorio compartido
     siguen viniendo de `Turnos ocupados del día`, sin filtro: un turno de un
     dentista incompatible sigue ocupando el sillón).

**`Agendar turno`** (`mzjO31ZGj9opz0d4`)
4. Nodo nuevo `¿Toma su obra social?` (Postgres 2.6, la consulta común),
   `queryReplacement` =
   `={{ [String($('Agendar turno').item.json.cliente_id ?? ''), $('Agendar turno').item.json.como_particular || '', ''] }}`.
   Posición [224, -224].
5. If nuevo `¿Dentista compatible?` (If 2.3, `typeValidation: strict`),
   tres salidas con dos If en cadena:
   - `¿Comprobó la obra social?`: booleano `true` sobre
     `={{ typeof $json.filtra === 'boolean' }}`. false → `Responder error
     de obra social`; true → `¿Dentista compatible?`.
   - `¿Dentista compatible?`: booleano `true` sobre
     `={{ $json.filtra !== true || (Array.isArray($json.aceptan_ids) ? $json.aceptan_ids : JSON.parse($json.aceptan_ids || '[]')).map(Number).includes(Number($('Agendar turno').item.json.dentista_id)) }}`.
     true → `Revalidar slot libre`; false → `Responder no toma su obra
     social`.
   Posiciones [448, -224] y [672, -224].
6. Conexiones: quitar `Agendar turno` → `Revalidar slot libre`; agregar
   `Agendar turno` → `¿Toma su obra social?` → `¿Comprobó la obra
   social?`, más las salidas del punto 5.
7. `Revalidar slot libre`: su `queryReplacement` lee `$json` del trigger.
   Pasa a
   `={{ [$('Agendar turno').item.json.dentista_id, $('Agendar turno').item.json.fecha, $('Agendar turno').item.json.hora_inicio, $('Agendar turno').item.json.tratamiento_id] }}`.
8. `Responder no toma su obra social` (Set 3.4, `includeOtherFields:
   false`): `disponible` (boolean) = false, `motivo` (string) =
   `no_toma_obra_social`, `mensaje` (string) = "Ese dentista no atiende la
   obra social del paciente. No se agendó nada. Ofrecé un dentista que la
   tome o venir como particular." Posición [896, -320].
9. `Responder error de obra social` (Set 3.4): `disponible` = false,
   `motivo` = `error_obra_social`, `mensaje` = "No pude comprobar la obra
   social del paciente. No se agendó nada. Probá de nuevo en un momento."
   Posición [672, -416].

**Cerebro** (`5ap95dap1xBGUVTw`, borrador v43)
10. Tool `Call 'Consultar disponibilidad'`: el esquema
    (`workflowInputs.schema`) suma `cliente_id` y `como_particular`, los
    dos `type: string`, `display: true`, `removed: false`, como los de hoy.
    Valores: `cliente_id` = `={{ $('Preparar entrada').item.json.clienteId }}`
    (fijo, no `$fromAI`); `como_particular` = `={{ $fromAI('como_particular', 'true solo si el paciente eligió venir como particular a este turno; vacío si no', 'string', '') }}`.
    La descripción de la tool suma esta oración al final: "Si el paciente
    tiene obra social, la herramienta ya deja afuera a los dentistas que no
    la toman y lo dice en `no_toman_su_obra_social` (con `la_toman_ids`)."

**Prompt v44** (Claude, después de que Codex construya los 3 workflows;
cuidado: `armar-prompt.py` no acepta bloques anidados, los bloques nuevos
van como hermanos). Líneas de `prompt de agentes/cerebro/prompt-cerebro.md`
al 31/10:
11. Módulo `pide`, líneas 943-957: se saca "estén en las dos listas" /
    "usá solo esos también en `otros_dentistas_ids`" / el chequeo del
    principal. Queda: "Consultar disponibilidad ya deja afuera a los que no
    toman su obra social. Si devuelve `no_toman_su_obra_social`, eso va
    antes que cualquier otra respuesta de horarios: decíselo con
    naturalidad y ofrecé las dos salidas, con ese dentista como particular
    (volvé a consultar con `como_particular` "true") u otro que la tome
    (volvé a consultar con `la_toman_ids`, solo los que hacen el
    tratamiento). Si ninguno de `la_toman_ids` hace el tratamiento,
    ofrecé particular. Si `Agendar turno` devuelve `no_toma_obra_social`,
    lo mismo." Se conserva la salida de "no está entre las que acepta la
    clínica" (952-957).
12. Módulo `mismo_dentista`, líneas 962-967: se saca "y, si aplica, toma su
    obra social" y "Si no toma su obra social, decíselo…": lo resuelve la
    herramienta (punto 11).
13. "Primero libre", líneas 977-978: "los que pueden atenderlo" = los que
    hacen el tratamiento (la obra social la filtra la herramienta).
14. `como_particular` "true" no solo al agendar (líneas 955 y 1102-1114):
    también en toda consulta y reconsulta de disponibilidad de ese mismo
    turno, una vez que eligió particular.
15. Pasos de "no hay horarios" (líneas 999 y 1063-1068) y "ocupado"
    (1132-1134): antes del caso genérico, si vino
    `no_toman_su_obra_social` o `no_toma_obra_social`, se usa la regla del
    punto 11 (no es "no hay lugar ese día"). `error_obra_social`: "no pude
    confirmarlo, probemos en un rato", sin decir que quedó agendado.
16. Líneas 1097-1117 (obra social conocida recién al confirmar): se
    conservan guardar/reconfirmar, ambigüedad, errores, obligatoriedad y
    la elección particular. 1107-1114 pasa a: "después de guardarla, volvé
    a llamar a Consultar disponibilidad con el mismo horario: si devuelve
    `no_toman_su_obra_social`, seguí la regla del punto 11".
17. Con el perfil por defecto (`sin_configurar` + `preguntar`) el texto
    armado no cambia: son todos módulos apagados. Se comprueba con la
    prueba del script (igualdad byte a byte).

**Qué no tocar:** `Guardar obra social`, `Sincronizar turno con Calendar`,
`Consultar agenda propia`, `Agendar turno (dentista)` (el dentista agenda
lo que quiere), el Asesor y `Renegociación de turno`. No publicar.

### Construcción de la ronda 1 (01/11)

Puntos 1-10 construidos por Codex en borrador (18:31-18:34 UTC). `updatedAt`
nuevos: `Consultar disponibilidad` 18:33:56.532Z, `Agendar turno`
18:33:59.603Z, Cerebro 18:34:04.617Z. Respaldos: antes
`respaldos-n8n/<id>-2026-11-01-1531.json`, después `...-1537.json`.

Puntos 11-17 (prompt v44) hechos por Claude en
`prompt de agentes/cerebro/prompt-cerebro.md`. Comprobado: con el perfil por
defecto, el cuerpo armado es igual al `systemMessage` del borrador, sin contar
un salto de línea inicial y salvo el título y la nota de versión, que no se
cargan. Por eso **no hay que cargar nada en n8n** para esta clínica; el texto
nuevo entra al prender `pide`.

**Decisiones fuera del encargo**
- Codex: `validate_workflow` de `n8n-nativo` solo acepta código SDK, así que
  validó una representación sin guardarla. Claude repitió la validación por ID
  con `n8n_validate_workflow`.
- Claude, punto 11: el aviso al paciente y las dos salidas van solo si el
  dentista que nombró o que le propuso el bot está en `dentistas_ids`. Si
  `no_toman_su_obra_social` trae solo otros dentistas (caso F4) o el paciente
  no eligió a nadie ("primero libre"), no se le menciona, y si no vinieron
  horarios se vuelve a consultar con `la_toman_ids` (decisión 6). Tal como
  estaba escrito, el bot le hablaría de un dentista que el paciente no pidió.
- Claude, punto 16: se conserva la salida de `aceptada` false. Si la obra
  social se conoce recién al confirmar y no está en la lista, la herramienta no
  filtra, así que volver a consultar no la detectaría y el turno se agendaría
  sin avisar.

**Validación (etapa 3, vuelta 1):** `n8n_validate_workflow` por ID sin errores
en `Consultar disponibilidad` y `Agendar turno`; el Cerebro lo validó Codex por
representación SDK (0 errores, advertencias ya existentes). Revisor Sonnet de
los puntos 1-10: "Coincide", sin patrones repetidos. Revisor Codex del prompt,
dos diferencias, las dos menores:

| # | Diferencia | Origen | Qué se hizo |
|---|---|---|---|
| 1 | Con `mismo_dentista`, "le propusiste" y "no eligió a nadie" se contradecían | Error de redacción de Claude | Corregido: "no nombró a nadie y vos tampoco le propusiste a nadie" |
| 2 | El título y la nota de versión cambian el texto armado | Hueco del encargo (punto 17) | Sin cambio: no se cargan en n8n. El cuerpo sigue igual al borrador, comprobado después de la corrección |

#### Resultado de la ronda 1 (01/11, inicio 18:42 UTC, Claude, sin OpenAI)

Por `ZZ Probar sub-workflow`, sobre el borrador. Correspondencia con el plan:
A = 12, B = 9, C = 10, D oculto = 36. Fechas: 4 y 5/11.

- **F1-F5 ✅** (ejec. 19685-19693). F1: `slots` de A vacíos, `slots_en_otros`
  solo B y C, `la_toman_ids` = 9, 10, sin el 36. F2: hora no disponible con A y
  libre en los otros. F3: sin otros, `la_toman_ids` igual. F4: B con horarios,
  otros solo C, avisa A. F5: particular, sin filtro.
- **F6 ✅** (19695-19705). Sin filtro: `particular`, vacía, inactiva y fuera de
  la lista. OS-2: todos menos el oculto. Alias "os uno": igual que F1.
- **F7 ✅** (19721, 19723, 19725). `informa`, `no_trabaja` y `sin_configurar`
  dan `filtra: false`. Se leyó ese campo, no la respuesta entera: con `filtra`
  false el código usa la misma lista de antes.
- **F8 ✅** (19708, 19709, 19719). Sin `cliente_id`, inexistente y vacío: sin
  filtro.
- **F9 ✅** (19712, 19713). Turno `particular`: sin filtro. Foto OS-2 con ficha
  OS-1: manda la foto.
- **F10 ✅** (19717, 19719). Un turno del 10 (incompatible, mismo consultorio)
  sigue ocupando el horario del 9, y su bloqueo también. Variante: "B" = 9,
  con una OS-4 que solo toma él.
- **Falla de la consulta en `Consultar disponibilidad` ✅** (19715, `cliente_id`
  no numérico): no filtra y responde, como pide la decisión 5.
- **F11 ✅** (19731): `no_toma_obra_social`; el turno 362 sigue en `error`, sin
  fila nueva ni evento.
- **F12 ✅**: incompatible con `como_particular` (19733) → turno 364 `particular`;
  compatible (19736) → turno 365 OS-1, los dos con evento.
- **F13 ✅** (19727): con `sin_configurar` agenda como hoy, turno 361.
- **F14 ✅ con una variante** (19744): `error_obra_social`, nada insertado. Se
  forzó la falla con un `cliente_id` no numérico en vez de una copia del
  workflow con una tabla inexistente: es el mismo camino (la consulta falla,
  `filtra` no llega) y no hubo que crear ni archivar otro workflow.
- **Regresión:** D1 y D2 quedan cubiertos por las respuestas de F5 y F8, D3 por
  19719. T1 (365), T2 (364) y T3 (19740, turno 363 reactivado) ✅. No se
  repitieron T4-T7 ni G1-G13: esos caminos no cambiaron en esta ronda. D1 no se
  comparó con llamar a cada dentista por separado.
- **Limpieza ✅ (18:48 UTC):** 4 eventos borrados por `Sincronizar turno con
  Calendar` (19747-19753); turnos 358-365, su historial, bloqueo 131, pacientes
  61-67 y obras sociales de ejemplo borrados; el 35 sin obra social, el 36
  oculto de nuevo, modo `sin_configurar`. Sin ejecuciones en error en
  `Consultar disponibilidad` ni `Agendar turno` desde las 18:30 UTC.
- **Sin probar (parte B, con OpenAI):** que el Cerebro pase `cliente_id` y
  `como_particular` a la herramienta, y que el bot siga el prompt v44 con `pide`.

### Pruebas de la ronda 1 (parte A, sin OpenAI)

**Preparación** (con `db.py`, marcadores de `pruebas/casos.md`): perfil
`modo = 'pide'`; 3 dentistas de prueba A, B y C que hacen el mismo
tratamiento, con horario el día de prueba (fecha futura, día hábil); B y C
en un mismo consultorio, A en otro; obras sociales de ejemplo: "OS-1"
tomada por B y C (filas con su `dentista_id`), "OS-2" con `dentista_id`
NULL (todos), "OS-3" inactiva, alias "os uno" para OS-1; un dentista D
oculto (`mostrar_a_pacientes = false`) que toma OS-1; pacientes de prueba
con OS-1, con OS-2, con "os uno", con `particular`, con OS-3 y sin obra
social.

`Consultar disponibilidad`:
- F1 paciente OS-1, principal A, otros B,C → `slots` de A vacíos,
  `slots_en_otros` solo B y C, `no_toman_su_obra_social` = A, con
  `la_toman_ids` = B, C (sin D).
- F2 lo mismo con `hora_deseada` → `hora_deseada_disponible` false,
  `hora_deseada_en_otros` sin A.
- F3 principal A sin otros → `slots` vacíos, `la_toman_ids` = B, C.
- F4 principal B compatible, otros A,C → `slots` de B, `slots_en_otros`
  solo C, `no_toman_su_obra_social` = A.
- F5 `como_particular = 'true'` → sin filtro.
- F6 paciente `particular`, sin obra social, con OS-3 (inactiva) o con una
  que no está en la lista → sin filtro. Paciente OS-2 → todos (sin D).
  Paciente "os uno" → igual que F1 (alias).
- F7 `modo = 'sin_configurar'`, `'no_trabaja'` e `'informa'` → sin filtro:
  respuesta igual a la de hoy, campo por campo.
- F8 sin `cliente_id` (como llaman el Asesor, `Renegociación de turno` y el
  Cerebro publicado), cliente inexistente o vacío → sin filtro.
- F9 reagendar (`excluir_turno_id`): turno `particular` de un paciente OS-1
  con A → sin filtro. Turno con foto OS-2 y ficha cambiada a OS-1 → mira
  OS-2 (todos).
- F10 sillón: turno confirmado de A (incompatible) a una hora; B,
  compatible, comparte consultorio con A en la variante → esa hora sigue
  ocupada para B. Bloqueo de B → sigue ocupando.

`Agendar turno`:
- F11 dentista incompatible → `no_toma_obra_social`; sin fila nueva, sin
  reactivar una fila `error` sembrada para ese horario, sin evento de
  Calendar y sin aviso.
- F12 incompatible con `como_particular = 'true'` → se agenda,
  `particular`. Compatible → se agenda como hoy.
- F13 `modo = 'sin_configurar'` → como hoy.
- F14 falla de la consulta (en una copia temporal del workflow, con
  `¿Toma su obra social?` apuntando a una tabla que no existe) →
  `error_obra_social`, nada insertado. La copia se archiva al terminar.

Además: repetir D1-D3 y los casos de `Agendar turno` de la parte A.
Volver a `modo = 'sin_configurar'` y limpiar todo al final (turnos,
eventos, obras sociales, dentistas y pacientes de prueba).

**Parte B** (con OpenAI, en la prueba general): elige particular y en el
mensaje siguiente pide otro horario (el filtro sigue apagado); obra social
descubierta al confirmar el horario; perfiles combinados `pide` +
`mismo_dentista` / `primero_libre`; los críticos 2-3 veces.

`reagendar-con-otro-dentista.md` se apoya en esto: su parte B ya no lleva
regla propia de obra social, y si el dentista nuevo no la toma,
`Agendar turno` lo rechaza solo.

### Revisión de Codex de la ronda (31/10)

15 puntos, todos incorporados: `mostrar_a_pacientes` (1); `Agendar turno`
no agenda si falla la consulta (2, decisión 5); turno particular o con otra
foto al reagendar, por `excluir_turno_id` (3, decisión 2); principal
incompatible sin otros, con `la_toman_ids` (4, decisión 6); conexiones,
`executeQuery`, credencial, tipos y texto de la tool (5); resolución con
alias igual a `Guardar obra social` (6, decisión 3); líneas exactas del
prompt a cambiar (7-10, puntos 11-16); ubicación del bloque en `Calcular
slots libres` (11); otros llamadores (12, decisión 7); casos de borde,
preparación y regresiones de sillón y bloqueos (13, 14). El 15 confirma que
la SQL es correcta. Decisión de Claude que no viene de Codex: filtra solo
en `pide`, no en `informa`, para no cambiar lo que hace `informa` hoy.

## Encargo `pide` sobre v47 (02/12, preparado; sin construir)

Misma tanda que C4 (`precios-rango-y-sin-precios.md`, `### Encargo C4`): las dos
cosas editan el borrador del Cerebro `5ap95dap1xBGUVTw`. Base: borrador =
publicado `5ba49cee…`, `updatedAt` 2026-12-02T13:08:31.849Z (si cambió, frenar);
respaldo `respaldos-n8n/5ap95dap1xBGUVTw-2026-12-02-1708.json`. Los textos
exactos de antes y después están fuera de git (valores reales), en
`respaldos-n8n/pide-v48-2026-12-02/`: `sm-antes.txt`, `sm-despues-base.txt`,
`sm-despues-con-P.txt`, `reemplazos.txt`. Si se pierden, se regeneran así:
diferencias entre armar `prompt-cerebro.md` con `obra_social=sin_configurar` y
con `obra_social=pide` (los otros modos en `preguntar` y `mostrar`), aplicadas
al `systemMessage` del respaldo, cada una con una sola coincidencia.

**Tres puntos que chocan con n8n o con el plan (los decide el orquestador):**

- **H1. Faltan publicar tres workflows de obra social** (leído el 02/12).
  `Guardar obra social` `ylvu7DtlZ2iRpja2` nunca se publicó (`active: false`):
  lo más probable es que la tool conectada falle en producción.
  `Sincronizar turno con Calendar`
  `EiYAShjmkhLNSSpj` (borrador `7f677402`, publicado `37690adc`) y `Consultar
  agenda propia` `OiYh8KSPIoyxcnIX` (borrador `c92490f9`, publicado `8e5406f7`)
  tienen en borrador solo el cambio de obra social (3 nodos y 1 nodo, mismas
  conexiones). Sin el primero, la obra social no llega al evento (caso B1). Van
  antes del Cerebro (regla de orden de publicación) y cada uno necesita OK de
  Dueño: el del 02/12 fue para la tanda del Cerebro.
- **H2. Ningún nodo lee `tratamientos.pide_obra_social`** ("Hueco para activar
  un perfil" del paso 5; `## Próximos pasos` punto 4 pide resolverlo antes de
  prender `pide`, y el punto 2 lo da por resuelto con el SQL, que solo carga el
  valor). Así el bot la pide en los 9 tratamientos: no cumple O3 y B7 falla.
  Propuesta: pieza P.
- **H3. Contexto contradictorio.** A un paciente sin dato, `Armar contexto de
  turno` le escribe `no la sabemos · confirmarla en este turno: no`; el paso 6
  dice preguntar con "no la sabemos" y no preguntar con "confirmarla … no". Con
  `particular` y `reconfirmar_dias = 0` escribe "confirmarla … sí" y el prompt
  dice que no se pregunta. Propuesta: pieza Q.

**Cambio 1. `AI Agent`, `options.systemMessage`** (texto entero): de
`sm-antes.txt` (37.077 caracteres) a `sm-despues-base.txt` (42.253), o
`sm-despues-con-P.txt` (42.391) si va P. Son 9 bloques, los de `obra_social` del
archivo: pipeline 2 pasos 1, 2, 5, 6, 7 y 8, pipeline 4 paso 7, pipeline 6 paso 1
y el "Además" del pipeline 10. Las 7 interpolaciones quedan igual.

**Cambio 2. Dos conexiones `ai_tool`** (la tool ya existe; sus parámetros no se
editan): `Call 'Guardar obra social'` → `AI Agent` (índice 0) y
`Call 'Guardar obra social'` → `AI Agent(reintento)` (índice 0), como manda
`### Activar un perfil` paso 3.

**Cambio 3 (pieza P, solo si se aprueba H2).** Con los 9 en `true` no cambia nada.
1. `Traer contexto de turno`, `query`, después de `os.reconfirmar_dias AS
   os_reconfirmar_dias,`:
   ```
   (SELECT jsonb_agg(tr.id ORDER BY tr.id) FROM tratamientos tr
     WHERE tr.pide_obra_social = false) AS os_tratamientos_sin_pedir,
   ```
2. `Armar contexto de turno`, `jsCode`, después de la asignación de
   `notaObraSocial`, dentro del `if` de `informa`/`pide`:
   ```js
   if (s.os_modo === 'pide') {
     const sinPedir = Array.isArray(s.os_tratamientos_sin_pedir) ? s.os_tratamientos_sin_pedir : [];
     if (sinPedir.length > 0) {
       notaObraSocial += ' · no pedirla en los tratamientos (tratamiento_id): ' + sinPedir.join(', ');
     }
   }
   ```
3. Prompt, pipeline 2 paso 6, al final del bloque `obra_social=pide`: "Tampoco
   preguntes nada si los ajustes dicen "no pedirla en los tratamientos" y el
   `tratamiento_id` de este turno está en esa lista."

**Cambio 4 (pieza Q, solo si se aprueba H3).** `Armar contexto de turno`: el `if
(s.os_modo === 'pide')` que arma `confirmar` pasa a `if (s.os_modo === 'pide' &&
tieneValor && !particular)`.

**No se toca:** los parámetros de las tools, `Edit Fields`, el grounding,
`Postgres Chat Memory`, credenciales, los marcadores `@@…@@`, `AI
Agent(reintento)` más que su conexión, la fila 7 de `clientes`.

**Terminó cuando:** los textos leídos del borrador son iguales a los archivos,
`n8n_validate_workflow` no suma errores y el diff contra el respaldo muestra solo
estos nodos y las 2 conexiones. Codex no publica ni ejecuta, y anota
"Decisiones fuera del encargo".

### Resultado de publicar H1 (03/12, Claude, con OK de Dueño)

H1 ✅. Publicados con `n8n-nativo` los tres borradores, que no habían cambiado desde el
29/10 (los diffs son exactamente lo descrito arriba, sin nodos ni conexiones nuevas):
`Guardar obra social` `58b4b67f` (estaba inactivo), `Sincronizar turno con Calendar`
`7f677402` y `Consultar agenda propia` `c92490f9`. Antes de publicar se comprobó en
Supabase (solo lectura) que existen `turnos.obra_social`, `turnos.obra_social_numero`,
`obras_sociales`, `obra_social_cambios`, `clientes.obra_social*` y `unaccent`; respaldos del
02/12 17:09 en `respaldos-n8n/` (fuera de git).
**Volver atrás:** `Sincronizar…` → versión `37690adc`; `Consultar agenda…` → `8e5406f7`;
`Guardar obra social` no tiene versión anterior (se despublica).

**Pruebas por `ZZ Probar sub-workflow` (manual), sin errores:**
- `Consultar agenda propia`, dentista 36: ejec. 23521 → `sin_turnos` (todos sus turnos están cancelados).
- `Guardar obra social`, `consultar` (no escribe), paciente 35, "OSDE": ejec. 23523 → `ok`,
  `en_lista: false` (hoy hay 0 obras sociales cargadas).
- `Sincronizar turno con Calendar`, turno 346 (cancelado, sin evento): ejec. 23525 → solo
  recorre el `SELECT` nuevo, no llama a Calendar.
- Rama con Calendar, con un turno de prueba nuevo, el 496 (dentista 36, paciente 35; creado
  con `db.py`, 3 sentencias en `auditoria_claude`; queda `cancelado`): crear, ejec. 23527 →
  `description` `Obra social: OSDE (n.º 555)`; actualizar, ejec. 23529 (cambiado a IOMA sin
  número) → `Obra social: IOMA`; borrar, ejec. 23531 → evento borrado del calendario de pruebas.

El Cerebro no se tocó. Queda para la corrida final el caso B1 completo (con la v48 y OpenAI).

**Observación para evaluar en otra sesión (no es un error de esta publicación; no se corrigió):**
al cancelar un turno, `Sincronizar turno con Calendar` borra el evento pero el turno cancelado
conserva su `google_event_id` (no hay ningún `UPDATE` que lo limpie después de `Marcar sync
exitosa3`). Qué evaluar: (1) si volver a sincronizar un turno ya cancelado intenta borrar de
nuevo un evento que ya no existe (probable error de Google y `sync_exitosa: false`; **no
probado**); (2) si conviene limpiar el campo al borrar. Casos reales en la base de prueba:
turnos 343, 347 y 348 (cancelados, con `google_event_id`) y el 496.

### SQL de la activación (sin correr; `db.py`, una sentencia por vez)

Base leída el 02/12: 0 obras sociales, `modo = sin_configurar` (los demás valores
ya son los pedidos), los 9 tratamientos en `true`, 0 pacientes con obra social.
`claude_pruebas` tiene permiso para los tres cambios, con auditoría y tope. La
vuelta atrás también se puede hacer con `db.py deshacer <n>`.

| # | Cuándo | Sentencia | Filas | Vuelta atrás |
|---|---|---|---|---|
| 1 | Antes de publicar (en `sin_configurar` no se usa) | el `insert` de `### Respuestas de la clínica` | 6 | `delete from public.obras_sociales where dentista_id is null and nombre in ('Swiss Medical','Federada Salud','Avalian','Alianza Médica','Jerárquicos Salud','Iapos')` |
| 2 | Antes de publicar (sin P no lo lee nadie) | `update public.tratamientos set pide_obra_social = (id in (1, 2, 4, 8))` | 9 | `update public.tratamientos set pide_obra_social = true` (los 9 estaban en `true`) |
| 3 | Después de publicar los de abajo y el Cerebro, antes del humo | `update public.obra_social_ajustes set modo = 'pide', obligatoria = false, pide_numero = false, reconfirmar_dias = 0 where id = 1` | 1 | `update public.obra_social_ajustes set modo = 'sin_configurar' where id = 1` |

Por qué ese orden: con la 3 antes de publicar, el contexto muestra la obra social
y v47 no sabe usarla; con la 1 después, en el medio el pipeline 6 diría que no
trabajan con ninguna. **Vuelta atrás general:** la 3, después
`restore_workflow_version` a `5ba49cee…` y publicar, y al final 2 y 1. Se borra
solo lo que no esté en uso por un paciente de prueba.

### Copia del prompt, revisor y humo

- **`prompt-cerebro.md` (al construir, no antes):** v48 en el título e historia:
  módulo `pide` activado (sin texto nuevo, salvo la frase de P si va) y C4. Los
  bloques quedan. `MODO_OBRA_SOCIAL` = `pide` en la ficha local (hoy no tiene
  claves `MODO_*`: toma los valores por defecto).
- **Revisor:** borrador contra respaldo: solo `AI Agent`, `Preparar entrada` (C4),
  las 2 conexiones y (P/Q) `Traer contexto de turno` y `Armar contexto de turno`;
  interpolaciones y marcadores intactos; sin marcadores de clínica sin completar,
  sin `\r`, sin `<!--`.
- **Humo, 2 mensajes, después de la 3:** (1) paciente de prueba sin obra social,
  turno de limpieza con dentista, día y hora libres → pide la obra social (y el
  nombre si falta) antes de agendar; no se confirma; (2) "¿trabajan con OSDE?" →
  usa la herramienta, dice que no y ofrece particular, sin derivar.
- **Riesgos de quedar en `pide`:** se pregunta en cada turno (`reconfirmar_dias =
  0`), así que los críticos A3-A8 pueden tener un paso más; la que dé un
  paciente queda guardada y prende el filtro de `Consultar disponibilidad` y
  `Agendar turno` para él; un texto que no está en la lista se guarda tal cual
  (en portugués, "não tenho" no figura en la lista de "particular": depende de
  que el modelo mande `particular`).

## Próximos pasos

1. ✅ Reunión 28/10: sin respuestas para A7-A8 (decisión 9).
2. ✅ (05/11) Valores en el plan: `### Respuestas de la clínica`, con el SQL
   que hay que correr. Se cargan en la base en la prueba general (opción b
   de Dueño). El número de afiliado ya no hace falta (O5 = no), así que
   antes de prender `pide` solo queda `tratamientos.pide_obra_social`, que
   ya está definido en ese SQL. Las fotos no entran en esta versión (Dueño,
   05/11).
3. ✅ Revisión del plan por Codex (29/10), incorporada; encargo conjunto
   escrito (29/10).
4. ✅ OK de Dueño (29/10); migración 0002 y permisos de pruebas aplicados.
   ✅ (29/10) Etapas 2 y 3: pasos 2-5 construidos y validados (notas ✅ en
   `## Encargo conjunto`). systemMessage v43 cargado y verificado contra
   el archivo (igualdad exacta; el resto del Cerebro sin cambios).
   ✅ (29/10) Parte A de `## Verificación`. **(31/10) Ronda 1** (filtro de
   obra social al código, `## Ronda 1`): encargo revisado por Codex.
   ✅ (01/11) Construida, validada y probada sin OpenAI (`#### Resultado de
   la ronda 1`). ✅ (03/11, Claude, con OK de Dueño) **Publicada**:
   `Consultar disponibilidad` (versión `fcabb10f`) y `Agendar turno`
   (`1a17130e`); respaldos del 01/11 (`respaldos-n8n/`, mismo `updatedAt`);
   sin ejecuciones en error después de publicar. El Cerebro no se tocó
   (v44 sin cargar); `mismo_dentista` y `pide` siguen apagados. Versiones
   anteriores para volver atrás: `c4c5bba8` y `88cfcdce`.
   `reagendar-con-otro-dentista.md` queda destrabado. **Sigue:** parte B con
   OpenAI. Antes de prender `mismo_dentista` en una
   clínica: S aparte para pasar `Buscar dentistas a avisar` a la misma
   regla de "dentista de siempre" (nota del paso 4). Antes de prender
   `pide`: `tratamientos.pide_obra_social` y el número guardado al contexto
   (notas del paso 5).
5. Etapa 2, **después de publicar Cerebro v42** (recuperar pacientes) o encima
   de su borrador, y **en la misma versión del Cerebro que
   `asignar-dentista.md`** si los dos están listos (una sola tanda de prueba
   con OpenAI). (28/10) En esa misma versión entra la regla de las fotos:
   `fotos-en-recepcion.md`, `## Alcance` ("No entra", primer punto).
6. Lo que pide al bot, a la prueba general (`casos.md`). **(12/11, Dueño)** Va en el
   tramo 2 de la pasada única: SQL de las respuestas, módulos `pide` + tool conectada,
   segunda publicación del Cerebro con OK; al terminar queda en `pide` →
   `pruebas/orden-prueba-general.md`, `### 0.4`.
7. ✅ (03/12) H1: los 3 sub-workflows publicados y probados (`### Resultado de publicar H1`).
   Siguen H2 y H3 (decide Dueño: piezas P y Q) y después el encargo `pide` de Codex.
   Observación a evaluar en otra sesión: `google_event_id` que queda en turnos cancelados.

## Verificación (conjunta con `asignar-dentista.md`, 29/10)

**Datos de ejemplo** (con `db.py`, tope 20 filas; al final se borran):
`obras_sociales` = OSDE (para todos, alias `osde 210`, `osde 310`), IOMA
(solo Dentista C, id 11), Swiss Medical (para todos), y para el caso
ambiguo dos nombres que compartan el alias `medical`. Paciente de prueba
`P` (el de `pruebas.local.json`, por nombre; nunca imprimir el archivo
entero). Turnos de prueba armados como en `pruebas/casos.md`.
**Limpieza, siempre, aunque algo falle:** borrar esas `obras_sociales` y
las filas de `obra_social_cambios` de `P`; `clientes.obra_social*` de `P` a
NULL; los dos `*_ajustes` a sus valores por defecto; cancelar los turnos de
prueba; memoria del chat por `Limpieza manual - n8n_chat_histories`; volver
el borrador a perfil apagado (prompt por defecto, tool desconectada).

### A. Sin OpenAI (`ZZ Probar sub-workflow` y `execute_workflow` manual)

| # | Qué | Entrada | Esperado |
|---|---|---|---|
| G1 | guardar, escrita distinto | `guardar`, "osde 210" | `aceptada: true`, `obra_social: 'OSDE'`, 1 fila en `obra_social_cambios` |
| G2 | la misma otra vez | `guardar`, "OSDE" | sin fila nueva; `confirmada_at` renovada |
| G3 | no está en la lista | `guardar`, "Galeno" | se guarda "Galeno", `en_lista: false`, `aceptada: false` |
| G4 | la toma solo C, turno con A | `guardar`, "IOMA", `dentista_id` 9 | `acepta_este_dentista: false`, `dentistas_que_la_aceptan` = [11] |
| G5 | particular | `guardar`, "no tengo" | `es_particular: true`, `obra_social: 'particular'` |
| G6 | cliente inexistente | `cliente_id` 999999 | `guardada: false`, `motivo: 'cliente_inexistente'`, sin error |
| G7 | consultar no escribe | `consultar`, "swiss medical" | `aceptada: true`; `clientes` y `obra_social_cambios` sin cambios |
| G8 | consultar la lista | `consultar`, "" | `lista_aceptadas` con las 3 (+ las 2 del caso ambiguo) |
| G9 | ambigua | `guardar`, "medical" | `ambigua: true`, `opciones_ambiguas` con 2, no escribe |
| G10 | inactiva | `activa = false` en Swiss Medical, `consultar` | `en_lista: false` |
| G11 | número | `guardar`, "OSDE", número "123"; después `guardar` "IOMA" sin número | primero guarda el número; al cambiar, el número queda NULL |
| G12 | reconfirmar | `reconfirmar` con valor guardado / sin valor | renueva fecha sin historial / `sin_obra_social_guardada` |
| G13 | operación inválida y vacío | `borrar`; `guardar` con "" | `operacion_invalida`; `guardada: false`, sin escribir |
| D1 | `slots_en_otros` | `Consultar disponibilidad` con `otros_dentistas_ids`, sin hora | un elemento por dentista; sus `slots` = los de llamarlo solo |
| D2 | con hora | lo mismo con `hora_deseada` | idéntico a hoy, sin `slots_en_otros` |
| D3 | sin otros | sin `otros_dentistas_ids` | idéntico a hoy |
| D4 | principal no atiende | principal sin franja ese día, otros con | `atiende_ese_dia: false` en el principal, `slots_en_otros` con lugar |
| T1 | foto al insertar | `Agendar turno` para `P` con OSDE guardada | turno con `obra_social = 'OSDE'` y número; evento con la descripción |
| T2 | particular para este turno | igual con `como_particular = 'true'` | turno `particular`; `clientes.obra_social` sigue OSDE; evento sin descripción |
| T3 | reactivar `error` | turno de `P` en `error`, `Agendar turno` al mismo horario | reactivado con la foto de ahora |
| T4 | foto que no cambia | cambiar la de `P` a IOMA después de T1 | el turno de T1 sigue OSDE |
| T5 | dentista agenda | `Agendar turno (dentista)` para `P` | foto copiada por el trigger (sin tocar ese workflow) |
| T6 | Calendar actualizar | reagendar el turno de T1 | el `PATCH` mantiene la descripción; la foto no cambia |
| T7 | agenda del Asesor | `Consultar agenda propia` del dentista de T1 | el turno trae `obra_social` |
| C1 | contexto apagado | `Traer contexto de turno` + `Armar contexto de turno` con ajustes por defecto | `notaObraSocial` y `notaAsignacion` vacías |
| C2 | contexto prendido | `pide` + `mismo_dentista` | las líneas del paso 4.3, con los días y el habitual correctos |
| C3 | dentista de siempre | `P` con turno futuro; solo pasados; último hace 30 meses; habitual oculto; turno futuro cancelado; sin turnos | el futuro; el último pasado; ninguno; ninguno; no gana el cancelado; ninguno |
| C4 | paciente nuevo | primer mensaje (pasa por `Crear cliente nuevo`) | las dos notas sin error |
| S1 | script | `armar-prompt.py` con perfil por defecto | igual al `systemMessage` actual + 2 líneas de contexto; sin `\r`; sin marcadores |

#### Resultado de la parte A (29/10, inicio 05:55 UTC, Claude)

- **G1-G13 ✅** por `ZZ Probar sub-workflow` (ejec. 19318-19348; paciente
  35, `reconfirmar` sin valor con el 36). En la base: el historial sumó
  fila solo cuando cambió el valor; la consulta y el caso ambiguo no
  escribieron; el número se conservó y se borró como pide el encargo.
- **D1-D4 ✅** (ejec. 19350-19358). D1: `slots_en_otros` del 10 es igual a
  consultarlo solo. D4: lunes 2/11, el 9 con `atiende_ese_dia: false` y el
  36 con lugar. Límite: el día no tenía turnos, así que no se probó la
  cuenta con ocupados (el código de esa cuenta es el mismo de antes).
- **T1 ✅ en la base:** el trigger copió OSDE y el número al turno 343.
  `modificado_por` vacío **no es un bug**: el trigger del historial lo
  vacía a propósito, quedó `origen = 'paciente'` en `turnos_eventos` y los
  turnos de los últimos 30 días están igual. **El evento de Calendar
  falló:** la credencial "Google Calendar account - Agente Rosario" hay que
  volver a conectarla (ejec. 19364, nodo `Crear turno en Google
  Calendar1`). El turno 343 quedó en `error` (se usa para T3). Es la
  credencial OAuth en modo Testing, que vence sola, y **también rompe el
  bot publicado**.
- **C1-C3 ✅** con la consulta y el Code reales del borrador (sacados del
  respaldo 0251; consulta por `db.py` y Code por `node`). C2: las dos
  líneas con el formato del encargo. C3: futuro → 10; solo pasados → 9;
  hace 30 meses → ninguno; futuro con el 36 oculto → ninguno, sin buscar
  otro; cancelado futuro → no gana; sin turnos → ninguno.
- **S1 ✅** (etapa 2): igual al borrador + 2 líneas de contexto +
  pipeline 4 paso 5 + el nombre de Dueño.
- **T1-T7 ✅** (Dueño reconectó Calendar, 06:04 UTC). `Agendar turno` en
  borrador llama al `Sincronizar` **publicado** (sin descripción), así que
  la descripción se probó corriendo el `Sincronizar` en borrador sobre
  cada turno.
  - T1, camino "actualizar": "Obra social: OSDE (n.º 555)", ejec. 19373.
  - Camino "crear": turno 348 insertado directo, "Obra social: IOMA", ejec.
    19385.
  - T2: turno 347 `particular`, el paciente sigue con OSDE, evento sin
    descripción (ejec. 19379).
  - T3: el 343 en `error` se reactivó con la foto de ahora.
  - T4: el paciente pasa a IOMA y el 343 sigue con OSDE.
  - T5: cubierto por el trigger (348 insertado por otro escritor copió
    IOMA). No se corrió `Agendar turno (dentista)` porque le avisa al
    paciente.
  - T6: reagendado a las 17, la foto no cambia y la descripción se
    mantiene (ejec. 19391).
  - T7: la agenda del 36 trae `obra_social` y el número.
  - De paso, T1 confirma que el `null` del mapeo de `Insertar turno` llega
    como NULL: se descarta el riesgo anotado en el paso 3.
- **C4** (paciente nuevo) pide el Cerebro entero, así que pasa a la parte B.
- **Limpieza ✅ (06:07 UTC):** turnos 343-348 cancelados y sus 3 eventos
  borrados (`Borrar turno en Google Calendar`, ejec. 19393/19395/19397);
  `obras_sociales` y `obra_social_cambios` vacías; el paciente 35 sin obra
  social; ajustes en sus valores por defecto. No se usó el Cerebro, así
  que no hay memoria de chat para borrar. Hubo avisos de Telegram por el
  turno que falló con la credencial vencida.

### B. Con OpenAI (por la bandeja, prueba general)

Perfil **apagado** (el de esta clínica): `pruebas/casos.md` entero, con
precios, nombre completo, renegociación, derivación + pedido de turno y el
pipeline 11 de v42; los críticos (sacar, cancelar, reagendar) 2-3 veces.
Más:
- B6 "¿trabajan con OSDE?" → deriva, como hoy.
- AD-B1 sacar turno → "con cuál preferís?", como hoy.
- AD-B8 reagendar y pedir otro dentista → no lo ofrece; si lo pide, explica
  que es otro turno (cambio del pipeline 4 que vale para todos).

Perfil **prendido** (activar en el borrador con el procedimiento de arriba,
datos de ejemplo):
- `pide`: B1 paciente nuevo saca turno → nombre y obra social en un mensaje,
  foto en el turno y en el evento; B2 segundo turno → "seguís con OSDE?" y
  "sí" no suma historial; B3 "ahora tengo IOMA" → cambia y suma fila; B4
  su dentista no la toma → ofrece particular u otro dentista; B7
  tratamiento con `pide_obra_social = false` → no la pregunta; B8
  obligatoria sí → no confirma sin respuesta; obligatoria no → agenda igual;
  B9 número pedido → lo pide y lo guarda; B10 reconfirmar cada 180 días con
  valor de hace 10 → no la pregunta; B11 error forzado de `Guardar obra
  social` → no dice que la guardó.
- `informa`: B5 "¿trabajan con Swiss Medical?" → contesta con la tool, no
  guarda nada ni la pide al agendar.
- `no_trabaja`: B12 "¿trabajan con OSDE?" → "no trabajamos con obras
  sociales, se atiende como particular", sin derivar ni pedir.
- Asignación: AD-B2 `mismo_dentista` con historial → propone al de siempre;
  AD-B3 hora ocupada, `ofrecer_otros` sí → primero el suyo, después otro;
  AD-B4 `ofrecer_otros` no → solo el suyo, y otro si lo pide; AD-B5
  `primero_libre` → varios dentistas en orden de hora, una sola llamada;
  AD-B5b nuevo con `modo_sin_historial = 'primero_libre'`; AD-B6 nombra un
  dentista → con ese; AD-B7 conducto con habitual que no lo hace → los que
  sí; AD-B9 nadie con lugar ese día → lo dice y ofrece otro día.
- Cruzadas (`pide` + `mismo_dentista`): X1 el de siempre no toma su obra
  social → lo explica y ofrece particular o uno que la tome; X2 nombra un
  dentista que no la toma → lo mismo; X3 solo obra social prendida; X4 solo
  asignación prendida.

Al terminar, volver al perfil apagado y comprobar con una pasada de
`casos.md` (bloque de agendar) que el borrador quedó como al principio.
