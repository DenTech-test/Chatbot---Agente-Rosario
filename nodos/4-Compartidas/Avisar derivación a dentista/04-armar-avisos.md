# Nodo 04: Armar avisos

- **ID en n8n**: `9bc79a73-fa66-4534-85e9-355dfb184fcf`
- **Workflow / archivo**: "Avisar derivación a dentista" (`pU7IB0AHZpsh0brO`).
- **Tipo**: `n8n-nodes-base.code`, v2.
- **Nombre visible**: Armar avisos
- **Grupo funcional**: 4-Compartidas — Avisar derivación a dentista.
- **Estado**: Productivo.

- **Descripción**: Arma un ítem por dentista con nombre y teléfono del paciente, motivo y mensaje. Clasifica whatsapp o sin_conversacion; sin dentistas devuelve un ítem sin_dentistas.

- **Rol en el sistema**: Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram.

- **Credenciales**:
  - N/A.

- **Entradas**: Filas de Buscar dentistas a avisar: `dentista_id`, `dentista_nombre`, `telefono`, `conversation_id`, `paciente_nombre`, `paciente_nombre_completo`, `paciente_telefono`, `es_su_dentista`; con 0 filas recibe `{}`. Lee `account_id` y `motivo` del trigger.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "mode": "runOnceForAllItems"
}
```

`jsCode` completo:

```javascript
const entrada = $('When Executed by Another Workflow').first().json;
const motivo = String(entrada.motivo || '').trim() || 'sin detalle';
const filas = $input.all().map(i => i.json).filter(f => f.dentista_id);

if (filas.length === 0) {
  return [{ json: { tipo: 'sin_dentistas', motivo } }];
}

return filas.map(f => {
  const paciente = f.paciente_nombre_completo || f.paciente_nombre || 'Un paciente';
  const tel = f.paciente_telefono ? ` (${f.paciente_telefono})` : '';
  const quien = f.es_su_dentista
    ? `${paciente}${tel}, paciente tuyo,`
    : `${paciente}${tel}, que todavía no tiene dentista asignado,`;
  const cierre = f.es_su_dentista
    ? 'Escribile cuando puedas.'
    : 'Les llegó este mismo aviso a todos los dentistas: lo toma el que pueda.';
  return {
    json: {
      tipo: f.conversation_id ? 'whatsapp' : 'sin_conversacion',
      mensaje: `Hola ${f.dentista_nombre}, ${quien} escribió al bot algo que tiene que ver un dentista: "${motivo}". ${cierre}`,
      dentista_nombre: f.dentista_nombre,
      telefono: f.telefono,
      conversation_id: f.conversation_id,
      account_id: entrada.account_id,
      motivo,
    },
  };
});
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
  - N/A.

- **Comportamiento**: Arma un ítem por dentista con nombre y teléfono del paciente, motivo y mensaje. Clasifica whatsapp o sin_conversacion; sin dentistas devuelve un ítem sin_dentistas.

- **Salidas**: Ítems según los parámetros técnicos. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Buscar dentistas a avisar` | `main` / 0 | `Armar avisos` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Armar avisos` | `main` / 0 | `¿Tiene conversación?` / 0 |

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - Workflow asíncrono con `settings.errorWorkflow = GauPCQRT2vpzfG9C` (Notificación de error); el llamador no espera su resultado. Sin turnos del paciente, el aviso puede llegar a todos los dentistas.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Arma un ítem por dentista con nombre y teléfono del paciente, motivo y mensaje. Clasifica whatsapp o sin_conversacion; sin dentistas devuelve un ítem sin_dentistas. Decisión 3: guardar el motivo en una nota privada y avisar por WhatsApp al dentista del próximo turno confirmado, luego al del último turno no error; sin turnos, avisar a todos. El historial permite que el Asesor entienda una respuesta del dentista. Los fallos de envío tienen contención por Telegram. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:29:04.325Z`.
