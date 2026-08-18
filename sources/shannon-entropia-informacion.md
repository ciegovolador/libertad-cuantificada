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
del Apéndice L del paper (Proposición 9, ampliada por la Proposición 14) son **dos
funcionales distintos de la misma masa fuera de blanco** `1−w_{i*}` —no la misma
cantidad, pero colapsan juntas cuando `T→0`. Ahora está en el paper como **Observación 6**
(Apéndice L.3, justo después de la Proposición 14), con la identidad exacta
`‖grado-2 agregado‖² = Σ_{i≠i*} wᵢ² = ‖w‖² − w_{i*}²` y su demostración de una línea
(Pitágoras sobre la base ortonormal de bivectores de la Proposición 9(ii)). Ver
`manuscript/paper.md` directamente; no se repite aquí.

**Añadido 2026-07-10.** Un séptimo vínculo, todavía no incorporado al paper: el corpus
repite —Clase 4 (entropía intermedia = información mutua máxima),
`complejidad-combinatoria.md §5`, y el aviso "entropía ≠ complejidad"— que la riqueza
vive en entropía **intermedia**, ni orden congelado ni ruido. Pero nunca aplica esa
moraleja al parámetro que controla la entropía de la conducta directamente: la
**temperatura del *softmax* `T=√d`**. Si `H(w)→0` (`T→0`) es "conducta máximamente
enfocada" pero también rincón frío/AC duro/"certeza" (y en un extremo, `𝔈=0`,
`complejidad-combinatoria.md §4c`), y `H(w)` máxima es ruido difuso, entonces por la
propia lógica del proyecto **debe existir un `T` (y por tanto un `d`) de borde del caos
donde la conducta es más rica** — cosa que el paper sólo enuncia para `Λ`, nunca para
`T`. Tercer orden: es una predicción sobre la **dimensión de cabeza `d`** de un
transformer real, y hay literatura empírica que la toca de frente: el *attention entropy
collapse* (Zhai, Likhomanenko, Littwin, Busbridge, Ramapuram, Zhang, Gu y Susskind, 2023,
"Stabilizing Transformer Training by Preventing Attention Entropy Collapse", `σReparam`,
ICML, PMLR 202, arXiv:2303.06296) muestra que cuando `H(w)→0` el entrenamiento **se
desestabiliza** — evidencia independiente de que el filo del *softmax* es real y no sólo
metáfora, para un modelo que efectivamente aprende (a diferencia del rincón frío
congelado que el paper usa como límite). Comparar con la lectura "AC duro = sombra
congelada del flujo blando" (`regla-forma-el-puente-ca.md §5`): la sombra congelada es,
empíricamente, donde el aprendizaje se rompe. Acción: confrontar la fila `H(w)` del
Apéndice C con Zhai et al. 2023 como el análogo empírico del borde del caos en la capa
rápida; nombrar el patrón "entropía intermedia óptima" como recurrente (tres instancias)
en vez de sólo mencionarlo en Clase 4.

Para fijar el aparato de entropía/información mutua/capacidad de canal disperso entre
Shannon 1948, Jaynes 1957 y la cota de empoderamiento de Klyubin–Polani–Nehaniv 2005, la
referencia pedagógica más nítida y reciente es Pinkard, H. y Waller, L. (2022), *A
visual introduction to information theory*, arXiv:2206.07867: deriva entropía,
información mutua y capacidad de canal desde la probabilidad básica con intuición
visual, sin requisitos previos.

**Identificadores (verificados):** Shannon, C. E. (1948), *Bell Syst. Tech. J.*
27:379–423, 623–656, doi:10.1002/j.1538-7305.1948.tb01338.x · Jaynes, E. T. (1957),
*Phys. Rev.* 106:620–630, doi:10.1103/PhysRev.106.620 · Friston, K. (2010),
*Nat. Rev. Neurosci.* 11:127–138, doi:10.1038/nrn2787 · Pesin, Ya. B. (1977),
*Russian Math. Surveys* 32(4):55–114 · Ruelle, D. (1978), *Bol. Soc. Bras. Mat.*
9:83–87 · Zhai et al. (2023), arXiv:2303.06296 · Pinkard y Waller (2022),
arXiv:2206.07867.
