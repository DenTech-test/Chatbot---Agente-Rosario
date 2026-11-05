# Simulacro de alta de una clínica nueva — 2026-11-05

Solo sobre el papel, con el repo (`origin/master`). Sin MCP, sin n8n, sin Supabase.
Tres revisiones en paralelo (técnico, clínica, cruce) y un verificador aparte que
contrastó cada hallazgo contra la fuente.

**Clínica inventada:** dos consultorios, cuatro dentistas (Dentista A solo obra social,
Dentista B solo particular, Dentista C y D ambos), en una ciudad distinta de la actual.

**Estado:** BORRADOR, sin verificar todavía.

Formato: **Dónde** (archivo, sección, línea) · **Cita** literal · **Se traba en** ·
gravedad 🟠 grave / 🟡 media / 🟢 menor · **Arreglo** (una línea, solo dirección).

---

## 1. Lo que IMPIDE dar de alta la clínica

### H1 🟠 El contrato de datos no existe y sin él no se carga nada
- **Dónde:** `today's plan/guia-instalacion-cliente.md`, "Paso 4 — Firmar el contrato de datos", l.118-126; `today's plan/manual-instalacion.md`, l.276; tabla de la Parte 0, fila 0.7, l.83.
- **Cita:** guía: "Hasta que no esté firmado no cargamos ningún dato real de pacientes". Manual: "Candado del contrato: sin C4 firmado no se cargan datos reales de la clínica (2.11) ni se activa nada (2.12)."
- **Evidencia:** `find . -iname '*contrato*'` no devuelve ningún archivo. `pase-a-produccion.md` l.577-578: "Sigue: … contrato de datos."
- **Se traba en:** Paso 4 de la guía (no hay nada que firmar) y, por el candado, 2.11 y 2.12 del manual.
- **Arreglo:** redactar el contrato y mandarlo con la guía en 2.0.

### H2 🟠 Los prompts tienen fijos los ids de dentistas y tratamientos de la clínica actual
- **Dónde:** `prompt de agentes/cerebro/prompt-cerebro.md`, "Tablas de referencia", l.707-710 (dentistas) y l.713-723 (tratamientos); `prompt de agentes/asesor de dentista/prompt-asesor-dentista.md` l.680.
- **Cita:** "| Dentista A | 9 |" … "| Dentista D | 12 |".
- **Evidencia:** `config/esquema-base.sql` crea `clientes` con `id bigserial` (l.61): en una base nueva el primer dentista es el 1. `scripts/armar-prompt.py` l.114 reconoce el "(id N)" de la ficha pero lo descarta; solo reemplaza nombres. El manual 2.7 (l.412-418) solo corre el script y 2.11 (l.471-490) no dice con qué id cargar. El manual 3.1 sí manda tocar la tabla, pero solo al sumar un dentista.
- **Se traba en:** 2.11/2.12: el bot consulta y agenda con `dentista_id`/`tratamiento_id` que no existen o son de otro.
- **Arreglo:** que 2.11 cargue con ids explícitos o que 2.7 regenere las tablas con los ids reales.

### H3 🟠 Falta en el paquete un workflow publicado: `Avisar cambio al dentista` (`30sSU3xC2lEeiRWb`)
- **Dónde:** manual "2.6 Workflows", l.394-395.
- **Cita:** "Tiene que decir "Nada." en "Llaman a workflows que no están en el paquete"".
- **Evidencia:** el exportador toma la lista de `project status/node-list-sistema.md` (`scripts/exportar_workflows.py` l.7-9) y ese id no aparece ahí. `index/_sistema.md` l.115: "Agendar turno (`mzjO31ZGj9opz0d4`) → `Call 'Avisar cambio al dentista'` … publicado"; `nodos/2-Paciente/Agendar turno/20-call-avisar-cambio-al-dentista.md`. No hay carpeta de ese workflow en `nodos/`.
- **Se traba en:** 2.6, paso 2: el informe nunca da "Nada.".
- **Arreglo:** sumar la fila a `node-list-sistema.md` y documentarlo en `nodos/`.

### H4 🟠 El esquema base no trae la migración 0002 (obra social) y el manual no habla de migraciones
- **Dónde:** manual "2.2 Proyecto Supabase de la clínica", l.302 y l.314; `config/esquema-base.sql` l.690-693; `migraciones/README.md`.
- **Cita:** manual: "SQL Editor → correr `config/esquema-base.sql`" y "`list_tables` muestra las mismas tablas que DEV". README: "`config/esquema-base.sql` equivale a una base vacía con todas las migraciones".
- **Evidencia:** `obras_sociales`, `obra_social_ajustes` y `asignacion_ajustes` no aparecen en `esquema-base.sql`, que solo registra la 0001. `grep -i migraci` en el manual no da nada. `today's plan/obra-social.md` l.346: la 0002 ya está aplicada en la base actual. El workflow `Guardar obra social` (`ylvu7DtlZ2iRpja2`) tampoco está en `node-list-sistema.md`, y el prompt lo nombra (`prompt-cerebro.md` l.1116 y l.1136: "Herramienta: Guardar obra social.").
- **Se traba en:** "Verificar" de 2.2 (DEV tiene tablas de más) y en A7/A8/D14 del cuestionario, que no tienen dónde cargarse.
- **Arreglo:** pasar la 0002 al esquema base (o un paso "correr migraciones" en 2.2) y sumar `Guardar obra social` a la lista.

### H5 🟠 "Dentista A solo obra social / Dentista B solo particular" no entra ni en el cuestionario ni en el modelo
- **Dónde:** `today's plan/cuestionario-clinica.md`, A7, l.56; `migraciones/0002-obra-social-y-asignacion.sql` l.11 y l.27; `today's plan/obra-social.md` l.162-163.
- **Cita:** A7: "¿Cambia según el dentista? | … + opción (cambia / no cambia)". 0002: "'particular' = no tiene"; "NULL = la toman todos". obra-social.md: "Podés venir como particular, o te busco con Dentista C".
- **Evidencia:** no hay columna ni regla para decir que un dentista no atiende particulares; particular se acepta siempre.
- **Se traba en:** A7 (la recepcionista solo marca "cambia") y en la carga: el bot le daría turnos particulares a Dentista A.
- **Arreglo:** en A7 una tabla dentista × (obras sociales / atiende particular sí-no) y decidir si el modelo lo soporta.

### H6 🟠 Las pruebas del alta apuntan a DEV y usan contactos que una base nueva no tiene
- **Dónde:** manual 2.12, l.505 ("`pruebas/casos.md` completo contra esta instancia") y 2.11, l.493-494 ("por `probar.py`").
- **Evidencia:** sin `--config`, `scripts/probar.py` y `scripts/db.py` usan `config/pruebas.local.json` (DEV). El manual no menciona `--config`, una config por clínica, una bandeja de pruebas en el Chatwoot de la clínica ni `probar.py alta`. `pruebas/casos.md` l.19-20: "`paciente` = cliente 35 … `dentista` = cliente 36".
- **Se traba en:** 2.12: la verificación no se puede hacer contra la clínica nueva (o da ✅ falsos contra DEV).
- **Arreglo:** sumar a 2.8/2.11 la bandeja y la config de pruebas de la clínica y los contactos de prueba.

---

## 2. Lo que demora el alta (o la deja funcionando mal)

### 🟠 Graves

#### H7 🟠 `-03:00` fijo en los eventos de Google Calendar
- **Dónde:** `nodos/6-Calendar/Sincronizar turno con Calendar/10-actualizar-evento.md` l.40-41 y `14-crear-turno-en-google-calendar1.md` l.40-41 (nota l.52); `nodos/3-Dentista/Bloquear horario/07-crear-evento-bloque-en-google-calendar.md` l.44-45.
- **Cita:** "`-03:00` → mismo offset fijo de {{CIUDAD}}".
- **Evidencia:** el manual 2.4 (l.333-334) solo pide `GENERIC_TIMEZONE` y `TZ`; el exportador reemplaza solo filas de la ficha y `-03:00` no es una.
- **Se traba en:** después del alta, en otra zona horaria: turnos y bloqueos corridos en el calendario, sin aviso.
- **Arreglo:** mandar `timeZone` en el evento en vez del offset.

#### H8 🟠 `America/Argentina/Buenos_Aires` fijo en muchos workflows
- **Dónde:** p.ej. `nodos/2-Paciente/Cerebro del agente/06-preparar-entrada.md` l.50 y l.54; `nodos/2-Paciente/Reagendar turno/02-traer-turno.md` l.32; `nodos/4-Compartidas/Avisar derivación a dentista/03-buscar-dentistas-a-avisar.md` l.33; `nodos/7-Stock/Enviar cierre de día/01-schedule-trigger.md` l.22.
- **Cita:** "`timeZone: 'America/Argentina/Buenos_Aires'`".
- **Evidencia:** el manual 2.2 (l.304-305) solo manda cambiar la marcada con `⚠ ZONA` del esquema. El exportador solo lo reemplazaría si la fila "Zona horaria" (`config/datos-clinica.example.md` l.72) está completa en las dos fichas; el manual 2.6 no lo dice.
- **Se traba en:** después del alta: el agente recibe mal la hora actual, "¿es futuro?" da mal, crons a otra hora.
- **Arreglo:** que el manual exija esa fila en ambas fichas, o leer la zona de la base.

#### H9 🟠 El esquema tiene tres zonas horarias fijas y solo una marcada
- **Dónde:** `config/esquema-base.sql` l.315 (`recordatorios_ajustes.zona_horaria` default) y l.563 (vista `estado_compra_insumos`); la marcada es la de l.456. Encabezado l.11-12 y manual 2.2 l.304-305.
- **Cita:** "`zona_horaria text not null default 'America/Argentina/Buenos_Aires'`".
- **Se traba en:** 2.2: quien siga el manual deja dos sin cambiar.
- **Arreglo:** marcar las tres con `⚠ ZONA`.

#### H10 🟠 "Quién hace conductos" está escrito a mano en el prompt
- **Dónde:** `prompt-cerebro.md` l.729, l.946-947 y l.1321-1322; cuestionario B5/B6, l.70-71.
- **Cita:** "los tratamientos de conducto los hacen Dentista C y Dentista D".
- **Evidencia:** el cuestionario manda B5/B6 a "Quién hace cada tratamiento" del prompt; la parte 2 del manual no tiene paso para editarlo, y `armar-prompt.py` solo cambia nombres.
- **Se traba en:** entre 2.7 y 2.11: la clínica nueva hereda la regla de la actual.
- **Arreglo:** un paso en 2.7 que edite esos lugares desde B5/B6.

#### H11 🟠 `armar-prompt.py` solo lee la ficha local, que es la de origen del exportador
- **Dónde:** manual 2.7, l.414-415; 2.1, l.290; `scripts/armar-prompt.py` l.20 y l.124-126; `scripts/exportar_workflows.py` l.35; `config/datos-clinica.example.md` l.5-6.
- **Cita:** manual: "`python scripts/armar-prompt.py "<prompt>.md"` con la ficha de esta clínica". Ficha: "copiar este archivo a `datos-clinica.local.md`".
- **Evidencia:** `LOCAL = RAIZ / "config" / "datos-clinica.local.md"`; no hay opción `--ficha`. Ese mismo archivo es `FICHA_ORIGEN` del exportador; si se pisa con la clínica nueva, el export compara la ficha consigo misma.
- **Se traba en:** 2.1 → 2.6 → 2.7: o se arman los prompts con datos de otra clínica, o se rompe el export.
- **Arreglo:** nombre fijo para la ficha de cada clínica y `--ficha` en el script.

#### H12 🟠 El cuestionario no tiene formato para mandar a la clínica
- **Dónde:** `cuestionario-clinica.md`, cabecera l.14-15; manual 0.7 l.83 y 2.0 l.281-283; guía Paso 3 l.91.
- **Cita:** "La herramienta (Google Forms o página propia) se elige con el contenido cerrado". Manual: "Falta: que Dueño lo apruebe, elegir la herramienta". Guía: "Les mandamos un cuestionario".
- **Evidencia:** el archivo tiene columna "Se carga en" con tablas internas, "Para el técnico" y referencias como "a la persona de A6", "lista del bloque C", "Precarga:".
- **Se traba en:** Paso 3 de la guía: no hay nada listo para la recepcionista.
- **Arreglo:** elegir herramienta y armar la versión solo para la clínica.

#### H13 🟠 Se restringe Supabase a la IP del VPS antes de usar `db.py` desde la notebook
- **Dónde:** manual 2.2 l.311 ("Restringir el acceso a la IP del VPS."), luego 2.11 l.471 y 2.12 l.508 usan `db.py`.
- **Evidencia:** `pase-a-produccion.md` l.327-329: "`scripts/db.py` deja de conectar desde la notebook".
- **Se traba en:** 2.11 y 2.12.
- **Arreglo:** sumar la IP del técnico o mover la restricción al final.

#### H14 🟠 `db.py` no puede cargar lo de 2.11 y el "modo producción" se instala antes de tiempo
- **Dónde:** manual 2.2 l.308-310 (instalar `claude_pruebas` y el "modo producción"); 2.11 l.471 ("cargar con `db.py`").
- **Evidencia:** `today's plan/pruebas-automaticas.md`: `claude_pruebas` escribe solo en una lista cerrada (l.257) y solo lee `consultorios`, `tratamientos`, etc. (l.286); el modo producción limita `clientes` y `horarios_atencion` a teléfonos de prueba (l.387, l.401); encabezado l.378: "Modo producción (correr el día del pase)".
- **Se traba en:** 2.11: solo sirve el SQL Editor.
- **Arreglo:** decir "SQL Editor" en 2.11 y mover el modo producción a 2.12.

#### H15 🟠 El paquete se exporta antes de que exista la planilla de stock
- **Dónde:** línea de tiempo del manual l.270-271 (2.6 días 1-2, 2.10 días 2-5); 2.6 l.394-396.
- **Evidencia:** `nodos/7-Stock/Sincronizar pantalla de stock/06-create-sheet.md` l.26 usa `<SHEET_ID_STOCK>`. Si la ficha destino no lo tiene, el exportador lo anota en "Marcadores sin valor" y deja el de origen (`exportar_workflows.py` l.124-132); el manual no exige "Nada." en esa sección. `armar-dev-y-ensayo.md` l.220-222: "tienen que existir y estar en la ficha antes de exportar".
- **Se traba en:** 2.6 → 2.10: la clínica nueva escribiría en la planilla de otra.
- **Arreglo:** hacer 2.10 antes de 2.6 y exigir "Nada." en todo el informe.

#### H16 🟠 Encendido contradictorio y crons sin lista
- **Dónde:** manual 2.6 l.405 ("Encender los que en DEV están encendidos"), l.276-277 (candado: no se activa nada antes de 2.12), 2.12 l.499-500 ("Publicar los workflows. / Prender los crons.").
- **Evidencia:** hay varios workflows con disparador programado en `nodos/` (Vencer renegociaciones, Limpieza, Enviar recordatorios de turnos, Stock). Los recordatorios necesitan `recordatorios_config` y plantilla de Meta (`pase-a-produccion.md` l.585-588). El orden de encendido está en `armar-dev-y-ensayo.md` l.290-291, no en el manual.
- **Se traba en:** 2.6 y 2.12.
- **Arreglo:** importar todo apagado en 2.6 y listar crons y orden en 2.12.

#### H17 🟠 `.gitignore` no cubre los archivos con datos reales que pide el manual
- **Dónde:** manual "Cómo usar este manual", l.36-37.
- **Cita:** "La copia vive en `config/` (fuera de git) como `instalacion-<clinica>-<AAAA-MM-DD>.md`".
- **Evidencia:** `.gitignore` ignora `config/*.local.md`, `*.local.json` y `*.local.sql`; ese nombre entraría en git.
- **Se traba en:** 2.0/2.1: riesgo de subir datos reales.
- **Arreglo:** sufijo `.local.md`.

### 🟡 Medios

#### H18 🟡 El teléfono (A4) no tiene dónde cargarse
- **Dónde:** cuestionario A4 l.53; `prompt-cerebro.md` l.694-695.
- **Cita:** "Teléfono: [PENDIENTE — no hay uno único de la clínica".
- **Evidencia:** no hay marcador de teléfono en prompts, scripts ni ficha.
- **Arreglo:** marcador de teléfono en ficha y prompt.

#### H19 🟡 Respuestas que van al "FAQ del prompt del Cerebro" no tienen lugar
- **Dónde:** cuestionario A3, C3, C4, D3, D4, D6, D7, D9; `prompt-cerebro.md` l.1276-1279 (manda derivar lo que no esté en "Datos de la clínica").
- **Evidencia:** `grep -i FAQ` en `prompt de agentes/` solo da una nota de historial.
- **Se traba en:** entre 2.7 y 2.11: no hay paso que las cargue.
- **Arreglo:** sección "Preguntas frecuentes" con marcadores.

#### H20 🟡 D2 ofrece avisar "a la persona de A6" o "a uno en particular" y el sistema no lo hace
- **Dónde:** cuestionario D2 l.89 y A6 l.55; `nodos/4-Compartidas/Avisar derivación a dentista/03-buscar-dentistas-a-avisar.md`; `config/esquema-base.sql` l.82.
- **Cita:** "a todos los dentistas / a uno en particular → cuál / a la persona de A6".
- **Evidencia:** el nodo filtra `d.rol = 'dentista'`; el esquema solo admite rol `cliente` o `dentista`.
- **Arreglo:** marcar D2/A6 como no construido o sacar esas opciones.

#### H21 🟡 `{{CIUDAD}}` se usa en los prompts y nadie lo pide
- **Dónde:** `prompt-cerebro.md` l.654-655 ("en {{CIUDAD}}, Argentina."); cuestionario y guía.
- **Evidencia:** "ciudad" no aparece en el cuestionario ni en la guía; la tabla de cruce del cuestionario (l.228-256) no lo nombra.
- **Arreglo:** que A2 pida la ciudad aparte.

#### H22 🟡 "Sillón" y "consultorio" como sinónimos; un dentista, un solo consultorio; una sola dirección
- **Dónde:** cuestionario A5 l.54; guía l.101 y l.200; `config/esquema-base.sql` l.41-57 y l.68; `prompt-cerebro.md` l.691.
- **Cita:** A5: "¿Cuántos sillones (consultorios) tienen".
- **Evidencia:** `consultorio_id integer` es uno por dentista; `consultorios` no tiene dirección; hay un único `{{DIRECCION}}`.
- **Se traba en:** A5/B4: si un dentista atiende en los dos consultorios, o si son sedes con otra dirección, no se puede cargar.
- **Arreglo:** una sola palabra y aclarar el límite, o consultorio por franja.

#### H23 🟡 La plantilla del cuestionario trae precargados datos y preguntas de la clínica actual
- **Dónde:** cuestionario B1 l.66, B4 l.69, B6 l.71, sección "Solo para la clínica actual" l.156-165; cabecera l.10.
- **Cita:** "Precarga: Dentista A, Dentista B, Dentista C, Dentista D".
- **Arreglo:** regla en la cabecera: clínica nueva = sin precarga y sin bloque X.

#### H24 🟡 Preguntas "Salida" con opciones sin construir
- **Dónde:** cuestionario D12 l.99, D13 l.100, D14 l.101; `nodos/4-Compartidas/Consultar disponibilidad/05-calcular-slots-libres.md` l.24.
- **Cita:** D13: "(`estoy-demorado.md`, sin construir) | Salida". Nodo: "`const PASO_MINUTOS = 15;`".
- **Evidencia:** D14 depende de `asignacion_ajustes` (0002, ver H4).
- **Arreglo:** pasar a "Después" lo no construido.

#### H25 🟡 `armar-prompt.py` reemplaza un marcador vacío por nada, sin avisar
- **Dónde:** `scripts/armar-prompt.py` l.104 (sin control de vacío) contra l.116 (`if m and valor` para nombres); docstring l.12-13.
- **Arreglo:** tratar vacío como faltante.

#### H26 🟡 Stock con dos consultorios: `consultorio_id` fijo en 1 y una sola pestaña
- **Dónde:** `nodos/7-Stock/Ajustar stock/06-call-sincronizar-pantalla-de-stock.md` l.28; `nodos/7-Stock/Registrar compra/03-call-sincronizar-pantalla-de-stock.md` l.35; `nodos/7-Stock/Sincronizar pantalla de stock/02-clear-sheet.md` l.24.
- **Cita:** "`consultorio_id`: `1` (valor fijo, no expresión)"; "`range`: `Stock!B3:H`".
- **Evidencia:** cuestionario E1 l.119 lo reconoce; el manual 2.10/2.11 no.
- **Arreglo:** pasar el `consultorio_id` real y una pestaña por consultorio.

#### H27 🟡 "Argentina" y el signo `$` fijos
- **Dónde:** `prompt-cerebro.md` l.655-656; `nodos/2-Paciente/Consultar precios/03-armar-precios.md` l.26.
- **Cita:** "en {{CIUDAD}}, Argentina."; "`const plata = n => '$ ' + …`".
- **Se traba en:** si "otra zona horaria" es otro país.
- **Arreglo:** marcadores de país y moneda.

#### H28 🟡 2.5 depende de 2.8
- **Dónde:** manual 2.5 l.365-366 y l.371-374; línea de tiempo l.270-271.
- **Cita:** "Las tres `Header Auth` → tokens de la cuenta de Chatwoot de esta clínica (2.8)".
- **Se traba en:** "Verificar" de 2.5.
- **Arreglo:** crear cuenta y webhooks de 2.8 antes de 2.5.

#### H29 🟡 Google: faltan la dirección de vuelta OAuth y compartir con el usuario OAuth
- **Dónde:** manual 2.5 l.375-377; 2.10 l.461; `armar-dev-y-ensayo.md` l.215.
- **Cita:** 2.10: "con la cuenta de servicio, crear un calendario por dentista".
- **Arreglo:** sumar los dos pasos al manual.

#### H30 🟡 Herramientas de los scripts que el manual no menciona
- **Dónde:** manual 2.6 l.393, l.409 y 2.2 l.314; `scripts/n8n_foto.py` l.38-51; `scripts/db.py` l.20.
- **Evidencia:** `n8n_foto.py` necesita la URL y la clave de API de n8n (o la entrada del MCP); `db.py` importa `psycopg` y no hay `requirements*`; ningún paso crea la clave de API de la instancia nueva.
- **Arreglo:** una lista de requisitos de la notebook en la Parte 0.

#### H31 🟡 2.11 no lista todo lo que hay que cargar
- **Dónde:** manual 2.11 l.472-490.
- **Evidencia:** faltan `proveedores`, `recetas_consumo`, `recordatorios_config` (D1) y campos de `consultorios` (`hora_cierre_dia`, `frecuencia_recuento`, `avisos_stock_activos`…, `esquema-base.sql` l.41-56). La hora del cierre del día (E13) está fija en `nodos/7-Stock/Enviar cierre de día/01-schedule-trigger.md` l.21 (`triggerAtHour: 20`).
- **Arreglo:** tabla "pregunta → tabla/archivo" en 2.11.

### 🟢 Menores

- **H32 🟢 Tiempo estimado corto.** Guía Paso 3 l.111-112: "una a dos horas en total"; el cuestionario incluye conteo de insumos (E5-E8). Arreglo: estimar stock aparte.
- **H33 🟢 "Quién: los dentistas."** Guía l.109; precios (C2), promociones (D11) y recordatorios (D1) son del dueño o la administración. Arreglo: quién contesta por bloque.
- **H34 🟢 `aviso_cambios_horas` no se pregunta.** `esquema-base.sql` l.76-79; manual l.569 ("24 si no eligió otra cosa"); 0 apariciones en el cuestionario.
- **H35 🟢 Guía y manual difieren en qué frena el contrato.** Guía l.124-125 ("datos real de pacientes") vs manual l.276-277 ("datos reales de la clínica").
- **H36 🟢 El "Verificar" de 2.7 no se puede cumplir literal.** Manual l.418: "ningún prompt de esta instancia contiene `{{`"; `prompt-cerebro.md` l.1508 lleva una expresión de n8n con `{{ $('Preparar entrada')… }}`. Arreglo: "ningún `{{MAYÚSCULAS}}`".
- **H37 🟢 Aviso obsoleto en 3.1.** Manual l.588: "Hoy `scripts/armar-prompt.py` no reemplaza los nombres "Dentista A-D""; el script sí lo hace (docstring l.11-12).
- **H38 🟢 Regex `[A-D]`.** `armar-prompt.py` l.114: un "Dentista E" (que el manual 3.1 manda usar) no se reemplaza ni se avisa.
- **H39 🟢 Cantidad de credenciales.** Manual l.77 y l.385: "Son las 9"; `config/credenciales-plantilla.json` tiene 11.
- **H40 🟢 Inventario del paquete desactualizado.** Manual 0.3 l.79: "Los 42 de la tabla de `node-list-sistema.md`"; la tabla tiene más filas.
- **H41 🟢 No queda claro qué parte del prompt se pega.** Manual 2.7 l.415 "Pegar el resultado en el `systemMessage`"; `prompt-cerebro.md` tiene ~600 líneas de historial antes de "## Índice" (l.599) y el script arma el archivo entero.
- **H42 🟢 El "Verificar" de DEV supone contactos de prueba ya creados.** Manual 1.13 l.254 (`probar.py paciente "hola"`); antes hace falta `probar.py alta …` y la config, que el manual no menciona.
- **H43 🟢 Ficha de ejemplo con la estructura de la clínica actual.** `config/datos-clinica.example.md` l.18 ("(id 9)") y l.59 (calendario compartido de Dentista A y B).

---

## Dudas (sin confirmar)
- Si `n8n import:workflow` respeta el `active` que escribe el exportador o deja todo apagado.
- Si la ficha local de origen tiene completas "Zona horaria" y "Cuenta de Chatwoot (id)"; si no, el exportador no reemplaza ni la zona ni `/accounts/1/`.
- Si un "hola" de los dentistas mandado antes de 2.11 queda guardado y si la limpieza de 2.12 lo borra.
- Cómo se carga en `clientes.google_calendar_id` un calendario compartido por dos dentistas, y si a la clínica se le pregunta si lo quiere.
- Si "dos consultorios" son sillones o sedes: si son sedes, H22 pasa a impedir.
- Si `nodos/` está atrasado respecto del borrador de obra social sin publicar.

## Conteo
(se completa después del verificador)
