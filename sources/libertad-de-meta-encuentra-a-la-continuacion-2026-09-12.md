src: medición directa sobre las 24 instancias de `analysis/delay_general_softmax.py`
     (2026-09-12) tras la auditoría, buscando la conexión que Obs. 14 declara inexistente
     por no especificación: cómo se relaciona la libertad-de-meta con la de continuación
     DENTRO de una instancia donde las dos son computables.
title: γ_max·(1−|λ|_lenta) = η — en el juego saciado de dos jugadores, la susceptibilidad
       máxima del equilibrio a un empujón constante es exactamente 1/μ, el inverso de la
       constante de monotonía, y μ es el margen de continuación del modo más lento.
o/: Claude Code (sesión 2026-09-12)

> **Corrección (2026-11-25, lectura lineal en relevo).** La igualdad $\gamma_{\max}(1-|\lambda|_{\text{lenta}})=\eta$ llama «multiplicador del modo más lento» a $1-\eta\mu$, y eso vale sólo si la rotación anula un modo lento. En general el producto con la tasa asintótica puede pasar del paso: con $DG=\begin{pmatrix}1&3/2\\0&1\end{pmatrix}$ es $\mu=1/4$, todo autovalor del paso vale $1-\eta$ y, con $0<\eta\le1$, el producto es $\ge\tfrac{\sqrt{13}}{2}\eta$. Lo que vale siempre es el lazo con la contracción de un paso $c$: $c\ge1-\eta\mu$ y $\gamma_{\max}(1-c)\le\eta$ (`OneStepContractionTiesTheFreedoms.v`). La Observación 25 del paper ya lo dice así. Lo que sigue es el registro de la sesión del 2026-09-12, sin reescribir.

## 0. Qué se preguntó

La auditoría del 2026-09-12 bajó «las dos libertades son ejes independientes, demostrado» a
«independientes por no especificación» (Obs. 14): el marco no dice cómo γ surge del juego. En
el juego softmax saciado de dos jugadores ahora hay una instancia donde **ambas** son
computables: la continuación es el espectro de $J=I-\eta DG$ en el equilibrio; la
libertad-de-meta es la respuesta del equilibrio a un esfuerzo constante —la pendiente de la
curva de reacción, «no se siente, se mide» (§3.2)—. ¿Están ligadas?

## 1. Resultado (24 instancias, empujón $f$ constante sobre el campo de $P$, $\|f\|=10^{-3}$, 6 direcciones)

| | |
|---|---|
| $\chi:=\sup_f\|\Delta x^*\|/\|f\|$ (susceptibilidad del equilibrio conjunto) | $\le1/\mu$ en 24/24, y el máximo alcanza $0.994/\mu$: **la cota es ajustada** |
| $\eta/(1-\rho_{\text{lenta}})$ con $\rho_{\text{lenta}}$ el autovalor real más lento de $J$ | $=1/\mu$ a tres decimales en 24/24 ($\rho_{\text{lenta}}=1-\eta\mu$) |
| $\chi_E:=\|\Delta e^*\|/\|f\|$ (cuánto se mueve el **otro** por unidad de esfuerzo propio) | $0.01$–$0.21$ de $1/\mu$: el empujón mueve sobre todo a quien empuja |

Así que, en la instancia,
$$\chi_{\max}\;=\;\frac1\mu\;=\;\frac{\eta}{1-\rho_{\text{lenta}}}\qquad\Longleftrightarrow\qquad
\boxed{\;\gamma_{\max}\,(1-|\lambda|_{\text{lenta}})=\eta\;}$$
con $\gamma_{\max}$ la libertad-de-meta máxima (susceptibilidad) y $|\lambda|_{\text{lenta}}$ el
multiplicador del modo de continuación más lento. **Las dos libertades no son independientes en
el juego: su producto es el paso.** Cerca de la frontera $|\lambda|\to1$ el mundo se vuelve
infinitamente movible —la divergencia de la susceptibilidad en una transición—; y en $T_c$
(ruptura de simetría) la $\mu$ transversal se anula: la pareja se vuelve infinitamente
sensible a cualquier empujón asimétrico — la diferenciación es la dirección «gratis».

## 2. Por qué (teorema, no coincidencia)

`fixed_point_lipschitz_in_parameter` (`MonotoneGameClosesH1OnBall.v`): si $G_1$ es
$\mu$-monótono y $x_1,x_2$ son ceros de $G_1$ y $G_2:=G_1-f$, entonces
$\mu^2\|x_1-x_2\|^2\le\|G_2x_2-G_1x_2\|^2=\|f\|^2$, i.e. $\|\Delta x^*\|\le\|f\|/\mu$. Y para $DG$
simétrico el modo más lento de $J=I-\eta DG$ es $1-\eta\mu$, luego $1/\mu=\eta/(1-\rho_{\text{lenta}})$.
La igualdad en el modo lento (medida: $0.994$) es el teorema espectral (∅ en Coq, como
siempre en este proyecto).

## 3. Conexiones

- **2.º orden — Obs. 14 y §6.1**: la independencia «por no especificación» se vuelve, en la
  instancia, una **relación exacta**: el marco no fija γ, pero el juego sí, y lo liga a $|\lambda|$.
- **2.º orden — Corolario 1 («más ayuda compra libertad-de-meta y cuesta continuación»)**: aquí
  es cuantitativo y con la dirección correcta: bajar $\mu$ (ablandar el mundo) sube $\gamma_{\max}$
  y acerca $|\lambda|_{\text{lenta}}$ a 1.
- **3.er orden — B.4 (fluctuación–respuesta $D_pb=(1/T)\mathrm{Cov}_w$)**: es la misma identidad
  un piso arriba: susceptibilidad = inverso de la rigidez = tiempo de relajación × paso.
- **3.er orden — $T_c=\sigma_{\min}(C)$**: la susceptibilidad transversal diverge exactamente en
  $T_c$; «hot pairs differentiate» y «hot worlds are movable» son la misma frase.
- **3.er orden — §3.2 «la libertad no se siente, se mide»**: el protocolo de medición de γ
  (perturbar y leer la respuesta) es literalmente `susceptibility()` del script.

## 4. Coq y medición

- `coq/theories/GoalFreedomMeetsContinuation.v`: `susceptibility_bounded_by_monotonicity`
  ($\mu^2\|\Delta x\|^2\le\|f\|^2$ para $G_2=G_1-f$) y `freedom_product_is_the_step`
  ($(1-\rho)^2\|\Delta x\|^2\le\eta^2\|f\|^2$ cuando $\rho=1-\eta\mu$). Sin teorema espectral.
- `analysis/delay_general_softmax.py::susceptibility` + artefacto `susceptibility` + test.

## 5. Recomendación de integración (a visto bueno)

**add** — §4.4 («una sola frontera»): una frase tras la restricción falsable: «en la instancia
saciada de dos jugadores las dos libertades quedan ligadas por el paso: $\gamma_{\max}(1-|\lambda|_{\text{lenta}})=\eta$ (K.13)».
**add** — §5: fila con refutador: «una instancia del juego con susceptibilidad $>1/\mu$, o con
$\chi\mu$ lejos de 1 en el modo lento». **replace** — §6.1 «independientes por no
especificación»: añadir «y ligadas por el paso donde ambas son computables».

## 6. Prueba cruzada en el instrumento de Ap. J (misma tarde) — alcance del teorema

Hecha. El Lewin-former **no** cumple las hipótesis (no es monótono: $\kappa/L=0.29$–$0.44$; su
punto fijo es una casi-variedad, `sources/variedad-neutra-del-instrumento-2026-09-12.md`) y el
producto **no** vale ahí: $\chi/(\eta/(1-\rho_{\text{lenta}}))=0.40,0.78,1.06$ en λ′=1.2, 1.5, 3.0.
No refuta el teorema —sus hipótesis fallan— y fija su alcance: $\gamma_{\max}(1-|\lambda|_{\text{lenta}})=\eta$
es propiedad de los juegos **monótonos** (tipo gradiente, $\kappa\ll L$), no de cualquier mapa
acoplado. Predicción falsable refinada: el cociente vale 1 syss el Jacobiano es (casi) normal
y sin direcciones casi conservadas; con rotación o con casi-variedad, no. La fila de §5 debe
llevar este alcance.

## 7. La Reina Roja rotacional cuesta libertad-de-meta (misma tarde)

**Teorema** (`GoalFreedomMeetsContinuation.v`, sección `RedQueen`): añadir una parte
antisimétrica $K$ al Jacobiano no toca el margen de monotonía ($\langle d,(S+K)d\rangle=\langle d,Sd\rangle$,
`rotation_keeps_the_margin`), y la cota $\chi\le1/\mu$ sigue valiendo (`susceptibility_bounded_by_monotonicity`
no pide simetría) pero deja de ser ajustada: en el caso isótropo $2\times2$, $M=\mu I+\theta J_2$,
$(\mu^2+\theta^2)\|x\|^2=\|f\|^2$ exactamente (`rotation_costs_goal_freedom_2d`), luego
$\chi=1/\sqrt{\mu^2+\theta^2}<1/\mu$ en cuanto $\theta\ne0$ (`rotation_strictly_lowers_susceptibility`).
**Medido** (`rotation_costs_freedom`, 4 instancias, $\theta\in[0,0.8]$ con $K$ antisimétrica unitaria):
$\chi\mu$ cae de $1$ a $0.10$–$0.38$, estrictamente decreciente, con $\mu$ intacta a $10^{-15}$, y
la ley isótropa como envolvente inferior.

**Lectura**: en un juego de potencial las dos libertades son un solo número ($\gamma_{\max}(1-|\lambda|)=\eta$);
la **rotación** —la Reina Roja de la Proposición 7/8— es exactamente lo que las separa:
quita libertad-de-meta sin dar continuación. Y explica el instrumento de Ap. J (v3, monótono,
$\kappa/L\approx0.3$–$0.4$): la cota vale, el producto no satura.
**3.er orden**: Corolario 1 («más ayuda compra meta y cuesta continuación») + Prop. 8 (las dos
Reina Roja independientes) + esta relación = una sola frase: *la ayuda mueve el margen $\mu$;
la rotación mueve sólo $\gamma$*.
