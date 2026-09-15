src: derivación propia + verificación Coq
title: rango(A_PE) ≤ 1 bajo S_J=0 — demostrado, no sólo observado (§8.5 cerrado)
o/: Claude Code (sesión 2026-07-29)

# rango($A_{PE}$) $\le1$ bajo $S_J=0$: demostrado

**Continúa directamente** `sources/disonancia-reglas.md §8.5-§8.6` — este archivo es el
"paso 2, fundamentos, no fuerza bruta" pedido explícitamente por el usuario tras el
hallazgo empírico de §8.5 (25/25 soluciones convergentes con $S_J\equiv0$ dieron
$\sigma_2(A_{PE})/\sigma_1(A_{PE})<10^{-9}$, sin excepción, mecanismo no probado). Este
archivo cierra ese "no probado" con una demostración completa, elemental (sin cálculo,
sin librería de rango/SVD), y una pieza mecanizada en Coq.

## 1. Recordatorio del objeto

De §8.5: $D_P:=\partial(x_P^*-x_E^*)/\partial\theta_P$, $J_{PP}=-D_P^\top Q_PD_P$
(demostrado siempre simétrico, `DisonanciaBlockSymmetry.v`), $J_{PE}=-D_P^\top Q_PD_E$.
$S_J=0$ exige, entre sus 10 condiciones, $J_{PP}=0$ (como matriz completa, no sólo su
parte antisimétrica —que ya es cero por construcción—) y la antisimetría cruzada
$J_{EP}=-J_{PE}^\top$.

## 2. Paso 1 (nuevo): $J_{PP}=0$ con $Q_P\neq0$ fuerza $D_P$ singular

**Teorema.** Si $D_P$ es invertible ($\det D_P\neq0$) y $D_P^\top Q_PD_P=0$ (como
matriz, $Q_P$ simétrica), entonces $Q_P=0$.

**Por qué (argumento conceptual, antes del álgebra).** $D_P^\top Q_PD_P=0$ dice que la
forma bilineal $B(u,v):=u^\top Q_Pv$ se anula en las tres combinaciones
$B(w_1,w_1),B(w_2,w_2),B(w_1,w_2)$, donde $w_1,w_2$ son las columnas de $D_P$. Si
$D_P$ es invertible, $\{w_1,w_2\}$ es una **base** de $\mathbb R^2$ — y una forma
bilineal simétrica que se anula en los tres pares de una base se anula en **todo**
$\mathbb R^2\times\mathbb R^2$ (expandir cualquier $u,v$ en la base y usar bilinealidad;
equivalentemente, polarización). Anularse en todo par implica $Q_P=0$ (tomar $u,v$
iguales a los vectores canónicos, que sí se alcanzan porque la base genera todo el
espacio). **No hay caso por casos en la definitud de $Q_P$** —a diferencia del argumento
por "cono nulo" que un borrador anterior de esta idea habría necesitado (indefinida vs.
definida): este argumento es uniforme.

**Verificación algebraica (tres identidades cerradas, cada una una identidad polinómica
—válida para *cualesquiera* valores, no sólo en la solución— verificada numéricamente
antes de escribirse en Coq):** con $E_1,E_2,E_3$ las tres entradas independientes de
$D_P^\top Q_PD_P$ (las mismas de `DisonanciaBlockSymmetry.v`, ahí llamadas `DtQD12` etc.,
acá $E_1=(D_P^\top Q_PD_P)_{11}$, $E_2=(\cdot)_{22}$, $E_3=(\cdot)_{12}$) y
$\det:=\det(D_P)$:
$$q_{11}\det^2 = d_{22}^2E_1 - 2d_{21}d_{22}E_3 + d_{21}^2E_2,$$
$$q_{22}\det^2 = d_{12}^2E_1 - 2d_{12}d_{11}E_3 + d_{11}^2E_2,$$
$$q_{12}\det^2 = -d_{12}d_{22}E_1 + (d_{11}d_{22}+d_{12}d_{21})E_3 - d_{11}d_{21}E_2.$$
Estas tres son identidades de **álgebra pura** (ciertas para todo $d_{ij},q_{ij}$, sin
hipótesis) — verificadas numéricamente con valores aleatorios a $10^{-15}$ antes de
intentar Coq, y luego probadas en Coq por `ring` puro (sin `field`, sin división —la
división aparece recién en el paso siguiente). Con $E_1=E_2=E_3=0$ (la hipótesis
$J_{PP}=0$) y $\det\neq0$ (así que $\det^2\neq0$), cada ecuación da
$q_{ij}\cdot(\text{no cero})=0$, forzando $q_{ij}=0$.

**Verificado en Coq**, `coq/theories/CongruenceForcesSingular.v`
(`congruence_zero_forces_Q_zero`, y su contrapositiva
`Q_nonzero_forces_D_singular` — la forma que se usa acá): compila limpio, 0
`Admitted`, 5 `Qed` (3 identidades + teorema principal + corolario — el teorema
principal tiene 3 sub-casos internos, `repeat split`, pero es un único bloque
`Proof...Qed`, no tres; corregido 2026-07-29, el conteo original dobló los
sub-casos como si fueran `Qed` independientes). Código de salida 0.

**Corolario inmediato:** si $Q_P\neq0$ (el caso no trivial — $Q_P=0$ haría $\mathcal
F_P\equiv0$, objetivo vacío, ver §3) y $J_{PP}=0$, entonces $\det(D_P)=0$, es decir
$\mathrm{rango}(D_P)\le1$. Simétricamente, $\mathrm{rango}(S_E)\le1$ (mismo argumento,
$D\to S_E$, $Q\to Q_E$, vía $J_{EE}=-S_E^\top Q_ES_E$).

## 3. Paso 2: rango bajo — se propaga al bloque cruzado

$J_{PE}=-D_P^\top Q_PD_E$. Con $\mathrm{rango}(D_P)\le1$, $D_P^\top$ también tiene rango
$\le1$ (transponer no cambia el rango), y el producto de cualquier matriz por una de
rango $\le1$ tiene rango $\le1$ (hecho estándar de álgebra lineal:
$\mathrm{rango}(XY)\le\min(\mathrm{rango}\,X,\mathrm{rango}\,Y)$ — **no mecanizado en
Coq**, mismo hueco recurrente de este proyecto: no hay librería de rango/SVD, y una
prueba desde cero de esta desigualdad para matrices $2\times2$ generales no se intentó
esta sesión). Por tanto $\mathrm{rango}(J_{PE})\le1$.

## 4. Paso 3: bajo $S_J=0$ completo, $A_{PE}=J_{PE}$ exactamente

$S_J=0$ exige, además de $J_{PP}=J_{EE}=0$, que el bloque $(P,E)$ de la parte simétrica
se anule: $\tfrac12(J_{PE}+J_{EP}^\top)=0$, es decir $J_{EP}=-J_{PE}^\top$ **exactamente**
(no aproximadamente). Sustituyendo en $A_{PE}:=\tfrac12(J_{PE}-J_{EP}^\top)$:
$$A_{PE}=\tfrac12\big(J_{PE}-(-J_{PE}^\top)^\top\big)=\tfrac12(J_{PE}+J_{PE})=J_{PE}.$$
Así que, bajo $S_J\equiv0$ completo, $A_{PE}$ **es** $J_{PE}$, no sólo se le parece —
esto **no** es un paso adicional que se pueda perder por redondeo: es sustitución
algebraica directa de una de las 10 ecuaciones de $S_J=0$.

## 5. Conclusión: $\mathrm{rango}(A_{PE})\le1$, demostrado

Combinando 2-4: **bajo $S_J\equiv0$, si $Q_P\neq0$ (o $Q_E\neq0$), $\mathrm{rango}
(A_{PE})=\mathrm{rango}(J_{PE})\le1$ — no una coincidencia de 25 corridas, una
consecuencia forzada de la estructura del problema.** Esto explica por completo el
hallazgo empírico de §8.5 (ninguna de 25 soluciones convergentes rompió la degeneración)
y muestra que **ninguna** búsqueda numérica adicional sobre esta familia de
construcciones (capa rápida $\mathbb R^4$, $\mathcal F_X$ cuadrática con pesos $Q_X$
simétricos cualesquiera) puede encontrar dos frecuencias — está descartado, no sólo no
hallado.

**Caso límite $Q_P=0$ (o $Q_E=0$):** entonces $\mathcal F_P\equiv0$ (el objetivo de $P$
es idénticamente nulo, sin contenido) — un caso degenerado sin interés (P no tiene
preferencia alguna sobre el equilibrio rápido), no una laguna del argumento: se excluye
por ser trivial, no porque el argumento falle ahí.

## 6. Verificación numérica adicional (antes de este archivo, tolerancia más fina)

Se re-corrió la búsqueda de §8.5 con tolerancia $10^{-14}$ (en vez de $10^{-9}$) para
confirmar que $\det(D_P)\to0$ es un límite genuino, no un artefacto de tolerancia laxa:
en 3 corridas limpias, $\det(D_P)\in\{1.4,2.3,-0.04\}\times10^{-15}$ (precisión de
máquina, no "pequeño pero distinto de cero") y $\max|A_{PE}-J_{PE}|<1.4\times10^{-15}$
—confirmando el Paso 3 exactamente, no aproximadamente—. Consistente con la
demostración, no sólo compatible con ella.

## 7. Qué NO se afirma

- **No** se prueba que ningún mold pueda dar dos frecuencias — sólo que ésta (capa
  rápida $\mathbb R^4$, $\mathcal F_X=\tfrac12d^\top Q_Xd$ cuadrática, cualquier $Q_X$
  simétrica) no puede, bajo $S_J\equiv0$. La generalización de §9.4/§8.4
  ("capa rápida $3$D por jugador", "$\mathcal F_X$ no cuadrática") sigue siendo la vía
  abierta, no descartada por este argumento — que es específico a $\mathcal F_X$
  cuadrática en una única combinación lineal $d(\theta)$.
- **No** se mecaniza en Coq el paso "rango$(XY)\le$rango$(X)$" (§3) ni la propagación
  final a $A_{PE}$ (§4, pura sustitución algebraica, mecanizable pero no hecho) — sólo
  el paso más difícil y menos intuitivo (§2, la singularidad forzada) está en Coq. El
  resto de la cadena es álgebra elemental, verificada a mano y numéricamente, con
  precedente de rigor equivalente en otras partes de este proyecto donde no se mecaniza
  cada paso de una cadena, sólo el núcleo no trivial.
- **No aplicado a `paper.md`.** Candidato, si se retoma la vía "otro mold" de §8.6: el
  siguiente paso sería repetir este mismo análisis (Paso 1-4) para $\mathcal F_X$
  cúbica o para una capa rápida $\mathbb R^3$ por jugador, donde el argumento de "forma
  bilineal en una base" ya no aplica directamente (dimensión $>2$, o forma no
  cuadrática) — genuinamente nuevo trabajo, no una extensión mecánica de éste.

## 8. Estatus

**Cierra §8.5-§8.6 de `disonancia-reglas.md` de "empírico, mecanismo no probado" a
"demostrado, con la pieza más difícil verificada en Coq".** El hilo central de
disonancia (§6-§9.8) llega aquí a un cierre honesto: la construcción de capa rápida
cuadrática, en cualquiera de sus variantes exploradas esta sesión (lineal §8.2 corregido,
pesos §8.5), **no puede** dar dos frecuencias bajo $S_J=0$ — no por falta de búsqueda,
por estructura. Ver `sources/disonancia-reglas.md §8.6` para el mapa de qué sigue en pie
en §9 (el aparato de codimensión/Kalman/KKT sigue siendo válido en abstracto, re-aplicable
al funcional correcto si se retoma esa vía).
