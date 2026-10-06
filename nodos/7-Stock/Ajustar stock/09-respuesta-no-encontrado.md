# Nodo 09: Respuesta no encontrado

- **ID en n8n**: `0e8a11a2-b20b-452b-b133-800763077551`
- **Workflow / archivo**: "Ajustar stock" (`EDgQdsBlFBtw5kWW`).
- **Tipo**: `n8n-nodes-base.set`, v3.5.
- **Nombre visible**: Respuesta no encontrado
- **Grupo funcional**: Respuesta del ajuste sin insumo
- **Estado**: Productivo.

- **Descripción**: Devuelve el mensaje preparado por `Evaluar coincidencias` cuando el insumo no quedó resuelto.

- **Rol en el sistema**: Da un cierre explícito a la rama false de `If: ¿insumo resuelto?`.

- **Credenciales**: N/A.

- **Entradas**: `{ resultado: "no_encontrado", mensaje: string }` desde la rama false del If.
  Viene de `If: ¿insumo resuelto?` (main, Output 1, entrada 0).

- **Parámetros técnicos**:

```json
{
  "mode": "manual",
  "assignments": {
    "assignments": [
      {
        "id": "field-0",
        "name": "resultado",
        "type": "string",
        "value": "no_encontrado"
      },
      {
        "id": "field-1",
        "name": "mensaje",
        "type": "string",
        "value": "={{ $json.mensaje }}"
      }
    ]
  },
  "includeOtherFields": false,
  "options": {}
}
```

- **Expresiones clave**:

```text
={{ $json.mensaje }}
```

- **Comportamiento**: Fija `resultado: "no_encontrado"` y copia `$json.mensaje`; no toca movimientos, saldo ni planilla.

- **Salidas**: `{ resultado: "no_encontrado", mensaje: string }`.
  Nodo terminal: devuelve al workflow llamador.

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿insumo resuelto?` (main, Output 1, entrada 0).
  - Nodo(s) siguiente(s): `None` (nodo terminal; devuelve al llamador).

- **Manejo de errores (configuración)**: N/A (detiene el workflow si falla).
  Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**: `includeOtherFields: false` descarta los demás campos. El mensaje se conserva, no se vuelve a redactar.

- **Historial de cambios**:
  - 2026-10-06 (tanda 1): nodo nuevo. Documentado contra la versión publicada
    `e05f410f-417f-40e6-8f8c-a6811badf131` (updatedAt 2026-10-06T22:18:24.161Z).
