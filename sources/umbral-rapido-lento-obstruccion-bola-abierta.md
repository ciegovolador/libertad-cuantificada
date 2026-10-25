src: derivación propia (fase rigurosa)
title: Ataque a la estabilidad rápida — obstrucción de Bendixson para la capa rápida (R≥2, d≥1 general) y no-ajuste del umbral T de Apéndice K.3
o/: Claude Code (sesión 2026-08-06)

# Ataque a la estabilidad rápida: una obstrucción general, no un ejemplo más

## 0. El problema exacto y qué se prueba aquí

`manuscript/paper.md` Definición 1 (~línea 132) define el campo y la capa rápida
$p_{t+1}=p_t+\eta\,b(p_t)$, $b(p)=\sum_iw_i(p)V_i$. La estabilidad rápida (~línea 631, tabla ~línea 1056)
exige que $x^*(\theta)$ exista, sea único y globalmente asintóticamente estable, con
$\rho(D_xF)<1$. Observación 5 (~línea 1061, prueba en Apéndice K.23, corregido
2026-08-19 — decía "G.20", número obsoleto tras la renumeración de 2026-08-07) resuelve
el caso $R=2$, $d=1$ por completo: la estabilidad rápida es **falsa** cuando $V_+>V_-$, para todo $\eta,T>0$.
Observación 6 (~línea 1070, prueba en Apéndice K.13, corregido 2026-08-19 — decía "G.22",
mismo motivo) da el criterio local exacto para
$R$ general pero en la práctica sólo se evalúa en el caso escalar. El párrafo
"Multiplicidad a $R\ge3$" (~línea 1098) ya señala, sin desarrollarlo como teorema
independiente, que el caso $V=C$ (autoatención pura) da covarianza-varianza no negativa
para cualquier $R,d$ — pero deja sin responder si eso es un hecho aislado en el punto
$V=C$ (medida cero en el espacio de parámetros) o si persiste en un **entorno abierto**.

Este archivo prueba dos cosas, con el mismo nivel de rigor que Apéndice K.23 (fórmula
cerrada, no simulación):

- **Teorema 1** (obstrucción principal): para todo $R\ge d+1$ y toda configuración
  centrada $\{C_i\}$ que satisface una condición de rango abierta y densa, existe una
  **bola abierta explícita, de radio $r^*>0$ calculado en forma cerrada**, de virtudes
  $\{V_i\}$ alrededor de $V=C$ tal que $p^*=0$ es punto fijo exacto de $b$ y es un
  **repulsor estricto** ($\rho(D_xF(0))>1$) **para todo $\eta,T>0$**. Esto extiende
  Observación 5 de $(R,d)=(2,1)$ a *cualquier* $R\ge d+1$, $d\ge1$, y convierte la
  observación de codimensión-cero "$V=C$ da varianza no negativa" en un resultado de
  **codimensión llena, abierto en el espacio de parámetros** — exactamente lo que la estabilidad rápida
  necesitaría para ser cierta y que aquí se muestra que no puede serlo en ese entorno.
- **Teorema 2** (secundario, sobre Apéndice K.3, ~línea 2901): el umbral
  $T\ge\|W_q\|\|W_k\|\|W_v\|R_E^2$ que hace a $b$ no-expansiva (vía Popoviciu +
  Cauchy-Schwarz) es **suficiente pero no ajustado** — se exhibe una familia cerrada
  (la misma $C=(-1,0,1)$ que ya usa el propio párrafo de multiplicidad a $R\ge3$) donde
  el umbral verdadero es $T^*=2/3$ mientras el umbral de K.3, en su mejor realización
  posible, da $T=1$: una brecha de $50\%$, probada en forma cerrada, no numérica.

No se toca `manuscript/paper.md`, `sources/coq-verification-table.md` ni nada bajo
`coq/`. Notación idéntica a la Definición 1/2 del paper: $N=W_qp$, $C_i=W_ke_i$,
$V_i=W_ve_i$, $\alpha_i=\langle N,C_i\rangle$, $w_i=e^{\alpha_i/T}/Z$, $b=\sum_iw_iV_i$.

## 1. Dos piezas ya probadas en el paper, reusadas sin reprobar

**(a) Fluctuación-disipación** (Apéndice C, cuerpo del texto): $\partial b/\partial N =
(1/T)\,\mathrm{Cov}_w(V,C)$, con $\mathrm{Cov}_w(V,C):=\sum_iw_iV_iC_i^\top-b\,\bar
C^\top$, $\bar C:=\sum_iw_iC_i$ — válida para $R,d$ generales, ya lo dice el propio texto
("Db(p)=(1/T)Cov_w(V,C), válida para R general", línea 1071). Por la regla de la cadena
$N=W_qp$, $D_pb(p)=(1/T)\,\mathrm{Cov}_{w(p)}(V,C)\,W_q$.

**(b) Cotas de Bendixson** (Proposición 5(i), ~línea 791, prueba Apéndice K.18, corregido
2026-08-19, decía "G.13" — número obsoleto): para **cualquier** matriz real $M\in\mathbb R^{d\times d}$, con $S:=\tfrac12(M+M^\top)$
y $A:=\tfrac12(M-M^\top)$, todo $\lambda\in\mathrm{spec}(M)$ cumple
$\lambda_{\min}(S)\le\mathrm{Re}\,\lambda\le\lambda_{\max}(S)$. La prueba de G.13(i) no usa
nada específico del Jacobiano del juego lento $J$ — es álgebra lineal pura sobre matrices
reales cualesquiera (cociente de Rayleigh + antisimetría de $A$) — así que se reutiliza
aquí verbatim con $M:=D_pb(p^*)$ en vez de $M:=J$. Esta es la única pieza de maquinaria
"importada"; todo lo demás (§2, §3) es cálculo directo sobre $M$.

## 2. Teorema 1: obstrucción de Bendixson para la capa rápida

### 2.1 Corolario inmediato de (b) aplicado a la capa rápida

> **Corolario 0.** Sea $p^*$ un punto fijo de $b$ ($b(p^*)=0$) y
> $M:=D_pb(p^*)=(1/T)\mathrm{Cov}_{w(p^*)}(V,C)\,W_q$. Si $\mathrm{sym}(M)\succeq0$
> (semidefinida positiva), entonces $\rho(D_pF(p^*))\ge1$ para todo $\eta>0$: $p^*$ **no**
> puede ser un atractor asintótico. Si $\mathrm{sym}(M)\succ0$ (definida positiva), la
> desigualdad es estricta, $\rho(D_pF(p^*))>1$, para todo $\eta,T>0$.
>
> *(Demostración.* Por (b), todo $\lambda\in\mathrm{spec}(M)$ cumple $\mathrm{Re}\,\lambda\ge
> \lambda_{\min}(\mathrm{sym}(M))\ge0$ (resp. $>0$). $D_pF(p^*)=I+\eta M$ tiene espectro
> $\{1+\eta\lambda\}$, y $|1+\eta\lambda|\ge|\mathrm{Re}(1+\eta\lambda)|=1+\eta\,\mathrm{Re}\,
> \lambda\ge1$ (resp. $>1$, ya que $\eta>0$). Tomando el máximo sobre $\lambda$,
> $\rho(D_pF(p^*))\ge1+\eta\,\lambda_{\min}(\mathrm{sym}(M))$.$\blacksquare$)*

Esto ya generaliza Observación 6 de un enunciado escalar ("$\mathrm{Cov}<0$") a un
criterio matricial completo, para cualquier $d$: la condición relevante no es sobre
$\mathrm{Cov}_w(V,C)$ entera (que en general ni siquiera es simétrica cuando $V\ne C$)
sino sobre su **parte simétrica**. Falta mostrar que $\mathrm{sym}(M)\succeq0$ ocurre en
un conjunto **abierto** de parámetros, no sólo en el punto aislado $V=C$.

### 2.2 Construcción: configuraciones centradas anulan la dependencia en $T$ y $C$

> **Lema 1 (peso uniforme en el centro).** Si $p=0$ y $W_q$ es cualquier matriz, entonces
> $N=W_q\cdot0=0$, así que $\alpha_i=\langle N,C_i\rangle=0$ para **todo** $i$,
> independientemente de $C_i$ o $T$: $w_i(0)=1/R$ para todo $i$, todo $T>0$, toda
> configuración $\{C_i\}$.
>
> *(Demostración: inmediata de la Definición 1, $\alpha_i=\langle0,C_i\rangle=0$ para
> todo $i$, luego $w_i=e^0/\sum_je^0=1/R$.)*

> **Lema 2 (punto fijo exacto en configuraciones centradas).** Si $\sum_iC_i=0$ y
> $\sum_iV_i=0$ (ambas centradas), entonces $p^*=0$ es punto fijo exacto de $b$, para
> todo $T>0$, todo $W_q$.
>
> *(Demostración: por el Lema 1, $b(0)=\sum_iw_i(0)V_i=(1/R)\sum_iV_i=0$.)*

Fijamos $W_q:=I_d$ (elección explícita dentro del conjunto abierto de parámetros; la
Observación del §2.5 extiende esto a un entorno de $W_q$ también). Con $W_q=I_d$,
$N=p$, y en $p=0$: $\bar C=(1/R)\sum_iC_i=0$ y $b(0)=0$, así que la fórmula de
covarianza se simplifica sin término de centrado:
$$\mathrm{Cov}_{w(0)}(V,C)=\frac1R\sum_iV_iC_i^\top - 0\cdot0^\top = \frac1R\sum_iV_iC_i^\top.$$

Escribiendo $V_i:=C_i+\Delta_i$ con $\sum_i\Delta_i=0$ (para preservar $\sum_iV_i=0$ y
mantener $p^*=0$ exacto vía el Lema 2):
$$M:=D_pb(0)=\frac1T\left[\underbrace{\frac1R\sum_iC_iC_i^\top}_{=:\Sigma_C}\;+\;
\underbrace{\frac1R\sum_i\Delta_iC_i^\top}_{=:E(\Delta)}\right].$$

$\Sigma_C\succeq0$ es simétrica por construcción (matriz de segundo momento). $E(\Delta)$
es, en general, **no simétrica** (a menos que $\Delta_i\parallel C_i$ para todo $i$).

### 2.3 Cota de perturbación explícita (radio $r^*$ en forma cerrada)

> **Lema 3 (cota de perturbación).** $\|\mathrm{sym}(E(\Delta))\|_{\mathrm{op}}\le
> \max_i\|\Delta_i\|\cdot\max_i\|C_i\|$.
>
> *(Demostración.* $E(\Delta)=\frac1R\sum_i\Delta_iC_i^\top$ es un promedio de matrices
> de rango $\le1$, cada una con $\|\Delta_iC_i^\top\|_{\mathrm{op}}=\|\Delta_i\|\|C_i\|$
> (norma operador de un producto exterior). Por la desigualdad triangular de la norma
> operador, $\|E(\Delta)\|_{\mathrm{op}}\le\frac1R\sum_i\|\Delta_i\|\|C_i\|\le
> \max_i\|\Delta_i\|\cdot\frac1R\sum_i\|C_i\|\le\max_i\|\Delta_i\|\cdot\max_i\|C_i\|$. Y
> $\|\mathrm{sym}(E)\|_{\mathrm{op}}=\|\tfrac12(E+E^\top)\|_{\mathrm{op}}\le
> \tfrac12(\|E\|_{\mathrm{op}}+\|E^\top\|_{\mathrm{op}})=\|E\|_{\mathrm{op}}$ (norma
> operador es invariante bajo transposición). $\blacksquare$)*

> **Lema 4 (Weyl).** Para $\Sigma_C$ simétrica y $E'$ simétrica cualquiera,
> $\lambda_{\min}(\Sigma_C+E')\ge\lambda_{\min}(\Sigma_C)-\|E'\|_{\mathrm{op}}$. *(Estándar
> — perturbación de autovalores de matrices simétricas, Weyl 1912; ver p.ej. Horn y
> Johnson,* Matrix Analysis*, Corolario 4.3.15.)*

Combinando Lemas 3–4 con $E':=\mathrm{sym}(E(\Delta))$:
$$\lambda_{\min}(\mathrm{sym}(M))\;\ge\;\frac1T\Big[\lambda_{\min}(\Sigma_C)-
\max_i\|\Delta_i\|\cdot\max_i\|C_i\|\Big].$$

Definiendo el **radio explícito**
$$\boxed{\;r^*:=\frac{\lambda_{\min}(\Sigma_C)}{\max_i\|C_i\|}\;}$$
(bien definido y $>0$ siempre que $\Sigma_C\succ0$, ver §2.4), se tiene: si
$\max_i\|\Delta_i\|<r^*$, entonces $\lambda_{\min}(\mathrm{sym}(M))>0$ estrictamente.

### 2.4 Cuándo $\Sigma_C\succ0$: la condición de rango, y por qué exige $R\ge d+1$

$\Sigma_C=(1/R)\sum_iC_iC_i^\top$ es definida positiva syss $\{C_i\}$ no está contenido
en ningún subespacio propio de $\mathbb R^d$ — es decir, syss $\mathrm{span}\{C_i\}=
\mathbb R^d$. Como además se exige $\sum_iC_i=0$ (un vínculo lineal), se necesita
$R\ge d+1$ (con $d$ vectores centrados nunca se garantiza rango $d$: p.ej. $d=2$,
$C_1=(1,0),C_2=(-1,0)$ suma cero pero rango $1$). La condición $\Sigma_C\succ0$ es
**abierta y densa** en el espacio de configuraciones centradas con $R\ge d+1$ — y no
vacía: el **simplex regular centrado**, los $R=d+1$ vértices de un simplex regular en
$\mathbb R^d$ trasladado a que su centroide sea el origen, siempre la satisface. *(Prueba
breve: el grupo de simetría del simplex actúa transitivamente sobre los vértices y de
forma irreducible sobre $\mathbb R^d$; $\Sigma_C$ conmuta con esa acción, luego por el
lema de Schur $\Sigma_C=cI_d$ para algún escalar $c$, y $c>0$ porque los $C_i$ no son
todos cero.)* Para $d=1$, $R=2$: el simplex regular es exactamente $C_\pm=\pm1$, la
configuración de Observación 5.

### 2.5 Teorema 1 (enunciado completo)

> **Teorema 1 (obstrucción abierta a la estabilidad rápida, $R\ge d+1$ general).** Sea $d\ge1$, $R\ge d+1$,
> $\{C_i\}_{i=1}^R\subset\mathbb R^d$ con $\sum_iC_i=0$ y $\Sigma_C:=(1/R)\sum_iC_iC_i^\top
> \succ0$ (abierto y denso en configuraciones centradas; realizado p.ej. por el simplex
> regular centrado). Sea
> $$r^*:=\lambda_{\min}(\Sigma_C)/\max_i\|C_i\|\;>0.$$
> Para **toda** perturbación $\Delta=(\Delta_1,\dots,\Delta_R)\in(\mathbb R^d)^R$ con
> $\sum_i\Delta_i=0$ y $\max_i\|\Delta_i\|<r^*$, defínase $V_i:=C_i+\Delta_i$ y (con
> $W_q:=I_d$, cualquier realización $W_k,W_v,\{e_j\}$ que produzca estos $C_i,V_i$ — ver
> §2.6) el campo correspondiente. Entonces, para **todo** $T>0$ y **todo** $\eta>0$:
> **(i)** $p^*=0$ es punto fijo exacto de $b$; **(ii)** $p^*=0$ es un repulsor estricto,
> $$\rho\big(D_pF(0)\big)\;\ge\;1+\frac\eta T\Big[\lambda_{\min}(\Sigma_C)-
> \max_i\|\Delta_i\|\max_i\|C_i\|\Big]\;>\;1.$$
> En particular la estabilidad rápida es falsa para todo campo en este entorno abierto —no sólo en un
> punto aislado del espacio de parámetros—.
>
> *(Demostración: Lema 2 da (i); Lemas 3–4 dan $\lambda_{\min}(\mathrm{sym}(M))>0$
> estricto bajo la hipótesis sobre $\Delta$; el Corolario 0 da (ii).)* $\blacksquare$

**Consistencia con Observación 5 ($d=1,R=2$).** Ahí $\Sigma_C=1$, $\max|C_i|=1$,
$r^*=1$: la bola $\{\Delta_+=-\Delta_-,|\Delta_+|<1\}$ da $V_+=1+\Delta_+\in(0,2)$,
$V_-=-V_+$, que siempre satisface $V_+>V_-$. El Teorema 1 recupera aquí una
**subregión estricta** de la respuesta exacta de Observación 5 (que no necesita cota
superior en $\Delta_+$, sólo $V_+>V_-$): es el precio esperado de un argumento
dimension-libre válido para $d,R$ generales frente a la fórmula cerrada exacta
disponible sólo en el caso escalar. El valor del Teorema 1 está en $d>1$ y $R>2$, donde
no existe (todavía) un análogo de Observación 5.

**Consistencia con el párrafo de multiplicidad a $R\ge3$ (línea 1098).** El Teorema 1
contiene el caso $V=C$ ($\Delta=0$) como el centro de la bola, y lo extiende: la
inestabilidad no es un artefacto de la coincidencia exacta $V=C$, persiste en todo un
entorno de radio $r^*>0$. También explica por qué **no hay contradicción** con el
ejemplo de punto fijo estable del mismo párrafo ($C=(-1,0,1)$, $V=(-1,10,-1)$): ahí
$\sum_iV_i=8\ne0$, fuera de la hipótesis $\sum\Delta_i=0$ del Teorema 1 — el teorema
no dice nada sobre esa instancia, y no debería, la estabilidad reportada ahí es real
(mismo patrón mecánico de prueba, según el propio texto).

**Ejemplo numérico de verificación** (no parte de la prueba, sólo chequeo): $d=1$,
$R=3$, $C=(-1,0,1)$ (la misma familia del párrafo de multiplicidad), $\Sigma_C=2/3$,
$r^*=2/3$. Tomando $\Delta=(0.5,-0.5,0)$ (norma máx. $0.5<2/3$): $V=(-0.5,-0.5,1)$,
$\sum V_i=0$ ✓. Cálculo directo: $b(0)=(1/3)(-0.5-0.5+1)=0$ ✓; $\mathrm{Cov}_{w(0)}(V,C)=
(1/3)[(-0.5)(-1)+(-0.5)(0)+(1)(1)]=0.5>0$, consistente con la cota del Teorema 1
($\ge2/3-0.5\cdot1=1/6$, y $0.5\ge1/6$ ✓).

### 2.6 De $(C,V)$ a $(W_q,W_k,W_v)$: el entorno abierto también lo es en el espacio nativo

Realización explícita: $d_e:=R$, $\{e_j\}$ la base canónica de $\mathbb R^R$, $W_k\in
\mathbb R^{d\times R}$ con columna $j$ igual a $C_j$, $W_v\in\mathbb R^{d\times R}$ con
columna $j$ igual a $V_j$ (así $C_i=W_ke_i$, $V_i=W_ve_i$ exactamente, sin restricción
cruzada entre columnas — a diferencia de intentar $d_e=1$, que fuerza $V\propto C$).
Esto da un punto explícito $(W_q,W_k,W_v,T)=(I_d,W_k^0,W_v^0,T^0)$ en el espacio nativo
de parámetros para cada elección de $\Delta$ en la bola del Teorema 1. Como
$\rho(D_pF(0))$ es una función **continua** de $(W_q,W_k,W_v)$ cerca de este punto (la
composición $(W_q,W_k,W_v)\mapsto(C,V)\mapsto M\mapsto\mathrm{spec}(M)$ es continua; el
punto fijo mismo depende continuamente de $W_q$ cerca de $W_q=I_d$ por el teorema de la
función implícita, ya que $M=D_pb(0)$ es invertible — todos sus autovalores tienen parte
real $>0$ por construcción, luego $0\notin\mathrm{spec}(M)$ — este es exactamente el
mecanismo del Lema 1 del paper, "regularidad y sensibilidad del equilibrio", línea 667,
aplicado aquí), y la desigualdad $\rho>1$ del Teorema 1 es **estricta**, existe un
entorno abierto genuino en $(W_q,W_k,W_v,T)$ —no sólo en la rebanada $W_q=I_d$— donde
la conclusión persiste. Esta última extensión es un argumento de continuidad estándar;
no se calcula aquí un segundo radio explícito para $W_q$ —eso queda abierto, ítem (a)
del §4—. **Cerrado el 2026-10-24, ver §6**: hay radio explícito en $(W_q,W_k,W_v)$, y el
argumento de función implícita de arriba no hace falta para $W_q$, porque el origen es
punto fijo para **todo** $W_q$ (con $p=0$ la necesidad $W_qp$ es nula).

## 3. Teorema 2 (secundario): el umbral $T$ de Apéndice K.3 no es ajustado

### 3.1 El mecanismo exacto de K.3, y dónde puede perder ajuste

Apéndice K.3 (~línea 2901) prueba que $b$ es no-expansiva (Lipschitz-1 en $p$) siempre
que $T\ge\|W_q\|\|W_k\|\|W_v\|R_E^2$, vía la desigualdad de Popoviciu sobre la varianza
(Popoviciu, 1935) combinada con Cauchy-Schwarz ponderada. Traduciendo esa cadena de
cotas a las variables $(C,V)$ directamente (sin pasar por $W_k,W_v,e$, que sólo pueden
**empeorar** la cota vía $\|W_k\|R_E\ge\max_i\|C_i\|=:R_C$ y $\|W_v\|R_E\ge\max_i\|V_i\|
=:R_V$, con igualdad en la mejor realización posible — p.ej. $d_e=1$, $e_i=C_i$, $W_k=1$
cuando $V\propto C$): el umbral en su **mejor caso realizable** es
$$T\ge R_C\cdot R_V\cdot\|W_q\|.$$
Popoviciu (1935): $\mathrm{Var}(X)\le(\max X-\min X)^2/4$ para $X$ acotada, con
**igualdad syss $X$ toma sólo los dos valores extremos, cada uno con probabilidad
$1/2$**. Los pesos *softmax* satisfacen $w_i>0$ para todo $i$ siempre (nunca hay peso
exactamente cero); para $R\ge3$ con al menos tres valores distintos de $u\cdot C_i$
(resp. $u\cdot V_i$) activos, la distribución bajo $w$ nunca es de dos puntos: la
desigualdad de Popoviciu es **siempre estricta** para $R\ge3$, en cada $p$. Esto sugiere
—sin probarlo todavía en general— que el umbral basado en Popoviciu tiene holgura
genuina, no sólo en el caso límite $T\to\infty$.

### 3.2 Instancia cerrada: $C=(-1,0,1)$, $V=C$ (autoatención), el umbral verdadero es $T^*=2/3$

Se calcula $\sup_p\|D_pb(p)\|$ **en forma cerrada**, sin numérica, para la misma familia
$C=(-1,0,1)$ que usa el párrafo de multiplicidad (línea 1098) — reduce a $\mathrm{Var}_
{w(p)}(C)$ porque $V=C$. Con $W_q=1$, $x:=p/T$, $Z(x):=1+2\cosh(x)$:
$$\mathbb E_w[C^2]=\frac{2\cosh x}Z,\qquad \mathbb E_w[C]=\frac{2\sinh x}Z,\qquad
\mathrm{Var}_w(C)=\frac{2\cosh x}Z-\frac{4\sinh^2x}{Z^2}.$$

> **Lema 5 (forma cerrada de la varianza).**
> $$\mathrm{Var}_w(C)=\frac{2\cosh x+4}{(1+2\cosh x)^2}.$$
>
> *(Demostración.* $Z^2\mathrm{Var}_w(C)=2\cosh x\cdot Z-4\sinh^2x=2\cosh x(1+2\cosh x)-
> 4\sinh^2x=2\cosh x+4\cosh^2x-4\sinh^2x=2\cosh x+4(\cosh^2x-\sinh^2x)=2\cosh x+4$,
> usando la identidad $\cosh^2-\sinh^2=1$. $\blacksquare$)*

> **Lema 6 (el máximo está en $p=0$, forma cerrada).** Sea $g(u):=(2u+4)/(1+2u)^2$ para
> $u\ge1$ (aquí $u=\cosh x\ge1$). Entonces $g$ es estrictamente decreciente en $u\ge1$:
> $$g'(u)=\frac{-4u-14}{(1+2u)^3}<0\quad\text{para todo }u\ge1.$$
> Por lo tanto $\sup_{p\in\mathbb R}\mathrm{Var}_{w(p)}(C)=\mathrm{Var}_{w(0)}(C)=g(1)=
> \frac{2+4}{9}=\frac23$, alcanzado únicamente en $p=0$.
>
> *(Demostración: $g'(u)=\dfrac{2(1+2u)^2-(2u+4)\cdot2\cdot2(1+2u)}{(1+2u)^4}=
> \dfrac{2(1+2u)-4(2u+4)}{(1+2u)^3}=\dfrac{-4u-14}{(1+2u)^3}$, negativo para todo $u\ge1$
> porque numerador y denominador son ambos negativos/positivos consistentemente
> ($-4u-14<0$ siempre; $(1+2u)^3>0$). $u=\cosh x$ alcanza su mínimo $1$ únicamente en
> $x=0$, y $g$ decreciente en $u\ge1$ implica que el máximo de $g(\cosh x)$ sobre $x$ se
> alcanza en $x=0$. $\blacksquare$)*

> **Teorema 2 (no-ajuste del umbral de K.3, instancia cerrada).** Para la familia
> $C=(-1,0,1)$, $V=C$, $W_q=1$, $e_i=C_i$, $W_k=1$: $\sup_p|b'(p)|=\dfrac{2}{3T}$ **en
> forma cerrada** (Lemas 5–6). $b$ es no-expansiva syss $T\ge T^*:=2/3$. El umbral de
> Apéndice K.3, en su mejor realización posible para esta instancia ($R_C=R_V=1$,
> $\|W_q\|=1$), exige $T\ge1$. Luego el umbral de K.3 **no es ajustado**: sobreestima el
> umbral verdadero en un factor $3/2$, para esta instancia con testigo cerrado.
>
> *(Demostración: los Lemas 5–6 dan $\sup_p\mathrm{Var}_{w(p)}(C)=2/3$ exactamente;
> $D_pb(p)=\mathrm{Var}_{w(p)}(C)/T$ cuando $V=C,W_q=1,d=1$ (caso escalar de la fórmula
> de fluctuación-disipación); no-expansividad exige $\sup_p|D_pb(p)|\le1 \iff T\ge2/3$.
> El cálculo de §3.1 da el umbral de K.3 en su mejor caso como $R_CR_V\|W_q\|=1\cdot
> 1\cdot1=1>2/3$. $\blacksquare$)*

### 3.3 Alcance exacto de este resultado secundario

Lo que se prueba: **existe** al menos una familia cerrada, con $R=3\ge3$ (donde
Popoviciu es genuinamente estricta por §3.1), donde el umbral de K.3 no es ajustado —
basta para refutar "el umbral de K.3 es necesario y suficiente" como conjetura general.
Lo que **no** se prueba: una fórmula cerrada del umbral **exacto** (necesario y
suficiente) $T^*(C,V,R,d)$ para configuraciones generales — el Lema 6 depende
fuertemente de la simetría de $C=(-1,0,1)$ (que hace $g$ una función de una sola
variable $u=\cosh x$, monótona); para $C,V$ asimétricas o $d>1$, $\sup_p\|D_pb(p)\|$ no
tiene, hasta donde se llegó aquí, una forma cerrada comparable, y calcularla en general
queda **abierto** (ítem (b) del §4).

## 4. Qué queda abierto, explícitamente

(a) El Teorema 1 dimensiona $r^*$ sólo en la dirección $\Delta$ (perturbación de $V$
alrededor de $C$), con $W_q=I_d$ fijo; extenderlo a un radio explícito también en
$(W_q,W_k,W_v,T)$ conjuntamente (no sólo el argumento de continuidad cualitativo del
§2.6) queda abierto. **Cerrado el 2026-10-24 (§6)**, con la salvedad de que la bola en
$W_v$ es la de las lecturas que mantienen $W_v\sum_ie_i=0$; fuera de esa rebanada el punto
fijo se mueve y vale el argumento de continuidad del §2.6.

(b) El Teorema 1 sólo habla de la **estabilidad local** de $p^*=0$ — no dice nada sobre
existencia/unicidad de *otros* puntos fijos en la misma bola de parámetros (podría haber
puntos fijos estables adicionales fuera del origen, como en el propio ejemplo de
multiplicidad de la línea 1098, aunque ahí la configuración de $V$ no es centrada). Una
prueba de **unicidad global** del punto fijo bajo las hipótesis del Teorema 1 (o de
existencia de un segundo punto fijo estable, que junto con el repulsor en $0$ daría
multiplicidad genérica — ítem 3 de la tarea original) no se intentó aquí por presupuesto
de tiempo; es la extensión más prometedora del Teorema 1.

(c) El Teorema 2 dejó sin cerrar la fórmula general del umbral ajustado $T^*(C,V)$ para
configuraciones sin la simetría de $C=(-1,0,1)$; sólo se probó no-ajuste puntual, no una
caracterización.

(d) Ningún resultado de ciclo límite o caos (ítem 4 de la tarea original) se intentó: los
ítems 1–3 parecían más alcanzables en el presupuesto disponible y el Teorema 1 ya da una
obstrucción genuina de codimensión llena, que es el objetivo declarado más fuerte del
encargo.

## 5. Referencias citadas (identificadores reales)

- Bendixson, I. (1902). Sur les racines d'une équation fondamentale. *Acta Mathematica*,
  25, 359–365. doi:10.1007/BF02419030 — (ya citado en `manuscript/paper.md`, Proposición
  5/Apéndice K.18, corregido 2026-08-19, decía "G.13"; reutilizado aquí verbatim para una
  matriz distinta).
- Popoviciu, T. (1935). Sur les équations algébriques ayant toutes leurs racines
  réelles. *Mathematica (Cluj)*, 9, 129–145. (Sin DOI — publicación pre-DOI; citación
  verificada vía búsqueda web, 2026-08-06. Ya referenciada sin cita formal en
  `manuscript/paper.md` Apéndice K.3, línea 2919, "la desigualdad de Popoviciu"; aquí se
  completa la referencia.)
- Weyl, H. (1912). Das asymptotische Verteilungsgesetz der Eigenwerte linearer
  partieller Differentialgleichungen. *Mathematische Annalen*, 71, 441–479. (Cota de
  perturbación de autovalores de matrices simétricas, forma estándar en Horn y Johnson,
  *Matrix Analysis*, 2ª ed., Cambridge University Press, 2012, Corolario 4.3.15 — no es
  el resultado original de Weyl 1912 sobre EDPs, pero la desigualdad de perturbación de
  autovalores lleva su nombre por convención estándar en álgebra lineal numérica.)

## 6. Cierre 2026-10-24: la Observación 8 entera, desde la Definición 2

`coq/theories/ExplicitRepellerRadius.v` mecaniza el Teorema 1 de esta nota (la Observación 8
del paper) sobre el mapa real, más cuatro cosas que esta nota dejaba en prosa o abiertas.

**Un solo centrado, y por qué.** Leído desde la Definición 2, $b=S/Z(C)$: en $p=0$ la
necesidad $N=W_qp$ es nula, toda valencia vale 0, y la partición $Z(C)=R$ **no ve a las
condiciones**. Entonces $b(0)=\frac1R\sum_iV_i$, y el punto fijo es una condición sólo sobre
las virtudes. Las claves entran únicamente por la derivada,
$D_pb(0)=\frac1T\mathrm{Cov}(V,C)W_q$, y con $\bar V=0$ el término de $\bar C$ se cancela.
Las dos hipótesis de la §2.5 ($\sum C_i=0$, $\sum\Delta_i=0$) son por lo tanto **una
instancia** de la única necesaria, $\sum_iV_i=0$. Mecanizado: la sección `Bridge` lleva sólo
`centered_V`, y `centered_values` deduce el caso viejo. En las primitivas de la Definición 1,
`values_centered_iff`: el centrado es $W_v\sum_ie_i=0$, sin nada de $W_k$; regiones
centradas lo dan para todo $W_v$ (`centered_environment_centers_values`). La realización
canónica de la §2.6 ($e_j$ la base canónica) **no** tiene regiones centradas: ahí el
centrado lo pone $W_v$.

**El radio explícito de la §4(a).** `repeller_near_identity`: con
$\lVert W_q-I\rVert\le\omega$ el margen es $\lambda_{\min}-\delta c-(c+\delta)c\,\omega$.
`repeller_joint_radius`: si además las claves se mueven a lo sumo $\varepsilon$ (cambio de
$W_k$), con $\delta$ medido contra las claves de partida, el margen es
$\lambda_{\min}-2c\varepsilon-(\delta+\varepsilon)(c+\varepsilon)-(c+\delta+2\varepsilon)(c+\varepsilon)\,\omega$
(`coercive_shift`: $\lambda_{\min}$ baja a lo sumo $2c\varepsilon$). $T$ es libre. Verificado
numéricamente antes de mecanizar, con claves **no** centradas, contra el Jacobiano numérico
del campo softmax (106 casos, 0 violaciones).

**El simplex regular de la §2.4, construido.** En vez del argumento de Schur:
$C_k=\kappa(e_k-\beta\mathbf 1)$ para $k\le d-1$ y $C_d=-(\kappa/s)\mathbf 1$, con
$s=\sqrt{d+1}$, $\beta=(1-1/s)/d$ y $\kappa=\sqrt{(d+1)/d}$. Es centrado
(`Csimp_centered`), de vértices unitarios (`Csimp_unit`), regular —producto interno $-1/d$
entre vértices distintos, `Csimp_regular`— y un marco ajustado,
$\sum_k\langle C_k,x\rangle^2=\frac{d+1}d\lVert x\rVert^2$ (`Csimp_tight`), así que
$\Sigma_C=I_d/d$ y $r^*=1/d$ (`regular_simplex_repels`). En $d=1$ los vértices son
exactamente $\pm1$ (`simplex_d1_is_obs7`). La identidad que cierra todo es
$-2\beta+d\beta^2+1/s^2=0$.

**El conteo de regiones, cerrado (2026-10-25).** `positive_margin_needs_d_plus_1_regions`:
con $\sum_iV_i=0$ un margen positivo exige $R\ge d+1$. En $p=0$ la Definición 2 da
$\langle x,D_pb(0)\,x\rangle=\frac1{TR}\sum_i\langle x,V_i\rangle\langle C_i,W_qx\rangle$; si
$R\le d$, las $R-1$ ecuaciones $\langle x,V_i\rangle=0$ ($i<R$) en $d$ incógnitas tienen una
solución $x\ne0$ (`underdetermined_has_nonzero_solution`, eliminación por inducción sobre las
incógnitas, sin teoría de rango), el centrado la hace ortogonal a $V_R$, y la forma se anula
contra el margen. El simplex regular ($R=d+1$) muestra que la cota se alcanza.

**Lo que sigue en prosa.** Los ítems (b)–(d) del §4.

