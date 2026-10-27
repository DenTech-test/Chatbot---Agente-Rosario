# Nodo 13: If: ¿Falló la detección?

- **ID en n8n**: `a19372dd-79ec-4e31-8d96-2e848181fc07`
- **Workflow / archivo**: "Bloquear horario" (`pysarHA4RAN2DVit`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: If: ¿Falló la detección?
- **Grupo funcional**: 3-Dentista — Bloquear horario.
- **Estado**: Productivo; versión publicada idéntica al borrador.

- **Descripción**: Si `fallo === true`, intenta un aviso interno; si no, arma directamente la respuesta del bloqueo.

- **Rol en el sistema**: Si `fallo === true`, intenta un aviso interno; si no, arma directamente la respuesta del bloqueo.

- **Credenciales**: N/A.

- **Entradas**: `Resumir detección` (`main`, salida 0 → entrada 0). Los campos usados se detallan en los parámetros literales.

- **Parámetros técnicos**:

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "leftValue": "",
      "typeValidation": "strict",
      "version": 3
    },
    "conditions": [
      {
        "id": "fallo-deteccion",
        "leftValue": "={{ $json.fallo === true }}",
        "rightValue": "",
        "operator": {
          "type": "boolean",
          "operation": "true",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "options": {}
}
```



- **Expresiones clave**: completas en los parámetros anteriores; se conservan las referencias por nombre de nodo.

- **Comportamiento**: Si `fallo === true`, intenta un aviso interno; si no, arma directamente la respuesta del bloqueo.

- **Salidas**: Salida 0 (true): Telegram; salida 1 (false): Responder resultado del bloqueo.

- **Conexiones**:

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Resumir detección` | `main` / 0 | `If: ¿Falló la detección?` / 0 |
| `If: ¿Falló la detección?` | `main` / 0 | `Avisar falla de detección por Telegram` / 0 |
| `If: ¿Falló la detección?` | `main` / 1 | `Responder resultado del bloqueo` / 0 |

- **Manejo de errores (configuración)**:

  - `onError`: no configurado.
  - `retryOnFail`: no configurado.
  - `maxTries`: no configurado.
  - `waitBetweenTries`: no configurado.
  - `alwaysOutputData`: no configurado.
  - `executeOnce`: no configurado.
  - Si falla, detiene el workflow después de agotar los reintentos configurados.

- **Notas / gotchas**: N/A

- **Historial de cambios**:


  - 2026-10-26: documentación contrastada con n8n-nativo; publicado = borrador; `updatedAt` `2026-10-26T23:29:28.909Z`.
