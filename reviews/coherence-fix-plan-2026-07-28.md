# Plan de acción: hallazgos de la coherence review — 2026-07-28

Prioridades: **Critical** > High > Medium > Low. Cada ítem con archivos afectados,
acción concreta y dependencias.

**Estatus verificado (2026-07-28, sesión de Claude Code, contra `manuscript/paper.md`
real, no contra el resumen de este plan):** ver `/home/m/.claude/plans/science-splendid-avalanche.md`
para el detalle de la verificación. Resumen:
- **(H1)**: verificado real, redactado, **retenido a pedido del usuario** —quiere
  arreglar la causa raíz de (H1), no sólo agregar un aviso de alcance—. No aplicado.
- **B, A, F, I, D, G**: verificados reales (algunos más acotados de lo que este plan
  decía) y **aplicados** a `manuscript/paper.md`.
- **C, E, K: ya estaban resueltos** antes de esta review — el `paper.md` ya tenía el
  contenido que estos tres ítems pedían agregar (C: nota "dos Reina Roja" ya tiene el
  patrón de escala compartida; E: §5 y H.2 ya integran NFL/Wolpert-Macready 2005; K:
  los 4 sub-ítems ya están en H.1/H.5/H.7/Corolario-5-main-text). Esta review no los
  detectó — probablemente generada contra un estado anterior del paper. **No re-hacer
  estos tres si se corre otra ronda de review.**
- **H: el mecanismo propuesto es técnicamente incorrecto.** Proposición 8 tiene **una**
  capa rápida compartida con **un** $a_0$ y **un** $c_0$ (no un par por jugador) — no
  hay "frecuencia de P" vs. "frecuencia de E" de la que tomar un batido. **No aplicar
  esta redacción específica.** El hilo correcto de disonancia (requiere $m_P,m_E\ge2$
  en espacio de **reglas**, no constantes de capa rápida distintas) ya vive, con mucho
  más cuidado, en `sources/disonancia-reglas.md §6–7`.
- **J**: no es una verificación de paper — se creó `tests/test_paper_lab_consistency.md`
  como el checklist comentado que este ítem pedía.

---

## CRITICAL

### (H1) Teorema 1 aplica a sistema distinto de Definición 1

**Archivos:** `manuscript/paper.md` (§4.5, §4.5.10, Obs. 9, Ap. G.17),
`sources/h1-exact-criterion-n2-attention.md`

**Diagnóstico:** Recursión aditiva real de Def. 1 con λ′=0 NO satisface (H1)
en único caso cerrado (Obs. 9). Teorema 1 vale para dinámicas relajadas
(§4.5.7, §4.5.7bis). El paper lo dice, pero disperso.

**Acción:**
1. Abrir §4.5 con declaración explícita: "La recursión aditiva de Definición 1
   con λ′=0 no satisface (H1) en el único caso resuelto (Obs. 9). Los resultados
   de esta sección aplican a las dinámicas relajadas de §4.5.7 y §4.5.7bis.
   El caso λ′=0 sigue abierto (§4.5.10)."
2. Revisar Resumen e introducción de §4.5 para que no digan "Teorema 1 es el
   resultado central" sin esa salvedad al lado.
3. Verificar que el Aviso crítico antes de Lema 2 ya lo dice; ponerlo también
   al inicio de §4.5.

**Estimado:** 30 min edición, 0 nuevas matemáticas.
**Depende de:** nada.

---

## HIGH

### B. Promover "caos imposible a m=2 → riqueza requiere m≥3"

**Archivos:** `manuscript/paper.md` (fin de §4.5 o nuevo §5 item),
`sources/juego-lento-literatura-externa.md` §6,
`NUCLEO.md` §8 (ya lo menciona), `MAPA_CONCEPTUAL.md` (Prop.15→Prop.16 edge)

**Acción:**
1. Añadir párrafo al final de §4.5 (o en §5): "Prop. 15 muestra que a m=2 el
   caos acotado es imposible para el juego lento — Poincaré–Bendixson.
   Cualitativamente, la riqueza de la libertad-de-continuación (Clase 4,
   cómputo universal) exige m≥3. Este es el análogo del teorema de Theocharis
   (1960) para Cournot con m≥3."
2. Actualizar `NUCLEO.md` §8 para que referencie el paper, no solo sources/.
3. Verificar que la arista Prop.15→Prop.16 en MAPA_CONCEPTUAL.md captura esto.

**Estimado:** 1h (media hora de escritura, media de verificar consistencia).
**Depende de:** nada.

### F. Sintetizar el diagnóstico de vitalidad (H(w), |{V_i}|)

**Archivos:** `manuscript/paper.md` (nuevo §2.4 o integrado en §2.3),
`manuscript/paper.md` Ap. C y Ap. D (ya existe el material),
`artifacts/web/campo-lab.html` (podría mostrar el diagnóstico)

**Acción:**
1. Definir formalmente: "El par (H(w), d := |{V_i distintos}|) es un diagnóstico
   de vitalidad: (0,1) = muerte (</s>), (0,>1) = vivo-pero-enfocado,
   (>0,>1) = exploratorio, (>0,1) = imposible bajo Def. 1."
2. Colocar en §2 como observación o proposición nueva, citando Obs. 8 y Ap. C.
3. Opcional: añadir readout en campo-lab.html.

**Estimado:** 1-2h (30 min escribir, 1h si se agrega al lab).
**Depende de:** nada.

---

## MEDIUM

### A. Caracterizar la superficie de trade-off (1-γ, |λ|)

**Archivos:** `manuscript/paper.md` (nuevo §4.6 o añadido a §4.4),
`sources/cuatro-casos-libertad-0-1.md`

**Acción:**
1. Añadir subsección en §4: "¿Cuál es la región factible de (1-γ, |λ|)?"
2. Graficar conceptualmente los extremos: γ=0 ↔ |λ|=0, γ=1 ↔ |λ|=1, etc.
3. Pregunta abierta: ¿la frontera es convexa? ¿existe un óptimo de Pareto?

**Estimado:** 1h (dibujar, escribir, verificar contra fuentes).
**Depende de:** nada — es un §5 item si no hay teorema.

### C. Formalizar el patrón de lifting de escala de las dos Reina Roja

**Archivos:** `manuscript/paper.md` (§4.5.5, Prop. 18),
`sources/juego-lento-literatura-externa.md` §4

**Acción:**
1. Añadir una observación o remark: "RR1 y RR2 son formalmente independientes
   (Prop. 18) pero estructuralmente análogas: ambas son bifurcaciones del mismo
   tipo (cruce de un umbral en 1/0) en dos escalas del mismo formalismo S/C."
2. Opcional: proponer una notación unificada (ej. `θ₁` para γ, `θ₂` para min Re λ).

**Estimado:** 30 min.
**Depende de:** B (por coherencia narrativa).

### E. Integrar NFL en la narrativa principal

**Archivos:** `manuscript/paper.md` (§1 o §5),
`sources/no-free-lunch.md`

**Acción:**
1. Agregar una oración en §1 o §5: "NFL (Wolpert–Macready 1997) dice que ninguna
   S domina en promedio sobre todo E. Nuestro marco muestra que en un juego
   acoplado específico, γ/|λ| determina quién gana — un almuerzo gratis
   coevolutivo (Wolpert–Macready 2005)."

**Estimado:** 15 min.
**Depende de:** nada.

### G. Añadir protocolo de medición para |λ|

**Archivos:** `manuscript/paper.md` (§4.3 o §4.4),
`manuscript/paper.md` Ap. C (fluctuation-dissipation)

**Acción:**
1. Añadir: "A diferencia de γ (Prop. 2), no hay un protocolo de sondeo simple
   para |λ| — medirlo exige perturbar p y observar E(p), que requiere acceso
   al operador E completo."
2. O si existe: proponerlo como trabajo futuro.

**Estimado:** 15 min.
**Depende de:** A (por cercanía conceptual).

### I. Separar los tres límites a la predicción

**Archivos:** `manuscript/paper.md` (nuevo §5 item o Ap.),
`NUCLEO.md` §8 (ya menciona los dos anclas), `sources/godel-lagrange-wittgenstein.md`

**Acción:**
1. Añadir una tabla o subsección distinguiendo:
   - Indecidibilidad (Culik–Yu): no hay algoritmo para toda regla
   - No-identificabilidad (Obs. 2): a v fijo no se ve γ
   - Irreducibilidad computacional (Wolfram): no hay shortcut para x_{t+1}
2. Mostrar sus diferentes remedios: sondeo, ejecución, aceptación.

**Estimado:** 45 min.
**Depende de:** nada.

### K. Promover resultados de NUCLEO §12 al paper

**Archivos:** `manuscript/paper.md` (Ap. H o §5),
`sources/juego-lento-literatura-externa.md`, `NUCLEO.md` §12

**Acción:**
1. Mover las conexiones probadas (Balduzzi SGA, ecological reactivity,
   Dirac-GAN, Cor. 5 scaling law) al paper con cita explícita.
2. Las no probadas (entropía intermedia, dos Rojas con firma opuesta,
   escalera de memoria como 1-γ sobre C) dejarlas como §5 ítems nuevos.

**Estimado:** 1h.
**Depende de:** C (las dos Rojas), B (escalera de memoria).

---

## LOW

### D. Distinguir las dos álgebras de Clifford

**Archivos:** `manuscript/paper.md` Ap. L y Ap. M

**Acción:** Añadir remark: "B_A vive en Λ²(Θ), α_mv en Λ²(ℝᵈ) — espacios
distintos. Obs. 5 no es un fracaso, es una consecuencia necesaria de esta
diferencia."

**Estimado:** 10 min.

### H. Usar maquinaria existente para disonancia de reglas

**⚠ NO APLICAR TAL COMO ESTÁ ESCRITO (verificado 2026-07-28).** Proposición 8 tiene una
sola capa rápida compartida, $x_P^{t+1}=a_0x_E^t+\theta_P$, $x_E^{t+1}=c_0x_P^t+\theta_E$
— un único $a_0$ y un único $c_0$, no "un par $(a_0,c_0)$ por jugador". No existe
"frecuencia de P" vs. "frecuencia de E" de la capa rápida entre las que tomar un
batido. Ver `sources/disonancia-reglas.md §6–7` para el hilo correcto (requiere
generalizar a $m_P,m_E\ge2$ en **espacio de reglas**, no constantes de capa rápida
distintas).

**Archivos:** `manuscript/paper.md` §5 item 6,
`sources/disonancia-reglas.md`

**Acción (superada por lo de arriba):** ~~Añadir: "En el caso LQ (Prop. 8), la capa
rápida tiene autofrecuencias ±√(a₀c₀). Dos jugadores con (a₀,c₀) distintos dan una
frecuencia de batido |ω_P − ω_E| — la medida natural de disonancia."~~

**Estimado:** 15 min.

### J. Añadir verificación cruzada paper↔lab

**Archivos:** `tests/` (nuevo archivo),
`analysis/build_*_lab.py`, `manuscript/paper.md`

**Acción:** Crear `tests/test_paper_lab_consistency.md` con lista comentada:
- campo-lab → Def. 1, Obs. 1
- reglas-lab → Def. 3, 4, Prop. 2
- continuacion-lab → Def. 5, Prop. 3, 4
- ac-lab → Prop. 5, Ap. F
- meta-lab → Definiciones 6-9
- etc.

**Estimado:** 30 min.
**Depende de:** B, F (para que no quede desactualizado al moverse esos ítems).

---

## Orden de ejecución sugerido

```
Semana 1: (H1) + B + F    (critical + 2 high — cierran los riesgos mayores)
Semana 2: I + K + A       (claridad conceptual + promover resultados)
Semana 3: C + E + G       (conexiones medias)
Semana 4: D + H + J       (bajo esfuerzo, cierre fino)
```

Cada ítem es independiente (salvo C y K que dependen de B). Se pueden
paralelizar en agentes separados.