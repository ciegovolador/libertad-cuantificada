src: derivación propia + verificación Coq
title: Proposición 12(i), afinada — los bloques propios de Σ tampoco aportan a A (aplicada a paper.md 2026-08-18, como Proposición 10(i-bis) tras la renumeración de 2026-08-07)
o/: Claude Code (sesión 2026-07-29)

# Propuesta: fortalecer Proposición 12(i)

> ## ⚠ RETRACTADO PARCIALMENTE — 2026-09-02
>
> **El argumento central de este documento es incorrecto en su forma general.** La
> revisión ruthless del 2026-09-02 (`sources/ruthless-review-2026-09-02-rigor-readability-synthesis.md`)
> encontró el error, con contraejemplo, y el paper ya se contradecía solo.
>
> **El error**: abajo se afirma que $J_{ii}$ es un bloque diagonal del "Hessiano total"
> de $\mathcal F_i$ y por lo tanto simétrico por Clairaut/Schwarz. No lo es. El campo
> lento $\bar g$ es el gradiente **miope** —parcial, con el estado congelado, evaluado
> después en $x^*(\theta)$—, no $\nabla_\theta\bar{\mathcal F}_i$: le falta el término
> $(\partial_{\theta_i}x^*)^\top\nabla_x\mathcal F_i$, que es **exactamente** lo que la
> Proposición 6(iii) del paper identifica como lo que el algoritmo omite. Clairaut no
> aplica a un objeto que no es un Hessiano. El Lema 2(ii) del paper ya decía lo contrario
> de frente: "ni los diagonales son simétricos (el término de sensibilidad no lo es)".
>
> **Qué sobrevive**: el hecho, verdadero y Coq-verificado en
> `coq/theories/DisonanciaBlockSymmetry.v`, de que $D^\top Q D$ es simétrica cuando $Q$
> lo es. Eso da $\Sigma_{ii}$ simétrica **bajo la hipótesis estructural de congruencia**
> $\Sigma_{ii}=D_i^\top Q_i D_i$ con $Q_i$ simétrica —forma que sí tienen la instancia
> LQ y la construcción de disonancia que originó este documento—, no en general. El
> archivo Coq nunca probó el caso general; prueba el lema de congruencia, que es otra
> cosa.
>
> **Estado en el paper**: la Proposición 11(i-bis) fue corregida el 2026-09-02 para
> enunciar la versión condicional y decir explícitamente que la hipótesis es necesaria.
> La verificación LQ que la acompañaba no podía detectar el error: ahí $m_P=m_E=1$ y todo
> bloque diagonal es escalar (todo escalar es simétrico).
>
> Lo que sigue queda como registro del razonamiento original, **no como una afirmación
> vigente**.


**Disparador.** Al corregir `sources/disonancia-reglas.md §8.2` (error real: $A_{PP},
A_{EE}\neq0$ es imposible, no sólo no verificado — ver ese archivo para la demostración
completa vía Clairaut/Schwarz), apareció un hecho general que **no es específico de la
construcción de disonancia**: vale para **cualquier** instancia del marco de la
Proposición 12 del paper, con cualquier número de sub-jugadores. Candidato limpio para
fortalecer un resultado ya publicado en el cuerpo, no una nota de `sources/` aislada.

## 1. El enunciado actual (Proposición 12(i), paper.md, Apéndice E o donde resida)

> $A=\tfrac12(\Sigma-\Sigma^\top)$: $H$ no aporta nada a la parte antisimétrica.

Es decir: de los dos términos que suman $J=H+\Sigma$ (Lema 2(ii)), sólo $\Sigma$ puede
contribuir rotación — $H$, el Hessiano directo bloque-diagonal, siempre cae en la parte
simétrica $S_J$.

## 2. El refinamiento (demostrado esta sesión, Coq-verificado)

**No sólo $H$ —bloque-diagonal por construcción— cae en $S_J$: los bloques propios
(diagonales) de $\Sigma$ también.** Formalmente, si se particiona $\Theta=\Theta_1\times
\cdots\times\Theta_k$ (los $k$ jugadores o sub-bloques del espacio de reglas) y
$\Sigma_{ii}$ denota el bloque $(i,i)$ (el efecto indirecto de un jugador **sobre sí
mismo**, vía el reajuste del equilibrio rápido), entonces $\Sigma_{ii}$ es **siempre
simétrico** — no sólo en el caso $m=2$ de la verificación LQ de la Proposición 12, sino
para cualquier $k$ y cualquier dimensión de cada $\Theta_i$. Toda la parte antisimétrica
de $J$ vive exclusivamente en los bloques **cruzados** $A_{ij}$, $i\neq j$.

**Por qué (un argumento de tres líneas, no una nueva Proposición 12 —una nota al pie de
la existente).** $J_{ii}=\partial g_i/\partial\theta_i$ donde $g_i=-\nabla_{\theta_i}
\mathcal F_i$ es el campo lento del jugador $i$ (gradient play). Por Clairaut/Schwarz,
las derivadas parciales mixtas de $\mathcal F_i$ (vista como función de **todo** $\theta$,
tras sustituir el punto fijo $x^*(\theta)$ ya resuelto — exactamente $D_\theta x^*$ de
Lema 2(i)) conmutan: el bloque diagonal de cualquier Hessiano total es simétrico, sin
excepción, para cualquier $\mathcal F_i$ suave. Como $J_{ii}=H_{ii}+\Sigma_{ii}$ (Lema
2(ii) restringido al bloque $i$) y $J_{ii}$ es simétrico (Clairaut) y $H_{ii}$ es
simétrico (Hessiano directo, por construcción, ya lo dice Proposición 12(i)), su
diferencia $\Sigma_{ii}=J_{ii}-H_{ii}$ es simétrica también — diferencia de dos
simétricos.

**Consecuencia práctica, más nítida que la actual.** La Reina Roja de reglas (rotación
genuina, Definición 9) **nunca** puede surgir de la retroalimentación de un jugador
sobre sí mismo, sin importar cuántas dimensiones tenga su propio espacio de reglas
$\Theta_i$ — necesita, siempre, acoplamiento efectivo con **al menos otro** jugador
($\Sigma_{ij}$, $i\neq j$, no forzado a ser simétrico). Esto endurece la lectura
cualitativa de Proposición 12(i) ("$D_\theta x^*(\theta^*)=0\Rightarrow$ imposible") a
algo más fuerte: incluso con $D_\theta x^*\neq0$, si esa sensibilidad es puramente
**intra-jugador** (bloque-diagonal), la Reina Roja de reglas sigue siendo imposible — no
hacía falta $\Sigma=0$ entero, sólo su parte bloque-diagonal.

## 3. Verificado en Coq (2026-07-29)

`coq/theories/DisonanciaBlockSymmetry.v` — no es una prueba abstracta de Clairaut (este
proyecto no mecaniza análisis real multivariable), sino el hecho **algebraico exacto**
que hace el trabajo en el caso $2\times2$ ya presente en el paper (Corolario 2,
Proposición 13, $m=2$): para $D,Q$ cualesquiera $2\times2$ con $Q$ simétrica,
$(D^\top QD)_{12}=(D^\top QD)_{21}$ — la identidad de la que Clairaut es la versión
general-suave, y que en el caso $J_{ii}=\pm D_i^\top Q_iD_i$ (verificación LQ de
Proposición 12, $\mathcal F_i$ cuadrática) es exactamente $\Sigma_{ii}$ simétrico,
literalmente, sin apelar a análisis real. Compila limpio, 0 `Admitted`, 3 `Qed`.

## 4. Propuesta de texto (candidato, NO aplicado)

Como observación tras la demostración de Proposición 12(i), o como inciso (i-bis):

> *(i-bis)* Más aún, si $\Theta=\Theta_1\times\cdots\times\Theta_k$ se particiona por
> jugador, cada bloque diagonal $\Sigma_{ii}$ es también simétrico (mismo argumento que
> (i): $J_{ii}=H_{ii}+\Sigma_{ii}$ con $J_{ii}$ Hessiano total —simétrico por
> Clairaut/Schwarz— y $H_{ii}$ simétrico por construcción). Toda la parte antisimétrica
> de $J$ reside en los bloques cruzados $\{A_{ij}\}_{i\neq j}$: la Reina Roja de reglas
> exige, siempre, retroalimentación **entre** jugadores, nunca de un jugador sobre sí
> mismo, sin importar la dimensión de su propio espacio de reglas.

## 5. Qué NO se afirma

- No cambia ningún resultado ya probado del cuerpo — es una nota que **restringe más**
  dónde puede vivir $A$, consistente con y más fuerte que lo ya escrito.
- No se propone una nueva Proposición — un inciso (i-bis) o una nota tras la
  demostración, del tamaño de una oración, per el estándar de "simplificar el paper" de
  este proyecto (no inflar con hallazgos incrementales).
- La demostración general (Clairaut para $\mathcal F_i$ suave arbitrario, no sólo
  cuadrático) no está en Coq — sólo el caso algebraico $2\times2$ que cubre las
  instancias LQ del paper (Proposición 8, Corolario 2). Generalizar a $k>2$ jugadores o
  $\dim\Theta_i>2$ es álgebra estándar (mismo argumento, matrices más grandes) pero no
  verificada aquí.
- **No aplicado a `manuscript/paper.md`.** Propuesto para autorización explícita antes
  de tocar el texto — per convención del proyecto, ningún cambio a Proposición 12 sin
  aprobación, aunque el hallazgo subyacente ya esté Coq-verificado.

## 6. Estatus

**Aplicado 2026-08-18**, con aprobación explícita del usuario, como inciso *(i-bis)* de
la Proposición 10 (renumerada desde "Proposición 12" el 2026-08-07). El texto insertado
adapta la notación general $k$-jugador de §4 a la notación P/E de 2 jugadores que usa la
Proposición 10 tal como está escrita hoy — mismo contenido matemático, sin la cita de
archivo `.v` inline (STYLE_GUIDE §VIII, esa referencia vive en
`sources/coq-verification-table.md`).
