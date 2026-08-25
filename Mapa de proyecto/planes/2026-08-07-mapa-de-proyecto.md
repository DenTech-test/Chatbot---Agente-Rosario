# Mapa de proyecto (técnico + para socio)

## Contexto
Dueño construye solo todos los flujos de n8n del proyecto y necesitaba un documento visual para su socio que muestre en qué etapa está el proyecto: qué funcionalidades ya están construidas y probadas, qué falta por construir (ya decidido/registrado en la documentación del proyecto) y qué otras ideas podrían sumarse a futuro (todavía no registradas ni pensadas formalmente).

Durante la revisión surgió un ajuste clave: los pendientes técnicos de construcción (bugs, seguridad, placeholders de datos, deuda técnica) no le sirven al socio/inversor — solo necesita entender el estado a nivel de funcionalidad de negocio, en lenguaje simple. Por eso el plan terminó en dos documentos separados en vez de uno solo.

## Alcance

**Incluido:**
- Dos páginas HTML autocontenidas, publicadas como Artifacts:
  - `mapa-tecnico.html` — versión completa para uso interno de Dueño, incluye deuda técnica y pendientes de configuración.
  - `mapa-para-socio.html` — versión simplificada para presentar, sin jerga ni detalle de implementación.
- Ambas con el mismo esqueleto visual de 3 columnas: Hecho / Falta por hacer / Se podría implementar.
- La tercera columna ("se podría implementar") con 8 ideas nuevas propuestas por Claude (no registradas en la documentación del proyecto), marcadas visualmente como propuesta a validar.

**Explícitamente fuera de esta etapa:**
- No se tocó ningún flujo de n8n ni archivo de `Archivo/`, `today's plan/`, `futuras mejoras/` — es documentación derivada, de solo lectura sobre el estado real.
- No se definió aún un mecanismo de actualización periódica del mapa (queda a criterio de Dueño pedir una actualización cuando el estado cambie).

## Decisiones (con el porqué)

### 1. Dos documentos en vez de uno
Se separó el mapa en versión técnica (para Dueño) y versión para presentar (para el socio/inversor), en lugar de un único documento con todo.

**Por qué**: el socio/inversor no tiene por qué ver correcciones técnicas pendientes (bugs, RLS, mapeos de campos, nombres de nodos/tablas); mezclarlas en un material de presentación distrae del mensaje de negocio y puede generar dudas innecesarias sobre la solidez del proyecto.

### 2. Formato tablero de 3 columnas (HTML/Artifact)
Se eligió un tablero visual tipo kanban en HTML, publicado como Artifact con link compartible, en vez de un PDF o un Markdown plano.

**Por qué**: Dueño pidió algo "visual" y sencillo de entender de un vistazo; un link de Artifact es más fácil de compartir y actualizar que un PDF, y se adapta a modo claro/oscuro automáticamente.

### 3. Contenido de la tercera columna ("se podría implementar")
Dueño pidió explícitamente que Claude propusiera ideas nuevas no registradas en la documentación (recordatorios de turno, confirmación de asistencia, encuesta de satisfacción, lista de espera, panel de métricas, seña/pago, multi-sede, multi-idioma), en vez de dejar la columna vacía o hacer una lluvia de ideas manual en el momento.

**Por qué**: acelera la entrega y le da al socio material concreto para discutir, dejando claro que son propuestas a validar y no compromisos ya asumidos.

## Próximos pasos
1. Si cambia el estado de algún flujo (por ejemplo, cuando "Consultar agenda propia" pase de "en curso" a "hecho"), actualizar ambos HTML y volver a publicar con Artifact usando el mismo `file_path` para mantener el mismo link.
2. Si se registra una decisión de diseño sobre "Derivar a humano" o "Reprogramación masiva" en `futuras mejoras/`, reflejarla en la columna "Falta por hacer" de ambos mapas.
3. Si el socio valida alguna de las ideas de la tercera columna, moverla a "Falta por hacer" y registrarla como decisión real en `futuras mejoras/` (fuera del alcance de este plan).

## Verificación
- Abrir ambos HTML y confirmar que las 3 columnas se leen bien, sin scroll horizontal roto, en modo claro y oscuro.
- Confirmar que `mapa-para-socio.html` no contiene ningún término técnico (nombres de nodos, tablas, RLS, IDs, etc.).
- Links publicados (privados por defecto, compartir desde el menú de la página cuando se necesite):
  - Técnico: https://claude.ai/code/artifact/bf04a8ba-05a1-4e08-921d-7cb1187a73dc
  - Para socio: https://claude.ai/code/artifact/812c00fa-13fc-4367-8371-c8fa40a93c80
