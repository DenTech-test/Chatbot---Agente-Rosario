> **Tamaño:** M · **Construye:** Codex · **Etapa actual:** 1. Planificar (29/10: diseño con decisión tomada; falta revisión de Codex y OK de Dueño)
> - [ ] 1 Planificar (falta: revisión de Codex, OK de Dueño)
> - [ ] 2 Construir · [ ] 3 Validar · [ ] 4 Probar · [ ] 5 Monitorear
> - [ ] 6 Corregir (ronda —) · [ ] 7 Cerrar y aprender
> **Workflows del encargo:** `Reagendar turno` (`ffX2QZ5G98mx0J4U`, `updatedAt` 2026-10-28T02:48:35.015Z) · `Cerebro del agente` (`5ap95dap1xBGUVTw`, solo prompt y la tool `Call 'Reagendar turno'`). Se usan sin cambios `Agendar turno` (`mzjO31ZGj9opz0d4`) y `Cancelar turno` (`PG4C3sSwatVgIMjx`). Los `updatedAt` se re-listan al arrancar la etapa 2.

# Reagendar un turno pasándolo a otro dentista

## Contexto

Salió en la revisión de Codex de `obra-social.md` / `asignar-dentista.md`
(29/10, punto 4) y lo confirmé leyendo n8n el mismo día. **Es un problema
que ya existe hoy**, no lo trae la tanda nueva.

- El prompt del Cerebro, pipeline 4, paso 5: si la hora nueva está ocupada,
  hace el chequeo cruzado con los otros dentistas y ofrece todo junto ("a
  las 17 con Dentista A no hay, pero está Dentista B").
- `Reagendar turno` recibe solo `cliente_id`, `turno_id`, `nueva_fecha` y
  `nueva_hora_inicio`. `Revalidar slot libre` revisa con
  `$('Traer turno').item.json.dentista_id` (el dentista original) y
  `Actualizar turno` cambia solo fecha y horas.

Ejemplo: Juan tiene turno con Dentista A el martes a las 10 y pide pasarlo
al jueves a las 17. Dentista A está ocupado, el bot ofrece "las 17 con
Dentista B" y Juan dice "dale". La herramienta revisa las 17 del jueves
**con Dentista A**, ve que está ocupado y vuelve "ese horario ya no está
disponible": el bot se disculpa por algo que él mismo ofreció. No vi una
ejecución real con este caso; sale de cómo está armado el workflow.

**Mientras tanto** (decidido el 29/10 con Dueño): en la tanda de obra
social + asignar dentista, el pipeline 4 deja de ofrecer otro dentista
(`obra-social.md`, `## Encargo conjunto`, paso 5). Este plan es el arreglo
completo, para después.

## Alcance

- Entra: que el paciente pueda mover su turno a otro dentista desde el
  chat, con un solo "sí"; los dos dentistas avisados; los dos calendarios
  bien; la renegociación cerrada si venía de un bloqueo.
- No entra: lo mismo del lado del dentista (`Reagendar turno (dentista)`);
  cambiar de tratamiento al reagendar.

## Decisiones (con el porqué)

### 1. Pasar a otro dentista = sacar el turno nuevo y cancelar el viejo, dentro de `Reagendar turno`

Con un input nuevo opcional `nuevo_dentista_id` (string, vacío = como hoy):
si viene y es distinto del dentista del turno, el workflow llama a
`Agendar turno` (mismo paciente y tratamiento, el dentista nuevo, la fecha
y hora nuevas) y, **solo si salió bien**, llama a `Cancelar turno` con el
viejo. Si no viene, el camino de hoy queda igual.

Por qué, frente a cambiar el `dentista_id` del mismo turno:
- El evento de Calendar vive en el calendario del dentista viejo.
  `Sincronizar turno con Calendar` solo conoce el calendario del dentista
  actual: un `PATCH` con el id del evento viejo en el calendario nuevo
  falla. Habría que borrar en uno y crear en otro, y deshacer todo eso si
  algo falla a mitad de camino.
- `Agendar turno` y `Cancelar turno` ya revalidan el horario, sincronizan
  Calendar, avisan al dentista y dejan el historial en `turnos_eventos`.
  Se reusan tal cual, sin tocarlos.
- El orden (primero sacar, después cancelar) hace que si algo falla el
  paciente nunca se quede sin turno: lo peor es tener los dos un momento.

### 2. Si se saca el nuevo pero falla cancelar el viejo

El workflow reintenta la cancelación (los reintentos que ya tiene
`Cancelar turno`) y, si igual falla, avisa por Telegram (mismo canal que
"Falló la sincronización con Calendar") y le devuelve al bot `ok: true`
con `aviso: 'quedaron_dos_turnos'`. El bot le dice al paciente que el turno
nuevo quedó y que el viejo lo da de baja la clínica.

Por qué: el turno nuevo existe de verdad; decir "no se pudo" sería falso
(patrón "error no capturado tira la respuesta"). Que queden dos turnos es
raro y lo arregla una persona con el aviso.

### 3. El bot lo pide con un solo "sí"

Pipeline 4, paso 6: "¿te paso el turno del martes 10 con Dentista A al
jueves 17 con Dentista B?". Con el "sí", una sola llamada a `Reagendar
turno` con `nuevo_dentista_id`. El paso 5 vuelve a ofrecer otros dentistas
(y en `mismo_dentista`, en el orden de la decisión 4 de
`asignar-dentista.md`).

### 4. Los avisos

Salen solos de las dos llamadas: el dentista nuevo recibe "sacó turno con
vos" (`Agendar turno`) y el viejo "canceló su turno" (`Cancelar turno`), con
la regla de las 24 h de `Avisar cambio al dentista`. Queda como mejora
opcional que el mensaje diga "lo pasó a Dentista B"; no hace falta para
que funcione.

### 5. Renegociación

Si el turno viejo tenía una renegociación `pendiente` (bloqueo del
dentista), `Cancelar turno` ya la resuelve o hay que cerrarla igual que
hoy hace `Cerrar renegociación si corresponde`. **A verificar en la
revisión:** qué hace `Cancelar turno` con una renegociación pendiente y
qué `motivo` devuelve.

## Encargo (borrador; se completa después de la revisión de Codex)

1. **`Reagendar turno`:** input nuevo `nuevo_dentista_id` (string). Después
   de `¿Turno es futuro?` (rama true), un If `¿Cambia de dentista?`
   (`nuevo_dentista_id` no vacío y distinto de `Traer turno.dentista_id`):
   - false → `Revalidar slot libre` (camino de hoy, sin cambios);
   - true → `Call 'Agendar turno'` (Execute Workflow, `waitForSubWorkflow`
     true, inputs `cliente_id`, `dentista_id` = nuevo, `tratamiento_id` de
     `Traer turno`, `fecha` y `hora_inicio` nuevas) → If `¿Agendó?`
     (`disponible === true`) → true: `Call 'Cancelar turno'` (turno viejo) →
     If `¿Canceló?` → true: respuesta `{ disponible: true, mensaje, turno_id
     nuevo, dentista_id nuevo }`; false: Telegram + respuesta con `aviso:
     'quedaron_dos_turnos'`. `¿Agendó?` false: devolver tal cual la
     respuesta de `Agendar turno` (por ejemplo "ese horario ya no está
     disponible"), sin cancelar nada.
   - El camino nuevo tiene que terminar siempre en un nodo con respuesta
     (patrón del sub-workflow sin respuesta) y quedar abajo en el lienzo de
     cualquier rama paralela (memoria de ramas por posición).
2. **Cerebro:** `Call 'Reagendar turno'` suma `nuevo_dentista_id` con
   `$fromAI(..., 'string', '')`. Prompt (Claude): pipeline 4, pasos 5-7 y la
   descripción de la tool.

## Verificación (borrador)

Sin OpenAI (`ZZ Probar sub-workflow` sobre `Reagendar turno`):
- R1 sin `nuevo_dentista_id` → igual que hoy (casos de `casos.md`).
- R2 con otro dentista libre → turno nuevo confirmado con ese dentista,
  evento en su calendario, viejo cancelado y su evento borrado, avisos a
  los dos (si caen en 24 h).
- R3 con otro dentista ocupado → "no disponible", el viejo sigue igual.
- R4 con el mismo dentista en `nuevo_dentista_id` → camino de hoy.
- R5 falla forzada de la cancelación → Telegram + `quedaron_dos_turnos`.
- R6 turno viejo con renegociación pendiente → queda resuelta.

Con OpenAI (prueba general): Juan mueve su turno a otra hora que solo tiene
otro dentista, dice "sí" una vez, y queda con el nuevo; reagendar común
(mismo dentista) igual que hoy; los críticos 2-3 veces.

## Próximos pasos

1. Revisión de Codex (alto, solo lectura), después de la tanda de obra
   social + asignar dentista (toca el mismo pipeline 4 del Cerebro).
2. OK de Dueño.
3. Construir y probar. Al publicarlo, el pipeline 4 vuelve a ofrecer otros
   dentistas.
