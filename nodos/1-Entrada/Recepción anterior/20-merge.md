# Nodo 20: Merge

- **ID en n8n**: `8528f8cb-9262-46e1-b6cb-2ff709daa064`
- **Workflow / archivo**: `"Recepción anterior"` (`v0AU0ExcDt4flZK9`)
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
  - `parameters: {}` en n8n → configuración por defecto: Mode `Append`, Number of Inputs `2`.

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
  - Este nodo existe específicamente para evitar el anti-patrón de conectar dos nodos distintos al mismo input de un tercero (ver nota del bug en `21-unir-mensajes.md`). Si en el futuro se agrega una tercera rama de origen de mensaje (ej. otro tipo de adjunto), debe conectarse también acá como input 3, nunca directo a `Unir mensajes`.

- **Historial de cambios**:
  - 2026-07-21: Nodo agregado para corregir doble ejecución de `Unir mensajes` / doble respuesta del bot. Confirmado funcionando en n8n.
  - 2026-07-24: Renombrado de "Merge mensajes" a "Merge" y corregidos ID/ruta de workflow para que coincidan con `Recepción anterior(1).json`, sin cambios de comportamiento.
  - 2026-09-24: Nota revisada contra n8n (updatedAt 2026-08-17T16:28:05.740Z); sin cambios (ID y parámetros coinciden exactamente con lo ya documentado). Movida a `nodos/1-Entrada/Recepción anterior/`.
