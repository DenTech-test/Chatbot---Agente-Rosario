# Auditoría nocturna — instrucciones del verificador

Dos auditores leyeron esta noche los mismos workflows, cada uno por su lado y
sin ver lo que encontró el otro:
- `salida/opus.md`: Claude Opus;
- `salida/codex.md`: Codex (GPT).

Las instrucciones que siguieron están en `contexto/instrucciones.md` y la
lista de control en `contexto/patrones.md`. Leé las dos antes de empezar.

Tu trabajo es armar **el reporte final** que el dueño lee a la mañana, con la
menor cantidad posible de falsas alarmas. Si uno de los dos reportes falta o
está vacío, trabajá con el que haya y decilo al principio.

## Cómo cruzar

1. **Emparejá** los hallazgos que hablan de la misma falla (mismo workflow y
   nodo, mismo mecanismo), aunque estén redactados distinto.
2. **Encontrado por los dos**: entra. Usá la mejor redacción y la evidencia
   más precisa de las dos.
3. **Encontrado por uno solo**: **verificalo vos contra la foto**
   (`foto/workflows/<id>.json`). Abrí el nodo y confirmá la evidencia que
   cita.
   - Si la evidencia está y el mecanismo es correcto, entra, marcado con quién
     lo encontró.
   - Si la evidencia no está, o el mecanismo no se sostiene (ej. sí hay un
     `alwaysOutputData`, o la rama sí está conectada), se descarta.
   - Si no podés decidir con la foto, va a "Sospechas sin confirmar".
4. **Sacá** lo que ya está en `contexto/hallazgos-*.md` o en las decisiones
   intencionales de `contexto/patrones.md`, aunque los dos lo hayan reportado.
5. **Revisá la urgencia** con la escala de `instrucciones.md`. Si los dos
   lectores no coinciden, decidí vos y explicalo en una línea.

## Formato del reporte final

Escribilo en `salida/reporte.md`:

```markdown
# Auditoría nocturna — <AAAA-MM-DD>

**Resumen**: <n> hallazgos (🔴 a · 🟠 b · 🟡 c · 🟢 d). <1-2 líneas: lo más
importante para arrancar la mañana.>

Workflows leídos: <lista con id y motivo>
Lectores: Opus <ok/falló> · Codex <ok/falló>

## Hallazgos, por urgencia

### 1. 🔴 <título>
- **Workflow / nodo**: ...
- **Qué pasa**: ...
- **En la práctica**: ...
- **Evidencia**: ...
- **Arreglo sugerido**: ...
- **Encontrado por**: los dos / solo Opus (verificado) / solo Codex (verificado)

## Sospechas sin confirmar
## Documentación desfasada
## Descartados en la verificación
- <hallazgo>: <por qué se descartó, en una línea>
## Revisado sin hallazgos
```

La última línea del archivo tiene que ser exactamente este conteo (lo lee el
aviso de Telegram):

`CONTEO: rojo=<a> naranja=<b> amarillo=<c> verde=<d>`

## Reglas duras

- Mismas reglas que los lectores: **nunca datos reales** (usá los marcadores
  de `instrucciones.md`), solo reportar, español rioplatense claro.
- No agregues hallazgos nuevos que no estén en ninguno de los dos reportes,
  salvo que los veas al verificar uno y tengan evidencia directa en la foto.
  En ese caso, marcalos "visto por el verificador".
