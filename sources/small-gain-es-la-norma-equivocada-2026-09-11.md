src: medición directa sobre las 24 instancias de `analysis/delay_general_softmax.py`
     (2026-09-11, tarde), tras la revisión de publicabilidad y su decisión D1.
title: El *small-gain* por bloques es la norma equivocada para el juego softmax saciado —
       la contracción euclídea (= monotonía local del pseudo-gradiente) es la correcta.
o/: Claude Code (sesión 2026-09-11)

## 0. Qué se preguntó

La decisión D1 de la revisión (`sources/accion-sobre-deep-review-publishability-2026-09-11.md`)
ofrecía la ruta B: «una instancia softmax completa de $F$ que satisfaga la estabilidad rápida», por la cadena
(i) cota cruzada $\|D_e b^P\|$, (ii) *small-gain* vectorial (`CoupledSmallGain*.v`, y la
otra sesión escribió `CoupledSmallGainVector.v` esta tarde), (iii) Banach. Antes de
mecanizar (i) se midió si la hipótesis de (ii) —contracción en la norma del máximo por
bloques, $\max(a+b,\,c+d)<1$ con $a=\|I-\eta H_P\|_2$, $b=\eta\|D_e b^P\|_2$, etc.— **se
cumple en la instancia que la ruta B quiere cubrir**.

## 1. Resultado (24 instancias, $d\in\{2,3,4,6\}$, $R\in\{4,5,7,9\}$, 6 semillas, en $x^*$)

| Certificado en $\eta=\eta_0/2$ | Cumple |
|---|---|
| $\rho(J)<1$ (Schur, lo que la estabilidad rápida pide localmente) | 24/24 |
| $\|J\|_2<1$ (contracción euclídea del mapa conjunto) | 24/24 |
| $\|\mathrm{sym}\,J\|_2+\|\mathrm{antisym}\,J\|_2<1$ (margen de Bendixson) | 24/24 |
| $\max(a+b,\,c+d)<1$ (*small-gain* por bloques) | **4/24** |

En 20 de 24 el juego es estable y contractivo en norma euclídea pero **viola** el
*small-gain* por bloques. La razón es estructural, no numérica: la ganancia propia es
$a=1-\eta\lambda_{\min}(H_P)$ con $\lambda_{\min}(H_P)$ entre $0.02$ y $0.25$ (la
covarianza ponderada del banco tiene una dirección casi plana), y la ganancia cruzada es
$\eta\,w_e\,(1+\|e-b\|\,\|p\|)$ con $w_e$ —el peso de atención que $P$ da a $E$— entre
$0.02$ y $0.15$. La condición *small-gain* pide $w_e(1+\|e-b\|\|p\|)<\lambda_{\min}(H_P)$,
y eso falla casi siempre. Y $\rho(J)=\|J\|_2$ a tres decimales en las 24: $J$ es casi
simétrica ($\kappa\le0.01$, medido ayer para el retardo).

## 2. Qué significa

1. **La ruta B tal como estaba planeada no puede cerrar la estabilidad rápida para la instancia titular.**
   `CoupledSmallGainVector.v` demuestra un teorema correcto cuya hipótesis la instancia no
   cumple. *Small-gain* es suficiente, nunca necesario, y la instancia vive en el hueco.
2. **La norma correcta es la euclídea del mapa conjunto**, y contraer ahí es exactamente
   **monotonía fuerte local del pseudo-gradiente** $G(p,e)=(\nabla_p\phi_P,\nabla_e\phi_E)$:
   $J=I-\eta\,DG$, $\|J\|_2\le\|I-\eta\,\mathrm{sym}(DG)\|_2+\eta\|\mathrm{antisym}(DG)\|_2$,
   que es **la misma cantidad** $\rho+\kappa$ de `DelayBendixsonMargin.v`. Conexión de
   tercer orden: el margen que ayer explicaba por qué el retardo no desestabiliza es el
   certificado local de la estabilidad rápida para el mismo juego. Y conecta con los archivos de operador
   monótono de un jugador (`SatiatedMonotoneGradientDischarge.v`, `BaillonHaddad…`,
   `KrasnoselskiiMann…`): la extensión a dos jugadores no pasa por separar ganancias sino
   por la parte simétrica del Jacobiano conjunto.
3. **Lo que sí queda global**: $\|J(x)\|_2\le1$ en todo $\mathbb R^{2d}$ no es estricto
   (en el infinito $H\to0$ y $J\to I$), así que la contracción es sobre una **bola**, no
   global. El Banach de `BanachContractionDecay.v` pide contracción global; hace falta la
   versión sobre bola invariante con certificado a posteriori: si $\|J\|_2\le q<1$ en
   $B(\hat x,r)$ y $\|F(\hat x)-\hat x\|\le(1-q)r$, la bola es invariante y hay punto fijo
   único en ella. Ése es el eslabón (iii) real, y es acotado.

## 3. Lo que se mecaniza / se mide

- `analysis/delay_general_softmax.py::contraction_norms` — las cuatro cantidades por
  instancia; artefacto `artifacts/delay_general_softmax.json["norm_comparison"]`.
- `tests/test_delay_general_softmax.py::test_small_gain_is_the_wrong_norm_for_the_softmax_game`.
- `coq/theories/EuclideanContractionWithoutBlockSmallGain.v` — el testigo dentro del
  archivo: $J=\begin{pmatrix}0.95&0.08\\0.08&0.80\end{pmatrix}$ contrae en norma euclídea
  ($\|Jv\|^2\le0.99^2\|v\|^2$) y viola el *small-gain* por bloques ($0.95+0.08>1$); y el
  lema general de que *small-gain* por bloques ⇒ contracción euclídea ($\|J\|_2\le\max(a+b,c+d)$
  en dimensión $1+1$), nunca al revés.

## 4. Recomendación para D1

Retirar la ruta B-(ii) como estaba; la ruta B correcta es: (i) cota cruzada (la fórmula
$D_e b^P=w_e\,(I+(e-b)p^{\top}/T)$ ya está en el script y verificada por diferencias
finitas), (ii') monotonía fuerte local del pseudo-gradiente en $x^*$ con margen
$\rho+\kappa<1$ **medido** (24/24), (iii') Banach sobre bola invariante con certificado a
posteriori. Con eso Teorema 1 vale para **esta** instancia con parámetros explícitos y
certificado numérico verificable — no «la estabilidad rápida en general», que la Observación 7 refuta.

## 5. Ejecutado la misma tarde (17:30–19:00)

- **`coq/theories/EuclideanContractionWithoutBlockSmallGain.v`** (4 `Qed`, `check.sh` 0):
  suficiencia en $1+1$ dims y el testigo simétrico dentro del archivo.
- **`coq/theories/BanachOnInvariantBall.v`** (16 `Qed`, `check.sh` 0, nativo 0): el eslabón
  (iii'). Reducción de Banach-sobre-bola al Banach global de `BanachContractionDecay.v`
  vía la retracción radial `ballproj`, que es no expansiva (`proj_nonexpansive`: desigualdad
  variacional `proj_variational` + Cauchy-Schwarz). `banach_certified`: contracción en la
  bola + $\|b\hat x-\hat x\|\le(1-c)r$ ⇒ punto fijo único en la bola. Con esto la carencia (ii)
  de la fila de Teorema 1 («la existencia se toma como dato») deja de serlo.
- **`analysis/delay_general_softmax.py::banach_certificate`** + `banach_certificates` en el
  artefacto + `test_banach_certificate_holds_for_every_instance`: para cada instancia,
  $\hat x$, residuo ($10^{-13}$–$10^{-10}$), $\|J(\hat x)\|_2$, $L_J$ **estimada** por
  diferencias finitas en 64 direcciones, $c=(1+\|J\|)/2$, $r=(1-\|J\|)/(2L_J)$; la condición
  del residuo se cumple 24/24 con margen $\sim10^{-9}$.
- Fila de Teorema 1 en §6.4 actualizada (carencia (ii) y la norma equivocada).

**Lo que queda, con precisión** (categoría (a) de `full-project-audit`: acotado, técnica
conocida): la cota $\|J(x)\|_2\le c$ sobre la bola por **desigualdad del valor medio** con una
constante de Lipschitz **demostrada** del Jacobiano del pseudo-gradiente softmax (tercer
cumulante de log-sum-exp, acotado por $2\max\|c_i\|^3$ para el bloque propio; el cruzado con
$e$ como región tiene derivada de la misma forma). Mecanizarla convierte el certificado
numérico en teorema por instancia. No es investigación abierta; es un día de Coq sobre Reals.

## 6. La versión con una sola hipótesis (noche) — y la tercera instancia del artefacto

**Corrección a §5**: el eslabón «constante de Lipschitz del Jacobiano sobre la bola» no hace
falta. Puesta la hipótesis sobre $G$ mismo —$\mu$-monotonía fuerte y $\beta$-cocoercividad en
la bola, sin derivadas—, `MonotoneGameClosesH1OnBall.v` (17 Qed) cierra existencia, unicidad,
la Lipschitz global de los campos rápida y la tasa de la EDO. Dos formas: Lipschitz ($\eta L^2<2\mu$, **falla 24/24** a
$\eta_0/2$: la cota ignora que el juego es casi un flujo de gradiente) y cocoerciva
($\eta<2\beta$, factor $1-2\eta\mu+\eta^2\mu/\beta$, **vale 24/24**). Hallazgo colateral:
$\eta_0/(2\beta)\in[0.91,1.02]$ — el umbral del retardo de K.13 es la cocoercividad.

**Tercera instancia del mismo artefacto**: K.4 declara imposible contraer el bloque EMA en
norma del máximo (fila convexa, suma 1). En norma euclídea la misma fila tiene norma
$(1-\tau)^2+\tau^2<1$ (`ema_row_contracts_in_euclidean_norm`). Con el puente mapa→EDO
(«el certificado de Lyapunov no se aplica a la norma del máximo»), son **tres obstrucciones
que eran una**: la norma. Plan: `PLAN-FALSABILIDAD.md` §12.

**Texto propuesto para K.4 (a visto bueno)**, reemplazando «una de las tres piezas de la estabilidad rápida,
sobre un subsistema reducido, con la existencia supuesta y el paso mapa→EDO pendiente»:
«Las tres carencias que este aviso listaba tenían una causa común: la norma del máximo por
bloques. En norma euclídea, con el pseudo-gradiente $\mu$-monótono y $\beta$-cocoercivo sobre
una bola alrededor de un punto fijo calculado —condición **medida** en 24 de 24 instancias,
con $\eta_0=2\beta$ a 10 %—, la existencia se deriva (Banach sobre bola con certificado), la
EDO decae a tasa $2\mu$, y el equilibrio es $1/\mu$-Lipschitz en las reglas. Lo que sigue
abierto es acotar $(\mu,\beta)$ analíticamente y extender el estado a las copias EMA, cuya
fila —imposible en la norma del máximo— contrae en la euclídea.»

## 7. P1-a ejecutado: las copias EMA en movimiento (noche)

**Predicción (§12.2 del plan, escrita antes de medir)**: el sistema de cuatro componentes
$(p,e,\bar p,\bar e)$ contrae en una norma euclídea con un peso por bloque para $\eta<2\beta$ y
$\tau$ pequeño.

**Medido** (`ema_extended_certificate`, 24 instancias × $\tau\in\{0.05,0.2,0.5\}$ × $\eta\in\{\eta_0/2,\eta_0/4\}$
= 144 filas):
- Schur-estable **144/144**; umbral en $\eta$ del sistema ampliado **nunca inferior** al
  instantáneo (cociente 1.00–1.18). La EMA, como el retardo, no desestabiliza — y a veces
  ensancha el margen.
- Contracción con un peso escalar por bloque: **132/144** — la predicción falla en 12.
  Intentos de rescate, todos peores: la norma de Lyapunov del juego instantáneo $P_0\oplus wP_0$
  (35/144), la parte diagonal por bloques de la $P$ de Lyapunov completa (115/144),
  coordenadas de error $(x,\bar x-x)$ con peso (105/144). Conclusión honesta: el estado
  ampliado necesita una $P$ con términos cruzados estado↔copia; no hay «una hipótesis en una
  norma natural» para la EMA, sólo la $P$ general (que existe porque $\rho<1$).

**Mecanizado**: `EmaObservationNeverDestabilizes.v` (7 Qed, `check.sh` 0): en el canal
escalar, $\begin{pmatrix}a&b\\\tau&1-\tau\end{pmatrix}$ es Schur-estable para todo
$\tau\in(0,1]$ bajo $|a|+|b|<1$ — el margen del retardo de K.13 cubre también la EMA (Jury desde
el margen; raíces reales por factorización de $p(\pm1)$; complejas por $T=2x\Rightarrow D=x^2+y^2$).
Carencia (i) de la fila de Teorema 1: de «copias congeladas por hipótesis» a «probado en el
canal escalar, medido 144/144, ∅ dimensión general con bloques simétricos».

**Pregunta abierta 4 del plan, respondida a medias**: el modo de consenso ($\bar p=p$) sí queda
pinado (ningún autovalor en 1); lo que no existe es una norma por bloques que lo certifique.

## 8. P1-b ejecutado: la cocoercividad, acotada (noche)

**Teorema** (`PerturbedBaillonHaddad.v`, 13 Qed, `check.sh` 0, dimensión general, sin teorema
espectral): para $M=S+K$ con $S$ simétrica, $\mu I\preceq S\preceq LI$, $K$ antisimétrica,
$\|K\|\le\kappa$:
$$\|Md\|^2\le\Big(\sqrt L+\frac{\kappa}{\sqrt\mu}\Big)^2\langle Md,d\rangle,\qquad
\beta\ge\frac1{(\sqrt L+\kappa/\sqrt\mu)^2}\xrightarrow{\kappa\to0}\frac1L.$$
Prueba: $\|Sd\|^2\le L\langle Sd,d\rangle$ por Cauchy-Schwarz en el semi-producto de $S$
(sin diagonalizar), $\langle Sd,Kd\rangle\le\|Sd\|\|Kd\|$, $\|Kd\|\le\kappa\|d\|\le\kappa\sqrt{Q/\mu}$.

**Medido** (`cocoercivity_bounds`, 24/24): cota $\le\beta_{\text{loc}}$ exacto; ajuste 0.94–1.00;
$\kappa/L<0.8\%$; $\beta_{\text{loc}}=1/L$ a 2 %. Explica de una vez tres cosas medidas hoy:
$\beta\approx1/L$, $\eta_0=2\beta$ (el umbral Schur de $I-\eta S$ es $2/L$), y por qué la forma
Lipschitz era inútil (usaba $\mu/L^2$ donde la verdad es $1/L$).

**Estado de la cadena D1-B, honesto**: (i) fórmula cruzada ✓ (script, diferencias finitas);
(ii') contracción euclídea = monotonía + cocoercividad ✓ mecanizada (`MonotoneGame…`), con
$\beta$ **acotada** desde $(\mu,L,\kappa)$ del Jacobiano ✓ (`PerturbedBaillonHaddad`); (iii')
Banach sobre bola ✓ (`BanachOnInvariantBall`). **Un** eslabón sigue ∅ y es de vector-cálculo,
no de la teoría: la desigualdad del valor medio que lleva las cotas puntuales del Jacobiano a
cotas sobre la bola ($\mu$ y $L$ mínimos/máximos sobre $B(\hat x,r)$; $\mu$ en particular
puede acotarse por $\mu(\hat x)-L_J r$ con $L_J$ la constante de Lipschitz del Jacobiano, que
sigue estimada). Todo lo demás es teorema.

## 10. El eslabón Jacobiano→bola, reducido y cerrado numéricamente (2026-09-12)

**Coq** — `JacobianBoundsOnBallGiveMonotoneCocoercive.v` (5 Qed, `check.sh` 0, nativo 0). Una
sola hipótesis analítica, `segment_average`: para cada par $x,y$ en la bola existe
$\bar M=\bar S+\bar K$ con $\bar S$ simétrica, $\mu I\preceq\bar S\preceq LI$, $\bar K$
antisimétrica con $\|\bar K\|\le\kappa$, y $Gx-Gy=\bar M(x-y)$ — es el promedio
$\int_0^1DG(y+t(x-y))\,dt$ del teorema fundamental del cálculo vectorial, enunciado sin
integrales (las partes simétrica y antisimétrica promedian por separado y las cotas son
convexas). Con eso: `monotone_on_ball`, `cocoercive_on_ball` con
$\beta=1/(\sqrt L+\kappa/\sqrt\mu)^2$ (Baillon–Haddad perturbado aplicado a $\bar M$) y
`jacobian_bounds_give_local_H1` (cotas del Jacobiano en la bola + $\eta<2\beta$ + residuo ⇒
punto fijo único en la bola). **$\beta$ deja de ser un número muestreado.**

**Medido** (`jacobian_ball_certificates`, 24/24): $\beta$ derivada de las cotas del
Jacobiano por debajo de la $\beta$ de función muestreada (consistencia), y la cota de
continuidad $\mu_{\text{bola}}\ge\mu(\hat x)-L_Jr$ con margen.

**Sin muestrear nada en la bola** (`closed_form_certificates`): sólo el centro
($\mu,L,\kappa$ de $DG$ en $\hat x$, autovalores exactos) y una constante de Lipschitz de
$DG$ en forma cerrada, $L_{DG}\le16R_c^3$ con $R_c$ el mayor radio de región sobre la bola
—la cota de tercer cumulante de log-sum-exp con regiones en una bola de radio $R_c$ es
$8R_c^3$ ($\|X-m\|\le2R_c$); la región del otro y el bloque cruzado se presupuestan con otro
factor 2; medida con ~100× de holgura ($L_{DG}/R_c^3\le0.16$)—. Radio $r=\mu/(2L_{DG})$
(así $\mu_{\text{bola}}\ge\mu/2$), $\beta$ del teorema, condición de paso y de residuo: **24/24**
(23 a $\eta_0/2$, uno a $\eta_0/4$).

**Estado exacto de lo que queda ∅**: (i) el promedio de segmento (TFC vectorial para $G$),
(ii) la derivación de $L_{DG}\le16R_c^3$ (a mano: tercer cumulante + término cruzado). Ninguno
de los dos es investigación; ambos son análisis de libro sobre el softmax explícito. Todo lo
demás —de las cotas puntuales al punto fijo único con cuenca— es teorema en Coq.

## 11. El promedio de segmento, mecanizado (2026-09-12, «do coq»)

`SegmentAverageFromJacobian.v` (39 Qed, `check.sh` 0, nativo 0, sin axiomas) prueba la
hipótesis `segment_average` del eslabón desde datos de derivada: regla de la cadena para el
campo Jacobiano dado (`Hchain`: $t\mapsto G(y+td)_i$ derivable con derivada
$\sum_jDG(y+td)_{ij}d_j$), continuidad de $DG$ a lo largo de segmentos, extensionalidad de $G$
(hipótesis, no funext) y las cotas puntuales de $\mathrm{sym}/\mathrm{antisym}\,DG$ en la bola.
Ruta: integral de Riemann de `Coq.Reals` —$\bar M_{ij}=\int_0^1DG_{ij}$, `FTC_Riemann` sobre un
`C1_fun` cuya derivada es la fórmula por conversión, linealidad sobre sumas finitas por
inducción con `RiemannInt_P13`, convexidad de la bola (identidad exacta), monotonía de la
integral (`RiemannInt_P19`) para las formas bilineales, y el truco $w:=\bar Kv$ para la cota de
operador—. Lecciones de `Coq.Reals`: `derive f (fun t => exist _ (v t) (H t))` es
definicionalmente $v$, lo que evita `derive_pt_eq`; los términos de integrabilidad se
intercambian con `RiemannInt_P5`; `rewrite <- sum_f_R0_zero_const` reescribe todos los ceros
(usar `transitivity`).

**Estado exacto de la cadena la estabilidad rápida local ahora**: teorema en Coq de punta a punta desde
(i) el campo Jacobiano $DG$ del softmax explícito con su regla de la cadena y continuidad
[a mano; el script lo usa y lo verifica por diferencias finitas], (ii) $L_{DG}\le16R_c^3$
[a mano, medido con 100× de holgura], (iii) el centro calculado con su residuo. Nada más.
