# Nodo 07: Armar mensaje de cierre

- **ID en n8n**: `253a7be0-b1a7-4fc5-b482-b52f322e0017`
- **Workflow / archivo**: "Enviar cierre de día" (`1nqFcnLYryrgBMPw`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Armar mensaje de cierre
- **Grupo funcional**: Cron del cierre de día (20:00): pregunta al dentista por los turnos sin marcar
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Arma el texto del cierre de día con la lista numerada de turnos sin marcar.

- **Rol en el sistema**:
  Es el mensaje que ve el dentista a la noche: qué turnos siguen sin cerrar y la pregunta "¿vinieron todos?".

- **Credenciales**: N/A.

- **Entradas**: El ítem de `¿Tiene conversación?` (con la respuesta de `Consultar turnos pendientes de cierre`: `cantidad`, `pendientes`); el nombre sale de `Loop Over Items`.

- **Parámetros técnicos**:
  - Modo por defecto (run once for all items). Código completo (menos de 30 líneas):

```js
const dentista = $('Loop Over Items').item.json;
if (!$json.cantidad) {
  return [{ json: { mensajeCierre: '' } }];
}
const lineas = $json.pendientes.map((p, i) => {
  const [y, m, d] = p.fecha.split('-');
  const dia = p.dia_semana.charAt(0).toUpperCase() + p.dia_semana.slice(1);
  return `${i + 1}. ${dia} ${d}/${m} ${p.hora_inicio.slice(0, 5)} – ${p.paciente} (${p.tratamiento})`;
});
const mensajeCierre =
  `Hola ${dentista.dentista_nombre}, ya cerró el día. Estos turnos siguen sin marcar:\n\n` +
  lineas.join('\n') +
  `\n\n¿Vinieron todos? Si faltó alguien, decime quién.`;
return [{ json: { mensajeCierre } }];
```

- **Expresiones clave**: `$('Loop Over Items').item.json` (dentista), `$json.cantidad`, `$json.pendientes`.

- **Comportamiento**: Con `cantidad` 0 devuelve `mensajeCierre: ''` (guarda; en la práctica no llega, `¿Tiene pendientes?` ya filtró). Si no, arma una línea por turno (`N. Día dd/mm HH:MM – paciente (tratamiento)`) entre un saludo con el nombre y la pregunta final.

- **Salidas**: `{ mensajeCierre: string }` a `Enviar cierre al dentista`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tiene conversación?` (Output 0).
  - Nodo(s) siguiente(s): `Enviar cierre al dentista` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - Hay una guarda de `cantidad` antes de leer `pendientes` (patrón bien resuelto de la sección 5).
  - `y` (año) se extrae y no se usa.
  - Nombre y datos de pacientes salen en el mensaje real; en la documentación no se copia ninguno.

- **Historial de cambios**:
  - 2026-09-20 (`today's plan/control-de-stock.md`, paso 34): workflow creado.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T14:06:17.569Z).
