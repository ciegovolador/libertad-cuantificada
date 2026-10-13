# El rayo de escala: el juego de $-\ln Z$ no tiene Nash miope no trivial, y el Teorema 1 sí tiene instancia sobre $F$ (2026-10-01)

**Origen.** Encargo: «fix the first 3» sobre la lista de bloqueos de publicabilidad —(1) el
Teorema 1 es condicional a una estabilidad rápida que la atención *softmax* real no da en
global; (2) sobre el mapa acoplado $F$ el juego lento está congelado, de modo que todo lo cerrado
del Apéndice K vive en objetos reducidos; (3) el delta respecto de Mazumdar–Ratliff–Sastry (MRS)
no estaba enunciado como teorema—. Por la regla de CLAUDE.md se atacó la causa raíz, no la
redacción de la cautela.

**Resultado, en una línea.** Los tres bloqueos son **una sola** cadena de tres obstrucciones
estructurales, cada una con reparación exacta; con las tres reparadas el Teorema 1(i) tiene una
instancia **demostrada** (prueba asistida por computadora, §3bis) sobre $F$ mismo —copias EMA vivas, atención blanda—, y el delta con MRS queda
como enunciado: su criterio no se aplica a ningún punto del juego de atención con $-\ln Z$.

Mecanizado en `coq/theories/ScaleRayNoMyopicNash.v` (27 `Qed`, 0 `Admitted`, 0 `Axiom`,
0 `Hypothesis`; `check.sh` y `coqc` nativo, ambos código 0). Medido en
`analysis/scale_ray_no_nash_probe.py` → `artifacts/scale_ray_no_nash_probe.json`, guardado por
`tests/test_scale_ray_no_nash_probe.py`.

---

## 1. Primera obstrucción: el espacio entero (la dicotomía, completada)

`SlowRuleGameFrozenAtFastEquilibrium.v` ya probaba: con $W_v$ **inyectiva**, en todo punto fijo de
$F$ el campo lento miope se anula, $J=0$. Faltaba el otro lado. Con $W_v$ **singular**, para todo
$\ell$ con $\ell^\top W_v=0$,
$$\ell\cdot\big(\beta p_{t+1}+\lambda'p'_{t+1}\big)=\ell\cdot\big(\beta p_t+\lambda'p'_t\big)+\beta\eta\,\ell^\top W_v\langle e\rangle_w=\ell\cdot\big(\beta p_t+\lambda'p'_t\big),$$
para **cualquier** conducta (`value_kernel_gives_a_conserved_leaf`). Luego $D_xF$ tiene autovalor
$1$ y $\rho(D_xF)<1$ es imposible en $\mathbb R^n$. **Sobre $F$ con $-\ln Z$, «$\rho<1$» y
«$J\neq0$» no valen nunca a la vez en el espacio entero.**

**Reparación exacta.** $W_v$ no aprende (Observación 5), así que las hojas
$\{\ell\cdot(\beta p+\lambda'p')=c\}$ **no dependen de $\theta$**. La estabilidad rápida local se
enuncia relativa a la hoja (K.4, ahora en el texto de la definición): no es un debilitamiento ad
hoc, es la única lectura en que la hipótesis no es vacía, y es todo lo que el Lema 2 y el
Teorema 1 consumen. Medido: deriva del invariante $<10^{-10}$ en 2000 pasos, autovalor $1$ de
$D_xF$ a $<10^{-6}$.

## 2. Segunda obstrucción: el rayo de escala (Proposición 23)

Sobre la hoja el juego lento vive. Con reglas factorizadas $\theta_X=(W_q,W_k)$ y objetivo
$-\ln Z+\frac\mu2\Vert\theta\Vert^2$ (el *weight decay* es necesario: sin él ningún estacionario es
hiperbólico, `RuleSpaceGaugeRedundancy.v`), se hallaron estacionarios conjuntos no triviales, y
**todos** tenían $\kappa_0<0$. La razón es exacta:

- $\alpha$ es homogénea de grado 2 en $\theta$: $\alpha(s\theta)=s^2\alpha(\theta)$.
- Sobre el rayo, $f(s)=-\varphi(s^2)+\tfrac c2s^2$ con $\varphi=\ln Z$ convexa en $t=s^2$
  ($\varphi''=\mathrm{Var}_w$) y $c=\mu\Vert\theta\Vert^2$ **lineal** en $t$.
- En un estacionario $f'(1)=0$ fija $c=2\varphi'(1)$, y
  $$f''(1)=-2\varphi'-4\varphi''+c=-4\,\mathrm{Var}_w(\alpha)/T^2<0.$$

El enunciado de juego —**no es mínimo local**, luego no es Nash miope ni Nash diferencial— se
mecanizó **sin postular segundas derivadas**: la derivada de $f'$ en $1$ es negativa, así que
$f'<0$ a la derecha de $1$ (definición de derivada), y el valor medio da $f(s)<f(1)$ con $s$
arbitrariamente cerca. Vale para **todo** estado $x$, luego en todo punto fijo de $F$.

Medido (cociente de Rayleigh sobre el rayo de cada jugador): directo $=$ predicho
$-4\mathrm{Var}/(T^2\Vert\theta_X\Vert^2)$ en todos los casos. El $J$ **completo** —con el término
indirecto vía $x^*(\theta)$— **no** es negativo en todos: en un estacionario (semilla 0, jugador
$E$) el cociente directo es $-0{,}379$ y el completo $+0{,}215$. El término indirecto puede rescatar
el rayo. Lo que sí vale en todos los medidos es $\kappa_0<0$ con un autovalor negativo además del
cero de la órbita (§3ter). *Esta afirmación se había escrito al revés* («también negativo en
todos») a partir de una corrida **no determinista** que no incluía ese estacionario; la corrida
determinista lo encontró y la guarda falló.

**Generalización (cuenta, no mecanizada).** Con homogeneidad de grado $k$:
$f''(1)=-k(k-2)\varphi'-k^2\varphi''$. A $k=2$ el signo es forzado; a $k=1$ queda
$\varphi'-\varphi''$, sin signo. Testigo escalar: la ley reducida factorizada
$\dot u=2u(\tanh u-\mu)$ (K.4) tiene su no trivial **inestable**; la de grado 1,
$\dot u=\tanh u-\mu u$, lo tiene **estable** (la pendiente de $\tanh$ en $u^\star$ es menor que
$\mu$ por concavidad).

## 3. La reparación: parametrizar por el invariante de gauge $A=W_q^\top W_k$

**Corrección (2026-10-08).** Lo que sigue mezcla dos cambios. Aprender $A$ quita el gauge; la
silla del rayo la quita la penalización $\tfrac\mu2\Vert A\Vert_F^2$ (grado dos en $A$), no el
cociente: con $\mu>0$ todo estacionario factorizado es balanceado y de rango uno, ahí
$\tfrac12\Vert\theta\Vert^2=\Vert A\Vert_F$, y el cociente del juego factorizado es el juego en
$A$ con $\mu\Vert A\Vert_F$, donde la curvatura del rayo es $-\mathrm{Var}$ (Proposición 23(iv),
`coq/theories/GaugeQuotientBalanced.v`; `analysis/regularizer_degree_probe.py`). Texto original:

La conducta ve sólo $A$ (K.4). Aprender $A$ directamente es grado 1 —quita la silla del rayo— y
no tiene gauge —quita el núcleo de $J$—, sin cambiar ninguna conducta. Con $-\ln Z$ + *weight
decay* sobre $A$, $W_v$ de rango 1, $F$ completo con EMA vivas, relativo a la hoja:

- El probe regenerable ($d=2$, 12 semillas, ambos signos de $W_v$) da 25 estacionarios y **3
  instancias**: la blanda (con $\rho$ discreto sobre la hoja $0{,}9998$ a $\eta=0{,}1$, margen
  Hurwitz idéntico con dos pasos de diferencias finitas) y dos saturadas. $\kappa_0$ es idéntico
  bajo $W_v\mapsto-W_v$ en los 10 pares medidos (probe determinista: dos corridas byte a byte idénticas).

**Hecho estructural que abarata la búsqueda.** $W_v\mapsto-W_v$ deja **intactos** el punto fijo
conjunto (la condición es $W_v\langle e\rangle_w=0$) y $J$ (el campo lento no ve $W_v$), y **niega
exactamente** el Jacobiano **continuo** de la conducta $M$. En el límite $\eta\to0$, y cuando el
espectro de $M$ cae en un semiplano abierto, el signo del canal de valor decide la estabilidad
rápida sin tocar el juego lento (si no, como en la semilla 2 del probe, es inestable con ambos
signos) —es el «criterio del canal de valor» de K.13 visto desde el otro lado—. A $\eta$ finito
hay que mirar el mapa discreto: ver la corrección de §3.

**Alcance, sin inflar.** (a) La instancia está **demostrada fuera de Coq** (§3bis), no en
Coq. (b) El margen rápido es chico ($\rho\approx0{,}9998$). (c) Es $d=2$, $R=3$+1 regiones, $W_v$
de rango 1. (d) No dice nada de la estabilidad rápida **global**, que sigue falsa en los
subsistemas analizados; el Teorema 1 no la consume.

**Corrección a una afirmación de este mismo día.** Se escribió que, con el otro signo de $W_v$,
la instancia blanda era «rápido-inestable». Eso vale en el **límite $\eta\to0$**, donde decide
el Jacobiano continuo $M$; a $\eta=0{,}1$ el término de segundo orden en $\eta$ amortigua y **los
dos signos** son rápido-estables ($\rho=0{,}99980$ y $0{,}99997$). Lo detectó el control
negativo del certificador, que no falló donde se esperaba.

## 3bis. La prueba asistida por computadora

`analysis/certify_theorem1_instance.py` → `artifacts/certify_theorem1_instance.json`; la guarda
la **re-ejecuta** (un segundo). Aritmética de intervalos de mpmath (`iv`, 200 bits, redondeo
hacia afuera); todos los jacobianos por diferenciación automática hacia adelante **sobre
intervalos**, ninguna diferencia finita. Modelo exacto: los dobles IEEE del probe como
racionales, $W_v=u\,v^\top$ **exactamente** de rango uno.

1. **Existencia y unicidad** (Krawczyk): el sistema de 12 ecuaciones —campo lento nulo,
   $v_X\cdot\langle r\rangle_w=0$, $n_X\cdot\text{estado}=\kappa_X$— tiene un cero único en una
   caja de radio $10^{-40}$ (ancho de la imagen de Krawczyk $\approx3\cdot10^{-58}$).
2. **Estabilidad rápida relativa a la hoja**: $D_xF$ encerrado sobre la caja, restringido a una
   base **exacta** de la tangente de la hoja; $P\succ0$ y $P-R^\top PR\succ0$ por Cholesky de
   intervalos ⇒ $\rho<1$. Se verifica además, como chequeo, que $\ell D_xF=\ell$ (la hoja es
   invariante) y que $D_xQ\in\mathrm{span}\,Q$.
3. **$\kappa_0>0$**: $J=g_A-g_s H_s^{-1}H_A$ encerrado (la eliminación de intervalos certifica
   $H_s$ invertible: rama $C^1$ por función implícita); $P\succ0$ y $PJ+J^\top P\succ0$ ⇒
   positivo-estable.

**Tres errores de redondeo que el chequeo de invariancia atrapó** antes de que la prueba fuera
válida: $1-\lambda'$, $\lambda' n$ y $\eta u$ calculados en punto flotante rompen la
conservación exacta de la hoja (el modelo deja de ser el modelo). Con los tres en aritmética de
intervalos, $\ell D_xF=\ell$ se verifica. Sin ese chequeo, la «prueba» de $\rho<1$ habría sido
sobre una matriz que no es la restricción.

**Controles** (en el artefacto): a $\eta=0{,}01$ el signo original certifica y el invertido **no**
($P$ de Lyapunov indefinida, $\rho\approx1+7\cdot10^{-6}$); a $\eta=0{,}1$ certifican los dos.

## 3ter. Con reglas factorizadas, el Teorema 1(i) es imposible (Proposición 23(iii))

Además del gauge de escala —que el *weight decay* rompe— la factorización tiene uno de
**rotación**: $(W_q,W_k)\mapsto(OW_q,OW_k)$ deja fijos $A$ y $\Vert\theta\Vert^2$. Para $\Omega$
antisimétrica, $dA=W_q^\top(\Omega^\top+\Omega)W_k=0$, y la linealización del campo manda
$(\Omega W_q,\Omega W_k)$ a $\Omega$ por el campo, nulo en un estacionario: **autovalor cero de $J$
en todo estacionario con reglas no nulas**, $d\ge2$, con o sin *weight decay*. Mecanizado a $d$
**general** con la sensibilidad de $x^*$ como mapa lineal arbitrario (`RotationGaugeGeneralDim.v`:
`rgd_rotation_gauge_is_a_zero_eigenvector`, `rgd_rotation_direction_is_nonzero`; la versión $d=2$
quedó en la sección 6 de `ScaleRayNoMyopicNash.v`). Medido: $\min|\lambda(J)|\sim10^{-12}$ en todos los
estacionarios factorizados del probe.

Esto **corrige** una frase del mismo día («con *weight decay*, ningún estacionario es
hiperbólico… el weight decay lo elimina»): vale para el gauge de escala a $d=1$, no a $d\ge2$. Y
cierra la pregunta «¿atractores no-Nash con reglas factorizadas?» en el sentido hiperbólico —son
imposibles—; queda la estabilidad módulo la órbita, y ahí todo estacionario medido tiene además un
autovalor estrictamente negativo.

## 3quater. La bifurcación del juego lento sobre $F$: nodo-silla, no Hopf

`analysis/slow_game_saddle_node_probe.py` → `artifacts/slow_game_saddle_node_probe.json`.

- **Espectro real.** Con reglas $A$, en todos los estacionarios del probe la parte imaginaria
  máxima de $\mathrm{spec}\,J$ es $\sim10^{-7}$. El bloque directo es simétrico ($\ln Z$ convexa
  en $A$) y el término indirecto, de rango bajo, no aportó rotación. **El Hopf de K.1 no tiene
  instancia en esta clase.**
- **Schur.** $\det J=\det DG/\det H_s$: un autovalor real cambia de signo en un pliegue conjunto
  (cero) o en un pliegue rápido (polo). Los primeros barridos sólo veían polos.
- **Nodo-silla.** En la familia de la constante de hoja, un pliegue conjunto en
  $\Delta\kappa_P\approx-0{,}5525$: un único autovalor real pasa por cero en el punto de retorno
  (silla → $\kappa_0>0$), el siguiente en $\ge0{,}02$, $\rho\le0{,}99985$, $\det H_s$ lejos de
  cero.

**Lo que la verificación de frescura obligó a corregir.** El primer anuncio decía «continuando la
silla se cruza a la estabilidad». Falso tal como estaba: la continuación por parámetro natural
**saltó** a una rama vecina cerca de $\Delta\kappa_P\approx-0{,}52$, y dos códigos con el mismo
punto de partida cayeron en ramas distintas. Continuada por pseudo-longitud de arco adaptativa,
sin saltos, la rama **propia** de la silla pliega en $\Delta\kappa_P\approx-0{,}696$ entre dos
sillas y con $\rho>1$. El nodo-silla rápido-estable está en la rama vecina; el probe fija
determinísticamente el camino que llega a ella y lo dice. Las dos cosas están guardadas por test.

**Y dos defectos de proceso.** (1) Esperas con `pgrep -f` que se encontraban a sí mismas
—el mismo error que TODOS.md registra del 2026-09-26—: anunciaban «corriendo» procesos que ya
habían muerto. (2) El probe era **no determinista** (24 vs 25 estacionarios en dos corridas del
mismo código): BLAS multihilo cambia el orden de suma y eso decide la convergencia de Newton en
bordes de cuenca. Fijado a un hilo.

## 4. El delta con Mazumdar–Ratliff–Sastry, como enunciado

Mazumdar–Ratliff–Sastry (2020; y Ratliff–Burden–Sastry 2016) dan estabilidad local de **Nash diferenciales** por el espectro
de $J$. En el juego de atención con $-\ln Z$: sin *weight decay* ningún estacionario es
hiperbólico (gauge); con *weight decay* ninguno con valencias no constantes es Nash diferencial
(Proposición 23); y sobre $F$ la hipótesis rápida es vacía en el espacio entero (§1). **Su teorema
no se aplica a ningún punto.** El Teorema 1 se enuncia para estacionarios del flujo sin pedir Nash,
con estabilidad rápida relativa a la hoja; el aporte encima del criterio es la reparación exacta de
las tres obstrucciones y la instancia de §3.

## 5. Qué cambia en el paper

- Apéndice K.1: la mitad singular de la dicotomía y la estabilidad relativa a la hoja.
- Apéndice K.4: la definición de estabilidad rápida local incluye la hoja.
- Apéndice K.6: Proposición 23, con «qué dice y qué no» y la reparación $A$.
- Teorema 1 (K.7): el paréntesis de alcance.
- §1, §4.5, §5 ítem 1(c), §6.1 ítem 1, §6.2 delta, §6.4 (fila nueva y Definición 7).

## 6. Qué queda abierto

1. ~~Certificar la instancia de §3 con aritmética de intervalos~~ — **hecho** (§3bis).
2. ~~Familia que cruce $\kappa_0=0$~~ — **hecho** (§3quater): nodo-silla, no Hopf. Abierto
   ahora: **probar** que el espectro de $J$ es real con reglas $A$ (medido, no demostrado), y
   certificar el nodo-silla por intervalos como se certificó la instancia.
3. ~~¿Atractores no-Nash con reglas factorizadas?~~ — **imposibles en sentido hiperbólico**
   (§3ter, mecanizado a $d$ general). Abierto: estabilidad módulo la órbita, medida inestable.
