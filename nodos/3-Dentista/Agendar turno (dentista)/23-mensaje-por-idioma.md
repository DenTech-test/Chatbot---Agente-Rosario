# Nodo 23: Mensaje por idioma

- **ID en n8n**: `d26b5fda-8e81-4a19-9054-7ec03050607d`
- **Workflow / archivo**: Agendar turno (dentista) (`2LPXRyLlHfLdU4lH`).
- **Tipo**: `n8n-nodes-base.set` (v3.5).
- **Nombre visible**: Mensaje por idioma
- **Grupo funcional**: 3-Dentista.
- **Estado**: Productivo.
- **Descripción**: Selecciona el texto del aviso según el idioma del paciente.
- **Rol en el sistema**: Selecciona el texto del aviso según el idioma del paciente.
- **Credenciales**: N/A.
- **Entradas**: `Preparar mensaje de agendado` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `1df35715-1a30-4dc1-86bf-2c4855506673`; `updatedAt: 2026-11-09T19:32:33.724Z`; leído el 2026-11-09. Publicado = borrador.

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
        "value": "={{ $('Traer datos de contacto').item.json.idioma_paciente === 'pt-BR' ? 'Oi, ' + $('Traer datos de contacto').item.json.nombre_paciente + ', tudo certo? ' + $('Traer datos de contacto').item.json.nombre_dentista + ' marcou uma consulta para você no dia ' + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' (' + d.toLocaleDateString('pt-BR', { weekday: 'long', timeZone: 'UTC' }) + ')'; })($('Agendar turno').item.json.fecha) + ' às ' + String($('Agendar turno').item.json.hora_inicio).slice(0, 5) + '. Qualquer coisa, é só chamar por aqui.' : $json.mensaje }}"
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
={{ $('Traer datos de contacto').item.json.idioma_paciente === 'pt-BR' ? 'Oi, ' + $('Traer datos de contacto').item.json.nombre_paciente + ', tudo certo? ' + $('Traer datos de contacto').item.json.nombre_dentista + ' marcou uma consulta para você no dia ' + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' (' + d.toLocaleDateString('pt-BR', { weekday: 'long', timeZone: 'UTC' }) + ')'; })($('Agendar turno').item.json.fecha) + ' às ' + String($('Agendar turno').item.json.hora_inicio).slice(0, 5) + '. Qualquer coisa, é só chamar por aqui.' : $json.mensaje }}
```

## Comportamiento

Selecciona el texto del aviso según el idioma del paciente.

Conserva los demás campos del ítem. Solo selecciona portugués con `pt-BR`; usa español como respaldo.

## Salidas

Ítem con los campos de entrada y el mensaje elegido en la asignación documentada.

`Call 'Avisar al paciente'` (main, output 0 → entrada 0)

## Conexiones

- **Nodo(s) anterior(es)**: `Preparar mensaje de agendado` (main, output 0 → entrada 0)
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
