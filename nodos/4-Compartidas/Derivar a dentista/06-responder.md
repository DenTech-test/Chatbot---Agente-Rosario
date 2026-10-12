# Nodo 06: Responder

- **ID en n8n**: `add6e89a-c582-4395-8701-c07cd23aba81`
- **Workflow / archivo**: "Derivar a dentista" (`z976901fyjbuhaBy`).
- **Tipo**: `n8n-nodes-base.set`, v3.4.
- **Nombre visible**: Responder
- **Grupo funcional**: 4-Compartidas — Derivar a dentista.
- **Estado**: Productivo.

- **Descripción**: Devuelve derivado: true y el mensaje fijo de que se pidió avisar. No acredita que el aviso se entregó ni que se guardaron las etiquetas.

- **Rol en el sistema**: Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente.

- **Credenciales**:
  - N/A.

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "assignments": {
    "assignments": [
      {
        "id": "derivado",
        "name": "derivado",
        "type": "boolean",
        "value": true
      },
      {
        "id": "mensaje",
        "name": "mensaje",
        "type": "string",
        "value": "La consulta quedó marcada y se pidió avisarle a un dentista."
      }
    ]
  },
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
  - N/A.

- **Comportamiento**: Devuelve derivado: true y el mensaje fijo de que se pidió avisar. No acredita que el aviso se entregó ni que se guardaron las etiquetas.

- **Salidas**: `{ derivado: true, mensaje: "La consulta quedó marcada y se pidió avisarle a un dentista." }`. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Call 'Avisar derivación a dentista'` | `main` / 0 | `Responder` / 0 |

  - Nodo(s) siguiente(s):
  - None.

- **Manejo de errores (configuración)**:
  - N/A: comportamiento por defecto; un error detiene la ejecución.
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La respuesta fija se conserva aunque falle leer/guardar etiquetas o iniciar el aviso; `derivado: true` no demuestra que esos efectos se completaron.

- **Historial de cambios**:

  - 2026-10-12: tanda-renegociacion; Devuelve derivado: true y el mensaje fijo de que se pidió avisar. No acredita que el aviso se entregó ni que se guardaron las etiquetas. Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:39.120Z`.
