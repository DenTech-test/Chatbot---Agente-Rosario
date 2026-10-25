# Proceso: respuesta de los sub-workflows y horario de atención (2026-10-20)

Investigación detrás de `respuesta-subworkflows-y-horario.md`. Solo se lee
si hace falta el detalle.

## Lectura de los workflows (n8n-mcp, modo `structure` y `filtered`)

Ramas en paralelo encontradas, con la posición `y` de cada destino (menor
`y` = más arriba = corre primero en `executionOrder: v1`):

| Workflow | Nodo que se abre | Destino de arriba | Destino de abajo (corre último) |
|---|---|---|---|
| `Agendar turno` | `Marcar turno con error de sync` | `Responder error de sincronización` (96) | `Send a text message` (288) |
| `Agendar turno (dentista)` | `Marcar turno con error de sync` | `Responder error de sincronización` (96) | `Send a text message` (288) |
| `Agendar turno (dentista)` | `¿Sync exitosa?` true | `Traer datos de contacto` (-176) | `Responder éxito` (0) ✅ |
| `Reagendar turno (dentista)` | `Cerrar renegociación si corresponde` | `Buscar contacto…` (-368) | `Responder éxito` (-176) ✅ |
| `Cancelar turno` | `¿Sync exitosa?` false | `Responder cancelación confirmada` (0) | `Avisar fallo de borrado en Calendar` (240) |
| `Cancelar turno (dentista)` | `Cerrar renegociación (cancelar dentista)` | `Call 'Sincronizar…'` (0) | `Buscar contacto…` (224) → cadena de aviso |
| `Cancelar turno (dentista)` | `¿Sync exitosa?` false | `Responder cancelación confirmada` (-64) | `Send a text message` (144) |

`Reagendar turno` (paciente) no tiene ramas en paralelo: éxito y error ya
están en serie.

## Ejecuciones que lo confirman (n8n-nativo, `lastNodeExecuted`)

- `Cancelar turno (dentista)`, ejec. **16519** (20/10 13:52 UTC): último
  nodo `Guardar aviso en historial (cancelar dentista)`, salida
  `{success: true}`. `Responder cancelación confirmada` corrió antes
  (`executionIndex` 7 contra 12).
- `Agendar turno (dentista)`, ejec. **16709**: último nodo `Responder éxito`.
- `Reagendar turno (dentista)`, ejec. **16506**: último nodo `Responder éxito`.

## Referencias de las cadenas de aviso

Todas usan `$('Nombre del nodo')` (`Traer turno`, `Traer datos de contacto`,
`Preparar mensaje…`, `Agendar turno`, `Reagendar turno`), salvo
`Buscar conversación vigente…` y `Preparar mensaje…`, que leen `$json` del
nodo anterior de la misma cadena, que no cambia. Recablear la entrada de la
cadena no rompe ningún dato.

`Avisar al paciente…` (los tres) también lee `$json.conversationId` y el
mensaje de `Preparar mensaje…`, que sigue siendo su nodo anterior.

Los `Responder…` son Set v3.4 sin `includeOtherFields`: devuelven solo sus
propios campos (dos en general; tres el de tratamiento inexistente, uno el de
turno pasado), sin importar qué les entre.

## Revisión de Codex del plan (20/10)

Resultado completo en el scratchpad de esa sesión (`codex-revision-plan.md`).
Lo que cambió el plan: hallazgo 1 (tratamiento inexistente + día sin franjas
daba "no disponible": el `COALESCE(duración, 0)` no lo evitaba, porque
`range_agg` sin filas da NULL) y hallazgo 2 (el prompt del Asesor y el caso
H5c ya rechazan los días sin atención). El resto: casos de prueba nuevos y
quién valida.

## Horario de atención: pruebas en Supabase (solo lectura, Postgres 17.6)

Franjas reales: dentista 9, martes a jueves 08:30-19:30; dentista 36, lunes a
viernes 08:30-19:30.

Comprobación con `range_agg(int4range(minutos))` contra el dentista 9:

| Caso | Dentro de horario |
|---|---|
| martes 10:00, 60 min | true |
| martes 19:00, 60 min (termina 20:00) | false |
| martes 18:30, 60 min (termina justo 19:30) | true |
| martes 08:00, 60 min | false |
| lunes 10:00 (no atiende) | false |
| tratamiento inexistente (duración NULL → 0) | true (pasa: lo frena "tratamiento no encontrado") |

Franjas inventadas, para ver que junta igual que el Code de `Consultar
disponibilidad`:

| Franjas | `range_agg` | 12:15-13:15 | 14-15 |
|---|---|---|---|
| 9-13 y 15-19 (con corte) | `{[540,780),[900,1140)}` | false | false |
| 9-13 y 13-18 (se tocan) | `{[540,1080)}` | true | true |
| 9-13 y 12:30-18 (se pisan) | `{[540,1080)}` | true | true |

Consulta completa de `Revalidar slot libre` de `Agendar turno` con el bloque
nuevo, valores fijos: martes 19:00 → `ocupado: true`; martes 10:00 → `false`;
lunes 10:00 → `true`.

## Lo que el Cerebro hace con "Ese horario ya no está disponible"

`prompt-cerebro.md`, pipeline de agendar paso 9 y de reagendar paso 7: pide
disculpas y vuelve a `Consultar disponibilidad`. Por eso no se cambia el texto.
