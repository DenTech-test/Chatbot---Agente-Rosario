# Nodo 18: Preparar mensaje de reagendado

- **ID en n8n**: `c0bee2cd-a86a-4295-99f1-7336cc4e6c2c`
- **Workflow / archivo**: "Reagendar turno (dentista)" (`lY33QUWMDnhzyZMX`).
- **Tipo**: `n8n-nodes-base.set`, v3.5.
- **Nombre visible**: Preparar mensaje de reagendado
- **Grupo funcional**: 3-Dentista — Reagendar turno (dentista).
- **Estado**: Productivo.

- **Descripción**: Prepara `telefono`, `mensaje` y `origen` para el aviso compartido, con fecha en lenguaje natural y hora HH:MM.

- **Rol en el sistema**: Prepara `telefono`, `mensaje` y `origen` para el aviso compartido, con fecha en lenguaje natural y hora HH:MM.

- **Credenciales**: N/A.

- **Entradas**: `Cerrar renegociación si corresponde` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `593334e9-65c7-473a-abd6-5d3a9007091d`; `updatedAt: 2026-11-09T19:32:34.996Z`; leído el 2026-11-09. Publicado = borrador.

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "f3b50011-a8f5-4fd4-926f-ac346e4af417",
        "name": "mensaje",
        "value": "=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} movió tu turno para el {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Reagendar turno').item.json.nueva_fecha) }} a las {{ String($('Reagendar turno').item.json.nueva_hora_inicio).slice(0, 5) }}. Si por algo ese horario no te sirve, escribinos y lo vemos.",
        "type": "string"
      },
      {
        "id": "aviso-telefono",
        "name": "telefono",
        "type": "string",
        "value": "={{ $('Traer turno').item.json.telefono_paciente }}"
      },
      {
        "id": "aviso-origen",
        "name": "origen",
        "type": "string",
        "value": "aviso_paciente_movio_dentista"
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

- **Nodo(s) anterior(es)**: `Cerrar renegociación si corresponde` (main, output 0 → entrada 0)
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

- 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-09-28: revisada contra n8n (updatedAt 2026-09-26T18:36:14.418Z); sin cambios de contenido.
  - 2026-10-03 (fecha-en-avisos): texto con fecha en lenguaje natural y hora `HH:MM` sin `hs`; `onError: continueRegularOutput`. Verificado contra n8n (updatedAt 2026-10-03T02:28:55.144Z).
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:39.593Z`.
