# Nodo 19b: Merge

- **ID en n8n**: `8528f8cb-9262-46e1-b6cb-2ff709daa064`
- **Workflow / archivo**: `flows/Recepción de mensajes/Recepción anterior(1).json`
- **Tipo**: Merge (`n8n-nodes-base.merge`, v3.2)
- **Nombre visible**: Merge
- **Grupo funcional**: Buffer de Redis (procesamiento del lote acumulado)
- **Estado**: Productivo

- **Descripción**:
  Combina en una sola ejecución los items que vienen de las dos ramas mutuamente excluyentes (texto y audio) antes de pasarlos a `Unir mensajes`.

- **Rol en el sistema**:
  Corrige un bug donde `Datos texto` y `Mensaje Audio1` conectaban ambos directo al input de `Unir mensajes`. Al apuntar dos nodos distintos al mismo input, n8n disparaba una ejecución separada de `Unir mensajes` por cada conexión entrante (incluso si una rama no tenía items), duplicando la llamada a `Cerebro del agente` y la respuesta del bot. `Merge` en modo Append espera a que terminen todas las ramas en curso antes de emitir una única salida combinada.

- **Credenciales**: N/A.

- **Entradas**:
  - Rama 1 (input 1): items desde `Datos texto`, cada uno `{ content, timestamp }`.
  - Rama 2 (input 2): items desde `Mensaje Audio1`, cada uno `{ content, timestamp }`.
  - En la práctica solo una de las dos ramas trae items por ejecución (son mutuamente excluyentes vía `Switch1`), pero Merge espera igual a que la rama que no corre quede resuelta antes de emitir salida.

- **Parámetros técnicos**:
  - Mode: `Append` (default) — junta los items de ambos inputs, uno después del otro, sin cruzarlos por campo.
  - Number of Inputs: `2` (default).
  - Sin otras opciones configuradas.

- **Expresiones clave**: N/A (sin parámetros con expresiones, es config por defecto).

- **Comportamiento**:
  Sin condicionales propios: espera que las ramas conectadas terminen (la que corre, con datos; la que no corre, simplemente no aporta items) y emite un único array combinado.

- **Salidas**:
  - Items combinados de ambas ramas (en la práctica, los items de la única rama que corrió).
  - Va a: `Unir mensajes`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Datos texto` (input 1), `Mensaje Audio1` (input 2).
  - Nodo(s) siguiente(s): `Unir mensajes`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Este nodo existe específicamente para evitar el anti-patrón de conectar dos nodos distintos al mismo input de un tercero (ver nota del bug en `20-unir-mensajes.md`). Si en el futuro se agrega una tercera rama de origen de mensaje (ej. otro tipo de adjunto), debe conectarse también acá como input 3, nunca directo a `Unir mensajes`.

- **Historial de cambios**:
  - 2026-07-21: Nodo agregado para corregir doble ejecución de `Unir mensajes` / doble respuesta del bot. Confirmado funcionando en n8n.
  - 2026-07-24: Renombrado de "Merge mensajes" a "Merge" y corregidos ID/ruta de workflow para que coincidan con `Recepción anterior(1).json` (flujo activo actual), sin cambios de comportamiento.
