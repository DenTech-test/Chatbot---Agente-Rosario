# Nodo 03: Agregar etiqueta nueva

- **ID en n8n**: `bedb909f-0178-4138-a26d-569b7db9d115`
- **Workflow / archivo**: "Derivar a dentista" (`z976901fyjbuhaBy`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Agregar etiqueta nueva
- **Grupo funcional**: Derivación mínima real a dentista
- **Estado**: Productivo.

- **Descripción**:
  Combina las etiquetas actuales con `necesita-dentista`, sin duplicarla si
  ya estuviera.

- **Rol en el sistema**:
  Es el paso intermedio entre el GET y el POST — arma la lista final que se
  va a guardar, evitando perder etiquetas existentes (ver `02-traer-etiquetas-actuales.md`).

- **Credenciales**: N/A.

- **Entradas**: `{ payload: string[] }`. Viene de: `Traer etiquetas actuales`.

- **Parámetros técnicos**:
  - Lenguaje: JavaScript.
  - Código:
    ```js
    const actuales = $input.first().json.payload || [];
    const nuevas = [...new Set([...actuales, 'necesita-dentista'])];
    return [{
      json: {
        labels: nuevas,
        account_id: $('When Executed by Another Workflow').item.json.account_id,
        conversation_id: $('When Executed by Another Workflow').item.json.conversation_id,
      }
    }];
    ```

- **Expresiones clave**: N/A (código JS).

- **Comportamiento**: Usa `Set` de JS para deduplicar — si la conversación
  ya tenía `necesita-dentista` (ej. un segundo pedido derivado en la misma
  conversación), no la agrega dos veces.

- **Salidas**: `{ labels: string[], account_id: number, conversation_id: number }`. Va a: `Guardar etiquetas`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Traer etiquetas actuales`.
  - Nodo(s) siguiente(s): `Guardar etiquetas`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Vuelve a referenciar `account_id`/`conversation_id` desde el trigger
    (`When Executed by Another Workflow`) en vez de propagarlos por `main`
    — evita depender de que `Traer etiquetas actuales` los haya conservado
    en su salida.

- **Historial de cambios**:
  - 2026-08-10: nodo creado.
  - 2026-09-24: nota movida a `nodos/4-Compartidas/Derivar a dentista/`
    (estructura nueva del L4), renumerada de `34` a `03`. Revisada contra
    n8n (updatedAt 2026-09-06T20:01:03.695Z); sin cambios de comportamiento.
