# Nodo 04: Borrar silencio del bot

- **ID en n8n**: `82932d4b-74e3-44ea-8cd0-f18d45f7ac0b`
- **Workflow / archivo**: "Devolver charla al bot" (`bT36b1QCEpSZhNfr`).
- **Tipo**: `n8n-nodes-base.redis`, v1.
- **Nombre visible**: Borrar silencio del bot
- **Grupo funcional**: 1-Entrada — Devolver charla al bot.
- **Estado**: Productivo.
- **Descripción**: Elimina la clave Redis de silencio humano de la charla.
- **Rol en el sistema**: Un fallo de Redis no impide intentar limpiar asignación y etiqueta; el silencio puede vencer por TTL.
- **Credenciales**: Redis account (`aXg4118Ge2gpTbDW`, redis).
- **Entradas**: `Datos de la charla` (main, output 0 → input 0) Los campos leídos figuran completos en los parámetros.

- **Parámetros técnicos** (publicado; solo datos de instalación sustituidos por marcadores):

```json
{
  "operation": "delete",
  "key": "={{ $json.conversation_id }}_humano"
}
```

- **Expresiones clave**: las expresiones literales están en los bloques anteriores; `$json` lee la entrada actual y `$('Nombre')` recupera la salida de ese nodo.
- **Comportamiento**: Elimina la clave Redis de silencio humano de la charla.
- **Salidas**: Éxito (0) a ¿Tiene asignado?; error (1) avisa y también sigue a ¿Tiene asignado?.

- **Conexiones** (una fila por conexión; incluye entradas y salidas):

| Origen | Tipo / output | Destino / input |
|---|---|---|
| `Datos de la charla` | main / 0 | `Borrar silencio del bot` / 0 |
| `Borrar silencio del bot` | main / 0 | `¿Tiene asignado?` / 0 |
| `Borrar silencio del bot` | main / 1 | `Avisar falla al devolver` / 0 |
| `Borrar silencio del bot` | main / 1 | `¿Tiene asignado?` / 0 |

- **Manejo de errores (configuración)**: `onError=continueErrorOutput`; `retryOnFail=true`; `maxTries=3`; `waitBetweenTries=3000` ms; `alwaysOutputData=false`.
- **Notas / gotchas**: Un fallo de Redis no impide intentar limpiar asignación y etiqueta; el silencio puede vencer por TTL.
- **Versión consultada**: `updatedAt=2026-10-19T15:22:15.404Z`; `activeVersionId=f9148345-aa4b-4ff4-8f91-15e20ea5850e`; publicado idéntico al borrador. Leído con n8n-nativo el 2026-10-20. `updatedAt` es la fecha de guardado reportada por n8n, no una fecha de publicación separada.

- **Historial de cambios**:
  - 2026-10-20: documentación del publicado de aviso y devolución por Chatwoot; Elimina la clave Redis de silencio humano de la charla.

## Estado y buffer

- **Key pattern**: `={{ $json.conversation_id }}_humano`.
- **Operación**: `delete`.
- **TTL**: N/A; elimina una clave existente, no asigna vencimiento.
- **Propósito del buffer/debounce**: libera el silencio humano al resolver la charla; no opera el buffer de mensajes.
