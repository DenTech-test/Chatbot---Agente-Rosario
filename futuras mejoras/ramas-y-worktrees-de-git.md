# Ramas y worktrees de git (idea, para más adelante)

> **Estado (2026-10-25):** idea de Dueño, evaluada por Claude con Dueño.
> **No se adopta por ahora**: se sigue trabajando en `master`, con un trabajo
> sobre n8n a la vez. Se reabre en cualquiera de los dos momentos de
> `## Cuándo sí conviene`.

## La idea

Usar ramas (branches) y worktrees de git para trabajar en varias cosas al
mismo tiempo (por ejemplo, Claude en un tema y Codex en otro), probar cada una
aparte sin que se rompa nada y juntarlas al final.

## Qué es cada cosa

- **Git** es el programa que guarda versiones de los archivos en la compu;
  **GitHub** es la página donde vive la copia. Ramas y worktrees son de git.
- **Rama:** una línea paralela de cambios que arranca desde `master` y no lo
  toca hasta que se junta (**merge**).
- **Worktree:** una segunda carpeta en el disco con otra rama abierta. Deja
  tener dos ramas abiertas a la vez, una por agente.
- Si dos ramas tocaron partes distintas, git las junta solo. Si tocaron las
  mismas líneas del mismo archivo, hay un **conflicto** y alguien elige a mano
  qué queda.

## Por qué no ahora

1. **Las ramas aíslan archivos, y el bot no vive en los archivos.** Vive en
   n8n y Supabase, que hoy son una sola instancia (`flows/*.json` es solo
   referencia). Ejemplo: Claude hace el tema 50 en la rama A y Codex el 54 en
   la rama B; los dos editan el Cerebro **en el mismo n8n**, se pisan el
   borrador y se mezclan los turnos de prueba y la memoria del chat. Con dos
   Codex a la vez sobre n8n ya pasó el error 429.
2. **Los archivos más tocados son compartidos:** handoff, `hallazgos-documentacion.md`,
   `AGENTS.md`, memoria. Casi todo cierre los actualiza, así que dos ramas
   chocarían ahí casi siempre.
3. **Lo que está fuera de git no llega al worktree:** `config/datos-clinica.local.md`,
   `pruebas.local.json`, `respaldos-n8n/`. Una carpeta nueva arranca sin esos
   archivos y `armar-prompt.py` / `probar.py` fallan hasta copiarlos.
4. **No ataca el cuello de botella real:** lo lento es probar en n8n (de a una
   prueba, con crédito de OpenAI) y esperar los OK de Dueño, no editar archivos.
5. **Suma logística:** crear la rama, juntarla, resolver conflictos, borrarla.

## Cuándo sí conviene

1. **Con el DEV/PROD armado** (`estrategia-entornos-dev-prod.md`). Ese es el
   aislamiento real para n8n: se prueba en DEV sin tocar la clínica y se pasa
   a PROD. Ahí las ramas pueden acompañar cada cambio (rama = lo que está en
   DEV y todavía no pasó). Dos temas en paralelo sobre el bot pedirían un n8n
   de prueba por tema; eso es otra escala y se evalúa aparte.
2. **Con el panel web** (`futuras mejoras/panel-central.md`). Ahí hay código de
   verdad, y ramas + worktrees + pull requests (pedido de juntar una rama con
   revisión antes) son la forma normal: Codex construye en su worktree
   mientras Claude revisa otra cosa, y cada cambio se prueba aparte antes de
   entrar a `master`.

## Qué revisar al reabrirlo

- Cómo copiar los archivos locales (fuera de git) a cada worktree nuevo.
- Que el hook de pre-commit (`core.hooksPath scripts/hooks`) siga activo en
  cada worktree.
- Quién actualiza los archivos compartidos (handoff, hallazgos, memoria) para
  que no choquen: por ejemplo, solo al juntar en `master`.
