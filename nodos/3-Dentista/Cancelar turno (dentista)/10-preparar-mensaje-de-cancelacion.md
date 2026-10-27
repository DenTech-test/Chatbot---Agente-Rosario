# Nodo 10: Preparar mensaje de cancelación

- **ID en n8n**: `15d85626-d98e-4b78-9e7b-d94aaf6a9db4`
- **Workflow / archivo**: "Cancelar turno (dentista)" (`dOYqA4iAM1OVenKT`).
- **Tipo**: `n8n-nodes-base.set`, v3.5.
- **Nombre visible**: Preparar mensaje de cancelación
- **Grupo funcional**: 3-Dentista — Cancelar turno (dentista).
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Prepara `telefono`, `mensaje` y `origen` para el aviso compartido, con fecha en lenguaje natural y hora HH:MM.

- **Rol en el sistema**: Prepara `telefono`, `mensaje` y `origen` para el aviso compartido, con fecha en lenguaje natural y hora HH:MM.

- **Credenciales**: N/A.

- **Entradas**: `¿Sync exitosa?` (`main`, salida 0 → entrada 0), `Send a text message` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "f867389f-04a9-4f9c-8340-6f5d5ee21381",
        "name": "mensaje",
        "value": "=Hola {{ $('Traer turno').item.json.nombre_paciente }}, {{ $('Traer turno').item.json.nombre_dentista }} tuvo que cancelar tu turno del {{ (f => { const d = new Date(typeof f === 'string' ? f.slice(0, 10) : f); return isNaN(d) ? f : d.toLocaleDateString('es-AR', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' }).replace(',', ''); })($('Traer turno').item.json.fecha) }} a las {{ String($('Traer turno').item.json.hora_inicio).slice(0, 5) }}. Escribinos cuándo te quedaría bien reagendarlo y vemos los horarios disponibles.",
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
        "value": "aviso_paciente_cancelo_dentista"
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Prepara `telefono`, `mensaje` y `origen` para el aviso compartido, con fecha en lenguaje natural y hora HH:MM.

- **Salidas**: Un ítem con `telefono`, `mensaje`, `origen` para Call Avisar al paciente.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `¿Sync exitosa?` | `main` / 0 | `Preparar mensaje de cancelación` / 0 |
| `Send a text message` | `main` / 0 | `Preparar mensaje de cancelación` / 0 |
| `Preparar mensaje de cancelación` | `main` / 0 | `Call 'Avisar al paciente'` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: `"continueRegularOutput"`.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.

- **Notas / gotchas**: Lee el paciente/dentista por nombre del nodo de datos; ya no elige conversaciones ni guarda historial localmente.

- **Historial de cambios**:

- 2026-09-12/16 (aprox.): nodo creado.
  - 2026-09-24 (L6): nota creada por primera vez, verificada contra n8n.
  - 2026-10-03 (fecha-en-avisos): texto con fecha en lenguaje natural y hora `HH:MM` sin `hs`; `onError: continueRegularOutput`. Verificado contra n8n (updatedAt 2026-10-03T02:28:25.753Z).
  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-25T22:53:51.241Z`.
