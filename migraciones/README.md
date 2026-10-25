# Migraciones de base

Cada cambio de base vive en `NNNN-<que-hace>.sql`, en orden numérico
(por ejemplo, `0001-tablas-de-version.sql`). La primera línea es exactamente
`-- tipo: agrega` o `-- tipo: saca`.

Cada migración se aplica en una transacción: si falla, se revierte entera y
se frena antes de pasar a otra clínica. `esquema_migraciones` guarda número,
nombre de archivo y hash; si cambia un archivo ya aplicado, hay que frenar,
no actualizar su hash. Los cambios nuevos van en otra migración.

Una migración `agrega` mantiene compatibles los workflows anteriores. Una
`saca` (borrar o renombrar) espera a que todas las clínicas tengan una versión
que ya no use lo retirado. No se vuelve a una versión anterior a la última
migración `saca`. `config/esquema-base.sql` equivale a una base vacía con todas
las migraciones y registra las que ya incluye con sus hashes.

El hash es **SHA-256 de los bytes del archivo final con fin de línea LF**,
en UTF-8 sin BOM. No usar CRLF ni cambiar el archivo al aplicarlo. Para
calcularlo desde la raíz del repo, sin conectarse a ninguna base:

```powershell
python -c "from pathlib import Path; import hashlib; b=Path('migraciones/0001-tablas-de-version.sql').read_bytes(); assert bytes([13]) not in b, 'El archivo contiene CR'; print(hashlib.sha256(b).hexdigest())"
```

## Aplicar 0001 (Claude, con OK de Dueño)

`0001` crea las tres tablas de versión, activa RLS y deja a `n8n_app` solo
lectura. Revoca los permisos de las tablas y sus dos secuencias nuevas después
de crearlas, incluso los recibidos por privilegios por defecto. No cambia los
privilegios por defecto de las demás tablas. Comprueba los permisos efectivos
antes de confirmar; si queda escritura por otro rol heredado, aborta.

El archivo no contiene su propio hash: quien lo aplica calcula el SHA-256
real y lo pasa como variable de sesión. Así la auto-registración usa el hash
del archivo original, sin una referencia circular ni sustituciones en él.

1. Obtener el OK de Dueño y calcular el hash con el comando anterior.
2. Como dueño de la base, enviar **en una misma tanda SQL y conexión** esta
   instrucción, reemplazando `<SHA256_0001>` por los 64 caracteres hexadecimales
   en minúsculas calculados, seguida del contenido completo e intacto de
   `0001-tablas-de-version.sql`:

   ```sql
   set migraciones.hash_0001 = '<SHA256_0001>';
   -- A continuación, el archivo entero, desde -- tipo: agrega hasta el final.
   ```

   No ejecutar el `SET` en un pedido separado: un pool podría cambiar de
   conexión. No envolver el archivo en otra transacción; ya contiene
   `BEGIN` y `COMMIT`. Un futuro aplicador debe pasar el hash en esa misma
   conexión antes de ejecutar el archivo, conservando una sola transacción
   para tablas, permisos y registro.
3. `0001` valida el formato del hash, registra número `1`, nombre
   `0001-tablas-de-version.sql` y hash, e inserta la versión `inicial`, paso
   `actual`, resultado `ok`, con hora de término. Si falta el hash o ya hay
   otro nombre/hash para `1`, aborta sin confirmar cambios. El aplicador es
   responsable de suministrar el hash real; SQL no puede leer este archivo
   local para comprobarlo.
4. Revisar la consulta comentada de permisos al final del SQL: las tres tablas
   deben dar `SELECT = true` e `INSERT/UPDATE/DELETE = false` para `n8n_app`.
   Repetir con el mismo archivo y hash no cambia las filas, sus fechas ni las
   secuencias: los registros existentes no se actualizan ni se reinsertan.

Las bases nuevas creadas con `esquema-base.sql` ya tienen `0001` y la fila
`inicial`; no necesitan aplicar esta migración. Correrla allí con el mismo
hash también conserva esos registros. Este README describe la aplicación;
la construcción de los archivos no aplica nada en ninguna base.
