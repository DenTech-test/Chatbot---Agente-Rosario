# Simulacro de alta de una clínica nueva — 2026-11-05

Solo sobre el papel, con el repo (`origin/master`). Sin MCP, sin n8n, sin Supabase.
Tres revisiones en paralelo (técnico, clínica, cruce) y un verificador aparte, que no
vio el razonamiento, contrastó cada hallazgo contra la fuente. Los veredictos
parciales ya están corregidos acá; el que no se sostuvo como hallazgo salió (ver
"Verificación" al final).

**Clínica inventada:** dos consultorios, cuatro dentistas (Dentista A solo obra social,
Dentista B solo particular, Dentista C y D ambos), en una ciudad distinta de la actual.
Los hallazgos marcados **[otra zona]** solo pesan si esa ciudad está en otra zona
horaria (otro país); dentro de Argentina no cambian nada.

Formato: **Dónde** (archivo, sección, línea) · **Cita** literal · **Se traba en** ·
gravedad 🟠 grave / 🟡 media / 🟢 menor · **Arreglo** (una línea, solo dirección).
Los números H se mantienen del borrador para poder rastrearlos.

---

## 1. Lo que IMPIDE dar de alta la clínica

### H1 🟠 El contrato de datos no existe y sin él no se carga nada
- **Dónde:** `today's plan/guia-instalacion-cliente.md`, "Paso 4 — Firmar el contrato de datos", l.118-126; `today's plan/manual-instalacion.md`, l.276-277; tabla de la Parte 0, fila 0.7, l.83.
- **Cita:** guía: "Hasta que no esté firmado no cargamos ningún dato real de pacientes". Manual: "Candado del contrato: sin C4 firmado no se cargan datos reales de la clínica (2.11) ni se activa nada (2.12)."
- **Evidencia:** `find . -iname '*contrato*'` no devuelve ningún archivo. `pase-a-produccion.md` l.577-578 lo da como pendiente: "Sigue: … contrato de datos."
- **Se traba en:** Paso 4 de la guía (no hay nada que firmar) y, por el candado del propio manual, 2.11 y 2.12.
- **Arreglo:** redactar el contrato y mandarlo con la guía en 2.0.

### H2 🟠 Los prompts tienen fijos los ids de dentistas y tratamientos de la clínica actual
- **Dónde:** `prompt de agentes/cerebro/prompt-cerebro.md`, "Tablas de referencia", l.704-723 (dentistas 9-12, tratamientos 1-9); `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` l.680-690 (tabla de tratamientos).
- **Cita:** "| Dentista A | 9 |" … "| Dentista D | 12 |".
- **Evidencia:** `config/esquema-base.sql` l.61 crea `clientes` con `id bigserial`: en una base nueva el primer dentista es el 1. `scripts/armar-prompt.py` l.114 reconoce el "(id N)" de la ficha y lo descarta; solo reemplaza nombres. El manual 2.7 (l.411-418) y 2.11 (l.470-491) no hablan de ids; solo el paso 7 de 3.1 (l.578-586) manda tocar la tabla, y es para sumar un dentista.
- **Se traba en:** 2.11/2.12: el bot consulta y agenda con `dentista_id`/`tratamiento_id` que no existen o son de otro. Las pruebas de 2.12 lo detectarían; el arreglo es corto, pero el manual no lo da.
- **Arreglo:** que 2.11 cargue con ids explícitos o que 2.7 regenere las tablas con los ids reales.

### H4 🟠 El esquema base no trae la migración 0002 (obra social) y el manual no habla de migraciones
- **Dónde:** manual "2.2 Proyecto Supabase de la clínica", l.302 y l.314; `config/esquema-base.sql` l.691-693; `migraciones/README.md`.
- **Cita:** manual: "SQL Editor → correr `config/esquema-base.sql`" y "`list_tables` muestra las mismas tablas que DEV". README: "`config/esquema-base.sql` equivale a una base vacía con todas las migraciones".
- **Evidencia:** `obras_sociales`, `obra_social_ajustes` y `asignacion_ajustes` no aparecen en `esquema-base.sql`, que solo registra la 0001. `grep -i migraci` en el manual da 0. `today's plan/obra-social.md` l.346: la 0002 ya está aplicada en la base actual, y l.1259-1263: el 03/11 se publicaron `Consultar disponibilidad` y `Agendar turno` con la consulta que lee `obra_social_ajustes` y escribe `turnos.obra_social` (l.577, l.905-912). En una base nueva esos dos workflows fallan. Con el perfil `obra_social=pide`, además, el prompt nombra `Guardar obra social` (`ylvu7DtlZ2iRpja2`, `prompt-cerebro.md` l.1115-1137), que no está en `node-list-sistema.md` y no se exporta.
- **Se traba en:** "Verificar" de 2.2 (DEV tiene tablas de más) y, después, al agendar el primer turno.
- **Arreglo:** pasar la 0002 al esquema base (o un paso "correr migraciones" en 2.2).

---

## 2. Lo que demora el alta (o la deja funcionando mal)

### 🟠 Graves

#### H3 🟠 Falta en el paquete un workflow publicado: `Avisar cambio al dentista` (`30sSU3xC2lEeiRWb`)
- **Dónde:** manual "2.6 Workflows", l.394-395.
- **Cita:** "Tiene que decir "Nada." en "Llaman a workflows que no están en el paquete"".
- **Evidencia:** el exportador toma la lista de `project status/node-list-sistema.md` (`scripts/exportar_workflows.py` l.7-9, l.43-51) y ese id no aparece. `index/_sistema.md` l.114-115 lo da por publicado y llamado desde `Agendar turno`; `nodos/2-Paciente/Agendar turno/20-call-avisar-cambio-al-dentista.md`. No tiene carpeta en `nodos/`. La llamada no espera ni corta (`waitForSubWorkflow:false`, `continueRegularOutput`, nota 20 l.106 y l.128): el turno se agenda igual, se pierde el aviso al dentista.
- **Se traba en:** 2.6, paso 2: el informe nunca da "Nada.".
- **Arreglo:** sumar la fila a `node-list-sistema.md`, documentarlo en `nodos/` y re-exportar.

#### H5 🟠 "Dentista A solo obra social" no entra ni en el cuestionario ni en el modelo
- **Dónde:** `today's plan/cuestionario-clinica.md`, A7, l.56; `migraciones/0002-obra-social-y-asignacion.sql` l.11; `today's plan/obra-social.md` l.162-163.
- **Cita:** A7: "¿Cambia según el dentista? | … + opción (cambia / no cambia)". 0002: "'particular' = no tiene". obra-social.md: "Podés venir como particular, o te busco con Dentista C".
- **Evidencia:** no hay columna ni regla para decir que un dentista no atiende particulares; particular se acepta siempre. (Dentista B "solo particular" sí entra: alcanza con no incluirlo en las filas de `obras_sociales`.)
- **Se traba en:** A7 (la recepcionista solo marca "cambia") y después: el bot le da turnos particulares a Dentista A.
- **Arreglo:** en A7 una tabla dentista × (obras sociales / atiende particular sí-no) y decidir si el modelo lo soporta.

#### H6 🟠 El manual no dice cómo correr las pruebas del alta contra la clínica nueva
- **Dónde:** manual 2.12, l.505 ("`pruebas/casos.md` completo contra esta instancia") y 2.11, l.493-494 ("por `probar.py`").
- **Evidencia:** sin `--config`, `scripts/probar.py` (l.38) y `scripts/db.py` (l.32) van a DEV. El manual no nombra `--config`, una config por clínica, una bandeja de pruebas en el Chatwoot de la clínica ni `probar.py alta` (grep: 0). `pruebas/casos.md` l.19-20: "`paciente` = cliente 35 … `dentista` = cliente 36". Las herramientas existen (`probar.py` l.4 y l.10) y el procedimiento está en `armar-dev-y-ensayo.md` l.380-387 y l.413, pero no en el manual.
- **Se traba en:** 2.12: siguiendo el manual, las pruebas corren contra DEV y dan ✅ que no dicen nada de la clínica nueva.
- **Arreglo:** pasar al manual (2.8/2.11) la bandeja, la config y los contactos de prueba.

#### H7 🟠 [otra zona] `-03:00` fijo en los eventos de Google Calendar
- **Dónde:** `nodos/6-Calendar/Sincronizar turno con Calendar/10-actualizar-evento.md` l.40-41 y `14-crear-turno-en-google-calendar1.md` l.40-41 (nota l.52); `nodos/3-Dentista/Bloquear horario/07-crear-evento-bloque-en-google-calendar.md` l.44-45.
- **Cita:** "`-03:00` → mismo offset fijo de {{CIUDAD}}".
- **Evidencia:** el manual 2.4 (l.333-334) solo pide `GENERIC_TIMEZONE` y `TZ`; el exportador reemplaza solo valores de la ficha (l.124-133) y `-03:00` no es uno.
- **Se traba en:** después del alta: turnos y bloqueos corridos en el calendario, sin aviso.
- **Arreglo:** mandar `timeZone` en el evento en vez del offset.

#### H9 🟠 [otra zona] El esquema tiene tres zonas horarias fijas y solo una marcada
- **Dónde:** `config/esquema-base.sql` l.315 (`recordatorios_ajustes.zona_horaria`) y l.563 (vista `estado_compra_insumos`); la marcada es la de l.456. Encabezado l.11-12 y manual 2.2 l.304-305 nombran solo esa.
- **Cita:** "`zona_horaria text not null default 'America/Argentina/Buenos_Aires'`".
- **Se traba en:** 2.2: quien siga el manual deja dos sin cambiar (recordatorios y "hoy" del stock a otra hora).
- **Arreglo:** marcar las tres con `⚠ ZONA`.

#### H10 🟠 "Quién hace conductos" está escrito a mano en el prompt
- **Dónde:** `prompt-cerebro.md` l.729, l.946-947 y l.1321-1322; cuestionario B5/B6, l.70-71.
- **Cita:** "los tratamientos de conducto los hacen Dentista C y Dentista D".
- **Evidencia:** el cuestionario manda B6 a "Quién hace cada tratamiento" del prompt, pero esa sección no existe (se llama "Restricciones por tratamiento"). La parte 2 del manual no tiene paso para editarla y `armar-prompt.py` solo cambia nombres.
- **Se traba en:** entre 2.7 y 2.11: la clínica nueva hereda la regla de la actual.
- **Arreglo:** un paso en 2.7 que edite esos lugares desde B5/B6 (el paso 7 de 3.1 sirve de modelo).

#### H11 🟠 `armar-prompt.py` solo lee la ficha local, que es la de origen del exportador
- **Dónde:** manual 2.7, l.414-415; 2.1, l.290; `scripts/armar-prompt.py` l.20; `scripts/exportar_workflows.py` l.35; `config/datos-clinica.example.md` l.5-6.
- **Cita:** manual: "`python scripts/armar-prompt.py "<prompt>.md"` con la ficha de esta clínica". Ficha: "copiar este archivo a `datos-clinica.local.md`".
- **Evidencia:** `LOCAL = RAIZ / "config" / "datos-clinica.local.md"`, sin opción `--ficha`; el mismo archivo es `FICHA_ORIGEN` del exportador. `armar-dev-y-ensayo.md` l.225-230 dice que los prompts viajan dentro del export, pero el manual no. Ya planeado en `today's plan/actualizar-clinicas.md` l.119 y l.468.
- **Se traba en:** 2.1 → 2.6 → 2.7: o se arman los prompts con datos de otra clínica, o se pisa la ficha de origen y se rompe el export.
- **Arreglo:** nombre fijo para la ficha de cada clínica y `--ficha` en el script.

#### H12 🟠 No hay cuestionario listo para mandar a la clínica
- **Dónde:** `cuestionario-clinica.md`, cabecera l.14-15; manual 0.7 l.83 y 2.0 l.281-283; guía Paso 3 l.91.
- **Cita:** "La herramienta (Google Forms o página propia) se elige con el contenido cerrado". Manual: "Falta: que Dueño lo apruebe, elegir la herramienta". Guía: "Les mandamos un cuestionario".
- **Se traba en:** Paso 3 de la guía: no hay formulario ni herramienta elegida.
- **Arreglo:** elegir herramienta y armar la versión para la clínica.

### 🟡 Medios

#### H8 🟡 `America/Argentina/Buenos_Aires` fijo en ~29 notas de `nodos/`
- **Dónde:** p.ej. `nodos/2-Paciente/Cerebro del agente/06-preparar-entrada.md` l.50 y l.54; `nodos/2-Paciente/Reagendar turno/02-traer-turno.md` l.32; `nodos/4-Compartidas/Avisar derivación a dentista/03-buscar-dentistas-a-avisar.md` l.33; `nodos/7-Stock/Enviar cierre de día/01-schedule-trigger.md` l.22.
- **Cita:** "`timeZone: 'America/Argentina/Buenos_Aires'`".
- **Evidencia:** el manual 2.1 (l.288-292) sí pide la zona en la ficha destino; el exportador solo la reemplaza si la ficha de **origen** también tiene completa la fila "Zona horaria" (`config/datos-clinica.example.md` l.72).
- **Se traba en:** [otra zona] si la ficha de origen no tiene esa fila, la zona queda fija sin aviso: hora actual del agente y crons equivocados.
- **Arreglo:** que el manual exija esa fila también en la ficha de origen.

#### H13 🟡 Se restringe Supabase a la IP del VPS antes de la limpieza con `db.py`
- **Dónde:** manual 2.2 l.311 ("Restringir el acceso a la IP del VPS."); 2.12 l.508 ("borrar con `db.py`").
- **Evidencia:** `pase-a-produccion.md` l.327-329: "`scripts/db.py` deja de conectar desde la notebook"; ahí mismo da la salida, el manual no.
- **Se traba en:** limpieza de 2.12 y 3.x.
- **Arreglo:** sumar la IP del técnico o mover la restricción al final.

#### H14 🟡 2.11 propone `db.py` para cargar datos que `claude_pruebas` no puede escribir
- **Dónde:** manual 2.2 l.308-310 (instala `claude_pruebas` y el "modo producción"); 2.11 l.471 ("cargar con `db.py` o con el SQL Editor").
- **Evidencia:** `today's plan/pruebas-automaticas.md` l.257-262 y l.284-287: `claude_pruebas` no escribe `consultorios`, `tratamientos`, `insumos`; el modo producción limita `clientes` y `horarios_atencion` (l.387, l.401) y su encabezado dice "correr el día del pase" (l.378).
- **Se traba en:** 2.11 si se elige `db.py`; el SQL Editor sí sirve.
- **Arreglo:** decir "SQL Editor" en 2.11 y mover el modo producción a 2.12.

#### H15 🟡 El paquete se exporta antes de que exista la planilla de stock
- **Dónde:** línea de tiempo del manual l.270-271 (2.6 días 1-2, 2.10 días 2-5).
- **Evidencia:** `nodos/7-Stock/Sincronizar pantalla de stock/06-create-sheet.md` l.26 usa `<SHEET_ID_STOCK>`; sin valor en la ficha destino, el exportador lo marca y el manual 2.6 (l.396-398) manda completar y re-exportar.
- **Se traba en:** obliga a re-exportar después de 2.10.
- **Arreglo:** hacer 2.10 antes de 2.6.

#### H16 🟡 Encendido contradictorio y crons sin lista
- **Dónde:** manual 2.6 l.405 ("Encender los que en DEV están encendidos") contra el candado l.276-277 y 2.12 l.499-500 ("Publicar los workflows. / Prender los crons.").
- **Evidencia:** el orden de encendido está en `armar-dev-y-ensayo.md` l.286-291 y lo de recordatorios en `pase-a-produccion.md` l.585-588, no en el manual.
- **Se traba en:** 2.6 y 2.12: no queda claro qué prender ni cuándo.
- **Arreglo:** importar todo apagado en 2.6 y listar crons y orden en 2.12.

#### H17 🟡 `.gitignore` no cubre la copia del manual con datos reales
- **Dónde:** manual "Cómo usar este manual", l.36-37.
- **Cita:** "La copia vive en `config/` (fuera de git) como `instalacion-<clinica>-<AAAA-MM-DD>.md`".
- **Evidencia:** `git check-ignore` no ignora ese nombre (`.gitignore` cubre `config/*.local.md`). El hook `scripts/hooks/check_datos.py` frena teléfonos y emails, pero no nombres ni ids de la clínica nueva.
- **Arreglo:** sufijo `.local.md`.

#### H18 🟡 El teléfono (A4) no tiene dónde cargarse
- **Dónde:** cuestionario A4 l.53; `prompt-cerebro.md` l.694-695.
- **Cita:** "Teléfono: [PENDIENTE — no hay uno único de la clínica".
- **Evidencia:** no hay marcador de teléfono de la clínica en prompts, scripts ni ficha.
- **Arreglo:** marcador de teléfono en ficha y prompt.

#### H19 🟡 Respuestas que van al "FAQ del prompt del Cerebro" no tienen lugar
- **Dónde:** cuestionario A3, C3, C4, D3, D4, D6, D7, D9; `prompt-cerebro.md` l.1275-1280 (manda derivar lo que no esté en "Datos de la clínica").
- **Evidencia:** `grep -i FAQ` en `prompt de agentes/` solo da una nota de historial (l.186).
- **Se traba en:** entre 2.7 y 2.11: no hay paso que las cargue y el bot igual deriva.
- **Arreglo:** sección "Preguntas frecuentes" con marcadores.

#### H20 🟡 D2 ofrece avisar "a la persona de A6" o "a uno en particular" y el sistema no lo hace
- **Dónde:** cuestionario D2 l.89 y A6 l.55; `nodos/4-Compartidas/Avisar derivación a dentista/03-buscar-dentistas-a-avisar.md`; `config/esquema-base.sql` l.82.
- **Cita:** "a todos los dentistas / a uno en particular → cuál / a la persona de A6".
- **Evidencia:** el nodo filtra `d.rol = 'dentista'`; el esquema solo admite rol `cliente` o `dentista`; D2 no lleva ⚙.
- **Arreglo:** marcar D2/A6 como no construido o sacar esas opciones.

#### H21 🟡 `{{CIUDAD}}` se usa en los prompts y nadie lo pide
- **Dónde:** `prompt-cerebro.md` l.654-655 ("en {{CIUDAD}}, Argentina.").
- **Evidencia:** "ciudad" no aparece en el cuestionario ni en la guía; la tabla de cruce del cuestionario (l.228-256) no lo nombra.
- **Arreglo:** que A2 pida la ciudad aparte.

#### H22 🟡 "Sillón" y "consultorio" como sinónimos; un dentista, un solo consultorio; una sola dirección
- **Dónde:** cuestionario A5 l.54; guía l.101-102 y l.200; `config/esquema-base.sql` l.41-57 y l.68; `prompt-cerebro.md` l.691.
- **Cita:** A5: "¿Cuántos sillones (consultorios) tienen".
- **Evidencia:** `consultorio_id integer` es uno por dentista; `consultorios` no tiene dirección; hay un único `{{DIRECCION}}`.
- **Se traba en:** A5/B4: si un dentista atiende en los dos consultorios, o si son sedes con otra dirección, no se puede cargar.
- **Arreglo:** una sola palabra y aclarar el límite, o consultorio por franja.

#### H24 🟡 Etiquetas de estado del cuestionario desactualizadas; D12 sin construir
- **Dónde:** cuestionario D12 l.99, D13 l.100, D14 l.101, A7 l.56; `nodos/4-Compartidas/Consultar disponibilidad/05-calcular-slots-libres.md` l.24.
- **Cita:** D13: "(`estoy-demorado.md`, sin construir) | Salida". Nodo: "`const PASO_MINUTOS = 15;`".
- **Evidencia:** D13 (`estoy-demorado.md`) está en etapa de prueba y la asignación de dentista (D14) tiene partes publicadas el 03/11: las marcas "sin construir" quedaron viejas. D12 (cada 15 o 30 minutos) sigue fijo en 15.
- **Arreglo:** poner al día las marcas y sacar de "Salida" lo que no está construido.

#### H25 🟡 `armar-prompt.py` reemplaza un marcador vacío por nada, sin avisar
- **Dónde:** `scripts/armar-prompt.py` l.104 y l.138 (sin control de vacío) contra l.116 (`if m and valor` para nombres); docstring l.12-13. Ya planeado en `actualizar-clinicas.md` l.123-124.
- **Arreglo:** tratar vacío como faltante.

#### H26 🟡 Stock con dos consultorios: `consultorio_id` fijo en 1 y una sola pestaña
- **Dónde:** `nodos/7-Stock/Ajustar stock/06-call-sincronizar-pantalla-de-stock.md` l.28; `nodos/7-Stock/Registrar compra/03-call-sincronizar-pantalla-de-stock.md` l.35; `nodos/7-Stock/Sincronizar pantalla de stock/02-clear-sheet.md` l.25.
- **Cita:** "`consultorio_id`: `1` (valor fijo, no expresión)"; "`Stock!B3:H`".
- **Evidencia:** el cuestionario E1 l.119 lo reconoce; el manual 2.10/2.11 no.
- **Arreglo:** pasar el `consultorio_id` real y una pestaña por consultorio.

#### H27 🟡 [otra zona] "Argentina" y el signo `$` fijos
- **Dónde:** `prompt-cerebro.md` l.655; `nodos/2-Paciente/Consultar precios/03-armar-precios.md` l.26.
- **Cita:** "Argentina."; "`const plata = n => '$ ' + …`".
- **Arreglo:** marcadores de país y moneda.

#### H28 🟡 2.5 depende de 2.8
- **Dónde:** manual 2.5 l.365-374; línea de tiempo l.270-271.
- **Cita:** "Las tres `Header Auth` → tokens de la cuenta de Chatwoot de esta clínica (2.8)".
- **Se traba en:** "Verificar" de 2.5.
- **Arreglo:** crear cuenta y webhooks de 2.8 antes de 2.5.

#### H29 🟡 Google: faltan la dirección de vuelta OAuth y compartir con el usuario OAuth
- **Dónde:** manual 2.5 l.375-377; 2.10 l.461; `armar-dev-y-ensayo.md` l.213-215 (solo para el ensayo).
- **Cita:** 2.10: "con la cuenta de servicio, crear un calendario por dentista".
- **Evidencia:** los nodos usan OAuth; lo creado por la cuenta de servicio también tiene que compartirse con ese usuario.
- **Arreglo:** sumar los dos pasos al manual.

#### H30 🟡 Herramientas de los scripts que el manual no menciona
- **Dónde:** manual 2.6 l.393, l.409 y 2.2 l.314; `scripts/n8n_foto.py` l.36-51; `scripts/db.py` l.20.
- **Evidencia:** `n8n_foto.py` necesita URL y clave de API de n8n; `db.py` importa `psycopg` y no hay `requirements*`; ningún paso crea la clave de API de la instancia nueva.
- **Arreglo:** lista de requisitos de la notebook en la Parte 0.

#### H31 🟡 2.11 no lista todo lo que hay que cargar
- **Dónde:** manual 2.11 l.470-491.
- **Evidencia:** faltan `proveedores`, `recetas_consumo`, `recordatorios_config` (D1) y campos de `consultorios` (`hora_cierre_dia`, `frecuencia_recuento`, `avisos_stock_activos`…, `esquema-base.sql` l.41-56). La hora del cierre del día (E13) está fija en `nodos/7-Stock/Enviar cierre de día/01-schedule-trigger.md` l.21 (`triggerAtHour: 20`).
- **Arreglo:** tabla "pregunta → tabla/archivo" en 2.11.

### 🟢 Menores

- **H23 🟢 Precarga de la clínica actual en la plantilla.** Cuestionario B1 l.66, B4 l.69, B6 l.71 ("Precarga: Dentista A, Dentista B, Dentista C, Dentista D"); cabecera l.10 y bloque X l.156-159 ("No van en la plantilla general") ya lo encaran, pero no dicen explícito qué ve una clínica nueva.
- **H33 🟢 "Quién: los dentistas."** Guía l.109; precios (C2), promociones (D11) y recordatorios (D1) los decide el dueño o la administración. Arreglo: quién contesta por bloque.
- **H34 🟢 `aviso_cambios_horas` no se pregunta.** `esquema-base.sql` l.76-79; manual l.569 ("24 si no eligió otra cosa"); 0 apariciones en el cuestionario.
- **H35 🟢 Guía y manual difieren en qué frena el contrato.** Guía l.124-125: "ningún dato real de pacientes"; manual l.276-277: "no se cargan datos reales de la clínica (2.11)".
- **H36 🟢 El "Verificar" de 2.7 no se puede cumplir literal.** Manual l.418: "ningún prompt de esta instancia contiene `{{`"; `prompt-cerebro.md` l.1508 lleva una expresión de n8n `{{ $('Preparar entrada')… }}`. Arreglo: "ningún `{{MAYÚSCULAS}}`".
- **H37 🟢 Aviso obsoleto en 3.1.** Manual l.588: "Hoy `scripts/armar-prompt.py` no reemplaza los nombres "Dentista A-D""; el script sí lo hace (docstring l.11-12, l.113-118).
- **H38 🟢 Regex `[A-D]`.** `armar-prompt.py` l.114 y l.142: un "Dentista E" (que el manual manda usar, l.543) no se reemplaza ni se avisa.
- **H39 🟢 Cantidad de credenciales.** Manual l.77 y l.385: "Son las 9"; `config/credenciales-plantilla.json` tiene 11.
- **H40 🟢 Inventario del paquete desactualizado.** Manual 0.3 l.79: "Los 42 de la tabla de `node-list-sistema.md`"; la tabla tiene 50 filas.
- **H41 🟢 No queda claro qué parte del prompt se pega.** Manual 2.7 l.415 "Pegar el resultado en el `systemMessage`"; `prompt-cerebro.md` tiene ~600 líneas de historial antes de "## Índice" (l.599) y el script arma el archivo entero. Ya planeado en `actualizar-clinicas.md` l.119-120.
- **H42 🟢 Si DEV se arma de cero, el "Verificar" de 1.13 supone contactos de prueba.** Manual 1.13 l.254 (`probar.py paciente "hola"`); antes hace falta `probar.py alta …` (documentado en `pruebas-automaticas.md` l.48, no en el manual). Con el DEV actual no aplica.
- **H43 🟢 Ficha de ejemplo con la estructura de la clínica actual.** `config/datos-clinica.example.md` l.18 ("(id 9)") y l.59 (calendario compartido de Dentista A y B).

---

## Dudas (sin confirmar)
- Si `n8n import:workflow` respeta el `active` que escribe el exportador o deja todo apagado.
- Si la ficha local de origen tiene completas "Zona horaria" y "Cuenta de Chatwoot (id)"; si no, el exportador no reemplaza ni la zona ni `/accounts/1/` (ver H8).
- Si un "hola" de los dentistas mandado antes de 2.11 queda guardado y si la limpieza de 2.12 lo borra.
- Cómo se carga en `clientes.google_calendar_id` un calendario compartido por dos dentistas, y si a la clínica se le pregunta si lo quiere.
- Si "dos consultorios" son sillones o sedes: si son sedes, H22 pasa a impedir.
- Si `nodos/` está atrasado respecto de lo publicado de obra social el 03/11.

## Verificación
Un subagente aparte revisó los 43 hallazgos del borrador contra el repo: 28 se
sostienen, 15 parciales, 0 caídos. Cambios aplicados:
- H3, H5 y H6 pasaron de "impide" a "demora": el turno se agenda igual sin el aviso
  (H3), Dentista B sí entra en el modelo (H5) y las herramientas de prueba existen,
  falta pasarlas al manual (H6).
- Bajaron a 🟡: H8 (el manual sí pide la zona en la ficha destino), H13, H14, H15
  (obliga a re-exportar, no escribe en otra planilla), H16, H17. H23 bajó a 🟢.
- Reformulados: H12 (sin la evidencia de columnas internas, que no se muestran),
  H24 (las marcas "sin construir" están viejas), H35 (cita corregida), H42
  (condicionado a un DEV nuevo).
- **Salió H32** (tiempo estimado del cuestionario): era una opinión sin medición y la
  guía ya avisa que el conteo de insumos es lo más largo.

## Conteo
- **Impiden el alta:** 3 (H1, H2, H4) — todos 🟠.
- **Demoran o dejan funcionando mal:** 39 — 🟠 8 · 🟡 19 · 🟢 12.
- **Total:** 42 hallazgos (🟠 11 · 🟡 19 · 🟢 12) · 6 dudas · 1 hallazgo descartado por el verificador.
