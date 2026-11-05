# Nodo 05: Marcar resultado del dentista

- **ID en n8n**: `8f7a1d6e-fd56-4003-a2fa-e43e760ee5f4`
- **Workflow / archivo**: "Barrido de turnos sin confirmar" (`E4G8z2LvH7jl2XnI`).
- **Tipo**: `n8n-nodes-base.set` (v3.4).
- **Nombre visible**: Marcar resultado del dentista
- **Grupo funcional**: Barrido de turnos sin confirmar, grupo `7-Stock`.
- **Estado**: En pruebas: BORRADOR SIN PUBLICAR y APAGADO hasta el paso 46 de `today's plan/control-de-stock.md` (`active: false`, `activeVersionId: null`).
- **`updatedAt` documentado**: `2026-11-01T01:38:43.175Z`.

- **Descripción**: Conserva dentista_id y marca fallo por error o resultado error. Normaliza el mensaje y vuelve al loop para procesar al siguiente dentista.
- **Rol en el sistema**: Deja anotado quién falló, para poder avisarlo todo junto al final.
- **Credenciales**: N/A.
- **Entradas**: `Call 'Registrar cierre de día'` (main, salida 0 → entrada 0)

## Parámetros técnicos

Resto de parámetros configurados (expresiones literales incluidas):

```json
{
  "mode": "manual",
  "includeOtherFields": false,
  "assignments": {
    "assignments": [
      {
        "id": "tanda3-dentista-id",
        "name": "dentista_id",
        "type": "number",
        "value": "={{ $('Loop Over Items').item.json.dentista_id }}"
      },
      {
        "id": "tanda3-fallo",
        "name": "fallo",
        "type": "boolean",
        "value": "={{ !!$json.error || $json.resultado === 'error' }}"
      },
      {
        "id": "tanda3-error",
        "name": "error",
        "type": "string",
        "value": "={{ $json.error ? String($json.error.message ?? $json.error) : ($json.resultado === 'error' ? String($json.mensaje ?? 'resultado error') : '') }}"
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave**: incluidas completas en los parámetros anteriores; N/A si no hay valores `={…}`.
- **Comportamiento**: Conserva dentista_id y marca fallo por error o resultado error. Normaliza el mensaje y vuelve al loop para procesar al siguiente dentista.
- **Salidas**: `{dentista_id: number, fallo: boolean, error: string}`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Call 'Registrar cierre de día'` (main, salida 0 → entrada 0)
  - Nodo(s) siguiente(s):
  - `Loop Over Items` (main, salida 0 → entrada 0).

- **Manejo de errores (configuración)**: N/A: comportamiento por defecto; un error detiene el workflow.
- **Notas / gotchas**: N/A.

## Historial de cambios

- 2026-11-03: mantenimiento de tanda 4 (Partes 1 y 2 y Ronda 1); parámetros y conexiones leídos de n8n-nativo.
