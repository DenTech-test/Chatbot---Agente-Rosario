# Handoff: qué falta (actualizado 2026-12-02)

Es un índice: cada línea dice qué falta y dónde está el detalle. **Antes de trabajar
un tema, abrir el plan y la sección que indica.** Lo hecho no va acá: va a
`pickup/handoff/archivo/AAAA-MM-DD.md`. Tope: 150 líneas. Reglas en AGENTS.md,
"Pickup/Handoff".

## Sigue
1. **Portugués para el socio — PRUEBAS, no traba la salida:** escalón 4 entero ✅ (4b
   publicado, probado y documentado el 10/11). **Escalón 5 en curso (10/11, como paciente):**
   `clientes.id = 7` (socio) quedó en `pt-BR`; esperando que el socio pruebe y Dueño avise,
   para analizar las ejecuciones. **Al terminar, devolver la fila 7 a `es-AR`** →
   `today's plan/idioma-portugues-switch.md`, `## Verificación` y `## Rollback`.
2. **Evolution, plan casi cerrado (15/11):** caso 8 ✅ y `Switch1` documentado; solo faltan
   las tres tareas de Dueño de "De Dueño" (perfil de Chrome, token en Bitwarden,
   `ssh-add -D`); con eso se archiva el plan →
   `today's plan/reconexion-evolution-passkey.md`.
3. **Tema 11 (a) publicado entero (02/12):** v47 construida, validada y publicada con los dos
   sub-workflows; Tanda 1 y Tanda Asesor-base corridas y revisadas (todo ✅). Destraba el tema 11 (b) y
   el módulo `pide` sobre v47. Falta la regresión entera en la corrida final para cerrar (etapa 7)
   → `today's plan/dentistas-desde-la-base.md`, encabezado; resultados en `pruebas/casos.md`, `## Corridas`.

## Abierto, con plan
- Historias clínicas (L): E1 construida y validada (15/11, `0005-historias-clinicas.sql` y
  `pruebas/hc-e1.sql`, sin aplicar). OK al ensayo dado el 18/11, pero la tanda (armada y
  revisada) no corrió: venció la confirmación del conector. Sigue: reintentarla con Dueño
  atento a aprobar, después aplicar con OK, B y C (punto 1 de `## Próximos pasos`). Faltan
  la consulta legal corta y que el socio confirme la demanda →
  `today's plan/historias-clinicas-e1.md`, `## Próximos pasos`, y
  `today's plan/historias-clinicas.md`, `## Consulta legal corta`.
- Triage: faltan las tandas 4 (2ª clínica) y 5 (`google-oauth-produccion`, con el pase a
  producción); la 2 (fotos) queda para después → `today's plan/triage-pendientes-2026-10-29.md`,
  `## 5. Tandas propuestas`.
- Obra social: la parte B (`pide`) pasó a **prioridad media** (01/12): módulo sobre v47, casos en la
  corrida final → `pruebas/orden-prueba-general.md`, `## 00.3` y `### 0.4`.
- Reagendar con otro dentista (12/11, opus1): parte A publicada y monitoreada; parte B
  (Cerebro v46) validada en el borrador, junto con precios v45. Falta: publicar el Cerebro (Tanda 0),
  probar en la Tanda 1, R12 en la corrida final y etapa 7 → `today's plan/reagendar-con-otro-dentista.md`,
  `## Próximos pasos`, pasos 4 y 5.
- Precio "desde…hasta", "a evaluar" y clínicas que no dan precios por chat (12/11, opus2):
  base, `Consultar precios` (publicado) y Cerebro v45 en borrador (tanda con reagendar,
  v46), validados. Falta: la prueba con el bot (prueba general), C4 (línea "Precios:"
  en `L.datos`, antes de una clínica `no_mostrar`), etapas 5-7 →
  `today's plan/precios-rango-y-sin-precios.md`, `## Avance de la construcción`.
- Esquema (15/11): `esquema-base.sql` y la base de pruebas ya tienen las tablas de obra
  social, asignación y recuperación. Hashes comprobados el 15/11: la 0003 se registró ese
  día (faltaba) y la 0004 de dentistas está aplicada y commiteada. La parte 9 de E1 (0005)
  ya está en `esquema-base.sql`, sin aplicar → `migraciones/README.md`.
- Con qué dentista se da el turno: `Buscar dentistas a avisar` ya tiene la misma regla en el
  borrador, validado (18/11); falta probarlo (6 casos sin OpenAI, ⚠ mandan envíos de verdad:
  contactos de prueba) y publicarlo con OK. También: módulo del prompt, B1-B8; la D14 no
  traba. Sin documentar: `Traer contexto de turno` y `Armar contexto de turno` (etapa 7 de
  `obra-social.md`) → `today's plan/asignar-dentista.md`, `## Próximos pasos`, punto 7.
- 🟠 2, fotos en recepción: **DESCARTADO** (Dueño, 01/12) → `today's plan/fotos-en-recepcion.md`.
- BSUID: entra **solo si es necesario** (Dueño, 01/12); decidirlo con el relevamiento de
  `today's plan/lecciones-agentkit.md`, `## Próximos pasos` 1 (falta la versión de Chatwoot).
- Paso 46 de stock: 6 crons en borrador y apagados, revisados el 18/11; antes de publicar,
  3 campos de `consultorios` y decidir el 4b → `today's plan/control-de-stock.md`, buscar
  "paso 46" (puntos 3 y 4b); ver si sigue el retest de `🟡 Pendiente (2026-09-28)`.
- BSUID (pacientes sin teléfono) → `today's plan/lecciones-agentkit.md`,
  `## Próximos pasos`, ítem 1.
- Pase a producción y plan B si falla OpenAI → `today's plan/pase-a-produccion.md`,
  `## Próximos pasos` y decisión 8.
- Integrador de WhatsApp: Dueño lo quiere **al final**, cuando todo esté probado en su
  instancia de Evolution → `today's plan/integrador-whatsapp.md`; Evolution se sostiene
  con una sesión importada → `today's plan/reconexion-evolution-passkey.md`.
- Piezas previas de la instalación → `today's plan/manual-instalacion.md`, `## Parte 0`.
- DEV + ensayo, en pausa hasta 1-2 semanas antes de la salida; de ahí depende el tema
  22 → `today's plan/armar-dev-y-ensayo.md`, `## Próximos pasos`, paso 3.
- Auditoría en la nube → `today's plan/auditoria-nocturna.md`, `## Etapa 2`, escalones 5
  y 6.
- Mods: sale en el uso diario; faltan la prueba real de `/pasar` y la de `/estado` +
  `/seguir` nuevo (08/11, sesión nueva) → `plan-mods.md`, `## Próximos pasos`, pasos
  16 y 17.

## Prueba general, antes de la salida
**02/12: Tanda 0, Tanda 1 y Tanda Asesor-base hechas** (`pruebas/casos.md`, `## Corridas`). Sigue: tema 11 (b),
obra social `pide` sobre v47 y, al final, la corrida final.
**Reordenada el 01/12 (Dueño):** ya no es una pasada única. `pruebas/orden-prueba-general.md`,
`## 00` (empezar por `### 00.3` y `### 00.4`): lo que no traba se pospone; lo que traba y es solo un
prompt se publica ya y se prueba después. **Tanda 0** = publicar Cerebro v45+v46 con OK + humo de 2
mensajes (necesita D1, D2, D3, D9); luego construir v47 → **Tanda 1** (v45+v46+v47, ~35 mensajes) y
**Tanda Asesor-base** (~24, recomendada, antes de E2); el resto va a la **corrida final**. Detalle de
cada caso: `### 0.x` del mismo archivo. Casos sueltos: `pruebas/casos.md`, `## Prueba general pendiente`.

## De Dueño
- Evolution: borrar el perfil de Chrome de la importación (con **Eliminar**), guardar el
  token de `PruebasDenTech` en Bitwarden y correr `ssh-add -D`. **Nunca "Cerrar sesión" en ese dispositivo** →
  `today's plan/reconexion-evolution-passkey.md`, decisión 7.
- Portugués: que el socio consulte con un dentista de Brasil las preguntas 1, 7 y 8 y
  conteste la 9 → `today's plan/idioma-portugues-switch.md`, `## Preguntas para el socio`;
  lista de términos en `today's plan/idioma-portugues-bloques.md`, `## A confirmar con un dentista de Brasil`.
- Mandar los textos a Twilio y 360dialog → `today's plan/integrador-whatsapp.md`,
  `## Mensajes para pedir las confirmaciones`.
- Documento para los dentistas (documento de Claude; link en `today's plan/reunion-y-salida.md`,
  `## Partes`, fila 2): leído el 14/11 y **desactualizado** (llamada "con Meta", recuperar
  "cobra aparte", stock automático y portugués mal ubicados, "esta semana", preguntas de la
  reunión). Falta que Dueño decida si queda "Preguntas para la reunión" y si queda "desde…hasta";
  después Claude deja los cambios como sugerencias en el documento.
- Lista para vender: corregida el 11/11 y el 14/11 (Dueño decidió: mensajes de WhatsApp
  incluidos en el abono, plazo de 2 a 3 semanas, llamada con nosotros); pasada al socio el
  11/11. Revisión del 14/11: puntos 2-4 confirmados; falta solo el punto 1 (que Dueño lea
  "Funciona hoy") → `Mapa de proyecto/acciones-para-vender.md`, recuadro de arriba.
- Tema 11 (b), la baja de un dentista: plan escrito, revisado y con tus 4 respuestas (18-19/11);
  falta tu OK al plan entero. Se construye después de publicar (a) entero →
  `today's plan/baja-de-dentista.md`, `## Próximos pasos`.
- Responder: ¿va el nombre completo de Dueño en la nota interna del prompt? →
  `today's plan/obra-social.md`, buscar "nombre completo de la ficha".
- Seguridad: export de Bitwarden, logs de sidekiq, 4b y 4c →
  `today's plan/defensa-de-seguridad.md`, "Próximos pasos de la etapa A".
- **Cambiar la contraseña de `claude_pruebas`**, filtrada el 19/10 y el 25/10; después,
  Claude prueba `db.py` y `probar.py` → `today's plan/reunion-y-salida.md`, `## Partes`,
  fila 6.
- Generar una clave de API de n8n nueva: la de `n8n-mcp` quedó a la vista el 15/10.
  Reemplazarla en `~/.codex/config.toml` y donde la use Claude.
- Recarga automática y tope de OpenAI → `today's plan/reduccion-tokens-openai.md`,
  escalón 0.
- Borrar las 3 rutinas apagadas → `today's plan/auditoria-nocturna.md`, `## Etapa 2`,
  escalón 6.
- Limpiezas en n8n, **a mano en la interfaz** (ninguna herramienta puede archivar ni borrar):
  borrar `ZZ Sub prueba` (`htLCDmkOMrhPkFmA`) y archivar `ZZ Prueba reintento`
  (`JrclguBIqG5NFYWB`); sin uso y respaldados en `respaldos-n8n/` (fuera de git). De paso,
  mirar si siguen activos `ZZ Banco Cerebro — herramienta falsa` y `ZZ Probar firma webhook`.
- ⚠ Reconectar en n8n la credencial `Google Calendar account - Agente Rosario` (venció el 26/11;
  la usa el bot). Después Claude lista los "Bloqueado" del 36 con `ZZ Listar eventos calendario`
  (`g9GoRjFoXh3oFDMu`, borrar al terminar) → `pruebas/orden-prueba-general.md`, "Bloqueado".
  Desde 01/12 se hace antes de la **Tanda 1**, no de la Tanda 0 (que no toca Calendar).
- Insumos 20-21: el handoff viejo pedía una limpieza por SQL Editor. Leído el 10/11:
  siguen 20 = 0 y 21 = 10 (los valores de antes de las pruebas), sin listas. Mirar si
  igual hace falta algo más (`Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md`).
- Servidor: ver el disco del VPS y la red (tema 55) →
  `today's plan/hallazgos-documentacion.md`, buscar "red del VPS".
- Copias del repo: re-clonar en las otras y cargar `SUPABASE_PROJECT_REF` en la nube.
- Mail a license@n8n.io, antes de la clínica 2 → `today's plan/manual-instalacion.md`, pieza 0.6.
- Sin decidir: RLS de `n8n_chat_histories` →
  `futuras mejoras/rls-deshabilitado-n8n-chat-histories.md`.
- Credencial de Google en modo Testing, con el pase a producción → `futuras mejoras/google-oauth-produccion.md`.

## Para más adelante
- Hallazgos pospuestos (temas 3, 4, 8, 30, 38 y lo de la 2ª clínica) →
  `today's plan/hallazgos-documentacion.md`, `## Próximos pasos`.
- Banco del Asesor → `today's plan/modelo-por-agente.md`, `## Banco del Asesor`.
- Banco de modelos, escalón 6 → `today's plan/reduccion-tokens-openai.md`, `#### Escalón 6`.
- Skills, etapa B → `today's plan/skills-del-proyecto.md`,
  `### Hoja de ruta del resto del plan`.
- Costo por clínica → `today's plan/costo-por-clinica.md`, `## Próximos pasos`.
- Plan Omega → `today's plan/plan-omega.md`, `## Fase 0`.
- Dentistas por Telegram, sin decidir → `futuras mejoras/telegram-para-dentistas.md`.
- Aviso al sillón del dentista → `futuras mejoras/derivacion-a-dentistas.md`,
  `## Pendiente de diseñar (2026-10-28)`.
