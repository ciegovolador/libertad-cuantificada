# Plan de corrección — ordenado por riesgo ascendente

Los cambios más seguros (cosméticos, reversibles) primero; los más profundos (re-encuadre del resultado central) al final.

---

## Tramo 1 — Riesgo muy bajo (cosmético, no altera claims)

### 1.1 Eliminar footnote Odrzywołek
**Dónde:** Apéndice C L1517-1522, ref 80.
**Riesgo:** Ninguno. El paper admite que no sirve.
**Fix:** Borrar el footnote y la ref. El caso $N=2$ del denoiser de difusión ya está cubierto por la cita a Efron (2011) y Ramsauer et al. (2020).

### 1.2 Des-recudrar "Ancla intuitiva"
**Dónde:** L115, L220, L331, L478.
**Riesgo:** Mínimo. Sólo cambio de formato.
**Fix:** Cada bloque "> **Ancla intuitiva.**" → párrafo normal de 2-3 líneas sin recuadro. El contenido se preserva.

### 1.3 Suavizar "Advertencia epistémica" en §6.1
**Dónde:** L1227-1234.
**Riesgo:** Bajo. No cambia resultados, sólo tono.
**Fix:** Reemplazar "no hay teoremas profundos nuevos" por "La contribución principal es el Teorema 1 y el marco operativo. Los demás resultados son elementales pero necesarios para el ensamblaje."

### 1.4 Evaluar referencias tangenciales
**Dónde:** ref 42 (Gürcan), ref 82 (Orban).
**Riesgo:** Bajo. No afectan ningún argumento.
**Fix:** Si no hay un uso concreto en el texto, eliminar. Si hay uno (p. ej. "social digital twin" en el preámbulo de Lewin), acotar a una línea con nota de contexto.

### 1.5 Mejorar tabla Coq (§6.4)
**Dónde:** L1332-1354.
**Riesgo:** Bajo. No cambia resultados, sólo su presentación.
**Fix:** Agregar columna "Relevancia" (central/auxiliar). Los ∅ en resultados auxiliares no son problema; el ∅ en Teorema 1 (sólo 2x2) debe ir con nota: "la verificación del caso general está abierta."

---

## Tramo 2 — Riesgo medio (cambia estructura, no claims centrales)

### 2.1 Podar Apéndice H (14 → 3-4 entradas)
**Dónde:** Apéndice H L2101-2438.
**Riesgo:** Medio. Implica reescribir secciones, pero no afecta el cuerpo.
**Fix:**
- Eliminar H.8 (complejidad combinatoria), H.9 (Levenshtein/Johari), H.10 (Kalman), H.11 (epidemiología), H.13 (DPO), H.14 (Wolfram blog).
- Mantener solo H.1 (Balduzzi → SGA), H.3 (dinámica adaptativa), H.4 (LOLA), H.7 (Lotka-Volterra / ley de escala).
- Mover cada una a §6.2 (Trabajo relacionado) como párrafo de 2-3 líneas.

### 2.2 Acortar mención del Apéndice L en el Resumen
**Dónde:** L64-73 del Resumen y §6.1 ítem 6.
**Riesgo:** Bajo-medio. El Resumen promete mucho para algo que el paper admite como innecesario.
**Fix:** Reducir la mención a "Un apéndice generaliza la valencia a un multivector de Clifford y muestra la identidad entre el bivector de conflicto y la parte antisimétrica del Jacobiano del juego, con el criterio exacto a $m=2$ y la refutación de que la norma sola decida a $m\ge3$." (3 líneas en vez de 10).

### 2.3 Eliminar Apéndice M o reducirlo a subsección de L
**Dónde:** Apéndice M L3011-3180.
**Riesgo:** Medio. Implica recortar ~170 líneas. No afecta ningún resultado del cuerpo.
**Fix:** Opción recomendada: eliminar el apéndice completo. Opción conservadora: mover Observaciones 4-5 y Corolario 3 a una nueva subsección L.4 (~50 líneas vs 170 originales).

### 2.4 Degradar blogs a "ilustración anecdótica"
**Dónde:** H.12 (Weco 2026), H.14 (Wolfram 2026).
**Riesgo:** Bajo-medio. Cambia cómo se leen las citas pero no afecta resultados.
**Fix:** Si H se poda (2.1), estos van con H. Si H sobrevive: cambiar "reporta" por "ilustra" y agregar "(blog post, no revisado por pares)" en la primera mención y en la ref.

---

## Tramo 3 — Riesgo alto (re-encuadre del resultado central)

### 3.1 Separar EDO lenta del iterado real
**Dónde:** §4.5.2 L610-633, §4.5.11 L989-998, §7.
**Riesgo:** Alto. Cambia el alcance de lo que el paper afirma haber demostrado.
**Fix:**
- Enunciar el Teorema 1 como resultado **sobre la EDO límite**, no sobre el iterado.
- En el Resumen: "se demuestra el criterio local exacto para la EDO límite" (no "para el juego lento").
- En §7: agregar párrafo "La convergencia del iterado con pasos constantes sigue abierta (§5 ítem 1a)."
- En §4.5.11: alinear el lenguaje con esta distinción en vez de presentarlo como advertencia tardía.

### 3.2 Reencuadrar el Teorema 1 como condicional (no aplica a softmax)
**Dónde:** §4.5 completo, especialmente L940-965 y L978-985.
**Riesgo:** Alto. Es la cirugía mayor del paper.
**Fix:**
- Invertir el orden de §4.5: abrir con "El resultado es condicional a H1-H4. La instancia LQ las cumple; la instancia softmax no (§4.5.10)."
- El caso LQ (Proposición 8) pasa a ser la instancia **verificada** del teorema, no un "ejemplo trabajado."
- El softmax pasa a ser **problema abierto**, no motivación.
- La Observación 9 (H1 falsa en $N=2$) debe preceder al Teorema 1 y enmarcarlo.
- Si se quiere mantener el softmax como motivación del paper, debe ser en la Introducción, no en §4.5.

### 3.3 Reordenar §4.5: LQ primero, softmax después
**Dónde:** §4.5 entero (L480-L1006).
**Riesgo:** Alto. Es reestructurar la sección central del paper.
**Fix:**
```
4.5 El juego lento de las reglas
  4.5.1 Advertencia: todo resultado aquí es condicional a H1-H4
  4.5.2 El sistema a dos escalas (Definición 7)
  4.5.3 Reducción a EDO lenta (Hecho 5, importado)
  4.5.4 Estacionariedad y Nash miope (Proposición 6)
  4.5.5 Caso LQ resuelto: instancia verificada (Proposición 8, Corolario 5)
  4.5.6 El teorema de estabilidad local: Teorema 1
  4.5.7 Cooperativo/adversarial: J = S_J + A (Proposición 7)
  4.5.8 La Reina Roja de reglas: Definición 9
  4.5.9 Caso linealizado: atención lineal (régimen cerrado)
  4.5.10 Softmax: hipótesis no verificadas y contraejemplo N=2
  4.5.11 Pasos constantes: problema abierto
  4.5.12 Resumen: qué prueba esta sección y qué no
```

---

## Resumen de esfuerzo

| Tramo | Riesgo | Items | Esfuerzo estimado |
|-------|--------|-------|-------------------|
| 1 | Muy bajo | 5 | ~30 min |
| 2 | Medio | 4 | ~2 hr |
| 3 | Alto | 3 | ~4 hr |
| **Total** | | **12** | **~6.5 hr** |

Si sólo hay tiempo para un tramo: hacer el **Tramo 1** (limpia ruido, riesgo cero).  
Si hay tiempo para dos: **Tramos 1+3** (lo cosmético + lo estructural, saltear el podado de apéndices que es trabajo mecánico).
