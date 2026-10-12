# Nodo 02: Traer etiquetas actuales

- **ID en n8n**: `799c4fe6-5667-4192-ab2d-046c1221a6a8`
- **Workflow / archivo**: "Derivar a dentista" (`z976901fyjbuhaBy`).
- **Tipo**: `n8n-nodes-base.httpRequest`, v4.4.
- **Nombre visible**: Traer etiquetas actuales
- **Grupo funcional**: 4-Compartidas — Derivar a dentista.
- **Estado**: Productivo.

- **Descripción**: Lee las etiquetas antes de combinarlas. Si falla, saltea la escritura de etiquetas y solicita el aviso al dentista.

- **Rol en el sistema**: Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente.

- **Credenciales**:
  - `Header Auth - Agent Bot (Recepción Anterior)` (id `FYcxpI51skYx27JV`, tipo `httpHeaderAuth`).

- **Entradas**: ítems desde los orígenes listados en Conexiones. Los nombres, tipos y expresiones del contrato están completos en Parámetros técnicos; las expresiones con `$('…')` leen el nodo indicado y no el resultado del anterior.

- **Parámetros técnicos** (versión publicada; datos de clínica sustituidos por marcadores):

```json
{
  "url": "=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/labels",
  "authentication": "genericCredentialType",
  "genericAuthType": "httpHeaderAuth",
  "options": {}
}
```

- **Expresiones clave** (literales; campos leídos según el nombre de cada expresión):
```text
=https://<CHATWOOT_HOST>/api/v1/accounts/{{ $json.account_id }}/conversations/{{ $json.conversation_id }}/labels
```

- **Comportamiento**: Lee las etiquetas antes de combinarlas. Si falla, saltea la escritura de etiquetas y solicita el aviso al dentista.

- **Salidas**: Respuesta de Chatwoot. Los destinos y sus índices figuran uno por uno abajo.

- **Conexiones**:
  - Nodo(s) anterior(es):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `When Executed by Another Workflow` | `main` / 0 | `Traer etiquetas actuales` / 0 |

  - Nodo(s) siguiente(s):

  | Origen | Tipo / output | Destino / input |
  |---|---|---|
  | `Traer etiquetas actuales` | `main` / 0 | `Agregar etiqueta nueva` / 0 |
  | `Traer etiquetas actuales` | `main` / 1 | `Call 'Avisar derivación a dentista'` / 0 |

- **Manejo de errores (configuración)**:
  - {"onError": "continueErrorOutput"}
  - `retryOnFail` no configurado: no hay reintento explícito en el nodo.

- **Notas / gotchas**:
  - La respuesta fija se conserva aunque falle leer/guardar etiquetas o iniciar el aviso; `derivado: true` no demuestra que esos efectos se completaron.

- **Historial de cambios**:
  - 2026-08-10: nodo creado.
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Derivar a dentista/`
    (estructura nueva del L4), renumerada de `33` a `02`; corregida la
    referencia cruzada al nodo de Chatwoot de "Cerebro del agente"
    (`39-http-request.md` en la estructura nueva, antes citaba una ruta
    vieja). Revisada contra n8n (updatedAt 2026-09-06T20:01:03.695Z); sin
    cambios de comportamiento.
  - 2026-10-12: tanda-renegociacion; Lee las etiquetas antes de combinarlas. Si falla, saltea la escritura de etiquetas y solicita el aviso al dentista. Decisión 3: el aviso corre aparte para que el paciente reciba una respuesta sin esperar su envío. Si falla la lectura de etiquetas, se evita sobrescribir las existentes; el aviso se solicita igualmente. Contraste con n8n-nativo: publicado = borrador, `updatedAt` `2026-10-11T22:30:39.120Z`.
