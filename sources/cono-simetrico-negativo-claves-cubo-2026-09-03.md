src: continuación directa de la Observación 16 (`sources/covarianza-fourier-claves-cubo-2026-09-03.md`),
  empujando "¿qué habilita?" hasta el final. Sesión 2026-09-03.
title: Sobre claves de cubo con transporte lineal, Cov = σ·M exactamente — la rotación es
  la antisimetría de M y la estabilidad local su definitud negativa. La rama saciada es
  un rayo de un cono de dimensión n(n+1)/2.
o/: Claude Code (sesión 2026-09-03)
coq: no mecanizado. La demostración es corta (simetría del cubo + Observación 16) y
  parece alcanzable; no intentada todavía.

# El cono simétrico negativo

## 1. El enunciado

Sobre la familia de claves del puente AC↔atención —$C_j$ los vértices normalizados de
$\{-1,+1\}^n$, la misma de la Proposición 1/F.6— con **transporte lineal**
$V_j := M C_j$ para una matriz $M\in\mathbb R^{n\times n}$ cualquiera:

$$\boxed{\;\mathrm{Cov}_w(V,C)\;=\;\frac{1-\rho^2}{n}\,M\;}\qquad \rho=\tanh\!\Big(\frac1{nT}\Big)$$

**en todo vecindario de consulta $i^\star$**, sin excepción y sin dependencia de $i^\star$.

Consecuencias inmediatas, porque $(1-\rho^2)/n>0$ para todo $T>0$:

- **la parte antisimétrica se anula $\iff$ $M$ es simétrica** — la rotación del campo es,
  exactamente, la antisimetría de la matriz de transporte;
- **el criterio local de estabilidad de la Observación 9 ($\mathrm{Cov}\prec0$) vale
  $\iff$ $M$ es definida negativa**, y vale entonces *uniformemente en $i^\star$*.

## 2. Por qué es cierto (demostración corta)

Dos pasos, ninguno pesado:

1. **Simetría del cubo**: la covarianza ponderada de las propias claves es escalar,
   $\mathrm{Cov}_w(C,C)=\frac{1-\rho^2}{n}I$, e **independiente de $i^\star$**. Sale de la
   factorización por coordenada de la Proposición 21(i): los términos cruzados
   $l\neq m$ se anulan por la simetría $\pm$ de cada coordenada, y los diagonales dan
   todos el mismo valor por vértice-transitividad del cubo.
2. **Linealidad**: $\mathrm{Cov}_w(MC,C)=M\,\mathrm{Cov}_w(C,C)$.

Es la Observación 16 particularizada a $V$ lineal: ahí $\mathrm{Cov}_l\propto(T_\rho D_lV)(i^\star)$,
y para $V=MC$ la derivada discreta es constante, de modo que el operador de ruido no
tiene nada que suavizar y sólo queda el factor.

## 3. Verificación

`analysis/cov_transporte_claves_cubo.py`, a precisión de máquina ($\sim10^{-16}$):
$\mathrm{Cov}_w(C,C)=\sigma I$ con $\sigma=(1-\rho^2)/n$ exacto para $n=3,4,5$ y varias
$T$, sobre **todos** los $i^\star$; $\mathrm{Cov}_w(MC,C)=\sigma M$ para $M$ aleatoria; y
la separación del criterio local (18/18 pruebas: simétrica negativa ⟹ $\prec0$ en todo
$i^\star$; simétrica positiva y no simétrica ⟹ nunca).

## 4. Qué habilita: una respuesta parcial a la pregunta abierta del propio paper

El paper pregunta (Apéndice K.13, §5 ítem 1(b)): *¿para qué familias de $V$ es la parte
simétrica de $\mathrm{Cov}_w(V,C)W_q$ definida negativa en un punto fijo?* Para esta
familia de claves y transporte lineal, la respuesta es completa y explícita: **exactamente
las $M$ definidas negativas**.

Y sitúa la rama saciada: la Observación 11 cierra la estabilidad rápida con
$V_i=cW_q^\top C_i$, $c<0$ —es decir $M=cI$—, que es **el rayo diagonal** de un cono de
dimensión $n(n+1)/2$. Todo el cono simétrico negativo satisface el criterio local, no sólo
ese rayo.

## 5. Alcance honesto — lo que esto NO dice

- Es el criterio **local** (Observación 9). **No** es la estabilidad rápida completa: no dice nada sobre
  existencia del punto fijo ni sobre estabilidad **global**, que son las otras dos piezas.
  La Observación 11 cierra las tres en el rayo saciado, y lo hace por **convexidad**
  (Baillon–Haddad/Opial), no por el signo de la covarianza. Que el cono entero herede la
  parte global **no está probado acá y no debe suponerse**.
- Es sobre **claves de cubo**. No es un enunciado sobre el campo libre general.
- Es **transporte lineal** $V=MC$ — la familia de la Observación 10. Para $V$ arbitraria
  vale la Observación 16, que no colapsa a un múltiplo escalar.
- **Relación con la Observación 10, sin resolver**: Obs 10 caracteriza cuándo $b$ es campo
  **gradiente en $p$** y da la condición $A=cW_q^\top$ (escalar). Acá aparece una condición
  más ancha (simétrica) para que se anule la **antisimetría de la covarianza**. Son dos
  enunciados distintos —gradiente en el estado continuo vs. simetría de la covarianza
  sobre el cubo— y **no se verificó** si uno implica al otro. Registrado como pregunta,
  no como hallazgo; es justo el tipo de parecido que §6.2 manda tratar como paralelismo
  de nombre hasta probar lo contrario.
- No mecanizado.

## 6. Integración propuesta

Candidato natural: extender la Observación 16 con un inciso, o una Observación breve
inmediatamente después, dando el caso lineal $V=MC$ y las dos equivalencias. Es corto,
exacto, y responde una instancia de la pregunta abierta que el paper ya formula — con el
alcance de §5 dicho explícitamente, sobre todo que es el criterio local y no la estabilidad rápida entera.
**No aplicado; pendiente de autorización.**
