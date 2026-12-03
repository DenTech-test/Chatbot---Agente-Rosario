# Historial clínico: dashboard + lectura/escritura desde el Asesor Dentista — referencia para diseño futuro

Este archivo es solo referencia. No forma parte del plan activo (ver
`today's plan/latest.md`). Documenta la idea y las decisiones tomadas en la
conversación del 2026-08-11, para no perder el contexto cuando se retome.

## Idea general

Sumarle al Asesor Dentista acceso a una base de datos con los historiales
clínicos de los pacientes:
- **Lectura**: si el dentista pregunta por WhatsApp algo como "¿qué fue lo
  último que le hice a Fulano?", el asesor contesta en base al historial
  real, sin inventar.
- **Escritura**: si el dentista relata una consulta ya hecha ("le hice tal
  tratamiento en tal diente"), el asesor la asienta en el historial sin que
  el dentista tenga que cargarla a mano.

Además, construir un **dashboard web** donde cualquier dentista pueda
navegar libremente los historiales de todos los pacientes — pensado para
evitar que una consulta simple ("¿qué día fue, qué le hice, con quién")
termine siendo 2-3 idas y vueltas por WhatsApp.

## Arquitectura acordada (2026-08-11)

- El dashboard **no depende de n8n para existir**, ni al revés. Son dos
  clientes independientes de la misma fuente de verdad en Supabase — se
  podría apagar uno y el otro seguiría funcionando.
  - **n8n / Asesor Dentista**: exclusivo del canal WhatsApp. Cubre consultas
    puntuales de lectura y escritura confirmada cuando el dentista relata
    una consulta ya hecha.
  - **Dashboard**: exploración/navegación libre de todos los historiales,
    sin pasar por interpretación de un LLM.
- La única dependencia real que comparten es de **diseño, no de
  infraestructura**: el esquema de datos y la validación de qué es una
  entrada válida de historia clínica tienen que vivir en un solo lugar
  (idealmente una función/Edge Function de Supabase que llamen ambos), para
  que no diverja lo que escribe el bot de lo que edita el dashboard.

## Recursos que implica el dashboard

- No requiere servidor propio ni PC dedicada. Backend = Supabase (ya en
  uso). Frontend = app web (ej. Next.js) hosteada en Vercel/Netlify — el
  tier gratuito alcanza en esta escala.
- Pieza nueva a construir: autenticación individual por dentista (Supabase
  Auth, email/contraseña o magic link). Hoy `dentista_id` es un ID interno
  de uso exclusivo del bot — no existe login humano todavía.
- Costo estimado en esta fase: ~$0-25/mes, más un dominio propio opcional
  (~10-15 USD/año).

### Dificultad y estimación de esfuerzo (2026-08-11)

Técnicamente no es difícil — es un patrón muy trillado (login + lista +
ficha + formulario de carga sobre Supabase), sin la complejidad conversacional
que sí tiene el agente de WhatsApp. El riesgo real no está en el código:

1. **Definir bien el esquema de datos** es lo que más tarda y lo que más
   importa hacer bien — cambiar la estructura una vez que hay datos reales
   cargados es doloroso. No es un problema de código, es sentarse con el
   dentista dueño a entender cómo registra hoy una consulta.
2. **Construir el MVP** (login por dentista, lista de pacientes con
   buscador, ficha con odontograma + historial de sesiones, formulario de
   carga) — con el esquema ya resuelto, y trabajando con asistencia de IA
   para generar la mayor parte del código, un MVP usable podría estar en
   **1-3 semanas de trabajo real** (no full-time).
3. **Iteración con uso real** — contar con ajustes de UI/campos apenas los
   dentistas empiecen a usarlo, como parte normal del proceso.

La migración (ver abajo) es un proyecto aparte, no incluido en esa
estimación — puede llevar más tiempo que el dashboard mismo según el
formato/volumen de lo que hay que migrar.

## Decisiones ya tomadas (2026-08-11)

1. **Acceso compartido entre todos los dentistas** — mismo criterio que ya
   se usó para la agenda (ver `compartir-calendarios-con-dentistas.md`), no
   restringido al dentista que trató a cada paciente. Simplifica el RLS a
   una sola política ("cualquier dentista autenticado lee/escribe cualquier
   historial").
2. **Hay historial clínico existente, en papel**, que va a haber que
   migrar — confirmado 2026-08-11. Tratar como sub-tarea separada del
   dashboard. Estrategia recomendada dado que es papel (no digital
   exportable):
   - **Migración incremental, no big-bang**: no cargar todo el archivo de
     una. Cuando un paciente activo tiene su próxima consulta agendada, ahí
     se digitaliza su ficha completa (una vez); de ahí en adelante todo
     entra directo al sistema. El resto del archivo en papel queda como
     respaldo físico hasta que ese paciente reaparezca. Prioridad de carga:
     primero pacientes con turno ya agendado en las próximas semanas (se
     sabe con la agenda que ya está en Supabase), después el resto a
     demanda.
   - **OCR descartado**: con letra manuscrita de consultorio (poco uniforme,
     con abreviaturas propias de cada dentista) la tasa de error de OCR es
     alta y termina requiriendo revisión manual completa igual — no ahorra
     el trabajo, solo suma una herramienta más.
   - **Quién carga**: personal administrativo (recepción/secretaría) con un
     formulario de carga simple en el propio dashboard, no el dentista — no
     vale la pena su tiempo tipeando historiales viejos.
   - **Conservar el papel original** como respaldo legal hasta que el
     sistema digital tenga track record probado — no se descarta al
     cargarlo.
   - Antes de definir el esquema final de la tabla en Supabase, igual
     conviene relevar el archivo físico (volumen, consistencia entre
     dentistas) para confirmar que el esquema aguanta lo que realmente hay
     escrito ahí.
3. **La escritura por WhatsApp queda confirmada al toque**, no en estado
   borrador — mismo patrón que ya usa el asesor para bloquear/cancelar
   turnos (confirmación explícita del dentista antes de ejecutar).
   Implicancia para cuando se diseñe esa tool: la confirmación tiene que
   releer todos los campos estructurados (paciente, diente, tratamiento,
   fecha, observaciones), no solo un resumen en lenguaje natural — el
   objeto que se confirma es un documento legal, no un horario.

## Pendiente de resolver antes de construir (letra chica)

- **Marco legal**: la historia clínica está regulada específicamente en
  Argentina (Ley 26.529) y es dato sensible bajo la Ley 25.326 de
  protección de datos personales. Confirmar con alguien con precisión
  jurídica qué implica concretamente para una clínica chica antes de
  construir — no hay certeza legal propia sobre esto todavía.
- **Esquema de datos clínico**: definir campos (odontograma/diente,
  tratamiento, materiales, observaciones, próxima revisión) con criterio
  odontológico, no solo técnico. Punto de partida sugerido (estructura
  estándar de la industria dental, 3 niveles — el detalle fino de
  terminología y campos obligatorios lo tiene que validar el dentista
  dueño):
  - **Ficha del paciente** (una vez, se actualiza poco): datos generales,
    alergias, antecedentes médicos relevantes (diabetes, anticoagulantes,
    embarazo), contacto de emergencia.
  - **Odontograma** (estado actual, se actualiza — es una "foto", no un
    historial en sí): 32 piezas con notación FDI de dos dígitos (11-18,
    21-28, 31-38, 41-48), con estado por pieza (sano, cariado, obturado,
    ausente, corona, implante...).
  - **Historial de sesiones** (append-only, esto es lo que crece con el
    tiempo): por cada consulta — fecha, dentista que atendió, motivo,
    diagnóstico, tratamiento realizado (referenciando la pieza dental si
    aplica), materiales usados, observaciones, próxima indicación.
  - Para que el asesor escriba de forma confiable, la tool de "Registrar
    consulta" debería tener estos campos como parámetros separados
    (paciente, diente, tratamiento, materiales, observaciones), no un único
    campo de texto libre — así el LLM completa cada uno explícitamente en
    la confirmación, en vez de mandar un párrafo suelto a parsear.
- **Historia clínica como append-only**: se agregan entradas nuevas con
  timestamp, nunca se sobreescribe una existente.
- **RLS ya no es opcional**: un dashboard con login individual público-facing
  depende de que las políticas de RLS estén bien puestas — a diferencia de
  un flujo interno de n8n de solo lectura. Ya existe deuda abierta de RLS
  deshabilitado en otra tabla (`rls-deshabilitado-n8n-chat-histories.md`);
  conviene resolver ese precedente antes de exponer historiales clínicos.
- **Trazabilidad**: cada entrada debería guardar quién la generó y por qué
  canal (IA vía WhatsApp vs. carga manual en el dashboard).

## Fase

Encaja como fase nueva del plan maestro del Asesor Dentista (ver
`project_plan_maestro_asesor_dentista` en memoria / `today's plan/
asesor-dentista.md`), después de la Fase 3 (reprogramación masiva) y la
derivación diferida. No bloquea nada de lo que ya está en curso.

## Actualización 2026-12-03 — historial de versiones, resumen y porqué (idea de Dueño)

**Idea.** Cuando existan el panel y la historia clínica funcionando, la pantalla
de la ficha tiene que mostrar, además del documento actual del paciente, las
**versiones anteriores**, con qué cambió entre una y otra, un **resumen** corto
para tener el panorama sin leer toda la ficha, y el **porqué** de lo que se
decidió o se hizo.

**Cómo encaja con lo ya decidido.** No hace falta copiar el documento en cada
consulta: la decisión 5 de `today's plan/historias-clinicas.md` ya hace que
nada se pise (cada consulta es una entrada nueva, firmada, con huella). Una
"versión" es **la ficha hasta tal consulta firmada**, y se calcula de las
entradas, igual que el odontograma. El historial de versiones es una forma de
mostrar lo que la base ya guarda; no una segunda copia.

**Decisiones de Dueño (03/12), con el porqué:**

1. **El resumen lo redacta la IA al firmarse cada consulta, y el dentista lo
   ve y lo puede corregir.** Se muestra marcado como "generado por IA" y **no es
   parte de la historia firmada**. Por qué: es cómodo, y mientras no sea parte de
   lo firmado no toca las reglas de integridad ni de firma (decisiones 4 y 5 del
   plan).
2. **Lo que cambió entre dos versiones es una lista calculada, exacta, sin IA**
   (ejemplo: "pieza 36: de 'a realizar' a 'realizado'; alergias: se agregó
   penicilina"), con **una frase de IA arriba** que la resume. Si la frase y la
   lista no coinciden, manda la lista. Por qué: la lista no puede omitir ni
   inventar un cambio; la frase hace que se lea bien.
3. **El porqué se guarda desde ahora, en el Asesor, aunque el panel venga
   después.** Se guarda en la columna `datos` (objeto libre) que `hc_entradas` ya
   tiene, con la clave `razon_decision`, **sin migración nueva**. El Asesor lo
   anota **solo si el dentista lo dice** al contar la consulta; no lo pregunta
   siempre ni lo deduce, y la confirmación que relee todos los campos lo incluye.
   Por qué: lo que no se registra hoy no se puede reconstruir después, y un
   porqué inventado por la IA es un riesgo clínico. *Por qué `datos` y no una
   columna nueva (revisión de Opus, 03/12):* `datos` ya entra en la huella
   (`entrada_v1`); una columna nueva obligaría a una receta `entrada_v2`, porque
   si se sumara a la v1 las entradas ya cargadas darían otra huella y
   `hc_verificar_cadena` las marcaría rotas. Con `datos` no cambia la base,
   las huellas ni los permisos. Límites: no vale en una **anulación** (esa
   rechaza `datos`; ahí el porqué ya va en `observaciones`), y en antecedentes y
   datos del paciente `datos` es la foto completa, así que el porqué no va ahí.
   Si algún día se quiere una columna propia, es una migración con receta
   `entrada_v2` que conviva con la v1. Lo que sí hay que tocar: el plan de E2
   (herramienta de registrar) y el prompt del Asesor.
4. **Se ve en el panel y también por WhatsApp** ("resumime a Fulano"): el Asesor
   devuelve el mismo resumen, y como toda herramienta clínica, **no se guarda en
   la memoria del chat** (decisión 13 del plan). Por qué: varios caminos para la
   misma tarea, y el dentista a veces está lejos de la compu.

**Condiciones que salieron de la revisión de Opus (03/12), a resolver antes de
construir el resumen y las versiones** (el resumen es la parte delicada; el
campo del porqué no):
- **El resumen es contenido clínico derivado, fuera de la cadena de huellas y
  sin firma:** si se guarda sin cuidado es una segunda copia no oficial de la
  historia (el problema de la decisión 13, pero adentro de la base). La frase
  "no es una segunda copia" vale para las versiones, no para el resumen.
  Condiciones: tabla propia con los mismos frenos que las otras (sin UPDATE,
  DELETE ni TRUNCATE, así que corregirlo es una fila nueva y no un UPDATE),
  marcada siempre "generado por IA", con la entrada hasta la que llega, y
  incluida en la exportación del paciente, en el "vaciar antes de datos reales"
  y en la matriz de permisos.
- **Leer el resumen también se registra** (decisión 8): pasa por una función que
  escribe en `hc_lecturas`, no por un `select`. Esa función es nueva y rompe la
  lista cerrada de permisos de E1 (`n8n_app` ejecuta exactamente 6 funciones y
  `claude_pruebas` las 7): hay que actualizar las dos listas y los bloques de
  verificación.
- **Quién llama a OpenAI cuando se firma.** La firma ocurre en el panel y
  `hc_firmar` rechaza a `n8n_app`. Hay que definir si genera el resumen el panel
  o n8n, y con qué función protegida se guarda.
- **"Al firmarse cada consulta" no alcanza.** La carga del papel nace firmada, sin
  paso de firma; hay otros 5 tipos de entrada además de la consulta; y lo
  cargado por WhatsApp queda en borrador hasta firmarlo en el panel, así que
  "resumime a Fulano" no lo incluiría hasta entonces. Definir cuándo se
  regenera y qué hace el resumen con los borradores.
- **"La ficha hasta tal consulta" no se calcula como el odontograma de hoy.**
  `hc_vigente` y `hc_odontograma` calculan solo cómo está todo ahora; si una
  entrada vieja se corrigió después, la versión vieja ya muestra la corrección.
  Hace falta una función "estado a una fecha o entrada" y decidir si cada versión
  se muestra como se cargó o con las correcciones posteriores. También: por qué
  se ordenan las versiones (fecha de firma, `id` o `fecha_atencion`).
- **Un resumen viejo puede conservar algo que se anuló después** (por ejemplo,
  una entrada cargada en el paciente equivocado), y como cada resumen parte del
  anterior, el error se arrastra. Definir qué pasa con los resúmenes de una
  ficha cuando se anula una entrada.
- **La lista exacta de cambios en antecedentes** (ejemplo "se agregó penicilina")
  supone claves fijas en `datos`; E1 solo define "foto completa". Hay que fijar
  ese formato o la lista solo puede decir "cambiaron los antecedentes".

**Todavía abierto (no se preguntó, se decide al construir):**
- **Dónde se guarda el resumen.** Propuesta: una tabla aparte (ejemplo
  `hc_resumenes`: ficha, hasta qué entrada llega, texto, fecha, quién lo
  corrigió), nunca dentro de `hc_entradas`. Cada firma genera uno nuevo; el
  anterior queda.
- **Qué pasa si el dentista corrige el resumen:** guardar su versión y que la
  próxima generación parta de ella, o regenerar de cero.
- **Datos de salud hacia OpenAI.** Resumir pasa el contenido de la ficha por el
  modelo: entra en la pregunta 3 de la consulta legal corta
  (`today's plan/historias-clinicas.md`, `## Consulta legal corta`). Solo con
  datos de prueba hasta resolverla.
- **Costo:** un resumen y una frase por consulta firmada; no se estimó.
- **Si la ficha es larga**, el resumen de una consulta nueva puede partir del
  resumen anterior más lo nuevo, para no releerla entera.

**Acceso al resumen:** el mismo que la ficha (decisión 9 del plan); no es un
acceso aparte.

**Fase.** El porqué (`datos.razon_decision`) entra con E2 (ya). El resumen, la lista de
cambios y la pantalla de versiones van **después del panel mínimo (E3)**: no
traban E3 ni los datos reales. Panel: `panel-central.md`, eslabón 12.

## Actualización 2026-11-14 — pasó a plan

Ya tiene plan propio: `today's plan/historias-clinicas.md` (orden de construcción, decisiones y borrador de esquema). Cambios respecto de lo escrito arriba: cada entrada lleva estado (`borrador_ia` / `firmada`) y huella encadenada; el odontograma se calcula de las entradas, no se pisa, e incluye dentición temporal (51-85); el panel mínimo es obligatorio antes de datos reales.

## Actualización 2026-10-05 — parte del panel central

El historial clínico pasa a ser un módulo del panel central. Un mismo relato del dentista carga el historial y el cobro; quién ve qué depende de si la clínica es compartida o independiente. La regla "panel y n8n independientes" tiene una excepción a decidir: el arrastre de la agenda usa los sub-workflows de n8n. Ver `panel-central.md`, secciones 5.4, 6 y 7.
