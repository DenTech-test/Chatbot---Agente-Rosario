# Nodo 30: Armar mensaje de fallback

- **ID en n8n**: `5eb8908a-0dd4-48d0-84bb-5e52540fa7a8`
- **Workflow / archivo**: "Cerebro del agente" (`5ap95dap1xBGUVTw`).
- **Tipo**: Code (`n8n-nodes-base.code`, v2, JavaScript)
- **Nombre visible**: Armar mensaje de fallback
- **Grupo funcional**: Verificación de grounding — última instancia tras agotar el reintento
- **Estado**: Pendiente de implementar — parte de la cadena de grounding
  desconectada (nodos 25-31), nunca se ejecuta. Ver `25-verificar-grounding.md`.

- **Descripción**:
  Cuando el reintento también falló el chequeo de grounding, arma un
  mensaje neutro genérico para el paciente (en vez de mandar una respuesta
  potencialmente sin respaldo) y dispara el aviso al dentista.

- **Rol en el sistema**:
  Última red de seguridad de la cadena: si ni el intento original ni el
  reintento lograron una respuesta respaldada por herramienta, es mejor
  pedirle al paciente que espere que arriesgarse a confirmar algo falso.

- **Credenciales**: N/A.

- **Entradas**: `{ output, grounded: false, motivo, esReintento: true }` de
  `If: ¿ya reintentó?` (rama true). Viene de: `If: ¿ya reintentó?` (rama
  true).

- **Parámetros técnicos**: código completo (corto):
  ```js
  const mensajesNeutros = [
    'Dejame confirmarte ese dato bien antes de decirte algo — ya lo reviso y te aviso.',
    'Necesito chequear eso con calma antes de confirmarte — en un rato te escribo.',
    'Prefiero confirmarte ese dato bien antes de decirte algo en firme, dejame revisarlo.',
  ];
  const elegido = mensajesNeutros[Math.floor(Math.random() * mensajesNeutros.length)];

  return [{ json: { output: elegido, motivoInterno: $json.motivo } }];
  ```

- **Expresiones clave**: N/A (Code node).

- **Comportamiento**: Elige al azar uno de 3 mensajes neutros predefinidos
  (nunca genera texto nuevo con el modelo) y propaga el `motivo` del fallo
  como `motivoInterno`, para que `Avisar dentista (verificación)` pueda
  citarlo.

- **Salidas**: `{ output: string, motivoInterno: string }`. Va a: `Filtrar
  cierre` **y** `Avisar dentista (verificación)` (fan-out).

- **Conexiones**:
  - Nodo(s) anterior(es): `If: ¿ya reintentó?` (rama true).
  - Nodo(s) siguiente(s): `Filtrar cierre`, `Avisar dentista
    (verificación)`.

- **Manejo de errores (configuración)**: N/A.

- **Notas / gotchas**:
  - Ninguno de los 3 mensajes neutros es nunca `NO_RESPONDER`, así que
    siempre pasa `Filtrar cierre` (el paciente siempre recibe uno de los 3
    mensajes cuando se llega hasta acá).

- **Historial de cambios**:
  - 2026-09-24 (L2, operación `documentacion-flujos.md`): nota creada.
    Verificado contra n8n (updatedAt 2026-09-10T02:21:58.090Z).
  - 2026-09-24 (L5b, corrección post-auditoría): corregido el Estado
    ("Pendiente de implementar", no "Productivo") — la cadena de grounding
    sigue desconectada, ver `25-verificar-grounding.md`.
