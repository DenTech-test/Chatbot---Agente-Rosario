# Nodo 07: Armar pregunta

- **ID en n8n**: `8fd46f14-01e5-478d-8dd7-71624990218e`
- **Workflow / archivo**: "Preguntar por turno terminado" (`anwvewnEPNwMX41E`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Armar pregunta
- **Grupo funcional**: Cron de la pregunta por turno terminado (cada 15 min): pregunta al dentista 15 minutos después de que termina un turno
- **Estado**: Productivo (workflow apagado a propósito hasta el paso 46 de `today's plan/control-de-stock.md`)

- **Descripción**:
  Arma la pregunta al dentista: una frase corta si hay un solo turno pendiente, o una lista numerada si hay varios.

- **Rol en el sistema**:
  Es el texto que el dentista ve 15 minutos después de que termina un turno. Si contesta "todo en orden", el agente Stock cierra los turnos preguntados.

- **Credenciales**: N/A.

- **Entradas**: El ítem de `¿Tiene conversación?` (con `cantidad` y `pendientes`); el nombre sale de `Loop Over Items`.

- **Parámetros técnicos**:
  - Código completo (menos de 30 líneas):

```js
const dentista = $('Loop Over Items').item.json;
if (!$json.cantidad) {
  return [{ json: { mensajePregunta: '' } }];
}
const p = $json.pendientes;
let mensajePregunta;
if (p.length === 1) {
  const t = p[0];
  mensajePregunta =
    `Hola ${dentista.dentista_nombre}, ¿todo en orden con el turno de las ${t.hora_inicio.slice(0, 5)} (${t.paciente}, ${t.tratamiento})? ` +
    `Si faltó o usaste algo de más, decime.`;
} else {
  const lineas = p.map((t, i) => {
    const [y, m, d] = t.fecha.split('-');
    const dia = t.dia_semana.charAt(0).toUpperCase() + t.dia_semana.slice(1);
    return `${i + 1}. ${dia} ${d}/${m} ${t.hora_inicio.slice(0, 5)} – ${t.paciente} (${t.tratamiento})`;
  });
  mensajePregunta =
    `Hola ${dentista.dentista_nombre}, ¿todo en orden con estos turnos?\n\n` +
    lineas.join('\n') +
    `\n\nSi faltó alguien o usaste algo de más, decime.`;
}
return [{ json: { mensajePregunta } }];
```

- **Expresiones clave**: `$('Loop Over Items').item.json` (dentista), `$json.cantidad`, `$json.pendientes`.

- **Comportamiento**: Con `cantidad` 0 devuelve `mensajePregunta: ''` (guarda; en la práctica no llega). Con un turno, pregunta por ese turno con su hora; con varios, los lista con día, fecha, hora, paciente y tratamiento.

- **Salidas**: `{ mensajePregunta: string }` a `Enviar pregunta al dentista`.

- **Conexiones**:
  - Nodo(s) anterior(es): `¿Tiene conversación?` (Output 0).
  - Nodo(s) siguiente(s): `Enviar pregunta al dentista` (Output 0).

- **Manejo de errores (configuración)**: Sin `onError`, sin `retryOnFail`, sin `alwaysOutputData`.

- **Notas / gotchas**:
  - Guarda de `cantidad` antes de leer `pendientes` (patrón bien resuelto).
  - `y` (año) se extrae y no se usa.
  - Con más de un turno el mensaje incluye los ya preguntados antes (la lista completa de pendientes, prueba 2 del paso 34c).

- **Historial de cambios**:
  - 2026-09-23 (`today's plan/control-de-stock.md`, paso 34c, decisión 32): workflow creado como duplicado de `Enviar cierre de día`.
  - 2026-09-28 (L10c): nota nueva, escrita contra n8n (updatedAt 2026-09-23T15:12:59.142Z).
