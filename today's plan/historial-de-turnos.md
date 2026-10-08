# Historial de turnos — medir hoy lo que el panel va a mostrar mañana

## Contexto

Dueño quiere estadísticas de la clínica: cuántos turnos se agendan, cuántos se
cancelan, cuántos se mueven y, sobre todo, cuántos pacientes no vienen. Las
estadísticas van a vivir en el **panel central** que se construye cuando el
sistema esté completo (agenda, chat con pacientes, stock, historial clínico y
estadísticas en un solo lugar; ver `futuras mejoras/panel-central.md`). No van
por WhatsApp.

Mostrar las estadísticas puede esperar al panel. **Medir no.** Hoy la base no
guarda la historia de un turno:

- `turnos` tiene una sola fila por turno, con su estado actual. No hay ninguna
  tabla de historial en el proyecto.
- **Reagendar pisa la fila.** Cambia fecha y hora sobre el mismo registro y lo
  deja en `confirmado`. En la base hay 0 turnos en estado `reagendado` y 7
  confirmados modificados después de crearse: la fecha original de esos 7 no
  está en ningún lado.
- Una cancelación queda como `cancelado`, pero no se sabe quién canceló
  (paciente, dentista o el sistema) ni con cuánta anticipación.

Todo lo que no se guarde desde ahora se pierde, y no se recupera. Por eso esto
va **ahora**: todos los turnos de la base son de prueba, así que cambiar la
tabla no tiene ningún costo. Cuando entre el primer turno real, cada movimiento
sin registrar es un dato perdido para las estadísticas del panel.

## Alcance

**Incluido:**

- Una tabla de eventos de turnos que registra cada creación, cada cambio de
  estado y cada cambio de fecha, hora o dentista.
- Un campo para saber quién hizo cada cambio (paciente, dentista, sistema o,
  más adelante, el panel).
- Completar ese campo en los workflows que escriben en `turnos`.

**Explícitamente fuera de esta etapa:**

- **Las estadísticas en sí** (consultas, gráficos, pantalla). Viven en el panel
  central, que es un proyecto aparte y posterior.
- **Un pipeline en WhatsApp** para preguntar estadísticas. Descartado: el lugar
  de las estadísticas es el panel.
- **Motivo de cancelación en texto libre** ("se enfermó", "viaje"). Pedirlo
  agrega fricción a cada cancelación y nadie lo contesta. Se reabre si el panel
  muestra que hace falta.
- **Rellenar el historial de los turnos que ya existen.** Son todos de prueba:
  el historial arranca vacío y las estadísticas cuentan desde el primer turno
  real.

## Decisiones (con el porqué)

### 1. Se mide en la base, no en n8n

El registro lo hace la propia base de datos (un trigger sobre `turnos`), no
cada workflow por su cuenta. Cualquier cosa que escriba en `turnos` genera su
evento sola.

**Por qué**: hoy escriben en `turnos` una docena de workflows (agendar,
cancelar y reagendar, cada uno en versión paciente y dentista, más
renegociación, el vencimiento de renegociaciones y el cierre de día), y el panel
va a sumar otro escritor más. Si cada uno tuviera que acordarse de registrar su
evento, el primero que se olvide deja un agujero silencioso en las estadísticas,
y nadie lo nota hasta que los números no cierran. En la base no se puede
olvidar: cubre los escritores de hoy y los de mañana sin tocar ninguno. Además
respeta la arquitectura acordada para el panel —n8n y el panel son dos clientes
independientes de la misma base—: la medición vive en la base, así que no
depende de ninguno de los dos.

### 2. El registro nunca puede romper un turno

Si por cualquier motivo el evento no se puede guardar, el turno se guarda igual
y el fallo queda como advertencia en los logs de Supabase.

**Por qué**: el trigger corre en cada turno que agenda el bot real, todos los
días. Una estadística incompleta es un problema menor; un paciente que no puede
agendar porque falló el historial es un problema grave. Es el mismo criterio del
patrón que ya se usa en los avisos: lo accesorio nunca tira abajo lo principal.

### 3. Solo se registra lo que cambia algo para las estadísticas

Se registran tres tipos de evento: **creado**, **cambio de estado** (cancelado,
atendido, ausente, error) y **reprogramado** (cambió la fecha, la hora o el
dentista). Cada evento guarda el valor anterior y el nuevo. Los cambios internos
—los flags de recordatorio enviado, el id del evento de Calendar— no generan
eventos.

**Por qué**: los recordatorios se marcan en cada turno, dos veces. Si se
registraran, la tabla se llenaría de ruido que no mide nada y cada consulta del
panel tendría que filtrarlo. Guardar el valor anterior es lo que hoy falta: es
lo que permite contar reprogramaciones y medir con cuánta anticipación se
cancela.

### 4. Cada cambio dice quién lo hizo

Columna nueva `turnos.modificado_por` (`paciente`, `dentista`, `sistema`,
`panel`). El workflow la completa en el mismo `UPDATE` o `INSERT` que ya hace;
la base la copia al evento y la vuelve a dejar vacía, para que el siguiente
cambio tenga que decir de nuevo quién es.

**Por qué**: "cuántos se cancelaron" sirve poco si no se sabe si canceló el
paciente o el dentista — son problemas distintos con soluciones distintas. La
base no puede adivinarlo, porque los dos workflows hacen el mismo `UPDATE`.
Que se vacíe después de cada cambio evita un error silencioso: si un workflow
viejo no la completa, el evento queda como "desconocido" en vez de heredar el
valor del cambio anterior y atribuírselo a quien no fue.

**Efecto directo sobre el ausentismo**: resuelve el sesgo que se discutió en la
conversación. El cierre de día confirmado por el dentista marca `atendido` con
origen `dentista`; el barrido de turnos sin contestar (paso 35 del plan de
stock) lo marca con origen `sistema`. El panel puede separar "vino" de "se
asumió que vino" sin ninguna columna más.

### 5. El historial sobrevive aunque se borre el turno

`turnos_eventos` no tiene clave foránea hacia `turnos`.

**Por qué**: es la regla de cualquier registro de auditoría — si alguien borra
un turno, el historial es justamente lo que dice que existió. Tiene además un
motivo técnico: el evento de creación se escribe en el mismo instante en que se
crea el turno, antes de que la fila exista del todo, y una clave foránea lo
rechazaría.

## Servicio: Supabase — migración

Tabla nueva, columna nueva en `turnos`, función y trigger.

```sql
-- Quién hizo el cambio. El workflow la completa; el trigger la copia y la vacía.
ALTER TABLE turnos
  ADD COLUMN modificado_por text
  CONSTRAINT turnos_modificado_por_chk
  CHECK (modificado_por IN ('paciente','dentista','sistema','panel'));

-- Historial. Sin FK a turnos, a propósito (decisión 5).
CREATE TABLE turnos_eventos (
  id                    bigserial PRIMARY KEY,
  turno_id              bigint      NOT NULL,
  tipo                  text        NOT NULL,
  estado_anterior       text,
  estado_nuevo          text        NOT NULL,
  fecha_anterior        date,
  hora_inicio_anterior  time,
  fecha_nueva           date        NOT NULL,
  hora_inicio_nueva     time        NOT NULL,
  dentista_id           bigint      NOT NULL,
  origen                text,
  created_at            timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT turnos_eventos_tipo_chk
    CHECK (tipo IN ('creado','cambio_estado','reprogramado'))
);

CREATE INDEX turnos_eventos_turno_idx ON turnos_eventos (turno_id, created_at);
CREATE INDEX turnos_eventos_fecha_idx ON turnos_eventos (created_at);

-- Mismo patrón que el resto de las tablas: RLS activado, sin políticas.
ALTER TABLE turnos_eventos ENABLE ROW LEVEL SECURITY;

-- SECURITY DEFINER: corre como dueño de la tabla, así n8n_app no necesita
-- permisos sobre turnos_eventos ni sobre su secuencia (el GRANT de secuencia
-- ya rompió una vez, 2026-09-15).
CREATE FUNCTION registrar_evento_turno() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_tipo text;
BEGIN
  IF TG_OP = 'INSERT' THEN
    v_tipo := 'creado';
  ELSIF NEW.estado IS DISTINCT FROM OLD.estado THEN
    v_tipo := 'cambio_estado';
  ELSIF NEW.fecha       IS DISTINCT FROM OLD.fecha
     OR NEW.hora_inicio IS DISTINCT FROM OLD.hora_inicio
     OR NEW.dentista_id IS DISTINCT FROM OLD.dentista_id THEN
    v_tipo := 'reprogramado';
  END IF;

  IF v_tipo IS NOT NULL THEN
    -- Decisión 2: si el evento falla, el turno se guarda igual.
    BEGIN
      INSERT INTO turnos_eventos (
        turno_id, tipo,
        estado_anterior, estado_nuevo,
        fecha_anterior, hora_inicio_anterior,
        fecha_nueva, hora_inicio_nueva,
        dentista_id, origen)
      VALUES (
        NEW.id, v_tipo,
        CASE WHEN TG_OP = 'UPDATE' THEN OLD.estado END, NEW.estado,
        CASE WHEN TG_OP = 'UPDATE' THEN OLD.fecha END,
        CASE WHEN TG_OP = 'UPDATE' THEN OLD.hora_inicio END,
        NEW.fecha, NEW.hora_inicio,
        NEW.dentista_id, NEW.modificado_por);
    EXCEPTION WHEN OTHERS THEN
      RAISE WARNING 'turnos_eventos: no se registró el evento del turno %: %',
        NEW.id, SQLERRM;
    END;
  END IF;

  -- Decisión 4: el próximo cambio tiene que volver a decir quién es.
  NEW.modificado_por := NULL;
  RETURN NEW;
END;
$$;

CREATE TRIGGER turnos_registrar_evento
  BEFORE INSERT OR UPDATE ON turnos
  FOR EACH ROW EXECUTE FUNCTION registrar_evento_turno();
```

Es un trigger `BEFORE` y no `AFTER` porque es el único momento en que se puede
vaciar `modificado_por` antes de que se guarde la fila. El `id` del turno ya
está asignado en ese momento: Postgres completa los valores por defecto antes de
correr los triggers `BEFORE`.

**Rollback**, por si algo sale mal con el bot en vivo:

```sql
DROP TRIGGER turnos_registrar_evento ON turnos;
DROP FUNCTION registrar_evento_turno();
DROP TABLE turnos_eventos;
ALTER TABLE turnos DROP COLUMN modificado_por;
```

Los tres primeros son inmediatos y dejan `turnos` exactamente como estaba.

## Cambio en n8n: completar `modificado_por`

Una línea por consulta: agregar `modificado_por = '<valor>'` al `SET` de cada
`UPDATE`, o la columna al `INSERT`, en los workflows que escriben en `turnos`.

| Quién | Valor |
|---|---|
| Workflows del lado paciente (Cerebro, Renegociación) | `paciente` |
| Workflows del lado dentista (Asesor dentista y sus clones "(dentista)") | `dentista` |
| `Registrar cierre de día` | `dentista` si `confirmado = true`, `sistema` si es el barrido |
| Crons (`Vencer renegociaciones`, barrido del paso 35) | `sistema` |
| `Sincronizar turno con Calendar` | nada: solo escribe `google_event_id`, que no genera evento |

La lista exacta de nodos se saca del MCP de n8n (solo lectura) antes de tocar
nada. El punto de partida son las 13 consultas en 12 workflows que se revisaron
en el paso 11 del plan de stock, más `Registrar cierre de día`, que es
posterior.

**Se junta con el paso 34b del plan de stock**: ese paso ya obliga a editar la
consulta de `Registrar cierre de día`. El `modificado_por` de ese workflow entra
en la misma edición.

Hasta que un workflow no esté actualizado, sus eventos se registran igual, con
origen vacío. No se pierde el evento, solo el "quién".

## Próximos pasos

1. ✅ **Aplicar la migración** en Supabase (2026-09-21, con OK de Dueño):
   `turnos_historial_de_eventos`, más `turnos_historial_restaurar_execute_funcion`,
   que devuelve el permiso `EXECUTE` de la función a `PUBLIC`. La primera
   versión lo revocaba, lo que no aportaba nada (una función de trigger no se
   puede llamar a mano) y dejaba un riesgo: si Postgres chequeara ese permiso al
   disparar, cada turno del bot fallaría. Verificado: `n8n_app` puede ejecutarla.
2. ✅ **Probado en la base** sobre el turno 97, 4/4: cambio de estado con origen
   `paciente` (y `modificado_por` vuelve a quedar vacío en `turnos`),
   reprogramación con fecha anterior y nueva, cambio de flag de recordatorio
   **sin** evento, y cambio de estado sin origen que **no** hereda `paciente`.
   Turno 97 restaurado idéntico (mismo `updated_at`) y eventos de prueba
   borrados: `turnos_eventos` arranca vacía. No se pudo probar como el rol
   `n8n_app` (`permission denied to set role`), así que el permiso real de n8n
   lo confirma el paso 3.
   **Reemplazado el 2026-10-03:** el permiso a `PUBLIC` se volvió a sacar
   (aviso de seguridad de Supabase) y se les dio `EXECUTE` explícito a
   `n8n_app` y `claude_pruebas`; probado 5/5. Ver
   `Archivo/base de datos/planes/2026-10-03-permisos-funciones.md`.
3. 🟡 **Confirmado en la práctica que n8n escribe bien con el trigger**
   (revisado 2026-09-22): las pruebas de los pasos 34b, 35 y 36 del plan de
   stock pasaron por `Registrar cierre de día`, que escribe en `turnos` con la
   misma credencial Postgres que usan todos los workflows, y quedaron 46 eventos
   (`atendido`, `ausente`, sus vueltas a `confirmado`, el re-fechado de los
   turnos 97-101). Los flujos siguieron funcionando. **Falta solo** ver un
   agendar/reprogramar/cancelar del lado paciente, que todavía no pasó con el
   trigger activo. Es de bajo riesgo: usan la misma credencial.
   **Al hacer el corte a datos reales**: `DELETE FROM turnos_eventos;` junto con
   la purga de movimientos del plan de stock. Todos esos eventos son de prueba y
   contaminarían las estadísticas del panel.
4. ✅ **(2026-10-08, tanda 2)** `modificado_por` completado en los 13 nodos
   que escriben `turnos` (8 workflows, con la entrada `origen` de `Cancelar
   turno` para el cron `Vencer renegociaciones`). Probado: cada camino deja
   `paciente`, `dentista` o `sistema` en `turnos_eventos.origen` (de paso, el
   paso 3 queda confirmado también para agendar/reprogramar/cancelar del
   paciente). Plan: `Archivo/Agendar turno/planes/2026-10-08-tanda-2-turnos-reales.md`.
   Ojo, tema 38 de `hallazgos-documentacion.md`: el CHECK no frena valores mal
   escritos. Texto original del paso: **Completar `modificado_por` en n8n** (Dueño, modo profesor), workflow por
   workflow. **Ninguno lo completa todavía**: el paso 34b se cerró el 09-22
   sin agregarlo a `Registrar cierre de día` (los 20 eventos de
   `atendido`/`ausente` tienen origen vacío), así que ese workflow entra en la
   tanda como cualquier otro. Conviene
   terminarlo **antes del primer turno real**: lo que entre antes queda sin
   "quién".
5. **Documentación**: nota en `REFERENCES.md` (esquema de Supabase) de que
   `turnos` tiene un trigger y de que cualquier escritor nuevo —incluido el
   panel— tiene que completar `modificado_por`.

## Verificación

**En la base, sobre el turno 97 (de prueba)**:

- `UPDATE` de `estado` a `cancelado` con `modificado_por = 'paciente'`: aparece
  un evento `cambio_estado`, `confirmado` → `cancelado`, origen `paciente`. En
  `turnos`, `modificado_por` quedó vacío.
- `UPDATE` de `fecha`: aparece un evento `reprogramado` con la fecha anterior y
  la nueva.
- `UPDATE` solo de `recordatorio_24h_enviado`: **no** aparece ningún evento.
- Un segundo `UPDATE` de estado sin `modificado_por`: el evento sale con origen
  vacío, no con `paciente` heredado.
- Al terminar: turno 97 de vuelta en `confirmado` con su fecha original, y los
  eventos de prueba borrados.

**Que no se rompe nada**:

- Agendar, cancelar y reagendar por WhatsApp funcionan igual que antes, tanto
  del lado paciente como del dentista (casos de
  `resultados esperados/Comportamiento esperado del bot.md`).
- Ningún workflow que haga `SELECT *` sobre `turnos` se rompe por la columna
  nueva (siempre vale vacío, así que a lo sumo aparece un campo más).

**Después del paso 4**:

- Cancelar como paciente y como dentista deja eventos con origen distinto.
- Un cierre de día confirmado deja `atendido` con origen `dentista`; el barrido,
  con origen `sistema`.
