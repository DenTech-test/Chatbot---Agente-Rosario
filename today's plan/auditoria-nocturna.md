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

Falta:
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
