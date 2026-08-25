# Corrección de duplicados en DB

## Contexto

Cuando falla la sincronización de un turno con Google Calendar, el turno
queda `estado='error'` en la base (mecanismo ya construido en el plan
abierto de retry/rollback, `today's plan/latest.md`). Si el paciente le
pide al bot que reintente, el agente vuelve a llamar a la tool "Agendar
turno" con los mismos datos — que siempre hace un `INSERT` nuevo, nunca
reintenta sobre la fila que ya quedó en `error`. Esto genera turnos
duplicados con exactamente las mismas características (cliente, dentista,
tratamiento, fecha y hora).

Se confirmó el problema con datos reales de producción: `cliente_id=13`
tiene 16 turnos en `estado='error'`, varios con fecha/hora/dentista/
tratamiento **idénticos** entre sí (ej. ids `58,59,60,61`, los cuatro para
2026-08-19; ids `62,63,64`, los tres para 2026-08-18).

El riesgo no es que la disponibilidad se vea mal calculada — los turnos
`error`/`cancelado` ya están correctamente excluidos de `Revalidar slot
libre` (esa query solo cuenta `estado='confirmado'`). El riesgo real es
que cada fila duplicada es un intento de sincronización **independiente**:
si la falla de Calendar es intermitente, nada impide que dos de esos
intentos (el reintento del mismo paciente, y el de otro paciente que
agendó esa hora mientras figuraba libre) terminen sincronizando con éxito
por separado — ahí sí quedan dos turnos `confirmado` para el mismo
horario, con pacientes distintos.

## Alcance

**Incluido:**
- Modificar "Agendar turno" (`mzjO31ZGj9opz0d4`) para reutilizar una fila
  `error` existente con las mismas características, en vez de insertar una
  fila nueva, cuando el paciente reintenta agendar el mismo turno.

**Explícitamente fuera de esta etapa:**
- Cualquier tool nueva de "reintentar turno" que el agente tenga que
  llamar explícitamente — se descartó, ver decisión 1.
- Completar/activar el workflow "Limpieza de turnos sin calendario"
  (`o7DqMpzd02H9Fklp`) — se descartó, ver decisión 2.
- El hallazgo del turno `id=64` (quedó `error` con `google_event_id`
  cargado) — investigado y cerrado: fue un reintento manual de Dueño en la
  UI de n8n durante una prueba, no un comportamiento de producción. No
  requiere ningún cambio.
- Limpieza de los 16 turnos duplicados de prueba ya existentes — queda
  como paso opcional aparte, no es parte del mecanismo del fix.

## Decisiones (con el porqué)

### 1. Reutilizar la fila `error` existente, no una tool nueva de reintento
En vez de agregar una tool nueva que el agente llame explícitamente para
reintentar un turno puntual (pasándole el `turno_id` del intento
fallido), la deduplicación se resuelve del lado del backend: "Agendar
turno" busca sola si ya hay una fila `error` con las mismas
características antes de insertar.

**Por qué**: una tool de reintento explícita necesitaría que el agente
recuerde o reciba el `turno_id` del intento fallido en la conversación —
dependencia de memoria del LLM para un dato crítico de negocio, el mismo
patrón de riesgo que ya obligó a rediseñar el estado de las
renegociaciones (tabla en DB, no memoria del modelo). Con este enfoque el
agente sigue llamando "Agendar turno" exactamente igual que hoy, sin
ningún cambio de prompt ni tool nueva.

### 2. Descartado: completar/activar "Limpieza de turnos sin calendario"
Existía un workflow viejo en n8n con ese nombre, inactivo — solo un
`SELECT` sin ninguna acción conectada después. Se decidió no completarlo
ni activarlo.

**Por qué**: es un mecanismo de reconciliación por cron (limpiar turnos
fantasma después de que ya existen), enfoque que ya se había evaluado y
descartado explícitamente a favor de "todo-o-nada con reintentos" al
diseñar el manejo de errores de sync. Además, aunque se completara, no
evita que se sigan generando duplicados nuevos en cada reintento — solo
barrería síntomas viejos, no la causa.

### 3. Sin lógica extra para el caso en que la fila reutilizada ya tiene `google_event_id`
Al reutilizar una fila `error`, no hace falta chequear aparte si esa fila
ya tiene un evento de Calendar creado.

**Por qué**: el sub-workflow "Sincronizar turno con Calendar" ya decide
solo, mirando si el turno tiene `google_event_id`, si tiene que hacer
`PATCH` (evento existente) o `POST` (evento nuevo). Reutilizar la fila y
volver a llamarlo aprovecha esa lógica ya construida sin tocarla.

### 4. Nodo de fusión antes de llamar a "Sincronizar turno con Calendar"
Se agrega un nodo intermedio (`Preparar id para sync`) que junta las dos
rutas posibles (fila nueva insertada / fila `error` reutilizada) antes de
llamar al sub-workflow de sync.

**Por qué**: el nodo `Marcar turno con error de sync` referencia hoy al
nodo `Insertar turno` **por nombre** para recuperar el `id` del turno. Si
el camino real de la ejecución fue por la fila reutilizada, ese nodo
nunca corrió y la referencia se rompe. Con un único nodo de fusión hay un
punto estable para referenciar sin importar qué rama se disparó.

### 5. Plan separado del plan abierto de retry/rollback de sync
Este plan queda en su propio archivo, no se mezcla con `today's plan/
latest.md` (retry/rollback de sync Calendar/DB).

**Por qué**: son temas relacionados pero de alcance distinto — ese plan
resuelve qué pasa cuando falla la sincronización de un turno puntual
(reintentos automáticos, rollback), este resuelve qué pasa cuando el
paciente pide agendar de nuevo el mismo turno después de un error ya
registrado. Mezclarlos complicaría seguir el estado de cada uno por
separado.

### 6. Limpieza de los duplicados de prueba, aparte y opcional
Los 16 turnos `error` duplicados de `cliente_id=13` no se borran como
parte de este plan.

**Por qué**: son datos de prueba de Dueño, no pacientes reales, y ya están
excluidos de la disponibilidad — no bloquean nada ni afectan el fix.
Borrarlos es housekeeping, no corrección de un problema activo.

## Nodos, parámetros, credenciales y servicios definidos

### Estado actual del tramo a modificar (para referencia)
`¿Slot libre?` (rama TRUE) → `Duración del tratamiento` → `Calcular
hora_fin` → `Insertar turno` → `Call 'Sincronizar turno con Calendar'` →
`¿Sync exitosa?` → (FALSE) → `Marcar turno con error de sync` (usa
`{{ [$('Insertar turno').item.json.id] }}` como Query Replacement).

### Nodo: `Buscar turno error existente` (`n8n-nodes-base.postgres`, v2.6)

Busca si ya existe un intento fallido anterior con exactamente las mismas
características del turno que se está por agendar.

**Ubicación en n8n:** Parameters → Query

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Operation | Execute Query |
| Always Output Data | Activado (si no encuentra nada, igual tiene que pasar un item vacío al `IF` siguiente, no cortar la ejecución) |

**Parámetros extensos:**

**Campo: Query**
```sql
SELECT id FROM turnos
WHERE cliente_id = $1
  AND dentista_id = $2
  AND tratamiento_id = $3
  AND fecha = $4
  AND hora_inicio = $5
  AND estado = 'error'
ORDER BY created_at DESC
LIMIT 1
```
Query Replacement: `{{ $('Agendar turno').item.json.cliente_id }},{{ $('Agendar turno').item.json.dentista_id }},{{ $('Agendar turno').item.json.tratamiento_id }},{{ $('Agendar turno').item.json.fecha }},{{ $('Agendar turno').item.json.hora_inicio }}`

**Credencial:** `Postgres account` (`BxgCJtUlvqAcshZQ`)
**Conecta desde:** `¿Slot libre?` (rama TRUE) — reemplaza el wire directo
que hoy va a `Duración del tratamiento`.
**Conecta a:** `¿Existe turno error previo?`

### Nodo: `¿Existe turno error previo?` (`n8n-nodes-base.if`, v2.3)

Decide si hay que reutilizar una fila existente o insertar una nueva.

**Ubicación en n8n:** Parameters → Conditions

**Parámetros simples:**

| Campo | Valor |
|---|---|
| Condición | `{{ $json.id }}` no está vacío (`is not empty` / `!== undefined`) — mismo patrón que usa `Cliente existe` |

**Credencial:** ninguna
**Conecta a:** rama TRUE → `Reactivar turno existente`; rama FALSE →
`Duración del tratamiento` (rama existente sin cambios).

### Nodo: `Reactivar turno existente` (`n8n-nodes-base.postgres`, v2.6)

Vuelve a poner en `confirmado` la fila `error` encontrada, para
reintentar la sincronización sobre esa misma fila.

**Ubicación en n8n:** Parameters → Query

**Campo: Query**
```sql
UPDATE turnos SET estado = 'confirmado' WHERE id = $1 RETURNING id
```
Query Replacement: `{{ $json.id }}`

**Credencial:** `Postgres account` (`BxgCJtUlvqAcshZQ`)
**Conecta desde:** rama TRUE de `¿Existe turno error previo?`
**Conecta a:** `Preparar id para sync`

### Nodo: `Preparar id para sync` (`n8n-nodes-base.set`, v3.4)

Punto de fusión entre la ruta de fila nueva y la ruta de fila reutilizada,
para que haya un único nodo estable al que referenciar más adelante (ver
decisión 4).

**Ubicación en n8n:** Parameters → Fields to Set

| Campo | Tipo | Valor |
|---|---|---|
| `id` | Number | `{{ $json.id }}` |

**Credencial:** ninguna
**Conecta desde:** `Insertar turno` **y** `Reactivar turno existente`
(las dos rutas confluyen acá).
**Conecta a:** `Call 'Sincronizar turno con Calendar'` (reemplaza el wire
directo que hoy sale de `Insertar turno`). El mapeo de esa tool
(`turno_id: {{ Number($json.id) }}`) no cambia.

### Nodo existente a editar: `Marcar turno con error de sync`

**Ubicación en n8n:** Parameters → Query → Query Replacement

Cambiar de `{{ [$('Insertar turno').item.json.id] }}` a
`{{ [$('Preparar id para sync').item.json.id] }}`.

Ningún cambio en `prompt-cerebro.md` ni en ninguna otra tool.

## Próximos pasos

1. Armar los 4 nodos nuevos en "Agendar turno" (modo profesor, en el
   orden de arriba).
2. Reconectar el flujo según lo descripto (rama TRUE de `¿Slot libre?` →
   nodo nuevo; las dos rutas confluyen en `Preparar id para sync`).
3. Editar la Query Replacement de `Marcar turno con error de sync`.
4. `n8n_validate_workflow` sobre "Agendar turno" — confirmar 0 errores.
5. Probar los casos de la sección Verificación.
6. Con las pruebas confirmadas: actualizar `nodos/nodos-Agendar turno/`
   (si existe esa carpeta) o el índice/nota correspondiente, y marcar este
   plan como cerrado.
7. Ofrecerle a Dueño el `DELETE` puntual para limpiar los 16 duplicados de
   prueba de `cliente_id=13`, para que lo corra en el SQL Editor de
   Supabase si quiere (housekeeping opcional, ver decisión 6).

## Verificación

- `n8n_validate_workflow` sobre "Agendar turno" después de armar los
  nodos — 0 errores esperados.
- **Caso normal (sin turno error previo)**: agendar un turno nuevo de
  punta a punta por WhatsApp — debe seguir insertando una fila nueva como
  hoy (rama FALSE del `IF` nuevo), sin activar el camino de reuso.
- **Caso de reintento tras fallo**: forzar un fallo de sync (ej.
  desconectar momentáneamente la credencial de Calendar), agendar un
  turno → queda `estado='error'`. Reconectar la credencial, pedir
  "intentá de nuevo" por WhatsApp → confirmar en Supabase que es la
  **misma fila** (mismo `id`, mismo `created_at`) la que pasó a
  `estado='confirmado'` con `google_event_id` cargado — no una fila
  nueva.
- Confirmar con `n8n_executions` (`get`, modo `filtered` sobre los nodos
  nuevos) que la ejecución realmente pasó por `Buscar turno error
  existente` → `¿Existe turno error previo?` → la rama correcta en cada
  caso.
- Repetir el reintento una tercera vez sobre el mismo turno para confirmar
  que sigue sin crear una segunda fila duplicada.
