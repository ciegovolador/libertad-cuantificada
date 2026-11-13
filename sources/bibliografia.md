src: bibliografía verificada (Crossref + búsqueda web)
title: Bibliografía del proyecto libertad — identificadores reales
o/: Claude Code
verificado: 2026-07-02 (§1–§13) · 2026-07-05 (§14–§19 y Sipper 1997)

# Bibliografía

Archivo **intermedio** y vivo. Identificadores verificados contra la web en la
fecha de arriba. Convención del repo: se citan identificadores reales (DOI, ISBN,
JSTOR), nunca valores de memoria. Al agregar una entrada, verificá su id y anotá
qué aporta.

- `[P]` = fuente primaria del argumento (citada en el paper).
- `[bg]` = trasfondo; puede estar citada puntualmente en el paper — la lista canónica de
  citas es la sección Referencias de `manuscript/paper.md`.
- `[impl]` = referencia de implementación (cómo funciona esto en la práctica).
- `[ref]` = marco o herramienta para estudiar/cuantificar (complejidad, redes).
- Entradas sin DOI confirmado quedan marcadas `(sin DOI confirmado)`.

---

## 1. Teoría de campo (Lewin)

### `[P]` Lewin 1936 — Principles of Topological Psychology
- Lewin, K. (1936). *Principles of Topological Psychology*. Nueva York: McGraw-Hill. doi:10.1037/10019-000
- id: doi:10.1037/10019-000
- aporta: el espacio vital y su topología; la persona-en-entorno como campo.

### `[P]` Lewin 1943 — Defining the "field at a given time"
- Lewin, K. (1943). Defining the "field at a given time". *Psychological Review*, 50(3), 292–310. doi:10.1037/h0062738
- Lewin, K. (1947). Frontiers in group dynamics: concept, method and reality in social science; social equilibria and social change. *Human Relations*, 1(1), 5–41. doi:10.1177/001872674700100103
- id: doi:10.1037/h0062738
- aporta: el **principio de contemporaneidad** (solo el campo presente determina la conducta presente).

### Lewin 1951 — Field Theory in Social Science
- Lewin, K. (1951). *Field Theory in Social Science: Selected Theoretical Papers* (D. Cartwright, ed.). Nueva York: Harper.
- id: (libro; sin DOI) — colección canónica; ver ediciones Harper & Brothers / Harper & Row.
- aporta: valencia, tensión, locomoción, cuasi-equilibrio y el ciclo *unfreeze→move→refreeze*.

## 2. Persecución-evasión y juegos diferenciales

### `[P]` Isaacs 1965 — Differential Games
- Isaacs, R. (1965). *Differential Games: A Mathematical Theory with Applications to Warfare and Pursuit, Control and Optimization*. Nueva York: Wiley.
- id: ISBN 0-471-42860-4
- aporta: la captura como juego; clasificación de blancos alcanzables (condición de alcanzabilidad).

### `[bg]` Littlewood 1953/1986 — el "león y el hombre" (Besicovitch)
- Littlewood, J. E. (1953). *A Mathematician's Miscellany*. Londres: Methuen. Rev. y ampl.: *Littlewood's Miscellany* (B. Bollobás, ed.), Cambridge University Press, 1986.
- id: ISBN 0-521-33702-X (ed. 1986)
- aporta: la persecución a **igual velocidad** de Besicovitch (el perseguidor se acerca infinitamente pero no captura) = la frontera γ = 1.

## 3. Umbrales de acoplamiento (acción-reacción)

### `[P]` Richardson 1960 — Arms and Insecurity
- Richardson, L. F. (1960). *Arms and Insecurity* (N. Rashevsky y E. Trucco, eds.). Pittsburgh: Boxwood Press.
- id: (libro; sin DOI)
- aporta: EDO acopladas de carrera armamentista; convergencia vs. explosión según los coeficientes = el umbral de acoplamiento en versión bilateral.
- notación: ⚠ nuestro `γ` (acoplamiento) ≡ sus **coeficientes de reacción `k, l`**; la `β` (y `α`) de Richardson son coeficientes de **fatiga**. Ver § Concordancia.

### `[P]` Kaldor 1934 — Determinateness of equilibrium
- Kaldor, N. (1934). A classificatory note on the determinateness of equilibrium. *The Review of Economic Studies*, 1(2), 122–136.
- id: doi:10.2307/2967618
- aporta: teorema de la telaraña (cobweb) — el análogo económico limpio de la tricotomía (pendiente demanda vs. oferta).

### `[P]` Van Valen 1973 — A new evolutionary law
- Van Valen, L. (1973). A new evolutionary law. *Evolutionary Theory*, 1, 1–30.
- id: (revista sin DOI) · mn.uio.no/cees/english/services/van-valen/evolutionary-theory/volume-1/vol-1-no-1-pages-1-30-l-van-valen-a-new-evolutionary-law.pdf
- aporta: hipótesis de la **Reina Roja** — coevolución que exige "correr para quedarse en el mismo lugar" (γ ≥ 1).

### `[P]` Dawkins & Krebs 1979 — Arms races between and within species
- Dawkins, R. y Krebs, J. R. (1979). Arms races between and within species. *Proceedings of the Royal Society B*, 205(1161), 489–511.
- id: doi:10.1098/rspb.1979.0081
- aporta: escalada recíproca inestable; la lectura biológica del mundo γ ≥ 1.

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Nyquist 1932 — Regeneration theory
- Nyquist, H. (1932). Regeneration theory. *Bell System Technical Journal*, 11(1), 126–147.
- id: doi:10.1002/j.1538-7305.1932.tb02344.x
- aporta: el punto de ganancia-de-lazo unitaria; el cruce $|\lambda|=1$ de la rama $\gamma\ge0$ es ese punto.

### `[P]` Black 1934 — Stabilized feed-back amplifiers
- Black, H. S. (1934). Stabilized feed-back amplifiers. *Bell System Technical Journal*, 13(1), 1–18.
- id: doi:10.1002/j.1538-7305.1934.tb00652.x
- aporta: realimentación negativa como estabilizador (precedente del umbral de lazo). ⚠ en la lista de Referencias pero sin cita en el cuerpo del paper.

### `[P]` MacFarlane y Postlethwaite 1977 — Nyquist generalizado
- MacFarlane, A. G. J. y Postlethwaite, I. (1977). The generalized Nyquist stability criterion and multivariable root loci. *International Journal of Control*, 25(1), 81–127.
- id: doi:10.1080/00207177708922217
- aporta: criterio de Nyquist multivariable (radio espectral del lazo). ⚠ en la lista de Referencias pero sin cita en el cuerpo del paper.

### `[P]` Diekmann, Heesterbeek y Metz 1990 — R0 como radio espectral
- Diekmann, O., Heesterbeek, J. A. P. y Metz, J. A. J. (1990). On the definition and the computation of the basic reproduction ratio $R_0$ in models for infectious diseases in heterogeneous populations. *Journal of Mathematical Biology*, 28(4), 365–382.
- id: doi:10.1007/BF00178324
- aporta: precedente epidemiológico del umbral $\rho=1$: $R_0$ es el radio espectral de la matriz de próxima generación.

### `[P]` Diekmann, Heesterbeek y Roberts 2010 — matrices de próxima generación
- Diekmann, O., Heesterbeek, J. A. P. y Roberts, M. G. (2010). The construction of next-generation matrices for compartmental epidemic models. *Journal of the Royal Society Interface*, 7(47), 873–885.
- id: doi:10.1098/rsif.2009.0386
- aporta: construcción práctica de la matriz cuyo radio espectral decide el umbral (mismo papel que $\rho(D_xF)$).

### `[P]` Rosen 1965 — Equilibrio en juegos cóncavos de N personas
- Rosen, J. B. (1965). Existence and uniqueness of equilibrium points for concave N-person games. *Econometrica*, 33(3), 520–534.
- id: doi:10.2307/1911749
- aporta: convexidad diagonal estricta ⇒ equilibrio único y globalmente estable; la atención de suma cero converge por monotonía.

### `[P]` Fruchart, Hanai, Littlewood y Vitelli 2021 — Transiciones de fase no recíprocas
- Fruchart, M., Hanai, R., Littlewood, P. B. y Vitelli, V. (2021). Non-reciprocal phase transitions. *Nature*, 592, 363–369.
- id: doi:10.1038/s41586-021-03375-9
- aporta: lo no recíproco convierte orden estático en fases dependientes del tiempo; el espectro complejo de (v) es su germen.

## 4. Estimación en lazo cerrado y control dual

### `[P]` Wald 1945 — Sequential tests of statistical hypotheses
- Wald, A. (1945). Sequential tests of statistical hypotheses. *Annals of Mathematical Statistics*, 16(2), 117–186.
- id: doi:10.1214/aoms/1177731118
- aporta: el **SPRT** — decidir γ vs un umbral con ruido, perturbando hasta cruzar el umbral de confianza.
- notación: ⚠ el paper testea $H_0:\gamma=\gamma_0$ vs $H_1:\gamma=\gamma_1$ (hipótesis **simples**, zona de indiferencia) — la forma compuesta $H_0:\gamma\ge1$ vs $H_1:\gamma<1$ no hereda automáticamente la optimalidad de Wald–Wolfowitz 1948 sin esa zona declarada (verificado 2026-07-07).

### `[P]` Wald & Wolfowitz 1948 — Optimum character of the SPRT
- Wald, A. y Wolfowitz, J. (1948). Optimum character of the sequential probability ratio test. *Annals of Mathematical Statistics*, 19(3), 326–339.
- id: doi:10.1214/aoms/1177730197
- aporta: **el teorema de optimalidad** del SPRT — entre las pruebas (secuenciales o de tamaño fijo) con las mismas tasas de error $\alpha,\beta$ para dos hipótesis **simples**, el SPRT minimiza el número esperado de observaciones bajo ambas hipótesis. Es la referencia que sostiene "minimiza el número esperado de sondeos" en el paper §3.2 — Wald 1945 solo introduce el test, no prueba su optimalidad.

### `[P]` Feldbaum 1960–1961 — Theory of dual control
- Feldbaum, A. A. (1960–1961). Theory of dual control, I–IV. *Automation and Remote Control (Avtomatika i Telemekhanika)*, vols. 21–22.
- id: (serie de 4 partes; sin DOI unificado) · Math-Net.Ru: at12624, at12665, at12149, at12179
- aporta: **control dual** — la tensión sondear-vs-actuar; el costo de saber (medir γ gasta progreso).

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Bresnahan 1981 — Variación conjetural consistente
- Bresnahan, T. F. (1981). Duopoly models with consistent conjectures. *American Economic Review*, 71(5), 934–945.
- id: (sin DOI) RePEc:aea:aecrev:v:71:y:1981:i:5:p:934-45 · JSTOR SICI 0002-8282(198112)71:5<934:DMWCC>2.0.CO;2-E
- aporta: la variación conjetural cuando coincide con la reacción efectiva = $\gamma$, la reacción del entorno al esfuerzo propio.

### `[P]` Bresnahan 1982 — El concepto de solución es identificable
- Bresnahan, T. F. (1982). The oligopoly solution concept is identified. *Economics Letters*, 10(1–2), 87–92.
- id: doi:10.1016/0165-1765(82)90121-5
- aporta: el concepto de solución de un oligopolio sólo se identifica con cambios de demanda que la rotan (protocolo de dos niveles de esfuerzo).

### `[P]` Lau 1982 — Identificar el grado de competencia
- Lau, L. J. (1982). On identifying the degree of competitiveness from industry price and output data. *Economics Letters*, 10(1–2), 93–99.
- id: doi:10.1016/0165-1765(82)90122-7
- aporta: misma condición de identificación que Bresnahan 1982, de forma independiente.

### `[P]` Forssell y Ljung 1999 — Identificación en lazo cerrado
- Forssell, U. y Ljung, L. (1999). Closed-loop identification revisited. *Automatica*, 35(7), 1215–1241.
- id: doi:10.1016/S0005-1098(99)00022-9
- aporta: un lazo cerrado sin excitación externa no revela su planta = $\gamma$ no identificable a esfuerzo constante.

### `[P]` Kiefer y Wolfowitz 1952 — Aproximación estocástica por diferencias finitas
- Kiefer, J. y Wolfowitz, J. (1952). Stochastic estimation of the maximum of a regression function. *Annals of Mathematical Statistics*, 23(3), 462–466.
- id: doi:10.1214/aoms/1177729392
- aporta: encontrar la pendiente sondeando, la idea detrás de medir $\gamma$ por perturbación.

### `[P]` Krstić y Wang 2000 — Control por búsqueda de extremos
- Krstić, M. y Wang, H.-H. (2000). Stability of extremum seeking feedback for general nonlinear dynamic systems. *Automatica*, 36(4), 595–601.
- id: doi:10.1016/S0005-1098(99)00183-1
- aporta: sondeo con perturbación como lazo de control estable (contraparte de control de Kiefer–Wolfowitz).

### `[P]` Kalman 1960 — Teoría general de sistemas de control
- Kalman, R. E. (1960). On the general theory of control systems. *Proceedings of the First International Congress of the IFAC*, Moscú; *IFAC Proceedings Volumes*, 1(1), 491–502.
- id: doi:10.1016/S1474-6670(17)70094-8
- aporta: criterio de rango de alcanzabilidad; H.7 lo aplica al autoespacio de continuación $E_\lambda$. ⚠ páginas: el paper dice 481–492, Crossref 491–502.

### `[P]` Kalman 1963 — Descripción matemática de sistemas lineales
- Kalman, R. E. (1963). Mathematical description of linear dynamical systems. *SIAM Journal on Control*, 1(2), 152–192.
- id: doi:10.1137/0301010
- aporta: segunda fuente del criterio de rango (H.7, codimensión de generación).

### `[P]` Hautus 1969 — Test PBH
- Hautus, M. L. J. (1969). Controllability and observability conditions of linear autonomous systems. *Indagationes Mathematicae*, 72, 443–448.
- id: (sin DOI confirmado; Crossref no lo registra)
- aporta: criterio equivalente (autovectores) al de rango de Kalman, señalado como lo que falta para la cota ajustada de H.7.

Also upgrade the existing **Feldbaum 1960–1961** entry:
- id: Math-Net.Ru at12624 (I, 21:9, 1240–1249) · at12665 (II, 21:11, 1453–1464) · at12149 (III, 22:1, 3–16) · at12179 (IV, 22:2, 129–142); originales rusos, sin DOI

## 5. Mapeo a redes neuronales (procedencia de la forma)

### `[P]` Weinberger y Shayevitz 2018/19 — Self-Predicting Boolean Functions
- Weinberger, N. y Shayevitz, O. (2018/2019). Self-predicting Boolean functions. arXiv:1801.04103
  (v1 12 ene 2018; v3 26 mar 2019). Presentado en ITA 2018 e ISIT 2018.
- id: arXiv:1801.04103
- aporta: **es el arte previo de la Ruta B, y la cierra en tres de sus cuatro piezas.** Una
  función booleana es *self-predicting* en $\rho$ syss $\mathrm{sgn}(T_\rho f)=f$, y
  *uniformly self-predicting* (USP) syss lo es para todo $\rho\in[0,1]$. Como la Proposición
  21(i) da $\rho=\tanh(1/(nT))\in(0,1)$ para todo $T>0$, **«sobrevive el redondeo a toda
  temperatura» ES «USP»**, no un análogo. De ahí: la Proposición 21(ii) es su **Proposición
  3.4** («All the characters are USP»); la 21(iii) es su resultado LCSP sobre funciones
  balanceadas o constantes; y el **Corolario 6** se sigue de su **Proposición 3.9** (producto
  $\rho$-SP syss ambos factores lo son). Su **Problema 8.1** —«Characterize the family of USP
  functions»— es exactamente la conjetura de §5 ítem 11(b), en letra impresa.
  **Y refuta dos afirmaciones del proyecto**: su **Ejemplo 3.3** exhibe una LTF balanceada en
  $n=11$, coeficientes $(13,43,67,67,67,117,153,165,165,179,179)$, que es $\rho$-SP sólo en
  $[0,0{,}312]\cup(0{,}544,1]$ —monótona por tener todos los pesos positivos, luego **no**
  separable por coordenada, luego contraejemplo a «irreducible $\Rightarrow$ sobrevive»—; y su
  **Teorema 3.5** («Majority is USP», $n$ impar) refuta la lectura «sobrevive syss influencia
  total $<2$», porque $I[\mathrm{Maj}_7]=2{,}1875$ e $I[\mathrm{Maj}_9]=2{,}4609$.
  Lo que **no** tiene: el puente atención↔operador de ruido de la Proposición 21(i).

### `[P]` Vaswani et al. 2017 — Attention is all you need
- Vaswani, A. et al. (2017). Attention is all you need. *Advances in Neural Information Processing Systems* 30.
- id: arXiv:1706.03762
- aporta: QKᵀ / softmax / agregación por valores / conexión residual = la forma matemática de §2.

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Bridle 1990 — Interpretación probabilística (softmax)
- Bridle, J. S. (1990). Probabilistic interpretation of feedforward classification network outputs, with relationships to statistical pattern recognition. En *Neurocomputing* (F. Fogelman Soulié y J. Hérault, eds.), NATO ASI Series F68, 227–236. Springer.
- id: doi:10.1007/978-3-642-76153-9_28
- aporta: el softmax y su Jacobiano en la literatura de redes, el mismo Jacobiano de la familia exponencial.

### `[P]` Hopfield 1984 — Neuronas de respuesta graduada
- Hopfield, J. J. (1984). Neurons with graded response have collective computational properties like those of two-state neurons. *PNAS*, 81(10), 3088–3092.
- id: doi:10.1073/pnas.81.10.3088
- aporta: energía para acoplamientos simétricos; precedente de la energía libre de dos jugadores recíprocos.

### `[P]` Cohen y Grossberg 1983 — Estabilidad absoluta
- Cohen, M. A. y Grossberg, S. (1983). Absolute stability of global pattern formation and parallel memory storage by competitive neural networks. *IEEE Trans. SMC*, SMC-13(5), 815–826.
- id: doi:10.1109/TSMC.1983.6313075
- aporta: Lyapunov para acoplamiento simétrico con amplificación positiva; aquí la amplificación es $Z/Z_P$.

### `[P]` Ramsauer et al. 2020 — Hopfield networks is all you need
- Ramsauer, H., Schäfl, B., Lehner, J., Seidl, P., Widrich, M., Gruber, L. et al. (2020). Hopfield networks is all you need. *arXiv preprint*.
- id: arXiv:2008.02217
- aporta: la regla de actualización de Hopfield moderna = atención = fórmula de Tweedie (equivalencia ya publicada).

### `[P]` Efron 2011 — Fórmula de Tweedie
- Efron, B. (2011). Tweedie's formula and selection bias. *Journal of the American Statistical Association*, 106(496), 1602–1614.
- id: doi:10.1198/jasa.2011.tm11181
- aporta: $\hat x_t(x)=\sum_iw_i(x)\mu_i$ es Tweedie estándar; el score exacto es atención. ⚠ páginas: el paper dice 1602–1613.

### `[P]` Chen 2026 — Efecto de interpolación del suavizado del score
- Chen, Z. (2026). On the interpolation effect of score smoothing in diffusion models. *ICLR 2026*.
- id: arXiv:2502.19499
- aporta: el "efecto de interpolación" lo mide $H(w)$; su $\delta$ de suavizado no es nuestra $T$.

### `[P]` Katharopoulos et al. 2020 — Transformers are RNNs (atención lineal)
- Katharopoulos, A., Vyas, A., Pappas, N. y Fleuret, F. (2020). Transformers are RNNs: fast autoregressive transformers with linear attention. *ICML 2020*, PMLR 119, 5156–5165.
- id: arXiv:2006.16236
- aporta: el mapa de rasgos que motiva relajar el núcleo; su energía libre real no es cuadrática.

### `[P]` Bai, Kolter y Koltun 2019 — Deep equilibrium models
- Bai, S., Kolter, J. Z. y Koltun, V. (2019). Deep equilibrium models. *NeurIPS 32*.
- id: arXiv:1909.01377
- aporta: iteración de punto fijo en transformers sin garantía de convergencia.

### `[P]` Winston y Kolter 2020 — Monotone operator equilibrium networks
- Winston, E. y Kolter, J. Z. (2020). Monotone operator equilibrium networks. *NeurIPS 33*.
- id: arXiv:2006.08591
- aporta: garantizan convergencia con parte simétrica definida negativa y antisimétrica libre, la forma del cono disipativo.

### `[P]` Geshkovski et al. 2023a — Emergencia de clusters en autoatención
- Geshkovski, B., Letrouit, C., Polyanskiy, Y. y Rigollet, P. (2023). The emergence of clusters in self-attention dynamics. *NeurIPS 36*, 57026–57037.
- id: doi:10.52202/075280-2493 · arXiv:2305.05465
- aporta: la autoatención como sistema de partículas (antecedente).

### `[P]` Geshkovski et al. 2025 (2023b) — Perspectiva matemática sobre Transformers
- Geshkovski, B., Letrouit, C., Polyanskiy, Y. y Rigollet, P. (2025). A mathematical perspective on Transformers. *Bulletin of the American Mathematical Society*, 62(3), 427–479.
- id: doi:10.1090/bull/1863 · arXiv:2312.10794
- aporta: la autoatención como sistema de partículas (tratamiento extenso). ⚠ el paper la cita como preprint de 2023.

### `[P]` Kobayashi, Akram y von Oswald 2024 — Weight decay y atención de rango bajo
- Kobayashi, S., Akram, Y. y von Oswald, J. (2024). Weight decay induces low-rank attention layers. *NeurIPS 37*, 4481–4510.
- id: doi:10.52202/079017-0146 · arXiv:2410.23819
- aporta: balance y la identidad con la norma nuclear en rango general (Proposición 23(iv)).

### `[P]` Srebro, Rennie y Jaakkola 2005 — Maximum-margin matrix factorization
- Srebro, N., Rennie, J. D. M. y Jaakkola, T. S. (2005). Maximum-margin matrix factorization. *NIPS 17*, 1329–1336.
- id: (sin DOI) papers.nips.cc/paper_files/paper/2004/hash/e0688d13958a19e087e123148555e4b4-Abstract.html
- aporta: $\|\overline W\|_*=\min\tfrac12(\|U\|_F^2+\|V\|_F^2)$ (Lema 1), el mínimo que alcanza el balanceado.

### `[P]` Ziyin 2024 — Symmetry induces structure and constraint of learning
- Ziyin, L. (2024). Symmetry induces structure and constraint of learning. *ICML 2024*, PMLR 235, 62847–62866.
- id: arXiv:2309.16932
- aporta: simetría de rotación + weight decay ⇒ soluciones de rango bajo (resultado general).

### `[P]` Du, Hu y Lee 2018 — Capas automáticamente balanceadas
- Du, S. S., Hu, W. y Lee, J. D. (2018). Algorithmic regularization in learning deep homogeneous models: layers are automatically balanced. *NeurIPS 31*.
- id: arXiv:1806.00900
- aporta: simetría de parametrización ⇒ ley de conservación del flujo de gradiente.

### `[P]` Kunin et al. 2021 — Neural mechanics
- Kunin, D., Sagastuy-Brena, J., Ganguli, S., Yamins, D. L. K. y Tanaka, H. (2021). Neural mechanics: symmetry and broken conservation laws in deep learning dynamics. *ICLR 2021*.
- id: arXiv:2012.04728
- aporta: leyes de conservación por simetría y su ruptura (weight decay, paso finito).

### `[P]` Marcotte, Gribonval y Peyré 2025 — Leyes de conservación en ResNets y Transformers
- Marcotte, S., Gribonval, R. y Peyré, G. (2025). Transformative or Conservative? Conservation laws for ResNets and Transformers. *ICML 2025* (PMLR 267).
- id: arXiv:2506.06194 · doi:10.48550/arXiv.2506.06194
- aporta: la lista completa de conservaciones de una capa de atención; aquí se agrega la consecuencia de juego.

## 6. Trasfondo del problema estático (distancia desconocida, recurso agotable)

### `[bg]` Fine 1947 — The Jeep Problem
- Fine, N. J. (1947). The jeep problem. *American Mathematical Monthly*, 54(1), 24–31.
- id: doi:10.1080/00029890.1947.11991770 · JSTOR 2304657
- aporta: maximizar penetración con depósitos de combustible; "recurso agotable".

### `[bg]` Baeza-Yates, Culberson & Rawlins 1993 — Searching in the plane
- Baeza-Yates, R., Culberson, J. y Rawlins, G. (1993). Searching in the plane. *Information and Computation*, 106(2), 234–252.
- id: doi:10.1006/inco.1993.1054
- aporta: cow-path / búsqueda lineal con **distancia desconocida**; razón competitiva.

### `[bg]` Eco-driving / Breguet / range anxiety (áreas, no una sola cita)
- aporta: el trade-off velocidad/consumo (g(v) en U, sweet spot v*), maximización de alcance con combustible fijo, y autonomía como variable aleatoria. Elegir citas primarias antes de usar en el paper.

## 7. Juego, vida y objetivo (finitos e infinitos)

### `[bg]` Carse 1986 — Finite and Infinite Games
- Carse, J. P. (1986). *Finite and Infinite Games: A Vision of Life as Play and Possibility*. Nueva York: The Free Press.
- id: ISBN 978-1-4767-3171-1 (reed. Free Press)
- aporta: el objetivo como **seguir jugando** — un juego finito se juega para *ganar* (llegar a `</s>`), uno infinito para *continuar* (diferir `</s>`).
- notación: nuestros `<s>` / `</s>` (nacimiento / muerte) y "seguir jugando" ≡ su distinción juego finito / infinito.
- estado: citada en el paper (§2, la lectura vida-como-secuencia, marcada como lente).

## 8. Autómatas celulares (ejemplo concreto)

### `[bg]` Conway / Gardner 1970 — Game of Life
- Gardner, M. (1970). Mathematical Games: The fantastic combinations of John Conway's new solitaire game "life". *Scientific American*, 223(4), 120–123.
- id: (sin DOI confirmado) · doi:10.1038/scientificamerican1070-120
- aporta: el ejemplo canónico — tablero = entorno, patrón = persona, reglas = interacción; gliders (locomoción), still lifes (punto fijo), cañones (juego infinito).
- notación: nuestro nacimiento/muerte `<s>`/`</s>` ≡ las reglas *birth/death* de Life.

### `[bg]` Wolfram 1984 — Universality and complexity in cellular automata
- Wolfram, S. (1984). Universality and complexity in cellular automata. *Physica D: Nonlinear Phenomena*, 10(1–2), 1–35.
- id: doi:10.1016/0167-2789(84)90245-8
- aporta: las **cuatro clases** (punto fijo / ciclo / caos / complejo) = la taxonomía de regímenes; la Clase 4 = filo del caos / juego infinito.

### `[bg]` Wolfram 2002 — A New Kind of Science
- Wolfram, S. (2002). *A New Kind of Science*. Champaign: Wolfram Media.
- id: ISBN 1-57955-008-8
- aporta: catálogo exhaustivo de programas simples; **irreducibilidad computacional** ≡ no-introspección (hay que correr para saber el régimen).

### `[bg]` Cook 2004 — Universality in Elementary Cellular Automata
- Cook, M. (2004). Universality in elementary cellular automata. *Complex Systems*, 15(1), 1–40.
- id: (Complex Systems; sin DOI — ver complex-systems.com/abstracts/v15_i01_a01) · doi:10.25088/ComplexSystems.15.1.1
- aporta: prueba que la **regla 110 es Turing-completa** (Clase 4): computación universal desde reglas mínimas.

### `[bg]` Langton 1990 — Computation at the edge of chaos
- Langton, C. G. (1990). Computation at the edge of chaos: phase transitions and emergent computation. *Physica D*, 42(1–3), 12–37.
- id: doi:10.1016/0167-2789(90)90064-V
- aporta: un parámetro de control (fracción de transiciones activas) que barre orden→caos; el **borde del caos** (Clase 4, `Λ ≈ 0`) donde vive la libertad-como-continuación. ⚠ Es una **hipótesis**, no un teorema (ver Mitchell+ 1993).
- notación: ⚠ su parámetro se nota `λ`; **no** es nuestra `λ` (identidad). Acá `λ_L`. El régimen se ordena por el **exponente de Lyapunov `Λ`**, no por el radio espectral `ρ` (el AC es no lineal).

### `[bg]` Mitchell, Hraber & Crutchfield 1993 — Revisiting the edge of chaos
- Mitchell, M., Hraber, P. T. y Crutchfield, J. P. (1993). Revisiting the edge of chaos: evolving cellular automata to perform computations. *Complex Systems*, 7(2), 89–130.
- id: arXiv:adap-org/9303003 · (Santa Fe Institute WP 1993-03-014)
- aporta: **objeta** la hipótesis Langton/Packard — al evolucionar AC por algoritmo genético para computar, las reglas capaces **no** se concentran en el valor crítico. Convierte "Clase 4 = borde del caos = cómputo" de hecho establecido en **conjetura discutida**; obliga a enunciar la correspondencia como analogía.

### `[P]` Teuscher 2022 — Revisiting the edge of chaos: again?
- Teuscher, C. (2022). Revisiting the edge of chaos: again? *BioSystems*, 218, 104693.
- id: doi:10.1016/j.biosystems.2022.104693
- aporta: revisión reciente del debate borde-del-caos↔cómputo (30 años después de Langton/Mitchell-Hraber-Crutchfield): documenta problemas de reproducibilidad en los estudios fundacionales y la falta de consenso sobre si la auto-organización realmente empuja a los sistemas al borde del caos. La bibliografía de este proyecto se detenía en 1993; hallazgo de la auditoría de literatura de 2026-08-07.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice F.3, referencia 122), aplicado vía source-integration.

### `[P]` Zhang et al. 2024/2025 — Intelligence at the Edge of Chaos
- Zhang, S. et al. (2024/2025). Intelligence at the edge of chaos. *ICLR 2025* (preprint 2024).
- id: arXiv:2410.02536
- aporta: entrena LLMs sobre reglas de autómata celular elemental de complejidad variable (clasificación de Wolfram) y encuentra un "punto dulce" de complejidad intermedia que correlaciona con capacidad de razonamiento *downstream* — la primera instancia que conecta directamente clases de Wolfram + borde del caos con *transformers* reales, algo que el debate de 1993 no podía anticipar. Hallazgo de la auditoría de literatura de 2026-08-07.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice F.3, referencia 142), aplicado vía source-integration.

### `[bg]` Sipper 1997 — Evolution of Parallel Cellular Machines (programación celular)
- Sipper, M. (1997). *Evolution of Parallel Cellular Machines: The Cellular Programming Approach*. Lecture Notes in Computer Science 1194. Berlín: Springer.
- id: ISBN 978-3-540-62613-8 (eBook 978-3-540-68340-7)
- aporta: **programación celular** — AC con reglas **heterogéneas por celda** que **co-adaptan** por vía evolutiva (sincronización, cómputo por partículas). El ejemplar de la fila adaptativa·heterogénea **discreta** (A4/F4 de las tablas periódicas): la co-adaptación de reglas discretas existe por vía evolutiva; sólo la vía por gradiente está mal formada. (Verificado 2026-07-05.)

### `[bg]` Oseledets 1968 — Teorema ergódico multiplicativo (fundamento de `Λ`)
- Oseledets, V. I. (1968). A multiplicative ergodic theorem. Lyapunov characteristic numbers for dynamical systems. *Transactions of the Moscow Mathematical Society*, 19, 197–231. (orig. *Tr. Mosk. Mat. Obs.* 19, 179–210.)
- id: (sin DOI; mathnet.ru/eng/mmo214)
- aporta: el **fundamento riguroso** del exponente de Lyapunov `Λ` (los números característicos existen para casi toda órbita). Justifica usar `Λ` —no `|λ|`/`ρ`— como el objeto del régimen **no lineal**: las columnas de `tabla-periodica-de-casos.md`.

### `[bg]` Feigenbaum 1978 — Universalidad cuantitativa (doblaje de periodo)
- Feigenbaum, M. J. (1978). Quantitative universality for a class of nonlinear transformations. *Journal of Statistical Physics*, 19(1), 25–52.
- id: doi:10.1007/BF01020332
- aporta: la **ruta al caos por doblaje de periodo** en mapas suaves (p. ej. el logístico), con constantes universales `δ, α`. Es el caso **demostrable ⊢** de "un barrido de parámetro que cruza `Λ=0`" (fila A3 de la tabla periódica), frente al borde-del-caos de un AC, que es heurístico.

### `[bg]` Sato & Crutchfield 2003 — Aprendizaje acoplado en multiagentes (caos)
- Sato, Y. y Crutchfield, J. P. (2003). Coupled replicator equations for the dynamics of learning in multiagent systems. *Physical Review E*, 67(1), 015206(R).
- id: doi:10.1103/PhysRevE.67.015206 · arXiv:nlin/0204057
- aporta: agentes que **aprenden** (cada uno su modelo, sin compartir) generan una **dinámica de juego** que puede **ciclar y caotizar** (piedra-papel-tijera → cuasiperiodicidad, ciclos límite, caos determinista). Respalda la celda **A4-caótica** (co-evolución sin cierre) y "la co-adaptación no siempre converge": evidencia de que la **etapa 4** es genuinamente abierta.

### `[bg]` Jakobson 1981 — Caos de medida positiva en el mapa logístico
- Jakobson, M. V. (1981). Absolutely continuous invariant measures for one-parameter families of one-dimensional maps. *Communications in Mathematical Physics*, 81(1), 39–88.
- id: doi:10.1007/BF01941800
- aporta: **teorema** — en la familia logística hay un conjunto de parámetros de **medida positiva** con medida invariante absolutamente continua (y `Λ>0`). Convierte "caos en mapas suaves" de observación numérica en hecho probado: sostiene el **⊢** de caos-acotado en F5/F7 de `tabla-periodica-extensiva.md`. (Verificado 2026-07-05.)

### `[bg]` Lanford 1982 — Prueba (asistida) de las conjeturas de Feigenbaum
- Lanford, O. E., III (1982). A computer-assisted proof of the Feigenbaum conjectures. *Bulletin of the American Mathematical Society (N.S.)*, 6(3), 427–434.
- id: doi:10.1090/S0273-0979-1982-15008-X
- aporta: prueba **rigurosa** (asistida por computadora) de la universalidad de Feigenbaum: el punto fijo del operador de renormalización y sus constantes `δ, α`. Establece el **inicio del caos** (`Λ=0` en el punto de acumulación del doblaje) como teorema: sostiene el **⊢** de complejidad-marginal en F5/F7 (la lectura "marginal = complejo tipo Clase 4" sigue siendo ≈). (Verificado 2026-07-05.)

### `[bg]` Benedicks & Carleson 1991 — El atractor de Hénon
- Benedicks, M. y Carleson, L. (1991). The dynamics of the Hénon map. *Annals of Mathematics*, 133(1), 73–169.
- id: doi:10.2307/2944326
- aporta: **teorema** — para un conjunto de parámetros de medida positiva, el mapa de Hénon tiene un **atractor extraño** (caos acotado en dimensión 2, disipativo). Extiende el ⊢ de caos en mapas suaves de 1-D (Jakobson) a 2-D. (Verificado 2026-07-05.)

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Wolfram 1983 — Statistical mechanics of cellular automata
- Wolfram, S. (1983). Statistical mechanics of cellular automata. *Reviews of Modern Physics*, 55(3), 601–644.
- id: doi:10.1103/RevModPhys.55.601
- aporta: el autómata celular elemental (vecindario $n=3$, tabla de 8 entradas) usado como instancia.

### `[P]` Gilpin 2019 — Autómatas celulares como redes convolucionales
- Gilpin, W. (2019). Cellular automata as convolutional neural networks. *Physical Review E*, 100(3), 032402.
- id: doi:10.1103/PhysRevE.100.032402 · arXiv:1809.02942
- aporta: representación exacta no aprendida de cualquier AC como CNN; lo nuevo aquí es hacerlo con atención.

### `[P]` Mordvintsev et al. 2020 — Growing neural cellular automata
- Mordvintsev, A., Randazzo, E., Niklasson, E. y Levin, M. (2020). Growing neural cellular automata. *Distill*, 5(2), e23.
- id: doi:10.23915/distill.00023
- aporta: AC neuronales que construyen un autómata diferenciable, la dirección contraria a reducir uno clásico.

### `[P]` Grattarola, Livi y Alippi 2021 — Learning graph cellular automata
- Grattarola, D., Livi, L. y Alippi, C. (2021). Learning graph cellular automata. *NeurIPS 34*, 20983–20994.
- id: arXiv:2110.14237
- aporta: AC neuronales sobre grafos (misma dirección "construir", no reducir).

### `[P]` Tesfaldet, Nowrouzezahrai y Pal 2022 — Attention-based neural cellular automata
- Tesfaldet, M., Nowrouzezahrai, D. y Pal, C. (2022). Attention-based neural cellular automata. *NeurIPS 35*, 8174–8186.
- id: doi:10.52202/068431-0593 · arXiv:2211.01233
- aporta: autoatención como regla de actualización de un AC aprendido.

### `[P]` O'Donnell 2014 — Analysis of Boolean Functions
- O'Donnell, R. (2014). *Analysis of Boolean Functions*. Cambridge University Press.
- id: doi:10.1017/CBO9781139814782
- aporta: el operador de ruido $T_\rho$ estándar, que actúa diagonalmente sobre el espectro de $\varphi$ (claves de cubo).

Also upgrade these existing §8 entries:
- **Conway / Gardner 1970**: id: doi:10.1038/scientificamerican1070-120 (*Scientific American* 223(4), 120–123)
- **Cook 2004**: id: doi:10.25088/ComplexSystems.15.1.1

## 9. Implementación en la práctica (cómo se representa esto)

Cómo el modelo elegante (atención, secuencias, embeddings) se **representa y corre** en
sistemas reales. Complementa §5 (Vaswani) y `../NUCLEO.md` §2–§5; ver también
`caso-autovector-y-general.md`.

### `[impl]` Mikolov et al. 2013 — word2vec
- Mikolov, T., Chen, K., Corrado, G. y Dean, J. (2013). Efficient estimation of word representations in vector space. arXiv:1301.3781. · Mikolov, T., Sutskever, I., Chen, K., Corrado, G. y Dean, J. (2013). Distributed representations of words and phrases and their compositionality. *NeurIPS* 26. arXiv:1310.4546.
- aporta: representar significado/entidades como **vectores** en un espacio; la aritmética de vectores (rey − hombre + mujer ≈ reina) = valencias como geometría. Es cómo se representan `p`, `eᵢ`, `V`, `N`.

### `[impl]` van der Maaten & Hinton 2008 — t-SNE
- van der Maaten, L. y Hinton, G. (2008). Visualizing data using t-SNE. *Journal of Machine Learning Research*, 9, 2579–2605.
- id: (JMLR v9; jmlr.org/papers/v9/vandermaaten08a.html)
- aporta: inmersión de datos de alta dimensión en 2-D **preservando la estructura local de vecindad**. ⚠ La "lectura t-SNE" del tablero de un AC fue **retirada del paper** (2026-07-04): era metáfora de visualización con pérdida, no mecanismo. Queda sólo como trasfondo.

### `[impl]` Savcisens et al. 2024 — life2vec
- Savcisens, G., Eliassi-Rad, T., Hansen, L. K., Mortensen, L. H., Lilleholt, L., Rogers, A., Zettler, I. y Lehmann, S. (2024). Using sequences of life-events to predict human lives. *Nature Computational Science*, 4(1), 43–56.
- id: doi:10.1038/s43588-023-00573-5 · arXiv:2306.03009
- aporta: la **vida como secuencia de tokens** (eventos de vida) con un transformer — es la realización empírica de §4.4 del paper (la vida entre `<s>` y `</s>`). Precisión (paper.md, corregida 2026-08-07): life2vec es un *encoder* estilo BERT (enmascarado de tokens + predicción de orden, **no autoregresivo**); la mortalidad **no** es su objetivo generativo, es una de varias tareas de *fine-tuning downstream* sobre el encoder ya entrenado. No confundir con un modelo que genera hacia adelante hasta un token de muerte.

### `[impl]` Karpathy — nanoGPT
- Karpathy, A. *nanoGPT*. https://github.com/karpathy/nanoGPT (repo educativo; ~300 líneas de modelo + entrenamiento; deprecado desde 2025 a favor de *nanochat*, pero sigue siendo la referencia mínima legible).
- aporta: la **implementación mínima** del transformer autoregresivo (atención + residual + generación token a token) = §2 y §4 en código.

### `[impl]` Huyen 2025 — AI Engineering
- Huyen, C. (2025). *AI Engineering: Building Applications with Foundation Models*. Sebastopol: O'Reilly Media.
- id: ISBN 978-1-098-16630-4
- aporta: la **ingeniería** de construir con modelos de fundación; el lado "una cosa es el modelo elegante y otra la implementación".

### `[impl]` Vaswani et al. 2017 — Attention is all you need (ver §5)
- La atención `softmax(QKᵀ/√d)·V` es la forma de §2 y la representación de `E` sobre *cualquier* `p` (`caso-autovector-y-general.md`). Entrada completa en §5.

## 10. Complejidad y capacidades (la condición material `C`)

`C` (condiciones) = la **codificación de lo material**: qué *permite* el mundo. Se lee como un
*world model*, como las **capacidades / tool-calling** de un agente, o como la representación
"hardware". Cuánto hay y a qué ritmo crece:

### `[ref]` Hidalgo & Hausmann 2009 — The building blocks of economic complexity
- Hidalgo, C. A. y Hausmann, R. (2009). The building blocks of economic complexity. *PNAS*, 106(26), 10570–10575.
- id: doi:10.1073/pnas.0900943106 · arXiv:0909.3890
- aporta: **complejidad = diversidad de capacidades/estados alcanzables**; la "cantidad de estados/tokens" posibles de un sistema. Una métrica de `C`.
- término del proyecto: **complejidad combinatoria** — la complejidad = **cómo se combinan** los elementos (building blocks), no cuántos hay. Aplica a `N`, `V`, `S=V·N` y `C`; la "económica" es la **instancia sobre `C`**, y hay otra sobre `S` (modos de valorar/necesitar; en un LLM, los **parámetros**). Mismo principio en Wolfram/Conway (reglas simples que se combinan → comportamiento complejo). El elemento crítico dispara percolación → insight/tipping point (ver Broadbent–Hammersley 1957, Granovetter 1978).

### `[ref]` Hidalgo 2015 — Why Information Grows
- Hidalgo, C. A. (2015). *Why Information Grows: The Evolution of Order, from Atoms to Economies*. Nueva York: Basic Books.
- id: ISBN 978-0-465-03971-5
- aporta: el crecimiento del orden/información encarnado en capacidades (el crecimiento de `C`).

### `[ref]` Dawkins 1976 — The Selfish Gene (memética)
- Dawkins, R. (1976). *The Selfish Gene*. Oxford: Oxford University Press.
- id: ISBN 0-19-857519-X (cap. 11 "Memes: the new replicators")
- aporta: el **meme** como unidad de transmisión cultural. En el proyecto es el mecanismo del **acoplamiento en `S`**: cómo la cultura/entorno (la norma `μ'`) escribe en la subjetividad y se instala como priors, compitiendo con la identidad `λ'`. Por eso la ruta de percepción (cambiar `S`) **también** está acoplada, no es un escape libre.

### `[ref]` Orban 2025 — Jolting Technologies
- Orban, D. (2025). Jolting technologies: superexponential acceleration in AI capabilities and implications for AGI. arXiv:2507.06398.
- aporta: hipótesis de aceleración **super-exponencial** (tercera derivada, "jolt") de las capacidades de IA = `C` acelerando su propia aceleración.

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Hidalgo, Klinger, Barabási y Hausmann 2007 — The product space
- Hidalgo, C. A., Klinger, B., Barabási, A.-L. y Hausmann, R. (2007). The product space conditions the development of nations. *Science*, 317(5837), 482–487.
- id: doi:10.1126/science.1144581
- aporta: las capacidades como estructura de red que condiciona qué se puede alcanzar (la condición material $C$).

## 11. Ciencia de redes (propiedades de `p` y `E`)

Herramientas para estudiar las **matrices** del modelo: propiedades *psicológicas* como
propiedades del **vector `p`**, y propiedades *socio-culturales* como propiedades de la
**matriz/red `E`**.

### `[ref]` Watts & Strogatz 1998 — Small-world networks
- Watts, D. J. y Strogatz, S. H. (1998). Collective dynamics of "small-world" networks. *Nature*, 393(6684), 440–442.
- id: doi:10.1038/30918
- aporta: alto clustering + caminos cortos; una propiedad estructural de `E`.

### `[ref]` Barabási & Albert 1999 — Preferential attachment / scale-free
- Barabási, A.-L. y Albert, R. (1999). Emergence of scaling in random networks. *Science*, 286(5439), 509–512.
- id: doi:10.1126/science.286.5439.509 · arXiv:cond-mat/9910332
- aporta: **preferential attachment** → redes libres de escala; cómo se forma la estructura de `E` y por qué unas regiones acumulan valencia.

### `[ref]` Borondo, Borondo, Rodríguez-Sickert & Hidalgo 2014 — To Each According to its Degree
- Borondo, J., Borondo, F., Rodríguez-Sickert, C. y Hidalgo, C. A. (2014). To each according to its degree: the meritocracy and topocracy of embedded markets. *Scientific Reports*, 4, 3784.
- id: doi:10.1038/srep03784
- aporta: **meritocracia** (recompensa por la habilidad = propiedad del **vector `p`**) vs **topocracia** (recompensa por la posición en la red = propiedad de la **matriz `E`**). La distinción vector/matriz, exacta.

### `[ref]` Barabási 2018 — The Formula (con Sinatra et al. 2016)
- Barabási, A.-L. (2018). *The Formula: The Universal Laws of Success*. Nueva York: Little, Brown. ISBN 978-0-316-50549-9. · Sinatra, R., Wang, D., Deville, P., Song, C. y Barabási, A.-L. (2016). Quantifying the evolution of individual scientific impact. *Science*, 354(6312), aaf5239. doi:10.1126/science.aaf5239.
- aporta: la "ciencia del éxito"; el **factor `Q`** (habilidad intrínseca, casi constante en la carrera) = una propiedad cuantificable del **vector `p`**, separada de la suerte y de la red.

### `[ref]` Schelling 1960 — Focal points como atractores de coordinación
- Schelling, T. C. (1960). *The Strategy of Conflict*. Cambridge, MA: Harvard University Press.
- id: ISBN 978-0-674-84031-7
- aporta: el **punto focal** (*focal point*/*Schelling point*): un equilibrio de coordinación al que dos jugadores convergen por su saliencia, sin comunicación explícita. Candidato de lectura (no desarrollado, no un teorema del paper) para el destino **atractor-fijo** de la Definición 6 (§5) cuando la regla es heterogénea pero converge a un punto compartido, y para el **Nash miope estricto** de la Proposición 6/8 cuando además es alcanzado sin coordinación explícita entre las dos reglas. Distinto del *tipping point* de Granovetter 1978 (umbral de cambio de régimen) y del Schelling de la **segregación residencial** (1971, *Journal of Mathematical Sociology*) — ése es un modelo de percolación/umbral, no de punto focal; no confundir los dos "Schelling".

### `[ref]` Broadbent & Hammersley 1957 — Percolation processes
- Broadbent, S. R. y Hammersley, J. M. (1957). Percolation processes I: crystals and mazes. *Proceedings of the Cambridge Philosophical Society*, 53(3), 629–641.
- id: (origen de la teoría de percolación)
- aporta: la **transición de fase** de conectividad: bajo el umbral `p_c`, clústeres aislados; en `p_c` emerge de golpe un componente gigante. En el proyecto: al combinar (§10), **un solo elemento** —meme/token/capacidad— puede cruzar `p_c` y reorganizar todo → el **elemento crítico**; = borde del caos / umbral a tres escalas.

### `[ref]` Granovetter 1978 — Threshold models of collective behavior
- Granovetter, M. (1978). Threshold models of collective behavior. *American Journal of Sociology*, 83(6), 1420–1443.
- id: doi:10.1086/226707
- aporta: **umbrales** individuales → cascadas colectivas; un elemento marginal dispara un **tipping point**. El análogo social de la percolación del lado de `C` (acción/entorno); del lado de `S`, el **insight** (reorganización súbita del modelo).

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Winding et al. 2023 — Conectoma de un cerebro de insecto
- Winding, M. y col. (2023). The connectome of an insect brain. *Science*, 379(6636), eadd9330.
- id: doi:10.1126/science.add9330
- aporta: el conectoma de la larva de *Drosophila* como banco externo de regiones que nadie diseñó para el marco.

### `[P]` Berg et al. 2026 — MaleCNS
- Berg, S. y col. (2026). Sexual dimorphism in the complete *Drosophila* male central nervous system connectome. *Cell*, 189(18), 5504–5526.e15.
- id: doi:10.1016/j.cell.2026.08.015 (datos: MaleCNS v1.0, `gs://flyem-male-cns/v1.0/`)
- aporta: sistema nervioso central del macho adulto como segundo sustrato externo. ⚠ el título de Crossref difiere levemente del de la lista del paper.

### `[P]` Cook et al. 2019 — Conectomas de ambos sexos de *C. elegans*
- Cook, S. J., Jarrell, T. A., Brittin, C. A. y col. (2019). Whole-animal connectomes of both *Caenorhabditis elegans* sexes. *Nature*, 571, 63–71.
- id: doi:10.1038/s41586-019-1352-7
- aporta: banco de regiones para el ajuste del umbral.

## 12. Cálculo lambda (identidad, reducción, no-terminación)

Vocabulario para el split `λ`/`λ'` y para la dinámica como reducción (`calculo-lambda.md`).

### `[ref]` Church 1936 — An unsolvable problem of elementary number theory
- Church, A. (1936). An unsolvable problem of elementary number theory. *American Journal of Mathematics*, 58(2), 345–363.
- id: doi:10.2307/2371045
- aporta: introduce el cálculo lambda y la indecidibilidad; el marco abstracción / aplicación / reducción.

### `[ref]` Barendregt 1984 — The Lambda Calculus
- Barendregt, H. P. (1984). *The Lambda Calculus: Its Syntax and Semantics*. Studies in Logic and the Foundations of Mathematics 103. Ámsterdam: North-Holland.
- id: (ISBN sin confirmar)
- aporta: la referencia estándar; α/β/η-conversión, forma normal, combinador Y (punto fijo = identidad), Ω (no-terminación = seguir jugando).

### `[ref]` Howard 1980 — The formulae-as-types notion of construction
- Howard, W. A. (1980). The formulae-as-types notion of construction. En *To H. B. Curry: Essays on Combinatory Logic, Lambda Calculus and Formalism* (pp. 479–491). Academic Press. (circulado en 1969)
- id: (capítulo de libro; sin DOI)
- aporta: la **correspondencia de Curry-Howard** — proposiciones ↔ tipos, pruebas ↔ programas, normalización ↔ evaluación (β-reducción). El puente **formal → computacional**.

### `[ref]` Wadler 2015 — Propositions as Types
- Wadler, P. (2015). Propositions as types. *Communications of the ACM*, 58(12), 75–84.
- id: doi:10.1145/2699407
- aporta: exposición moderna de Curry-Howard; el pasaje del modelo formal a la implementación (programa / transformer). Ver `calculo-lambda.md`.

## 13. Codificación predictiva, energía libre e información

La capa que lee `(V·N)/C` como percepción/termodinámica/información (paper Apéndice C). El
softmax es una distribución de Gibbs, `Z` la función de partición, `𝓕=−ln Z` la energía libre,
y todo se mide en bits (Shannon). Ver `procesamiento-predictivo.md`.

### `[ref]` Shannon 1948 — A Mathematical Theory of Communication
- Shannon, C. E. (1948). A mathematical theory of communication. *Bell System Technical Journal*, 27, 379–423, 623–656.
- id: doi:10.1002/j.1538-7305.1948.tb01338.x
- aporta: la **entropía** `H=−Σ p ln p` (incertidumbre), la **autoinformación/sorpresa** `−ln p`, la información mutua. Es la **moneda** de la capa `𝓕`: `H(w)` = cuán enfocada/difusa es la conducta; minimizar el error = minimizar la sorpresa. ⚠ entropía ≠ complejidad.

### `[ref]` Jaynes 1957 — Information Theory and Statistical Mechanics
- Jaynes, E. T. (1957). Information theory and statistical mechanics. *Physical Review*, 106(4), 620–630.
- id: doi:10.1103/PhysRev.106.620
- aporta: el **puente** Shannon↔física estadística (máxima entropía → distribución de Gibbs y función de partición `Z`). Justifica que `softmax`=Gibbs y `𝓕=⟨E⟩−T·H` no son analogía sino identidad.

### `[ref]` Friston 2010 — The free-energy principle
- Friston, K. (2010). The free-energy principle: a unified brain theory? *Nature Reviews Neuroscience*, 11(2), 127–138.
- id: doi:10.1038/nrn2787
- aporta: minimizar el **error de predicción** = minimizar la **energía libre** `𝓕` (cota de la sorpresa). Dos rutas: **percepción** (cambiar el modelo, `S`) o **acción/inferencia activa** (cambiar el mundo, `C`). Es la lectura del caso base de la atención (ver `procesamiento-predictivo.md`).

### `[P]` Parr, Pezzulo & Friston 2025 — Beyond Markov: transformers, memory, and attention
- Parr, T., Pezzulo, G. y Friston, K. (2025). Beyond Markov: transformers, memory, and attention. *Cognitive Neuroscience*.
- id: doi:10.1080/17588928.2025.2484485
- aporta: el propio Friston conecta directamente su marco de codificación predictiva/inferencia activa con la atención de los *transformers* — argumenta que la atención funciona porque codifica implícitamente un modelo generativo no-markoviano. Es la referencia específica que falta junto a Friston 2010 para la lectura de "codificación predictiva" de §0/Apéndice C (hallada en la auditoría de literatura de 2026-08-07; verificado 2026-08-08).
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice C, referencia 95), aplicado vía source-integration.

### `[ref]` Ruelle 1978 / Pesin 1977 — entropía ↔ exponentes de Lyapunov
- Ruelle, D. (1978). An inequality for the entropy of differentiable maps. *Boletim da Sociedade Brasileira de Matemática*, 9, 83–87. · Pesin, Ya. B. (1977). Characteristic Lyapunov exponents and smooth ergodic theory. *Russian Mathematical Surveys*, 32(4), 55–114.
- id: doi:10.1007/BF02584795 (Ruelle) · doi:10.1070/RM1977v032n04ABEH001639 (Pesin) — confirmados 2026-08-08, reemplaza "sin confirmar"
- aporta: el **puente entropía↔dinámica**: la tasa de entropía de Kolmogorov–Sinai `h_KS ≤ Σ λ⁺` (**desigualdad de Ruelle**), con **igualdad** para medidas suaves/SRB (**fórmula de Pesin**). Conecta el `Λ` de §8 (autómatas, borde del caos) con la entropía de Shannon: el exponente de Lyapunov **es** (esencialmente) una tasa de producción de entropía.

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Amari 2016 — Information Geometry and Its Applications
- Amari, S. (2016). *Information Geometry and Its Applications*. Applied Mathematical Sciences 194. Tokio: Springer.
- id: doi:10.1007/978-4-431-55978-8
- aporta: familia exponencial con parámetro natural $\alpha/T$; la desigualdad de Gibbs/Donsker–Varadhan detrás de $\mathcal F[w]=T\,\mathrm{KL}(q\Vert w)$.

### `[P]` Csiszár 1975 — Geometría de la I-divergencia
- Csiszár, I. (1975). I-divergence geometry of probability distributions and minimization problems. *The Annals of Probability*, 3(1), 146–158.
- id: doi:10.1214/aop/1176996454
- aporta: el equilibrio rápido inyectivo es la proyección-I del prior sobre las distribuciones de centroide cero.

### `[P]` Kubo 1957 — Respuesta lineal
- Kubo, R. (1957). Statistical-mechanical theory of irreversible processes. I. *Journal of the Physical Society of Japan*, 12(6), 570–586.
- id: doi:10.1143/JPSJ.12.570
- aporta: fluctuación-disipación: $\mathrm{Cov}_w(V,C)$ se deriva del propio softmax, una medición sin sondeo.

### `[P]` Salge, Glackin y Polani 2014 — Empowerment
- Salge, C., Glackin, C. y Polani, D. (2014). Empowerment — an introduction. En M. Prokopenko (ed.), *Guided Self-Organization: Inception*, 67–114. Springer.
- id: doi:10.1007/978-3-642-53734-9_4 · arXiv:1310.1863
- aporta: tratamiento canónico del empowerment (canal acción→sensor), medida de control propio.

### `[P]` Price 1970 — Selection and covariance
- Price, G. R. (1970). Selection and covariance. *Nature*, 227, 520–521.
- id: doi:10.1038/227520a0
- aporta: Observación 3: la conducta $b$ es el término de selección de Price, $\mathrm{Cov}(w,V)$.

## 14. Bisimulación y equivalencia de sistemas

El estatus formal del puente CA↔atención (`bisimulacion.md`): semi-conjugación exacta a
`T→0`, métrica de bisimulación a `T>0`. (Todas verificadas 2026-07-05.)

### `[bg]` Park 1981 — Concurrency and automata on infinite sequences
- Park, D. (1981). Concurrency and automata on infinite sequences. En P. Deussen (ed.), *Theoretical Computer Science (5th GI-Conference)*, LNCS 104, pp. 167–183. Berlín: Springer.
- id: doi:10.1007/BFb0017309
- aporta: la definición original de **bisimulación** (con Milner): la relación "cada transición de uno se replica en el otro".

### `[bg]` Milner 1989 — Communication and Concurrency
- Milner, R. (1989). *Communication and Concurrency*. Hemel Hempstead: Prentice Hall.
- id: ISBN 978-0-13-114984-7
- aporta: la teoría clásica de bisimulación en concurrencia; el punto **traza ≠ bisimulación** para sistemas no deterministas (coinciden en el caso determinista).

### `[bg]` Sangiorgi 2009 — On the origins of bisimulation and coinduction
- Sangiorgi, D. (2009). On the origins of bisimulation and coinduction. *ACM Transactions on Programming Languages and Systems*, 31(4), 1–41.
- id: doi:10.1145/1516507.1516510
- aporta: la historia del concepto (Park, Milner, lógica modal, teoría de conjuntos); referencia de contexto.

### `[bg]` Rutten 2000 — Universal coalgebra: a theory of systems
- Rutten, J. J. M. M. (2000). Universal coalgebra: a theory of systems. *Theoretical Computer Science*, 249(1), 3–80.
- id: doi:10.1016/S0304-3975(00)00056-6
- aporta: los sistemas de transición como **coálgebras**; la bisimulación (y el homomorfismo/semi-conjugación) como su equivalencia canónica. El marco donde `φ∘F_CA = G_att(T→0)∘φ` tiene nombre.

### `[bg]` Larsen & Skou 1991 — Bisimulation through probabilistic testing
- Larsen, K. G. y Skou, A. (1991). Bisimulation through probabilistic testing. *Information and Computation*, 94(1), 1–28.
- id: doi:10.1016/0890-5401(91)90030-6
- aporta: **bisimulación probabilística** — la extensión de la relación exacta al caso estocástico (`T>0`).

### `[bg]` Ferns, Panangaden & Precup 2004 — Metrics for finite Markov decision processes
- Ferns, N., Panangaden, P. y Precup, D. (2004). Metrics for finite Markov decision processes. *Proceedings of the 20th Conference on Uncertainty in Artificial Intelligence (UAI 2004)*, pp. 162–169.
- id: (actas UAI; sin DOI — ACM id 10.5555/1036843.1036863; auai.org) · arXiv:1207.4114
- aporta: **métricas de bisimulación** sobre la distancia de Kantorovich/Wasserstein — la "distancia principista al AC congelado" como función de la temperatura.

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Levenshtein 1966 — Distancia de edición
- Levenshtein, V. I. (1966). Binary codes capable of correcting deletions, insertions, and reversals. *Soviet Physics Doklady*, 10(8), 707–710. Original ruso: *Dokl. Akad. Nauk SSSR*, 163(4) (1965), 845–848.
- id: (sin DOI) Math-Net.Ru dan31411 (original ruso)
- aporta: distancia de edición para la alcanzabilidad abierta de F.4 (H.6), sin forma "deseada" externa.

### `[P]` Wagner y Fischer 1974 — The string-to-string correction problem
- Wagner, R. A. y Fischer, M. J. (1974). The string-to-string correction problem. *Journal of the ACM*, 21(1), 168–173.
- id: doi:10.1145/321796.321811
- aporta: distancia de edición con costo ponderado (Lema H.6', costo por embedding $\phi$).

## 15. Computabilidad: límites y expresividad

La escalera de memoria y el ancla de la no-introspección (`bisimulacion.md` §2–§3).
(Todas verificadas 2026-07-05.)


### `[bg]` Yang, Strobl, Chiang & Angluin 2024 — Simulating hard attention using soft attention
- Yang, A., Strobl, L., Chiang, D. y Angluin, D. (2024). Simulating Hard Attention Using Soft Attention. *arXiv preprint*.
- id: arXiv:2412.09925 (v1 2024-12-13, v2 2025-06-26; resumen leído 2026-10-30)
- aporta: la atención blanda simula la dura con una temperatura que depende de la menor brecha entre el puntaje máximo y los demás; el umbral $T^\star$ de la Proposición 16(iii) depende de la misma cantidad. El resumen no da la forma funcional: no afirmar que coinciden.
- estado: [P] citada en el paper y en el [volumen 8, *Reglas que sobreviven al calor*][v:46cbea25]

### `[bg]` Berkovich & Buehler 2025 — LifeGPT
- Berkovich, J. A. y Buehler, M. J. (2025). LifeGPT. *npj Artificial Intelligence*, 1, 23.
- id: doi:10.1038/s44387-025-00014-w (resuelve a npj Artificial Intelligence; verificado 2026-10-30)
- aporta: el transformador entrenado sobre la Vida cuyos parámetros públicos mide `analysis/lifegpt_probe.py` (Apéndice F.6.1, [volumen 9, *El peso de la clave correcta*][v:94a8b2bf], §5).
- estado: [P] citada en el paper y en el [volumen 9, *El peso de la clave correcta*][v:94a8b2bf]
### `[bg]` Turing 1936 — On computable numbers
- Turing, A. M. (1936/37). On computable numbers, with an application to the Entscheidungsproblem. *Proceedings of the London Mathematical Society*, s2-42(1), 230–265.
- id: doi:10.1112/plms/s2-42.1.230
- aporta: máquina universal e **indecidibilidad de la parada** — el ancla computacional de "predecir exige correr" (⚠ no "verificar exige correr").

### `[bg]` Culik & Yu 1988 — Undecidability of CA classification schemes
- Culik, K., II y Yu, S. (1988). Undecidability of CA classification schemes. *Complex Systems*, 2(2), 177–190.
- id: (Complex Systems; sin DOI — complex-systems.com/abstracts/v02_i02_a02)
- aporta: formaliza las clases de Wolfram y prueba que la **pertenencia a una clase es indecidible**: la irreducibilidad de §8, como teorema.

### `[bg]` Pérez, Marinković & Barceló 2019/2021 — Attention is Turing-complete
- Pérez, J., Marinković, J. y Barceló, P. (2019). On the Turing completeness of modern neural network architectures. arXiv:1901.03429. · Pérez, J., Barceló, P. y Marinković, J. (2021). Attention is Turing-complete. *Journal of Machine Learning Research*, 22(75), 1–35.
- id: arXiv:1901.03429 · JMLR 22(75)
- aporta: el transformer **con memoria externa no acotada** (contexto como cinta) es **Turing-completo**; sin ella, autómata finito. ⚠ la prueba exige precisión arbitraria y atención dura (idealización).

### `[bg]` Merrill & Sabharwal 2023 — The parallelism tradeoff
- Merrill, W. y Sabharwal, A. (2023). The parallelism tradeoff: limitations of log-precision transformers. *Transactions of the Association for Computational Linguistics*, 11, 531–545.
- id: doi:10.1162/tacl_a_00562 · arXiv:2207.00729
- aporta: un transformer fijo de **precisión logarítmica** cae en **TC⁰** (circuitos de umbral de profundidad constante): la cota honesta que separa el modelo idealizado (Turing-completo) del real.

### `[bg]` Gödel 1931 — Über formal unentscheidbare Sätze
- Gödel, K. (1931). Über formal unentscheidbare Sätze der Principia Mathematica und verwandter Systeme I. *Monatshefte für Mathematik und Physik*, 38, 173–198.
- id: doi:10.1007/BF01700692
- aporta: incompletitud — el **techo** del hilo de irreducibilidad; en el proyecto es solo la pregunta abierta "¿dónde cae el marco entero como sistema formal?" (trabajo futuro, `godel-lagrange-wittgenstein.md` §3), no un paso de carga.

## 16. No Free Lunch y coevolución

La división exacta de `no-free-lunch.md`. (Verificadas 2026-07-05.)

### `[bg]` Wolpert & Macready 1997 — No free lunch theorems for optimization
- Wolpert, D. H. y Macready, W. G. (1997). No free lunch theorems for optimization. *IEEE Transactions on Evolutionary Computation*, 1(1), 67–82.
- id: doi:10.1109/4235.585893
- aporta: promediado sobre todas las funciones de costo, ningún algoritmo domina ⇒ **ninguna subjetividad `S` es universalmente mejor** a entorno desconocido (§0: ninguna ruta es un escape libre, nivel de elección de regla).

### `[bg]` Wolpert & Macready 2005 — Coevolutionary free lunches
- Wolpert, D. H. y Macready, W. G. (2005). Coevolutionary free lunches. *IEEE Transactions on Evolutionary Computation*, 9(6), 721–735.
- id: doi:10.1109/TEVC.2005.856205
- aporta: en **self-play coevolutivo** los NFL **no** se trasladan — hay almuerzos gratis, hay estrategias dominantes. Corrige la lectura ingenua: "no hay ganador en P–E" es falso; el ganador lo fija el acoplamiento `γ`/`|λ|` (resultado del proyecto).

## 17. Álgebra geométrica (trabajo futuro)

La valencia multivector de `algebra-clifford.md` — dirección de modelado, no paso del
argumento. (Verificadas 2026-07-05.)

### `[bg]` Brehmer et al. 2023 — Geometric Algebra Transformer (GATr)
- Brehmer, J., de Haan, P., Behrends, S. y Cohen, T. (2023). Geometric algebra transformer. *Advances in Neural Information Processing Systems* 36 (NeurIPS 2023).
- id: arXiv:2305.18415
- aporta: atención sobre **multivectores** (álgebra geométrica proyectiva), equivariante E(3): existe y es sólida la atención multivector — resuelve geometría, no nuestra semántica `S/C`.

### `[bg]` Ruhe et al. 2023 — Clifford Group Equivariant Neural Networks
- Ruhe, D., Brandstetter, J. y Forré, P. (2023). Clifford group equivariant neural networks. *Advances in Neural Information Processing Systems* 36 (NeurIPS 2023).
- id: arXiv:2305.11141
- aporta: capas equivariantes sobre el grupo de Clifford respetando graduación y producto geométrico; el sustento técnico de una eventual valencia `⟨N,C⟩ + N∧C` (el término cuña = el "conflicto" que el escalar descarta).

### `[bg]` Doran y Lasenby 2003 — Geometric Algebra for Physicists (verificada 2026-07-09)
- Doran, C. y Lasenby, A. (2003). *Geometric Algebra for Physicists*. Cambridge: Cambridge University Press.
- id: ISBN 0-521-48022-1; doi:10.1017/CBO9780511807497
- aporta: la construcción estándar del isomorfismo bivectores↔matrices antisimétricas (`Λ²(ℝᵐ) ≅ 𝔰𝔬(m)`, vía el producto conmutador) que usa el paper Apéndice L (Lema 3) para identificar la parte antisimétrica `A` de `J=S_J+A` (Prop. 7, §4.5.5) con un bivector.

### `[P]` Pustejovsky 2026 — Toward a Functional Geometric Algebra for Natural Language Semantics
- Pustejovsky, J. (2026). Toward a functional geometric algebra for natural language semantics. (Brandeis University).
- id: arXiv:2604.25902
- aporta: muestra explícitamente cómo operaciones de álgebra geométrica ya implícitas en las arquitecturas de *transformers* actuales pueden hacerse explícitas — la misma lectura "atención estándar = proyección de grado 0 de una interacción multivectorial completa" que usa el Apéndice L/D de este proyecto como punto de partida, no citada hasta ahora. Hallazgo de la auditoría de literatura de 2026-08-07; predata la propia verificación bibliográfica de 2026-07-05 del proyecto, así que era alcanzable.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice L (preview §7 ítem 6), referencia 99), aplicado vía source-integration.

### `[P]` Ji 2026 — CliffordNet: All You Need is Geometric Algebra
- Ji, Z. (2026). CliffordNet: all you need is geometric algebra.
- id: arXiv:2601.06793
- aporta: usa `uv = u·v + u∧v` (escalar+bivector) como primitiva de interacción central para un *backbone* de visión — el mismo movimiento algebraico que el Apéndice L, en otro dominio (visión, no atención/lenguaje). No trata el grado 2 como "conflicto" ni estudia el límite de temperatura. Hallazgo de la auditoría de literatura de 2026-08-07.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice L (preview §7 ítem 6), referencia 57), aplicado vía source-integration.

## 18. Reglas, interpolación y significado

Lagrange–Kripke y Wittgenstein (`godel-lagrange-wittgenstein.md` §1–§2). (Verificadas 2026-07-05.)

### `[bg]` Berrut & Trefethen 2004 — Barycentric Lagrange interpolation
- Berrut, J.-P. y Trefethen, L. N. (2004). Barycentric Lagrange interpolation. *SIAM Review*, 46(3), 501–517.
- id: doi:10.1137/S0036144502417715
- aporta: la interpolación de Lagrange (forma baricéntrica, estable): **existencia** de una regla polinómica por finitos pares condición→valor. ⚠ ajustar la muestra ≠ alcanzabilidad de un estado-meta.

### `[bg]` Kripke 1982 — Wittgenstein on Rules and Private Language
- Kripke, S. A. (1982). *Wittgenstein on Rules and Private Language: An Elementary Exposition*. Cambridge, MA: Harvard University Press.
- id: ISBN 978-0-674-95401-4
- aporta: la paradoja del seguimiento de reglas (*quus*/*plus*): ningún conjunto finito de casos determina la regla — la **subdeterminación** fuera de la muestra.

### `[bg]` Wittgenstein 1953 — Philosophical Investigations
- Wittgenstein, L. (1953). *Philosophical Investigations* (trad. G. E. M. Anscombe). Oxford: Blackwell. (4ª ed. rev. Hacker–Schulte, Wiley-Blackwell 2009.)
- id: ISBN 978-1-4051-5928-9 (4ª ed.; la 1ª ed. 1953 es pre-ISBN)
- aporta: **significado = uso** — el puente conceptual que autoriza leer los pesos del softmax como uso-en-contexto (§0 del núcleo). Puente de modelado, no formalización de los juegos de lenguaje.

### `[bg]` Bender & Koller 2020 — Climbing towards NLU
- Bender, E. M. y Koller, A. (2020). Climbing towards NLU: on meaning, form, and understanding in the age of data. *Proceedings of the 58th Annual Meeting of the ACL*, pp. 5185–5198.
- id: doi:10.18653/v1/2020.acl-main.463 (ACL Anthology: 2020.acl-main.463)
- aporta: **advertencia, no apoyo** — la forma sola no da el significado; fija el límite declarado del puente Wittgenstein→atención.

## 19. Dos escalas de tiempo y juego de gradientes (etapa 4)

El sustento técnico del juego lento/rápido de `regla-forma-el-puente-ca.md` §5, ahora
**usado en el paper §4.5** (Hecho 5, Teorema 1, Proposiciones 6–8). (Verificada
2026-07-05.)

### `[P]` Borkar 1997 — Stochastic approximation with two time scales
- Borkar, V. S. (1997). Stochastic approximation with two time scales. *Systems & Control Letters*, 29(5), 291–294.
- id: doi:10.1016/S0167-6911(97)90015-3
- aporta: el teorema original de **dos escalas de tiempo**: la iteración lenta sigue la EDO promediada sobre el equilibrio rápido. Es el Hecho 5 del paper (importado); exige pasos decrecientes y capa rápida globalmente estable la estabilidad rápida.

### `[P]` Borkar 2008 — Stochastic Approximation (monografía)
- Borkar, V. S. (2008). *Stochastic Approximation: A Dynamical Systems Viewpoint*. Cambridge: Cambridge University Press.
- id: ISBN 978-0-521-51592-4
- aporta: la forma moderna del teorema de dos escalas (cap. 6): convergencia a conjuntos invariantes **internamente encadenado-transitivos** de la EDO lenta — la versión que enuncia el Hecho 5 del paper. (2ª ed. ampliada: Hindustan/Springer, 2022.)
- nota de rigor (referee 2026-07-07): esta conclusión **no** exige que la EDO lenta tenga un
  equilibrio globalmente estable — cubre por diseño ciclos límite y otros conjuntos
  no puntuales (mecanismo: pseudo-trayectoria asintótica, ver Benaïm 1999 y Borkar–Meyn
  2000 abajo). Se verificó esto porque una lectura ingenua del teorema podría sospechar lo
  contrario; confirmado por triangulación con fuentes secundarias independientes (Yaji y
  Bhatnagar, arXiv:1611.05961, restatement explícito) antes de aceptar el Hecho 5 tal como
  está enunciado en el paper.

### `[bg]` Benaïm 1999 — Dynamics of stochastic approximation algorithms
- Benaïm, M. (1999). Dynamics of stochastic approximation algorithms. En *Séminaire de Probabilités XXXIII* (J. Azéma, M. Émery, M. Ledoux y M. Yor, eds.), Lecture Notes in Mathematics 1709, pp. 1–68. Berlín: Springer.
- id: (Séminaire; sin DOI unificado — numdam.org/item/?id=SPS_1999__33__1_0) · doi:10.1007/BFb0096509
- aporta: el marco de **pseudo-trayectorias asintóticas** — el mecanismo por el cual un iterado con paso decreciente "rastrea" una EDO y su conjunto límite es, bajo acotación, un conjunto invariante internamente encadenado-transitivo del flujo (no necesariamente un punto). Es el fundamento general que hace correcta la conclusión del Hecho 5 sin exigir estabilidad de la EDO lenta.

### `[bg]` Borkar & Meyn 2000 — El método de la EDO
- Borkar, V. S. y Meyn, S. P. (2000). The O.D.E. method for convergence of stochastic approximation and reinforcement learning. *SIAM Journal on Control and Optimization*, 38(2), 447–469.
- id: doi:10.1137/S0363012997331639
- aporta: la versión de una escala del mismo mecanismo (pseudo-trayectoria → conjunto internamente encadenado-transitivo), a la que el caso de dos escalas se reduce una vez que la capa rápida se promedia sobre su equilibrio $x^*(\theta)$ — la pieza que cierra, con cita, el Hecho 5 del paper.

### `[bg]` Borkar 2025 — Stochastic approximation with two time scales: the general case
- Borkar, V. S. (2025). Stochastic approximation with two time scales: the general case. *Stochastic Processes and their Applications*, 190, 104759.
- id: doi:10.1016/j.spa.2025.104759 · arXiv:2412.19872
- aporta: generaliza el caso clásico **relevando la unicidad/estabilidad del equilibrio rápido** $\lambda(y)$ (permite múltiples equilibrios rápidos, vía inclusiones diferenciales). **No** es la referencia que el paper necesita: la estabilidad rápida del paper ya exige unicidad y estabilidad global de la capa rápida, así que el caso clásico (Borkar 1997/2008) basta y es el que se cita; verificado 2026-07-07 para no atribuir por error el Hecho 5 a este paper.

### `[P]` Kwon, Dotson, Chen & Xie 2024 — Two-timescale linear SA: constant stepsizes go a long way
- Kwon, J., Dotson, C., Chen, Y. y Xie, Z. (2024). Two-timescale linear stochastic approximation: constant stepsizes go a long way. (U. Wisconsin–Madison).
- id: arXiv:2410.13067
- aporta: prueba convergencia a una distribución estacionaria conjunta con pasos **constantes** y ruido markoviano — candidata directa para relajar exactamente el supuesto de pasos decrecientes que los pasos decrecientes/Hecho 5 exige y que el propio §5/Apéndice K.4 marca como el hueco "umbral rápido-lento". **No verificado todavía si sus hipótesis (no requiere el acoplamiento $\beta^2\ll\alpha$ de los análisis clásicos) encajan con la recursión real de la Definición 1** — mismo tipo de chequeo que ya se le hizo a Borkar 2025 arriba, pendiente de hacer con el mismo rigor antes de citarlo como si cerrara algo. Hallazgo de la auditoría de literatura de 2026-08-07.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice K.10, referencia 67), aplicado vía source-integration.

### `[P]` Shen & Chen 2022 — A single-timescale analysis for SA with multiple coupled sequences
- Shen, H. y Chen, T. (2022). A single-timescale analysis for stochastic approximation with multiple coupled sequences. *NeurIPS 2022* (oral).
- id: arXiv:2206.10414
- aporta: reemplaza el requisito de estabilidad global de la EDO por una condición de "suavidad de los puntos fijos" / monotonía fuerte, y obtiene tasas de tiempo finito de una sola escala — otra vía candidata, distinta de Kwon et al., para relajar la hipótesis de la estabilidad rápida. Mismo estatus: no verificado contra la Definición 1 real. Hallazgo de la auditoría de literatura de 2026-08-07.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice K.10, referencia 118), aplicado vía source-integration.

### `[P]` Ratliff, Burden & Sastry 2016 — Local Nash en juegos continuos
- Ratliff, L. J., Burden, S. A. y Sastry, S. S. (2016). On the characterization of local Nash equilibria in continuous games. *IEEE Transactions on Automatic Control*, 61(8), 2301–2307.
- id: doi:10.1109/TAC.2016.2583518
- aporta: condiciones de primer y **segundo orden** del equilibrio de **Nash diferencial**; sostiene la Proposición 6 del paper (estacionario = necesario, no suficiente).

### `[P]` Mazumdar, Ratliff & Sastry 2020 — Gradient play: patologías
- Mazumdar, E., Ratliff, L. J. y Sastry, S. S. (2020). On gradient-based learning in continuous games. *SIAM Journal on Mathematics of Data Science*, 2(1), 103–131.
- id: doi:10.1137/18M1231298
- aporta: el juego de gradientes puede **evitar equilibrios de Nash** y converger a atractores que no son Nash. Nuestra Proposición 8 exhibe la patología en forma cerrada (Nash miope estricto + escape).

### `[P]` Balduzzi et al. 2018 — Mecánica de juegos diferenciables
- Balduzzi, D., Racanière, S., Martens, J., Foerster, J., Tuyls, K. y Graepel, T. (2018). The mechanics of n-player differentiable games. *Proceedings of the 35th International Conference on Machine Learning*, PMLR 80, 354–363.
- id: PMLR 80:354–363 (proceedings.mlr.press/v80/balduzzi18a) · arXiv:1802.05642
- aporta: descomposición del campo del juego en parte **potencial** y **hamiltoniana** — no un análogo, sino **la misma descomposición** que $J = S_J + A$ (Proposición 7): $S_J$ = parte potencial, $A$ = parte hamiltoniana. Consecuencia no explotada aún (ver `sources/juego-lento-literatura-externa.md §1-2`): Balduzzi define el **Symplectic Gradient Adjustment**, un algoritmo que estabiliza justo el régimen rotacional $A\neq0$ que este proyecto identifica como la Reina Roja de reglas — una cura ya publicada, candidata a probarse sobre el caso LQ de la Proposición 8.

### `[P]` Bendixson 1902 — cota espectral de la parte simétrica
- Bendixson, I. (1902). Sur les racines d'une équation fondamentale. *Acta Mathematica*, 25, 359–365.
- id: doi:10.1007/BF02419030
- aporta: $\mathrm{Re}\,\lambda(J) \in [\lambda_{\min}(S_J), \lambda_{\max}(S_J)]$ — la cota que hace de $S_J$ el árbitro de la parte real y de $A$ el motor de la rotación (Proposición 7; la prueba del paper es autocontenida, la cita es de procedencia).

### `[P]` Khalil 2002 — Nonlinear Systems
- Khalil, H. K. (2002). *Nonlinear Systems* (3ª ed.). Upper Saddle River: Prentice Hall.
- id: ISBN 978-0-13-067389-3
- aporta: el método indirecto de Lyapunov (cap. 4): **inestabilidad** por linealización — el único paso importado de la demostración del Teorema 1 (la parte estable se prueba autocontenida vía ecuación de Lyapunov).

### `[P]` Horn–Johnson 1991 — Topics in Matrix Analysis, §2.2
- Horn, R. A. y Johnson, C. R. (1991). *Topics in Matrix Analysis*. Cambridge: Cambridge University Press.
- id: doi:10.1017/CBO9780511840371 (1ª ed. 1991; rústica 1994; cap. 2 «Stable matrices and inertia», §2.2 «Lyapunov's theorem», p. 95 — verificado contra el índice editorial 2026-09-23)
- aporta: el teorema clásico de Lyapunov — $J$ positivo-estable + $Q\succ0$ simétrica $\Rightarrow$ existe única $P\succ0$ simétrica con $J^\top P+PJ=Q$ — la existencia que el Teorema 1 empaqueta como hipótesis dentro de `lyap_certificate` (`Teorema1LocalStabilityAssembled.v`). Importación deliberada: las dos rutas de prueba (integral impropia, operador de Sylvester) topan con infraestructura que este build no tiene (sin Coquelicot, sin autovalores complejos) — ver fila Teorema 1 de `sources/coq-verification-table.md`.

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Borkar 2002 — Probabilidad de lock-in
- Borkar, V. S. (2002). On the lock-in probability of stochastic approximation. *Combinatorics, Probability and Computing*, 11(1), 11–20.
- id: doi:10.1017/S0963548301004953
- aporta: aproximación estocástica con hipótesis locales; relocaliza el problema a la permanencia en la cuenca.

### `[P]` Sarkar y Aggarwal 2026 — Dos escalas no lineal: transición de fase
- Sarkar, D. y Aggarwal, V. (2026). Nonlinear two-time-scale stochastic approximation: a sharp phase transition and how to beat it. *arXiv preprint*.
- id: arXiv:2606.14488
- aporta: transferencia local a dos escalas no lineal; tampoco cierra la estabilidad rápida global.

### `[P]` Fiez, Chasnov y Ratliff 2020 — Dinámica en juegos de Stackelberg
- Fiez, T., Chasnov, B. y Ratliff, L. J. (2020). Implicit learning dynamics in Stackelberg games: equilibria characterization, convergence analysis, and empirical study. *ICML 2020*, PMLR 119, 3133–3144.
- id: (sin DOI) proceedings.mlr.press/v119/fiez20a.html
- aporta: juegos diferenciables jerárquicos con convergencia local y comportamiento rotacional en GANs.

### `[P]` Mertikopoulos, Papadimitriou y Piliouras 2018 — Ciclos en aprendizaje regularizado adversarial
- Mertikopoulos, P., Papadimitriou, C. H. y Piliouras, G. (2018). Cycles in adversarial regularized learning. *SODA 2018*, 2703–2717.
- id: doi:10.1137/1.9781611975031.172 · arXiv:1709.02738
- aporta: recurrencia de Poincaré en suma cero, la contrapartida global de la parte antisimétrica (Proposición 7).

### `[P]` Absil, Mahony y Andrews 2005 — Convergencia de iterados en costos analíticos
- Absil, P.-A., Mahony, R. y Andrews, B. (2005). Convergence of the iterates of descent methods for analytic cost functions. *SIAM Journal on Optimization*, 16(2), 531–547.
- id: doi:10.1137/040605266
- aporta: Łojasiewicz con descenso fuerte eleva (ii) a convergencia de cada órbita a un equilibrio (paso no mecanizado).

### `[P]` Fenichel 1972 — Variedades normalmente hiperbólicas
- Fenichel, N. (1972). Persistence and smoothness of invariant manifolds for flows. *Indiana University Mathematics Journal*, 21(3), 193–226.
- id: doi:10.1512/iumj.1972.21.21017
- aporta: persistencia de la órbita de estacionarios si es normalmente hiperbólica (lo que se mide en K.1).

### `[P]` Ambrosetti y Rabinowitz 1973 — Paso de montaña
- Ambrosetti, A. y Rabinowitz, P. H. (1973). Dual variational methods in critical point theory and applications. *Journal of Functional Analysis*, 14(4), 349–381.
- id: doi:10.1016/0022-1236(73)90051-7
- aporta: el teorema del paso de montaña da el tercer punto crítico (silla) de $\Phi$.

### `[P]` Kuznetsov 2004 — Elements of Applied Bifurcation Theory
- Kuznetsov, Yu. A. (2004). *Elements of Applied Bifurcation Theory* (3.ª ed.). Applied Mathematical Sciences 112. Springer.
- id: doi:10.1007/978-1-4757-3978-7
- aporta: procedimiento de cálculo del primer coeficiente de Lyapunov (Hopf sub/supercrítico, §3.4).

### `[P]` Elaydi 2005 — An Introduction to Difference Equations
- Elaydi, S. (2005). *An Introduction to Difference Equations* (3.ª ed.). Springer.
- id: doi:10.1007/0-387-27602-5
- aporta: método indirecto de Lyapunov para sistemas discretos (cap. 1).

### `[P]` Mann 1953 — Métodos de valor medio en iteración
- Mann, W. R. (1953). Mean value methods in iteration. *Proceedings of the American Mathematical Society*, 4(3), 506–510.
- id: doi:10.1090/S0002-9939-1953-0054846-3
- aporta: la iteración amortiguada (Krasnoselskii–Mann), el "segundo eje" del umbral rápido (K.3).

### `[P]` Krasnosel'skii 1955 — Dos observaciones sobre aproximaciones sucesivas
- Krasnosel'skii, M. A. (1955). Two remarks on the method of successive approximations. *Uspekhi Matematicheskikh Nauk*, 10(1), 123–127.
- id: (sin DOI) Math-Net.Ru rm7954
- aporta: el promedio que hace converger la iteración de un no-expansivo (cableado amortiguado de K.3).

### `[P]` Opial 1967 — Convergencia débil de aproximaciones sucesivas
- Opial, Z. (1967). Weak convergence of the sequence of successive approximations for nonexpansive mappings. *Bulletin of the AMS*, 73(4), 591–597.
- id: doi:10.1090/S0002-9904-1967-11761-0
- aporta: hecho externo importado en el régimen no estricto de K.3 (convergencia del iterado KM).

### `[P]` Brouwer 1911 — Punto fijo
- Brouwer, L. E. J. (1911). Über Abbildung von Mannigfaltigkeiten. *Mathematische Annalen*, 71(1), 97–115.
- id: doi:10.1007/BF01456931
- aporta: existencia del punto fijo, hecho externo importado en el régimen no estricto de K.3.

### `[P]` Baillon y Haddad 1977 — Operadores angle-bornés
- Baillon, J.-B. y Haddad, G. (1977). Quelques propriétés des opérateurs angle-bornés et n-cycliquement monotones. *Israel Journal of Mathematics*, 26(2), 137–150.
- id: doi:10.1007/BF03007664
- aporta: cociercividad desde el Jacobiano (Baillon–Haddad perturbado), que acota $\varsigma$ y fija $\eta_0=2/L$ en K.13.

### `[P]` Popoviciu 1935 — Desigualdad de varianzas
- Popoviciu, T. (1935). Sur les équations algébriques ayant toutes leurs racines réelles. *Mathematica (Cluj)*, 9, 129–145.
- id: (sin DOI) ictp.acad.ro/on-algebraic-equations-having-all-their-roots-real/
- aporta: varianza acotada por el rango, que da la cota uniforme del Jacobiano $\|Db\|\le\|W_q\|\|W_k\|\|W_v\|R_E^2/T$.

Also upgrade the existing **Benaïm 1999** entry:
- id: doi:10.1007/BFb0096509 (Lecture Notes in Mathematics 1709, 1–68)

## 20. Ideas del usuario, 2026-07-09 (disonancia, opcionalidad, observabilidad)

Checkpoint de citas verificadas para el lote de ideas incorporado el 2026-07-09: disonancia
entre reglas (§7 ítem 6 del paper), opcionalidad/*empowerment* (§2.3), dependencia de
caminos como percolación (§7 ítem 7), y observabilidad de $p,E,S,C$ (§7 ítem 8). Ver
`sources/disonancia-reglas.md` y `sources/complejidad-combinatoria.md` §4/§4b.

### `[bg]` Plomp & Levelt 1965 — Tonal consonance and critical bandwidth
- Plomp, R. y Levelt, W. J. M. (1965). Tonal consonance and critical bandwidth. *The Journal of the Acoustical Society of America*, 38(4), 548–560.
- id: doi:10.1121/1.1909741
- aporta: la curva empírica original de disonancia entre dos tonos puros, máxima a ~1/4 del ancho de banda crítico. Origen de la pregunta del usuario (vía aatishb.com/dissonance/), no desarrollado como resultado del paper: falta un modelo de dos frecuencias propias por regla (§6 de `disonancia-reglas.md`).

### `[bg]` Sethares 2005 — Tuning, Timbre, Spectrum, Scale
- Sethares, W. A. (2005). *Tuning, Timbre, Spectrum, Scale* (2ª ed.). Londres: Springer.
- id: ISBN 978-1-85233-797-1
- aporta: generaliza Plomp–Levelt a espectros arbitrarios (no sólo tonos puros), forma cerrada. Origen (vía sethares.engr.wisc.edu/ttss.html); mismo estatus que la entrada anterior.

### `[bg]` Achlioptas, D'Souza & Spencer 2009 — Explosive percolation
- Achlioptas, D., D'Souza, R. M. y Spencer, J. (2009). Explosive percolation in random networks. *Science*, 323(5920), 1453–1455.
- id: doi:10.1126/science.1167782
- aporta: percolación donde la **regla de selección** del enlace a agregar, no sólo el número de pasos, decide si la transición de fase es continua o abrupta — candidato para formalizar "dependencia de caminos" sobre la frontera crítica del paper (Apéndice B). No propuesto con precisión (paper §5, ítem 7).

### `[bg]` Klyubin, Polani & Nehaniv 2005 — Empowerment
- Klyubin, A. S., Polani, D. y Nehaniv, C. L. (2005). Empowerment: a universal agent-centric measure of control. *2005 IEEE Congress on Evolutionary Computation*, vol. 1, 128–135.
- id: doi:10.1109/CEC.2005.1554676
- aporta: formaliza "opcionalidad" como capacidad de canal entre acciones y estado futuro, $\mathfrak{E}=\max I(\text{acción};\text{estado}_{t+k})$ — la lectura propuesta en paper §2.3 para afinar "seguir jugando" (Carse, 1986) más allá de la mera supervivencia.

### `[bg]` Odrzywołek 2026 — eml: un operador para todas las funciones elementales
- Odrzywołek, A. (2026). All elementary functions from a single binary operator. Preprint, **aún no revisado por pares**.
- id: arXiv:2603.21852
- aporta: $\mathrm{eml}(x,y)=\exp(x)-\ln(y)$ genera por composición las funciones elementales usuales. Citado en el paper (Apéndice C) sólo como curiosidad de vocabulario — el aparato del paper ya vive en $\exp$/$\ln$ —, sin carga argumental ni consecuencia afirmada.

### `[bg]` Elhage et al. 2021 — A Mathematical Framework for Transformer Circuits
- Elhage, N., Nanda, N., Olsson, C., Joseph, N., Mann, B., Askell, A. et al. (2021). A mathematical framework for transformer circuits. *Transformer Circuits Thread*.
- id: transformer-circuits.pub/2021/framework/index.html
- aporta: marco de interpretabilidad mecanicista para circuitos de atención — candidato instrumental para leer $S,C$ en un modelo real (paper §5, ítem 8); no aplicado aquí.

### `[bg]` Bricken et al. 2023 — Towards Monosemanticity
- Bricken, T., Templeton, A., Batson, J., Chen, B., Jermyn, A. et al. (2023). Towards monosemanticity: decomposing language models with dictionary learning. *Transformer Circuits Thread*.
- id: transformer-circuits.pub/2023/monosemantic-features
- aporta: diccionarios dispersos que extraen rasgos monosemánticos de las activaciones — otro candidato instrumental para §7 ítem 8; no aplicado aquí.

### `[bg]` Meng, Bau, Andonian & Belinkov 2022 — ROME
- Meng, K., Bau, D., Andonian, A. y Belinkov, Y. (2022). Locating and editing factual associations in GPT. *Advances in Neural Information Processing Systems* 35 (NeurIPS 2022).
- id: arXiv:2202.05262
- aporta: trazado causal/edición dirigida para localizar dónde vive una asociación factual — candidato instrumental para §7 ítem 8; no aplicado aquí.

### `[bg]` Gurnee et al. 2026 — Global workspace / J-lens
- Gurnee, W., Sofroniew, N., Pearce, A., Piotrowski, M., Kauvar, I. et al. (2026). Verbalizable representations form a global workspace in language models. *Transformer Circuits Thread*.
- id: transformer-circuits.pub/2026/workspace/index.html
- aporta: el "lente de Jacobiano" (*J-lens*) localiza, por token de vocabulario, el patrón de activación que más eleva su probabilidad; ese patrón coincide con el que el modelo usa para razonar en silencio y puede verbalizar ("espacio-J"). Candidato instrumental para §7 ítem 8. ⚠ **homónimo fuerte y verificado**: este "espacio-J"/Jacobiano (sobre activaciones y vocabulario) **no** es el Jacobiano del juego $J=S_J+A$ del paper (sobre reglas, §4.5/Apéndice D); comparten letra y la noción genérica de derivada linealizada, no referente.

<!-- agregadas 2026-11-06: identificador verificado en la fuente (Crossref, arXiv, Math-Net.Ru, RePEc, Open Library) -->

### `[P]` Luft e Ingham 1955 — La ventana de Johari
- Luft, J. y Ingham, H. (1955). The Johari window, a graphic model of interpersonal awareness. *Proceedings of the Western Training Laboratory in Group Development*. Los Ángeles: UCLA.
- id: (sin DOI; actas no digitalizadas)
- aporta: la matriz de Johari, hoy sólo una taxonomía (la Definición 1 no da un $C$ único que particionar).

### `[P]` Rumsfeld 2002 — "known unknowns"
- Rumsfeld, D. (2002). DoD news briefing, 12 de febrero de 2002. Departamento de Defensa de EE. UU., transcripción oficial.
- id: (sin DOI) espejo: globalsecurity.org/military/library/news/2002/02/mil-020212-usia01.htm (defense.gov no accesible al verificar)
- aporta: origen de la frase popular; el objeto formal es de Luft e Ingham (1955).

## 21. Exploración 2026-07-10 (conexiones perdidas e importaciones cruzadas)

Checkpoint de citas verificadas para el lote de conexiones/ideas de `sources/juego-lento-literatura-externa.md`, `sources/algebra-clifford.md §6`, `sources/complejidad-combinatoria.md §4c`, `sources/shannon-entropia-informacion.md` y `sources/bisimulacion.md §2b`
(lectura completa del corpus, agente Opus). Ninguna de estas referencias está todavía
citada en `manuscript/paper.md` — son candidatas, no incorporaciones; ver el documento de
exploración para el razonamiento completo detrás de cada una.

### `[bg]` Dieckmann & Law 1996 — La ecuación canónica de la dinámica adaptativa
- Dieckmann, U. y Law, R. (1996). The dynamical theory of coevolution: a derivation from stochastic ecological processes. *Journal of Mathematical Biology*, 34(5-6), 579–612.
- id: doi:10.1007/BF02409751
- aporta: la "ecuación canónica" de la dinámica adaptativa — la reducción de una capa ecológica rápida a una EDO lenta sobre el espacio de estrategias — es, derivada de forma independiente en biología, el mismo objeto que la reducción de Borkar del proyecto (`θ̇=-ḡ(θ)`, §4.5). Ver `sources/juego-lento-literatura-externa.md §9`.

### `[bg]` Geritz, Kisdi, Meszéna & Metz 1998 — Estrategias evolutivamente singulares
- Geritz, S. A. H., Kisdi, É., Meszéna, G. y Metz, J. A. J. (1998). Evolutionarily singular strategies and the adaptive growth and branching of the evolutionary tree. *Evolutionary Ecology*, 12(1), 35–57.
- id: doi:10.1023/A:1006554906681
- aporta: distingue **estabilidad de convergencia** (¿el gradiente lleva a la estrategia singular?) de **estabilidad evolutiva/ESS** (¿es invadible?) — dos condiciones de Jacobiano distintas, más finas que el criterio único de estabilidad local del Teorema 1; introduce el **branching evolutivo**, un destino cualitativo sin columna propia en la tabla periódica del proyecto. Ver `sources/juego-lento-literatura-externa.md §9`.

### `[bg]` Neubert & Caswell 1997 — Reactividad ecológica
- Neubert, M. G. y Caswell, H. (1997). Alternatives to resilience for measuring the responses of ecological systems to perturbations. *Ecology*, 78(3), 653–665.
- id: doi:10.1890/0012-9658(1997)078[0653:ATRFMT]2.0.CO;2
- aporta: la **reactividad** `λ_max(½(J+Jᵀ))` cuantifica la amplificación transitoria máxima de un sistema aun cuando todos los `|λ|<1` (no-normalidad) — misma forma que `λ_max(S_J)` del proyecto (Proposición 5), aplicada aquí a `E` en vez de a `J`. **Integrado 2026-08-06** en `manuscript/paper.md`, Apéndice B ("Qué reemplaza a λ cuando E es lineal pero no tiene autovector real útil"), citado como referencia 88. Ver `sources/caso-autovector-y-general.md §2`.

### `[P]` Dahlquist 1958 / Lozinskii 1958–59 — abscisa numérica / norma logarítmica
- Dahlquist, G. (1958). Stability and error bounds in the numerical integration of ordinary differential equations. Tesis doctoral, Uppsala. · Lozinskii, S. M. (1958–59). Error estimate for numerical integration of ordinary differential equations. *Izv. Vyssh. Uchebn. Zaved. Matematika*.
- id: (pre-DOI; ver Söderlind 2006, "The logarithmic norm. History and modern theory", *BIT Numerical Mathematics* 46, 631–652, doi:10.1007/s10543-006-0069-9, para la genealogía completa) · Math-Net.Ru: ivm2980 (1958, n.º 5, 52–90), ivm2837 (carta, 1959) · Open Library: OL5962678W
- aporta: el mismo objeto que Neubert–Caswell (`λ_max` de la parte simétrica de un Jacobiano) es ~40 años **anterior** bajo el nombre de **abscisa numérica** / **norma logarítmica** (medida matricial) en análisis numérico/teoría de control, usado para acotar el crecimiento transitorio de sistemas lineales no-normales. Enriquece —no reemplaza— la cita ecológica ya usada; hallazgo de la auditoría de literatura de 2026-08-07.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice B, referencia 32 (Dahlquist) y 77 (Lozinskii)), aplicado vía source-integration.

### `[P]` Asllani & Carletti 2018 — Topological resilience in non-normal networked systems
- Asllani, M. y Carletti, T. (2018). Topological resilience in non-normal networked systems. *Physical Review E*, 97(4), 042302.
- id: arXiv:1706.02703 · doi:10.1103/PhysRevE.97.042302
- aporta: usa la misma cantidad (autovalor máximo de la parte simetrizada del Jacobiano) para explicar amplificación transitoria no-normal específicamente en **redes** — tercera instancia del mismo objeto, en ciencia de redes en vez de ecología o control. Hallazgo de la auditoría de literatura de 2026-08-07.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice B, referencia 3), aplicado vía source-integration.

### `[bg]` Foerster et al. 2018 — Learning with Opponent-Learning Awareness (LOLA)
- Foerster, J., Chen, R. Y., Al-Shedivat, M., Whiteson, S., Abbeel, P. y Mordatch, I. (2018). Learning with opponent-learning awareness. *Proceedings of the 17th International Conference on Autonomous Agents and MultiAgent Systems (AAMAS)*, 122–130.
- id: arXiv:1709.04326
- aporta: modifica el aprendizaje incluyendo el término de cómo el propio update mueve la política del otro jugador — exactamente el objeto `∂_θx*` que la Proposición 12 aísla como el origen íntegro de la parte antisimétrica `A` (Reina Roja de reglas). Ver `sources/juego-lento-literatura-externa.md §9`.

### `[bg]` Letcher et al. 2019 — Stable Opponent Shaping (SOS)
- Letcher, A., Foerster, J., Balduzzi, D., Rocktäschel, T. y Whiteson, S. (2019). Stable opponent shaping in differentiable games. *International Conference on Learning Representations (ICLR)*.
- id: arXiv:1811.08469
- aporta: versión de LOLA con garantías de convergencia local — candidata adicional (junto con SGA de Balduzzi 2018 y *consensus optimization* de Mescheder 2017) para "curar" el régimen rotacional `A≠0`. Ver `sources/juego-lento-literatura-externa.md §1, §9`.

### `[bg]` Theocharis 1960 — Estabilidad del oligopolio de Cournot
- Theocharis, R. D. (1960). On the stability of the Cournot solution on the oligopoly problem. *The Review of Economic Studies*, 27(2), 133–134.
- id: doi:10.2307/2296135
- aporta: precedente de 1960, en teoría de juegos económica, del patrón "`m=2` estable / `m≥3` inestable" que el proyecto rederiva vía Poincaré–Bendixson (Proposición 15/16): con *best-response* dinámico, el equilibrio de Cournot es estable con 2 firmas pero oscila/diverge con 3 o más. Ver `sources/juego-lento-literatura-externa.md §6, §9`.

### `[bg]` Monderer & Shapley 1996 — Juegos potenciales
- Monderer, D. y Shapley, L. S. (1996). Potential games. *Games and Economic Behavior*, 14(1), 124–143.
- id: doi:10.1006/game.1996.0044
- aporta: define formalmente los juegos con función potencial (donde *best-response* converge) — el ancla del lado "`S_J` puro" de la identificación Bendixson = potencial/hamiltoniano de Balduzzi 2018. Ver `sources/juego-lento-literatura-externa.md §2`.

### `[bg]` Mescheder, Nowozin & Geiger 2017 — Consensus optimization para GANs
- Mescheder, L., Nowozin, S. y Geiger, A. (2017). The numerics of GANs. *Advances in Neural Information Processing Systems (NeurIPS)*, 30.
- id: arXiv:1705.10461
- aporta: el estabilizador *consensus optimization* añade el gradiente de `½‖campo vectorial‖²` al entrenamiento de GANs — algebraicamente, agregar una parte simétrica `S_J≻0` al Jacobiano del juego, la misma cura que la Proposición 13 describe. Ver `sources/juego-lento-literatura-externa.md §8`.

### `[bg]` Mescheder, Geiger & Nowozin 2018 — Dirac-GAN
- Mescheder, L., Geiger, A. y Nowozin, S. (2018). Which training methods for GANs do actually converge? *Proceedings of the 35th International Conference on Machine Learning*, PMLR 80, 3481–3490.
- id: PMLR 80:3481–3490 (proceedings.mlr.press/v80/mescheder18a) · arXiv:1801.04406
- aporta: el modelo mínimo Dirac-GAN tiene, término a término, la misma estructura de no-convergencia por autovalores imaginarios puros que el juego LQ de la Proposición 8 — instancia empírica ya estudiada del mismo ciclo. Ver `sources/juego-lento-literatura-externa.md §8`.

### `[bg]` Zhai et al. 2023 — Colapso de entropía de atención
- Zhai, S., Likhomanenko, T., Littwin, E., Busbridge, D., Ramapuram, J., Zhang, Y., Gu, J. y Susskind, J. M. (2023). Stabilizing transformer training by preventing attention entropy collapse. *Proceedings of the 40th International Conference on Machine Learning*, PMLR 202, 40770–40803.
- id: arXiv:2303.06296
- aporta: cuando la entropía de los pesos de atención `H(w)→0`, el entrenamiento de transformers se desestabiliza — evidencia empírica independiente de que el rincón frío del *softmax* (`T→0`, AC duro) es un borde y no un óptimo, para un modelo que efectivamente aprende. Ver `sources/shannon-entropia-informacion.md`.

### `[bg]` Pinkard & Waller 2022 — Introducción visual a la teoría de la información
- Pinkard, H. y Waller, L. (2022). A visual introduction to information theory. arXiv preprint.
- id: arXiv:2206.07867
- aporta: deriva entropía, información mutua y capacidad de canal desde la probabilidad básica con intuición visual — ancla pedagógica para el aparato de `H(w)`, `𝔈` (empoderamiento) y el techo `ln|alfabeto|` que el proyecto usa disperso entre Shannon 1948, Jaynes 1957 y Klyubin–Polani–Nehaniv 2005. Ver `sources/shannon-entropia-informacion.md`.

---

## 22. Aplicabilidad institucional (Orban, gemelos digitales) y medición formal de la libertad (Carter/Pattanaik–Xu/Sen)

Checkpoint de citas verificadas para dos hilos de la sesión 2026-07-13: (a) el
candidato de aplicabilidad de `sources/areas-de-aplicabilidad.md` §1–2 (Orban 2026,
gemelos digitales sociales); (b) la crítica de un revisor externo — el paper reclama
"definir, formalizar y cuantificar" la libertad sin engancharse con la literatura de
30 años de medición formal de la libertad en teoría de la elección social
(Pattanaik–Xu, Carter, Sen, Sugden, van Hees). Ninguna de estas diez referencias
está todavía citada en `manuscript/paper.md` — son candidatas verificadas, no
incorporaciones. **Nota de proceso:** las 10 entradas fueron insertadas por error
directamente en la lista de Referencias de `manuscript/paper.md` antes de pasar por
este archivo intermedio; el usuario pidió priorizar el contenido y arreglar el
orden de bibliografía al final — ver TODOS.md.

### `[bg]` Orban 2026 — Civilizational Metamaterials
- Orban, D. (2026). Civilizational Metamaterials: Engineering Coordination Under Capability Gradients and Structural Turbulence. Aceptado en AGI-26 (Springer LNAI).
- id: arXiv:2606.00235
- aporta: candidato de **aplicabilidad, no de identificación** — $R_{\text{eff}}=\beta(1-\rho)(1-\tau)(1-\gamma\rho\tau)$ es un ansatz fenomenológico (los autores: "justificación empírica, como Hooke u Ohm") con umbral $R_{\text{eff}}=1$ heredado de procesos de ramificación/epidemiología, sin autovalores/Jacobiano/atención. Ver `sources/areas-de-aplicabilidad.md §1`.
- notación: ⚠ su `ρ` (fidelidad de procedencia) no es nuestro `ρ(J)` (radio espectral, Proposición 4) — homónimo puro, distinto objeto.

### `[bg]` Qanazi, Leclerc & Bosredon 2025 — Gemelos digitales sociales urbanos
- Qanazi, S., Leclerc, E. y Bosredon, P. (2025). Integrating social dimensions into urban digital twins: a review and proposed framework for social digital twins. *Smart Cities*, 8(1), 23.
- id: doi:10.3390/smartcities8010023
- aporta: paper de revisión, sin identificación matemática específica — dominio de aplicación: un gemelo digital social es candidato a formalizarse como el par (persona-vector, entorno-matriz) de Definición 1. Texto completo no accesible (403 en MDPI y ResearchGate); leído solo a nivel resumen/búsqueda. Ver `sources/areas-de-aplicabilidad.md §2`.

### `[bg]` Gürcan, Falck, Rousseau & Lima 2025 — Plataforma de gemelos digitales sociales con LLM
- Gürcan, Ö., Falck, V., Rousseau, M. G. y Lima, L. L. (2025). Towards an LLM-powered social digital twinning platform.
- id: arXiv:2505.10681
- aporta: candidato más concreto que Qanazi et al. — separa explícitamente una capa física determinista de una capa social (agentes LLM) descrita como "frontera epistémica desconocida"; si esos agentes son modelos de atención (Observación 1), la libertad-de-meta/continuación de este paper podría usarse como métrica de salud del gemelo simulado. Leído a texto completo (no solo resumen). Ver `sources/areas-de-aplicabilidad.md §2`.

### `[bg]` Batel & Aharon-Gutman 2023 — El giro social en gemelos digitales urbanos
- Batel, Y. R. y Aharon-Gutman, M. (2023). The social digital twin: the social turn in the field of smart cities. *Environment and Planning B: Urban Analytics and City Science*, 50(6), 1455–1470.
- id: doi:10.1177/23998083221137079
- aporta: precursor (2023) del framework de Qanazi et al. (2025) — mismo dominio de aplicabilidad, no leído en profundidad todavía.

### `[bg]` Carter 1999 — A Measure of Freedom
- Carter, I. (1999). *A Measure of Freedom*. Oxford: Oxford University Press.
- id: ISBN 0-19-829453-0 · doi:10.1093/0198294530.001.0001
- aporta: primer tratamiento sistemático filosófico de juicios de **grado** de libertad ("no-específica" vs. "específica"); el paper del proyecto no se posiciona todavía contra esta literatura pese a reclamar "definir/formalizar/cuantificar" la libertad — gap señalado por revisor externo, 2026-07-13.

### `[bg]` Pattanaik & Xu 1990 — Ranking de conjuntos de oportunidad
- Pattanaik, P. K. y Xu, Y. (1990). On ranking opportunity sets in terms of freedom of choice. *Recherches Économiques de Louvain*, 56(3-4), 383–390.
- id: doi:10.1017/S0770451800043955
- aporta: axiomatización seminal de la regla de cardinalidad (más alternativas = más libertad) para *ranking* de conjuntos de oportunidad — la contraparte **estática** de axiomas a la que la libertad-de-meta dinámica ($\mathcal{L}=1-\gamma(v)$, Definición 4) tendría que compararse explícitamente.

### `[bg]` Sen 1985 — Commodities and Capabilities
- Sen, A. (1985). *Commodities and Capabilities*. Amsterdam: North-Holland.
- id: ISBN 0-444-87730-2
- aporta: origen del enfoque de capacidades — la libertad como conjunto de *funcionamientos* alcanzables, no solo el resultado elegido.

### `[bg]` Sen 1992 — Inequality Reexamined
- Sen, A. (1992). *Inequality Reexamined*. Oxford: Clarendon Press / Cambridge, MA: Harvard University Press.
- id: ISBN 0-19-828334-2
- aporta: extensión y defensa madura del enfoque de capacidades contra críticas operacionales — ver Sugden 1993 abajo, la reseña que originó esa crítica.

### `[bg]` Sugden 1993 — Reseña crítica de Inequality Reexamined
- Sugden, R. (1993). Welfare, resources, and capabilities: a review of *Inequality Reexamined* by Amartya Sen. *Journal of Economic Literature*, 31(4), 1947–1962.
- id: (sin DOI confirmado; JSTOR 2728383) · RePEc:aea:jeclit:v:31:y:1993:i:4:p:1947-62 (el «JSTOR 2728383» no pudo verificarse)
- aporta: crítica influyente de que el enfoque de capacidades de Sen no ofrece un marco operacional coherente para comparar bienestar interpersonalmente — el contrapunto necesario si el proyecto se compara con Sen, no solo lo cita.

### `[bg]` Van Hees 1998 — Análisis de la libertad negativa
- Van Hees, M. (1998). On the analysis of negative freedom. *Theory and Decision*, 45(2), 175–197.
- id: doi:10.1023/A:1004938512267
- aporta: formalización de la libertad negativa (ausencia de restricciones) en términos de teoría de la elección social — tercera esquina de la literatura (junto a Pattanaik–Xu y Carter) contra la que el revisor pide posicionar Definición 4/Proposición 4. No rankea conjuntos de oportunidad sino **situaciones** $(F,X)$ ($F$ factible, $X\subseteq F$ oportunidad) — el intento más cercano de esta literatura a incorporar dinámica.

### `[bg]` Sugden 1998 — The Metric of Opportunity
- Sugden, R. (1998). The metric of opportunity. *Economics and Philosophy*, 14(2), 307–337.
- id: doi:10.1017/S0266267100003874
- ⚠ nota de metadatos: Crossref registra el apellido como "Sudgen" (errata del editor); el autor real es Robert Sugden. No propagar la errata.
- aporta: el trabajo de Sugden sobre diversidad/valor de las opciones contra la mera regla de cardinalidad — distinto de Sugden 1993 arriba, que es una reseña de Sen, no una crítica de cardinalidad.

### `[bg]` Van Hees 2004 — Freedom of choice and diversity of options
- Van Hees, M. (2004). Freedom of choice and diversity of options: some difficulties. *Social Choice and Welfare*, 22(1), 253–266.
- id: doi:10.1007/s00355-003-0285-z
- aporta: el trabajo de van Hees sobre diversidad de opciones — nota el subtítulo: argumenta *dificultades* contra la facilidad de medidas sensibles a diversidad, no a favor de ellas.

### `[bg]` Berlin 1958/2002 — Two Concepts of Liberty
- Berlin, I. (1958). *Two Concepts of Liberty: An Inaugural Lecture delivered before the University of Oxford on 31 October 1958*. Oxford: Clarendon Press. (Folleto, 57 pp.; OCLC 977132.)
- Reimpresión canónica citable: Berlin, I. (2002). *Liberty*, ed. H. Hardy. Oxford: Oxford University Press, pp. 166–217.
- id: ISBN 9780199249893 · doi:10.1093/019924989X.001.0001
- aporta: origen de la distinción **libertad negativa** (ausencia de interferencia ajena) vs. **positiva** (autodominio) dentro de la cual trabajan Carter y van Hees. Citar el folleto de 1958 por la fecha, la reimpresión de 2002 por la paginación.

**Estado (actualizado 2026-08-01): trece candidatas verificadas (id real confirmado)** —
las diez originales más Berlin 1958/2002, Sugden 1998 y van Hees 2004, añadidas al
investigar la conexión con libertad negativa (`sources/negative-freedom-choice-literature.md`).
Las diez originales ya están citadas en `manuscript/paper.md` §6.2 (línea ~1301) y en la
lista de Referencias; los tres nuevos ids todavía no. Integración de las cuatro
inserciones concretas (§3.2, §6.2, Apéndice C, Apéndice D) vía el mismo archivo.

---

## 23. Sequence layers as optimizers (delta rule, gating, linear attention recurrence)

Nuevas arquitecturas (2025–2026) que formalizan la actualización recurrente de
la memoria de atención como pasos de optimización (delta rule, SGD con weight
decay, precondicionamiento diagonal), cerrando el puente entre optimización en
línea y forward pass de atención lineal. Corresponden a `sources/delta-rule-sequence-layers.md`.

### `[bg]` OSDN 2026 — Online Scaled DeltaNet
- OSDN authors (2026). OSDN: Improving Delta Rule with Provable Online Preconditioning in Linear Attention.
- id: arXiv:2605.13473 · doi:10.48550/arXiv.2605.13473
- aporta: reemplaza el learning rate escalar $\beta_t$ de la delta rule por un precondicionador diagonal $D_t$ aprendido por hipergradiente — segunda orden (AdaGrad-like) para curvatura variable.

### `[bg]` Gated DeltaNet-2 2026 — Decoupling Erase and Write
- Gated DeltaNet-2 authors (2026). Gated DeltaNet-2: Decoupling Erase and Write in Linear Attention.
- id: arXiv:2605.22791 · doi:10.48550/arXiv.2605.22791
- aporta: desacopla el borrado (erase gate $b_t$ sobre keys) de la escritura (write gate $w_t$ sobre values); generaliza KDA y Gated DeltaNet.

### `[bg]` TTT with KV Binding 2026 — Test-Time Training Is Secretly Linear Attention
- TTT authors (2026). Test-Time Training with KV Binding Is Secretly Linear Attention.
- id: arXiv:2602.21204 · doi:10.48550/arXiv.2602.21204
- aporta: prueba que actualizar un modelo interno por gradiente (TTT) es equivalente a atención lineal — permite chunk-parallelizar TTT como atención lineal estándar.

---

## Concordancia de notación

Cómo se llama cada símbolo/término **nuestro** en cada fuente, para que el lector
pueda decir "`N` equivale a `Q` en Vaswani". La tabla de símbolos canónica (interna)
está en `../NUCLEO.md`. Los ⚠ marcan **homónimos**: mismo signo, otro significado.

| nuestro | concepto | equivalente en la fuente | fuente |
|---|---|---|---|
| `N` → `Q` | necesidad / consulta | **Q** (*query*) | Vaswani 2017 |
| `C` → `K` | condiciones | **K** (*keys*) | Vaswani 2017 |
| `V` | valores | **V** (*values*) | Vaswani 2017 |
| `Z`, `√d` | normalizador / escala | *softmax*, `√dₖ` | Vaswani 2017 |
| `b` (locomoción) | conducta | conexión **residual** `x + Δ` | Vaswani 2017 |
| `α` | valencia | *valence* (Valenz) | Lewin 1936/1951 |
| `p`, `E`, campo | persona/entorno/campo | *life space*, `B = f(P, E)` | Lewin 1936/1943 |
| `p*`, tensión, barrera | meta / tensión / barrera | *goal region*, *tension system*, *barrier* | Lewin 1951 |
| `γ = du/dv` | acoplamiento (reacción; antes `β`) | ⚠ coef. de **reacción/defensa `k, l`** — **no** la `β` de Richardson (= fatiga) | Richardson 1960 |
| `γ = 1` | filo de cuchillo | pendientes/elasticidades de oferta = demanda | Kaldor 1934 |
| `γ < 1` | libre (converge) | demanda más elástica que la oferta (cobweb converge) | Kaldor 1934 |
| `γ > 1` | cautivo (escala) | coevolución Reina Roja | Van Valen 1973; Dawkins–Krebs 1979 |
| `v = u` (γ=1) | frontera de captura | "león y hombre" (Besicovitch) | Littlewood 1953/86; Isaacs 1965 |
| `γ̂`, SPRT | test secuencial | razón de verosimilitud, umbrales **A, B**; H₀/H₁ | Wald 1945 |
| `F` (sondeo) | costo de saber | *probing* vs. *control* (control dual) | Feldbaum 1960–61 |
| `F` (estático) | combustible / energía | *fuel*; funcional de energía `∫` | Fine 1947; eco-driving |
| `s` desconocida | distancia desconocida | cow-path | Baeza-Yates+ 1993 |
| `<s>`/`</s>`, seguir jugando | vida / objetivo | juego **finito** (ganar) vs **infinito** (continuar) | Carse 1986 |
| tablero / subset / reglas | entorno / persona / acoplamiento | *board* / *pattern* / *update rules* | Conway–Gardner 1970 |
| regímenes (tricotomía+) | taxonomía dinámica | **cuatro clases** (punto fijo / ciclo / caos / complejo) | Wolfram 1984 |
| no-introspección | hay que perturbar/correr | **irreducibilidad computacional** | Wolfram 2002 |
| `λ_L` (esfuerzo/control) | régimen del campo | parámetro de orden→caos, **borde del caos** (⚠ ≠ nuestra `λ`=identidad) | Langton 1990 |
| Clase 4 ↔ cómputo | (analogía, no equivalencia) | **objeción** al borde-del-caos-como-cómputo | Mitchell–Hraber–Crutchfield 1993 |
| tablero 2-D ↔ espacio alta dim | (lectura **retirada** del paper 2026-07-04) | **t-SNE** (inmersión de vecindad) | van der Maaten–Hinton 2008 |
| vida = secuencia (`<s>`…`</s>`) | vida como eventos-token; mortalidad = *fine-tuning* downstream, no objetivo generativo | *life2vec* | Savcisens+ 2024 |
| `p`, `eᵢ`, `V`, `N` como vectores | embeddings (significado como geometría) | *word2vec* | Mikolov+ 2013 |
| la implementación | el transformer en código / ingeniería | *nanoGPT* · *AI Engineering* | Karpathy · Huyen 2025 |
| `C` (condiciones) | codificación material / capacidades | complejidad económica; *world model* | Hidalgo–Hausmann 2009 |
| `C` acelerando | capacidades (super-exponencial) | *jolting* | Orban 2025 |
| propiedades de `p` / de `E` | psicología (vector) / socio-cultura (red) | mérito vs topocracia · factor Q · small-world · scale-free | Borondo–Hidalgo 2014 · Barabási |
| `λ'` (identidad) · seguir jugando | punto fijo · no-terminación | combinador Y · Ω = `(λx.xx)(λx.xx)` · α-equivalencia | Church 1936 · Barendregt 1984 |
| modelo formal → implementación | especificación → programa | **Curry-Howard** (proposiciones↔tipos · normalización↔evaluación) | Howard 1980 · Wadler 2015 |
| puente CA↔atención (estatus) | `φ∘F_CA = G_att(T→0)∘φ` | **semi-conjugación / bisimulación funcional** (coálgebra) | Park 1981 · Milner 1989 · Rutten 2000 |
| distancia al AC congelado (`T>0`) | conducta blanda vs sombra dura | **métrica de bisimulación** (Kantorovich/Wasserstein) | Larsen–Skou 1991 · Ferns+ 2004 |
| contexto acotado / contexto = cinta | escalera de memoria | autómata finito / **Turing-completo** (⚠ precisión finita ⊆ TC⁰) | Pérez+ 2019/2021 · Merrill–Sabharwal 2023 |
| predecir exige correr | irreducibilidad, con teorema | **parada indecidible** · clases de CA indecidibles | Turing 1936 · Culik–Yu 1988 |
| ninguna `S` universal / ganador por `γ` | las dos mitades de NFL | **NFL** (optimización) · **free lunches** (coevolución self-play) | Wolpert–Macready 1997 · 2005 |
| `α` descarta el conflicto | `⟨q k⟩₀ = q·k`; falta `N∧C` | producto geométrico `ab = a·b + a∧b` (trabajo futuro) | Brehmer+ 2023 · Ruhe+ 2023 |
| existencia de regla vs alcanzabilidad | regla por finitos pares; subdeterminada | interpolación de **Lagrange** · paradoja *quus*/*plus* | Berrut–Trefethen 2004 · Kripke 1982 |
| pesos `w` = uso-en-contexto | puente simbólico de `S` | **significado = uso** (⚠ advertencia: forma ≠ significado) | Wittgenstein 1953 · Bender–Koller 2020 |
| `ḡ`, `J = S_J + A`, Reina Roja de reglas | juego lento de la etapa 4 (paper §4.5) | *individual gradient play* / *game Jacobian* · juegos potenciales + hamiltonianos · cota de la parte simétrica | Mazumdar+ 2020 · Balduzzi+ 2018 · Bendixson 1902 |
| `S_J` como reactividad ecológica | crecimiento transitorio no-normal (`caso-autovector-y-general.md` §2) | **reactividad** `λ_max(½(J+Jᵀ))` | Neubert–Caswell 1997 |
| etapa 4 = dinámica adaptativa | juego lento de reglas sobre capa rápida en equilibrio | **ecuación canónica** / estrategias evolutivamente singulares | Dieckmann–Law 1996 · Geritz+ 1998 |
| `∂_θx*` (Proposición 12) | sensibilidad del equilibrio rápido a la regla del otro jugador | *opponent shaping* (LOLA) / *Stable Opponent Shaping* | Foerster+ 2018 · Letcher+ 2019 |
| `m≥3` inestable (Proposición 15/16) | umbral de dimensión para dinámica rica | inestabilidad de Cournot a `m≥3` firmas | Theocharis 1960 |
| `J = S_J + A` como juego diferencial | marco algebraico potencial/hamiltoniano | **juegos potenciales** | Monderer–Shapley 1996 |
| Proposición 8 (persecución-evasión LQ) | ciclo por autovalores imaginarios puros | **Dirac-GAN** / *consensus optimization* como cura (`S_J≻0` añadida) | Mescheder+ 2017 · Mescheder+ 2018 |
| colapso de `H(w)→0` (borde del *softmax*) | entropía intermedia óptima, tres instancias (ver `sources/shannon-entropia-informacion.md`) | *attention entropy collapse* empírico | Zhai+ 2023 |

**⚠ Homónimos de `α` y `β`.** En estadística (Wald) `α, β` son errores **tipo I y II**;
en Richardson `α, β` son coeficientes de **fatiga**. En este proyecto el acoplamiento se
nota **`γ`** (renombrado desde `β`), `α` es **solo** la valencia, y **`β` queda reservada
para la β-reducción** del cálculo lambda (`calculo-lambda.md`). Al citar esas fuentes,
renombrar sus símbolos para no pisar los nuestros.

## 24. Wolfram 2026, tres ensayos — ninguno tenía entrada aquí pese a que uno ya está
citado en el paper (gap cerrado 2026-07-28)

Los tres son *blog posts* de `writings.stephenwolfram.com`, sin revisión por pares y sin
DOI (no existe uno que citar — no es una omisión, es la naturaleza de la fuente). Mismo
estándar que Odrzywołek 2026 (§9 arriba): citables como anécdota/heurística, nunca como
resultado con carga probatoria propia.

### `[P]` Wolfram 2026 — Games between Programs: The Ruliology of Competition
- Wolfram, S. (2026). Games between programs: the ruliology of competition. *Blog post*, 28 de junio de 2026.
- id: (sin DOI confirmado) — writings.stephenwolfram.com/2026/06/games-between-programs-the-ruliology-of-competition/
- aporta: precedente de periodicidad-por-acotamiento (mismo argumento *pigeonhole* que el Lema 1, aplicado a dos programas deterministas acoplados) y eco heurístico —marcado `~`, no identificado— de la Reina Roja de reglas vía coevolución de estrategias por mutación. Ya citado en el paper como **H.14**; ver `sources/wolfram-games-between-programs.md` para el análisis completo.
- estado: [P] citada en el paper (H.14, ref. #118)

### `[bg]` Wolfram 2026 — What Is Ruliology?
- Wolfram, S. (2026). What is ruliology? *Blog post*, 12 de enero de 2026.
- id: (sin DOI confirmado) — writings.stephenwolfram.com/2026/01/what-is-ruliology/
- aporta: define ruliología como la ciencia general de qué hacen las reglas sobre todo el espacio de reglas posibles — marco general del que la dinámica de $S$ de este paper (Definición 7, Teorema 1) es una instancia angosta (gradiente continuo, caso LQ). No citada en el paper; candidata de contexto para Apéndice H si se desarrolla `sources/wolfram-bugs-ruliology-2026.md §3`.
- estado: [bg] trasfondo, no citada en el paper

### `[bg]` Wolfram 2026 — Towards a Theory of Bugs: The Ruliology of the Unexpected
- Wolfram, S. (2026). Towards a theory of bugs: the ruliology of the unexpected. *Blog post*, 21 de julio de 2026.
- id: (sin DOI confirmado) — writings.stephenwolfram.com/2026/07/towards-a-theory-of-bugs-the-ruliology-of-the-unexpected/
- aporta: un bug se define sólo relativo a una especificación/expectativa ("lo que el programa se supone que debe hacer") — eco de la valencia $\langle N,C\rangle$ y la brecha $\dot s=u(v)-v$ de este paper; y la irreducibilidad computacional limita qué puede certificar el testeo finito — cuarta instancia externa del **principio de medición por perturbación** (§3.2), junto a Turing 1936 y Culik–Yu 1988 (Apéndice F.5). Ver `sources/wolfram-bugs-ruliology-2026.md` para el análisis completo. **Nota de verificación:** citas recuperadas por `WebSearch` (indexado de Google), no por *fetch* directo del ensayo completo — `WebFetch` falló por error de certificado TLS en este entorno, dos veces (2026-07-28 y de nuevo 2026-08-06); estatus más débil que "verificada por fetch directo" (comparar con la nota de `wolfram-games-between-programs.md`, que sí usó fetch directo) — marcado así en la cita del paper.
- estado: **[bg] citada en el paper (Apéndice F.5, cuarta ancla del principio de medición por perturbación) desde 2026-08-06**, referencia 137; verificación parcial (búsqueda, no fetch)

---

## 25. von Neumann–Wigner 1929 — no-crossing rule (gap cerrado 2026-07-28)

Citada en `sources/disonancia-reglas.md §9.1` desde 2026-07-28 sin entrada acá; cerrado
al hacer la correspondencia con `complejidad-combinatoria.md §10/§11` (§9.7). Verificado
por búsqueda (NASA/ADS + Springer, no de memoria): la revista *Physikalische Zeitschrift*
es anterior al sistema DOI (que arranca ~1998–2000) — no existe DOI nativo del original,
no es una omisión. El identificador estable es el Bibcode de ADS. Existe además una
reimpresión con DOI propio en *The Collected Works of Eugene Paul Wigner* (Springer), que
se lista como identificador secundario porque referencia una edición distinta (traducida/
reeditada), no el artículo original de 1929.

### `[bg]` von Neumann & Wigner 1929 — Über das Verhalten von Eigenwerten bei adiabatischen Prozessen
- von Neumann, J. y Wigner, E. (1929). Über das Verhalten von Eigenwerten bei
  adiabatischen Prozessen. *Physikalische Zeitschrift*, 30, 467–470.
- id: Bibcode 1929PhyZ...30..467V (ADS) — sin DOI nativo (pre-DOI); reimpresión con
  doi:10.1007/978-3-662-02781-3_20 en *The Collected Works of Eugene Paul Wigner* (Springer)
- aporta: la regla de no-cruce de niveles — una familia hermítica real de un parámetro
  necesita **dos** condiciones simultáneas para degenerar (codim. 2 genérica), no una; usada
  en `disonancia-reglas.md §9.1` para diagnosticar por qué la construcción $A_{PP},A_{EE}$
  de un parámetro no separa frecuencias, y en §9.7 para leer ese mismo diagnóstico en el
  vocabulario de codimensión de generación de §10/§11.
- notación: "cruce evitado"/*avoided crossing* ↔ nuestra "variedad $S_J=0$ degenerada";
  sin homónimos con símbolos del paper.
- estado: [bg] trasfondo, no citada en `manuscript/paper.md` (sólo en `sources/`, per
  STYLE_GUIDE §VIII — no se cita `sources/` directamente en prosa del paper)

---

## 26. Auto-mejora recursiva (RSI) y DPO — citadas en el paper, faltaban en este índice

Hallazgo de la auditoría de literatura de 2026-08-07: `manuscript/paper.md` Apéndice H.12 (§6.2)
cita a Schmidhuber/Omohundro/Bostrom/Chalmers, y el §6.2 (antes Apéndice H.13) cita a Rafailov et al.,
con referencias numeradas propias en el cuerpo del paper (18, 25, 83, 93, 104) — pero
ninguna tenía entrada en este archivo, a diferencia de toda otra cita del paper. No es un
hueco de citación real (el paper sí las cita correctamente); es un hueco de este índice
secundario. Se agregan aquí por completitud, junto con dos hallazgos nuevos de la misma
auditoría (Yudkowsky 2013, Azar et al. 2023) que sí son huecos reales.

### `[P]` Schmidhuber 2003 — Gödel machines
- Schmidhuber, J. (2003). Gödel machines: self-referential universal problem solvers making provably optimal self-improvements. Technical Report IDSIA-19-03.
- id: arXiv:cs/0309048
- aporta: discusión cualitativa temprana de auto-mejora recursiva provablemente óptima. Citado en `manuscript/paper.md` referencia 113, Apéndice H.12 (§6.2).

### `[P]` Omohundro 2008 — The Basic AI Drives
- Omohundro, S. M. (2008). The basic AI drives. En *Proceedings of the First Conference on Artificial General Intelligence*, Frontiers in Artificial Intelligence and Applications, vol. 171. Ámsterdam: IOS Press.
- id: (sin DOI; proceedings AGI 2008) · volumen ISBN 978-1-58603-833-5
- aporta: discute cualitativamente el *drift* oscilatorio de valores bajo auto-mejora, sin condición de borde exacta — lo que Teorema 1/Proposición 7 del paper sí dan en el caso LQ. Citado en `manuscript/paper.md` referencia 90, Apéndice H.12 (§6.2).

### `[P]` Bostrom 2014 — Superintelligence
- Bostrom, N. (2014). *Superintelligence: Paths, Dangers, Strategies*. Oxford: Oxford University Press.
- id: ISBN 978-0-19-967811-2
- aporta: discusión de libro sobre modos de fallo de la auto-mejora recursiva, igual de cualitativa que Omohundro. Citado en `manuscript/paper.md` referencia 21, Apéndice H.12 (§6.2).

### `[P]` Chalmers 2010 — The Singularity: A Philosophical Analysis
- Chalmers, D. J. (2010). The singularity: a philosophical analysis. *Journal of Consciousness Studies*, 17(9-10), 7–65.
- id: (sin DOI confirmado) · hdl:1885/28040 (la reimpresión de 2016, doi:10.1002/9781118922590.ch16, no es el artículo de 2010)
- aporta: formula la pregunta de si una explosión de inteligencia converge, cicla o escapa — exactamente la tricotomía que Teorema 1 resuelve en forma cerrada para el caso LQ. Citado en `manuscript/paper.md` referencia 28, Apéndice H.12 (§6.2).

### `[P]` Yudkowsky 2013 — Intelligence Explosion Microeconomics
- Yudkowsky, E. (2013). Intelligence explosion microeconomics. Machine Intelligence Research Institute (MIRI).
- id: https://intelligence.org/2013/04/29/intelligence-explosion-microeconomics-released/ (sin DOI; informe técnico MIRI) · intelligence.org/files/IEM.pdf
- aporta: a diferencia de Schmidhuber/Omohundro/Bostrom/Chalmers (discusión cualitativa), este sí formaliza dinámica de auto-mejora — retornos sobre reinversión cognitiva vía `ẏ=my` (explosivo) vs. `y=mt` (lineal). Es el precedente formal más cercano al Teorema 1/trilema LQ del paper, y no está citado. **No** tiene el régimen de "ciclo" (es un modelo de una sola variable, no un juego de dos jugadores acoplados) — el trilema converge/cicla/escapa del paper sigue siendo más fino. Hallazgo de la auditoría de literatura de 2026-08-07.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice H.12 (§6.2), referencia 140), aplicado vía source-integration.

### `[bg]` Rafailov et al. 2023 — Direct Preference Optimization
- Rafailov, R., Sharma, A., Mitchell, E., Manning, C. D., Ermon, S. y Finn, C. (2023). Direct preference optimization: your language model is secretly a reward model. *Advances in Neural Information Processing Systems* 36 (NeurIPS 2023).
- id: arXiv:2305.18290
- aporta: la política óptima de DPO, `π*(y|x) ∝ π_ref(y|x)·exp(r(x,y)/β)`, es una forma de Boltzmann genuina con `β` como temperatura — pero el propio paper de DPO **no** llama "temperatura" a `β` y sólo deja el *reward over-optimization* como pregunta abierta (no analizada). Citado en `manuscript/paper.md` referencia 102, Apéndice H.13 (§6.2).

### `[P]` Azar et al. 2023 — A General Theoretical Paradigm to Understand Learning from Human Preferences (IPO)
- Azar, M. G., Rowland, M., Piot, B., Guo, D., Calandriello, D., Valko, M. y Munos, R. (2023). A general theoretical paradigm to understand learning from human preferences. *AISTATS 2024* (preprint 2023).
- id: arXiv:2310.12036
- aporta: escribe explícitamente `π*(y) ∝ π_ref(y)·exp(τ⁻¹g(y))` y analiza **ambos** límites degenerados (`τ→∞`: colapso a `π_ref`; `τ→0⁺`: política determinista/codiciosa) — mejor calce que el propio DPO para la analogía "T juega el mismo rol que β" del Apéndice H.13 (§6.2), porque sí trata el límite de sobre-optimización como régimen de escape, no como pregunta abierta. Hallazgo de la auditoría de literatura de 2026-08-07.
- estado: **[P] citada en `manuscript/paper.md` desde 2026-08-08** (Apéndice H.13 (§6.2), referencia 4), aplicado vía source-integration.

---

## 27. Vetting de la auditoría 2026-08-07 contra `manuscript/paper.md` (source-integration, 2026-08-08)

Pase de integración (proceso `.claude/skills/source-integration`) sobre las 16 entradas
de la auditoría de literatura del §17/§19/§21/§26/Ruelle-Pesin de arriba. Cada landing
site se leyó en el `paper.md` real (no de memoria) antes de proponer nada.

**Aplicado 2026-08-08** (autorizado explícitamente por el usuario): las 7 conexiones de
la tabla de abajo están en `manuscript/paper.md`, con 12 referencias numeradas nuevas
insertadas alfabéticamente y el resto de la lista renumerada en consecuencia
(130→142 entradas). Una revisión propia introdujo una cita colgante en el texto de
Kwon/Shen&Chen ("Borkar (2025)" sin entrada) — encontrada al releer el resultado en vez
de confiarlo, corregida agregando Borkar (2025) como referencia 18 (142→143 entradas).
El primer intento de propagar la renumeración por aritmética incremental produjo además
dos números equivocados (Neubert–Caswell y van Hees) que sólo aparecieron al
recalcular contra el archivo real en vez de contra el cálculo anterior — corregidos
también. Mapeo completo re-verificado contra `manuscript/paper.md` directamente (no
contra ningún mapeo intermedio); todo mencionador externo de números de referencia
—`sources/caso-autovector-y-general.md`, `sources/autovaloreAlternativa.md`,
`sources/wolfram-bugs-ruliology-2026.md`, `sources/negative-freedom-choice-literature.md`,
y este mismo archivo— actualizado al mapeo nuevo). Cada una de las 11 entradas `[bg]` de
arriba pasó a `[P]` con su `estado:` apuntando a dónde quedó citada. Adenda cruzadas
agregadas en `sources/dpo.md` y `sources/recursive-self-improvement.md` señalando este
hallazgo desde sus propios logs de vetting anteriores (2026-08-06), que no podían
conocerlo. Kwon et al./Shen & Chen se citaron **con la salvedad explícita** de que no
cierran nada todavía — ver el texto insertado en Apéndice K.10.

| Fuente | Landing site real (leído) | Clasificación | Nota |
|---|---|---|---|
| Parr/Pezzulo/Friston 2025 | Apéndice C L1200-1217 (tabla de tres lecturas), cita Friston 2010 sola | **add** | Co-citar junto a Friston 2010; no cambia ninguna celda de la tabla, sólo refuerza la lectura de codificación predictiva con la fuente que la conecta directamente a *transformers*. |
| Teuscher 2022 + Zhang et al. 2024/2025 | Apéndice F.3 L1655-1664, tras "Mitchell, Hraber y Crutchfield... no se concentraron en el valor crítico predicho" | **add** | **Cobertura asimétrica real**: el texto sólo tiene la objeción de 1993 (la cautela), nunca evidencia posterior en ningún sentido. Zhang et al. da evidencia reciente (débil, específica a LLMs) a favor de la propia intuición Clase-4↔cómputo del paper — el lado constructivo que la cautela de 1993 nunca tuvo enfrente. Agregar ambas mantiene la heurística como heurística, pero con el debate actualizado a 30 años después en vez de congelado en 1993. |
| Kwon et al. 2024 + Shen & Chen 2022 | Apéndice K.13 L2895-2904 (tabla, fila los pasos decrecientes) y K.10 L2818 ("eso sigue abierto") | **add, con salvedad** | Chequeo de dirección de implicación (paso 4): Kwon et al. da convergencia a una **distribución estacionaria** con ruido markoviano bajo pasos constantes — más débil de un modo específico que lo que la estabilidad rápida/Hecho 5 necesita (convergencia c.s. exacta rastreando la EDO, no sólo un entorno). Mismo tipo de chequeo que ya recibió Borkar 2025 (§19) y que **falló** ahí. No asumir que esto cierra nada sin repetir ese mismo escrutinio hipótesis por hipótesis contra el $F$ real de la Definición 6/1. |
| Pustejovsky 2026 + Ji 2026 (CliffordNet) | Resumen preview §7 ítem 6, L789-812 ("Apéndice L... no es un mecanismo nuevo... cambio de vocabulario") | **integrate** | El párrafo ya se auto-describe como "no mecanismo nuevo", así que citar estas dos no contradice nada — pero si se agregan, hay que ajustar el marco de novedad: la lectura base "atención = proyección de grado 0" ya no es sólo interna al proyecto (GATr/Ruhe), sino que dos papers de 2026 hacen el mismo movimiento algebraico. Lo que sigue siendo distintivo (grado 2 = "conflicto", se anula en $T\to0$, Proposición 14) no está en ninguno de los dos — eso sí se puede seguir reclamando como propio. |
| Dahlquist/Lozinskii 1958-59 + Asllani & Carletti 2018 | Apéndice B L1183-1191 (reactividad, Neubert-Caswell) | **add** | Parentético enriqueciendo la genealogía del mismo objeto ($\lambda_{\max}$ de la parte simétrica) bajo tres nombres de tres campos — no cambia la Proposición 5 ni ninguna cota, sólo la nota histórica. |
| Yudkowsky 2013 | RSI, L934-965, específicamente L936-938 "discute cualitativamente (Schmidhuber... Chalmers)" | **integrate** (el único que corrige una afirmación existente, no sólo agrega) | **Este es el hallazgo real del pase.** El párrafo actual implica —por contraste retórico con "cualitativamente"— que ningún trabajo previo formaliza la dinámica de auto-mejora, y que el Teorema 1 es el primero en hacerlo. Yudkowsky 2013 **sí** formaliza (aunque más simple: una sola variable, $\dot y=my$ explosivo vs. $y=mt$ lineal, sin régimen de "ciclo"). La corrección no debilita el resultado del paper —el trilema con ciclo en un juego de dos jugadores sigue siendo estrictamente más fino— pero la oración debe dejar de implicar "nadie lo intentó formalmente antes". |
| Rafailov et al. 2023 (ya `[P]`) + Azar et al. 2023 (IPO) | DPO, L966-976, específicamente L970-971 "la sobre-optimización... es, cualitativamente, el régimen de escape" | **integrate** | **Segundo caso de cobertura asimétrica**: la cita de esa oración específica es Rafailov et al., pero Rafailov et al. **deja la sobre-optimización como pregunta abierta, no analizada** (confirmado por fetch directo del paper en la auditoría del 2026-08-07). Azar et al. 2023 sí analiza ambos límites degenerados ($\tau\to\infty$ colapso, $\tau\to0^+$ política determinista) — es la fuente que realmente sostiene la afirmación que se está haciendo. El resto del párrafo (β como rol estructural de $T$, la salvedad "identificación sólo estructural, no una equivalencia formal") no necesita tocarse. |

**Verificación Coq**: ninguna de las 16 fuentes trae su propio `.v` — paso 5 no aplica.

**Estado de esto mismo (paso 8, no confiar sin verificar)**: esta tabla es la propuesta,
no el resultado. Antes de aplicar cualquier fila a `paper.md`, releer el párrafo destino
en el `paper.md` *vivo* al momento de aplicar (puede haber cambiado), y para
Kwon/Shen&Chen específicamente, no promover de "candidato" a "cierra el hueco" sin
primero hacer el mismo chequeo hipótesis-por-hipótesis que ya se le hizo a Borkar 2025.

---

## Cómo agregar una referencia

Verificá el identificador (Crossref/DOI, arXiv, ISBN) antes de pegar. Plantilla:

```
### <Autor Año> — <título corto>
- <cita completa: Autor(es) (Año). Título. Revista/Editorial, vol(nº), pp.>
- id: doi:… | arXiv:… | ISBN:… | (sin DOI confirmado)
- aporta: <una línea: qué pieza del argumento sostiene>
- notación: <cómo llama la fuente a nuestros símbolos; ⚠ homónimos> (agregar fila en § Concordancia)
- estado: [P] citada en el paper | [bg] trasfondo | por decidir
```

### `[P]` Pimm 1984 — The complexity and stability of ecosystems
- Pimm, S. L. (1984). The complexity and stability of ecosystems. *Nature*, 307, 321–326.
- id: doi:10.1038/307321a0 (título, autor, revista y páginas verificados en Crossref, 2026-11-07)
- aporta: el tiempo de retorno, medir la estabilidad por lo que tarda un sistema en volver tras un desplazamiento; es la medición de la libertad-de-continuación (Definición 5)
- estado: [P] citada en el paper, tras la Definición 5, y en el [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c]

### `[P]` Scheffer et al. 2009 — Early-warning signals for critical transitions
- Scheffer, M., Bascompte, J., Brock, W. A., Brovkin, V., Carpenter, S. R., Dakos, V., Held, H., van Nes, E. H., Rietkerk, M. y Sugihara, G. (2009). Early-warning signals for critical transitions. *Nature*, 461, 53–59.
- id: doi:10.1038/nature08227 (título, autores, revista y páginas verificados en Crossref, 2026-11-07)
- aporta: el tiempo de retorno crece cerca de un cambio de régimen
- estado: [P] citada en el paper, tras la Definición 5, y en el [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c]

<!-- Referencias a los volúmenes: las genera analysis/volume_refs.py desde el `id:` de cada manuscript/volumen-*.md; no editar a mano. -->
[v:46cbea25]: ../manuscript/volumen-8-reglas-que-sobreviven-al-calor.md "vol:46cbea25-a588-482f-a0d4-3013e5c1bd88"
[v:5e21a45c]: ../manuscript/volumen-2-seguir-siendo-uno-mismo.md "vol:5e21a45c-953d-4366-b592-3ab269b1ec3d"
[v:94a8b2bf]: ../manuscript/volumen-9-el-peso-de-la-clave-correcta.md "vol:94a8b2bf-80f7-40c4-8608-5332b817a790"
