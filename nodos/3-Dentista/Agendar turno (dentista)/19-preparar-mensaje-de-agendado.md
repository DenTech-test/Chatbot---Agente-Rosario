# Nodo 19: Preparar mensaje de agendado

- **ID en n8n**: `ed41130c-c73a-481c-8e78-7107cba6f2cc`
- **Workflow / archivo**: "Agendar turno (dentista)" (`2LPXRyLlHfLdU4lH`).
- **Tipo**: `n8n-nodes-base.set`, v3.5.
- **Nombre visible**: Preparar mensaje de agendado
- **Grupo funcional**: 3-Dentista — Agendar turno (dentista).
- **Estado**: Productivo.

- **Descripción**: Prepara `telefono`, `mensaje` y `origen` para el aviso compartido, con fecha en lenguaje natural y hora HH:MM.

- **Rol en el sistema**: Prepara `telefono`, `mensaje` y `origen` para el aviso compartido, con fecha en lenguaje natural y hora HH:MM.

- **Credenciales**: N/A.

- **Entradas**: `Traer datos de contacto` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `1df35715-1a30-4dc1-86bf-2c4855506673`; `updatedAt: 2026-11-09T19:32:33.724Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "f3b50011-a8f5-4fd4-926f-ac346e4af417",
        "name": "mensaje",
        "value": "=Hola {{ $('Traer datos de contacto').item.json.nombre_paciente }}, {{ $('Traer datos de contacto').item.json.nombre_dentista }} te agendó un turno para el {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Agendar turno').item.json.fecha) }} a las {{ String($('Agendar turno').item.json.hora_inicio).slice(0, 5) }}. Cualquier cosa, escribinos por acá.",
        "type": "string"
      },
      {
        "id": "aviso-telefono",
        "name": "telefono",
        "type": "string",
        "value": "={{ $('Traer datos de contacto').item.json.telefono_paciente }}"
      },
      {
        "id": "aviso-origen",
        "name": "origen",
        "type": "string",
        "value": "aviso_paciente_agendo_dentista"
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Prepara `telefono`, `mensaje` y `origen` para el aviso compartido, con fecha en lenguaje natural y hora HH:MM.

El texto español y sus campos no cambian. La salida 0 ahora va a Mensaje por idioma, que conserva telefono y origen.

- **Salidas**: Un ítem con `telefono`, `mensaje`, `origen` para Call Avisar al paciente.

- **Conexiones**:

- **Nodo(s) anterior(es)**: `Traer datos de contacto` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Mensaje por idioma` (main, output 0 → entrada 0)

- **Manejo de errores (configuración)**:

  - `onError`: `"continueRegularOutput"`.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.

- **Notas / gotchas**: Lee el paciente/dentista por nombre del nodo de datos; ya no elige conversaciones ni guarda historial localmente.

- **Historial de cambios**:

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.

- 2026-09-12: nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-03 (fecha-en-avisos): texto con fecha en lenguaje natural ("martes 6 de octubre") y hora `HH:MM` sin `hs`; `onError: continueRegularOutput`. Verificado contra n8n (updatedAt 2026-10-03T02:28:37.899Z).
  - 2026-10-06 (tanda 1): Cadena de aviso completa con `onError: continueRegularOutput` (nodos 18-23). Verificado contra la versión publicada
    `1238d9a0-c31f-4b7b-9ffe-777920fb7426` (updatedAt 2026-10-06T22:18:23.817Z).
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:27:52.226Z`.
