# El certificado de Lyapunov del canal retardado: forma cerrada general-$k$

Fecha: 2026-09-04. Estado: forma cerrada **derivada y verificada exactamente** para
$k=1..12$; instanciada y verificada en Coq en `coq/theories/SatiatedDelayLyapunovK3.v`
(3 `Lemma`, 0 `Admitted`, `check.sh` código 0). **La inducción general-$k$ en Coq sigue sin
hacerse** — pero ya tiene objetivo exacto.

## Por qué esto y no otra cosa

El handoff de 2026-08-31 (`estado-nucleo-...`, §3.d) tiene una **regla de oro** escrita porque
una sesión anterior se fue derivando hacia sub-filas cada vez más angostas y hubo que frenarla.
Nombra dos objetivos legítimos: §3.a.2 (cocoercividad no lineal al potencial completo) y §3.b
(el núcleo). Este documento ataca **§3.b, item 1**: *«Forma cerrada general-$k$ del certificado
de Lyapunov — inducción sobre la dimensión en Coq. Hay $k=1$ (18 `Qed`) y $k=2$ (7 `Lemma`); el
patrón está derivado a mano hasta $k\le15$. La inducción sobre la dimensión no se intenta.»*

## El canal y el certificado

El canal retardado de la rama saciada, con estado $(a,x_1,\dots,x_k)$ —$a$ el valor actual,
$x_i$ el retardo de $i$ pasos—:

$$a' = (1-\rho)a - \rho\,x_k,\qquad x_1'=a,\qquad x_i'=x_{i-1}.$$

El certificado es la solución **única** de la ecuación de Lyapunov discreta
$$A^\top P A - P = -4\rho(1-\rho)\,e_0e_0^\top,$$
o sea el decremento exacto por paso $V(Ax)=V(x)-4\rho(1-\rho)a^2$ que $k=1$ y $k=2$ ya tenían.

## La forma cerrada

Resolviendo esa ecuación en aritmética **racional exacta** e interpolando en $\rho$:

$$\boxed{\;
\begin{aligned}
P_{00} &= 1+k\rho\\
P_{0j} &= \rho\bigl(-1+(k+2-2j)\rho\bigr) & &1\le j\le k\\
P_{ij} &= \rho^2\bigl(1+(k-2(j-i))\rho\bigr) & &1\le i\le j\le k
\end{aligned}\;}$$

es decir
$$V_k=(1+k\rho)a^2+\rho^2(1+k\rho)\sum_i x_i^2+2\sum_j \rho\bigl(-1+(k{+}2{-}2j)\rho\bigr)a\,x_j+2\sum_{i<j}\rho^2\bigl(1+(k{-}2(j{-}i))\rho\bigr)x_ix_j .$$

**Verificación** (aritmética exacta, sin punto flotante):

- coincide con la solución exacta de la ecuación de Lyapunov para $k=1,\dots,12$, a cinco
  $\rho$ racionales distintos cada uno;
- la identidad de decremento $V(Ax)-V(x)=-4\rho(1-\rho)a^2$ se comprueba en puntos racionales
  aleatorios para $k=1,\dots,8$;
- **los $V_1$ y $V_2$ que ya estaban en Coq son exactamente los casos $k=1$ y $k=2$ de esta
  fórmula** — comprobado contra las definiciones existentes, no supuesto.

Y `SatiatedDelayLyapunovK3.v` instancia $k=3$ y lo verifica **dentro de Coq**, que es una
comprobación independiente del CAS.

## La reformulación que hace viable la inducción

La doble suma $\sum_{i<j}$ es lo que hace incómoda la inducción. Se elimina. Escribiendo
$P_{ij}=\rho^2(1+k\rho)-2\rho^3(j-i)$ para $i,j\ge1$, y usando
$\sum_i x_i^2+2\sum_{i<j}x_ix_j=\bigl(\sum_i x_i\bigr)^2$:

$$V_k=(1+k\rho)a^2+\rho^2(1+k\rho)S^2-4\rho^3T+2a\Bigl[\bigl(-\rho+(k{+}2)\rho^2\bigr)S-2\rho^2W\Bigr]$$

con $S=\sum_i x_i$, $W=\sum_i i\,x_i$, y
$$T=\sum_{i<j}(j-i)\,x_ix_j=\sum_{m=1}^{k-1}C_m\,(S-C_m),\qquad C_m=\sum_{i\le m}x_i .$$

La identidad de $T$ es la pieza útil: $\#\{m: i\le m<j\}=j-i$. **Queda todo en sumas simples de
sumas de prefijos** — una sola recursión, que es la forma en que la inducción en Coq tiene
chance.

## El núcleo de la inducción, mecanizado (`DelayLyapunovGeneralKCore.v`)

La inducción no se cierra con la reformulación de prefijos sino por vía **entrywise**, y ahí
la matemática es corta. Dos piezas, las dos verificadas:

**1. El certificado es TOEPLITZ en los retardos.** Para $i,j\ge1$, $P_{ij}$ depende sólo de
$j-i$, luego $P_{i+1,j+1}=P_{ij}$ (`Pmat_toeplitz`). **Eso es lo que hace telescopar el
desplazamiento**: al correr el estado, la submatriz de retardos se reproduce a sí misma
corrida un lugar, y sólo sobreviven los bordes (índice $0$ e índice $k$).

**2. Los bordes se cancelan — cinco identidades exactas.** Expandiendo $V(\mathrm{step}\,x)-V(x)$
y agrupando por monomio:

| monomio | identidad | resultado |
|---|---|---|
| $x_0x_m$, $1\le m\le k{-}1$ | $P_{1,m+1}+(1-\rho)P_{0,m+1}-P_{0m}$ | $0$ |
| $x_ix_k$, $1\le i\le k{-}1$ | $P_{ik}+\rho P_{0,i+1}$ | $0$ |
| $x_k^2$ | $\rho^2P_{00}-P_{kk}$ | $0$ |
| $x_0x_k$ | $-2\rho(1-\rho)P_{00}-2\rho P_{01}-2P_{0k}$ | $0$ |
| $x_0^2$ | $(1-\rho)^2P_{00}+P_{11}+2(1-\rho)P_{01}-P_{00}$ | $\mathbf{-4\rho(1-\rho)}$ |

Las cinco cierran con `ring` y son **generales en $k$** ($kk$ entra como real cualquiera). La
última **es** el decremento: sale exactamente $-4\rho(1-\rho)$, ni un término más.

**Así que la razón por la que el decremento vale para todo $k$ está probada.** Lo que queda es
plomería.

## Lo que sigue abierto

- **La inducción general-$k$ en Coq no está cerrada.** Lo que falta es **exactamente** el
  ensamblado: definir $V_k$ como suma doble de `Pmat` y manipular `sum_f_R0` —separar el
  índice $0$, separar el índice $k$, reindexar la suma desplazada— para juntar Toeplitz con
  las cinco cancelaciones. **Es mecánica, no matemática**: las identidades que la hacen
  verdadera ya están probadas y son generales en $k$. **No afirmar que está cerrada.**
- La definitud $V_k\ge0$ y el telescopado de energía existen para $k=1$ (y parcialmente $k=2$);
  para $k$ general no se intentan.
- Todo esto sigue siendo la **reducción LQ de un canal**, no el potencial completo. La
  cocoercividad no lineal para el mapa aumentado (§3.a.2) es otro objetivo y no se toca acá.

## Reproducción

El cálculo exacto (solución de la ecuación de Lyapunov sobre `Fraction`, interpolación de
Lagrange exacta, y chequeo del decremento) es un script corto y autocontenido de Python
estándar, sin dependencias — descrito íntegramente arriba: construir $A$, resolver
$A^\top PA-P=-4\rho(1-\rho)e_0e_0^\top$ como sistema lineal en las entradas de $P$, e
interpolar cada entrada en $\rho$.
