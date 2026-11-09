# Nodo 13: Mensaje por idioma

- **ID en n8n**: `449c4c5b-519d-4ae8-b3af-a6b5be1f20e2`
- **Workflow / archivo**: Cancelar turno (dentista) (`dOYqA4iAM1OVenKT`).
- **Tipo**: `n8n-nodes-base.set` (v3.5).
- **Nombre visible**: Mensaje por idioma
- **Grupo funcional**: 3-Dentista.
- **Estado**: Productivo.
- **Descripción**: Selecciona el texto del aviso según el idioma del paciente.
- **Rol en el sistema**: Selecciona el texto del aviso según el idioma del paciente.
- **Credenciales**: N/A.
- **Entradas**: `Preparar mensaje de cancelación` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `49f5a56f-5cfd-44e9-a1d4-30987974fa5f`; `updatedAt: 2026-11-09T19:32:34.722Z`; leído el 2026-11-09. Publicado = borrador.

## Parámetros técnicos

```json
{
  "mode": "manual",
  "assignments": {
    "assignments": [
      {
        "id": "mensaje-por-idioma",
        "name": "mensaje",
        "type": "string",
        "value": "={{ $('Traer turno').item.json.idioma_paciente === 'pt-BR' ? 'Oi, ' + $('Traer turno').item.json.nombre_paciente + ', tudo certo? ' + $('Traer turno').item.json.nombre_dentista + ' precisou desmarcar sua consulta do dia ' + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' (' + d.toLocaleDateString('pt-BR', { weekday: 'long', timeZone: 'UTC' }) + ')'; })($('Traer turno').item.json.fecha) + ' às ' + String($('Traer turno').item.json.hora_inicio).slice(0, 5) + '. Me conta quando fica bom para você marcar de novo, e vemos os horários disponíveis.' : $json.mensaje }}"
      }
    ]
  },
  "includeOtherFields": true,
  "options": {}
}
```

## Expresiones clave

**`assignments.assignments[0].value`**:

```text
={{ $('Traer turno').item.json.idioma_paciente === 'pt-BR' ? 'Oi, ' + $('Traer turno').item.json.nombre_paciente + ', tudo certo? ' + $('Traer turno').item.json.nombre_dentista + ' precisou desmarcar sua consulta do dia ' + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' (' + d.toLocaleDateString('pt-BR', { weekday: 'long', timeZone: 'UTC' }) + ')'; })($('Traer turno').item.json.fecha) + ' às ' + String($('Traer turno').item.json.hora_inicio).slice(0, 5) + '. Me conta quando fica bom para você marcar de novo, e vemos os horários disponíveis.' : $json.mensaje }}
```

## Comportamiento

Selecciona el texto del aviso según el idioma del paciente.

Conserva los demás campos del ítem. Solo selecciona portugués con `pt-BR`; usa español como respaldo.

## Salidas

Ítem con los campos de entrada y el mensaje elegido en la asignación documentada.

`Call 'Avisar al paciente'` (main, output 0 → entrada 0)

## Conexiones

- **Nodo(s) anterior(es)**: `Preparar mensaje de cancelación` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Call 'Avisar al paciente'` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

```json
{
  "onError": "continueRegularOutput"
}
```

## Notas / gotchas

El idioma pertenece al paciente. Con `includeOtherFields: true` conserva teléfono y origen. `continueRegularOutput` continúa ante error, pero no garantiza que se pueda enviar un aviso.

## Historial de cambios

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
