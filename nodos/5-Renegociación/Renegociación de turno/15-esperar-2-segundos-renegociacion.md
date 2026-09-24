# Nodo 15: Esperar 2 segundos

- **ID en n8n**: `9c056ca1-e37c-4f6e-9315-c497c27a0644`
- **Workflow / archivo**: "Renegociación de turno" (`qaIjHARdOqVI2nIt`).
- **Tipo**: Wait (`n8n-nodes-base.wait`, v1.1)
- **Nombre visible**: Esperar 2 segundos
- **Grupo funcional**: Cola de salida propia (Fase 3, decisión 5 del plan)
- **Estado**: Productivo, probado en producción el 2026-08-11.

- **Descripción**:
  Pausa 2 segundos entre el envío de cada mensaje dividido — clon del nodo homónimo de "Cerebro del agente".

- **Rol en el sistema**:
  Da un ritmo más natural cuando la respuesta se manda en varios mensajes cortos seguidos.

- **Credenciales**: N/A.

- **Parámetros técnicos**: `amount: 2` (unidad por defecto: segundos).

- **Expresiones clave**: N/A.

- **Comportamiento**: Espera 2 segundos y luego dispara en paralelo la vuelta a `Loop Over Items` (siguiente mensaje) y el envío del mensaje actual (`HTTP Request`).

- **Salidas**: ítem sin modificar, en paralelo a dos destinos.

- **Conexiones**:
  - Nodo(s) anterior(es): `Loop Over Items` (output 1).
  - Nodo(s) siguiente(s): `Loop Over Items` (vuelta) y `HTTP Request` (fan-out en paralelo).

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**: N/A.

- **Historial de cambios**:
  - 2026-08-11: nodo creado (paso 4 del plan).
  - 2026-09-24: nota revisada contra n8n (updatedAt 2026-09-17T01:14:49.727Z); renumerada de 20 a 15, sin cambios de contenido.
