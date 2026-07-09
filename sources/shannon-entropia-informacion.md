src: nota de referencia (síntesis) — comprimida a stub
title: Cómo encaja Shannon / la entropía — puntero
o/: Claude Code

# Dónde encaja Shannon / la entropía — stub

Los cinco puntos de esta nota están **integrados** en el corpus; la nota quedó
redundante y se comprimió el 2026-07-03 (versión completa en el historial de git).
Dónde vive cada cosa:

- **paper, Apéndice C** — párrafo "La moneda es la información (Shannon)" + fila
  `H` del Apéndice A. Incluye el aviso **entropía ≠ complejidad**.
- **`formula-sc-transformers.md` §2b** — el puente formal y el aviso de escala:
  `𝓕 = −ln Z` vale con `T=1` y energías `Eᵢ = −αᵢ/√d`; la versión dimensional
  (`T=√d`, `Eᵢ=−αᵢ`) es `𝓕 = −√d·ln Z`. No mezclar (difieren en un factor `√d`).
- **`NUCLEO.md` §0** — incluye el vínculo `Λ` ↔ entropía: tasa de
  Kolmogorov–Sinai ≤ Σ de los `Λ` positivos (Ruelle 1978), con igualdad de Pesin
  (1977) para medidas suaves/SRB.
- **`cuadro-comparativo-teorias.md`** — fila "Teoría de la información" + §6.

**Añadido 2026-07-09 (revisión fable; promovido al paper el mismo día).** Un sexto
vínculo, que no pudo señalarse en 2026-07-03 porque el objeto con el que conecta no
existía todavía: la entropía de la conducta `H(w)` y el bivector de conflicto agregado
del Apéndice D del paper (Proposición 9, ampliada por la Proposición 14) son **dos
funcionales distintos de la misma masa fuera de blanco** `1−w_{i*}` —no la misma
cantidad, pero colapsan juntas cuando `T→0`. Ahora está en el paper como **Observación 6**
(Apéndice D.3, justo después de la Proposición 14), con la identidad exacta
`‖grado-2 agregado‖² = Σ_{i≠i*} wᵢ² = ‖w‖² − w_{i*}²` y su demostración de una línea
(Pitágoras sobre la base ortonormal de bivectores de la Proposición 9(ii)). Ver
`manuscript/paper.md` directamente; no se repite aquí.

**Identificadores (verificados):** Shannon, C. E. (1948), *Bell Syst. Tech. J.*
27:379–423, 623–656, doi:10.1002/j.1538-7305.1948.tb01338.x · Jaynes, E. T. (1957),
*Phys. Rev.* 106:620–630, doi:10.1103/PhysRev.106.620 · Friston, K. (2010),
*Nat. Rev. Neurosci.* 11:127–138, doi:10.1038/nrn2787 · Pesin, Ya. B. (1977),
*Russian Math. Surveys* 32(4):55–114 · Ruelle, D. (1978), *Bol. Soc. Bras. Mat.*
9:83–87.
