# Nodo 21: Mensaje por idioma

- **ID en n8n**: `8dc21068-22a1-4360-87c6-cf5c893c8aa5`
- **Workflow / archivo**: Reagendar turno (dentista) (`lY33QUWMDnhzyZMX`).
- **Tipo**: `n8n-nodes-base.set` (v3.5).
- **Nombre visible**: Mensaje por idioma
- **Grupo funcional**: 3-Dentista.
- **Estado**: Productivo.
- **Descripción**: Selecciona el texto del aviso según el idioma del paciente.
- **Rol en el sistema**: Selecciona el texto del aviso según el idioma del paciente.
- **Credenciales**: N/A.
- **Entradas**: `Preparar mensaje de reagendado` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `593334e9-65c7-473a-abd6-5d3a9007091d`; `updatedAt: 2026-11-09T19:32:34.996Z`; leído el 2026-11-09. Publicado = borrador.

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
        "value": "={{ $('Traer turno').item.json.idioma_paciente === 'pt-BR' ? 'Oi, ' + $('Traer turno').item.json.nombre_paciente + ', tudo certo? ' + $('Traer turno').item.json.nombre_dentista + ' trocou sua consulta para o dia ' + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' (' + d.toLocaleDateString('pt-BR', { weekday: 'long', timeZone: 'UTC' }) + ')'; })($('Reagendar turno').item.json.nueva_fecha) + ' às ' + String($('Reagendar turno').item.json.nueva_hora_inicio).slice(0, 5) + '. Se esse horário não ficar bom para você, é só chamar e vemos outra opção.' : $json.mensaje }}"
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
={{ $('Traer turno').item.json.idioma_paciente === 'pt-BR' ? 'Oi, ' + $('Traer turno').item.json.nombre_paciente + ', tudo certo? ' + $('Traer turno').item.json.nombre_dentista + ' trocou sua consulta para o dia ' + (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('pt-BR', { day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' (' + d.toLocaleDateString('pt-BR', { weekday: 'long', timeZone: 'UTC' }) + ')'; })($('Reagendar turno').item.json.nueva_fecha) + ' às ' + String($('Reagendar turno').item.json.nueva_hora_inicio).slice(0, 5) + '. Se esse horário não ficar bom para você, é só chamar e vemos outra opção.' : $json.mensaje }}
```

## Comportamiento

Selecciona el texto del aviso según el idioma del paciente.

Conserva los demás campos del ítem. Solo selecciona portugués con `pt-BR`; usa español como respaldo.

## Salidas

Ítem con los campos de entrada y el mensaje elegido en la asignación documentada.

`Call 'Avisar al paciente'` (main, output 0 → entrada 0)

## Conexiones

- **Nodo(s) anterior(es)**: `Preparar mensaje de reagendado` (main, output 0 → entrada 0)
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
