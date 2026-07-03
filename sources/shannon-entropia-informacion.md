src: nota de referencia (síntesis)
title: Cómo encaja Shannon / la entropía — los 5 puntos
o/: Claude Code

# Dónde encaja Shannon / la entropía

Los cinco puntos, **verbatim**, para referencia futura y/o para extraer al paper. Shannon no
es un agregado: es la **moneda** que ya estaba implícita en toda la capa `𝓕` (energía libre).
Notación de `NUCLEO.md`; el puente formal está en `formula-sc-transformers.md` §2b y en el
paper Apéndice C.

---

1. **La entropía de la conducta.** Los pesos `w` (softmax) son una distribución de
   probabilidad; su **entropía de Shannon** `H(w) = −Σ wᵢ ln wᵢ` mide si la conducta está
   **enfocada** (H baja, atención puntual) o **difusa** (H alta, atención repartida). La
   temperatura `√d` la regula — es exploración vs explotación. [identidad]

2. **La energía libre se descompone en entropía.** `𝓕 = ⟨E⟩ − T·H` (energía menos temperatura
   por entropía). El puente es **Jaynes 1957**: máxima entropía → distribución de Gibbs y
   función de partición. Esto convierte "softmax = Gibbs" y "`𝓕 = −ln Z`" en **identidades**,
   no analogías. ⚠ **Cuidar la escala**: `𝓕 = −ln Z` vale con `T=1` y energías escaladas
   `Eᵢ = −αᵢ/√d` (entonces `𝓕 = ⟨E⟩ − H`); la versión dimensional (`T=√d`, `Eᵢ=−αᵢ`) es
   `𝓕 = −√d·ln Z = ⟨E⟩ − √d·H`. No mezclar las dos (difieren en un factor `√d`).

3. **Minimizar el error = minimizar la sorpresa.** `−ln p(y)` es la **autoinformación/sorpresa**
   de Shannon; el principio de energía libre de Friston minimiza la sorpresa esperada = la
   entropía de los estados sensoriales. La `D_KL` de la energía libre variacional es **entropía
   relativa**; aprender (ruta de percepción) = **comprimir** el mundo (MDL).

4. **Se enlaza con H4/Lyapunov.** La tasa de entropía (Kolmogorov–Sinai) está **acotada por la
   suma de los exponentes de Lyapunov positivos** —desigualdad de **Ruelle (1978)**; con
   **igualdad** para medidas suaves/SRB, fórmula de **Pesin (1977)**—. O sea: el `Λ` de §7 **es**
   (esencialmente) una tasa de producción de entropía — Clase 3 (caos) tiene entropía positiva,
   Clases 1–2 cero. Shannon y el borde del caos son el mismo eje.

5. **El aviso clave — entropía ≠ complejidad.** La entropía **máxima** es puro ruido (Clase 3),
   la **nula** es orden congelado (Clase 1); la **complejidad combinatoria / borde del caos
   (Clase 4)** vive en entropía **intermedia**, donde la información mutua (estructura) es
   máxima. Por eso "más entropía" **no** es "más libre" — la libertad-continuación está en el
   filo, no en el caos.

---

**Ya integrado en:**
- `manuscript/paper.md` — Apéndice C (párrafo "La moneda es la información (Shannon)") + fila `H` en el Apéndice A; refs Shannon 1948 (#25), Jaynes 1957 (#26).
- `NUCLEO.md` — §0 (bullet de información/entropía, con el vínculo `Λ`↔entropía de Pesin).
- `sources/cuadro-comparativo-teorias.md` — fila "Teoría de la información" (tabla maestra) + aviso "entropía ≠ complejidad" (§6).
- `sources/bibliografia.md` — §13 (codificación predictiva, energía libre e información): Shannon, Jaynes, Friston.

**Identificadores (verificados):** Shannon, C. E. (1948), *Bell Syst. Tech. J.* 27:379–423,
623–656, doi:10.1002/j.1538-7305.1948.tb01338.x · Jaynes, E. T. (1957), *Phys. Rev.*
106:620–630, doi:10.1103/PhysRev.106.620 · Friston, K. (2010), *Nat. Rev. Neurosci.*
11:127–138, doi:10.1038/nrn2787. · Pesin, Ya. B. (1977), *Russian Math. Surveys* 32(4):55–114
· Ruelle, D. (1978), *Bol. Soc. Bras. Mat.* 9:83–87 (la tasa KS ≤ Σ de los `Λ` positivos;
igualdad de Pesin para medidas suaves/SRB).
