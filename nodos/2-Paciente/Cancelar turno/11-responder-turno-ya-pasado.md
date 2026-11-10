# Nodo 11: Responder turno ya pasado

- **ID en n8n**: `7ca0d9c2-cd08-4ef2-b6d7-69e1f3ffe483`
- **Workflow / archivo**: "Cancelar turno" (`PG4C3sSwatVgIMjx`).
- **Tipo**: `n8n-nodes-base.set` (v3.4).
- **Nombre visible**: Responder turno ya pasado
- **Grupo funcional**: Elegibilidad temporal de cancelación
- **Estado**: Productivo.

Fuente: n8n-nativo.get_workflow_details; versión publicada `833959b6-5dbd-4195-a283-1fbc960082c7`; publicado = borrador; `updatedAt: 2026-10-31T23:49:47.689Z`; leído el 2026-11-10.

- **Descripción**:
  Devuelve un rechazo de negocio con fecha y hora legibles.

- **Rol en el sistema**:
  Da una respuesta explícita sin cancelar ni sincronizar Calendar.

- **Credenciales**: N/A.

- **Entradas**:
  Rama false de ¿Se puede cancelar?.

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "turnos-salida-cancelado",
        "name": "cancelado",
        "type": "boolean",
        "value": false
      },
      {
        "id": "turnos-salida-motivo",
        "name": "motivo",
        "type": "string",
        "value": "turno_ya_paso"
      },
      {
        "id": "turnos-salida-mensaje",
        "name": "mensaje",
        "type": "string",
        "value": "=Ese turno ya pasó (era el {{ (f => { const d = new Date(String(f).slice(0, 10)); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Traer turno').item.json.fecha) }} a las {{ $('Traer turno').item.json.hora }}), así que no lo puedo cancelar."
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```

- **Expresiones clave**:
  Las expresiones literales figuran completas en los parámetros anteriores; N/A si no hay expresiones.

- **Comportamiento**:
  Asigna cancelado false, motivo turno_ya_paso y el mensaje literal de los parámetros. Usa fecha y hora de Traer turno; formatea fecha en es-AR con UTC para no desplazar el día.

- **Salidas**:
  `{ cancelado: false, motivo: "turno_ya_paso", mensaje: string }` al llamador.

- **Conexiones**:
  - Anterior: `¿Se puede cancelar?`, output 1.
  - Siguiente: N/A (respuesta final).

- **Manejo de errores (configuración)**:
  N/A (por defecto, falla y detiene).

- **Notas / gotchas**:
  - includeOtherFields false: devuelve solo los tres campos; no cambia la base ni dispara avisos.

- **Historial de cambios**:
  - 2026-10-31: nodo creado por turnos-antes-de-salida; publicado 01/11.
  - 2026-11-10: primera documentación contra n8n.
