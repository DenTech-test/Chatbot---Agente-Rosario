# Triage de pendientes — 29/10 (plan maestro, auditoría del 26/10, hallazgos y futuras mejoras)

> Registro de lo que quedó abierto en cuatro lugares que se habían ido
> desactualizando: el plan maestro de mejora, la auditoría nocturna del
> 26/10, `hallazgos-documentacion.md` y `futuras mejoras/`. Armado el 29/10
> (Sonnet) con lectura de los archivos y de n8n en solo lectura. **No es un
> plan de construcción**: cada tanda de abajo se planifica por separado, en
> una conversación nueva, por el ciclo. Lo que dice "verificado en n8n" se
> miró el 29/10 distinguiendo publicado de borrador; lo demás sale de lo que
> dicen los archivos.

## Cómo leerlo

Cada ítem tiene un estado: **hecho** (publicado o ya cerrado), **borrador**
(arreglado pero sin publicar), **abierto** (sin camino) o **descartar**. Y un
cuándo: **antes de la salida**, **con el paso 46** (prender los crons de
stock), **con la 2ª clínica** o **después**.

## 1. Plan maestro de mejora (`today's plan/plan maestro de mejora/`)

La tabla del `_LEEME.md` era del 10/09. Estado real:

| Ítem | Estado | Fuente |
|---|---|---|
| Doc 2, E (obra social) | En construcción: `obra-social.md` (Opus, 29/10) | handoff |
| Doc 2, F (dentista cancela/reagenda un turno) | Los dos llaman a `Avisar al paciente`. Lo de abrir una renegociación desde cero no se verificó | auditoría 26/10, hallazgo 3; tema 52 |
| Doc 2, G (dentista agenda → avisar al paciente) | Hecho | tema 52 ✅ 26/10; `plan-omega.md` |
| Doc 2, H (derivación a Chatwoot) | Hecho | tema 41 ✅ 12/10 |
| Doc 2, I (horario por dentista) | Hecho | `Archivo/Consultar disponibilidad/planes/2026-10-20.md` |
| Doc 2, J (FAQ pre-redactadas) | **Abierto, sin plan**. Depende de lo que conteste la clínica | doc 2; el cuestionario lo reemplaza en parte |
| Doc 2, K (renegociación que vence) | Hecho: `Vencer renegociaciones` activo desde 09/09; tema 39 ✅ 12/10 | `_LEEME`, tema 39 |
| Doc 2, bloqueo + cascada | Hecho: `Calcular tramos sin cubrir` existe en n8n; "no atiendo ese día" archivado 25/10 | auditoría 26/10 |
| Doc 3 (datos de la clínica y FAQ) | Superado por `cuestionario-clinica.md` (12/10) | doc 3, sección 6 |
| Retest de renegociación (D1-D7, V1-V9) | **Sin confirmar** si se cerró. Probablemente quedó cubierto por la tanda del 12/10 | `Archivo/Renegociación de turno/planes/2026-10-12.md` |

La carpeta no se movió a `Archivo/`: unos 48 archivos la nombran. Moverla
es trabajo del Plan Omega, Fase 0.

## 2. Auditoría nocturna del 26/10 (27 hallazgos)

`auditoria nocturna/reportes/2026-10-26.md`.

### Con camino hecho o planeado
| # | Qué | Dónde |
|---|---|---|
| 🟠 1 | Avisar demora, modo `ver` | No hacía falta (ya arreglado el 26/10) |
| 🟠 2 | Fotos y adjuntos sin respuesta | Plan `fotos-en-recepcion.md`; espera OK de Dueño |
| 🟠 3, 4 | Cancelar/Reagendar (dentista) dicen "listo" sin avisar; Agendar/Reagendar aceptan horarios pasados | `Archivo/Agendar turno/planes/2026-11-11-arreglos-auditoria-26-10.md`; construidos, falta probar y publicar |
| 🟠 6 y 🟡 16 | Lista de compra marcada antes de mandarse | `Archivo/Stock/planes/2026-11-10-lista-marca-tarde.md`; ✅ cerrado el 10/11 |
| 🟠 7 | Enviar recuento con 2 o más insumos | No hacía falta (27/10) |

### Sin repartir hasta hoy
| # | Qué | Cuándo |
|---|---|---|
| 🟠 5 | Buscar paciente por nombre: con texto vacío devuelve todos los pacientes, y busca en todas las clínicas | ✅ texto vacío y `LIMIT` (tanda 1, 01/11); el filtro por consultorio, con la 2ª clínica |
| 🟠 8 | Chatwoot y Telegram con datos de una sola clínica en 8 workflows | Con la 2ª clínica, junto con los temas 15 y 51 |
| 🟡 18 | `Cancelar turno (renegociación)` responde `cancelado: true` aunque no cancele nada | ✅ tanda 1 (01/11) |
| 🟡 19 | Ese mismo workflow: el cierre de la renegociación no tiene reintento | ✅ tanda 1 (01/11) |
| 🟡 12 | Cancelar (paciente) deja cancelar un turno que ya pasó | ✅ tanda 1 (01/11) |
| 🟡 13 | Detectar turnos afectados no excluye turnos con renegociación pendiente | ✅ tanda 1 (01/11) |
| 🟡 9 | Un audio que falla queda sin respuesta, con el buffer ya borrado | Antes de la salida, en la misma tanda que fotos (mismo workflow, `Recepción anterior`) |
| 🟡 11, 14, 17, 20, 21 | Crons del dentista a las 20:00 duplicados; el barrido traga errores; días que dura distinto en el bot y la planilla; Registrar recuento ignora valores que no entiende; Enviar recuento: el Telegram de falla no vuelve al loop | ✅ (03/11) `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`. 17 y 20 publicados; 11, 14 y 21 en el borrador de los crons, salen en el paso 46 |
| 🟢 26, 27 | Agregar insumo sincroniza aunque no agregó nada; Registrar recuento con un insumo repetido | ✅ (03/11, publicados) mismo plan archivado |
| 🟡 10, 15 y 🟢 22 al 25 | Carrera del buffer, Bloquear con rango vacío, tipos estrictos, "Preguntar por turno terminado" a las 21:45, reintento de Reagendar, aviso si falla Calendar en Reagendar | Después, como tanda de limpieza |

### Sospechas
- **Secuencia de `renegociaciones_activas`: descartada** (29/10). `last_value` 73, `max(id)` 28, el próximo es 74.
- **Reagendar no reinicia los recordatorios**: ✅ descartada (31/10, tanda 1, decisión 5; las columnas sin uso son el tema 60 de `hallazgos-documentacion.md`). Texto original: abierto. Las columnas `recordatorio_24h_enviado` y `recordatorio_2h_enviado` existen en `turnos`. Verificar antes de la salida, porque publicar recordatorios los prende.
- **Orden de publicación**: el borrador del Cerebro llama a "Guardar preferencia de mensajes" y el del Asesor a "Avisar demora a pacientes". Publicarlos **antes** que los agentes (ya anotado en `reunion-y-salida.md`, fila 5).
- El resto de las sospechas (carrera en Cancelar/Reagendar, `¿Tiene conversación?` estricto, Bloquear con varios tramos, stock) queda en el reporte original.

## 3. `hallazgos-documentacion.md`

**Corrección del 29/10:** primero pareció que los temas 16 al 19 y 21 estaban
resueltos. Verificado en n8n, **no lo están en producción**: el arreglo existe
**solo en el borrador del 22/10** (los tres workflows de stock publicados son
del 16/10, y los 6 crons no tienen versión publicada). Se anotó el estado real
en cada tema y quedan abiertos hasta publicar.

| Tema | Estado verificado |
|---|---|
| 16 (planilla vacía) | Pestaña Stock hecha en los dos; pestañas mensuales **solo en el borrador** |
| 17 (Ajustar stock) | `Respuesta no encontrado` en los dos; escritura atómica con CTE **solo en el borrador** |
| 18 (menores) | Casts **solo en el borrador**; `errorWorkflow` en los 6 crons en el borrador; sin verificar la tabla del chat memory y `NO_RESPONDER` |
| 19 (blindar crons) | `errorWorkflow`, `onError` y `¿Hay insumos?` **en el borrador**; los 6 crons sin publicar |
| 21 (nombre de nodo) | Corregido en el borrador; `Enviar recuento` sin versión publicada |
| 32 (índices) | **Abierto a propósito**: están en `esquema-base.sql` y la base actual no los tiene; se cierra en la primera instalación |
| 14 (Registrar recuento por consultorio) | Abierto: arreglo en borrador sin publicar |
| 15 y 51 | Con la 2ª clínica |
| 3, 4, 30, 38, 42, 43, 47, 55 | Después (ver el archivo) |

Los temas 9 al 13 están en `hallazgos-auditoria-final.md`, que no se leyó.

## 4. `futuras mejoras/`

| Archivo | Estado |
|---|---|
| `horario-de-atencion-configurable`, `precio-tratamientos` | Hechos; título corregido a "HECHO (histórico)" |
| `recordatorios-configurables` | Construido y apagado hasta la salida; encabezado corregido |
| `google-oauth-produccion` | **Abierto, antes de la salida** (la credencial en modo Testing vence sola) |
| `anticipacion-minima-para-reservar`, `avisar-plazo-de-vencimiento-en-renegociacion`, `compartir-calendarios-con-dentistas`, `inventario-completo-y-dashboard` | Después, o con el panel central |

## 5. Tandas propuestas (cada una se planifica en una conversación nueva)

1. ✅ (01/11 publicada, 10/11 cerrada) **Turnos, antes de la salida** (L): 🟡 18+19, 12, 13, 🟠 5 (texto vacío) y la sospecha de los recordatorios de Reagendar (descartada). Plan: `Archivo/Cancelar turno/planes/2026-11-10-turnos-antes-de-salida.md`; la parte B quedó en la prueba general.
2. **Con fotos en recepción** (para después, no es prioridad: Dueño, 10/11): 🟡 9 (audio que falla), en `Recepción anterior`. Ya está dentro de `fotos-en-recepcion.md` (cambios 6 y 7).
3. ✅ (03/11) **Paso 46 de stock, arreglos previos:** 🟡 11, 14, 17, 20, 21, 🟢 26, 27, el tema 14 y los subs de los temas 16 al 18, publicados; lo que está en los crons sale al prenderlos (`today's plan/control-de-stock.md`, paso 46). Plan: `Archivo/Stock/planes/2026-11-03-tanda-4-crons-stock.md`.
4. **Con la 2ª clínica**: 🟠 8, 🟠 5 (filtro por consultorio), temas 15 y 51.
5. **Antes de la salida, aparte**: `google-oauth-produccion`.

## Próximos pasos

1. ✅ (29/10) Triage y limpieza de documentos.
2. ✅ (31/10-01/11, cerrada 10/11) Tanda 1 (turnos) planificada, construida,
   probada sin OpenAI, publicada y documentada (patrones 40 y 41, tema 60 de
   `hallazgos-documentacion.md`): `Archivo/Cancelar turno/planes/2026-11-10-turnos-antes-de-salida.md`
   (la parte B va en la prueba general). Texto original del paso:
   **Planificar la tanda 1 (turnos)** en una conversación nueva, por el ciclo:
   leer este archivo (`## 2`) y el reporte `auditoria nocturna/reportes/2026-10-26.md`
   (hallazgos 🟡 18, 19, 12, 13 y 🟠 5); re-listar `updatedAt` de los 4
   workflows antes de tocarlos.
3. Planificar las tandas 2 a 5 cuando corresponda (fotos, paso 46, 2ª clínica,
   `google-oauth-produccion`).
4. Pendiente de Dueño: confirmar si el retest de renegociación se cerró
   (`retest-renegociacion-pendientes.md`), y decidir cuándo mover el plan
   maestro a `Archivo/` (Plan Omega, Fase 0).

## 6. Limpieza de documentos hecha el 29/10

- Títulos de `horario-de-atencion-configurable` y `precio-tratamientos` corregidos; encabezado de `recordatorios-configurables` corregido.
- Banners de estado en `_LEEME.md`, doc 2 y doc 3 del plan maestro, y una aclaración en el doc 2 sobre el aviso al paciente (F).
- Contradicción de `reunion-y-salida.md` resuelta: los 🟠 1 y 7 no hacían falta.
- Fila del plan maestro en el mapa de `AGENTS.md` actualizada.
- Notas de estado en los temas 16, 17, 18, 19 y 21 de `hallazgos-documentacion.md`.
- Memoria `plan-renegociacion-vencida` corregida (decía "nada implementado").
- **No se hizo:** mover el plan maestro a `Archivo/` (Plan Omega) y cerrar el retest de renegociación (hay que confirmarlo con Dueño o con una pasada por n8n).
