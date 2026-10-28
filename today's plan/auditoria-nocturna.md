# Auditoría nocturna de n8n (lunes, miércoles y viernes, 3:00)

## Contexto

Al documentar los flujos (lotes L1–L11 y las dos auditorías de Opus) salieron
22 fallas reales en flujos que nadie estaba tocando, por ejemplo:
- el "error del sistema" cuando el turno no existe (tema 1);
- el cruce por consultorio que se perdió en Reagendar (tema 20);
- un nombre de nodo equivocado en `Enviar recuento` (tema 21).

Salieron por **leer cada nodo de verdad** con tres miradas:
1. ¿qué pasa en el caso raro (0 filas, fallo)?;
2. comparar flujos parecidos entre sí;
3. comparar lo que dicen los planes con lo que está armado.

Desde el 2026-10-02 Claude edita n8n directo y el pase a producción es ~15/10:
el riesgo de romper algo sin darse cuenta sube.

**Objetivo**: repetir esa lectura **sola, de madrugada**, en la laptop de
Dueño (queda prendida esas noches), con dos lectores de empresas distintas
(Opus y Codex) que se equivocan en cosas distintas. A la mañana: un reporte
en el repo + un aviso por Telegram, y se arranca a arreglar por el primero.

## Alcance

**Incluido**:
- Foto de n8n por script.
- Lectura de Opus y Codex en paralelo.
- Cruce y verificación de los dos reportes.
- Reporte + aviso por Telegram.
- Tarea programada de Windows.
- Una corrida de prueba de día.

**Fuera (para después, si la primera versión anda)**:
- Chequeos de datos en Supabase.
- Avisos de seguridad de Supabase.
- Que la auditoría arregle algo: **solo reporta, nunca escribe en n8n ni en Supabase**.

## Decisiones (con el porqué)

1. **En la laptop, no en la nube.** Ahí ya están el acceso a n8n y el login
   de Codex, y se ve el estado real de la carpeta sin hacer push. La CPU casi
   no se usa: el trabajo pasa en los servidores de los modelos.
2. **Lunes, miércoles y viernes a las 3:00 (hora de Argentina).** Lo eligió
   Dueño. Gasta del tope semanal de Claude, no de la ventana de la mañana.
   Codex gasta de la cuota de OpenAI.
3. **La foto de n8n la saca un script, no un modelo.** Un script de Python
   baja todos los workflows y las ejecuciones con error de las últimas 72 h
   por la API de n8n, **solo con pedidos de lectura**. Por qué:
   - no gasta tokens;
   - los dos lectores leen exactamente lo mismo;
   - **ningún modelo necesita tocar n8n**, así que no hay forma de que edite
     un flujo por error.

   Las fotos tienen datos reales: quedan en una carpeta ignorada por git,
   igual que `respaldos-n8n/`.
4. **Qué se lee cada noche.** Primero, los workflows cuyo `updatedAt` cambió
   desde la última auditoría (lo que se tocó de día). Después, si queda lugar,
   hasta 4 workflows sin cambios, rotando, para cubrir todo el sistema cada
   par de semanas. Más las ejecuciones con error.

   **Por qué**: lo recién cambiado es lo que más probablemente se rompió. La
   rotación encuentra lo viejo, como pasó con los temas 1 a 22.
5. **"Verlo desde afuera": sin memoria, con la lista de patrones.** Los
   lectores no cargan la memoria de Claude ni el AGENTS.md: corren desde una
   carpeta fuera del repo (Claude toma cada carpeta como otro proyecto, así
   que no hay memoria que cargar). Reciben solo cuatro cosas:
   - la lista de patrones de falla;
   - las decisiones tomadas a propósito (para no reportarlas como bug: LPUSH
     del buffer, zonas horarias, etc.);
   - los archivos de hallazgos ya conocidos (para no repetirlos);
   - las notas de `nodos/` de los workflows que leen (para comparar plan
     contra realidad).

   **Por qué**: así mira con ojos frescos, pero sin falsas alarmas sobre
   cosas ya decididas.
6. **Dos lectores ciegos entre sí + un verificador.** Opus y Codex
   (`gpt-6-astra`, esfuerzo alto) leen lo mismo en paralelo, sin ver lo que
   encontró el otro. Después, un Opus verificador cruza los dos reportes:
   - lo que encontraron los dos va directo;
   - lo que encontró uno solo se verifica contra la foto y se descarta si no
     hay evidencia concreta (nodo + qué dato lo prueba).

   **Por qué**: es lo que baja el ruido. Sin esa pasada, la mitad de los
   hallazgos serían falsas alarmas.
7. **Permisos cerrados por el programa, no por instrucciones.**
   - Opus corre con una lista exacta de herramientas: leer archivos y
     escribir solo en la carpeta del reporte de esa noche. Sin MCP de n8n,
     sin MCP de Supabase y sin terminal.
   - Codex corre con el sandbox `read-only`; su respuesta la guarda el
     propio programa (`-o`).

   Lo que no está permitido lo rechaza el programa solo, aunque el modelo
   lo intente.
8. **Carpeta `auditoria nocturna/`** (la eligió Dueño): instrucciones,
   patrones y reportes. Se suma su fila al mapa de AGENTS.md (es un cambio
   de estructura).
9. **Aviso: archivo + Telegram** (lo eligió Dueño). Al terminar, el script
   manda un mensaje corto con la cantidad de hallazgos por urgencia y el
   nombre del reporte. Detalles:
   - **sin datos reales en el mensaje**: no lleva nombres ni teléfonos;
   - si la corrida falló, el mensaje dice eso y en qué paso falló;
   - el token del bot y el chat ID van en un archivo local ignorado por git.
10. **El reporte usa el formato de `hallazgos-documentacion.md`.** Cada
    hallazgo lleva urgencia 🔴/🟠/🟡/🟢, workflow + id, nodo, qué pasaría en
    la práctica, evidencia y arreglo sugerido. Usa los marcadores de
    AGENTS.md, nunca valores reales. El script no hace commit: el reporte se
    revisa a la mañana y recién ahí se commitea (pasa por el hook de
    pre-commit).

## Archivos a crear

| Archivo | Qué es |
|---|---|
| `auditoria nocturna/instrucciones.md` | Lo que lee cada lector: las tres miradas, qué cuenta como evidencia, formato del reporte, "solo reportar", usar marcadores |
| `auditoria nocturna/patrones.md` | Patrones de falla, sacados de los temas 1–22 (ver abajo), y decisiones intencionales que no son bug |
| `auditoria nocturna/verificador.md` | Instrucciones del cruce Opus + Codex y del reporte final |
| `auditoria nocturna/reportes/AAAA-MM-DD.md` | Reporte final de cada noche (los de cada lector quedan en la carpeta de fotos) |
| `%LOCALAPPDATA%\auditoria-nocturna\<fecha>\` (fuera del repo) | Carpeta de trabajo de cada noche: foto (JSON de workflows, ejecuciones con error), contexto copiado (instrucciones, patrones, hallazgos conocidos, notas de los workflows elegidos), reportes crudos de Opus y Codex, log. Al lado, `estado.json` (`updatedAt` auditado + puntero de rotación). Se guardan las últimas 12. **Fuera del repo** porque desde adentro Claude cargaría AGENTS.md y la memoria (verificado 2026-10-02) |
| `scripts/n8n_foto.py` | Baja la foto por la API de n8n con GET solamente; elige qué workflows tocan esa noche |
| `scripts/auditoria_nocturna.ps1` | Orquesta: foto → Opus y Codex en paralelo → verificador → Telegram. Maneja errores de cada paso |
| `scripts/avisar_telegram.py` | Manda el resumen por la API de Telegram |
| `config/auditoria.local.json` (ignorado, ya cubierto por `config/*.local.json`) | Token y chat ID de Telegram. La URL y la llave de n8n salen de donde las lee hoy el MCP (`.mcp.json` / variables de entorno), sin copiarlas |

Se modifican:
- `AGENTS.md`: fila del mapa + corrección de la fila de `scripts/`, que dice "vacía".

Se reutiliza:
- el patrón de config local de `scripts/db.py` / `scripts/probar.py` (`RAIZ`, `config/*.local.json`);
- el hook `scripts/hooks/check_datos.py` antes de commitear un reporte.

**Lista de patrones (semilla de `patrones.md`)**:
- consulta sin `alwaysOutputData` seguida de If/Code: "workflow did not return a response" (temas 1, 2, 9, 16);
- salida de un If sin nada conectado (17);
- cadena de aviso o historial sin `onError: continue` que tira abajo la respuesta de éxito;
- un ítem con 0 resultados que corta la corrida entera de un cron (10, 13a);
- cron sin `errorWorkflow` (12, 19);
- `$('Nodo')` que nombra un nodo que no existe en ese workflow (21);
- SQL sin `AT TIME ZONE` o comparando con "ahora" sin pasar a hora de la clínica (6);
- falta filtro por `consultorio_id` / cruce por consultorio compartido (14, 20);
- superposición de horarios comparando solo `hora_inicio` (22);
- escritura en `turnos` sin `modificado_por` (5, 18);
- descripción de tool copiada de otro agente (11);
- cadena armada pero desconectada, código muerto (3);
- planes o notas que dicen otro valor que n8n (3, 4, 7);
- clones paciente/dentista que divergen;
- dos escrituras relacionadas sin transacción (17);
- `Clear` antes de consultar (16);
- datos fijos que impiden multi-clínica (15);
- tipos sin `::int` (18).

## Estado (2026-10-02)

Hecho y probado:
- Paso 5 (2026-10-02): bot propio de la auditoría (`@auditorias_claudia_bot`). Token en `config/auditoria.local.json`; el chat ID sale de `<TELEGRAM_CHAT_ID>`. Dueño tuvo que mandarle `/start` primero: un bot no puede escribir a quien no le habló antes. Mensaje de prueba recibido.
- Pasos 1 a 4 y 6.
- Paso 2 verificado:
  - `claude -p --restricted --tools ... --strict-mcp-config --permission-mode dontAsk`, corriendo desde fuera del repo, no carga memoria ni AGENTS.md, rechaza escribir fuera de la carpeta y solo escribe donde dice `--allowedTools "Edit(...)"`;
  - `codex exec --sandbox read-only` corre sin ventana y no puede escribir.
- `n8n_foto.py`: 41 workflows del bot (los que tienen carpeta en `nodos/`; los otros 26 de la instancia quedan afuera).
- Prueba rápida de punta a punta (`-Rapida -SinTelegram`, haiku + Codex en esfuerzo bajo): 4 minutos, reporte con conteo.
- `check_datos.py` ahora acepta un archivo suelto: el reporte no se copia al repo si tiene datos reales.

> **18/10: la corrida pasa a la nube** (sección "Etapa 2: correr en la nube",
> abajo). Los pasos 7 y 8 de la laptop quedan en pausa: el paso 7 se reemplaza
> por la primera corrida en la nube y el paso 8 se descarta si la nube anda.

Falta (versión laptop, en pausa):
- **Paso 7**: corrida real con Opus de día. Comando:
  `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\auditoria_nocturna.ps1 -SinTelegram`.
  Ojo: arranca el estado real (`%LOCALAPPDATA%\auditoria-nocturna\estado.json`).
- **Paso 8**: registrar la tarea. Dueño ajusta la suspensión y las horas activas de Windows Update.
- **Codex**: CLI actualizada a 0.160 (2026-10-02). El script fija `-m gpt-6-astra` (el modelo de punta; `gpt-6-luna` en `-Rapida`), sin tocar `~/.codex/config.toml`, para no cambiar el Codex de uso diario.

## Próximos pasos (escalones encadenados)

1. **Escribir el plan en el repo**: `today's plan/auditoria-nocturna.md` (este
   contenido) + `-proceso.md`, y sumar la fila al mapa de AGENTS.md.
2. **Verificar las dos incógnitas técnicas** antes de construir:
   - que `claude -p` desde una carpeta fuera del repo no cargue memoria ni
     AGENTS.md, y que `--allowedTools` / `--permission-prompts none` rechace
     lo que no está en la lista;
   - que `codex exec --sandbox read-only` corra sin ventana con el sandbox
     `elevated` de Windows.
3. **`scripts/n8n_foto.py`** y probarlo: que baje los workflows y elija bien
   cuáles tocan esa noche.
4. **`patrones.md`, `instrucciones.md` y `verificador.md`.**
5. **`avisar_telegram.py`.** Dueño carga el token y el chat ID en
   `config/auditoria.local.json` y se prueba un mensaje.
6. **`auditoria_nocturna.ps1`.**
7. **Corrida de prueba de día, con Dueño mirando.** Se ajusta el ruido de
   los patrones y de las instrucciones.
8. **Tarea programada** (`Register-ScheduledTask`): lunes, miércoles y
   viernes a las 3:00, "activar el equipo para ejecutar", solo enchufado,
   tope de 3 h. Dueño ajusta las "horas activas" de Windows Update y la
   suspensión con la laptop enchufada.
9. **Primera mañana real**: leer el reporte, commitearlo y anotar en el
   handoff cómo seguir.

## Verificación

- **Permisos**: en la prueba, pedirle a Opus de propósito que escriba fuera
  de `reportes/` y que use una herramienta no permitida → tiene que quedar
  rechazado.
- **Codex**: el intento de escribir un archivo falla por el sandbox.
- **Script de la foto**: solo hace GET (revisar el código). Después de
  correrlo, el `updatedAt` de todos los workflows sigue igual.
- **Calidad**: correr la auditoría sobre una foto del 24/09 o sobre los
  workflows de los temas 20 y 21 si siguen sin arreglar. Tiene que encontrar
  al menos uno de esos hallazgos conocidos sin repetir los que están en los
  archivos de hallazgos.
- **Telegram**: llega el resumen sin datos reales. Forzar un fallo (por
  ejemplo, la llave de n8n mal) y comprobar que llega el aviso de corrida
  fallida.
- **Tarea programada**: dispararla a mano con `Start-ScheduledTask`. Primera
  noche real: confirmar en el log la hora de arranque y de fin.
- **Datos reales**: `check_datos.py` pasa sobre el reporte antes de
  commitearlo.

## Etapa 2: correr en la nube (planificado 2026-10-18, nada construido)

**Por qué**: la corrida con Opus en la laptop gasta el plan de Claude de Dueño,
que es compartido, y por eso nunca se hizo el paso 7. Dueño tiene unos
**US$100 de crédito regalado por Anthropic "para correr en GitHub"**. La idea
es que la auditoría use esa plata y no el plan. La auditoría no usa OpenAI:
solo lee n8n. Las pruebas del bot van por otro lado
(`futuras mejoras/pruebas-gratis-openai.md`, descartado el 19/10 porque el
cupo gratis no cubre Terra).

### Qué es "la instancia correcta"

- **Skills**: las del proyecto ya están en git (`.claude/skills/`: `ciclo`,
  `n8n-agents`, `n8n-error-handling`, `n8n-subworkflows`, `supabase`…) y la
  nube las tiene sin hacer nada. Las de n8n-mcp (`n8n-expression-syntax`,
  `n8n-code-javascript`, `n8n-validation-expert`…) viven solo en
  `~/.claude/skills` de la laptop. **No hacen falta para auditar**: al lector
  lo guían `instrucciones.md`, `patrones.md` y `verificador.md`, que están en
  el repo. Si el primer reporte muestra que le faltó saber cómo funcionan las
  expresiones de n8n, se copian a `.claude/skills/` solo
  `n8n-expression-syntax` y `n8n-code-javascript`.
- **Flujos**: `flows/` no está en git porque tiene datos reales. La nube saca su
  propia foto al arrancar con `scripts/n8n_foto.py` (solo GET), igual que la
  laptop. `nodos/` sí está en git, y el script lo usa para elegir los 41
  workflows del bot.
- **Llaves (cambio chico en 3 scripts)**: hoy cada script lee su llave de un
  archivo que existe solo en la laptop:
  - `n8n_foto.py` → `~/.claude.json` (config de n8n-mcp);
  - `avisar_telegram.py` → `config/auditoria.local.json` y
    `config/datos-clinica.local.md`;
  - `scripts/hooks/check_datos.py` → `config/datos-clinica.local.md`, la lista
    de datos reales a tapar. **Sin ella no detecta nada.**

  Hay que agregarles a los tres una lectura de variables de entorno, que tiene
  prioridad sobre el archivo: `N8N_API_URL`, `N8N_API_KEY`, `TELEGRAM_TOKEN`,
  `TELEGRAM_CHAT_ID` y `DATOS_CLINICA` (el contenido entero del `.local.md`).
  Se cargan como secretos de la nube y **nunca van en el repo**.
- **Prompt**: la corrida es una sesión con un prompt fijo
  (`auditoria nocturna/prompt-nube.md`, en git, sin datos reales). Hace lo
  mismo que el `.ps1`: foto → lector (Opus) → verificador (subagente aparte,
  sin ver lo que razonó el lector) → reporte → aviso por Telegram. El `.ps1`
  queda para la laptop; en la nube no hay PowerShell.
- **AGENTS.md**: en la nube se carga solo porque está en la raíz del repo, y el
  diseño original quería que la auditoría mirara "desde afuera". Se acepta: el
  prompt le pide basarse en la foto y en `patrones.md`, no en lo que dicen los
  planes. Memoria no hay (es local).
- **Codex**: no corre en la nube (necesita el login de ChatGPT). Etapa 2 = solo
  Claude. Si se quiere la segunda mirada de otra empresa, Codex se puede
  correr suelto en la laptop: no gasta plan de Claude.
- **Dónde queda el reporte**: el verificador lo escribe con marcadores y corre
  `check_datos.py` sobre él. Si pasa, lo sube a una rama `auditoria/<fecha>`,
  nunca a master. Telegram avisa con el conteo de hallazgos. Si no pasa, no se
  sube nada y Telegram avisa que el reporte quedó trabado por datos reales.
  Dueño lo lee con "leé la auditoría de anoche" (se trae la rama).
- **Antes de la 1ª corrida**: master subido a GitHub y al día, porque la nube
  clona el repo.

### Escalones (encadenados)

0. ✅ (19/10) **Es crédito de sesiones en la nube de Claude Code** (app →
   Uso → "Créditos de sesión en la nube": US$100, caduca el 5/11 a las 4:59
   ART). Va por **rutina programada**, no por GitHub Action. Ojo: cuando se
   agota o caduca, las sesiones en la nube pasan a gastar el plan de Dueño,
   así que la rutina se pausa el 5/11 o al acabarse el crédito, salvo que
   Dueño decida otra cosa. Del 20/10 al 5/11 entran ~7 corridas (lunes,
   miércoles y viernes): tope de ~US$14 por corrida. Opciones que había:
   - **claude.ai/code** (configuración/facturación de Claude Code en la web) →
     la auditoría es una **rutina programada** de Claude Code en la nube
     (skill `schedule`) y los secretos van en el *environment* de la nube;
   - **console.anthropic.com** (saldo de API) → **GitHub Action** con
     `anthropics/claude-code-action`, una API key en los *secrets* del repo y un
     cron en `.github/workflows/auditoria.yml`.
1. 🟡 Commit + push del estado actual. (19/10) Los 40 commits sin subir pasan
   `check_datos.py` y no tienen llaves; el repo es privado. **El push falló**:
   "Repository not found" en `DenTech-test/Chatbot---Agente-Rosario`. La
   cuenta de GitHub guardada en la laptop no ve el repo, o cambió de nombre.
   Lo resuelve Dueño.
2. ✅ (19/10) Lectura por variables de entorno en los 3 scripts. Probado con
   `HOME` apuntando a una carpeta vacía: la foto bajó (49 workflows del bot, se
   leen 4), `check_datos.py` rechazó un reporte con un dato inventado puesto en
   `DATOS_CLINICA` y aceptó uno con marcadores, el Telegram de prueba salió y,
   sin las variables de n8n, la foto falla con un mensaje claro.
3. ✅ (19/10) Push hecho (el remoto lleva el usuario `DenTech-test` en la URL,
   porque la laptop tenía guardada otra cuenta de GitHub). Dueño creó el
   entorno `auditoria` (pestaña Nube) con las 5 variables (`DATOS_CLINICA` en
   un renglón, con `\n` en los saltos) y acceso de red "Limitado" a
   `<N8N_HOST>` y `api.telegram.org`. Mejora para después: pasar la llave de
   n8n a "Secretos de red", así la sesión no la puede leer.
4. ✅ (19/10) `auditoria nocturna/prompt-nube.md`. Cambios contra el diseño:
   - las ramas son `claude/auditoria-<fecha>` y `claude/auditoria-estado`,
     porque la nube por defecto solo sube a ramas que empiezan con `claude/`;
   - con un solo lector, el verificador revisa cada hallazgo contra la foto;
   - si hay más de 6 workflows, los lee más de un subagente, en paralelo.
5. ✅ (19/10) **Primera corrida a mano: US$6 de crédito** (100 → 94) por 4
   workflows de rotación + 4 ejecuciones con error. Salió entera: 4 hallazgos
   (🟠 2 · 🟡 1 · 🟢 1), todos verificados contra la foto; 8 notas
   desfasadas. Reporte en la rama `claude/auditoria-2026-10-19`, estado en
   `claude/auditoria-estado`, Telegram enviado. Una corrida anterior frenó
   bien en el chequeo de variables: el campo de la nube no tomó `DATOS_CLINICA`
   y se pasó a `DATOS_CLINICA_B64` (zlib + base64). Ajuste: en la nube los
   subagentes no escriben archivos, así que devuelven el reporte como texto y
   lo guarda el orquestador (`prompt-nube.md` corregido). Con ~US$6 por
   corrida, el crédito alcanza hasta el 5/11; una noche con muchos workflows
   cambiados va a salir más cara. Texto original del escalón:
   **Primera corrida a mano, sin programar** (puede ser el mismo día). Dueño
   mira el reporte. Se anota cuánto costó en dólares, para saber cuántas
   corridas entran en los US$100. Si una corrida de los 41 workflows sale cara,
   la nube audita por tandas: solo los workflows que cambiaron desde la última
   corrida (`estado.json` → pasa a la rama `auditoria/estado`).
6. ✅ (19/10) **Dueño decidió correrla a mano, sin horario.** Rutina "Auditoría
   de n8n (a mano)" (`trig_01RnJzZZxxJ8dMMfriVubVeo`,
   claude.ai/code/routines/trig_01RnJzZZxxJ8dMMfriVubVeo): entorno
   `auditoria`, Opus 5.5, herramientas Bash/Read/Write/Edit/Glob/Grep/Agent,
   **sin conectores** (el servidor le enganchó Supabase y los demás solos al
   crearla; se sacaron con `clear_mcp_connections`). Queda **en pausa** con
   `run_once_at` 2027-12-31 porque el horario es obligatorio: nunca corre
   sola, se dispara con "Ejecutar ahora". Falta confirmar, en el primer uso,
   que el botón anda con la rutina en pausa. Texto original del escalón:
   Ajustar el ruido (`patrones.md`/`instrucciones.md`) y programar lunes,
   miércoles y viernes a las 3:00 de Argentina. Ojo con la zona horaria del cron
   (GitHub usa UTC: 3:00 ART = 6:00 UTC).
   ⚠️ (27/10) **Las rutinas no usan el crédito: gastan el plan.** La
   madrugada del 27/10 corrieron 3 rutinas (prueba del entorno, auditoría de
   27 workflows con 5 lectores + verificador, orden de la prueba general) y
   se llevaron ~7 % del uso semanal de Dueño; el crédito quedó en US$94. La
   corrida del 19/10 sí usó crédito porque fue una sesión común, antes de
   crear la rutina. De acá en adelante, lo que corra en la nube va como
   **sesión común** en el entorno `auditoria`, nunca como rutina, y se prueba
   primero con algo chico mirando el crédito antes y después.
   Resultados del 27/10: auditoría de 27 workflows (🟠 8 · 🟡 13 · 🟢 6) en
   la rama `claude/auditoria-2026-10-26`; orden de la
   prueba general en `claude/orden-prueba-general-2026-10-27`. ✅ (27/10)
   Los dos leídos y traídos a master (`auditoria nocturna/reportes/2026-10-26.md`,
   `pruebas/orden-prueba-general.md`); esa noche Codex no corrió, solo Opus +
   verificador. Qué se hace con cada 🟠: `reunion-y-salida.md`, parte 5. Prueba del
   entorno 4 de 5 ✅ (n8n-mcp, hooksPath y n8n andan; el chequeo del hook con
   un dato real lo frenó el clasificador de permisos). Ojo: en la nube el
   pre-commit **no corre** (el archivo no es ejecutable en el clon); la
   corrida de la prueba general pasó `check_datos.py` a mano. Las 3 rutinas
   están apagadas; Dueño las borra a mano en claude.ai/code/routines
   (desde una sesión no se pueden borrar).
7. Primera mañana real: leer el reporte y pasar los arreglos por el ciclo.

### Verificación

- Con los secretos cargados y sin archivos `config/*.local.*`, los 3 scripts
  arrancan. Sin secretos, fallan con un mensaje claro.
- `check_datos.py` en la nube rechaza un reporte de prueba con un nombre real
  metido a propósito.
- La foto no cambia el `updatedAt` de ningún workflow (solo GET).
- El reporte llega a la rama `auditoria/<fecha>` y no a master; llega el
  Telegram.
- Costo de la corrida anotado acá.

## Que lo nuevo no rompa lo viejo (planificado 2026-10-18, sin armar)

**Por qué**: Dueño preguntó cómo se garantiza que un cambio nuevo no rompa lo
que ya andaba. Hoy hay cinco protecciones: borrador, respaldo en
`respaldos-n8n/`, cambios chicos, regresión de `pruebas/casos.md` y revisor
cruzado. Los huecos que quedan:
- la regresión corre solo los casos del agente tocado, no los efectos cruzados
  entre agentes;
- el bot no responde siempre igual: un caso que pasó una vez puede fallar a la
  tercera;
- no hay entorno de prueba separado (DEV);
- la auditoría nunca corrió sola.

Dueño pidió dejarlo como plan para armar, **sin tocar todavía `AGENTS.md` ni la
skill `ciclo`**.

1. **Regresión completa**: después de cada tanda grande (tamaño M/L o más de un
   workflow), correr `pruebas/casos.md` entero. Última corrida completa:
   02/10, 23/25. Si salen las pruebas gratis de OpenAI, deja de pesar en costo.
2. **Casos inestables**: los casos críticos (sacar, cancelar y reagendar turno)
   se corren 2-3 veces. Si fallan 1 de 3, cuentan como falla.
3. **DEV antes del primer paciente real**: retomar el clon de n8n como segundo
   servicio de Easypanel (estrategia DEV/PROD decidida el 03/09 y diferida el
   05/09).
4. **Red automática**: la Etapa 2 de arriba.
5. ✅ 18/10, con el OK de Dueño: 1, 2 y 6 a 8 pasaron al ciclo (`AGENTS.md`,
   "Construir" y "Validar y Probar", y skill `ciclo`, etapas 2 y 4). Queda
   abierto solo el 3 (DEV).

**Límites del borrador de n8n** (charla del 18/10: el borrador funciona como
una rama de git, pero de un solo workflow). Mientras no haya DEV, se tapan
así:

6. **Orden de publicación**: si una tanda toca varios workflows, se publica
   primero lo de abajo (sub-workflows, Asesor) y al final el Cerebro, todo en
   la misma sentada. Así el sistema no queda un rato con un Cerebro nuevo que
   llama a piezas viejas.
7. **Sub-agentes en borrador**: se prueban siempre llamándolos directo por
   `ZZ Probar sub-workflow`, porque el Cerebro en borrador llama a lo
   publicado. Antes de publicar el Cerebro, una pasada por la bandeja con todo
   ya publicado.
8. **Aviso de tanda abierta**: antes de editar, Claude le avisa a Dueño qué
   workflows va a tocar. Dueño no los edita en la pantalla de n8n hasta que la
   tanda se publique (hay un solo borrador por workflow).

Lo que el borrador no resuelve (la base sin borrador, las pruebas que escriben
en la misma base, Calendar y Chatwoot) lo arregla solo el DEV del punto 3.
