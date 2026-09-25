# Hallazgos de la auditoría final — proceso

Bitácora de cómo se llegó a cada tema y decisión de `hallazgos-auditoria-final.md`.
No se lee por defecto: solo si Dueño pregunta el porqué.

## Origen de cada tema

- **Tema 9**: informe del L6 (subagente Sonnet, 2026-09-24), "A confirmar" 2:
  `Traer turno` sin `alwaysOutputData` en los dos clones del dentista. Lo
  confirmó la auditoría final: correcciones 3 y 4 de su informe (notas
  `03-if.md` / `03-if-turno-existe.md` del dentista).
- **Tema 10**: auditoría final (Opus, 2026-09-25), hallazgos 🟠 y 🟡 sobre
  `Lrwhqj6rgUkI7zDc`, leído en n8n: `settings` sin `errorWorkflow`, y el corte de
  la corrida con 0 ítems en `Marcar renegociación vencida` / `Call 'Cancelar
  turno'`. Las pruebas V8 y 2.C salen de los "A confirmar" del informe del L7.
- **Tema 11**: auditoría final, nota 07 de Renegociación de turno: faltaba el
  `description` en la nota; al leerlo en n8n resultó copia del Cerebro.
- **Tema 12**: informe del L8 (subagente que cerró el lote), "A confirmar" 1 y
  3: `settings.errorWorkflow` confirmado solo en Recepción anterior y Cerebro
  del agente, ausente en Agendar turno y en los 3 de `8-Programados`.
- **Tema 13a**: auditoría final, hallazgo 🟢 (`Calcular corte seguro`
  devuelve `[]`).
- **Tema 13b**: informe del L6, "A confirmar" 1.
- **Tema 13c**: auditoría final, sección "Datos reales" (grep de los valores de
  `config/datos-clinica.local.md` sobre el repo), y la ciudad encontrada en la
  nota 02 de Vencer renegociaciones (tapada por el orquestador el 25/09, commit
  `9ba27ec`).
- **Tema 13d**: informe del L8, corrección 4 (el `settings.timezone` propio de
  "Limpieza - Resumir…").

## Decisiones 1 a 4

Tomadas por Dueño el 2026-09-25 con `AskUserQuestion`, en modo plan. Eligió la
opción recomendada en las 3 primeras. En la 4 respondió "siguen abiertos".

## Prueba del hook (2026-09-25)

- `check_datos.py`: `valores_reales()` carga 34 valores, entre ellos la ciudad.
  `patron(<ciudad>)` detecta el texto "hora de pared en <ciudad>)". Las
  `EXCEPCIONES` no lo borran: solo quitan los nombres de recursos de n8n.
- `config/datos-clinica.local.md` tiene fecha 2026-09-24 12:02 y el commit
  `8da2f4e` es del 2026-09-24 20:23. El archivo ya estaba, así que no se
  explica por falta de valores.
- `core.hooksPath` = `scripts/hooks`. En el L6 el hook sí frenó el chat ID de
  Telegram, así que estaba activo. Hipótesis a revisar: el commit del L7 se
  hizo con otro `python` o con otro entorno que no cargó el hook, o el texto
  entró por otro camino (por ejemplo, un `--amend`). Revisar el informe del L7 y
  `git reflog` alrededor de `8da2f4e`.
