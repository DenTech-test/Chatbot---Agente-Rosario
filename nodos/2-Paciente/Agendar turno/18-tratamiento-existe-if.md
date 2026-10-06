# Nodo 18: ¿Tratamiento existe?

- **ID en n8n**: `adc22acb-f437-4420-9044-8bca00e978c4`
- **Workflow / archivo**: "Agendar turno" (`mzjO31ZGj9opz0d4`).
- **Tipo**: `n8n-nodes-base.if`, v2.3.
- **Nombre visible**: ¿Tratamiento existe?
- **Grupo funcional**: Validación del tratamiento
- **Estado**: Productivo.

- **Descripción**: Comprueba que el SELECT devolvió `duracion_minutos` antes de calcular el fin del turno.

- **Rol en el sistema**: Evita cortar la tool sin respuesta cuando el tratamiento pedido no existe.

- **Credenciales**: N/A.

- **Entradas**: `{ duracion_minutos, nombre }` o `{}` desde `Duración del tratamiento`.
  Viene de `Duración del tratamiento` (main, Output 0, entrada 0).

- **Parámetros técnicos**:

```json
{
  "conditions": {
    "options": {
      "caseSensitive": true,
      "typeValidation": "loose",
      "version": 3
    },
    "conditions": [
      {
        "id": "exists-duracion_minutos",
        "leftValue": "={{ $json.duracion_minutos }}",
        "rightValue": "",
        "operator": {
          "type": "number",
          "operation": "exists",
          "singleValue": true
        }
      }
    ],
    "combinator": "and"
  },
  "looseTypeValidation": true,
  "options": {}
}
```

- **Expresiones clave**:

```text
={{ $json.duracion_minutos }}
```

- **Comportamiento**: La rama true calcula `hora_fin`; la false responde tratamiento no encontrado sin insertar ni sincronizar.

- **Salidas**: El ítem entrante, sin transformar.
  Va a `Calcular hora_fin` (Output 0); `Responder tratamiento no encontrado` (Output 1).

- **Conexiones**:
  - Nodo(s) anterior(es): `Duración del tratamiento` (main, Output 0, entrada 0).
  - Nodo(s) siguiente(s): `Calcular hora_fin` (Output 0, entrada 0); `Responder tratamiento no encontrado` (Output 1, entrada 0).

| Rama / output | Condición | Nodo destino |
|---|---|---|
| Output 0 (true) | el campo evaluado existe | `Calcular hora_fin` |
| Output 1 (false) | el campo evaluado no existe | `Responder tratamiento no encontrado` |

- **Manejo de errores (configuración)**: N/A (detiene el workflow si falla).
  Sin `onError`, `retryOnFail`, `alwaysOutputData` ni `executeOnce`.

- **Notas / gotchas**: Solo se usa en la ruta sin turno error previo. El operador `number exists` comprueba presencia, no una duración positiva; validación de tipos loose.

- **Historial de cambios**:
  - 2026-10-06 (tanda 1): nodo nuevo. Documentado contra la versión publicada
    `8ab19472-3cc1-48eb-a8bd-fc61981d2eea` (updatedAt 2026-10-06T22:18:23.328Z).
