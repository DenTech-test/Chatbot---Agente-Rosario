# Handoff: qué falta (actualizado 2026-11-09)

Es un índice: cada línea dice qué falta y dónde está el detalle. **Antes de trabajar
un tema, abrir el plan y la sección que indica.** Lo hecho no va acá: va a
`pickup/handoff/archivo/AAAA-MM-DD.md`. Tope: 150 líneas. Reglas en AGENTS.md,
"Pickup/Handoff".

## Sigue
1. **Portugués para el socio — PRUEBAS, no traba la salida:** escalón 3 ✅ (09/11). 4a
   (columna + 9 workflows, sin Cerebro ni Asesor): 6 avisos publicados; `Stock`,
   `Renegociación de turno` y `Detectar turnos afectados` en borrador, falta probarlos con
   OpenAI y publicarlos → `today's plan/idioma-portugues-switch.md`,
   `### Resultado de la prueba sin crédito`. Tanda abierta: no editar esos 3 en n8n.
   Después: 4a-2 cuando se publique el 🟠 4 y 4b tras la prueba general (decisiones 20 y 22).
2. **🟠 4: correr los casos 1-10 el próximo día hábil, entre las 10 y las 19.** Ya está
   publicado sin probar en `Agendar turno` (07/11); los otros 4 workflows siguen en
   borrador → `today's plan/arreglos-auditoria-26-10.md`, `## Próximos pasos`, pasos 0 y 1.
3. **Evolution reconectada (09/11), falta cerrarla desde el 11/11:** casos 1-6 ✅; si no
   hubo avisos de WhatsApp en 48 h, etapa 7 (documentar `Switch1` y cerrar el plan) →
   `today's plan/reconexion-evolution-passkey.md`, `## Cierre (etapa 7)`. Junto con eso,
   marcar hecho el mensaje real de stock (ejecuciones 20503-20507) →
   `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`,
   `### Próximos pasos de la Parte 2`, paso 7.

## Abierto, con plan
- Del 2b del portugués, para otros planes: `Call 'Guardar obra social'` desconectado
  en el borrador del Cerebro (confirmar en `obra-social.md` antes de la prueba
  general) y el reintento del Cerebro, código que no corre (pasar a
  `hallazgos-documentacion.md`) → `today's plan/idioma-portugues-switch.md`,
  `### Resultado del 2b`, "Para otros planes".
- Tanda 1 de turnos: falta la etapa 7 → `today's plan/turnos-antes-de-salida.md`,
  `## Próximos pasos`, paso 3.
- Triage: faltan las tandas 2, 4 y 5 → `today's plan/triage-pendientes-2026-10-29.md`,
  `## 5. Tandas propuestas`.
- Obra social: los valores ya están (06/11); la parte B va en la prueba general, con
  el SQL y el Cerebro v44 → `today's plan/obra-social.md`, `## Próximos pasos`, pasos
  2 y 4.
- Reagendar con otro dentista: falta el OK de Dueño al encargo; espera el 🟠 4 →
  `today's plan/reagendar-con-otro-dentista.md`, `## Próximos pasos`.
- Con qué dentista se da el turno: confirmar qué quedó hecho; la clínica todavía no
  contestó la D14 del cuestionario (no traba) → `today's plan/asignar-dentista.md`,
  `## Próximos pasos`.
- 🟠 2, fotos en recepción: falta el OK de Dueño; no entra en la versión de obra social
  (Dueño, 06/11) → `today's plan/fotos-en-recepcion.md`, `## Próximos pasos`.
- 🟠 6, lista de compra: faltan las etapas 5 y 7 →
  `today's plan/lista-de-compra-marca-tarde.md`, `## Próximos pasos`.
- Paso 46 de stock: los 6 crons siguen en borrador y apagados →
  `today's plan/control-de-stock.md`, buscar "paso 46". Ver también si sigue el retest
  de `🟡 Pendiente (2026-09-28)`.
- BSUID (pacientes sin teléfono) → `today's plan/lecciones-agentkit.md`,
  `## Próximos pasos`, ítem 1.
- Caso 8 de los audios y archivar → `today's plan/respuesta-rapida-dentista.md`,
  `## Verificación`, fila 8.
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
Junta todo lo que falta probar con crédito de OpenAI (recuperar pacientes, firma,
avisos, "estoy demorado", Cerebro con Luna, obra social) → `pruebas/casos.md`,
`## Prueba general pendiente`; orden en `pruebas/orden-prueba-general.md`.
Hasta entonces, nadie edita el prompt del Cerebro ni el del Asesor.

## De Dueño
- **🔴 Reconectar en n8n la credencial `Google Calendar account - Agente Rosario`** (09/11):
  venció y ningún flujo puede crear eventos. Traba los casos del 🟠 4 →
  `today's plan/arreglos-auditoria-26-10.md`, `## Próximos pasos`, corrida parcial del 09/11.
- Evolution: borrar el perfil de Chrome de la importación (con **Eliminar**), guardar el
  token de `PruebasDenTech` en Bitwarden, correr `ssh-add -D` y avisar si WhatsApp
  restringe la cuenta hasta el 11/11. **Nunca "Cerrar sesión" en ese dispositivo** →
  `today's plan/reconexion-evolution-passkey.md`, decisión 7.
- Portugués: que el socio consulte con un dentista de Brasil las preguntas 1, 7 y 8 y
  conteste la 9 → `today's plan/idioma-portugues-switch.md`, `## Preguntas para el socio`;
  lista de términos en `today's plan/idioma-portugues-bloques.md`, `## A confirmar con un dentista de Brasil`.
- Mandar los textos a Twilio y 360dialog → `today's plan/integrador-whatsapp.md`,
  `## Mensajes para pedir las confirmaciones`.
- Revisar el documento para los dentistas → `today's plan/reunion-y-salida.md`,
  `## Partes`, fila 2.
- Lista para vender (revisar y pasar al socio) y tema 11 (decisiones) →
  `today's plan/ideas-de-reuniones.md`, `## Próximos pasos`, pasos 5 y 6.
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
- Limpiezas en n8n: borrar `ZZ Sub prueba` y archivar `ZZ Prueba reintento`
  (`JrclguBIqG5NFYWB`).
- Eventos "Bloqueado" del calendario del 36 → `pruebas/orden-prueba-general.md`, buscar
  "Bloqueado".
- Chatwoot: sacar las etiquetas `prueba` y `necesita-dentista` de la conversación 136;
  en la 7, sacar `prueba` si la tiene.
- Insumos 20-21: el handoff viejo pedía una limpieza por SQL Editor, y
  `today's plan/lista-de-compra-marca-tarde.md` dice que quedaron como estaban. Mirar si
  sigue haciendo falta.
- Servidor: ver el disco del VPS y la red (tema 55) →
  `today's plan/hallazgos-documentacion.md`, buscar "red del VPS".
- Copias del repo: re-clonar en las otras y cargar `SUPABASE_PROJECT_REF` en la nube.
- Mail a license@n8n.io, antes de la clínica 2 → `today's plan/manual-instalacion.md`,
  pieza 0.6.
- Sin decidir: RLS de `n8n_chat_histories` →
  `futuras mejoras/rls-deshabilitado-n8n-chat-histories.md`.
- Credencial de Google en modo Testing, va con el pase a producción →
  `futuras mejoras/google-oauth-produccion.md`.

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
