# Auditoría nocturna — proceso

Bitácora de cómo se llegó a cada decisión de `auditoria-nocturna.md`. No se
lee por defecto: solo si Dueño pregunta el porqué.

## Origen (2026-10-02)

- Idea de Dueño: aprovechar la madrugada (nadie usa Claude) para que Opus
  audite el proyecto "desde afuera" y arreglar a primera hora.
- Se aclaró el alcance con los tres archivos de hallazgos
  (`hallazgos-documentacion.md`, `hallazgos-auditoria-final.md` y su
  `-proceso.md`): lo que se quiere repetir es la lectura nodo por nodo del n8n
  vivo que encontró los temas 1–22, no una revisión genérica.

## Decisión 1 (laptop y no nube)

- Primera propuesta: Claude Code en la nube con tarea programada (skill
  `schedule`). Problemas: el repo tenía 37 commits sin subir y 60 archivos sin
  commitear (`git log origin/master..master`, `git status`), y había que montar
  acceso a n8n y el login de Codex en un entorno remoto.
- Dueño ofreció dejar la laptop prendida → ahí ya están `n8n-mcp` (`.mcp.json`)
  y Codex (`codex-cli 0.125.0`, `~/.codex/config.toml`, `gpt-5.5`).

## Decisión 3 (foto por script)

- La llave de la API de n8n community no tiene alcance de solo lectura; el MCP
  `n8n-mcp` tiene herramientas de escritura habilitadas (solo están apagadas
  borrar/autofix/credenciales en `DISABLED_TOOLS`). Sacar la foto con un script
  de GET deja a los modelos sin ningún acceso a n8n.

## Decisión 5 (sin memoria)

- `claude --bare` saltea la memoria automática pero exige `ANTHROPIC_API_KEY`
  (no sirve con la suscripción). Alternativa: correr desde una carpeta fuera del
  repo; la memoria de Claude Code se guarda por carpeta de trabajo, así que ahí
  no hay. A verificar en el paso 2 del plan.

## Herramientas descartadas

- Gentle AI: pasa la lectura a modelos baratos, justo la parte difícil
  (memoria `project_gentle_ai_evaluado`; regla "resultado antes que costo").
- OpenCode: cumple el mismo papel que Claude Code; no aporta nada.
- Codex entra por diversidad de errores (otra empresa, otros puntos ciegos), no
  por ahorro.

## Decisiones 8 y 9

- Tomadas por Dueño con `AskUserQuestion`: carpeta `auditoria nocturna/`
  (recomendada) y aviso por archivo + Telegram (cambió la respuesta después de
  contestar "solo archivo").

## Decisión 6 (de la laptop a la nube, 2026-10-18)

- Charla de partida: Dueño preguntó cómo se asegura Claude de que lo nuevo no
  rompa lo viejo. Respuesta: cinco protecciones (borrador, respaldo, cambios
  chicos, `casos.md`, revisor cruzado) y cuatro huecos (regresión parcial, bot
  que no responde siempre igual, sin DEV, auditoría sin correr). Dueño pidió
  dejarlo como plan, no como regla del ciclo todavía → sección "Que lo nuevo no
  rompa lo viejo" del plan.
- La auditoría no se corrió nunca porque gasta el plan de Claude, que es
  compartido. Dueño tiene ~US$100 de crédito regalado por Anthropic "para correr
  en GitHub" y no recuerda si está en claude.ai/code o en la consola de la API
  (preguntado con `AskUserQuestion` → "No sé"). Queda como escalón 0.
- Revierte la Decisión 1. Sus dos problemas se resuelven así:
  - repo sin subir → hoy está casi al día, falta un push;
  - acceso a n8n y Codex → la llave de n8n va como secreto de la nube, y Codex
    se deja afuera de la nube.
- Al revisar los scripts salió que los tres leen llaves de archivos locales
  (`~/.claude.json`, `config/auditoria.local.json`,
  `config/datos-clinica.local.md`). Lo más delicado es `check_datos.py`: en la
  nube, sin la lista de datos reales, aprobaría cualquier reporte. Por eso
  entran variables de entorno con prioridad sobre el archivo.
- Skills de n8n-mcp: no se suben al repo de entrada (el lector se guía por los 3
  `.md` de `auditoria nocturna/`); se suben solo si el primer reporte muestra
  que hicieron falta.
- Reporte en rama `auditoria/<fecha>` y no en master: el repo queda limpio y un
  reporte con un dato real que se escape no queda en la historia de master.
