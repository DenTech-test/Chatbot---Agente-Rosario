# Fotos en Recepción — proceso de investigación

Qué se consultó para cada decisión de `fotos-en-recepcion.md` (28/10).

| Decisión | Fuente |
|---|---|
| Problema y arreglo sugerido | `auditoria nocturna/reportes/2026-10-26.md`, punto 2; `nodos/1-Entrada/Recepción anterior/15-switch1.md` |
| Estado real del workflow | `n8n-nativo` `get_workflow_details` de `v0AU0ExcDt4flZK9` (updatedAt 2026-10-25T22:55:51.680Z, publicado = borrador) |
| Punto de partida de la rama | Dueño señaló "Chatbot v0/v0.1": no tienen rama de imagen. Estaba en `Video Tutorial Agente Multimodal` (`iT6AbGJrSdYPHZkz`), leído con `n8n-mcp` `n8n_get_workflow`: `Descargar Imagen` → `Analyze image` (gpt-4o, `imageUrls` = `data_url`) → `Mensaje Imagen` (`$json.content`), `Merge` de 3 entradas |
| Parámetros del análisis (`inputType: base64`, `binaryPropertyName`, `detail`, `maxTokens`) | `n8n-nativo` `get_node_types` de `@n8n/n8n-nodes-langchain.openAi` v1.8, `image/analyze` |
| Modelo `gpt-4.1-mini` | `explore_node_resources` `imageModelSearch` con la credencial `OpenAI Agente rosario`: la lista no trae `gpt-6-luna`; sí `gpt-4.1-mini` y los 5.x (con razonamiento) |
| Cómo probar | La firma del paso B (`firma-webhook-entrada.md`) bloquea llamadas sin la clave; `scripts/probar.py --audio` sube cualquier archivo por la API de Chatwoot (multipart) |
| `patrones.md` | Sin patrón previo de adjuntos o `fallbackOutput` |
