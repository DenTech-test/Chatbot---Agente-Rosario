# Nodo 02: Contexto temporal

- **ID en n8n**: `8c22a3d6-41a1-442f-b174-a43d469defde`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Contexto temporal
- **Grupo funcional**: 5-Renegociación — Renegociación de turno.
- **Estado**: Productivo.
- **Descripción**: Recupera por nombre el trigger y suma horario_atencion y contextoTemporal.
- **Rol en el sistema**: Lee el trigger por nombre porque el $input ahora es la fila del horario. Así memoria y tools conservan conversation_id, account_id y los IDs del turno.
- **Credenciales**: N/A.
- **Entradas**: `Traer horario del dentista` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{}
```

Código completo (`jsCode`; JavaScript, runOnceForAllItems (por defecto)):

```js
const trigger = $('When Executed by Another Workflow').first().json;

const ahora = new Date();
const fechaContexto = ahora.toLocaleDateString('es-AR', {
  weekday: 'long', year: 'numeric', month: 'long', day: 'numeric',
  timeZone: 'America/Argentina/Buenos_Aires'
});
const horaContexto = ahora.toLocaleTimeString('es-AR', {
  hour: '2-digit', minute: '2-digit',
  timeZone: 'America/Argentina/Buenos_Aires'
});

return [{
  json: {
    ...trigger,
    horario_atencion: $input.first().json.horario_atencion,
    contextoTemporal: `Hoy es ${fechaContexto}, son las ${horaContexto} (hora {{CIUDAD}}, Argentina).`
  }
}];
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Recupera por nombre el trigger y suma horario_atencion y contextoTemporal.
- **Salidas**: Los diez campos del trigger, horario_atencion y contextoTemporal.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Traer horario del dentista` | main / 0 | `Contexto temporal` / 0 |
| `Contexto temporal` | main / 0 | `AI Agent` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: Lee el trigger por nombre porque el $input ahora es la fila del horario. Así memoria y tools conservan conversation_id, account_id y los IDs del turno.
- **Versión consultada**: `updatedAt=2026-10-18T19:24:55.129Z`; `activeVersionId=0f0ef299-f921-4070-9ca5-36e5786c4dad`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de horario por dentista; Recupera por nombre el trigger y suma horario_atencion y contextoTemporal.

### Historial anterior
- 2026-08-11: nodo creado (paso 4 del plan).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 10 a 02, sin cambios de contenido.
