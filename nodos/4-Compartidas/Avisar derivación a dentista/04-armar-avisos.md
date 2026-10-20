# Nodo 04: Armar avisos

- **ID en n8n**: `9bc79a73-fa66-4534-85e9-355dfb184fcf`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Armar avisos
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.
- **Descripción**: Arma un aviso por dentista y decide asignacion: asignar, falta_agente o no.
- **Rol en el sistema**: conversation_id es la charla del dentista para el aviso; paciente_conversation_id es la del paciente para asignar. La rama de aviso sigue en paralelo a la de asignación.
- **Credenciales**: N/A.
- **Entradas**: `Buscar dentistas a avisar` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "mode": "runOnceForAllItems"
}
```

Código completo (`jsCode`; JavaScript, runOnceForAllItems):

```js
const entrada = $('When Executed by Another Workflow').first().json;
const motivo = String(entrada.motivo || '').trim() || 'sin detalle';
const filas = $input.all().map(i => i.json).filter(f => f.dentista_id);

if (filas.length === 0) {
  return [{ json: { tipo: 'sin_dentistas', asignacion: 'no', motivo } }];
}

return filas.map(f => {
  const paciente = f.paciente_nombre_completo || f.paciente_nombre || 'Un paciente';
  const agente = Number(f.chatwoot_agent_id) || null;
  let asignacion = 'no';
  if (f.es_su_dentista) asignacion = agente ? 'asignar' : 'falta_agente';
  const quien = f.es_su_dentista
    ? `${paciente}, paciente tuyo,`
    : `${paciente}, que todavía no tiene dentista asignado,`;
  const cierre = f.es_su_dentista
    ? 'Contestale desde la app de Chatwoot, en su chat.'
    : 'Les llegó este mismo aviso a todos los dentistas: el que lo tome, que le conteste desde la app de Chatwoot, en su chat.';
  return {
    json: {
      tipo: f.conversation_id ? 'whatsapp' : 'sin_conversacion',
      mensaje: `Hola ${f.dentista_nombre}, ${quien} escribió al bot algo que tiene que ver un dentista: "${motivo}". ${cierre}`,
      dentista_nombre: f.dentista_nombre,
      telefono: f.telefono,
      conversation_id: f.conversation_id,
      account_id: entrada.account_id,
      paciente_conversation_id: entrada.conversation_id,
      chatwoot_agent_id: agente,
      asignacion,
      motivo,
    },
  };
});
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Arma un aviso por dentista y decide asignacion: asignar, falta_agente o no.
- **Salidas**: Ítem con tipo, mensaje, dentista_nombre, telefono, conversation_id, account_id, paciente_conversation_id, chatwoot_agent_id, asignacion y motivo; sin dentistas: {tipo:'sin_dentistas',asignacion:'no',motivo}.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Buscar dentistas a avisar` | main / 0 | `Armar avisos` / 0 |
| `Armar avisos` | main / 0 | `¿Tiene conversación?` / 0 |
| `Armar avisos` | main / 0 | `¿Qué hacer con la asignación?` / 0 |

- **Manejo de errores (configuración)**: `onError=stopWorkflow (por defecto)`; `retryOnFail=false`; `alwaysOutputData=false`.
- **Notas / gotchas**: conversation_id es la charla del dentista para el aviso; paciente_conversation_id es la del paciente para asignar. La rama de aviso sigue en paralelo a la de asignación.
- **Versión consultada**: `updatedAt=2026-10-19T15:54:12.670Z`; `activeVersionId=9f06d430-5814-4086-9b3b-e072c28d0e38`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Arma un aviso por dentista y decide asignacion: asignar, falta_agente o no.

### Historial anterior
- 2026-10-12: tanda-renegociacion; Arma un ítem por dentista con nombre y teléfono del paciente, motivo y mensaje. Clasifica whatsapp o sin_conversacion; sin dentistas devuelve un ítem sin_dentistas. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
