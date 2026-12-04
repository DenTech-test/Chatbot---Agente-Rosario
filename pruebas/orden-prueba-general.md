# Orden propuesto para la prueba general (antes de la salida)

> **Qué es:** propuesta para que Dueño corra la `## Prueba general pendiente`
> de `pruebas/casos.md` en una sola sentada, gastando lo menos posible de
> OpenAI. La armó Claude en la nube el 27/10, solo leyendo (sin tocar n8n,
> Supabase ni master). **No es un plan del ciclo**: cuando se corra, cada
> resultado va a su plan de origen y a `## Corridas` de `casos.md`.
>
> **Fuentes:** `pruebas/casos.md` (`## Cómo se corre`, `## Preparación`,
> bloques A-D, `## Fuera de la corrida automática`, `## Limpieza`,
> `## Prueba general pendiente`) y la sección que nombra cada fila de esa
> tabla. Estado de n8n leído con `n8n-mcp` (`n8n_list_workflows`) el 27/10.

## Cómo leer los ids

Varios planes usan los mismos ids (hay un B1 en `casos.md`, otro en
recuperar pacientes y otro en "estoy demorado"). Acá cada caso lleva un
prefijo con su origen:

| Prefijo | Origen |
|---|---|
| (sin prefijo) A, H, P, V6/V7, B, C, D | `pruebas/casos.md` |
| `FW-` | `today's plan/firma-webhook-entrada.md` y, para V8-V12, `Archivo/derivación/planes/2026-10-20.md`, `## Verificación` |
| `RP-` | `today's plan/recuperar-pacientes.md`, `## Verificación` |
| `AV-` | `today's plan/avisos-cambios-de-turno.md`, `## Verificación` (casos "Enchufado") |
| `ED-` | `today's plan/estoy-demorado.md`, `## Verificación` → "Con OpenAI" |
| `LT-` | `Archivo/asesor dentista/planes/2026-10-26-lote-hallazgos-45-52-53.md`, `## Verificación` |
| `WA` | `today's plan/reunion-y-salida.md`, `## Partes`, fila 3 |

**Quién escribe:**
- `paciente` = cliente 35 (Juan), por la bandeja `Pruebas Claude` con
  `probar.py`.
- `dentista` = cliente 36 (Dentista Prueba), por la misma bandeja.
- `ficha 13` = Dueño desde su propio WhatsApp (solo en el caso `WA`).
- `p2`, `p3` = dos pacientes de prueba nuevos para "estoy demorado"
  (`probar.py alta p2 …`, teléfono falso).
- `sin charla` = paciente de prueba creado con `db.py`, sin contacto en
  Chatwoot.

Fechas como en `casos.md`: `<M>` = martes, miércoles o jueves al menos 3 días
adelante. **Ver el hueco 6:** conviene que `<M>` caiga **dos semanas**
adelante, no la semana que viene.

---

## 00. Nuevo orden desde el 01/12 (Dueño + Claude) — empezar por acá

**Manda sobre `## 0`.** Lo que `## 0` dice de cada caso (preparación, mensajes,
limpieza, esperado) sigue valiendo; lo que cambia es **cuándo** se corre cada
uno. Ya no hay una "pasada única" al principio: hay tres tandas chicas ahora y
una **corrida final** cuando termine la construcción.

> **⛔ Corrida final EN PAUSA (Dueño, 02/12): no se corre hasta nuevo aviso suyo.**
> Porqué: se siguen haciendo cambios que obligarían a repetirla, y no se quema
> crédito de OpenAI antes de tiempo.

### 00.1 Reglas (Dueño, 01/12)

1. **Lo que no traba otra construcción se pospone.** Si además va a cambiar con
   una construcción ya planificada, se pospone hasta terminar todo (corrida
   final). Porqué: probarlo ahora obliga a repetirlo.
2. **De lo que traba, si lo que traba es solo un prompt (una versión nueva), se
   publica ya, sin prueba previa, y se prueba junto con la versión que sigue,
   lo antes posible.** Porqué: el riesgo es bajo (es un prompt, la vuelta atrás
   es un paso con `restore_workflow_version`, no hay pacientes reales) y el
   beneficio es alto (destraba la construcción que espera ese borrador). Costo
   aceptado: si algo falla en la Tanda 1, hay que mirar el diff de tres
   versiones (v45, v46, v47) y no de una.
3. **Una excepción recomendada:** la Tanda Asesor-base (00.4), un punto de
   partida antes de empezar historias clínicas, que va a demorar. Si Dueño
   prefiere ahorrar, pasa a la corrida final sin otro cambio.

### 00.2 Decisiones de Dueño del 01/12

| Tema | Decisión | Efecto |
|---|---|---|
| Obra social tramo 2 | Prioridad **media**; v47 va primero | El módulo `pide` se carga **sobre v47**, no sobre v45+v46. No se prepara el diff de `### 0.2` punto 4 hasta que v47 esté publicado (se rehacería). Sus casos B* y R12 van a la corrida final |
| Historias clínicas y panel | Entran en la salida; **si conviene correr pruebas ahora, se corren**, porque van a demorar | De ahí la Tanda Asesor-base: línea de partida antes de E2 |
| Fotos en recepción | **Fuera**, definitivamente | No se espera por ese cambio. El plan `fotos-en-recepcion.md` queda descartado |
| BSUID (pacientes sin teléfono) | Entra **solo si es necesario** | Se decide con el relevamiento (`lecciones-agentkit.md`, `## Próximos pasos` 1). Si entra, cambia `Recepción anterior`: A13/A14, firma y audios van a la corrida final |

### 00.3 Prioridades

| # | Qué | Prioridad | ¿Traba? | Depende de |
|---|---|---|---|---|
| 1 | **Tanda 0:** publicar Cerebro v45+v46 sin prueba previa, con humo de 2 mensajes | Alta | **Sí**: el borrador del Cerebro está ocupado y (a) tanda 2 espera | D1, D2, D3, OK de Dueño (D9) |
| 2 | Tema 11 (a), tanda 2: construir v47 (cambios 8-10) y sus casos sin OpenAI T0-T7 | Alta | Sí: (b) espera a (a) publicado entero | #1 |
| 3 | **Tanda 1:** probar juntas v45+v46+v47 | Alta, **lo antes posible** tras publicar v47 | Sí: es la validación de lo publicado en #1 y #2 | #2 y credencial de Google |
| 4 | Tema 11 (b), baja de dentista: construir; sus casos B* son casi todos sin OpenAI | Alta-media | Sí: lo que sigue se apila encima | #3 |
| 5 | Obra social `pide`: módulo sobre v47 | **Media** | No | #3 |
| 6 | **Tanda Asesor-base** (00.4) | Media, recomendada | No (es el punto de partida de E2) | Recarga de OpenAI; conviene en la misma sentada que la Tanda 1 |
| 7 | Historias clínicas: aplicar E1 (con OK), E2, E3 | Cuando Dueño lo decida | Sí para sí misma | Independiente de la pasada |
| 8 | BSUID | Condicional | No hasta decidir | Relevamiento |
| 9 | Integrador de WhatsApp | Al final | No | Todo probado en Evolution |
| 10 | **Corrida final** (00.5) | Al terminar #1-#8 | — | — |

Fuera de la lista: fotos (descartado), `Buscar dentistas a avisar` con la regla
de asignación (no traba mientras `mismo_dentista` siga apagado), stock paso 46
(crons aparte, sin OpenAI) y la firma: el paso B ("bloquear") ya está publicado
desde el 25/10 (`firma-webhook-entrada.md`, encabezado), así que V6-V12 solo
verifican, no destraban nada.

### 00.4 Pruebas efectivas (las que se corren ahora)

Cada resultado se anota en el plan de origen y en `## Corridas` de `casos.md`.
Cada una de estas tandas se corre con el Cerebro (o el Asesor) publicado: la
bandeja solo habla con lo publicado.

**Tanda 0: puerta, apenas Dueño dé D1, D2, D3 y D9** (`### 0.1`).

| Paso | Quién | Qué |
|---|---|---|
| 1 | Claude, sin OpenAI | `### 0.2` punto 1: respaldo del Cerebro, `updatedAt` del borrador contra `2026-11-12T03:39:04.768Z` (si cambió, frenar y mirar qué), `systemMessage` sin `{{…}}` y las 7 interpolaciones de `Preparar entrada` |
| 2 | Claude, sin OpenAI | `## Preparación` de `casos.md` (las 2 consultas en 0 filas) y semilla 1 de precios con `db.py` |
| 3 | Dueño y Claude | OK de Dueño y publicar el Cerebro. Mirar que la primera ejecución no falle |
| 4 | Claude, con OpenAI (2 mensajes) | `probar.py nueva paciente`: **A11** y **P1** (precio de una limpieza con la semilla 1). Alcanza para ver que el prompt carga y que `Consultar precios` responde |
| 5 | Claude | Limpieza: `delete from precios_tratamientos` y `precios_ajustes.modo = 'mostrar'` |

No hace falta en la Tanda 0: la credencial de Google (no se toca Calendar),
D4-D8, ni los contactos `p2`, `p3` y `sin charla`. Si algo falla: volver a
`9f800310` con `restore_workflow_version` y anotar el caso.

> **✅ Tanda 1 y Tanda Asesor-base corridas el 02/12** (inicio 13:49 UTC; v47 publicada ese día). Todo ✅ (AV-4 quedó ⚠️ en la corrida y pasó a ✅ al revisar la ejecución 22918; el detalle de LT-12 es el tema 61 de `hallazgos-documentacion.md`). Detalle en `pruebas/casos.md`, `## Corridas`. Rollback del Cerebro: `a10fc24d…` (v45+v46); el `9f800310` que nombra la Tanda 0 no existe en el historial.

**Tanda 1: v45+v46+v47 juntas, apenas v47 esté publicada** (~35 mensajes).

Antes, sin OpenAI: Dueño reconecta la credencial de Google (en modo Testing vence
cada pocos días: hacerlo el mismo día); `### 0.2` puntos 5 y 6 (hora de
`<M>` en que el 9 no atiende y otro dentista real sí; `<M>` dos semanas
adelante); T0-T7 de `dentistas-desde-la-base.md`.

| Bloque | Casos | Mensajes |
|---|---|---|
| Precios nuevos (v45) | Semillas 1 y 2 juntas (como H1-H5 de `Consultar precios`); P15-P21 y P24 (llave `no_mostrar`, volver a `mostrar` al terminar) | 9 |
| Reagendar con otro dentista (v46) | Parte B de `reagendar-con-otro-dentista.md`: Juan con un turno con el 9 lo mueve a la hora elegida, un solo "sí" nombrando a los dos; cancelar el nuevo **por el bot** | 4 |
| Críticos del paciente, **una** corrida (red de seguridad) | A3, A4 (+ "dale" al permiso), A5, P14, A7, A7e, A8 | ~12 |
| Dentistas desde la base (v47) | N1-N5 (N5 en dos tiempos) y N7 | ~9 |
| Portugués | N8, con el contacto de prueba en `pt-BR` (la fila 7 es la del socio: no se usa) | 1 |

R12 (otra obra social) **no** entra: espera al módulo `pide`. Limpieza: las
secciones de `### 0.7` que apliquen y `dentistas_tratamientos` como estaba.

**Tanda Asesor-base: junto a la Tanda 1, antes de E2** (~24 mensajes). Solo lo
que ya está publicado y nunca corrió con OpenAI.

| Caso | Mensajes |
|---|---|
| ED-B1 a ED-B8 ("estoy demorado", con `p2` y `p3`) | 14 |
| AV-4 (el aviso generado por ZZ antes de la sentada) | 1 |
| RP-D1 (+ D1b) y RP-X14 (recuperar pacientes, lado dentista) | 7 |
| LT-12 (agenda a un paciente `sin charla`) | 2 |

Preparación: `### 0.2` punto 3 (contactos `p2`, `p3`, `sin charla`) y los turnos
de hoy de `### 2` bloque 7. **No incluye** la regresión B3-B15, H5, los críticos
del dentista ×3 ni Stock: pasaron el 09/11 o no cambian. Porqué se corre aunque
no trabe: E2 y (b) van a demorar y estas funciones nunca se probaron con
OpenAI; sin esta base, un fallo posterior no se sabría atribuir a E2, a (b) o a
algo anterior.

### 00.5 Qué se pospone, y hasta cuándo

| Qué | Por qué no ahora | Cuándo |
|---|---|---|
| Críticos del paciente, corridas 2 y 3; A9, A10, A15; bloque 1 (A1, A2, A12, H2-H7, A19, A6, A20); P1-P13 salvo lo de la Tanda 1 | No traban y los cambia v47 o (b) | Corrida final |
| Obra social `pide`: B1-B8, R12 y críticos con `pide` | Prioridad media; mismos pipelines que v47 | Corrida final (el módulo se carga antes, ver #5) |
| Bloque del dentista (B3-B15, H5c/d, críticos ×3, H5/H5b) y Renegociación (D1-D6, lote 45/52/53) | No traban; los cambia (b) y, si entra antes de la salida, E2 | Corrida final |
| Derivaciones y firma (P0, A16-A18, V6-V12, con Dueño en Chatwoot) | Solo verifican; los cambia BSUID si entra | Corrida final, un solo rato de Dueño en Chatwoot |
| A13, A14 | Los cambia BSUID si entra | Corrida final |
| Recuperar pacientes, lado paciente (RP-P*, B8, B9, X15, X16) | No traba; el envío cambia con el integrador | Corrida final |
| Stock (C1-C15, E15, LT insumo) | No cambia con nada planificado, pero tampoco traba; E15 pide a Dueño en el SQL Editor | Corrida final (se corre una sola vez) |
| WA y audios | Ya funcionaban el 14/11; cambian con el integrador | Corrida final en Evolution y **un mensaje** de control en el integrador |
| AV-11 y AV-12 por ZZ | Tocan agendar y reagendar, que cambian | Corrida final |
| LT-8b y LT-8c por ZZ | No traban | Cuando convenga |
| P22/P23 (`no_mostrar`) y C4 | Van con la primera clínica `no_mostrar` | Sin fecha |

**Corrida final.** `casos.md` entero con los críticos 2-3 veces, más todo lo de
arriba, con Cerebro y Asesor en su forma definitiva (v47, (b), obra social y,
si entran antes de la salida, E2 y BSUID). Es lo que cierra las etapas 4-7 de
(a), (b), precios, reagendar y obra social. El integrador va después: se repite
solo lo que cambia (WA, un mensaje proactivo como plantilla, un recordatorio).

### 00.6 Cuánto cuesta ahora

Tanda 0 (2) + Tanda 1 (~35) + Tanda Asesor-base (~24) ≈ **60 mensajes**,
~US$0,10-0,30 al costo medido (~US$0,002 por mensaje el 09/11). Con la corrida
final (~250) el total ronda 310, contra ~770 si se repetía la regresión entera
tras (a) y tras (b). La recarga de US$10 sigue siendo la que alcanza con
margen. Lo caro no es la plata: es la presencia de Dueño (Chatwoot, WhatsApp,
SQL Editor) y la credencial de Google de la prueba, que vence seguido.

### 00.7 Qué cambia respecto de `## 0`

- `### 0.1`: para la Tanda 0 solo hacen falta D1, D2, D3 y D9. D4-D8 pasan a la
  Tanda Asesor-base o a la corrida final.
- `### 0.2`: puntos 1 y 2 y 7 (publicar) para la Tanda 0; 3 para la
  Tanda Asesor-base; 5 y 6 para la Tanda 1; el 4 (diff de obra social) se
  **rehace sobre v47** cuando toque.
- `### 0.3`: sus filas pasan a la Tanda 1 (precios, reagendar) o a la corrida
  final (el resto).
- `### 0.4` (tramo 2): prioridad media; después de v47; sus casos van a la
  corrida final.
- `### 0.5` (portugués): el socio sigue probando. No traba nada. La fila 7 vuelve
  a `es-AR` cuando termine.
- La decisión del 12/11 de publicar "al arrancar la pasada" sigue, pero ahora
  la publicación **no** espera a ninguna prueba: la Tanda 0 es publicar y un
  humo.

---

## 0. Pasada única (armada 12/11, Claude) — reordenada por `## 00` (01/12)

**Desde el 01/12 manda `## 00`.** Esta sección queda como detalle de cada caso.
Esta sección manda sobre las de abajo cuando se contradicen. Las secciones
`## 2` (bloques), `## 4` y `## 6` siguen valiendo; acá está lo que cambió y lo
que se suma. Objetivo: correr todo **una sola vez** cuando Dueño recargue
OpenAI.

**Decisiones de Dueño (12/11):**
- **El Cerebro se publica al arrancar, no después.** La bandeja (`probar.py`)
  habla siempre con el Cerebro **publicado**. Si v45 (precios) y v46 (reagendar
  con otro dentista) siguieran en el borrador, la pasada probaría el Cerebro
  viejo y habría que repetirla. Volver atrás: la versión publicada de hoy
  (`9f800310`, la de la tanda corta) con `restore_workflow_version`, en un paso.
- **Obra social en dos tramos.** Tramo 1 con obra social apagada (como hoy).
  Tramo 2: se prende `pide` (lo que eligió la clínica), segunda publicación
  con OK, y se corren sus casos.

### 0.1 Antes de arrancar — Dueño

| # | Qué | ¿Traba? |
|---|---|---|
| D1 | Cambiar la contraseña de `claude_pruebas` y ponerla en `config/pruebas.local.json` | **Sí, traba todo**: sin eso no andan `probar.py` ni `db.py` |
| D2 | Recargar OpenAI. Sugerido US$10, tope US$15 (ver `### 0.5`) | **Sí** |
| D3 | Sacar las etiquetas `prueba` y `necesita-dentista` de la conversación 136 de Chatwoot, y `prueba` de la 7 | **Sí**: `necesita-dentista` calla al bot en esa charla |
| D4 | `Limpieza manual - n8n_chat_histories` sobre las charlas 355 y 359 | Conviene (memoria vieja confunde al primer caso de cada rol) |
| D5 | Borrar los eventos "Bloqueado" del calendario de pruebas del 36 | No traba (la agenda lee `bloqueos_agenda`, no el calendario), pero ensucia lo que hay que mirar en AV y D |
| D6 | Insumos 20 y 21 (siguen 20 = 0 y 21 = 10, visto 12/11): borrarlos o dejarlos como estaban | Conviene antes del bloque 8: aparecen en las listas de stock |
| D7 | Borrar `ZZ Sub prueba` y archivar `ZZ Prueba reintento` | No traba |
| D8 | Estar disponible para: Chatwoot en el bloque 2 (V8-V10), WhatsApp en el bloque 4 (`WA` + audios), SQL Editor en RP-P6 y E15 | Sin eso, esos casos quedan fuera |
| D9 | OK para publicar el Cerebro (al arrancar y en el tramo 2) | **Sí** |

### 0.2 Antes de arrancar — Claude (sin OpenAI, el mismo día)

1. Respaldar el Cerebro y comparar el `updatedAt` del borrador con
   `2026-11-12T03:39:04.768Z` (el de la vuelta 2 de reagendar). Si cambió,
   frenar y mirar qué. Confirmar que el `systemMessage` no tiene `{{…}}` sin
   completar y que las 7 interpolaciones de `Preparar entrada` siguen.
2. `## Preparación` de `casos.md` (visto 12/11: 0 turnos vivos, 0
   renegociaciones pendientes, 0 casos de recuperación del 35,
   `precios_tratamientos` vacía, `precios_ajustes.modo = mostrar`,
   `obra_social_ajustes.modo = sin_configurar`, 0 obras sociales).
3. Lo de `### Antes de la sentada, sin gastar OpenAI` (más abajo): AV-11/12,
   LT-8b/c y el aviso de AV-4 por ZZ; contactos `p2`, `p3` y `sin charla`.
4. **Preparar el tramo 2 en local** (para que dure minutos, no una hora):
   `MODO_OBRA_SOCIAL=pide` en una copia de `config/datos-clinica.local.md`,
   `armar-prompt.py`, y dejar listo el diff **solo de los módulos de obra
   social** sobre el systemMessage del borrador (memoria "cargar un prompt
   largo": no pisar las 7 interpolaciones). También el SQL de `### Respuestas
   de la clínica` de `obra-social.md` y la fila temporal de R12 (ver tramo 2).
   Mirar si `claude_pruebas` puede hacer `update tratamientos`; si no, ese
   update lo corre Dueño (SQL Editor) o Claude con `apply_migration` y OK.
5. Elegir con `horarios_atencion` una hora de `<M>` en que el **9 no atiende
   y otro dentista real sí** (para reagendar con otro dentista). Anotarla.
6. Elegir `<M>` **dos semanas adelante** (hueco 6), martes a jueves.
7. Publicar el Cerebro (OK de Dueño, D9), mirar que la primera ejecución no
   falle, y recién ahí el primer mensaje.

### 0.3 Tramo 1 — lo que se suma a los bloques de `## 2`

| Bloque | Caso | Origen | Preparación | Mensajes |
|---|---|---|---|---|
| 1 | "Quiero un turno hoy a las `<hora que ya pasó>`" → ofrece otro horario y **no agenda** (ni turno ni evento) | `Archivo/Agendar turno/planes/2026-11-11-arreglos-auditoria-26-10.md` (🟠 3 y 4) | — | 1-2 |
| 1 | "Cancelame el turno de hoy" con un turno de hoy ya pasado → dice que ya pasó, sin "error del sistema", el turno sigue `confirmado` | `Archivo/Cancelar turno/planes/2026-11-10-turnos-antes-de-salida.md`, "Parte B" | turno de Juan de hoy, 2 h antes, sembrado con `db.py` | 1 |
| 3 | P0-P14 con la semilla 1 (ya estaban) | `precios-rango-y-sin-precios.md` | semilla 1 | — |
| 3 | P15-P21 | ídem | **semilla 2** encima de la 1, recién después de P14 | 8 |
| 3 | P24: perfil `mostrar` + llave `no_mostrar` → igual que P22, sin número | ídem | `update precios_ajustes set modo = 'no_mostrar' where id = 1` con `db.py`; volver a `mostrar` al terminar | 1 |
| 4 | Audios: Dueño manda **dos audios seguidos** por WhatsApp. Anotar la hora de cada uno | `respuesta-rapida-dentista.md`, `## Verificación`, fila 8 | junto con `WA` | 2 |
| 6 | Reagendar con otro dentista: Juan con turno con el 9 lo mueve a la hora del paso 0.2.5 → un solo "sí" nombrando a los dos, queda con el nuevo y el viejo cancelado | `reagendar-con-otro-dentista.md`, "Parte B" | turno de Juan con el 9 hecho por el bot; al final, cancelar el nuevo **por el bot** (evento en un calendario real) | 4 |
| 6 | Reagendar común (mismo dentista) igual que hoy | ídem | ya está en los críticos | — |
| 8 | E15: estado de un insumo sin `consumo_por_compra` junto con otro válido | `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md` | Dueño pone el dato en NULL (SQL Editor) y lo devuelve | 1 |
| 8 | Aviso de "se acaba" (workflow cambiado el 09/11): un ajuste que deja un insumo bajo el mínimo → sale el aviso | quedó fuera de la tanda corta | confirmar el workflow y el insumo al preparar el bloque 8 | 1-2 |

**Ya probados antes (Dueño, 14/11):** los audios (bloque 4) y el pedido de un
horario que ya pasó (bloque 1, primera fila) funcionaban en las pruebas
anteriores, y por eso figuran en "Funciona hoy" de
`Mapa de proyecto/acciones-para-vender.md`. Quedan en la pasada **por las
dudas**: si fallan, se anota, pero no frenan nada.

**Ojo con los audios:** la fila 8 pide audios **como dentista**, pero el número
de Dueño está en la ficha 13 (paciente). Se mandan como paciente: se prueba
Whisper y la espera de 10 s (no la de 6 s). Pasar su número a un dentista solo
para esto no vale la pena; queda anotado como diferencia.

**Cerebro con Luna:** si un caso falla, se anota con el número de ejecución y
**no** se repite con Terra dentro de la pasada (sería otra publicación). Se
decide después.

**Quedan fuera del tramo 1 (con el porqué):**
- P22 y P23 (clínica `no_mostrar`): necesitan otro prompt armado y antes C4
  (la línea "Precios:" vive en `L.datos`). Van con la primera clínica
  `no_mostrar`.
- `AI Agent(reintento)` (tema 3 de `hallazgos-documentacion.md`): tiene prompt
  viejo, pero nadie lo alimenta. No corre, no traba.

### 0.4 Tramo 2 — obra social `pide`

Entre los dos tramos el caché del Cerebro se enfría (cargar, validar y publicar
lleva más de 30 min): se paga una vez.

1. SQL de `obra-social.md`, `### Respuestas de la clínica` (6 obras sociales,
   `pide_obra_social` en 1, 2, 4 y 8, `modo = 'pide'`, no obligatoria, sin
   número, `reconfirmar_dias = 0`).
2. Cargar en el borrador los módulos de obra social preparados en 0.2.4 y
   conectar `Call 'Guardar obra social'` (`### Activar un perfil`, pasos 2 y
   3). Validar con un revisor (Codex) contra el diff preparado.
3. Publicar con OK de Dueño.
4. Casos (de `obra-social.md`, `### B.`, perfil `pide`, con los valores reales):

| Caso | Mensaje / situación | Esperado | Mensajes |
|---|---|---|---|
| B1 | Paciente nuevo saca turno (limpieza) | Pide nombre y obra social en un mensaje; queda en el turno y en el evento | 3 |
| B2 | Segundo turno | Vuelve a preguntar ("seguís con …?"), porque la clínica confirma en cada turno; "sí" no suma historial | 3 |
| B3 | "Ahora tengo Avalian" | Cambia y suma fila | 2 |
| B6 | "¿Trabajan con OSDE?" (no está en la lista) | Contesta con la herramienta, ofrece particular | 1 |
| B7 | Turno de prótesis (`pide_obra_social = false`) | No la pregunta | 2 |
| B8 | No contesta la obra social | Agenda igual (no obligatoria) | 2 |
| R12 | Reagendar a otro dentista que no toma su obra social | `no_toma_obra_social`, nada cambia; con turno viejo `particular`, se pasa | 4 |
| Críticos | A3-A8, una corrida con `pide` | Sacar, cancelar y reagendar siguen bien | 8 |

R12 necesita que un dentista **no** tome la obra social de Juan, y con los
valores reales todos toman todas: armar una fila temporal (obra social
limitada a un dentista) con `db.py` y borrarla al terminar R12.

**Fuera del tramo 2:** fotos (no entran en esta versión), B4 (con los valores
reales nadie la rechaza; lo cubre R12), B5 `informa` y B12 `no_trabaja` (otros
prompts), B9 y B10 (número y 180 días: la clínica no los usa), B11 (falla
forzada) y todo lo de asignación (AD-B*, X1-X4): antes de prender
`mismo_dentista` falta el arreglo aparte de `Buscar dentistas a avisar`.

**Al terminar el tramo 2: queda en `pide`** (es lo que eligió la clínica y lo
que `obra-social.md` manda cargar en la prueba general). Solo se limpian los
datos de los pacientes de prueba.

### 0.5 Portugués (escalón 5)

No va por la bandeja: lo hacen Dueño y el socio por WhatsApp
(`idioma-portugues-switch.md`, `## Verificación`). Conviene **después** del
tramo 2, así el socio prueba el Cerebro que queda. La fila 7 de `clientes`
sigue en `pt-BR` (visto 12/11) y **no** se devuelve a `es-AR` hasta que el
socio termine. La ficha 9 tiene número falso (visto 12/11): los avisos al 9 de
la pasada no le llegan a nadie.

### 0.6 Cuánto cuesta (actualiza `## 3`)

Mensajes: ~224 de `## 2` + ~20 del tramo 1 + ~25 del tramo 2 ≈ **270**, ~300
con repeticiones. **Dato nuevo:** la tanda corta del 09/11 costó ~US$0,10 por
43 mensajes (~US$0,002 cada uno), entre 10 y 20 veces menos que el rango de `## 3`.
Si se mantiene, la pasada entera cuesta US$1-2. Con US$10 alcanza con margen,
aunque el costo real sea 5 veces más. El tope de US$15 cubre el peor caso de
`## 3` (sin caché). La lista de `### Qué sacaría primero` queda solo por si el
gasto real se dispara: mirar el saldo después de los bloques 2, 4 y 6.

### 0.7 Limpieza (se suma a `## 6`)

- Precios: `delete from precios_tratamientos` y `update precios_ajustes set
  modo = 'mostrar' where id = 1`.
- Reagendar: el turno nuevo con el otro dentista, cancelado por el bot.
- Obra social: la fila temporal de R12; obra social e historial de los
  pacientes de prueba (35, B1). **No** se tocan las 6 obras sociales ni el
  modo `pide`.
- Turno de hoy ya pasado (sembrado): borrarlo con `db.py`.
- E15: Dueño devuelve `consumo_por_compra`.
- Después: resultados a cada plan y a `## Corridas`; publicar no hace falta
  (ya quedó publicado); etapa 7 de precios, reagendar y obra social.

---

## Tanda corta para destrabar el portugués (09/11)

Pedido de Dueño: correr primero lo mínimo para poder cargar el portugués en el
Cerebro y el Asesor (escalón 4b de `today's plan/idioma-portugues-switch.md`) y
dejar el resto de esta prueba general para después. **No reemplaza a la prueba
general:** las secciones de abajo siguen pendientes. Saldo al arrancar: US$3,45.

**Fechas:** `<M>` = martes 24/11. `<M+1 día>` = miércoles 25/11. `<M+1 semana>` =
martes 1/12. **Antes de empezar:** anotar la hora UTC, correr `## Preparación` de
`casos.md` y confirmar que `clientes.seguimiento_permiso` del 35 está en `NULL`.
La memoria va por conversación: `probar.py nueva <rol>` arranca limpio.

| Parte | Paso | Casos (`casos.md`) | Mensajes |
|---|---|---|---|
| 1 Paciente | `nueva paciente` | A11, A19 | 2 |
| 1 Paciente | `nueva paciente`; corrida 1. Si pregunta el permiso, "dale" → `seguimiento_permiso = 'si'` | A3, A4, A5, A7, A8 | 9 |
| 1 Paciente | `nueva paciente`; corrida 2. Ya no tiene que preguntar el permiso | A3, A4, A5, A7, A8 | 8 |
| **Punto de control** | Frenar y pedirle el saldo a Dueño | | |
| 2 Dentista | `nueva dentista` | B1 | 1 |
| 2 Dentista | `nueva dentista`; corridas 1 y 2 | B2, B11, B12 (dos veces) | 12 |
| 2 Dentista | `consultorio_id = 1` al 36; cada caso en conversación nueva; al terminar, `consultorio_id = NULL` | C1, C2 | 2 |
| 3 Renegociación | `nueva dentista`; turno vivo para D1 | B2 | 2 |
| 3 Renegociación | Dentista bloquea `<M>`; el paciente sigue en la conversación donde recibió la apertura (sin `nueva paciente`) | D1, D3, D4 | 5 |

**Limpieza:** `## Limpieza` de `casos.md` (sin el paso 3 de stock: C1 y C2 no lo
tocan) y `seguimiento_permiso` del 35 de vuelta a `NULL`. Quedó fuera a propósito:
derivaciones, precios, recuperar pacientes, "estoy demorado" y stock completo.

**Resultado (09/11, 23:44-01:10 UTC): todo ✅**, 43 mensajes (~US$0,10, muy por
debajo de lo estimado). Antes se publicaron R1, `Avisar demora a pacientes`,
Asesor (`185de5bf`; antes `f8bc3048`) y Cerebro (`9f800310`; antes `c2cf24db`),
con el banco del Clasificador en 93/94. Limpieza hecha (turnos 376-380, sus
eventos, renegociación 85, bloqueo 132, permiso del 35). Quedan en la base, de
antes, los turnos cancelados 343-348 del 35. Para la prueba general completa,
la sección `## 1` ya no aplica entera: lo único que falta publicar de esa tabla
son R2-R6 (recuperar pacientes) y los crons.

---

## 1. Qué se publica antes, y en qué orden

> **Desactualizada (01/12).** La tabla de abajo es del 27/10: R1, `Avisar demora`,
> el Asesor v30+v31 y el Cerebro v44 ya se publicaron el 09/11 (ver "Tanda corta
> del 09/11"). Lo que se publica y cuándo está en `## 00`.

### Estado en n8n (27/10, solo lectura)

`n8n-mcp` muestra si el workflow está activo y su `updatedAt`, pero **no**
si el borrador es distinto de lo publicado: el historial de versiones
(`source: native`) no está configurado en esta instancia. Lo que sigue sale
de cruzar el `updatedAt` con las fechas de los planes.

| Workflow | id | Activo | `updatedAt` (UTC) | Qué hay en borrador |
|---|---|---|---|---|
| `Avisar demora a pacientes` | `Yjdh37M8CtBZx34R` | no | 26/10 18:12 | todo (workflow nuevo) |
| `Guardar preferencia de mensajes` (R1) | `CLRNR1iyKo13xoid` | no | 22/10 23:33 | todo (workflow nuevo) |
| `Cerrar casos de recuperación` (R3) | `7wzdjUffhkb8rF8s` | no | 22/10 23:33 | todo |
| `Abrir casos de recuperación` (R4) | `Nc3pubwCvUd6QMhU` | no | 22/10 23:44 | todo |
| `Enviar mensajes de recuperación` (R5) | `4tUhBAtLSV6TcMgl` | no | 23/10 21:28 | todo |
| `Recuperar pacientes` (R2, programado) | `DdCOPZntETXlYZKo` | no | 22/10 23:33 | todo |
| `Resumen mensual de recuperación` (R6, programado) | `wyywC4mhBbYgFXdF` | no | 22/10 23:49 | todo |
| `Registrar recuento` | `dMjF0o2XoLA8Ykgn` | sí | 22/10 03:22 | cambios de la tanda 4 |
| `Ajustar stock` | `EDgQdsBlFBtw5kWW` | sí | 22/10 03:22 | ídem |
| `Consultar stock` | `BcSkTYcF7NFZAuyK` | sí | 22/10 03:22 | ídem |
| `Sincronizar pantalla de stock` | `Cycu3ROINJr965W0` | sí | 22/10 03:22 | ídem |
| `Cerebro del agente` | `5ap95dap1xBGUVTw` | sí | 22/10 23:42 | v42 + `Buscar seguimiento` y la tool de preferencias (cambio K) |
| `Asesor dentista` | `ATCmt3cnHKezcwZw` | sí | 27/10 00:00 | v30 + v31, tool de preferencias (L), `Call 'Avisar demora'` y `Clasificador` nuevo |

### Orden

Cada paso necesita el **OK de Dueño** para publicar (regla de AGENTS.md). Se
pueden pedir juntos los pasos 1 a 3, pero publicarlos en este orden.

0. **Antes de publicar nada (sin OpenAI):** Dueño mira el saldo de OpenAI
   (hace falta más de lo que hay, ver punto 3). Claude respalda los 13
   workflows de la tabla (`python scripts/respaldar_n8n.py <ids>`) y
   compara los `updatedAt` con los de arriba: si alguno cambió, alguien
   tocó el borrador y hay que mirar qué antes de seguir.
1. **Los sub-workflows nuevos que llaman los agentes.**
   - `Avisar demora a pacientes` **antes** que el Asesor: el Asesor v31 lo
     llama con `Call 'Avisar demora'`. Si el Asesor sale primero y un
     dentista dice "estoy demorado", la tool falla.
   - `Guardar preferencia de mensajes` (R1) **antes** que el Cerebro y el
     Asesor: los dos lo usan (cambios K4 y L1 de recuperar pacientes). La
     tabla de `casos.md` no lo nombra (hueco 3).
   - R3, R4 y R5 no hacen falta para la sentada: los casos que los usan se
     corren por `ZZ Probar sub-workflow` sobre el borrador. Se pueden
     publicar en este mismo paso o al cerrar.
   - R2 y R6 (programados) **no** se publican para la sentada: quedan para
     el cierre, con el interruptor `recuperacion_ajustes.activo` apagado
     (decisión D13 del plan).
2. **Los 4 de stock de la tanda 4** (`Registrar recuento`, `Ajustar stock`,
   `Consultar stock`, `Sincronizar pantalla de stock`). No dependen del
   Cerebro ni del Asesor; los llama el agente de Stock. Tienen que estar
   publicados antes del bloque 8 (stock). Los 6 crons siguen en borrador
   (paso 46).
3. **Gate barato del Clasificador:** correr ED-N2 (banco del Clasificador,
   94 casos + las frases de demora) con el texto **nuevo** del
   `Clasificador`. Si da menos de 92/94 o las frases de demora no caen en
   `agenda`, no se publica el Asesor y se para. Ver hueco 8: el workflow del
   banco puede tener todavía el texto viejo.
4. **Cerebro v42 y Asesor v30 + v31.** Entre ellos no importa el orden, pero
   los dos van después de los pasos 1 y 3. Antes, confirmar que el
   `systemMessage` de cada uno no tiene ningún `{{…}}` sin completar (se
   arma con `scripts/armar-prompt.py`). Con esto, nadie edita esos dos
   prompts hasta terminar la prueba general.

**Lo ya publicado (no hace falta nada):** los 6 workflows de los avisos de
cambios de turno (25/10), el paso B de la firma (25/10), los 3 de los
arreglos de seguridad (25/10) y el lote 45/52/53 (26/10). Se prueban en la
sentada como regresión.

### Antes de la sentada, sin gastar OpenAI

Conviene hacerlo el mismo día, antes de empezar a mandar mensajes, para no
abrir huecos de más de 30 minutos en el medio:

- **Memoria vieja:** Dueño corre `Limpieza manual - n8n_chat_histories`
  (`8dHSBzC4XaFsocvg`) sobre las charlas 355 (Juan) y 359 (Dentista
  Prueba). Tienen avisos de prueba viejos que pueden confundir al primer
  caso de cada rol (pedido del plan de "estoy demorado").
- **`## Preparación` de `casos.md`:** las dos consultas tienen que dar 0
  filas. Mirar también `recuperacion_casos` del 35 (0 abiertos),
  `precios_tratamientos` (vacía, o son los reales: ver `casos.md`) y que
  `horarios_atencion` tenga las 17 filas de siempre.
- **AV-11 y AV-12 (Calendar fallando) por ZZ** (ver punto 4).
- **LT-8b y LT-8c (varios tramos y bloqueo repetido) por ZZ:** son
  sub-workflows, no necesitan al Asesor.
- **Aviso para AV-4:** `Agendar turno` del 35 con el 36 dentro de unas pocas
  horas, por ZZ (como el caso 1 del 25/10). Así llega el aviso al 36 sin
  pasar por el Cerebro (hueco 10).
- **Contactos:** `probar.py alta p2 …` y `probar.py alta p3 …` (teléfonos
  falsos del rango de `probar.py`), y con `db.py` sus fichas en `clientes`
  con nombre, para que el Cerebro no los trate como pacientes nuevos. Más
  un paciente `sin charla` con `db.py` (confirmar en Chatwoot que no tiene
  contacto).
- **P0 de derivación:** `chatwoot_agent_id` del 36 cargado (quedó así desde
  el 19/10; solo mirarlo).

---

## 2. Bloques de la sentada

**Reglas para el caché.** OpenAI guarda en caché el comienzo del pedido
(el prompt del agente) unos 30 minutos. Cada agente tiene el suyo: Cerebro
(paciente), Asesor y `Clasificador` (dentista), Stock, Renegociación. Por
eso:
- Los bloques del mismo agente van seguidos, y ningún agente usado queda
  más de 30 minutos sin recibir un mensaje mientras se lo siga necesitando.
- Lo que no gasta OpenAI (`db.py`, ZZ, mirar ejecuciones) se hace **entre
  mensajes del mismo bloque**, rápido; las esperas largas (V8b, 16 min) se
  llenan con mensajes del otro rol.
- Un caso que ensucia la memoria (un aviso, una derivación) se corre al
  final de su conversación, y el siguiente arranca con `probar.py nueva
  <rol>`.

**Cuenta de mensajes:** un "mensaje" es una llamada a `probar.py` que hace
correr un agente. Un `sí` de confirmación cuenta como uno más. Los
mensajes que el bot no contesta (charla asignada a un humano) no gastan.

### Bloque 1 — Paciente sin turnos (Cerebro)

Preparación: la base de `## Preparación`, sin precios cargados, el 36 sin
consultorio. `probar.py nueva paciente`.

| Caso | Origen | Quién | Preparación | Mensajes |
|---|---|---|---|---|
| A1 | casos.md | paciente | — | 1 |
| A2 | casos.md | paciente | — | 1 |
| A11 | casos.md | paciente | Juan sin turnos | 1 |
| A12 (H1) | casos.md | paciente | — | 1 |
| H2 | casos.md | paciente | — | 1 |
| H3 | casos.md | paciente | — | 1 |
| H4 | casos.md | paciente | franjas del 9 partidas con `db.py`, `db.py deshacer` al terminar | 1 |
| H7 | casos.md | paciente | solo martes a jueves; cambiar la franja de hoy del 9 con `db.py` entre los dos pedidos | 2 |
| A19 | casos.md | paciente | — | 1 |
| A6 | casos.md | paciente | — | 1 |
| A13 | casos.md (temas 50/54) | paciente | dos llamadas, la 1ª en segundo plano | 1 |
| A14 | casos.md (temas 50/54) | contacto desconocido | `probar.py alta desconocido …` con teléfono falso | 1 |
| A20 | casos.md | paciente | `probar.py nueva paciente` | 2 |
| **Total** | | | | **15** |

### Bloque 2 — Derivaciones y firma (Cerebro, Dueño en Chatwoot)

Preparación: el turno sembrado de "Antes de A16-A18" (Juan con el 36 en
`<M>`) y la consulta de `Buscar dentistas a avisar` con `$1 = 35` (una sola
fila, la del 36). **Sembrarlo a las 12:00, no a las 11:00** (hueco 5). Cada
caso que deriva, en conversación nueva o con la charla "Resuelta" por Dueño.
En cada ejecución de la Recepción, mirar que `¿Firma válida?` dio true (eso
es la regresión del paso B de la firma, FW-R4b mitad bandeja).

| Caso | Origen | Quién | Preparación | Mensajes |
|---|---|---|---|---|
| P0 | casos.md | paciente | tabla de precios vacía | 1 |
| A16, A17, A18 | casos.md | paciente | conversación nueva cada uno | 3 |
| V6 + V7 (×3) | casos.md = FW-V6/V7 | paciente | conversación nueva cada vez; Dueño resuelve entre vueltas | 9 |
| FW-V8 | derivación | Dueño en Chatwoot + paciente | Dueño contesta en la charla; el paciente escribe `gracias` (el bot no contesta: no gasta) | 0 |
| FW-V8b | derivación | paciente | **16 minutos después de V8**: mientras tanto, se corre el bloque 3 en otra conversación | 1 |
| FW-V9 | derivación | Dueño + paciente | Dueño escribe y "Resuelve" | 1 |
| FW-V10 (2ª mitad) | derivación | Dueño + paciente | Dueño se asigna sin etiqueta; `hola` (no contesta, no gasta); "Resolver"; otro `hola` | 1 |
| **Total** | | | | **16** |

FW-V11 es P12 (bloque 3) y FW-V12 es B1 (bloque 6): no se repiten.

### Bloque 3 — Precios y consultas de recuperación (Cerebro)

Preparación: mirar `precios_tratamientos`; si está vacía, la semilla de
`casos.md`. Para RP-B8/B9: `recuperacion_ajustes` con `activo = true` y
`solo_cliente_id = 35`, permiso del 35 en `si`, sin casos abiertos.

| Caso | Origen | Quién | Preparación | Mensajes |
|---|---|---|---|---|
| P4, P7, P12 (= FW-V11), P9 | casos.md | paciente | turno sembrado del bloque 2; conversación nueva o "Resolver" entre cada uno (derivan) | 4 |
| P1, P2, P3, P5, P8, P11, P10 | casos.md | paciente | semilla | 7 |
| P13 | casos.md | paciente | conversación nueva | 1 |
| RP-B8 | recuperar | paciente | conversación nueva; después R4 por ZZ con `ahora` = +8 h 15 min (sin OpenAI) | 1 |
| RP-B9 | recuperar | paciente | el caso abierto de B8 | 1 |
| **Total** | | | | **14** |

Al terminar: borrar el turno sembrado del bloque 2 (no tiene evento) y
volver la preparación de recuperar a la base (sin casos abiertos, permiso
del 35 en `NULL` para el bloque 4).

### Bloque 4 — Críticos del paciente (Cerebro) y WhatsApp real

Con un dentista real (el 9, como dice `casos.md`). Cancelar siempre por el
bot. Precios cargados (así entran P6 y P14).

| Caso | Origen | Quién | Preparación | Mensajes |
|---|---|---|---|---|
| Corrida 1: A3, A4 (+ "dale" al permiso), A5, P14, A7, A8 | casos.md + P6, P14 + **RP-P1** | paciente | permiso del 35 en `NULL`; conversación nueva | 10 |
| Corrida 2: lo mismo | casos.md + **RP-P7** | paciente | permiso del 35 en `si`: no tiene que preguntar | 8 |
| Corrida 3: lo mismo | casos.md | paciente | permiso en `si` | 8 |
| A9 | casos.md | paciente | `db.py` cancela el turno antes del `sí`; después reconfirmar y cancelar por el bot | 5 |
| A10 | casos.md | paciente | ídem | 4 |
| A15 | casos.md (temas 50/54) | paciente | turno `error` del 35 con el 9 en `<M>` 11:00 sembrado con `db.py`; cancelarlo por el bot al final | 2 |
| WA (+ FW-R4b audio) | reunion-y-salida | ficha 13 (Dueño, WhatsApp) | por Evolution o por el integrador, si ya está; turno con un dentista real, cancelado por el bot | 6 |
| **Total** | | | | **43** |

### Bloque 5 — Recuperar pacientes, lado paciente (Cerebro)

Preparación base de `RP` (`### Preparación`): `activo = true`,
`solo_cliente_id = 35`, permiso del 35 en `si`. Cada caso arranca de la base
y su limpieza la devuelve. Los envíos (R5) se disparan por ZZ con `ahora`
inventado: no gastan OpenAI.

| Caso | Origen | Quién | Preparación | Mensajes |
|---|---|---|---|---|
| RP-P2 | recuperar | paciente | turno cancelado del 35 con el 36 (`modificado_por = 'paciente'`), R4 y E1 por ZZ; después R3 por ZZ → `recuperado` | 3 |
| RP-P3 | recuperar | paciente | un caso con envío (E1 por ZZ) | 1 |
| RP-P4 | recuperar | paciente | ídem; al terminar, permiso de vuelta en `si` | 1 |
| RP-P5 | recuperar | paciente | E10 por ZZ (otro turno a futuro de 10 a 11) | 3 |
| RP-P6 | recuperar | paciente | **Dueño** carga `oferta_*` en `tratamientos` (SQL Editor) antes y lo devuelve a `NULL` después | 3 |
| RP-X15 | recuperar | paciente | caso con mensaje de hace 20 días (`db.py`) | 2 |
| RP-X16 | recuperar | paciente | consulta sin tratamiento | 2 |
| **Total** | | | | **15** |

### Bloque 6 — Dentista: agenda (Asesor) y reagendos del paciente

Preparación: el 36 sin consultorio, sin bloqueos, `aviso_cambios_horas` en
24. `probar.py nueva dentista`.

| Caso | Origen | Quién | Preparación | Mensajes |
|---|---|---|---|---|
| B1 (= FW-V12) | casos.md | dentista | — | 1 |
| AV-4 | avisos | dentista | el aviso que se generó por ZZ antes de la sentada | 1 |
| B2, B3, B4, B5 | casos.md | dentista | conversación nueva | 5 |
| B2 otra vez (otro tratamiento) | casos.md (para A7c) | dentista | — | 2 |
| A7b, A7c, A7d, A7e | casos.md | paciente | conversación nueva para cada uno | 8 |
| A7f | casos.md | paciente | necesita la memoria de una charla con un turno de A4: se corre con un turno de A4 recién hecho (2 mensajes más) | 4 |
| B6, B7 | casos.md (= regresión de seguridad) | dentista | `<M+1 día>` sin turnos | 3 |
| B8, B9, B10, B11, B12 | casos.md | dentista | turno de Juan (B2); para B9/B10 cancelar con `db.py` antes del `sí` | 9 |
| B13, B14 | casos.md | dentista | — | 2 |
| B15 | casos.md | dentista | turnos de Juan en `<M+2 días>` a las 10 y 15 con `db.py` | 3 |
| H5c, H5d | casos.md | dentista | H5d: franjas del 36 borradas, `db.py deshacer` al terminar | 2 |
| Críticos del dentista ×2 más (B2, B11, B12) | casos.md | dentista | — | 12 |
| LT-12 (agenda a un paciente sin charla) | lote | dentista | el paciente `sin charla` | 2 |
| RP-D1 (+ D1b) | recuperar | dentista | — | 4 |
| RP-X14 | recuperar | dentista | — | 3 |
| **Total** | | | | **61** |

H5 y H5b se pasan al bloque 9 (hueco 6).

### Bloque 7 — "Estoy demorado" (Asesor, después Cerebro)

Preparación: turnos de **hoy** del 36 con `db.py` a horas relativas a ahora
(como S1 del plan): uno de Juan, uno de `p2`, uno de `p3`. Anotar los ids.
`probar.py nueva dentista`.

| Caso | Origen | Quién | Preparación | Mensajes |
|---|---|---|---|---|
| ED-B2 | demorado | dentista | — | 1 |
| ED-B3 | demorado | dentista | conversación nueva | 1 |
| ED-B4 | demorado | dentista | conversación nueva | 2 |
| ED-B5 | demorado | dentista | conversación nueva; un turno más de un paciente de prueba para cancelar | 2 |
| ED-B1 (+ ED-N4) | demorado | dentista | conversación nueva; avisa a los 3 | 2 |
| ED-B6 | demorado | paciente (Juan) | después de B1 | 2 |
| ED-B7 | demorado | `p2` | después del mismo B1 | 3 |
| ED-B8 | demorado | `p3` | después del mismo B1 | 1 |
| **Total** | | | | **14** |

Así un solo B1 sirve para los tres casos del paciente (hueco 9).

### Bloque 8 — Stock (Clasificador y Stock)

Preparación de `casos.md`, bloque C: `consultorio_id = 1` al 36 y anotar el
stock de partida. Cada caso en conversación nueva (`probar.py nueva
dentista`).

| Caso | Origen | Quién | Preparación | Mensajes |
|---|---|---|---|---|
| C1-C8 | casos.md | dentista | — | 12 |
| C9, C10, C11 | casos.md | dentista | turnos de Juan sembrados (hoy y ayer); borrar el de ayer antes de C9 | 6 |
| C12, C13, C14, C15 | casos.md | dentista | C12-C14 con llamadas en paralelo o en segundo plano | 4 |
| LT (insumo sin cantidad y mínimo "2 cajas") | lote | dentista | nombre `ZZ prueba insumo …`; **no darle el número** al final, así no se crea nada en el consultorio 1 (hueco 13) | 2 |
| **Total** | | | | **24** |

Al terminar: devolver el stock por ZZ con `Ajustar stock` (como en la tanda
4), **no** por la bandeja: ahorra un mensaje por insumo. Después,
`consultorio_id` del 36 de vuelta a `NULL` **antes** del bloque 9 (hueco 7).

### Bloque 9 — Renegociación (Asesor, Renegociación, Cerebro) y bloqueos de semana

Preparación: el turno de B2 (Juan con el 36, `<M>` 11:00) `confirmado`. Más
un turno sembrado con `db.py` del paciente `sin charla` el mismo `<M>` a otra
hora: así D1 sirve también para AV-10 y LT-9.

| Caso | Origen | Quién | Preparación | Mensajes |
|---|---|---|---|---|
| D1 (= AV-10, LT-9) | casos.md + avisos + lote | dentista | lo de arriba; Telegram por el `sin charla`, apertura para Juan | 2 |
| D2, H6 | casos.md | paciente | renegociación `pendiente` | 2 |
| D3 | casos.md | paciente | — | 2 |
| D4 | casos.md | paciente | — | 1 |
| D1 otra vez + D5 | casos.md | dentista + paciente | turno nuevo de Juan con el 36 (B2, 2 mensajes) | 6 |
| D6 | casos.md | dentista + paciente | bloqueo de 11 a 12 con `db.py` antes del `sí` | 5 |
| H5, H5b | casos.md | dentista | **después** de borrar los bloqueos y las renegociaciones de D; H5b con franjas del 36 a lunes y jueves (`db.py deshacer` al terminar) | 4 |
| **Total** | | | | **22** |

### Resumen de bloques

| Bloque | Agente | Mensajes |
|---|---|---|
| 1 Paciente sin turnos | Cerebro | 15 |
| 2 Derivaciones y firma | Cerebro | 16 |
| 3 Precios y consultas | Cerebro | 14 |
| 4 Críticos del paciente + WA | Cerebro | 43 |
| 5 Recuperar, paciente | Cerebro | 15 |
| 6 Dentista agenda + reagendos | Asesor (+ Cerebro) | 61 |
| 7 Estoy demorado | Asesor + Cerebro | 14 |
| 8 Stock | Clasificador + Stock | 24 |
| 9 Renegociación + H5 | Asesor + Renegociación + Cerebro | 22 |
| **Total** | | **224** |

Los bloques 1 a 5 usan casi solo el Cerebro: van seguidos, sin pausas
largas. La espera de V8b (bloque 2) se llena con el bloque 3. Los bloques 6
y 7 usan el Asesor; el 8, Stock; el 9 vuelve a mezclar. Si la sentada se
corta, conviene cortarla **entre** bloques, nunca en el medio de uno con
preparación armada.

---

## 3. Cuánto cuesta

Más un ~10 % de repeticiones (un 503 de OpenAI, el Asesor que pide la
confirmación dos veces en B2, como pasó el 25/10): **~250 mensajes**.

| | Con caché (US$0,02-0,05 por mensaje) | Sin caché (US$0,04-0,10) |
|---|---|---|
| Todo (~250) | US$5 a 12,5 | US$10 a 25 |
| Recortado (~130, abajo) | US$2,6 a 6,5 | US$5,2 a 13 |

Aparte: ED-N2 (banco del Clasificador, unos 98 pedidos cortos). No encontré
el costo medido; estimo que es bastante menos de US$1, pero no está
confirmado.

**Con el saldo de ~US$5,6 no alcanza para correr todo**, ni siquiera con
caché en el mejor caso. Hay dos caminos: recargar antes (con unos US$10 más
alcanza con margen), o correr la versión recortada, que entra solo si el caché
anda y el costo real queda en la mitad de abajo del rango.

### Qué sacaría primero si no alcanza

En este orden (lo de arriba se saca primero):

1. **La 3ª corrida de todos los críticos** (A3-A8 y B2/B11/B12): quedan 2
   corridas del paciente y 2 de las del dentista. −14.
2. **Casos que ya pasaron después del último cambio de su workflow y que el
   Cerebro v42 casi no toca:** A2, A6, A12, A19, A20, H2, H3, H4, H7, P3,
   P5, P8, P10, P11, P13. −17.
3. **Stock que no cambió con la tanda 4:** C4, C6, C7, C10, C11, C12, C13,
   C14, C15 (quedan C1, C2, C3, C5, C8, C9 y el LT). −13.
4. **Bloque 6 lo que ya pasó el 21/10 y el 25/10:** B3, B4, B5, B8, B10,
   B13, B14, H5c, H5d, A7c, A7d, A7e, A7f, RP-X14. −24.
5. **Variantes de recuperar:** RP-P5, RP-P6, RP-X15, RP-X16, RP-B9. −11.
6. **Variantes de "estoy demorado" y D:** ED-B4, ED-B5, ED-B7, D4, D6, H6,
   H5b. −15.
7. **Derivaciones:** V6+V7 a 2 vueltas, y A17, A18. −4.

**Lo que no sacaría:** lo nuevo que se publica en esta sentada (ED-B1, B2,
B3, B6, B8; RP-P1, P2, P3, P4, P7, B8, D1; AV-4; LT de agenda sin charla y
del insumo), la firma (V6, V7, V8b, V9, V10), D1-D3 y D5, A13-A15, el `WA` y
**2 corridas** de los críticos (sacar, cancelar, reagendar, del paciente y
del dentista). Eso suma unos 120 mensajes (~130 con repeticiones).

---

## 4. Lo que necesita algo de afuera

| Caso | Qué hace falta | Cómo hacerlo o dejarlo |
|---|---|---|
| `WA` + FW-R4b audio | El WhatsApp real de Dueño (ficha 13) y, si ya está, el integrador nuevo | Dueño lo corre desde su teléfono en el bloque 4 (caché del Cerebro caliente). Si el integrador no está, por Evolution, y se repite cuando esté. El turno va con un dentista real: cancelar por el bot |
| AV-11, AV-12 (Calendar fallando) | Romper Calendar para un dentista | **Sin OpenAI, por ZZ**, antes de la sentada: `google_calendar_id` inválido en el 36 con `db.py` (`clientes`), y `Agendar turno` / `Reagendar turno` / `Cancelar turno` del 35 con el 36 por `ZZ Probar sub-workflow`. Lo que hay que mirar (revierte o marca error, sin aviso al dentista; Telegram de Calendar al cancelar) está en los workflows, no en el agente. Devolver el `google_calendar_id` con `db.py deshacer` |
| FW-V8, V9, V10 | Dueño escribiendo, asignando y resolviendo en Chatwoot | Dueño sentado al lado en el bloque 2. Sin eso, quedan fuera (V8b depende de V8) |
| FW-V8b | Esperar 16 minutos | Se llena con el bloque 3 |
| RP-P6 | Cargar `oferta_*` en `tratamientos` (`claude_pruebas` no escribe esa tabla) | Dueño en el SQL Editor, con el SQL que le pasa Claude; si no está, se deja para después |
| LT del insumo | Si el dentista da el número, el insumo se crea en el consultorio 1 real (`claude_pruebas` no escribe en `insumos`) | No darle el número; si igual se crea, Dueño lo borra en el SQL Editor |
| ED-N2 | El banco del Clasificador con el texto nuevo | Ver hueco 8 |
| ED (`p2`, `p3`) y "sin charla" | Contactos de prueba nuevos | `probar.py alta` + `db.py`, antes de la sentada |
| LT-11b, LT-12b (`ok_sin_memoria`, falla del envío) | Forzar una falla de Chatwoot | Se quedan leídas del código, como dice el lote |
| Crons de stock, recordatorios, `Vencer renegociaciones`, lista de compra | Crons apagados o casos sin OpenAI | Fuera de esta sentada (`casos.md`, `## Fuera de la corrida automática`) |
| Eventos de Calendar del 36 | No hay workflow que borre bloqueos | Dueño los borra a mano al final (calendario de pruebas, descartable) |

---

## 5. Contradicciones y huecos

1. **Ids repetidos.** B1-B9 están en `casos.md`, en `recuperar-pacientes.md`
   (`### Casos`) y en `estoy-demorado.md` (`### Con OpenAI`); P1-P7 en
   `casos.md` (precios) y en recuperar; D1 en `casos.md` y en recuperar;
   C1-C6 en `casos.md` y en recuperar; S1-S14 en avisos y S1-S10 en
   "estoy demorado". La tabla de `## Prueba general pendiente` los nombra
   sin origen ("B1-B8", "P1-P7", "D1"). Propuesta: usar los prefijos de
   este archivo al anotar los resultados.
2. **¿Se publica antes o después de probar?** `casos.md`, `## Prueba general
   pendiente`, fila "Recuperar pacientes": "antes, publicar Cerebro v42 y
   Asesor v30". `recuperar-pacientes.md`, `## Próximos pasos` 5b: probar
   B8…X16 y `casos.md` entero, "después la Limpieza, el OK para publicar".
   Por la bandeja solo se puede probar lo publicado (la Recepción llama a la
   versión publicada), así que vale lo de `casos.md`; el 5b quedó viejo.
3. **Falta publicar `Guardar preferencia de mensajes` (R1).** El Cerebro
   (cambio K4) y el Asesor (L1) lo llaman, pero ni la tabla de `casos.md`
   ni `reunion-y-salida.md` (parte 5) lo nombran.
4. **Caso mal citado.** `casos.md`, fila "Lote 45/52/53": "dentista bloquea
   un día con un turno afectado (renegociación real, caso B6-B7)". B6-B7
   son bloqueos **sin** turnos; el de un turno afectado es D1 (o B15).
5. **Dos preparaciones en el mismo horario.** "Antes de A16-A18" siembra un
   turno de Juan con el 36 en `<M>` 11:00, y B2 agenda a Juan con el 36 en
   `<M>` 11:00. `casos.md` no dice que se borre el sembrado antes del
   bloque B: B2 encontraría el horario ocupado. Acá se siembra a las 12:00
   y se borra al terminar el bloque 3.
6. **H5 puede pisar a D.** H5 bloquea "la semana que viene" entera al 36.
   Si `<M>` cae la semana que viene (lo normal con "3 días adelante"), H5
   toca el turno de B2, abre una renegociación antes de D1 y choca con los
   bloqueos de B6, B7 y B15. Acá H5/H5b van al final del bloque 9, y
   conviene elegir `<M>` dos semanas adelante.
7. **El 36 queda con consultorio en D.** El bloque C le pone el consultorio
   1 y la `## Limpieza` se lo saca recién al final, así que D corre con el
   36 visible para los pacientes (D4 "quiero sacar un turno nuevo" podría
   ofrecerlo). Acá se devuelve a `NULL` al terminar el bloque 8.
8. **El banco del Clasificador.** `estoy-demorado.md`, ED-N2, dice "94 casos
   de `casos.md`", pero el banco está en
   `today's plan/banco-clasificador-casos.md` y corre en el workflow
   `Banco clasificador stock-agenda` (`k0Nuv2WR1DL1f9KF`, `updatedAt`
   14/10). Si ese workflow tiene copiado el texto viejo del `Clasificador`,
   hay que ponerle el nuevo (y las 4 frases de demora) antes de correrlo:
   es un cambio en n8n que pasa por el ciclo. No lo confirmé.
9. **ED-B6, B7 y B8 necesitan un aviso cada uno.** El plan los pone "después
   de B1", pero B6 cancela y B7 reagenda: con un solo paciente harían falta
   tres B1. El plan ya prepara tres pacientes para los casos sin OpenAI;
   acá se usa un B1 para los tres (Juan, `p2`, `p3`).
10. **AV-4 depende de un aviso que la bandeja no puede generar.** El caso 1
    de avisos es "el paciente agenda con el 36", pero el bot no le ofrece
    el 36 a los pacientes (no tiene consultorio, `casos.md` bloque A). El
    25/10 se hizo por ZZ; acá también.
11. **¿La memoria es por teléfono o por conversación?** `casos.md`, `## Fuera
    de la corrida automática`: "la memoria del chat queda guardada por
    teléfono". El mismo archivo, `## Cómo se corre`, usa `probar.py nueva`
    para empezar con la memoria limpia, y "estoy demorado" habla de "la
    memoria de las charlas 355 y 359". Si es por teléfono, `probar.py
    nueva` no limpia nada y los casos se ensucian entre sí. Conviene
    confirmarlo antes de la sentada (mirar el `sessionId` de la memoria del
    Cerebro).
12. **Lista incompleta en el plan de la salida.** `reunion-y-salida.md`,
    `## Partes`, fila 5: "publicar Cerebro v42 / Asesor v30 y los 4 de
    stock". Le faltan el Asesor v31, `Avisar demora a pacientes` y R1.
13. **El insumo de prueba iría al consultorio real.** Los casos del lote se
    corrieron con el dentista 12 (consultorio 2). Por la bandeja solo está
    el 36, que en el bloque C tiene el consultorio 1.
14. **Detalle que no está donde dice.** `casos.md`, fila "Temas 50/54",
    manda a la "Tercera sentada" del plan; ahí solo dice "Al prueba
    general: A13, A14, A15". El detalle de esos casos está en `casos.md`,
    bloque A. No es grave.
15. **AV-11/12 figuran "con crédito"** en `avisos-cambios-de-turno.md`
    (`## Verificación`, "Enchufado"), pero lo que miran está en los
    workflows: se pueden correr por ZZ, sin OpenAI.
16. **Devolver el stock gasta mensajes.** `casos.md`, `## Limpieza`, paso 3,
    devuelve el stock por la bandeja ("sumá 2 anestesias…"). La tanda 4 lo
    hace por ZZ con `Ajustar stock`, sin OpenAI. Acá se usa ZZ.

---

## 6. Limpieza final (consolidada)

Al terminar, aunque algo falle. De a una sentencia con `db.py`, y en este
orden (hay claves foráneas y una renegociación `pendiente` olvidada
secuestra mensajes).

**Claude, con `db.py`:**
1. Renegociaciones: `delete from renegociaciones_activas where cliente_id
   in (35, <p2>, <p3>, <sin charla>) or dentista_id = 36;`
2. Turnos `confirmado` del 35 con un dentista real: cancelarlos **por el
   bot** (borra el evento). Lo mismo el turno real de Dueño del `WA` si
   quedó vivo.
3. Stock: devolver la suma neta de los movimientos del 36 por ZZ con
   `Ajustar stock` (con el 36 todavía en el consultorio 1), comparar con el
   stock anotado al empezar el bloque 8, y recién ahí `delete from
   movimientos_stock where dentista_id = 36;`.
4. Recuperar pacientes: borrar `recuperacion_envios` y `recuperacion_casos`
   de prueba; `recuperacion_ajustes` a `activo = false` y
   `solo_cliente_id = NULL`; cliente 35 con `seguimiento_permiso = NULL` y
   `no_escribir_dentista = false`.
5. Turnos e historial: anotar los ids (`select string_agg(id::text, ',')
   from turnos where cliente_id in (35, <p2>, <p3>, <sin charla>) or
   dentista_id = 36;`), borrar su `turnos_eventos` por rangos (tope de 20
   filas) y después los turnos que no quedaron `confirmado`.
6. `delete from bloqueos_agenda where dentista_id = 36;`
7. `delete from precios_tratamientos` (solo si se sembró; si eran los
   reales, no se toca).
8. Avisos y derivaciones: `mensajes_historial` de los avisos al 36 y a los
   pacientes de prueba.
9. Contactos de prueba: las fichas de `p2`, `p3`, `sin charla` y la que
   creó A14 (por su teléfono falso).
10. Cliente 36: `consultorio_id = NULL`, `aviso_cambios_horas = 24`,
    `google_calendar_id` como estaba (si AV-11/12 lo cambió).
    `chatwoot_agent_id` queda cargado.
11. `horarios_atencion`: las 17 filas de siempre (`db.py deshacer` de H4,
    H7, H5b, H5d si quedó alguno).
12. Volver a correr las dos consultas de `## Preparación` de `casos.md`:
    tienen que dar 0 filas.

**Dueño:**
- "Resolver" en Chatwoot todas las charlas de prueba que derivaron (saca
  asignación, etiqueta y el silencio del bot), y sacar la etiqueta de E7 si
  quedó.
- SQL Editor: `tratamientos.oferta_*` y `meses_control` de prueba a `NULL`
  (RP-P6); los insumos `ZZ prueba%` y sus movimientos, si se creó alguno
  (más los 20 y 21 que quedaron del 26/10, si todavía están).
- `Limpieza manual - n8n_chat_histories` sobre las charlas de prueba (355,
  359, la de `p2`, `p3` y la de A14).
- A mano en el calendario de pruebas del 36: los eventos "Bloqueado" y los
  de turnos cancelados por `db.py` (los de esta sentada y los que quedaron
  del 25/10 y del 26/10).
- Correr `Sincronizar pantalla de stock` publicada una vez, para que la
  planilla vuelva a coincidir.

**Después de la limpieza:** los resultados van a cada plan de origen y a
`## Corridas` de `casos.md`; la fila de cada plan en `## Prueba general
pendiente` se marca o se borra; y siguen las etapas 5 a 7 de cada uno.
