# Nodo 04: Crear cliente nuevo

- **ID en n8n**: `cf450ab0-3eaa-4371-9de1-e47d995be33d`
- **Workflow / archivo**: `flows/Cerebro/Cerebro del agente(4).json`
- **Tipo**: Postgres (`n8n-nodes-base.postgres`, v2.6)
- **Nombre visible**: Crear cliente nuevo
- **Grupo funcional**: Resolución de identidad del cliente
- **Estado**: Productivo

- **Descripción**:
  Da de alta un registro nuevo en la tabla `clientes` cuando el número de teléfono no estaba registrado.

- **Rol en el sistema**:
  Asegura que todo el que escribe por primera vez quede persistido en `clientes` antes de que el flujo siga, con `rol` fijo en `'cliente'` (los dentistas se dan de alta manualmente, no por este flujo).

- **Credenciales**:
  - `Postgres account` (Postgres, id `4ITzgBXmID6eug6l`).

- **Entradas**:
  - `{ content, conversation_id, telefono, nombre, account_id, es_primer_mensaje }` (propagado desde `Llamada de recepción`, sin usar el output de `Cliente existe`).
  - Viene de: `Cliente existe` (rama FALSE).

- **Parámetros técnicos**:
  - Operación: `executeQuery`.
  - Query: `INSERT INTO clientes (numero, nombre, rol) VALUES ($1, $2, 'cliente') RETURNING id, nombre, rol`.
  - Query replacement (fix 2026-07-27, ver Notas/gotchas): `{{ [ $('Llamada de recepción').item.json.telefono, $('Llamada de recepción').item.json.nombre ] }}` — array real, ya no string concatenado.

- **Expresiones clave**:
  - `{{ $('Llamada de recepción').item.json.telefono }}` → `$1`, número de teléfono.
  - `{{ $('Llamada de recepción').item.json.nombre }}` → `$2`, nombre del contacto.

- **Comportamiento**:
  Inserta la fila con `rol` fijo `'cliente'` y devuelve `{ id, nombre, rol }` del registro recién creado.

- **Salidas**:
  - `{ id, nombre, rol: 'cliente' }`.
  - Va a: `Traer historial de conversacion`.

- **Conexiones**:
  - Nodo(s) anterior(es): `Cliente existe` (rama FALSE).
  - Nodo(s) siguiente(s): `Traer historial de conversacion`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - **Bug corregido (2026-07-27):** el `Query Replacement` armado como string con separador (antes `;`, potencialmente `,` en otras variantes) rompe si algún valor trae ese carácter adentro — mismo patrón de bug que en `06` y `16`. Fix: array real (`{{ [a, b] }}`). En este nodo el riesgo era bajo (`nombre` rara vez trae coma), pero se corrigió igual por consistencia.

- **Historial de cambios**:
  - 2026-07-24: Nota creada a partir de `Cerebro del agente(4).json`.
  - 2026-07-24: **Bug corregido.** El accessor de `$2` usaba la key `'nombre '` con un espacio al final (`$('Llamada de recepción').item.json['nombre ']`), distinto del resto del flujo (`nombre`, sin espacio, ej. `Preparar entrada`, `Guardar mensaje del usuario`). Como esa key no existía en el objeto del trigger, la expresión devolvía `undefined` y todo cliente nuevo quedaba creado con `nombre = NULL` en Postgres, aunque la persona sí hubiera mandado su nombre. Corregido a `.nombre` (sin espacio). Confirmado funcionando en n8n — cliente nuevo probado con número no registrado, `nombre` quedó guardado correctamente.
  - 2026-07-27: Fix de `Query Replacement` (string concatenado → array real), ver "Notas / gotchas".
