# Handoff: lo superado al 2026-10-20 (no se lee por defecto)

Sacado de `latest.md` el 20/10 al cerrar horario por dentista y aviso de derivación.

> - ✅ **Tanda 3 + Ronda 1 CERRADA (19/10):** documentada por Codex (8
>   notas/index/node-list, publicados hoy Cerebro v41 y Asesor v29), temas
>   25, 28, 34, 35 y 37 ✅, patrón 37 nuevo (el 33 ya estaba). Plan en
>   `Archivo/cerebro del agente/planes/2026-10-09-tanda-3-prompts.md`.
>   Sin cruzar: Codex subió el Cerebro de 41 a 42 nodos en
>   `node-list-sistema.md` (dice que lo leyó de n8n).

> - **✅ Auditoría en la nube LISTA (19/10):** rutina a mano "Auditoría de n8n
>   (a mano)" (claude.ai/code/routines/trig_01RnJzZZxxJ8dMMfriVubVeo, botón
>   "Ejecutar ahora", en pausa y sin conectores). Primera corrida: US$6,
>   hallazgos 50-53 en `hallazgos-documentacion.md` (el **50** es el que
>   importa antes de la salida). Crédito: US$94, vence el 5/11; después gasta
>   el plan. Falta confirmar en el primer uso que el botón anda con la rutina
>   en pausa. Plan `today's plan/auditoria-nocturna.md`, escalones 5 y 6 de
>   `## Etapa 2: correr en la nube`. En el mismo archivo, sección
>   `## Que lo nuevo no rompa lo viejo` (regresión completa, casos
>   inestables, orden de publicación, aviso de tanda): pasado al ciclo el 18/10;
>   queda abierto solo el DEV (punto 3).

>   ✅ Cerrados (detalle en cada plan archivado): Stock 42/43, Recordatorios,
>   tema 48, tema 46 + nombre del asistente y Precios (18/10, tabla vacía
>   hasta la C2; carga en el paso 2.11 del manual;
>   `Archivo/cerebro del agente/planes/2026-10-18-precios.md`).
>   ✅ **(20/10) Horario por dentista y Aviso de derivación por Chatwoot
>      CERRADOS**: monitoreo de Codex todo ✅, columnas viejas de horario
>      borradas de `clientes` (Cambio G, lo corrió Dueño; probado), casos H y
>      V a `casos.md`, patrón 38, temas 54 y 55 nuevos en
>      `hallazgos-documentacion.md`, documentación de Codex (40 archivos) y
>      planes archivados en `Archivo/Consultar disponibilidad/planes/2026-10-20.md`
>      y `Archivo/derivación/planes/2026-10-20.md`. Prueba real de Dueño por
>      WhatsApp ✅ (derivar → asignada → callado → Resolver → contesta). Queda,
>      para otras clínicas, un usuario admin de Chatwoot propio del sistema
>      (manual 2.8). Sigue: el caso 8 de `respuesta-rapida-dentista.md`.
>      **Menor:** B5 falló 2 veces por DNS del VPS (tema 55, va con la red del
>      VPS de abajo).
>   ✅ **Tema 49 CERRADO (19/10):** R5 final sin errores de conexión (494
>      ejecuciones), patrón 36, documentado y archivado en
>      `Archivo/base de datos/planes/2026-10-19-reintentos-postgres.md`. Queda
>      de Dueño: archivar `ZZ Prueba reintento` (`JrclguBIqG5NFYWB`) en la UI
>      y mirar la red del VPS en Hostinger/Easypanel (cada conexión nueva a
>      Supabase tarda ~4 s).
>   ✅ Decidido (16/10): si el paciente pide un turno con todos los datos
>   (tratamiento, dentista, día y hora), el bot lo agenda sin pedir "sí".
>   Dueño lo quiere así (caso A15 de `pruebas/casos.md`, actualizado).
