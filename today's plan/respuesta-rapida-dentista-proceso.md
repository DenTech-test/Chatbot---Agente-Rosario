# Proceso de investigación — 2026-10-01

### 1. El dentista no espera; el paciente sí
Fuente: notas `nodos/1-Entrada/Recepción anterior/08-guardar-en-buffer.md` a
`12-borrar-buffer.md` (buffer Redis con LPUSH, `Wait` de 10 s, `Verificar
debounce` compara `source_id` del primero del buffer). El rol recién se conoce
dentro del Cerebro: `nodos/2-Paciente/Cerebro del agente/02-buscar-cliente-por-telefono.md`
(`SELECT id, nombre, nombre_completo, rol FROM clientes WHERE numero = $1`,
parámetro `$json.telefono`, que viene de `Unir mensajes` vía nodo 24 de
Recepción). Por eso hace falta adelantar la consulta del rol.

### 2. Saltear la espera, no acortarla
Fuente: razonamiento sobre la ventana (empieza cuando llega el primer
mensaje; un segundo audio llega después de grabarse, así que ya hoy suele
quedar afuera). Conversación con Dueño del 2026-10-01.

### 3. En ajustes claros se aplica directo y se avisa después
Fuente: `nodos/3-Dentista/Asesor dentista/06-postgres-chat-memory-asesor-dentista.md`
y `nodos/7-Stock/Stock/04-postgres-chat-memory.md` (Postgres Chat Memory,
tabla `n8n_chat_histories`; guarda el par humano + IA al terminar el agente,
así que dos ejecuciones en paralelo no se ven). Prompt de Stock v11:
`### 2. Ajustar stock` (paso 3 confirma siempre), `### 4. Recuento periódico`
(ya no confirma; ejemplos 4 vs. 2 al final), `### 8. Agregar insumo` (confirma
y no hay tool de borrado). Antecedente: decisión 19 del cierre de día ("la
fricción es el modo de falla dominante").

### 4. Número desconocido = paciente
Fuente: `nodos/2-Paciente/Cerebro del agente/04-crear-cliente-nuevo.md` (todo
número nuevo se crea con `rol = 'cliente'`; nunca se crea un dentista por esa
vía).
