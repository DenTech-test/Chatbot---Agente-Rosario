# Zona horaria Argentina en los flujos de n8n

> Creado el 2026-09-23. Revisado y corregido el mismo día (segunda pasada de
> supervisión: se verificó todo contra n8n y la base, ver "Qué cambió en la
> revisión" al final).

## Contexto

Dueño preguntó si hay que pasar la zona horaria de los flujos de Nueva York a
Buenos Aires: si son todos, algunos, o solo los que arrancan con un cronómetro
(Schedule Trigger). Se revisaron los 39 workflows del sistema activo (los ~27
prototipos viejos, como Chatbot v0 o los `[DEV] Tool: ...` de abril, quedaron
afuera).

**Respuesta corta:** no es "cron sí, webhook no". Hay **dos problemas
distintos**, y cada uno se arregla en un lugar diferente:

1. **n8n entero está en hora de Nueva York.** Confirmado en la ejecución 9346
   de "Recepción anterior": la hora del mensaje sale como
   `19:09:15-04:00` (el `-04:00` es Nueva York; {{CIUDAD}} es `-03:00`). Esto
   corre los horarios de los crons: uno configurado a las 07:00 dispara a las
   08:00 de {{CIUDAD}} (y a las 09:00 cuando en Nueva York es invierno). Hoy no
   hace daño, porque los 3 crons afectados están apagados hasta el paso a datos
   reales, pero hay que arreglarlo antes de prenderlos.
2. **La base (Supabase) está en hora UTC** (3 horas adelante de {{CIUDAD}}), y 5
   consultas comparan los turnos contra "ahora" sin pasar a hora {{CIUDAD}}. Esto
   **sí está fallando hoy** en flujos que usan pacientes y dentistas.

   Ejemplo con números: un turno de hoy a las 15:00. A las 13:00 de {{CIUDAD}} la
   base cree que son las 16:00, entonces decide que el turno "ya pasó". Desde
   las 12:00 el paciente ya no lo ve en "mis turnos" y, si pide moverlo, el bot
   le contesta "Ese turno ya pasó". Otro caso: desde las 21:00 de {{CIUDAD}} la
   base ya cree que es mañana, y el dentista deja de ver los bloqueos de hoy
   (verificado el 23/09 a las 23:50: se mostraba 1 de los 2 bloqueos vigentes).

## Decisiones (con el porqué)

### 1. La zona horaria se cambia en toda la instancia de n8n, no workflow por workflow

Se configura `America/Argentina/Buenos_Aires` en las variables de entorno del
servicio `n8n` de Easypanel (`GENERIC_TIMEZONE` y `TZ`) y se reinicia el
servicio una vez. Elegido por Dueño.

> **Cambiada el 2026-09-26 (Dueño).** Se cargaron las variables en Easypanel
> y n8n siguió en Nueva York después del reinicio (ejecuciones 9539 y 9542,
> `created_at` con `-04:00`; Settings seguía en "Default - America/New
> York"). En vez de seguir buscando por qué, Dueño eligió poner la zona **a
> mano en los 3 crons afectados** (Settings → Timezone): `Barrido de turnos
> sin confirmar` (`E4G8z2LvH7jl2XnI`), `Enviar recuento`
> (`edqoK2zhxq12Gl84`) y `Actualizar planilla de stock`
> (`Dr5qi021lbslILWt`). Es el mismo arreglo que ya tenían otros 4 crons.
> **Regla desde ahora: todo workflow con Schedule Trigger nuevo o duplicado
> lleva Timezone `America/Argentina/Buenos_Aires` en Settings.** La variable
> de la instancia se retoma en el pase a producción (servidor nuevo).
> **✅ Hecho el mismo día:** Claude verificó que los 3 tienen
> `settings.timezone = America/Argentina/Buenos_Aires`. Siguen apagados y
> **sin publicar a propósito** (Dueño, para que no disparen envíos); la
> zona queda en los Settings y sale con ellos cuando se prendan (paso 46 de
> `control-de-stock.md`).
>
> Texto original de la decisión, que ya no aplica:

**Por qué**: un solo cambio arregla los 3 crons de una vez, y todo workflow
nuevo o duplicado nace bien. En la sesión 20 ya pasó que un workflow
duplicado perdió la zona configurada a mano. Se revisó que nada de lo que hoy
funciona dependa de estar en Nueva York: los que ya tienen la zona
configurada a mano siguen igual, y los que calculan la hora en código ya
fijan Argentina ellos mismos.

### 2. Las consultas se corrigen con el mismo arreglo que ya usa el resto del proyecto

En las 5 consultas, "ahora" pasa de `now()` a
`(now() AT TIME ZONE 'America/Argentina/Buenos_Aires')`, y "hoy" pasa de
`CURRENT_DATE` a `(now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date`.
No se cambia la zona horaria de la base.

**Por qué**: es exactamente lo que ya hacen bien otros 7 flujos del proyecto
(Vencer renegociaciones, Asesor dentista, Registrar cierre de día, Preguntar
por turno terminado, Consultar turnos pendientes de cierre, Sincronizar
pantalla de stock, Generar lista de compra). Cambiar la zona de la base
arreglaría todo de una, pero cambia cómo salen **todas** las fechas en
**todas** las consultas de todos los flujos, y eso puede romper cosas que hoy
andan sin que se note enseguida. El arreglo por consulta toca solo lo que está
mal.

### 3. Lo que no se toca

- **Vencer renegociaciones** y **Limpieza - Purgar memoria**: corren cada
  hora, así que la zona no cambia nada (disparan las 24 veces del día igual),
  y sus consultas ya están bien.
- **Recepción anterior**: la hora del mensaje sale en formato Nueva York,
  pero es el mismo instante (19:09 en Nueva York = 20:09 en {{CIUDAD}}) y solo
  se usa para ordenar mensajes, que siguen en orden. Con la decisión 1 pasa
  a salir en hora {{CIUDAD}} sola, sin tocar el workflow.
- **Los que ya tienen la zona Argentina puesta a mano** (Enviar cierre de día,
  Preguntar por turno terminado, Limpieza - Resumir y purgar, Generar lista
  de compra): se dejan así. No molesta y los protege si algún día se pierde
  la variable de la instancia.
- **Los que fijan la hora en el código o en el texto**: Cerebro del agente y
  Renegociación de turno (código con zona Argentina) y los eventos de Google
  Calendar con `-03:00` fijo (Sincronizar turno con Calendar, Bloquear
  horario). Andan bien porque Argentina no cambia la hora en verano.

**Por qué**: el pedido es dejar bien lo que afecta el resultado, no
reescribir lo que ya funciona.

## Nodos, parámetros, credenciales y servicios definidos

### Servicio: `n8n` en Easypanel — variables de entorno

Pone a toda la instancia en hora {{CIUDAD}} (decisión 1).

**Ubicación:** Easypanel → proyecto → servicio `n8n` → pestaña "Entorno".

| Variable | Valor |
|---|---|
| `GENERIC_TIMEZONE` | `America/Argentina/Buenos_Aires` |
| `TZ` | `America/Argentina/Buenos_Aires` |

Si alguna de las dos ya existe con otro valor, se reemplaza. Guardar y volver
a implementar (Deploy) para que se reinicie. **Hacerlo cuando nadie esté
escribiendo por WhatsApp**: durante el reinicio (~1 minuto) n8n no atiende, y
un mensaje que llegue en ese momento se pierde.

---

### Nodo: `Traer turno` (`n8n-nodes-base.postgres`)
**Workflow:** "Reagendar turno" (`ffX2QZ5G98mx0J4U`)

Decide si el turno "ya pasó" antes de dejar moverlo.

**Ubicación en n8n:** pestaña "Parameters" → campo "Query". Cambiar solo esta
línea:

Antes:
```sql
  (t.fecha + t.hora_inicio) > now() AS es_futuro
```
Después:
```sql
  (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires') AS es_futuro
```

**Credencial/servicio:** `Postgres account` (sin cambios).

---

### Nodo: `Traer turno` (`n8n-nodes-base.postgres`)
**Workflow:** "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`)

Mismo cambio exacto que el anterior, en la línea que termina en
`AS es_futuro`.

---

### Nodo: `Turnos agendados del dentista` (`n8n-nodes-base.postgres`)
**Workflow:** "Consultar agenda propia" (`OiYh8KSPIoyxcnIX`)

Decide qué turnos le aparecen al dentista como próximos.

Antes:
```sql
  AND (t.fecha + t.hora_inicio) > now()
```
Después:
```sql
  AND (t.fecha + t.hora_inicio) > (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')
```

---

### Nodo: `Turnos agendados del paciente` (`n8n-nodes-base.postgres`)
**Workflow:** "Consultar mis turnos" (`SuvpnwCy2yUryDpF`)

Decide qué turnos le aparecen al paciente como próximos. Mismo cambio exacto
que el anterior.

Ojo: este workflow también lo toca el punto 2.2 del Plan Omega
(`fix-fechas-dia-semana.md`, un nodo Code nuevo después de este). Si se hacen
juntos, es un solo viaje a n8n.

---

### Nodo: `Bloqueos activos del dentista` (`n8n-nodes-base.postgres`)
**Workflow:** "Consultar bloqueos propios" (`939oGHOgnuYil45K`)

Decide qué bloqueos de agenda cuentan como "de hoy en adelante".

Antes:
```sql
  AND fecha >= CURRENT_DATE
```
Después:
```sql
  AND fecha >= (now() AT TIME ZONE 'America/Argentina/Buenos_Aires')::date
```

---

Las 5 consultas corregidas se probaron en la base (solo lectura) el 23/09:
corren sin error, y el ejemplo del turno de las 15:00 consultado a las 13:00
da "ya pasó" con la versión vieja y "vigente" con la nueva.

## Próximos pasos

1. **Dueño**: cambiar las 5 consultas en n8n y **publicar** cada workflow
   (un cambio guardado sin publicar sigue sirviendo la versión vieja; ya pasó
   dos veces). Es lo urgente: es lo único que está fallando hoy.
   **✅ Hecho (2026-09-26):** Dueño cambió y publicó los 5; Claude verificó
   las versiones publicadas (`mode: active`) y las 5 tienen la consulta
   nueva. Prueba con el turno 113 (hoy 17:00, creado 15:42 de {{CIUDAD}}):
   "mis turnos" lo muestra (ejec. 9496/9500) ✅; "Reagendar turno" da
   `es_futuro = true` (ejec. 9514) ✅ — el reagendado en sí falló después
   por la credencial de Google Calendar vencida, ajeno a este plan (Dueño
   la reconectó y el reagendado anduvo); agenda del dentista lo muestra
   (ejec. 9526) ✅; cancelado por WhatsApp, evento de Calendar borrado, y
   Claude borró el turno 113 y su historial. **Falta solo** la prueba de
   bloqueos después de las 21:00 de {{CIUDAD}} ("mis bloqueos" tiene que
   mostrar los de hoy).
2. **Dueño**: agregar las 2 variables en Easypanel y reiniciar `n8n`, en un
   momento sin mensajes. Puede ir en otro momento, pero **antes de prender los
   crons en el paso a datos reales** (paso 46 de `control-de-stock.md`).
3. **Claude**: verificar las dos cosas con la sección de abajo, y recién ahí
   marcar el plan como cerrado y archivarlo.

## Verificación

- **Consultas (paso 1):** crear un turno de prueba de hoy que empiece dentro
  de 1 o 2 horas. Por WhatsApp como paciente: "¿qué turnos tengo?" → tiene
  que aparecer; "quiero mover ese turno" → no tiene que contestar "ya pasó".
  Como dentista, pedir la agenda → tiene que aparecer. Borrar el turno de
  prueba al terminar. Para los bloqueos: después de las 21:00 de {{CIUDAD}},
  pedir "mis bloqueos" → tienen que salir los de hoy.
- **Instancia (paso 2):** mandar un WhatsApp cualquiera. En la ejecución
  nueva de "Recepción anterior", nodo `Edit Fields`, el `created_at` tiene que
  terminar en `-03:00` (antes, `-04:00`; ejemplo: ejecución 9346). Además,
  abrir Settings de "Barrido de turnos sin confirmar": el campo Timezone tiene
  que decir "Default - America/Argentina/Buenos_Aires".

## Qué cambió en la revisión (2026-09-23, segunda pasada)

La primera versión de este plan (hecha en la misma conversación) tenía estos
errores, ya corregidos arriba:

- Decía que no se sabía la zona de la instancia y pedía chequearla en
  Easypanel. **Se confirmó con una ejecución real: Nueva York.**
- Pedía cambiar la zona de "Vencer renegociaciones", que corre cada hora (no
  le cambia nada) y ya tenía la consulta bien.
- Decía que "Recepción anterior" tenía la hora corrida. Es el mismo instante
  en otro formato; no rompe nada.
- La prueba de las consultas estaba al revés: pedía un turno que "ya pasó",
  cuando el error real es que un turno que **todavía no pasó** aparece como
  pasado hasta 3 horas antes.
- Decía que el arreglo de las consultas lo aplicaba Claude. Lo aplica Dueño en
  n8n; Claude no edita workflows.
- Faltaba avisar que hay que publicar cada workflow después de cambiarlo, y la
  coordinación con el punto 2.2 del Plan Omega.
- El plan vivía solo en la carpeta interna de Claude, no en `today's plan/`,
  y el handoff no lo mencionaba.
