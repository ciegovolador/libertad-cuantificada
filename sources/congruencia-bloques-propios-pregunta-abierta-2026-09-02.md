src: subproducto de la revisión ruthless 2026-09-02 — al borrar la Proposición 11(i-bis)
  (falsa), lo que quedó no es un hueco sino una pregunta bien planteada.
title: ¿Cuándo tiene $\Sigma_{XX}$ forma de congruencia? — la condición exacta bajo la
  cual la Reina Roja rotacional NO puede venir de un jugador sobre sí mismo.
o/: Claude Code (sesión 2026-09-02)
coq: parcial — el lema de congruencia ($D^\top Q D$ simétrica si $Q$ lo es) está ⊢ en
  `coq/theories/DisonanciaBlockSymmetry.v`. Lo que NO está: ninguna caracterización de
  cuándo $\Sigma_{XX}$ tiene esa forma.

# La pregunta que queda al borrar la Proposición 11(i-bis)

## De teorema falso a pregunta abierta

La Proposición 11(i-bis) afirmaba, en general, que los bloques propios
$\Sigma_{PP},\Sigma_{EE}$ son simétricos, y de ahí que **toda** la parte antisimétrica de
$J$ viva en el bloque cruzado: la Reina Roja rotacional exigiría siempre
retroalimentación *entre* jugadores, nunca de un jugador sobre sí mismo. Es falsa en
general (el argumento por Clairaut no aplica: $J_{XX}$ no es un bloque de ningún
Hessiano, porque el campo lento es el gradiente **miope**; el Lema 2(ii) del paper ya
decía "ni los diagonales son simétricos"). Borrada del paper el 2026-09-02.

Lo interesante es lo que queda. El enunciado **sí** vale bajo una condición estructural
concreta, y esa condición es verificable:

> **Condición de congruencia.** Si $\Sigma_{XX}=D_X^\top Q_X D_X$ con $Q_X$ simétrica,
> entonces $\Sigma_{XX}$ es simétrica, luego $A_{XX}=0$: la rotación no puede originarse
> en el auto-acoplamiento de $X$.

El lema algebraico está mecanizado (`DisonanciaBlockSymmetry.v`, para todo $D,Q$
simultáneamente, no una instancia numérica). Lo que no existe es una caracterización de
**cuándo** el marco produce esa forma.

## Pregunta abierta, en su forma útil

> ¿Para qué clase de instancias del juego lento (Definición 7) el bloque propio
> $\Sigma_{XX}=\nabla^2_{\theta_X x}\mathcal F_X\cdot\partial_{\theta_X}x^*$ admite la
> forma de congruencia $D_X^\top Q_X D_X$ con $Q_X$ simétrica?

Equivalentemente, y quizá más manejable: ¿qué condición sobre
$(\mathcal F_X, F)$ fuerza $\Sigma_{XX}=\Sigma_{XX}^\top$? Nótese que
$\partial_{\theta_X}x^*=(I-D_xF)^{-1}D_{\theta_X}F$, así que la pregunta es cuándo
$\nabla^2_{\theta_X x}\mathcal F_X\,(I-D_xF)^{-1}D_{\theta_X}F$ es simétrica — una
condición conjunta sobre la energía libre y el mapa rápido, no sobre ninguno por
separado.

## Dos testigos conocidos, y por qué no bastan

1. **La construcción de disonancia** (`sources/disonancia-reglas.md` §8.2): ahí
   $J_{PP}=-D_P^\top Q_P D_P$ por construcción, con
   $D_P:=\partial(x_P^*-x_E^*)/\partial\theta_P$. Verificado además numéricamente en
   2000+ instancias aleatorias.
2. **El caso lineal-cuadrático** (Proposición 9): ahí $m_P=m_E=1$ y todo bloque diagonal
   es escalar — **no discrimina**, porque todo escalar es simétrico. Es un testigo
   vacío: no aporta evidencia sobre la pregunta.

O sea: hay **un** testigo informativo, no dos. Esa es exactamente la razón por la que el
error sobrevivió tanto — la "verificación" que acompañaba a (i-bis) en el paper era el
caso LQ, que no puede detectar el fallo.

## Por qué vale la pena

- Es una pregunta **acotada y verificable**, no una laguna vaga: se puede atacar
  buscando un contraejemplo mínimo (el referee ya construyó uno con $n=1$, $m_P=2$,
  $\mathcal F_P(x;\theta)=x(\theta_1+2\theta_2)$, $F=\tfrac12x+\tfrac12\theta_{P,1}$,
  que da $\Sigma_{PP}=\binom{1}{2}(1,0)$, no simétrica) o caracterizando la clase.
- Tiene contenido interpretativo real: decide si la Reina Roja rotacional es
  necesariamente un fenómeno **de acoplamiento** o puede ser auto-inducida. Esa es una
  afirmación sobre qué tipo de objeto es el régimen rotacional, no un tecnicismo.
- Conecta con la Observación 6 (no-identificabilidad de $A$ a reglas quietas): si
  $A_{XX}$ puede ser no nulo, el protocolo de sondeo de dos niveles (Proposición 10)
  tiene que poder distinguir rotación propia de rotación cruzada — hoy no está dicho si
  puede.

## Estado

Pregunta abierta, categoría (a) —acotada, con técnica conocida (álgebra lineal directa
sobre la fórmula de $\Sigma_{XX}$, más el lema de congruencia ya mecanizado)—, no (b).
No integrada a `manuscript/paper.md`: el paper simplemente ya no afirma lo falso. Si se
caracteriza la clase, el resultado sí tiene lugar natural como refuerzo de la
Proposición 11.
