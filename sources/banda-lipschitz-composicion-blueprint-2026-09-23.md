src: derivación a mano en sesión (2026-09-23), para una futura sesión `attack-coq-gap`
title: Lipschitz sobre la banda, ruta de composición — blueprint tras `band_slope_sup`
o/: Claude Code
status: sup (`band_slope_sup`) y cola (`mytanh_tail`) ⊢ en
`SlowFieldNotGloballyLipschitz.v` (16 Qed); cocientes + composición, no mecanizados

# Lipschitz sobre la banda: blueprint de composición

## El obstáculo, exacto

La banda $B_B=\{(q,k):|q^2-k^2|\le B\}$ **no es convexa**: $(t,t)$ y $(t,-t)$
están dentro, su punto medio $(t,0)$ fuera. La vía del promedio de segmento
(`SegmentAverageFromJacobian.v`) no aplica — el segmento recto sale de la banda.
La composición pide cocientes de diferencias a lo largo de ejes, no un segmento.

## Reducción a dos cocientes unidimensionales

$g(q,k)=k\,t(qk)$, $t=\tanh$. Para $p,p'$ en la banda, por triángulo basta
(horizontal) $Q_h=|g(q,k)-g(q',k)|/|q-q'|$ y (vertical)
$Q_v=|g(q,k)-g(q,k')|/|k-k'|$ uniformemente acotados.

Horizontal ($k$ fijo, $u=qk$, $u'=q'k$):
$$Q_h = k^2\cdot\frac{|t(u)-t(u')|}{|u-u'|}.$$
Si $|k|^2\le B+1$: $\le B+1$ por 1-Lipschitz. Si $|k|^2>B+1$: todo $q$ en banda
cumple $|q|\ge\sqrt{k^2-B}>0$. Mismo signo: $[u,u']$ no cruza el 0,
$|t(u)-t(u')|/|u-u'|=t'(\xi)$ con $|\xi|\ge|k|\sqrt{k^2-B}$ — decaimiento
exponencial contra $k^2$ polinómico (acotado, $\to0$). Signo opuesto:
$|t(u)-t(u')|\le2$, $|u-u'|\ge2|k|\sqrt{k^2-B}$,
$Q_h\le|k|/\sqrt{k^2-B}$, decreciente en $k^2>B$ luego $\le\sqrt{B+1}$ —
y en $B<k^2\le B+1$ vale 1-Lipschitz ($Q_h\le k^2\le B+1$); uniforme $\le B+1$.

Vertical ($q$ fijo): $Q_v\le1+|k'q|\cdot|t(u)-t(u')|/|u-u'|$, $u=qk$, $u'=qk'$.
Si $q=0$: $Q_v\le1$. Si $|k|,|k'|$ chicos con $q$ grande: la banda acota
($|q|^2\le B+1$). Si alguno grande: mismo signo $\to$ decaimiento como arriba;
signo opuesto $\to$ $|t(u)-t(u')|\approx2$ contra $|k-k'|\approx2|q|$,
$Q_v\le1+|k'|/|q|\le1+\sqrt2$.

## Cola exponencial (ya mecanizable con lo que hay)

$1-\tanh(u)=2/(e^{2u}+1)\le2e^{-2u}\le2/(1+|u|)^2$ ($u\ge0$; por imparidad a todo
$u$): sólo usa $e^t\ge1+t$ (`exp_ineq1_le`), igual que `band_slope_sup`.

## Corrección 2026-09-23: composición DIRECTA conjunta, no por ejes

El plan de ejes + punto medio triangular NO cierra: el punto medio $(q',k)$
sale de la banda (el mismo defecto de convexidad un piso arriba). La vía que
sí cierra estima $|k\cdot t(qk)-k'\cdot t(q'k')|$ directamente:
$|k-k'|\cdot|t|\le|\Delta k|$ gratis, y $|k'|\cdot|t(u)-t(u')|$ por la
tricotomía $|t(u)-t(u')|\le\min(2,\,|u-u'|,\,\text{cola}(u)+\text{cola}(u'))$
con $\text{cola}(u)=2/(1+|u|)^2$ (mytanh_tail + imparidad):
- cola mínima: $|k'|/(1+|qk|)^2$ acotado porque $|qk|$ chico + banda
  $\Rightarrow$ $(q,k)$ acotado ($(q^2+k^2)^2\le B^2+4$), y $|k'|$ grande
  $\Rightarrow$ $\mathrm{dist}\ge|k-k'|$ grande;
- $|u-u'|$ mínimo con puntos enormes del mismo signo: decaimiento exponencial
  contra prefactor polinómico (verificado numéricamente: cocientes
  horizontales $\le B+1$ con margen, verticales $\approx1.2$);
- 2 mínimo con $(q,k)$ acotado cerca de ejes: $\mathrm{dist}$ domina.
Cada rama es elemental (MVT-1D, cola, álgebra de banda); el total es largo
(~200 líneas Coq estimadas), sin infraestructura nueva. Los cocientes por ejes
ya verificados numéricamente quedan como chequeos, no como lemas del camino.

## Inventario de lemas (ruta conjunta)

EXISTE: MVT 1-D (`MVT_cor1`), derivabilidad y derivada de `mytanh`
(`mytanh_derivable_fn`, `mytanh_derive_pt`, en `UniformDecreaseRate.v` /
`CoupledSmallGain.v`), 1-Lipschitz (`mytanh_1_lipschitz`), cota del sup
(`band_slope_sup`, $S\le1$), invariancia de la banda
(`BalanceContractsAlongTheSlowStep.v`).
A PROBAR: la tricotomía conjunta de arriba rama por rama — no hay composición
posterior porque la cota ya es $|g(p)-g(p')|\le L\cdot\mathrm{dist}$ directa
sobre banda×banda. Nada de infraestructura nueva: algebroides + MVT + cola.
Una sesión grande, no tres.

## No-metas explícitas

Nada sobre $R>2$; la constante final depende de $B$ (fino: es lo que la hace
compatible con la refutación global — a $B\to\infty$ diverge); no reabre si el
campo libre es Lipschitz global (sigue falso).
