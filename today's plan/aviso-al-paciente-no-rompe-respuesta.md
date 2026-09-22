# Aviso al paciente no debe romper la respuesta de éxito

## Contexto
Durante el retest end-to-end del 2026-09-16 (bloqueo de agenda, caso 5) se
confirmó que un fallo en la cadena de "avisar al paciente / guardar
historial" de los 3 flujos "Agendar/Cancelar/Reagendar turno (dentista)"
tira toda la ejecución del sub-workflow a `error`, aunque el nodo de
respuesta de éxito (`Responder éxito` / `Responder cancelación confirmada`)
ya haya corrido en paralelo con su dato listo. Como estos flujos se llaman
como sub-workflow/tool desde "Asesor dentista", ese error se propaga como
excepción al `AI Agent`, que le dice al dentista que la operación falló
aunque en realidad sí se haya hecho (turno movido/cancelado/agendado y
sincronizado con Calendar). Confirmado en vivo con el bug de
`$json.conversationId` en "Reagendar turno (dentista)" (ejecuciones 8464/
8465): el turno se movió y sincronizó bien, pero el bot respondió "Sigue sin
poder reprogramarse... el turno permanece sin cambios".

## Decisiones (con el porqué)

### 1. Marcar "On Error: Continue" en toda la cadena de aviso/historial de los 3 flujos
En los 3 flujos, cambiar en la pestaña "Settings" de cada nodo de la cadena
de aviso al paciente / guardado de historial la opción "On Error" de su
default ("Stop Workflow") a "Continue".

**Por qué**: los 3 flujos ya tienen, por diseño, un nodo de respuesta que
corre en paralelo a esa cadena y no depende de ella — la cadena de aviso es
un efecto secundario "best effort" (avisar por Chatwoot, guardar el
historial de conversación), no parte de la operación central. "Continue"
evita que un problema ahí (Chatwoot caído, red, un bug de datos como el de
hoy) le mienta al dentista sobre el resultado real de su pedido.

## Nodos, parámetros, credenciales y servicios definidos

### Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`)
Cadena en paralelo a `Responder éxito` (arranca en la salida `true` de
`¿Sync exitosa?`):
- Traer datos de contacto
- Buscar contacto en Chatwoot (agendar dentista)
- Buscar conversación vigente (agendar dentista)
- Preparar mensaje de agendado
- Avisar al paciente (agendar dentista)
- Guardar aviso en historial (agendar dentista)

En cada uno: pestaña **Settings** → campo **On Error** → "Stop Workflow" →
**"Continue"**.

### Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`)
Cadena en paralelo a `Call 'Sincronizar turno con Calendar'` (arranca en la
salida de `Update rows in a table`):
- Buscar contacto en Chatwoot (cancelar dentista)
- Buscar conversación vigente (cancelar dentista)
- Preparar mensaje de cancelación
- Avisar al paciente (cancelar dentista)
- Guardar aviso en historial (cancelar dentista)

Mismo cambio: **Settings → On Error → Continue** en cada uno.

### Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`)
Cadena en paralelo a `Responder éxito` (arranca en la salida `true` de
`¿Sync exitosa?`):
- Buscar contacto en Chatwoot (reagendar dentista)
- Buscar conversación vigente (reagendar dentista)
- Preparar mensaje de reagendado
- Avisar al paciente (reagendar dentista)
- Guardar aviso en historial (reagendar dentista)

Mismo cambio: **Settings → On Error → Continue** en cada uno.

## Próximos pasos
1. Abrir cada uno de los 3 flujos en n8n.
2. Para cada nodo listado arriba, abrir su panel → pestaña "Settings" →
   cambiar "On Error" de "Stop Workflow" a "Continue".
3. Guardar (los 3 flujos ya están activos, solo se editan nodos existentes).
4. Correr la verificación de abajo en los 3.

## Verificación
- Forzar a propósito un fallo en el tramo de aviso (ej. desconectar
  momentáneamente la credencial de Chatwoot, o cualquier dato que rompa
  `Guardar aviso en historial`) y confirmar que: (a) el turno igual se
  agenda/cancela/reagenda y sincroniza con Calendar, (b) el bot le responde
  al dentista el mensaje de éxito normal (no "no se pudo"), (c) la ejecución
  del sub-workflow en n8n termina en `success` (no `error`), aunque el nodo
  de aviso individual muestre su propio error interno.
- Repetir sin forzar ningún fallo (camino feliz) y confirmar que el aviso al
  paciente y el guardado en historial siguen funcionando igual que antes
  (que "Continue" no rompe el camino normal).
