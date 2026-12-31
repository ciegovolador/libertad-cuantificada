src: PLAN-FALSABILIDAD.md P1.2 («test_delay_general_softmax»), trabajado en vivo en la sesión
     2026-09-11 después de cerrar la pregunta abierta 2.
title: El retardo sólo enlentece porque el acoplamiento tiene signo — la transferencia de K.13
       al juego softmax saciado se mide (vale), y la razón resulta ser el eje de signo $bc$ de
       la Proposición 7/8, con contraejemplo rotacional mecanizado.
o/: Claude Code (sesión 2026-09-11)

## 0. Estado

**Medido + mecanizado (parcial).** Tres piezas:

1. `analysis/delay_general_softmax.py` → `artifacts/delay_general_softmax.json`: la
   afirmación de K.13 («el retardo sólo enlentece, nunca desestabiliza; mismo umbral que sin
   retardo») **se transfiere** al juego *softmax* saciado de dos jugadores: 24 instancias
   ($d=2,3,4,6$; $R=4,5,7,9$; 6 semillas), $k=1..10$.
2. `coq/theories/DelaySignAxis.v` (41 `Qed`, 0 `Admitted`, `check.sh` código 0): **por qué**
   — el modo de volteo $\lambda=-1$ no ve el retardo (cualquier signo), y con acoplamiento de
   **mismo signo** ($b_1b_2>0$; ganancias propias cualesquiera) ningún modo retardado cruza, para todo $k$.
3. Contraejemplo **dentro del archivo**: con acoplamiento de **signo opuesto** ($b_1b_2<0$,
   la Reina Roja rotacional) el retardo **sí** desestabiliza — raíz exacta
   $\lambda=\tfrac9{10}+\tfrac6{10}i$ en $k=1$ de un sistema estable en $k=0$.

Veredicto declarado a priori en el docstring del script: predije que el umbral **bajaría**
con $k$ (el bloque cruzado del *softmax* no está en «posición de un canal»). **La predicción
falló** — y el fallo tenía razón estructural, que es lo que el archivo Coq mecaniza.

## 1. El instrumento

Instancia literal de la Observación 11: cada jugador hace descenso de gradiente sobre
$\varphi(x)=\ln\sum_i e^{\langle x,c_i\rangle}$ con su banco propio de regiones (centroide en
0 ⇒ coercividad; rango afín $d$ ⇒ convexidad estricta) **más el estado del otro jugador como
región extra**, observado con retardo $k$. Linealización en el punto fijo conjunto:
$x_{t+1}=Ax_t+Bx_{t-k}$, $A=I-\eta H$ (bloques propios), $B=-\eta\,C$ (bloque cruzado,
$C_{pe}=w_R I+w_R(e-\bar c)p^\top$, derivado a mano y verificado). Umbral por bisección sobre
el radio espectral de la matriz compañera de dimensión $2d(k+1)$.

## 2. Lo medido (24 instancias, $k\le10$)

| cantidad | valor |
|---|---|
| umbral $\eta_{\max}(k)$ vs $\eta_{\max}(0)$ | idéntico a $10^{-5}$ en las 24, para $k=1..10$ |
| $\sup_{\eta<\eta_0}\rho_k(\eta)$ | $\le0.9997$ (nada cruza antes del umbral) |
| $\rho_k(1.001\,\eta_0)$ | $\ge1.0004$ (mismo umbral, no uno mayor) |
| $\rho_k-\rho_0$ en $\eta_0/2$ | $\ge3\times10^{-6}$ (el retardo nunca acelera) |
| modo que cruza | $\lambda=-1$ (volteo, período 2) para todo $k$ — **no** un par complejo |
| brecha de invariancia del volteo $\|D_k(-1)\|-\|D_0(-1)\|$ | $0$ exacto |

Diagnóstico intermedio que importa: el bloque cruzado **sí** fija el umbral (con $B=0$ el
umbral sube de $3.797$ a $4.467$ en la semilla 0, y el autovector que cruza tiene componentes
en los dos jugadores), así que la coincidencia no es que el retardo sea irrelevante por
desacople — es que **el modo que cruza es delay-invariante**.

## 3. Por qué: el modo de volteo no ve el retardo

$A$ diagonal por bloques, $B$ anti-diagonal por bloques ⇒ $S=\mathrm{diag}(I,-I)$ satisface
$S(A+B)S=A-B$. La ecuación característica retardada en $\lambda=-1$ es
$(-1)^{k+1}v=(-1)^kAv+Bv$, i.e. $-v=(A+(-1)^kB)v$: $k$ par ve $A+B$, $k$ impar ve $A-B$,
**mismo espectro**. Mecanizado en `flip_mode_is_delay_invariant` (bloques escalares,
cualquier $a_1,a_2,b_1,b_2$); `lq_flip_at_rho_one` recupera la frontera $\rho=1$ de
`SatiatedDelayedGeneralK.v` como instancia $a_i=1-\rho$, $b_i=\rho$.

Eso explica «mismo umbral» **si** el cruce en $k=0$ es de volteo, que en el juego saciado lo
es (gradiente: espectro real). No explica por sí solo «nada cruza antes» (un par complejo
podría salir del disco antes del volteo).

## 4. La dicotomía: eje de signo

Barrido aleatorio sobre bloques escalares $2\times2$ ($a_i\in(-1,1)$, $|b_i|\in(0,1)$,
$k\le6$, sólo instancias estables en $k=0$):

| signo de $b_1b_2$ | desestabilizadas por algún retardo |
|---|---|
| $>0$ (mismo signo) | **0 / 11 871** (re-corrido con semilla fija, `analysis/delay_sign_axis_sweep.py`, 2026-11-19; esta nota decía 11 884) |
| $<0$ (signo opuesto) | 5 836 / 19 286 (30 %) |

Es exactamente el eje de signo de la Proposición 7/8: $bc>0$ = sin rotación; $bc<0$ =
Reina Roja rotacional (Definición 9). **Rotación + retardo = Hopf; potencial + retardo =
sólo lentitud.** El juego saciado está en $bc>0$ (las dos ganancias cruzadas son $-\eta w$),
por eso K.13 se transfiere.

Mecanizado para $a_1=a_2=a$: `block_modes_split` factoriza $(\lambda^{k+1}-a\lambda^k)^2=b^2$
en los dos modos escalares $\lambda^{k+1}=a\lambda^k\pm b$; `k0_same_sign_spectrum`: estable
en $k=0$ syss $|a|+|b|<1$; `root_inside_triangle`: $|a|+|c|<1\Rightarrow$ toda raíz de
$\lambda^{k+1}=a\lambda^k+c$ tiene $|\lambda|<1$, para todo $k$ (cota triangular estricta:
$t^k(t-|a|)\le|c|<1-|a|\le t-|a|\le t^k(t-|a|)$ si $t\ge1$); ensamblado en
`delay_never_destabilizes_same_sign`. El contraejemplo rotacional: $a=\tfrac12$,
$b_1=-b_2=\tfrac{39}{50}$; $k=0$ estable ($|a\pm bi|^2=0.8584$); $k=1$: $\lambda^2-a\lambda=bi$
tiene la raíz $\tfrac9{10}+\tfrac6{10}i$ ($|\lambda|^2=1.17$), verificada con `field`;
`opposite_sign_no_flip` certifica que no es cruce de volteo.

## 5. Segundo y tercer orden

- **K.13 ↔ Prop. 7/8 ↔ Def. 9** (tercer orden, nuevo): el paper trata el retardo (K.13) y
  el eje de signo (Prop. 7/8) como capítulos separados. Son el mismo hecho: la robustez al
  retardo es una propiedad del **lado sin rotación** del eje de signo. Conecta además con
  la frase de K.13 «el mapa aumentado retardado no es un campo gradiente»: no lo es, pero
  el retardo respeta lo que el signo del acoplamiento garantiza.
- **Predicción falsable nueva**: un juego de dos jugadores con acoplamiento rotacional
  ($bc<0$: persecución-huida) **debe** poder desestabilizarse por retardo de observación en
  una fracción abierta del espacio de parámetros; uno con $bc>0$ no. Es la primera
  predicción del proyecto sobre **retardo** que un sistema externo (dos agentes con
  latencia de observación) puede refutar.
- **$a_1\ne a_2$, cerrado en la misma sesión** (`delay_never_destabilizes_same_sign_general`,
  sección 5 del archivo): con `schur_k0_same_sign` ($f(\pm1)>0$, $|a_1+a_2|<2$) toda raíz
  retardada queda dentro para todo $k$. Prueba: $|\lambda-a|^2=t^2-2ax+a^2$ crece
  radialmente ($(t-1)(t+1-2ac)\ge0$); sobre el círculo $P(c)=(1-2a_1c+a_1^2)(1-2a_2c+a_2^2)$
  es cuadrática en $c=\cos\theta$ con coeficiente principal $4a_1a_2$: cóncava ⇒ sobre su
  cuerda ⇒ $\ge\min P(\pm1)$; convexa con $a_i\ge0$ ⇒ decreciente en $[-1,1]$ (vértice en
  $c^*=(a_1+a_2)(1+a_1a_2)/(4a_1a_2)\ge1$ por AM–GM) ⇒ $\ge P(1)$; simétrico para $a_i\le0$;
  y $P(\pm1)=((1\mp a_1)(1\mp a_2))^2>b^4$ es la condición de Schur al cuadrado. El barrido
  aleatorio (0/11 871) era la evidencia; ahora es teorema.
- **Lo que NO cierra**: bloques matriciales ($d>1$): sólo medidos (24 instancias); el caso
  no lineal.

## 6. Integración al paper — **aplicado 2026-09-11** (las cinco líneas de abajo)

- **K.13 «Alcance honesto»** (*integrate*): la transferencia al *softmax* saciado, medida; el
  mecanismo del volteo; la dicotomía de signo con su ⊢ y su contraejemplo.
- **§6.4 fila K.13** (*replace*): añadir lo mecanizado por `DelaySignAxis.v`.
- **Tabla detallada** (*add*): fila para `DelaySignAxis.v`.
- **§6.4 conteo**: 154 teorías, 33331 líneas.
- **Prop. 7/8 o Def. 9**: una frase de ida (*add*): el eje de signo también decide la
  robustez al retardo (K.13).

## 7. Bitácora

- `check.sh theories/DelaySignAxis.v`: código 0, 41 `Qed`, 0 `Admitted` (22 en la primera pasada, 19 más con la sección 5; la identidad de la cuerda salió con los pesos cambiados y `field` la rechazó — verificada numéricamente antes de corregirla). Primer intento
  falló por un `rewrite ... at 3` frágil; reemplazado por `Rpow_mult_distr` + `pow1`.
- Registrado en `_CoqProject` y `TEST_SUMMARY.md`; nombres nuevos sin duplicados
  proyecto-wide (comprobado por `grep`).
- `analysis/delay_general_softmax.py`: `ruff` limpio; artefacto regenerable con
  `python analysis/delay_general_softmax.py --out artifacts/delay_general_softmax.json`.

## 8. Segunda pasada (misma sesión): bloques y el instrumento

- **`coq/theories_native/DelayFlipBlocks.v`** (mathcomp, 13 `Qed`, `coqc` nativo 0): la
  invariancia del volteo para **cualquier** dimensión y **cualquier** partición bipartita
  de coordenadas ($s_i^2=1$; $A$ nula entre lados, $B$ nula dentro). Núcleo:
  $S(A+B)S=A-B$ con $S=\mathrm{diag}(s)$, luego $\det(c-(A+B))=\det(c-(A-B))$;
  `flip_mode_delay_invariant`: $-1$ raíz con retardo $k$ syss en $k=0$. Lo que el barrido
  *softmax* medía en $d\times d$ (umbral idéntico a $10^{-5}$) es ahora teorema en su mitad
  «mismo umbral». Sigue medida la mitad «nada cruza antes» en bloques.
- **El instrumento de Apéndice J está del lado de mismo signo**: con
  `LewinFormer.delayed_spectrum(k)` (compañera de $x_{t+1}=Ax_t+Bx_{t-k}$, $A$ propio y $B$
  observado), el modo de adopción es invariante a $10^{-4}$ para $k=0..5$ y ningún modo sale
  del disco más allá de los neutros exactos en 1; la frontera $R_0=1$ no se mueve
  (`test_observation_delay_does_not_move_the_frontier`). Predicción a priori cumplida.
- **Conexión con LifeGPT**: la Vida como mapa acoplado de 1024 jugadores con vecindario
  simétrico ⇒ el acoplamiento entre celdas es de mismo signo por simetría ⇒ un AC blando
  ($T>0$) con observación retardada de vecinos es delay-invariante en el volteo por
  `DelayFlipBlocks.v` (partición bipartita: tablero de ajedrez). No medido.

## 9. «Nada cruza antes» para bloques: la condición es SIMETRÍA, y la prueba se reduce al escalar

Barrido aleatorio (400 instancias cada uno, bloques de $1$–$3$, $k\le6$, escalado a radio
$k=0$ en $(0.5,0.99)$):

| estructura | desestabilizadas por retardo |
|---|---|
| $A$ (bloques propios) **simétrica** y $B$ (cruzado) simétrica bipartita | **0/400** (radio máximo 0.998) |
| $A$ general (rotación dentro de un jugador), $B$ simétrica | 26/400 (radio hasta 1.31) |

O sea: la generalización correcta del «mismo signo» escalar es **mapa acoplado
simétrico** — la parte antisimétrica de Prop. 7 ($J=S_J+A$) tiene que ser cero en *todo*
el mapa, no sólo en el cruce. Es el mismo eje que Prop. 7(iii): $A=0$ ⇒ espectro real ⇒
sólo cruces de volteo, y el volteo no ve el retardo (`DelayFlipBlocks.v`).

**Prueba (bosquejo, para P1.3 en Coq):** si $\lambda$ con $|\lambda|\ge1$ es raíz de
$\det(\lambda^{k+1}I-\lambda^kA-B)$, hay $v\ne0$ con $\lambda^{k+1}v=\lambda^kAv+Bv$;
multiplicando por $\bar v^\top$ y dividiendo por $\|v\|^2$: $\lambda^{k+1}=a\lambda^k+b$
con $a=\bar v^\top Av/\|v\|^2$, $b=\bar v^\top Bv/\|v\|^2$ **reales** (simetría). La
estabilidad en $k=0$ da $\mathrm{spec}(A+B)\subset(-1,1)$ y, por la conjugación $S$,
$\mathrm{spec}(A-B)\subset(-1,1)$; como son simétricas, sus cocientes de Rayleigh también:
$a+b,\;a-b\in(-1,1)$ ⇒ $|a|+|b|<1$ ⇒ `root_inside_triangle` (`DelaySignAxis.v`) da
$|\lambda|<1$. Contradicción. Ingredientes ya en el proyecto: la cota triangular escalar
(WASM), la conjugación (nativo), y el sándwich de Rayleigh
(`LyapunovRayleighSandwich.v`); falta el producto interno complejo (mathcomp `complex`,
ya usado en `AntisymmetricPurelyImaginary.v`).

**Hecho (misma sesión):** `coq/theories_native/DelaySymmetricBlocksSafe.v`, 17 `Qed`, `coqc`
nativo código 0. `symmetric_delay_never_destabilizes`: para $A,B$ reales simétricas con
rango numérico de $A+B$ y $A-B$ en $(-1,1)$ (hipótesis sobre vectores complejos; para
simétricas equivale al espectro en $(-1,1)$ por Rayleigh, no re-probado), todo modo
retardado tiene $|\lambda|<1$. Ingredientes: `cqform_real` (forma cuadrática compleja real
por simetría — el argumento de intercambio de `AntisymmetricPurelyImaginary.v` con
simetría), `mode_scalar`, `abs_sum_lt_of_pm`, `delayed_scalar_root_lt1` (con `lra`/`nra`
de `mathcomp/algebra/lra.v`, disponibles en el *switch*). Lecciones de mathcomp 2.x/HB
para la memoria: `rmorphM` deja el morfismo en forma canónica — `/=` antes de
`conjCK`; `Re` de complex.v hay que calificarlo (`complex.Re`) porque `Num` exporta otro;
`normc` es interno (`ComplexField.Normc`) — usar `` `|z| `` con `norm_real_complex`.

## 10. El margen de Bendixson para el retardo (⊢ `DelayBendixsonMargin.v`, misma sesión)

Con $A=S_A+K_A$, $B=S_B+K_B$, $\rho$ = radio numérico de $S_A\pm S_B$, $\kappa_A,\kappa_B$ =
radios numéricos de $K_A,K_B$: **$\rho+\kappa_A+\kappa_B<1$ ⇒ ningún modo retardado alcanza
el círculo, todo $k$** (3 `Qed`, nativo; `cqform_imag`: la forma de una antisimétrica es
imaginaria pura; $|q_A|+|q_B|\le(|s_A|+|s_B|)+(|t_A|+|t_B|)$). Es la Prop. 7(i) —real por
$S_J$, imaginaria por $A$— aplicada al retardo: cuánta rotación tolera un retardo.

**¿Necesario?** No. Barrido de 3000 bloques aleatorios ($n=2..4$, estables en $k=0$),
fracción desestabilizada por algún $k\le6$ según $\rho+\kappa$: $[0.5,1)$: **0/207**
(el teorema); $[1,1.25)$: 3 %; $[1.5,1.75)$: 15 %; $[2,2.25)$: 58 %; $[2.75,3)$: 98 %.
El margen ordena la fragilidad al retardo de forma monótona pero no la corta en seco:
suficiente, no necesario. Pregunta abierta acotada: la condición exacta (probablemente en
términos del rango numérico *conjunto* de $(S,K)$, no de la suma de radios).

**Conexión nueva de tercer orden**: la latencia como **detector de rotación**. Un sistema
de dos agentes que un retardo de observación desestabiliza tiene parte antisimétrica
(Reina Roja rotacional, Def. 9) con $\kappa\ge1-\rho$; uno que no, puede tenerla o no. Es
una prueba de signo *externa* al sistema (se varía la latencia, no la regla), del mismo tipo
que la excitación persistente de §3 para $\gamma$: no-introspección, otra vez.

## 11. La latencia como detector de rotación — en silico (misma sesión)

`rotation_detector` en `analysis/delay_general_softmax.py` (+ test): bloques del juego
saciado a $0.7\,\eta_0$ (Schur-estables), más $\theta K$ con $K$ antisimétrica bipartita de
norma 1. $k=0$: radio $0.91$–$0.99$ para todo $\theta\le1$ (la rotación incluso lo *baja*).
Retardado ($k\le6$): cruza 1 desde $\theta=0.3$ ($\rho+\kappa=1.24$); por debajo del margen
($\theta\le0.1$, $\rho+\kappa\le1.04$) nada. Es la contrapositiva del teorema, medida: un
sistema que la latencia desestabiliza y el sincronismo no, **tiene** rotación. Predicción
externa lista para GAN/self-play: variar la latencia de observación entre los dos agentes
y ver si aparece inestabilidad que no existía sincrónicamente. K.13 lo dice en una frase.
