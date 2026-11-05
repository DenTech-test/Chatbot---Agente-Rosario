> **Tamaño:** cambio de forma de trabajo; no toca n8n, prompts ni la base · **Hace:** Claude Opus, con Dueño · **Etapa actual:** cerrado y archivado (05/11)
> - [x] 1 Plan (decisiones del 05/11, escritas el 05/11)
> - [x] 2 Inventario de cada entrada, sin editar (`## Inventario`) · [~] 3 Revisión de Dueño (05/11: pidió terminar el cambio sin revisar fila por fila; el texto viejo queda entero en el archivo)
> - [x] 4 Diseño (decisiones 7 y 8) · [x] 5 Cambios (05/11)

# Cambio del handoff

## Contexto
`pickup/handoff/latest.md` tiene 552 líneas contra un tope de ~150 y su título
todavía dice "estado al 2026-10-20". El tope ya se recortó una vez a mano (de
1.542 a ~170 líneas, 09/10) y volvió a crecer: cada conversación suma su bloque
y nada controla el tope. Todo lo que tiene se relee al arrancar una sesión, y
mezcla pendientes vivos con historia, así que cuesta ver qué falta de verdad.

Dueño decidió el cambio el 05/11. Este plan reemplaza el bloque que lo describía
en el handoff.

## Alcance
**Incluido:**
- `pickup/handoff/latest.md` y `pickup/handoff/archivo/`.
- Pasar a su plan lo que hoy esté escrito solo en el handoff.
- Lo que describe o depende del sistema viejo: sección "Pickup/Handoff" y filas
  del mapa en `AGENTS.md`, mods `cerrar-sesion` (`/cerrar`), `retomar-handoff`
  (`/seguir`) y `candado-sesiones` (los tres nombran el handoff en su código, en
  `~/.claude/mods/`), `guia-mods.md`, y la memoria
  `feedback_handoff_apunta_al_plan`.

**Fuera de este plan:**
- Resolver los pendientes del handoff: acá solo se ordenan.
- Rediseñar el ciclo de trabajo.

## Decisiones (con el porqué)

### 1. Un solo `latest.md` con pendientes en una o dos líneas
Cada pendiente dice qué falta y dónde está el detalle, nada más.

**Por qué**: es lo que se relee en cada sesión; con pendientes cortos se ve de
un vistazo qué falta y cuesta menos contexto.

### 2. La historia va por día a `pickup/handoff/archivo/`
Lo hecho no se queda en `latest.md`.

**Por qué**: la historia casi nunca hace falta para seguir, pero tiene que poder
encontrarse.

### 3. Tope real en `/cerrar`
El tope sigue en 150 líneas y deja de ser solo una regla escrita. `/cerrar` muestra
el conteo y pide recontar después de editar; el pre-commit rechaza un commit con
`latest.md` por encima del tope.

**Por qué**: la regla escrita ya falló dos veces (1.542 líneas el 08/10, 551 el
05/11). `/cerrar` cuenta antes de que se edite el handoff, así que solo no alcanza; el
pre-commit mira lo que realmente se commitea y vale también para Codex o una sesión que
no use `/cerrar`.

### 4. No un handoff por día
Se descartó esa alternativa.

**Por qué** (de la charla con Dueño en la que se decidió el cambio; confirmado el 05/11):
1. No achica lo que pesa: los pendientes pasan al día siguiente, así que cada archivo
   nuevo nace con todos los del anterior.
2. Se pueden perder cosas: copiar pendientes todos los días es la forma más fácil de
   que uno se pierda o cambie sin que nadie lo note.
3. Varias sesiones y fechas: una sesión que cruza la medianoche no sabe en qué archivo
   escribir, y después de un día sin trabajo hay que buscar cuál fue el último.
4. Hay que tocar más piezas: `/seguir` y `/cerrar` tienen la ruta de `latest.md` fija
   en su código, y `AGENTS.md` la nombra varias veces.
5. El registro por día ya existe: `pickup/handoff/archivo/` y los commits.

La idea del log diario se conserva con la decisión 2: lo terminado va a `archivo/` por
día, sin copiar pendientes.

### 5. Lo que esté solo en el handoff pasa primero a su plan
Ninguna entrada se recorta hasta que su detalle esté en un plan.

**Por qué**: el recorte no tiene que perder información.

### 6. Orden: inventario → revisión de Dueño → diseño → cambios
Nada se edita en el handoff hasta la etapa 5.

**Por qué**: la revisión de Dueño decide qué sale del handoff; recortar antes
puede borrar algo que sigue vivo.

### 7. Formato de `latest.md`
Secciones: "Sigue", "Abierto, con plan", "Prueba general", "De Dueño" y "Para más
adelante". Lo hecho va a `pickup/handoff/archivo/AAAA-MM-DD.md`.

**Por qué**: "Sigue" contesta por dónde arrancar, y separar lo de Dueño evita que se
pierda entre el trabajo técnico. `/seguir` trae los próximos pasos de los primeros 8
planes que nombra el handoff, así que el orden decide qué entra.

### 8. Un pendiente sin plan puede quedar como línea suelta
Si entra en dos líneas (ej. "borrar tal workflow"), no hace falta plan. Si no entra, el
detalle va primero a un plan.

**Por qué**: crear un plan para una tarea de un minuto es más costo que beneficio, y
la regla igual impide que el handoff vuelva a guardar detalle.

## Inventario (05/11, para que Dueño lo corrija)
Sobre `latest.md` tal como está en el commit `3a2b9a4`; `L` es la línea donde
arranca cada entrada. Nada se editó todavía.

- **Destino:** **Pendiente** = queda en `latest.md`, en una o dos líneas ·
  **Historia** = va al archivo · **Regla** = va a `AGENTS.md`, `casos.md` o memoria.
- **"Solo acá"** = no lo encontré fuera del handoff, buscando en `today's plan/` y
  `pruebas/`; hay que pasarlo a un plan antes de recortar.

### Entradas con un tema
| # | L | Entrada | Estado real | Dónde está el detalle | Destino |
|---|---|---|---|---|---|
| 1 | 13 | Clave de OpenAI nueva | Hecho | Commit `534e7ed` | Historia |
| 2 | 16 | Tanda 4 de stock | Falta el mensaje real, trabado por Evolution | `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`, paso 7 | Pendiente |
| 3 | 32 | Cambio del handoff | En curso | Este plan | Pendiente |
| 4 | 40 | Tanda 1 de turnos | Publicada; falta la etapa 7 | `turnos-antes-de-salida.md`, `## Próximos pasos` | Pendiente |
| 5 | 51 | Triage de pendientes | Tanda 1 y 3 hechas; faltan 2, 4 y 5 | `triage-pendientes-2026-10-29.md`, `## 5` | Pendiente |
| 6 | 64 | Obra social, ronda 1 | Publicada; falta la parte B | `obra-social.md`, `## Próximos pasos` paso 4. **Su encabezado sigue diciendo "Nada publicado"** | Pendiente + corregir encabezado |
| 7 | 77 | Reagendar con otro dentista | Falta tu OK al encargo; espera el 🟠 4 | `reagendar-con-otro-dentista.md` | Pendiente |
| 8 | 84 | Historia de obra social | Superada; la pregunta de tu nombre completo en el prompt sigue sin respuesta | `obra-social.md`, nota en el encargo | Historia + pregunta como Pendiente |
| 9 | 100 | Idea del aviso al sillón | Idea, sin trabajo. La aclaración para el cuestionario está **solo acá** | `futuras mejoras/derivacion-a-dentistas.md` | Historia; aclaración a `cuestionario-clinica.md` |
| 10 | 112 | BSUID (pacientes sin teléfono) | Abierto; falta la versión de Chatwoot, de tu lado | `lecciones-agentkit.md`, `## Próximos pasos` ítem 1 | Pendiente |
| 11 | 124 | Mod 11 `/pasar` | Falta la prueba real y tu confirmación del uso del 29/10 | `plan-mods.md`, `### Mod 11` | Pendiente |
| 12 | 133 | Banco de modelos (Luna) | Decidido; sale con la prueba general | `casos.md`, fila "Cerebro con gpt-6-luna" | Historia |
| 13 | 142 | Las rutinas gastan el plan | Falta que borres las 3 rutinas. **El crédito de US$94 vence hoy, 05/11** | `auditoria-nocturna.md`, `## Etapa 2`, escalón 6 | Pendiente (borrar rutinas); lo demás, Historia |
| 14 | 150 | 🟠 3 y 4 de la auditoría | El plan dice sin probar ni publicar. **Ver dudas, punto 1** | `arreglos-auditoria-26-10.md` | Pendiente |
| 15 | 162 | 🟠 2, fotos | Falta tu OK | `fotos-en-recepcion.md` | Pendiente |
| 16 | 172 | 🟠 6, lista de compra | Falta la etapa 5 | `lista-de-compra-marca-tarde.md` | Pendiente |
| 17 | 184 | Reunión del 28/10 y parte 8 | Reunión pasada. Queda: revisar el documento y el integrador | `reunion-y-salida.md`, `## Partes`; `integrador-whatsapp.md` | Historia; lo que queda, Pendiente |
| 18 | 201 | "Con qué dentista" (`asignar-dentista`) | Sin construir según su encabezado; el plan dice que va con obra social. **Ver dudas, punto 2** | `asignar-dentista.md` | Pendiente |
| 19 | 230 | Orden del 26/10 | Todo ✅. De las 3 limpiezas tuyas: insumos 20-21 **solo acá** (ver dudas, punto 3) | `casos.md` (charla 355); `orden-prueba-general.md` (eventos) | Historia + 1 Pendiente |
| 20 | 245 | Crédito de OpenAI | Saldo viejo. La regla "con menos de US$1,5 no arrancar" está **solo acá** | No hay | Regla, a `casos.md` |
| 21 | 252 | Prueba general al final | Vigente | `casos.md`, `## Prueba general pendiente` | Pendiente (una sola línea que junte a las demás) |
| 22 | 257 | Telegram y reservas por web | Telegram sin decidir; web decidido que no | `futuras mejoras/telegram-para-dentistas.md` | Historia (es para más adelante) |
| 23 | 264 | Recuperar pacientes | Falta la parte con crédito | `recuperar-pacientes.md`; `casos.md` | Cubierto por la línea 21 |
| 24 | 289 | Pendientes sin fecha | Recarga y tope: en planes. Etiquetas de la conversación 136: **solo acá**. **"Tema 45 abierto" está mal: se cerró el 26/10** | `reduccion-tokens-openai.md`, escalón 0 | Pendiente; sacar el 45 |
| 25 | 297 | Tema 22, actualizar clínicas | En espera de DEV | `actualizar-clinicas.md` | Cubierto por la 28 |
| 26 | 307 | Tema 19, lista para vender | Falta tu revisión y pasarla al socio | `ideas-de-reuniones.md`, paso 5 | Pendiente |
| 27 | 314 | Tema 11, dentista nuevo | Faltan tus decisiones | `ideas-de-reuniones.md`, paso 6 | Pendiente |
| 28 | 323 | DEV + ensayo | En pausa hasta 1-2 semanas antes de la salida | `armar-dev-y-ensayo.md`, paso 3. **Ver dudas, punto 4** | Pendiente |
| 29 | 343 | Temas 50 y 54 | Cerrados y archivados | `Archivo/Agendar turno/planes/2026-10-25-respuesta-y-horario.md` | Historia |
| 30 | 351 | Avisos, firma paso B, arreglos de seguridad | Publicados; falta la prueba general | Sus planes; `casos.md` | Historia |
| 31 | 364 | Firma del webhook | Igual que la 30 | `firma-webhook-entrada.md` | Historia |
| 32 | 383 | Seguridad, etapa A | Te falta: export de Bitwarden, logs de sidekiq, 4b y 4c | `defensa-de-seguridad.md`, "Próximos pasos de la etapa A" | Pendiente |
| 33 | 404 | Ideas de reuniones y avisos | Hecho; el plan sigue siendo el índice | `ideas-de-reuniones.md` | Historia |
| 34 | 466 | Guía de instalación | Faltan piezas 0.x y correr el esquema en vacío. Los planes del cuestionario, cerrados | `manual-instalacion.md`, `## Parte 0` | Pendiente |
| 35 | 492 | Decisiones vigentes del 06/10 | Vigentes | Memoria y `plan-verificar-grounding.md` | Regla |
| 36 | 526 | Datos de prueba | Vigentes, referencia. Parte **solo acá**: en qué ficha está tu número, el turno 114, cómo volver atrás | `casos.md` (contactos, parcial) | Regla, a `casos.md` |
| 37 | 542 | Cómo se mantiene el archivo | Se reemplaza con este cambio | `AGENTS.md` | Regla |
| 38 | 549 | Varias conversaciones en paralelo | Vigente, y es una de las causas del crecimiento | No hay | Regla (se rediseña en la etapa 4) |

### Listas con varios temas
| # | L | Entrada | Estado real | Dónde está el detalle | Destino |
|---|---|---|---|---|---|
| 39 | 425 | "No atiendo ese día", tanda 4 de crons, Guía "Captain" | Hechos | Planes archivados | Historia |
| 40 | 431 | 2ª clínica (15, 32, 14), tema 38, pospuestos | Abiertos, para más adelante. El 14 ya se cerró | `hallazgos-documentacion.md`; `triage-pendientes-2026-10-29.md`, tanda 4 | Cubierto por la 5 |
| 41 | 436 | Caso 8 de los audios | Abierto | `respuesta-rapida-dentista.md`, `## Verificación` | Pendiente |
| 42 | 437 | Auditoría en la nube, plan B si OpenAI falla | Abiertos | `auditoria-nocturna.md`; `pase-a-produccion.md`, decisión 8 | Pendiente |
| 43 | 444 | ⚠️ Contraseña de `claude_pruebas` | Abierto, se filtró dos veces | `reunion-y-salida.md`, fila 6; memoria | Pendiente |
| 44 | 450 | Mods de Claude Code | Sale en el uso diario | `plan-mods.md`, paso 15 | Pendiente |
| 45 | 501 | Caso 8 (fila de la tabla) | Repite la 41 | — | Se saca |
| 46 | 502 | Banco del Asesor; escalón 6 | Abiertos | `modelo-por-agente.md`; `reduccion-tokens-openai.md` | Pendiente |
| 47 | 504 | Pase a producción, trámites | Abierto | `pase-a-produccion.md`, `## Próximos pasos` | Pendiente |
| 48 | 505 | Mensaje a dentistas del 26/09 | Superado, no se manda | — | Se saca |
| 49 | 506 | Stock: "paso 42 sin diseñar" | Texto viejo: 42/43 se cerraron el 15/10. Falta ver si el retest sigue | `control-de-stock.md` | Se saca o se corrige |
| 50 | 507-510 | Skills, portugués, costo por clínica, Plan Omega | Abiertos, sin apuro | Cada plan | Pendiente (una línea cada uno) |
| 51 | 511 | Plan de seguridad entero | Repite la 32 | `defensa-de-seguridad.md` | Se junta con la 32 |
| 52 | 513 | Clave de API de n8n nueva | Abierto, **solo acá** | No hay | Pendiente |
| 53 | 513 | Disco del VPS; re-clonar y cargar `SUPABASE_PROJECT_REF` en la nube | Abiertos, **solo acá** | No hay | Pendiente |
| 54 | 513 | Mail a n8n, `ZZ Sub prueba`, RLS, OAuth | Abiertos | `manual-instalacion.md`; `pruebas-automaticas.md`; `futuras mejoras/` | Pendiente |
| 55 | 519 | "Decidir el push a GitHub" | Texto viejo: se hizo el 26/10 (parte 1 de la reunión) | `reunion-y-salida.md` | Se saca |
| 56 | 484 | Archivar `ZZ Prueba reintento`; red del VPS (tema 55) | Abiertos | Plan archivado de reintentos; `hallazgos-documentacion.md` | Pendiente |

### Nuevos, que todavía no están en el handoff
| # | Entrada | Dónde está el detalle | Destino |
|---|---|---|---|
| 57 | Reconectar Evolution (se cayó el 05/11; antes, el 26/10) y mandar el mensaje real | Fila 2 | Pendiente |
| 58 | Mandar los textos a Twilio y 360dialog | `integrador-whatsapp.md`, `## Mensajes para pedir las confirmaciones` | Pendiente |

### Dudas que salieron del inventario
1. **🟠 4 puede estar publicado sin probar.** `arreglos-auditoria-26-10.md` dejó su
   cambio en el borrador de `Agendar turno` el 28/10 y no registra prueba ni
   publicación. El 03/11 se publicó ese mismo workflow con la ronda 1 de obra social
   y `obra-social.md` no menciona el 🟠 4. Si el borrador de la ronda se armó encima,
   se publicó también. Es una deducción de los planes: falta compararlo en n8n
   (versiones `88cfcdce` y `1a17130e`).
2. **`asignar-dentista.md`:** su encabezado dice sin construir y `obra-social.md`
   lleva el estado de la tanda. Falta confirmar qué parte quedó hecha.
3. **Insumos 20-21:** el handoff te pide una limpieza manual, pero
   `lista-de-compra-marca-tarde.md` dice que quedaron "como estaban". Falta ver si
   sigue haciendo falta.
4. **Número de migración:** `armar-dev-y-ensayo.md` esperaba que la de recuperar
   pacientes saliera como `0002`, pero ese número lo tomó obra social el 29/10.
   Afecta a V6 del ensayo.

### Lo que no se revisó
- De cada plan se leyó el encabezado, el inicio de `## Próximos pasos` y los
  encabezados que nombra el handoff, no el plan entero. "Solo acá" sale de buscar
  palabras clave: puede estar escrito con otras.

## Próximos pasos
1. ✅ (05/11) Inventario.
2. ✅ (05/11) Formato, archivo por día y tope. `/seguir` y el candado no necesitaron
   cambios: `/seguir` lee el archivo entero y el candado solo mira su frase de arranque.
3. ✅ (05/11) Lo que estaba solo en el handoff pasó a `casos.md` y a los planes;
   `latest.md`, `AGENTS.md`, `/cerrar`, pre-commit y memoria actualizados.
4. ✅ (05/11) `/seguir`, decisión 4 con su porqué y `/cerrar` en uso real. Archivado en
   `Archivo/forma de trabajo/planes/` (carpeta que ya existía, en vez de crear
   `Archivo/handoff/`). Texto original: archivar este plan en
   `Archivo/handoff/planes/2026-11-05-cambio-handoff.md` (crea la carpeta; sumarla al
   mapa si hace falta) y sacar la línea 1 de "Sigue".

## Verificación
- ✅ Cada entrada del handoff viejo tiene su fila en el inventario y un destino.
- ✅ 43 punteros de `latest.md` revisados con un script: archivos y encabezados existen.
- ✅ `latest.md` tiene 107 líneas. Con el handoff viejo (551) la cuenta del pre-commit
  daría rechazo; el hook entero recién corre en el primer commit.
- ✅ Tests: `cerrar-sesion` 8 de 8, `retomar-handoff` 4 de 4.
- ✅ (05/11) `/seguir` en una prueba real: después de reiniciar Claude Code trajo el
  handoff entero y los próximos pasos de los 8 planes (~4,1 mil tokens).
- ✅ (05/11) Una sesión nueva encuentra el plan correcto: con lo que pasó `/seguir`,
  la recomendación apuntó a los planes y secciones correctos.
- ✅ (05/11) `/cerrar` en una prueba real: listó el único archivo de la conversación,
  separó los de otras sesiones (ninguno) y mostró el conteo (107 de 150). El pre-commit
  corrió en el commit de cierre.
