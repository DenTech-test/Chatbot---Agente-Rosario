# Nodo 09: Guardar en el historial

- **ID en n8n**: `eb094e32-8d4b-43eb-a67b-f23dc7d32cf8`
- **Workflow / archivo**: Avisar a dentistas del consultorio (`otYrSWpO3WHdnBSQ`).
- **Tipo**: `n8n-nodes-base.postgres` (v2.7).
- **Nombre visible**: Guardar en el historial
- **Grupo funcional**: Stock, listas de compra y avisos por consultorio.
- **Estado**: Productivo.


- **Descripción**: Inserta el aviso como assistant en mensajes_historial con teléfono y conversación del destinatario; vuelve al loop aunque falle.
- **Rol en el sistema**: Inserta el aviso como assistant en mensajes_historial con teléfono y conversación del destinatario; vuelve al loop aunque falle.
- **Credenciales**: Postgres account (id `BxgCJtUlvqAcshZQ`, tipo `postgres`).
- **Entradas**: `Enviar al dentista` (main, output 0 → entrada 0)

**Fuente**: `n8n-nativo.get_workflow_details`, versión publicada `7fadd39a-5964-436d-b877-6da88847858b`; `updatedAt: 2026-11-09T17:34:36.592Z`; leído el 2026-11-09. Publicado = borrador.

## Parámetros técnicos

- Reintento: 3 intentos, 3000 ms entre intentos.

```json
{
  "operation": "executeQuery",
  "options": {
    "queryReplacement": "={{ [$('Loop Over Items').item.json.conversation_id, $('Loop Over Items').item.json.telefono, (($('Loop Over Items').item.json.idioma === 'pt-BR' && $('When Executed by Another Workflow').first().json.texto_pt) ? $('When Executed by Another Workflow').first().json.texto_pt : $('When Executed by Another Workflow').first().json.texto)] }}"
  }
}
```

**`query` literal:**

```sql
INSERT INTO mensajes_historial (conversation_id, telefono, rol, contenido)
VALUES ($1, $2, 'assistant', $3)
```

## Expresiones clave

**`options.queryReplacement`**:

```text
={{ [$('Loop Over Items').item.json.conversation_id, $('Loop Over Items').item.json.telefono, (($('Loop Over Items').item.json.idioma === 'pt-BR' && $('When Executed by Another Workflow').first().json.texto_pt) ? $('When Executed by Another Workflow').first().json.texto_pt : $('When Executed by Another Workflow').first().json.texto)] }}
```

## Comportamiento

Guarda exactamente la misma selección de texto_pt o texto que el envío.

Inserta el aviso como assistant en mensajes_historial con teléfono y conversación del destinatario; vuelve al loop aunque falle.

## Salidas

Resultado de INSERT (o error continuado); se usa solo para continuar el loop. El texto, teléfono y conversación se toman de nodos por nombre.

`Loop Over Items` (main, output 0 → entrada 0)

Sin `alwaysOutputData`: si la operación devuelve 0 ítems, se corta esta rama y no corre el siguiente nodo. Un UPDATE sin filas puede devolver `{success: true}` en Postgres; los Code posteriores filtran o conservan ese ítem según su código literal. No confundir 0 filas afectadas con 0 ítems de salida.

## Conexiones

- **Nodo(s) anterior(es)**: `Enviar al dentista` (main, output 0 → entrada 0)
- **Nodo(s) siguiente(s)**: `Loop Over Items` (main, output 0 → entrada 0)

## Manejo de errores (configuración)


```json
{
  "onError": "continueRegularOutput"
}
```


- **Error del workflow**: `GauPCQRT2vpzfG9C` (Notificación de error).

## Notas / gotchas

Sin `alwaysOutputData`: si la operación devuelve 0 ítems, se corta esta rama y no corre el siguiente nodo. Un UPDATE sin filas puede devolver `{success: true}` en Postgres; los Code posteriores filtran o conservan ese ítem según su código literal. No confundir 0 filas afectadas con 0 ítems de salida.

## Historial de cambios

- 2026-11-09: Soporte de idioma pt-BR con respaldo en español; parámetros contrastados con la versión publicada.

- 2026-10-15: documentación de stock-lista-y-criticos contra n8n real; updatedAt `2026-10-13T16:39:34.986Z`.
