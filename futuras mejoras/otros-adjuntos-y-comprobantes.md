# Otros adjuntos y comprobantes de pago (idea, sin decidir)

> **Estado (2026-10-28):** ideas de Dueño, anotadas mientras se planificaba la
> rama de imágenes (`today's plan/fotos-en-recepcion.md`). Nada construido.
> Se retoma después de la salida. Mientras tanto, estos adjuntos le llegan al
> bot como una nota entre corchetes ("[mandó un PDF que el bot no puede
> leer]") y el bot contesta o deriva: nunca quedan sin respuesta.

## 1. Que el bot entienda más tipos de adjuntos

Pedido de Dueño: "que le dé más vida", que el bot pueda leer un documento,
una foto o un video, como lo haría una persona.

| Adjunto | Idea | Ojo |
|---|---|---|
| PDF (órdenes, estudios, presupuestos) | Sacar el texto del PDF (nodo `Extract from File`) y pasarlo como la descripción de las fotos | Muchos PDF vienen escaneados (son una imagen adentro): para esos hace falta pasar cada página por el análisis de imagen |
| Video | Analizarlo o, más simple, derivarlo a un dentista (Dueño: "si es muy particular, derivarlo") | Analizar video es más caro y lento que una foto |
| Ubicación | Leer la dirección o las coordenadas y usarlas (por ejemplo, "¿cómo llego?") | Chatwoot la manda como adjunto de tipo `location` |
| Audios que OpenAI no transcribe (`aac`, `amr`) | Convertirlos antes de transcribir | Hoy llega la nota "[mandó un audio que no se pudo escuchar]" |

## 2. Comprobantes de pago confirmados por el sistema

Visión de Dueño: el sistema existe para sacarle trabajo al dentista, que
solo tiene que atender. Entonces el sistema debería **leer el comprobante y
confirmar el pago solo**, sin el dentista. Si el dentista quiere, después
revisa lo que quedó confirmado.

Hoy (desde la rama de imágenes) el bot lee el comprobante pero **no lo da por
confirmado**: agradece y dice que la clínica lo revisa.

Qué haría falta pensar al retomarlo:
- Contra qué se confirma: el monto esperado (precio del tratamiento o del
  turno), la cuenta de destino de la clínica y la fecha.
- Dónde queda registrado (encaja con los cobros del panel web,
  `futuras mejoras/panel-central.md`).
- Cómo revisa el dentista lo confirmado (una lista del día o de la semana).
- Qué pasa si no coincide (deriva a una persona).
- Riesgo: comprobantes falsos o editados. Una captura no prueba que la plata
  entró; la confirmación fuerte necesita el extracto del banco o la
  integración con la plataforma de cobro.
