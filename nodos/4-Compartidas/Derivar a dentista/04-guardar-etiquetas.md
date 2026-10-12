# Nodo 04: Guardar etiquetas

- **ID en n8n**: `77f2fbb9-0968-4300-a1a6-96a4fee3953f`
- **Workflow / archivo**: "Derivar a dentista" (`z976901fyjbuhaBy`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.4.
- **Nombre visible**: Guardar etiquetas
- **Grupo funcional**: 4-Compartidas — Derivar a dentista.
- **Estado**: Productivo.

- **Descripción**: Guarda la lista completa de etiquetas sin borrar las previas y después solicita el aviso; una falla no impide continuar.

- **Rol en el sistema**: Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente.

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`, tipo `httpHeaderAuth`).

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "method": "POST",
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/labels",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "sendBody": true,
  "specifyBody": "json",
  "jsonBody": "={{ { labels: $json.labels } }}",
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/labels
```
```text
={{ { labels: $json.labels } }}
```

- **Comportamiento**: Guarda la lista completa de etiquetas sin borrar las previas y después solicita el aviso; una falla no impide continuar.

- **Salidas**: Respuesta de Chatwoot. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Agregar etiqueta nueva` | `main` / 0 | `Guardar etiquetas` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Guardar etiquetas` | `main` / 0 | `Call 'Avisar derivación a dentista'` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueRegularOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La respuesta fija se conserva aunque falle leer/guardar etiquetas o iniciar el aviso; `derivado: true` no demuestra que esos efectos se completaron.

- **Historial de cambios**:
  - 2026-08-10: nodo creado, probado y verificado.
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Derivar a dentista/`
    (estructura nueva del L4), renumerada de `35` a `04`. Revisada contra
    n8n (updatedAt 2026-09-06T20:01:03.695Z); sin cambios de comportamiento.
  - 2026-10-12: tanda-renegociacion; Guarda la lista completa de etiquetas sin borrar las previas y después solicita el aviso; una falla no impide continuar. Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:39.120Z`.
