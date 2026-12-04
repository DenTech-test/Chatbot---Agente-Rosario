# Handoff: qué falta (actualizado 2026-12-03)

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
3. **Obra social `pide` + C4 (Cerebro v48), preparado sin construir (02/12):** H1 ✅ (03/12: los 3
   sub-workflows publicados y probados). Falta que Dueño decida los arreglos P y Q (H2, H3); después
   construye Codex → `today's plan/obra-social.md`, `## Encargo `pide` sobre v47`; textos en
   `respaldos-n8n/pide-v48-2026-12-02/`.
4. **Tema 11 (b), baja de un dentista:** 5 frenos publicados y probados sin OpenAI (02/12); `Procesar
   bajas de dentistas` inactivo. Falta B13, B18 (con `pide`), B9 y B17 enteros, los de OpenAI (corrida
   final) y etapa 7 → `today's plan/baja-de-dentista.md`, `### Resultados de las fases C y D`.
5. **Tema 11 (a):** publicado; para cerrar solo falta la corrida final (en pausa) →
   `today's plan/dentistas-desde-la-base.md`, encabezado.

## Abierto, con plan
- Historias clínicas (L): E1 aplicada (0005, 02/12); ensayo, B y C ✅ salvo C3 (volver a aplicar la
  0005: pide OK). Sigue: C3, monitorear y decidir si se revoca `service_role`; faltan la consulta
  legal corta y que el socio confirme la demanda → `today's plan/historias-clinicas-e1.md`,
  `## Próximos pasos`, y `today's plan/historias-clinicas.md`, `## Consulta legal corta`.
- **Idea nueva (03/12), para retomar más tarde, no se trabaja ahora:** en el panel, la ficha del
  paciente mostraría sus versiones anteriores con qué cambió entre una y otra, un resumen corto
  para el dentista y el porqué de lo decidido. Hay 4 decisiones de Dueño y 16 hallazgos de una
  revisión adversarial **sin decidir** (1-4 antes de E2: vigencia con firma, identidad, memoria del
  chat, listas del odontograma). Idea → `futuras mejoras/historial-clinico-dashboard-y-asesor.md`,
  `## Actualización 2026-12-03`; hallazgos → `today's plan/historias-clinicas.md`,
  `## Revisión adversarial del 03/12` (y decisión 16).
- Triage: faltan las tandas 4 (2ª clínica) y 5 (`google-oauth-produccion`, con el pase a
  producción); la 2 (fotos) queda para después → `today's plan/triage-pendientes-2026-10-29.md`,
  `## 5. Tandas propuestas`.
- Reagendar con otro dentista: partes A y B publicadas y probadas (02/12). Falta R12 (corrida final,
  con `pide`) y etapa 7 → `today's plan/reagendar-con-otro-dentista.md`, `## Próximos pasos`, pasos 4 y 5.
- Precio "desde…hasta" y clínicas sin precios por chat: publicado y probado en la Tanda 1 (02/12).
  Falta C4 (va con `pide`), P0-P13 y P22/P23 (corrida final) y etapa 7 →
  `today's plan/precios-rango-y-sin-precios.md`, `### Encargo C4` y `## Avance de la construcción`.
- Esquema: migraciones 1 a 6 aplicadas (0005 y 0006, 02/12) y en `esquema-base.sql` → `migraciones/README.md`.
- A evaluar (03/12, no es un error): un turno cancelado conserva su `google_event_id` después de que
  `Sincronizar turno con Calendar` borra el evento → `today's plan/obra-social.md`, `### Resultado de publicar H1`.
- Con qué dentista se da el turno: `Buscar dentistas a avisar` probado (6/6) y publicado (02/12). Falta
  documentarlo, y `Traer`/`Armar contexto de turno` (después de `pide`, que los cambia); D14 no traba →
  `today's plan/asignar-dentista.md`, `## Próximos pasos`, punto 7; `obra-social.md`, etapa 7.
- 🟠 2, fotos en recepción: **DESCARTADO** (Dueño, 01/12) → `today's plan/fotos-en-recepcion.md`.
- BSUID: entra **solo si es necesario** (Dueño, 01/12); nodos relevados del todo (02/12). Falta la
  versión de Chatwoot (Dueño) y probar un webhook en DEV → `today's plan/lecciones-agentkit.md`, `## Próximos pasos` 1.
- Paso 46 de stock: 6 crons en borrador y apagados, revisados el 18/11; antes de publicar,
  3 campos de `consultorios` y decidir el 4b → `today's plan/control-de-stock.md`, buscar
  "paso 46" (puntos 3 y 4b); ver si sigue el retest de `🟡 Pendiente (2026-09-28)`.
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
**⛔ Corrida final EN PAUSA (Dueño, 02/12): no correrla hasta nuevo aviso suyo.** Las pruebas con OpenAI
de cada tema esperan ahí. Orden y casos: `pruebas/orden-prueba-general.md`, `## 00` y `### 0.x`;
casos sueltos: `pruebas/casos.md`, `## Prueba general pendiente`.

## De Dueño
- Evolution: borrar el perfil de Chrome de la importación (con **Eliminar**), guardar el
  token de `PruebasDenTech` en Bitwarden y correr `ssh-add -D`. **Nunca "Cerrar sesión" en ese dispositivo** →
  `today's plan/reconexion-evolution-passkey.md`, decisión 7.
- Portugués: que el socio consulte con un dentista de Brasil las preguntas 1, 7 y 8 y
  conteste la 9 → `today's plan/idioma-portugues-switch.md`, `## Preguntas para el socio`;
  lista de términos en `today's plan/idioma-portugues-bloques.md`, `## A confirmar con un dentista de Brasil`.
- Mandar los textos a Twilio y 360dialog → `today's plan/integrador-whatsapp.md`,
  `## Mensajes para pedir las confirmaciones`.
- Documento para los dentistas: puesto al día con 21 sugerencias (03/12). Falta que Dueño lea, acepte
  y lo pase a limpio; antes de mandarlo, garantizar los precios nuevos (comentario en el documento) →
  `today's plan/reunion-y-salida.md`, `## Partes`, fila 2.
- Cuestionario para otras clínicas: versión sin hacer (7 cambios anotados, uno lo decide Dueño:
  lista de tratamientos en blanco o modelo) → `today's plan/cuestionario-clinica.md`,
  `### Pendiente: versión para otras clínicas`.
- Lista para vender: corregida el 11/11 y el 14/11 (Dueño decidió: mensajes de WhatsApp
  incluidos en el abono, plazo de 2 a 3 semanas, llamada con nosotros); pasada al socio el
  11/11. Revisión del 14/11: puntos 2-4 confirmados; falta solo el punto 1 (que Dueño lea
  "Funciona hoy") → `Mapa de proyecto/acciones-para-vender.md`, recuadro de arriba.
- Tema 11 (b): decidir si B13 se prueba con un dentista temporal, y cómo se carga una baja real en
  producción (SQL Editor del técnico, recomendado, o permiso a `db.py`) → `today's plan/baja-de-dentista.md`, "Medición".
- Responder: ¿va el nombre completo de Dueño en la nota interna del prompt? →
  `today's plan/obra-social.md`, buscar "nombre completo de la ficha".
- Seguridad: export de Bitwarden, logs de sidekiq, 4b y 4c →
  `today's plan/defensa-de-seguridad.md`, "Próximos pasos de la etapa A".
- **Cambiar la contraseña de `claude_pruebas`**, filtrada el 19/10 y el 25/10; después,
  Claude prueba `db.py` y `probar.py` → `today's plan/reunion-y-salida.md`, `## Partes`,
  fila 6.
- `.mcp.json`: volver a poner `${N8N_API_URL}` y `${N8N_API_KEY}` (hoy tiene los valores reales, **no
  commitear**). Reconectar `n8n-mcp` con `/mcp`: la clave nueva ya está en `~/.claude.json` y Codex.
- Recarga automática y tope de OpenAI → `today's plan/reduccion-tokens-openai.md`,
  escalón 0.
- Borrar las 3 rutinas apagadas → `today's plan/auditoria-nocturna.md`, `## Etapa 2`,
  escalón 6.
- Limpiezas en n8n, **a mano en la interfaz** (ninguna herramienta puede archivar ni borrar):
  borrar `ZZ Sub prueba` (`htLCDmkOMrhPkFmA`) y archivar `ZZ Prueba reintento`
  (`JrclguBIqG5NFYWB`); sin uso y respaldados en `respaldos-n8n/` (fuera de git). Siguen
  activos (02/12) `ZZ Banco Cerebro — herramienta falsa` y `ZZ Probar firma webhook`.
- Calendario del 36: borrar los 72 "Bloqueado" viejos (07/10 al 24/11, ejec. 23109) y después
  `ZZ Listar eventos calendario` (`g9GoRjFoXh3oFDMu`) → `pruebas/orden-prueba-general.md`, "Bloqueado".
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
