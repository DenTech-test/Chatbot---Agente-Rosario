# Handoff: qué falta (actualizado 2026-11-14)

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
2. **Evolution reconectada (09/11), falta cerrarla desde el 11/11 ~16:11 UTC:** casos 1-7 ✅
   (10/11 reconfirmada: `connected`, texto entró y respuesta llegó); solo falta el 8; si no
   hubo avisos de WhatsApp en 48 h, etapa 7 (documentar `Switch1` y cerrar el plan) →
   `today's plan/reconexion-evolution-passkey.md`, `## Cierre (etapa 7)`. Junto con eso,
   marcar hecho el mensaje real de stock (ejecuciones 20503-20507) →
   `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`,
   `### Próximos pasos de la Parte 2`, paso 7.

## Abierto, con plan
- Historias clínicas (14/11, plan nuevo, tamaño L): orden confirmado (E0 → E1 base → E2
  Asesor con datos de prueba → E3 panel mínimo → revisión legal → datos reales). Falta el OK
  de Dueño al borrador de esquema y a las 15 decisiones, hacer la consulta legal corta
  (las 5 preguntas ya están escritas, falta anotar las respuestas) y que el socio confirme
  la demanda → `today's plan/historias-clinicas.md`, `## Consulta legal corta` y
  `## Próximos pasos`.
- Triage: faltan las tandas 4 (2ª clínica) y 5 (`google-oauth-produccion`, con el pase a
  producción); la 2 (fotos) queda para después → `today's plan/triage-pendientes-2026-10-29.md`,
  `## 5. Tandas propuestas`.
- Obra social: la parte B (`pide`) va en el tramo 2 de la pasada única →
  `pruebas/orden-prueba-general.md`, `### 0.4`.
- Reagendar con otro dentista (12/11, opus1): parte A publicada y monitoreada; parte B
  (Cerebro v46) validada en el borrador, junto con precios v45. Falta: prueba general +
  R12, publicar el Cerebro y etapa 7 → `today's plan/reagendar-con-otro-dentista.md`,
  `## Próximos pasos`, pasos 4 y 5.
- Precio "desde…hasta", "a evaluar" y clínicas que no dan precios por chat (12/11, opus2):
  base, `Consultar precios` (publicado) y Cerebro v45 en borrador (tanda con reagendar,
  v46), validados. Falta: la prueba con el bot (prueba general), C4 (línea "Precios:"
  en `L.datos`, antes de una clínica `no_mostrar`), etapas 5-7 →
  `today's plan/precios-rango-y-sin-precios.md`, `## Avance de la construcción`.
- `config/esquema-base.sql` y la instalación de `claude_pruebas` no tienen
  `obra_social_ajustes`, `asignacion_ajustes` ni las tablas de recuperación (visto el
  12/11) → `today's plan/precios-rango-y-sin-precios.md`, "Visto de paso".
- Con qué dentista se da el turno: confirmar qué quedó hecho; la clínica todavía no
  contestó la D14 del cuestionario (no traba) → `today's plan/asignar-dentista.md`,
  `## Próximos pasos`.
- 🟠 2, fotos en recepción: **para después, no es prioridad** (Dueño, 10/11); el plan
  quedó desactualizado (`updatedAt`, v42), revisarlo al retomarlo →
  `today's plan/fotos-en-recepcion.md`, `## Próximos pasos`.
- Paso 46 de stock: los 6 crons siguen en borrador y apagados →
  `today's plan/control-de-stock.md`, buscar "paso 46". Ver también si sigue el retest
  de `🟡 Pendiente (2026-09-28)`.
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
**⚠ En pausa por fondos:** se corre cuando Dueño recargue OpenAI (US$10, tope US$15).
**Armada para correr de una vez (12/11):** `pruebas/orden-prueba-general.md`,
`## 0. Pasada única` (empezar por `### 0.1` y `### 0.2`). Decidido por Dueño: el Cerebro
v45+v46 se publica **al arrancar** (la bandeja solo habla con el publicado) y obra social
`pide` va en un tramo 2 con una segunda publicación. Ya incluye audios, horario pasado,
"se acaba", precios P15-P21/P24, reagendar con otro dentista, R12 y el orden de tus
limpiezas previas. Casos sueltos: `pruebas/casos.md`, `## Prueba general pendiente`.

## De Dueño
- Evolution: borrar el perfil de Chrome de la importación (con **Eliminar**), guardar el
  token de `PruebasDenTech` en Bitwarden, correr `ssh-add -D` y avisar si WhatsApp
  restringe la cuenta hasta el 11/11. **Nunca "Cerrar sesión" en ese dispositivo** →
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
  11/11. Falta el tema 11 (decisiones) y la revisión de Dueño →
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
- Limpiezas en n8n, **a mano en la interfaz** (ninguna herramienta puede archivar ni borrar):
  borrar `ZZ Sub prueba` (`htLCDmkOMrhPkFmA`) y archivar `ZZ Prueba reintento`
  (`JrclguBIqG5NFYWB`); sin uso y respaldados en `respaldos-n8n/` (fuera de git). De paso,
  mirar si siguen activos `ZZ Banco Cerebro — herramienta falsa` y `ZZ Probar firma webhook`.
- Eventos "Bloqueado" del calendario del 36 → `pruebas/orden-prueba-general.md`, buscar
  "Bloqueado".
- Chatwoot: sacar las etiquetas `prueba` y `necesita-dentista` de la conversación 136;
  en la 7, sacar `prueba` si la tiene.
- Insumos 20-21: el handoff viejo pedía una limpieza por SQL Editor. Leído el 10/11:
  siguen 20 = 0 y 21 = 10 (los valores de antes de las pruebas), sin listas. Mirar si
  igual hace falta algo más (`Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md`).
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
