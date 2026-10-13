# Handoff — tramos cerrados, movidos el 2026-10-13

Salieron de `latest.md` al cerrar la sesión del 13/10 (tope de ~150 líneas).
No se lee por defecto.

## Prioridad 1 de arreglos (puntos 1-3, cerrados 09-12/10)

> **Prioridad 1 — lo que un paciente real puede ver (sábado):**
> 1. ✅ **Tanda 3** (temas 25, 35, 37, 28, 34) **+ Ronda 1 (P1, P2, P3, P5):**
>    publicadas y probadas (09/10). Ronda 1: Asesor v27 + Cerebro v36
>    publicados ~23:10 UTC con OK de Dueño; borrador 15/15, bandeja 16/16,
>    monitoreo de Codex 32 ✅; prueba real de Dueño por WhatsApp ✅. **La
>    documentación y el archivo del plan pasaron a prioridad 2 (pedido de
>    Dueño, 09/10).** Commit hecho (c3b4d90). P4 se cerró con el punto 3.
>    Temas nuevos **42** y **43** en `hallazgos-documentacion.md`.
> 2. ✅ **Tema 41** — hecho dentro del punto 3. El **tema 38** sigue en
>    prioridad 2 (con el panel web, opción b).
> 3. ✅ **(12/10) Tanda de Renegociación CERRADA** (temas 44, 39 = 10 de
>    auditoría, 40 parte del cron, 11 de auditoría, 41 y P4): los 7 workflows
>    publicados con OK de Dueño (~01:32 UTC) + `Avisar derivación a dentista`
>    (11/10); borrador T1-T11 ✅ (T5c no reproducible), bandeja ✅, monitoreo
>    de Codex 23/23 ✅, documentado (Codex, 54 archivos) y plan archivado en
>    `Archivo/Renegociación de turno/planes/2026-10-12.md`. Base limpia.
>    Commit hecho (`3f865fe`). **Prueba real de Dueño ✅ (12/10, 05:07 UTC)**:
>    dirección sin derivar, consulta y reclamo derivados con aviso solo al
>    36 (resultado al final del plan archivado; limpieza hecha). Dueño:
>    sacar en Chatwoot las etiquetas `prueba` (en la conversación equivocada
>    y en la 136), `necesita-dentista` de la 136 y `necesita-dentista` de su
>    conversación (la 7, la puso esta prueba). **Tema nuevo 45** en
>    `hallazgos-documentacion.md` (si falla `Detectar turnos afectados`, el
>    bloqueo queda pero el dentista oye "no pude"; no es de la tanda, a
>    decidir).

## Guía de instalación: piezas hechas al 12/10 (detalle)

> - ✅ Instalación partida en **dos guías** (pedido de Dueño): la del técnico
>   es `today's plan/manual-instalacion.md` (línea de tiempo del alta, paso
>   2.0, candado del contrato, líneas "Espera al cliente: Cn") y la de la
>   clínica es `today's plan/guia-instalacion-cliente.md` (C1-C7, sin jerga).
>   Decisiones de Dueño: el stock inicial lo cuenta la clínica, el aviso a
>   pacientes lo publica la clínica con nuestro texto, emails de Google.
> - ✅ Pieza 0.1 en borrador: `config/esquema-base.sql` (columnas comparadas
>   contra la base: iguales; con los 17 índices del tema 32; RLS prendido en
>   `n8n_chat_histories`, que Dueño puede revertir). **Falta correrlo en un
>   proyecto vacío** (DEV o simulacro; Docker Desktop estaba cerrado).
> - ✅ Pieza 0.2 en borrador: `config/credenciales-plantilla.json` (las 9
>   credenciales que usan los workflows activos y los crons de Stock, con
>   marcadores). Salió la **0.2b** (pasar 9 nodos de Google de OAuth a
>   cuenta de servicio, tamaño M, después de 1.6). Dos valores ⚠ a copiar de
>   DEV la primera vez (`ssl` de Postgres y el header de `descargar audio`).
> - ✅ Pieza 0.3: `scripts/exportar_workflows.py` (42 workflows de
>   `node-list-sistema.md`, versión publicada, `--destino <ficha>` cambia los
>   valores de la clínica; paquete en `exportes-n8n/`, fuera de git).
>   Probado con ficha falsa; falta importarlo en el simulacro. A la ficha
>   local le falta la sección "Instancia" (la fila "Cuenta de Chatwoot (id)"
>   hace que el script cambie `/accounts/<n>/` solo).
> - ✅ (12/10) Pieza 0.7, **contenido del cuestionario** en borrador:
>   `today's plan/cuestionario-clinica.md` (bloques A-F, precargado para la
>   clínica actual; reemplaza la sección 6 de `3-info-necesaria-del-dueno.md`).
>   Decisiones de Dueño: formulario (la herramienta se elige con el contenido
>   cerrado), el dentista contesta derivaciones desde Chatwoot, el bot da
>   precios, recordatorios configurables. **Principio nuevo:** lo que la
>   clínica elige ya está construido con parámetros; su respuesta solo cambia
>   valores (memoria `feedback_clinica_elige_valores`).
