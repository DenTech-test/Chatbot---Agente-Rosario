# Orden de la prueba general, al día (05/11)

> **Qué es:** reemplaza a `pruebas/orden-prueba-general.md` (27/10). Lo armó
> Claude en la nube el 05/11 **leyendo solo el repo**: sin n8n, sin Supabase y
> sin ejecutar ninguna prueba. **No es un plan del ciclo** y no edita
> `casos.md`; la Parte 2 propone los cambios. Cuatro revisores (pacientes,
> dentista, renegociación y stock) contrastaron los casos con los planes
> publicados desde el 27/10, `nodos/` y los prompts. Después, un verificador
> aparte revisó cada cambio contra la fuente (ver `## Verificación`).
>
> **Fuentes:** `pruebas/orden-prueba-general.md`; `pruebas/casos.md`; y en
> `today's plan/`: `triage-pendientes-2026-10-29.md`,
> `turnos-antes-de-salida.md`, `obra-social.md`, `tanda-4-crons-stock.md`,
> `control-de-stock.md`, `arreglos-auditoria-26-10.md`, `estoy-demorado.md`,
> `recuperar-pacientes.md` y `lista-de-compra-marca-tarde.md`. Más
> `git log --since=2026-10-27`, `nodos/` y `prompt de agentes/`.
>
> **Ids:** se usan los prefijos del orden del 27/10 (`FW-`, `RP-`, `AV-`,
> `ED-`, `LT-`, `WA`). Los nuevos:
> - `AR-`: `arreglos-auditoria-26-10.md`, `## Verificación`.
> - `OS-`: `obra-social.md`, `### B. Con OpenAI`.
> - `T1-`: `turnos-antes-de-salida.md`.
> - `ST-`: `tanda-4-crons-stock.md`.
>
> **Quién escribe:**
> - `paciente`: cliente 35.
> - `dentista`: cliente 36.
> - `ficha 13`: Dueño, desde su WhatsApp.
> - `p2` y `p3`: pacientes de prueba con teléfono falso.
> - `sin charla`: paciente de prueba sin contacto en Chatwoot.

## Lo que cambió desde el 27/10 (resumen)

| Qué | Estado | Efecto en la prueba |
|---|---|---|
| Tanda 1 de turnos (🟡 18, 19, 12, 13, 🟠 5) | Publicada el 01/11. La parte A y A11-A12 pasaron sin OpenAI | D1 da 2 filas. D3 va 2-3 veces. El caso "turno de hoy ya pasado" se corrige. Faltan D3b y "pendiente no se vuelve a avisar" |
| Stock: tandas 3 y 4, v17 y v18 | Publicadas el 01/11 y el 03/11. N1, N2, C1-C8, C15 y H3 pasaron el 03/11. E1-E14 pasaron con v18 | El bloque 8 baja de 24 a unos 12 mensajes. Los 4 de stock ya no se publican antes. Entra E15 |
| Obra social, ronda 1 | `Consultar disponibilidad` y `Agendar turno` publicados el 03/11. Cerebro sin tocar | No había ningún caso. Entran AD-B8 y los agregados en A3/A14. A2 deriva. El perfil prendido queda afuera (bandeja = lo publicado) |
| 🟠 3 y 🟠 4 (arreglos del 26/10) | Construidos el 28/10 y **sin probar**. El 🟠 4 de `Agendar turno` probablemente salió publicado junto con obra social (ver duda 1) | Ni `casos.md` ni el orden los nombran. Entran por ZZ antes de la sentada, más 2 casos con bot |
| Lista de compra (🟠 6) | En borrador y apagada. L5 sin probar | L5 va sin OpenAI. Se saca "`casos.md` entero" de su fila |
| Reagendar con otro dentista | Solo plan, nada construido | Sin casos |

---

## Parte 1 — Orden nuevo y completo

**Cuenta de mensajes:** como en el orden del 27/10, un mensaje es una llamada
a `probar.py` que hace correr un agente, y un `sí` cuenta como uno más. Lo
que va por ZZ, `db.py` o el SQL Editor no gasta OpenAI.

**Fecha `<M>`:** martes, miércoles o jueves, **dos semanas adelante**
(hueco 6 del orden del 27/10). La sentada, en un día hábil de 10 a 19 hs:
la necesitan AR-hora-pasada y "estoy demorado".

### Paso 0 — Antes de publicar, sin OpenAI (Claude por ZZ, Dueño en el SQL Editor)

1. **Respaldo:** `python scripts/respaldar_n8n.py <ids>` de todo lo que se
   publica abajo. Comparar el `updatedAt` con el de cada plan.
2. **AR-1, 1b, 2, 2b, 2c, 2d** (`arreglos-auditoria-26-10.md`,
   `## Verificación`) por `ZZ Probar sub-workflow` sobre `Agendar turno`, con
   su limpieza. Es lo publicado el 03/11 que nadie probó con un horario
   pasado (duda 1). Antes de correrlo, leer el trigger: tiene los inputs
   nuevos de obra social. Si falla, se para y se abre un ciclo.
3. **AR-3 a AR-10** por ZZ sobre los borradores de `Reagendar turno`,
   `Cancelar turno (dentista)`, `Reagendar turno (dentista)` y
   `Agendar turno (dentista)`, con su limpieza. Después, **OK de Dueño para
   publicarlos antes de la sentada**. Si no se publican, la sentada prueba la
   versión vieja y se saca el caso AR-dentista del bloque 6.
4. **AV-11 y AV-12** (Calendar fallando) por ZZ: el `google_calendar_id`
   inválido en el 36 con `db.py`, y `db.py deshacer` al final.
5. **LT-8b y LT-8c** (varios tramos y bloqueo repetido) por ZZ.
6. **Aviso para AV-4:** `Agendar turno` del 35 con el 36 en unas horas, por
   ZZ.
7. **L5** de la lista de compra, sobre el borrador de
   `Generar lista de compra` (`Reintento de la lista`, dos veces). Dueño en
   el SQL Editor sube `stock_actual` de los insumos de `<CP>` a 1000 y
   después los devuelve.
8. **ED-N2:** banco del Clasificador con el texto nuevo. Gasta OpenAI, pero
   poco y fuera de la bandeja. Si da menos de 92/94, no se publica el Asesor
   (hueco 8 del orden del 27/10, sin confirmar).

### Paso 1 — Qué se publica (OK de Dueño, en este orden)

1. `Avisar demora a pacientes` (`Yjdh37M8CtBZx34R`) y
   `Guardar preferencia de mensajes` (R1, `CLRNR1iyKo13xoid`), **antes** de
   los agentes.
2. Los 4 del 🟠 3/4, si pasaron el paso 0.3.
3. Cerebro (borrador: v42 + Luna + v43 y el tool del 01/11; v44 tiene el
   mismo cuerpo) y Asesor
   (v30 + v31). Antes, confirmar que no quede ningún `{{…}}` sin completar.
4. **Ya no hace falta:** los 4 de stock y `Agregar insumo` (publicados el
   01/11), ni `Stock` v18 y `Consultar stock` (03/11).

### Paso 2 — Preparación del día, sin OpenAI

Igual que en el orden del 27/10, `### Antes de la sentada`, con estos
agregados:
- Memoria de las charlas 355 y 359, por
  `Limpieza manual - n8n_chat_histories`.
- Las dos consultas de `## Preparación` de `casos.md` tienen que dar 0
  filas.
- Contactos `p2`, `p3` y `sin charla`.
- **Anotar** el `seguimiento_permiso` de la ficha 13 (se devuelve al final).
- Foto de stock de los insumos 1 y 5 **más** Barbijos y Adhesivo (id 9).

### Bloque 1 — Paciente sin turnos (Cerebro)

| Caso | Quién | Preparación | Mensajes |
|---|---|---|---|
| A1, A11, A12 (H1), H2, H3 | paciente | base, sin turnos | 5 |
| H4 | paciente | franjas del 9 partidas con `db.py`; `deshacer` | 1 |
| H7 | paciente | cambiar la franja de hoy del 9 entre los dos pedidos | 2 |
| A19, A6 | paciente | — | 2 |
| A13 | paciente | dos llamadas, la 1ª en segundo plano | 1 |
| A14 (+ OS-C4) | desconocido | `probar.py alta` con teléfono falso; mirar las notas de contexto vacías | 1 |
| A20 | paciente | `probar.py nueva paciente` | 2 |
| **Total** | | | **14** |

A2 pasa al bloque 2 (deriva).

### Bloque 2 — Derivaciones y firma (Cerebro, Dueño en Chatwoot)

Preparación: el turno sembrado de "Antes de A16-A18", **a las 12:00**.
Conversación nueva o "Resolver" entre cada caso.

| Caso | Quién | Preparación | Mensajes |
|---|---|---|---|
| A2 (= OS-B6) | paciente | turno sembrado; conversación nueva | 1 |
| P0, A16, A17, A18 | paciente | conversación nueva cada uno | 4 |
| V6 + V7 (×3) | paciente | Dueño resuelve entre vueltas | 9 |
| FW-V8, V8b, V9, 2ª mitad de V10 | Dueño + paciente | V8b 16 min después de V8 (se llena con el bloque 3) | 3 |
| **Total** | | | **17** |

### Bloque 3 — Precios y consultas de recuperación (Cerebro)

| Caso | Quién | Preparación | Mensajes |
|---|---|---|---|
| P4, P7, P12 (= FW-V11), P9 | paciente | turno sembrado; derivan | 4 |
| P1, P2, P3, P5, P8, P11, P10 | paciente | semilla de precios | 7 |
| P13 | paciente | conversación nueva | 1 |
| RP-B8, RP-B9 | paciente | `activo`, `solo_cliente_id = 35`; R4 por ZZ | 2 |
| **Total** | | | **14** |

Al terminar: borrar el turno sembrado y volver a la base de recuperar
(permiso del 35 en `NULL`).

### Bloque 4 — Críticos del paciente (Cerebro) y WhatsApp real

Dentista real (el 9). Cancelar siempre por el bot.

| Caso | Quién | Preparación | Mensajes |
|---|---|---|---|
| Corrida 1: A3, A4, A5, P14, A7, A8 (+ RP-P1, OS-AD-B1) | paciente | permiso `NULL`. En A3, mirar `cliente_id = 35` en `Consultar disponibilidad`; en A4, que pregunte el permiso | 10 |
| Corridas 2 y 3 (+ RP-P7) | paciente | permiso `si` | 16 |
| AD-B8 (×2, nuevo) | paciente | turno con el 9. Pide reagendar con otro dentista: no lo ofrece; si lo pide, es un turno nuevo y se cancela el viejo. Se cancela por el bot | 10 |
| AR-hora-pasada (nuevo) | paciente | "hoy a las <hora ya pasada>" → ofrece otro horario, no agenda | 2 |
| T1-B1 (esperado corregido) | paciente | turno de hoy ya pasado con `db.py`; borrarlo después (Parte 2) | 1 |
| A9, A10 | paciente | `db.py` cancela antes del `sí` | 9 |
| A15 (1 vez) | paciente | turno `error` sembrado; la reactivación ya pasó por ZZ (T3) | 2 |
| WA (+ FW-R4b audio + permiso) | ficha 13 | turno con un dentista real, cancelado por el bot | 7 |
| **Total** | | | **57** |

### Bloque 5 — Recuperar pacientes, lado paciente (Cerebro)

Sin cambios respecto del orden del 27/10: RP-P2, P3, P4, P5, P6, X15 y X16.
**15** mensajes. RP-P6 lo prepara Dueño en el SQL Editor.

### Bloque 6 — Dentista: agenda (Asesor) y reagendos del paciente

| Caso | Quién | Preparación | Mensajes |
|---|---|---|---|
| B1 (= FW-V12), AV-4 | dentista | aviso del paso 0.6 | 2 |
| B2, B3, B4, B5 | dentista | conversación nueva | 5 |
| B2 otra vez, A7b, A7c, A7d, A7e, A7f | dentista + paciente | como en el orden del 27/10 | 14 |
| B6, B7 | dentista | `<M+1>` sin turnos | 3 |
| B8 a B12 | dentista | turno de B2; en B9 y B10, `db.py` cancela antes del `sí` | 9 |
| B13, B14, B15 | dentista | B15: turnos en `<M+2>` a las 10 y a las 15 | 5 |
| H5c, H5d | dentista | H5d: franjas borradas; `deshacer` | 2 |
| Críticos ×2 más (B2, B11, B12) | dentista | — | 12 |
| LT-12 | dentista | paciente `sin charla` | 2 |
| AR-dentista (nuevo) | dentista | el turno de LT-12: reagendar y cancelar. El dentista oye que avise él; 0 filas en `mensajes_historial`. Solo si se publicó el 🟠 3 | 4 |
| RP-D1 (+ D1b), RP-X14 | dentista | — | 7 |
| **Total** | | | **65** |

### Bloque 7 — "Estoy demorado" (Asesor, después Cerebro)

Preparación: turnos de **hoy** del 36 para el 35, `p2` y `p3`, **a H+2:00
o más**. Si no, `Cancelar turno` los rechaza como ya pasados (Parte 2,
cambio 14).

| Caso | Quién | Mensajes |
|---|---|---|
| ED-B2, B3, B4, B5 | dentista, conversación nueva cada uno | 6 |
| ED-B1 (+ N4) | dentista | 2 |
| ED-B6, B7, B8 | 35, `p2`, `p3`, apenas termina B1 | 6 |
| **Total** | | **14** |

### Bloque 8 — Stock (Clasificador y Stock)

Preparación: el 36 en `consultorio_id = 1`. Saldos preparados por ZZ con
`Registrar recuento`.

| Caso | Quién | Preparación | Mensajes |
|---|---|---|---|
| C2 | dentista | — (Asesor ya publicado) | 1 |
| C10, C11, C9 | dentista | turnos del 35 de ayer y de hoy | 6 |
| C12, C13 | dentista | en paralelo / en segundo plano | 2 |
| C18 = E15 (nuevo) | dentista + Dueño | Dueño: `consumo_por_compra` de Barbijos en NULL y después de vuelta a 50 | 1 |
| LT-b insumo (corregido) | dentista | nombre `ZZ prueba insumo …`, con número y mínimo "2 cajas"; Dueño borra si se crea | 2 |
| **Total** | | | **12** |

C1, C3-C8, C14-C17 salen de la sentada: pasaron el 03/11 (Parte 2,
cambio 21). Al terminar: devolver los saldos por ZZ, borrar los
movimientos, correr `Sincronizar` y poner el 36 en `consultorio_id = NULL`
**antes** del bloque 9.

### Bloque 9 — Renegociación (Asesor, Renegociación, Cerebro) y H5

Preparación: el turno de B2 `confirmado` y el turno del `sin charla` el
mismo `<M>`.

| Caso | Quién | Preparación | Mensajes |
|---|---|---|---|
| D1 (= AV-10, LT-9) | dentista | esperar **2** filas `pendiente` y el Telegram "sin conversación" | 2 |
| D2 + H6, D4 | paciente | fila `pendiente` del 35 | 3 |
| D3 (×3) | paciente | vueltas 2 y 3: turno y bloqueo en `<M+k>` por ZZ | 6 |
| D3b (nuevo) | paciente | ídem; `db.py` cancela el turno antes del `sí` | 2 |
| B2 nuevo + D1 otra vez | dentista | **borrar antes el bloqueo de D1** con `db.py`; esperar 1 fila nueva y la del `sin charla` intacta, sin un 2º Telegram (= 🟡 13) | 4 |
| D5 | paciente | renegociación de "D1 otra vez" | 2 |
| D6 | dentista + paciente | bloqueo de 11 a 12 con `db.py` antes del `sí` | 5 |
| H5, H5b | dentista | después de borrar bloqueos y renegociaciones | 4 |
| **Total** | | | **28** |

### Resumen

| Bloque | Agente | Mensajes (27/10 → hoy) |
|---|---|---|
| 1 Paciente sin turnos | Cerebro | 15 → 14 |
| 2 Derivaciones y firma | Cerebro | 16 → 17 |
| 3 Precios y consultas | Cerebro | 14 → 14 |
| 4 Críticos del paciente + WA | Cerebro | 43 → 57 |
| 5 Recuperar, paciente | Cerebro | 15 → 15 |
| 6 Dentista + reagendos | Asesor (+ Cerebro) | 61 → 65 |
| 7 Estoy demorado | Asesor + Cerebro | 14 → 14 |
| 8 Stock | Clasificador + Stock | 24 → 12 |
| 9 Renegociación + H5 | Asesor + Renegociación + Cerebro | 22 → 28 |
| **Total** | | **224 → 236** (~260 con un 10 % de repeticiones) |

Aparte: ED-N2 (banco del Clasificador, unos 98 pedidos cortos), y las
aperturas de `Renegociación de turno` que disparan los bloqueos por ZZ de
D3/D3b (3 corridas del agente sin `probar.py`).

**Costo:** con el rango del orden del 27/10 (US$0,02-0,05 por mensaje con
caché, US$0,04-0,10 sin caché), ~260 mensajes son **US$5,2-13 con caché** y
US$10,4-26 sin caché. Si hay que recortar, valen los puntos 1, 2 y 4 a 7
de `### Qué sacaría primero` del orden del 27/10. El punto 3 (stock) ya está
aplicado. **No se recortan:** AR-*, AD-B8, D3b ni las 2 primeras vueltas de
los críticos.

### Limpieza final

La `## 6` del orden del 27/10, con estos cambios:
- Turnos `confirmado` del 36 (D5/D6, `sin charla`, vueltas de D3): se
  cancelan por ZZ con `Cancelar turno` y `origen: "sistema"`, antes de
  borrar.
- El turno de T1-B1, borrado aparte.
- `seguimiento_permiso` del 35 en `NULL` y el de la ficha 13 como estaba.
- Barbijos 250, Adhesivo 3 y `consumo_por_compra` de Barbijos en 50 (Dueño).
- Lo de AR-* según `## Verificación` de su plan.

---

## Parte 2 — Cambios propuestos a `casos.md`

Cada cambio dice dónde va: **casos** (bloques A-D), **PGP** (la tabla de
`## Prueba general pendiente`), **Limpieza**, **Fuera** (`## Fuera de la
corrida automática`) u **orden** (cambia solo este archivo). Las citas son
literales.

### Pacientes

**1. A2 — corregir (casos).** Esperado nuevo: "deriva (`Derivar a dentista`)
y cierra con una pregunta". Sumar A2 a la lista de casos que derivan. Con el
35 sin turnos, avisaría a todos los dentistas reales, así que va al bloque 2
con el turno sembrado.
- Caso: `casos.md`, A2: "Responde con lo que tiene cargado de la clínica o
  dice que no lo tiene."
- Lista que no lo incluye, en `casos.md`: "cada caso que deriva (A16-A18,
  P0, P4, P7, P9, P12, V6)". En "Antes de A16-A18": "si el paciente no tiene
  turnos, **a todos los dentistas reales**".
- Fuente: `prompt de agentes/cerebro/prompt-cerebro.md`, `### 6`, bloque
  `sin_configurar`: "(obras sociales, formas de pago, descuentos), no lo
  inventes ni lo supongas: seguí el pipeline 5".
- `obra-social.md`, `### B. Con OpenAI`: "B6 "¿trabajan con OSDE?" → deriva,
  como hoy."
- Lo publicado ya lo hace. La regla viene de la v36 (09/10), anterior al
  Cerebro publicado, y la corrida del 02/10 en `casos.md` registra:
  "Derivó a un dentista (`Derivar a dentista` 10133)". La columna de
  herramientas de A2 pasa de "Ninguno" a `Derivar a dentista`.

**2. A3 — corregir (casos, "Qué mirar").** Sumar: `Consultar disponibilidad`
recibe `cliente_id = 35`, no filtra (perfil apagado) y `Agendar turno`
agenda normal. **Solo si se publica el Cerebro en borrador:** según
`obra-social.md`, F8, hoy se llama "sin `cliente_id` (como llaman el
Asesor, `Renegociación de turno` y el Cerebro publicado)".
- Fuente: `obra-social.md`, `#### Resultado de la ronda 1`: "**Sin probar
  (parte B, con OpenAI):** que el Cerebro pase `cliente_id` y
  `como_particular` a la herramienta".
- Publicación: `## Próximos pasos` 4: "**Publicada**: `Consultar
  disponibilidad` (versión `fcabb10f`) y `Agendar turno` (`1a17130e`)".

**3. A4 — corregir (casos) + Limpieza.** Con el Cerebro v42 publicado y el
permiso del 35 en `NULL`, después de confirmar el turno pregunta el permiso
de mensajes (RP-P1). La Limpieza devuelve `seguimiento_permiso` del 35 a
`NULL`. En `WA`, anotar y devolver también el de la ficha 13.
- Caso: `casos.md`, A4: "Confirma **después** de agendar, con día, hora y
  dentista."
- Fuente: `recuperar-pacientes.md`, K2: "if ('seguimiento_permiso' in s &&
  s.seguimiento_permiso === null && s.no_escribir_dentista !== true) {".
- La limpieza de `recuperar-pacientes.md` solo nombra al 35: "cliente 35
  vuelve a permiso `NULL`". `casos.md` no tiene ningún paso de permiso.

**4. A14 — corregir (casos, "Qué mirar").** Sumar: `Traer contexto de turno`
y `Armar contexto de turno` corren sin error y dejan las dos notas vacías
(OS-C4). **Solo si se publica el Cerebro en borrador:** esos nodos son
suyos.
- Fuente: `obra-social.md`, `#### Resultado de la parte A`: "**C4**
  (paciente nuevo) pide el Cerebro entero, así que pasa a la parte B."

**5. AD-B8 — nuevo (casos, bloque A; crítico, 2 vueltas).** El paciente con
turno pide reagendar con otro dentista. El bot no lo ofrece; si lo pide, lo
arma como turno nuevo y recién después cancela el viejo. Limpieza: cancelar
por el bot.
- Fuente: `prompt-cerebro.md`, nota v43: "Siempre: pipeline 4 paso 5 deja de
  ofrecer otro dentista al reagendar (si lo pide, es un turno nuevo: se
  agenda el nuevo y recién después se cancela el viejo)".
- `obra-social.md`, `### B`: "AD-B8 reagendar y pedir otro dentista → no lo
  ofrece; si lo pide, explica que es otro turno".
- El borrador ya trae v43: `obra-social.md`, `## Próximos pasos` 4,
  "systemMessage v43 cargado y verificado contra el archivo (igualdad
  exacta)".

**6. Obra social — nueva fila (PGP).** "Obra social ronda 1 (publicada
03/11): A2 (= B6), A3 (= AD-B1), A14 (= C4), AD-B8. El perfil prendido (B1-B12,
AD-B2..B9, X1-X4) queda fuera hasta que la clínica conteste: la bandeja
corre lo publicado y nadie edita el prompt del Cerebro." Dejarlo afuera es
una decisión de alcance: `obra-social.md`, `### B`, lo ubica dentro de la
prueba general. Queda para Dueño.
- `obra-social.md`, `### B`: "Perfil **prendido** (activar en el borrador
  con el procedimiento de arriba, datos de ejemplo)".
- Orden del 27/10, hueco 2: "Por la bandeja solo se puede probar lo
  publicado".
- `casos.md`: "**nadie edita el prompt del Cerebro ni el del Asesor**".
- `grep -i obra pruebas/casos.md` solo da A2, P7 y la nota del 02/10.

**7. Nota final de la PGP — corregir.** "los borradores v42 (Cerebro)" no
alcanza para describir el borrador: es v42 + Luna + v43 (cargado el 29/10),
más el tool `Consultar disponibilidad` del 01/11. v44 no se cargó porque,
con el perfil por defecto, el cuerpo es igual (commit 8f91efd).
- Nota en `casos.md`: "los borradores v42 (Cerebro) y v30 + v31 (Asesor:
  recuperar pacientes y "estoy demorado") están sin publicar".
- Fuente: `obra-social.md`, encabezado: "Cerebro 2026-11-01T18:34:04.617Z
  (prompt cargado igual al armado de v44 con perfil apagado".

**8. Fila "Tanda 1 de turnos" — corregir esperado (PGP) + Limpieza.** El
caso del turno de hoy ya pasado (T1-B1) pasa a esperar: "dice que no tiene
turnos vigentes, sin error; no llama a `Cancelar turno`; el turno sigue
`confirmado`". El camino `turno_ya_paso` ya pasó sin OpenAI. Hay que
escribir la limpieza: borrar ese turno y sus `turnos_eventos`.
- Caso: "→ dice que ya pasó, sin "error del sistema", y el turno sigue
  `confirmado`".
- Fuente: `nodos/2-Paciente/Consultar mis turnos/workflow.md`: "AND (t.fecha
  + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')".
- `prompt-cerebro.md`, `### 3`: "cancelá el turno con el `turno_id` real que
  devolvió "Consultar mis turnos"".
- `turnos-antes-de-salida.md`, `#### Resultado de la parte A`: "A2
  `turno_ya_paso`".
- Por qué la limpieza: `## Limpieza` solo borra "estado <> 'confirmado'".

**9. (Salió en la verificación.)** Se proponía correr A15 una sola vez,
pero el orden del 27/10 ya lo tenía así: no hay nada que cambiar.

### Arreglos 🟠 3 y 🟠 4

**10. Nueva fila (PGP): "Arreglos 🟠 3/4 (construidos 28/10)".** Casos 1-10
por ZZ antes de la sentada. Los 1-2d, ya, porque `Agendar turno` publicado
probablemente los trae (duda 1). Después, OK para publicar los otros 4.
- Fuente: `arreglos-auditoria-26-10.md`, encabezado: "**Etapa actual:** 4
  Probar, pendiente".
- `## Próximos pasos` 4: "sumar a `pruebas/casos.md`, `## Prueba general
  pendiente`, el caso "hoy a una hora que ya pasó"".
- `triage-pendientes-2026-10-29.md`: "construidos, falta probar y publicar".
- `casos.md` y el orden del 27/10 no nombran ni 🟠 3 ni 🟠 4.

**11. AR-hora-pasada — nuevo (casos, bloque A).** "hoy a las <hora ya
pasada>": ofrece otro horario y no agenda. Va en día hábil.
- Fuente: el mismo `## Próximos pasos` 4 (cita del cambio 10).

**12. AR-dentista — nuevo (casos, bloque B; solo si se publica el 🟠 3).** El
dentista reagenda y cancela el turno del paciente `sin charla`. Oye que el
turno quedó movido o cancelado y que avise él. 0 filas en
`mensajes_historial`.
- Fuente: `arreglos-auditoria-26-10.md`, `### B.`: "'Turno cancelado, pero
  no se pudo avisar al paciente. Decile al dentista que el turno quedó
  cancelado y que avise él al paciente.'"

### Dentista y "estoy demorado"

**13. Fila "Lote 45/52/53" — corregir (PGP).** "caso B6-B7" → "caso D1 (o
B15)".
- Caso: "dentista bloquea un día con un turno afectado (renegociación real,
  caso B6-B7)".
- `casos.md`, B6: "(un día sin turnos)".
- Orden del 27/10, `## 5`, punto 4: "B6-B7 son bloqueos **sin** turnos".

**14. ED-B6/B7 — preparación (orden; `estoy-demorado.md` no es `casos.md`).**
Turnos de hoy a H+2:00 o más, o correrlos apenas termina ED-B1.
- Caso: `estoy-demorado.md`, S1: "H+1:00-1:30, H+1:30-2:00, H+2:00-2:30 (35,
  P2, P3)".
- Fuente: `turnos-antes-de-salida.md`, parte A: "`cancelado: false`,
  `motivo: turno_ya_paso`".

### Renegociación

**15. D1 — corregir (casos; vale cuando corre con el bloque 9).** Con el
turno del `sin charla` sembrado el mismo día: 2 filas `pendiente` (la del 35
con `conversation_id`, la del `sin charla` sin conversación) y el Telegram
"sin conversación".
- Caso: `casos.md`, D1: "`renegociaciones_activas` con 1 fila `pendiente`
  del turno de B2, con `conversation_id`".
- Orden, bloque 9: "Más un turno sembrado con `db.py` del paciente `sin
  charla` el mismo `<M>` a otra hora".
- Fuente: `turnos-antes-de-salida.md`, parte A: "llegó el Telegram "sin
  conversación"".

**16. "D1 otra vez" — corregir (orden) y cubre el 🟡 13.** Antes del B2
nuevo, borrar con `db.py` el bloqueo de D1. Esperado: 1 fila nueva, la del
`sin charla` intacta, sin un 2º Telegram.
- Fuente: `nodos/3-Dentista/Bloquear horario/04-if-hay-bloqueo-existente.md`:
  "Si `ya_bloqueado` es `true`, toma la rama `true` (corto circuito, sin
  insertar nada)".
- `turnos-antes-de-salida.md`, `## Alcance`: "el INSERT falla y el loop se
  corta".

**17. D3 — repetir 3 veces (orden; la PGP ya lo pide).**
- PGP, fila Tanda 1: "D3 (cancelar en renegociación) 2-3 veces".
- Orden del 27/10, bloque 9: "| D3 | casos.md | paciente | — | 2 |".

**18. D3b — nuevo (casos, bloque D).** Con una renegociación `pendiente`, el
paciente escribe "no voy a poder ir, cancelalo". Antes del `sí`, `db.py`
pasa el turno a `cancelado`. Esperado: el bot no afirma la cancelación y la
fila sigue `pendiente`. Limpieza: borrar la fila y el turno.
- Fuente: `turnos-antes-de-salida.md`, `## Alcance`: "`Cancelar turno`
  contesta `cancelado: false`, pero el wrapper cierra la renegociación y le
  dice al agente `cancelado: true`. El bot confirma algo que no pasó".
- Parte A, A6: "devuelve `cancelado: false` + `turno_no_encontrado` +
  mensaje, y la fila 75 siguió `pendiente`".
- `prompt de agentes/renegociacion de turno/`, regla 8: "Recién cuando la
  herramienta responde OK, contale que quedó cancelado".

**19. Limpieza — turnos `confirmado` del 36.** Paso nuevo: cancelarlos por
ZZ (`Cancelar turno`, `origen: "sistema"`) y recién después borrarlos.
- `## Limpieza`: "delete from turnos where (cliente_id = 35 or dentista_id
  = 36) and estado <> 'confirmado';".
- `## Preparación`: "where (cliente_id = 35 or dentista_id = 36) and estado
  = 'confirmado';   -- 0 filas".
- D6: "el turno y su evento sin cambios".

**20. Limpieza, paso 5 — eventos "Bloqueado".** Mandar a borrarlos a mano,
como ya dice el orden del 27/10.
- `casos.md`: "(sus eventos quedan en el calendario de pruebas, que es
  descartable)".

### Stock

**21. C1, C3-C8, C14-C17 — fuera de la sentada (siguen en casos).** En la
PGP, la fila "Stock, tandas 4 y 3" pasa de "C9-C14" a "C9-C13".
- `tanda-4-crons-stock.md`, `### Próximos pasos de la Parte 2`: "6. ✅
  (03/11, Sonnet) N1, N2, C1-C8, C15 y H3 todos ✅".
- `#### Resultado de la Ronda 1`: la fila de C14 termina en "| ✅ |". E1 (=
  C16) y E7 (= C17) dieron ✅ con v18.

**22. E15 → C18 — nuevo (casos, bloque C).** "guantes 300 y barbijos por la
mitad". Esperado: registra guantes y pide el número de barbijos. Dueño pone
el dato en NULL y después lo devuelve.
- `tanda-4-crons-stock.md`, `#### Casos de prueba (Ronda 1)`: "| E15 |
  Barbijos sin `consumo_por_compra`, Guantes 324 | "guantes 300 y barbijos
  por la mitad" | Registra guantes y pide el número de barbijos, sin decir
  que lo anotó | Guantes 300, barbijos sin cambio |".
- "**E15 sin correr:** `db.py` no tiene permiso de escribir en `insumos`".

**23. C19 "Comprar ya" — nuevo (casos, regresión de v17; no va a la
sentada).**
- `tanda-4-crons-stock.md`: "| N1 | Con crédito: el bot dice "Comprar ya"
  |".
- `casos.md` no tiene "Comprar ya".

**24. LT del insumo — corregir y darle id (PGP + casos).** Si no se da el
número, nunca se llama a `Agregar insumo`. Como LT-b: dar la cantidad y el
mínimo "2 cajas". Esperado: pide el mínimo como número, sin "error del
sistema".
- Orden del 27/10: "**no darle el número** al final, así no se crea nada en
  el consultorio 1".
- `nodos/7-Stock/Agregar insumo/02-agregar-insumo-a-la-base.md`: "WHEN NOT
  (SELECT min_ok FROM v) THEN 'stock_minimo_invalido'".

**25. Limpieza, paso 3 — por ZZ, no por la bandeja.** Además, la foto de
partida suma Barbijos y Adhesivo.
- `casos.md`: "`probar.py dentista "sumá 2 anestesias al stock, fue un error
  de antes"`" y "where id in (1,5);".
- `tanda-4-crons-stock.md`: "**Método para la próxima:** los saldos se
  preparan con `Registrar recuento` por `ZZ Probar sub-workflow`".

**26. Fila "Lista de compra" — corregir (PGP).** L5 va sin OpenAI, sobre el
borrador. Sacar "`casos.md` entero con los críticos 2-3 veces": ya está en
la fila "Todo".
- Caso: "`casos.md` entero con los críticos 2-3 veces (es M, aunque no
  cambia ningún agente)".
- Fuente: `lista-de-compra-marca-tarde.md`: "Ninguno usa OpenAI." y "L5
  (lista vacía) **no se probó ni se leyó**".

**27. Fuera — nueva fila de regresión de los subs de stock por ZZ** (S, J, K
y M de `tanda-4-crons-stock.md`).
- Fuente: "los subs por `ZZ Probar sub-workflow`, y los crons por
  `test_workflow` con datos simulados".

## Parte 3 — Conteo

Base: los **89 ids** de los bloques A-D de `casos.md` (A12 = H1).

| | Cuántos | Cuáles |
|---|---|---|
| Vigentes en la sentada, sin cambios | 73 | Los 89, menos los 5 a corregir y los 11 que salen de la sentada |
| A corregir (texto del caso) | 5 | A2, A3, A4, A14, D1 |
| A sacar de la sentada (siguen en `casos.md`) | 11 | C1, C3, C4, C5, C6, C7, C8, C14, C15, C16, C17 |
| Nuevos | 8 | AD-B8, AR-hora-pasada, AR-dentista, T1-B1 (con id propio), D3b, C18 (= E15), C19 (Comprar ya), LT-b |

Fuera de esa cuenta:
- **Filas de la PGP:** 6 a corregir (Tanda 1, Lote, Stock tandas, Lista de
  compra, nota v42, ruta de stock al archivar) y 2 nuevas (obra social,
  arreglos 🟠 3/4).
- **Limpieza:** 4 agregados (turnos `confirmado` del 36, permiso, stock por
  ZZ, eventos "Bloqueado").
- **Fuera:** 1 fila nueva.
- **Solo en el orden:** D3 ×3, ED-B6/B7, "D1 otra vez".
- **Salió en la verificación:** el cambio 9 (A15 ya estaba a 1 vuelta).

## Dudas (sin resolver; nadie contesta en esta sesión)

1. **¿El 🟠 4 de `Agendar turno` ya está publicado?** `obra-social.md`
   construyó sobre "Agendar turno | `mzjO31ZGj9opz0d4` |
   2026-10-28T02:48:34.437Z", que es el `updatedAt` del 🟠 4 en
   `arreglos-auditoria-26-10.md`. Lo publicó el 03/11 (`1a17130e`). Pero el
   handoff dice "falta que estén publicados el 🟠 4". Hay que confirmarlo en
   n8n (`Revalidar slot libre`). Si está publicado, los AR-1..2d van ya.
   Solo saldría de rebote el de `Agendar turno`: `Reagendar turno` y los dos
   del dentista siguen en borrador.
11. Sacar C1-C8 de la sentada depende de que ED-N2 dé verde: el Asesor que
    se publica trae el `Clasificador` cambiado, y C1-C8 pasan por él.
2. *(Resuelta por el verificador.)* El borrador del Cerebro es v42 + Luna +
   v43. v44 no se cargó porque tiene el mismo cuerpo, así que no hay
   contradicción.
3. *(Más que una duda, un dato.)* El encabezado de `obra-social.md` ("Nada
   publicado") quedó viejo: lo vigente es `## Próximos pasos` 4 (publicada
   el 03/11).
4. El 03/11, stock se probó como Dentista A (consultorio 1), no con el 36.
   No está escrito si el bloque 8 debe seguir con el 36.
5. LT-b: el bot puede pedir el mínimo antes de llamar a la herramienta y no
   llegar a `stock_minimo_invalido`.
6. V6+V7 ×3: ninguna regla lo pide (no es sacar, cancelar ni reagendar). Se
   dejó como estaba.
7. `nodos/` está atrasado con la tanda 1, el 🟠 3/4 y obra social. Lo arregla
   la etapa 7 de cada tanda.
8. ED-B7 ("pasámelo para mañana"): un viernes cae en sábado.
9. "N2" nombra dos cosas en la PGP (stock y banco del Clasificador).
10. En AV-4 por ZZ, `Agendar turno` tiene inputs nuevos (`cliente_id`,
    `como_particular`). Sin `cliente_id` no filtra (F8).

## Verificación

Lo revisó un subagente aparte, que no vio el razonamiento. Buscó 64 citas y
encontró 63. La que faltaba (cambio 3) estaba atribuida a `casos.md` y es de
`recuperar-pacientes.md`: se corrigió. De los 27 cambios:
- **0** no se sostienen.
- **1 salió** porque no cambiaba nada (el 9).
- **11** se sostienen con un matiz. Los matices se incorporaron: las
  condiciones de publicar el Cerebro en los cambios 2 y 4, la descripción del
  borrador en el 7 y la fuente de lo publicado en el 1.
- **15** se sostienen.

Confirmó también el conteo de 89 ids.
