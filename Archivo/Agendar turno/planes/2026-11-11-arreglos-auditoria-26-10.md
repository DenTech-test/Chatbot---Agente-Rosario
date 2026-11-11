> **Tamaño:** L (5 workflows, 6 nodos) · **Construye:** Codex · **Etapa actual:** 7 Cerrar y aprender ✅ cerrada el 11/11 (documentación al día y plan archivado). Casos 1-10 ✅, los 5 workflows publicados el 09/11 y monitoreo ✅ el 10/11. **(07/11) El cambio C (🟠 4 en `Agendar turno`) ya está publicado sin probar** (salió con la ronda 1 de obra social, versión `1a17130e`); los otros 4 workflows siguen en borrador (ver `## Próximos pasos`, paso 0)
> - [x] 1 Planificar (OK Dueño 2026-10-27; Codex revisó el plan: 7 huecos, ver "Revisión del plan")
> - [x] 2 Construir (Codex, 28/10 02:48 UTC; respaldos `*-2026-10-27-2347.json`; decisiones fuera del encargo: ninguna. updatedAt nuevos: lY33 02:48:37.109Z · dOYq 02:48:23.079Z · mzjO 02:48:34.437Z · ffX2 02:48:35.015Z · 2LPX 02:48:36.278Z) · [x] 3 Validar (vuelta 1: "Coincide", revisor Sonnet, 0 diferencias; también revisó los patrones 15, 28, 39 y 5. `n8n_validate_workflow`: sin errores en los nodos tocados, solo el falso positivo de `typeVersion` en nodos sin cambios; diff contra los respaldos: exactamente los 6 cambios, conexiones/settings/versión publicada iguales) · [x] 4 Probar (inicio 19:22 UTC, 09/11; corrida parcial 17:39 UTC) · [x] 5 Monitorear (Codex, 10/11)
> - [x] 6 Corregir (no hizo falta) · [x] 7 Cerrar y aprender (11/11: documentó Sonnet, un subagente por workflow; revisó Codex en solo lectura: 101 nodos y 99 conexiones, 8 diferencias menores de texto viejo, corregidas; ids de versión publicada de n8n: `1a17130e` Agendar turno, `5efcb4f5` Reagendar turno, `1df35715` Agendar turno (dentista), `593334e9` Reagendar turno (dentista), `49f5a56f` Cancelar turno (dentista); no coinciden con los ids que cita este plan (`02ebaa87`/`5efcb4f5`, `c1539a57`, `d2041147`, `686e7ccf`) y n8n solo guarda una versión por workflow en su historial; no se pudo reconciliar)
> **Workflows del encargo (updatedAt al planificar, 27/10):**
> `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`, 2026-10-25T22:53:39.593Z) ·
> `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`, 2026-10-25T22:53:51.241Z) ·
> `Agendar turno` (`mzjO31ZGj9opz0d4`, 2026-10-25T23:57:13.094Z) ·
> `Reagendar turno` (`ffX2QZ5G98mx0J4U`, 2026-10-25T22:57:52.099Z) ·
> `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`, 2026-10-26T23:27:52.226Z)
> Respaldos de lectura: `respaldos-n8n/<id>-2026-10-27-2322.json` (antes de construir se hace uno nuevo).

# Arreglos 🟠 de la auditoría del 26/10 antes de la prueba general

Pedido: `reunion-y-salida.md`, fila 5 ("antes de la sentada, arreglar los 🟠
1, 3, 4 y 7"). Reporte: `auditoria nocturna/reportes/2026-10-26.md`.

## Contexto: de los cuatro, dos ya no hacen falta

Se leyeron los workflows reales (27/10) y las ejecuciones antes de planificar.

- **🟠 1 ("Avisar demora", `''::time`): ya arreglado.** Lo corrigió la Ronda 1
  de `today's plan/estoy-demorado.md` el 26/10 (el cast va afuera del `CASE`,
  dentro de un `COALESCE`). El borrador de `Avisar demora a pacientes`
  (`Yjdh37M8CtBZx34R`, updatedAt 2026-10-26T18:12:57Z) ya tiene la consulta
  nueva y S1 se repitió en verde (ejec. 18874). La auditoría usó una foto de
  antes del arreglo (el mismo reporte lo avisa en "Límite").
- **🟠 7 ("Enviar recuento" pierde el enlace con el loop): no pasa.** n8n
  enlaza solo la salida de `Agrupar insumos` con el ítem 0 del loop, porque
  todas sus entradas vienen de ese mismo ítem. La ejecución 18183 (22/10, caso
  R1 de la tanda 4) lo muestra: 10 insumos → `Agrupar insumos` sale con
  `pairedItem: {item: 0}`, y `¿Tiene conversación?` y `Guardar recuento en el
  historial` (que leen `$('Loop Over Items1').item`) corrieron bien. Sin cambios.
- **🟠 3 y 🟠 4: confirmados leyendo los nodos.** Son los dos de este plan.

## Decisiones (con el porqué)

1. **🟠 3: copiar en Cancelar y Reagendar (dentista) la expresión que ya usa
   Agendar (dentista)** (tema 52, patrón 39). El dentista se entera de que el
   paciente no recibió el aviso y avisa él. Mismo texto y misma condición, para
   que el Asesor reciba lo mismo en los tres casos. La rama normal conserva el
   texto exacto de hoy, así no cambia nada cuando el aviso sale bien.
2. **🟠 4: el horario que ya pasó cuenta como "ocupado" en la misma consulta
   de `Revalidar slot libre`.** Así cae en la rama que ya existe ("Ese horario
   ya no está disponible") y el agente ofrece otro, como hace hoy con un
   horario tomado. No hace falta un nodo ni un mensaje nuevo. La hora se
   compara en hora de Argentina, igual que el resto de los workflows de turnos.
   Un turno que empieza justo ahora también cuenta como pasado (`<=`).
3. **Agendar y Reagendar del dentista también rechazan un horario que ya
   pasó** (Dueño se inclinó por cerrarlo el 27/10; Claude lo recomendó). El
   sistema ya trata la agenda como solo futura: Reagendar (dentista) no deja
   mover un turno que ya pasó (`es_futuro` en `Traer turno`). Anotar un turno
   ya atendido no es una función pedida ni la usa nada; si algún día hace
   falta, va como función aparte. En cambio, un error de día del agente deja
   un turno en el pasado, crea el evento y le avisa al paciente. El dentista
   que pida una hora pasada recibe el mismo "Ese horario ya no está
   disponible" (no se suma un texto nuevo).

## Encargo para el constructor

**Qué no tocar:** ningún otro nodo, ninguna conexión, ninguna credencial,
ningún setting. No publicar ni ejecutar. Un cambio por nodo con
`n8n-nativo` → `update_workflow` sobre el borrador.

### A. `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`) — 🟠 3

Nodo `Responder éxito` (Set v3.4). Solo cambia el `value` de la asignación
`mensaje` (id `4712f307-cb51-4a2e-b72a-8a04b5fb0cc5`); `disponible` queda en
`true`. Valor nuevo:

```
={{ ($json.enviado === false || $json.error !== undefined) ? 'Turno reagendado con éxito, pero no se pudo avisar al paciente. Decile al dentista que el turno quedó reagendado y que avise él al paciente.' : 'Turno reagendado con éxito' }}
```

### B. `Cancelar turno (dentista)` (`dOYqA4iAM1OVenKT`) — 🟠 3

Nodo `Responder cancelación confirmada` (Set v3.4). Solo cambia el `value` de
la asignación `mensaje` (id `47cbd186-2fe2-45b6-bfae-692fb2558ba7`); `cancelado`
queda en `true`. Valor nuevo (la rama normal conserva el espacio inicial de hoy):

```
={{ ($json.enviado === false || $json.error !== undefined) ? 'Turno cancelado, pero no se pudo avisar al paciente. Decile al dentista que el turno quedó cancelado y que avise él al paciente.' : ' Listo, tu turno quedó cancelado.' }}
```

En los dos, `$json` es la salida de `Call 'Avisar al paciente'` (conexión
directa, `onError: continueRegularOutput`): `enviado` true/false, o `error` si
el `Call` falló.

### C. `Agendar turno` (`mzjO31ZGj9opz0d4`) — 🟠 4

Nodo `Revalidar slot libre` (Postgres v2.6, `executeQuery`). En `query`, la
última línea pasa de:

```
) AS ocupado
```

a:

```
)
OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado
```

El resto de la consulta y `queryReplacement` quedan iguales (`$2` = fecha,
`$3` = hora de inicio).

### D. `Reagendar turno` (`ffX2QZ5G98mx0J4U`) — 🟠 4

Nodo `Revalidar slot libre`: el mismo cambio que en C, idéntico (acá también
`$2` = `nueva_fecha` y `$3` = `nueva_hora_inicio`).

### E. `Agendar turno (dentista)` (`2LPXRyLlHfLdU4lH`) — 🟠 4 (decisión 3)

Nodo `Revalidar slot libre`: el mismo cambio que en C, idéntico (`$2` =
`fecha`, `$3` = `hora_inicio`).

### F. `Reagendar turno (dentista)` (`lY33QUWMDnhzyZMX`) — 🟠 4 (decisión 3)

Nodo `Revalidar slot libre`: el mismo cambio que en C, idéntico (`$2` =
`nueva_fecha`, `$3` = `nueva_hora_inicio`). Es el mismo workflow del cambio A:
los dos cambios van en la misma tanda.

**Terminó cuando:** los 6 nodos tienen el valor nuevo y el resto de cada
workflow es igual al respaldo. Codex no tiene `n8n-mcp`: la validación con
`n8n_validate_workflow` la corre Claude en la etapa 3, sobre los 5 workflows.

## Verificación (casos de prueba)

**Sin OpenAI, ahora**, por `ZZ Probar sub-workflow` (`nnW5koHzNnL3h356`,
`execute_workflow` `manual`, body `{workflowId, inputs}`; corre el borrador).
**Preparación (leída el 27/10):**
- Dentista 36: atiende lunes a viernes de 08:30 a 19:30, sin consultorio
  (el cruce por consultorio no aplica). `aviso_cambios_horas` = 24.
- Paciente con charla: cliente 35. Paciente **sin charla**: cliente 33
  (`sin-numero…`, sin filas en `mensajes_historial`; los turnos de la base son
  de prueba). Ninguno de los dos tiene turnos confirmados ni renegociaciones
  pendientes.
- Tratamiento: 3 (Blanqueamientos, 30 min).
- Correr los casos un día hábil entre las 10:00 y las 19:00 de Argentina,
  para que "hoy" tenga horas pasadas y futuras dentro del horario. Antes de
  empezar, anotar la hora actual en Argentina y elegir: **H-pasada** = 09:00
  de hoy; **H-futura** = la primera media hora en punto que falte al menos
  1 h; **M** = el próximo día hábil a las 11:00.
- Antes de cada caso, leer el trigger del workflow para armar `inputs`.
- `Agendar turno` llama a `Avisar cambio al dentista` sin esperarlo
  (`waitForSubWorkflow: false`): para verificar ese aviso, mirar la ejecución
  hija después de que termine, no la respuesta.

| # | Workflow | Entrada | Respuesta esperada | Qué queda en la base | Tipo |
|---|---|---|---|---|---|
| 1 | Agendar turno | 35 con el 36, hoy a H-pasada | `disponible: false`, "Ese horario ya no está disponible" | Nada | nuevo (🟠 4) |
| 1b | Agendar turno | 35 con el 36, **ayer** (o el último día hábil) a las 11:00 | igual que 1 | Nada | nuevo (🟠 4) |
| 2 | Agendar turno | 35 con el 36, **hoy** a H-futura | éxito, como hoy (no rechaza todo "hoy") | Turno + evento de Calendar | no romper |
| 2b | Agendar turno | 35 con el 36, M | éxito | Turno + evento | no romper |
| 2c | Agendar turno | otra vez M (ocupado por 2b) | "Ese horario ya no está disponible" | Nada nuevo | no romper (superposición) |
| 2d | Agendar turno | 35 con el 36, M a las 20:00 (fuera de horario) | "Ese horario ya no está disponible" | Nada | no romper (horario) |
| 3 | Reagendar turno | el turno de 2b, a hoy H-pasada | "Ese horario ya no está disponible" | Turno y evento sin cambios | nuevo (🟠 4) |
| 3b | Reagendar turno | el turno de 2b, a M + 15 min (pisa parte de su propio horario) | éxito (se excluye a sí mismo) | Turno movido, evento movido | no romper |
| 4 | Reagendar turno | el turno de 2 (hoy H-futura) con una fila `pendiente` sembrada en `renegociaciones_activas`, a hoy H-pasada | "Ese horario ya no está disponible" | Turno, evento y renegociación `pendiente` sin cambios; ningún aviso nuevo | nuevo (🟠 4) |
| 5 | Agendar turno (dentista) | 33 con el 36, hoy a H-pasada | "Ese horario ya no está disponible" | Nada | nuevo (decisión 3) |
| 5b | Agendar turno (dentista) | 33 con el 36, M + 2 h | "Turno agendado con éxito, pero no se pudo avisar al paciente…" (como hoy) | Turno + evento | no romper |
| 6 | Reagendar turno (dentista) | el turno de 5b, a hoy H-pasada | "Ese horario ya no está disponible" | Turno sin cambios | nuevo (decisión 3) |
| 7 | Reagendar turno (dentista) | el turno de 2b (35, con charla), a M + 3 h | `Turno reagendado con éxito` | Turno movido + aviso en historial | no romper |
| 8 | Reagendar turno (dentista) | el turno de 5b (33, sin charla), a M + 4 h | "Turno reagendado con éxito, pero no se pudo avisar al paciente…" | Turno movido; sin fila nueva en `mensajes_historial` | nuevo (🟠 3) |
| 9 | Cancelar turno (dentista) | el turno de 2b (35) | ` Listo, tu turno quedó cancelado.` | Turno cancelado + aviso en historial | no romper |
| 10 | Cancelar turno (dentista) | el turno de 5b (33) | "Turno cancelado, pero no se pudo avisar al paciente…" | Turno cancelado; sin fila nueva en `mensajes_historial` | nuevo (🟠 3) |

**Se leen del código, no se provocan** (igual que en el lote del 26/10): el
`Call` que sale con `error` y el aviso `enviado: true, motivo: ok_sin_memoria`.
En el primero la condición mira `$json.error`; en el segundo `enviado` es
`true` y queda el texto normal.

**Con OpenAI, a la prueba general** (decisión de Dueño del 25/10): la
regresión entera de `pruebas/casos.md` que pide el ciclo en L y los críticos
2-3 veces. Se suma a `## Prueba general pendiente` un caso de paciente que pide
"hoy a las <hora que ya pasó>": el bot ofrece otro horario, no agenda.

**Limpieza (siempre, aunque algo falle):** los turnos que sigan confirmados
se cancelan con el workflow (así se borra el evento de Calendar) y después se
borran con `db.py` junto con sus `turnos_eventos`, las filas nuevas de
`mensajes_historial` de los avisos y la renegociación sembrada del caso 4.
Revisar que no quede ninguna fila `pendiente` en `renegociaciones_activas` de
los contactos de prueba. Mensajes al 35: van a su charla de prueba, como en
los lotes anteriores.

**Publicación:** con el OK de Dueño, después de los casos 1-10. No dependen
del Cerebro ni del Asesor en borrador.

## Próximos pasos

0. ✅ **(07/11, Claude, solo lectura) Sí salió, pero solo en `Agendar turno`.**
   `activeVersionId` = `1a17130e`, y su `Revalidar slot libre` termina en
   `OR (($2::date + $3::time) <= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')) AS ocupado`.
   Los otros 4 siguen con la versión publicada de antes y el cambio en borrador:
   `Reagendar turno` (publicada `02ebaa87`, borrador `5efcb4f5`), `Agendar turno
   (dentista)` (`1b52287d` / `c1539a57`), `Reagendar turno (dentista)`
   (`4c5578d9` / `d2041147`) y `Cancelar turno (dentista)` (`ab86923b` /
   `686e7ccf`). `Agendar turno` no tiene ejecuciones desde el 03/11: nadie usó
   el cambio todavía. Los casos 1, 1b, 2, 2b, 2c y 2d corren contra la versión
   publicada; el resto, contra los borradores, como estaba previsto. Siguen
   necesitando un día hábil entre las 10 y las 19 (el 07/11 es sábado).
   Texto original: **Primero (duda del 05/11): ver si el 🟠 4 ya salió sin probar.** Su cambio quedó
   en el borrador de `Agendar turno` el 28/10 y ese workflow se publicó el 03/11 con
   la ronda 1 de obra social (versión `1a17130e`; anterior `88cfcdce`). Es una
   deducción de los planes: comparar las dos versiones en n8n. Si salió, los casos
   de abajo se corren enseguida y hay que corregir el encabezado.
   **09/11, 17:39 UTC (corrida parcial):** ✅ 1, 1b y 5 (rechazan hora pasada). 2, 2b y
   5b no se pudieron evaluar: `Crear turno en Google Calendar1` falló con "The credential
   Google Calendar account - Agente Rosario needs to be reconnected" (ejec. 20517). Falta
   que Dueño reconecte la credencial y correr 2 en adelante. Los 3 turnos en `error` que
   dejó la corrida ya se borraron.
   **09/11, 19:22-19:24 UTC (credencial reconectada):** ✅ 2, 2b, 2c, 2d, 3, 3b, 4, 5b, 6,
   7, 8, 9 y 10, con turno + evento donde corresponde y 0 ejecuciones en error (20562-20607).
   El cliente 35 es de prueba (`+5490…`). Limpieza hecha: turnos 370-372, sus 9 eventos, 6
   avisos y la renegociación 84. **Publicados (09/11, OK de Dueño):** `Reagendar turno` (`5efcb4f5`), `Agendar turno (dentista)` (`c1539a57`), `Reagendar turno (dentista)` (`d2041147`) y `Cancelar turno (dentista)` (`686e7ccf`). Siguen las etapas 5 y 7.
1. **Etapa 4 (Claude):** anotar la hora UTC de inicio, correr los casos 1-10
   de `## Verificación` por `ZZ Probar sub-workflow` con la "Preparación", y
   la limpieza siempre.
2. **OK de Dueño → publicar** los 5 (no dependen del Cerebro ni del Asesor).
3. ✅ **Etapa 5 (10/11):** monitoreo de Codex desde las 17:39 UTC del 09/11: los 16
   casos ✅ (ejec. 20512, 20514, 20521, 20563-20607), sin errores sueltos; el uso
   posterior a la publicación es todo de contactos de prueba y terminó bien. Claude
   controló la ejec. 20591 y la lista de errores de n8n (la última es del 01/11). En
   la base no quedó nada de las pruebas: turnos 370-372, sus eventos, renegociación 84
   ni pendientes de los clientes 33 y 35.
4. **Etapa 7. Hecho el 10/11:** el caso en `pruebas/casos.md`, los patrones 42 y 43 en
   `patrones.md` y los 🟠 3 y 4 ✅ en `reunion-y-salida.md`. **Documentado el 11/11 y plan archivado** (ver la casilla de la etapa 7). Texto de antes: **Falta:** documentar
   (Codex; Dueño la dejó para cuando nadie esté usando Claude) y recién ahí archivar
   el plan. Texto original: sumar a `pruebas/casos.md`, `## Prueba general pendiente`, el
   caso "hoy a una hora que ya pasó"; documentar (Codex); en
   `auditoria nocturna/patrones.md`, anotar la lección de los dos falsos de la
   auditoría: (a) un Code "una vez para todos" que devuelve 1 ítem queda
   enlazado solo si todas sus entradas vienen del mismo ítem (🟠 7);
   (b) contrastar con el `updatedAt` de la foto antes de dar por bueno un
   hallazgo (🟠 1). Marcar 🟠 3 y 4 ✅ en `reunion-y-salida.md`, fila 5, y
   archivar el plan.

## Revisión del plan (Codex, 27/10)

Confirmó sin contradicciones los nombres, tipos, versiones, ids de las
asignaciones y `updatedAt` de los 4 workflows originales (publicado = borrador
en los 4), las dos exclusiones (🟠 1: ejec. 18874 con `desde: ""` en
`success`; 🟠 7: ejec. 18183, 10 insumos, `pairedItem: {item: 0}`) y que la
comparación de hora usa el mismo criterio que `Traer turno` y `Decidir aviso`.

| # | Hallazgo | Qué se hizo |
|---|---|---|
| 1 | Faltaban el `Call` con `error` y `ok_sin_memoria` | Se leen del código (nota bajo la tabla), como en el lote del 26/10 |
| 2 | Faltaban ayer, hoy futuro y el borde | Casos 1b y 2; el borde `<=` queda cubierto por la decisión 2 (no se fuerza un caso al minuto) |
| 3 | Faltaban superposición, horario, propio turno | Casos 2c, 2d y 3b (el bloqueo usa la misma parte de la consulta que no se toca; queda en la prueba general) |
| 4 | Reagendar al pasado con renegociación pendiente | Caso 4 |
| 5 | Preparación incompleta (contacto 47 inexistente, tratamiento, fechas) | Sección "Preparación": cliente 33, tratamiento 3, H-pasada/H-futura/M |
| 6 | Aviso al dentista asíncrono en Agendar | Nota en "Preparación": se mira la ejecución hija |
| 7 | Codex no tiene `n8n-mcp` para validar | "Terminó cuando": la validación la corre Claude en la etapa 3 |

Después de la revisión se sumaron E y F (decisión 3); son el mismo cambio que
C, ya revisado.
