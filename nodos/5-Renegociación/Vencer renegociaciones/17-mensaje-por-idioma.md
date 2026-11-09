# Nodo 17: Mensaje por idioma

- **ID en n8n**: `f5cc52d6-5450-4f5a-a25a-574007089cdd`
- **Workflow / archivo**: Vencer renegociaciones (`Lrwhqj6rgUkI7zDc`).
- **Tipo**: `n8n-nodes-base.set` (v3.5).
- **Nombre visible**: Mensaje por idioma
- **Grupo funcional**: 5-Renegociación.
- **Estado**: Productivo.
- **Descripción**: Selecciona el texto del aviso según el idioma del paciente.
- **Rol en el sistema**: Selecciona el texto del aviso según el idioma del paciente.
- **Credenciales**: N/A.
- **Entradas**: `Preparar mensaje de cierre` (main, output 0 → entrada 0)


**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `3b76ac1f-7786-4d0b-b957-fcf8577ad75c`; `updatedAt: 2026-11-09T17:36:08.407Z`; leído el 2026-11-09. Publicado = borrador.

## Parámetros técnicos

```json
{
  "includeOtherFields": true,
  "assignments": {
    "assignments": [
      {
        "id": "mensaje-cierre-idioma",
        "name": "mensajeCierre",
        "value": "={{ $('Renegociaciones a vencer').item.json.paciente_idioma === 'pt-BR' ? 'Oi, ' + $('Renegociaciones a vencer').item.json.paciente_nombre + ', tudo certo? Não conseguimos combinar um novo horário para sua consulta de ' + new Date($('Renegociaciones a vencer').item.json.turno_fecha + 'T12:00:00Z').toLocaleDateString('pt-BR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' às ' + String($('Renegociaciones a vencer').item.json.turno_hora).slice(0, 5) + '. Como ' + $('Renegociaciones a vencer').item.json.dentista_nombre + ' não vai atender nesse dia, essa consulta foi desmarcada. Quando quiser marcar uma nova, é só chamar por aqui.' : $json.mensajeCierre }}",
        "type": "string"
      }
    ]
  },
  "options": {}
}
```

## Expresiones clave

**`assignments.assignments[0].value`**:

```text
={{ $('Renegociaciones a vencer').item.json.paciente_idioma === 'pt-BR' ? 'Oi, ' + $('Renegociaciones a vencer').item.json.paciente_nombre + ', tudo certo? Não conseguimos combinar um novo horário para sua consulta de ' + new Date($('Renegociaciones a vencer').item.json.turno_fecha + 'T12:00:00Z').toLocaleDateString('pt-BR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }) + ' às ' + String($('Renegociaciones a vencer').item.json.turno_hora).slice(0, 5) + '. Como ' + $('Renegociaciones a vencer').item.json.dentista_nombre + ' não vai atender nesse dia, essa consulta foi desmarcada. Quando quiser marcar uma nova, é só chamar por aqui.' : $json.mensajeCierre }}
```

## Comportamiento

Selecciona el texto del aviso según el idioma del paciente.

Conserva los demás campos del ítem. Solo selecciona portugués con `pt-BR`; usa español como respaldo.

## Salidas

Ítem con los campos de entrada y el mensaje elegido en la asignación documentada.

`Avisar al paciente` (main, output 0 → entrada 0)

## Conexiones

- **Nodo(s) anterior(es)**: `Preparar mensaje de cierre` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Avisar al paciente` (main, output 0 → entrada 0)

## Manejo de errores (configuración)

N/A (comportamiento por defecto: falla y detiene el workflow).

## Notas / gotchas

Usa paciente_idioma de Renegociaciones a vencer y conserva el mensajeCierre español si no es pt-BR. Envío e historial leen mensajeCierre desde este mismo nodo. No tiene onError explícito: ante error, detiene el workflow.

## Historial de cambios

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.
