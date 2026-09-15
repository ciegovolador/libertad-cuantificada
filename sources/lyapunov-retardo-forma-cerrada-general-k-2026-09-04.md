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

## La plomería (`DelayLyapunovGeneralKPlumbing.v`)

Los lemas de `sum_f_R0` (`sum_shift`, `sum_split_first`, `sum_ext`, `sum_scal_l`, `sum_plus`) y
la pieza gruesa, **`Vq_decompose`**: toda forma cuadrática simétrica se parte en fila 0 +
columna 0 + bloque de retardos,

$$V_q\,P\,(k'{+}1)\,x \;=\; P_{00}x_0^2 \;+\; 2x_0\sum_{j\le k'} P_{0,j+1}x_{j+1} \;+\;
\sum_{i,j\le k'} P_{i+1,j+1}\,x_{i+1}x_{j+1}.$$

Y `Vq_step_delay_block` / `Vq_plain_delay_block`: los bloques de retardo de $V(\mathrm{step}\,x)$
y de $V(x)$ son **ambos** $V_q$ del certificado desplazado — el primero aplicado al estado sin
desplazar, el segundo al desplazado. Ahí, y sólo ahí, vivía lo que faltaba.

## La inducción, CERRADA (`DelayLyapunovGeneralKClosed.v`, 2026-09-05)

**El último paso no era una inducción sobre $k$.** Era un **segundo** modo de descomponer la
misma forma cuadrática.

`Vq_decompose` separa el **primer** índice. Su espejo, `Vq_back_decompose` (nuevo), separa el
**último**. Aplicados los dos a la *misma* $V_q\,Q\,(n{+}1)\,x$:

$$
\begin{aligned}
\text{por delante:}\quad & V_q\,Q\,(n{+}1)\,x = Q_{00}x_0^2 + 2x_0\!\sum_{j\le n}\!Q_{0,j+1}x_{j+1}
  \;+\; \underbrace{\textstyle\sum_{i,j\le n} Q_{i+1,j+1}x_{i+1}x_{j+1}}_{\text{bloque interior}}\\
\text{por detrás:}\quad & V_q\,Q\,(n{+}1)\,x = \underbrace{V_q\,Q\,n\,x}_{\ }
  + 2x_{n+1}\!\sum_{i\le n}\!Q_{i,n+1}x_i + Q_{n+1,n+1}x_{n+1}^2
\end{aligned}
$$

y aquí entra Toeplitz, **una sola vez y en un solo lugar**: $Q_{i+1,j+1}=Q_{ij}$ convierte el
bloque interior en $V_q\,Q\,n\,(x\circ S)$, o sea el MISMO objeto evaluado en el estado corrido.
Restando las dos descomposiciones, **el bloque interior se cancela solo** — aparece idéntico en
ambas — y queda `Vq_toeplitz_telescope`:

$$V_q\,Q\,n\,x - V_q\,Q\,n\,(x\circ S) \;=\;
\underbrace{Q_{00}x_0^2 + 2x_0\!\sum_{j\le n}\!Q_{0,j+1}x_{j+1}}_{\text{borde de adelante}}
\;-\;
\underbrace{2x_{n+1}\!\sum_{i\le n}\!Q_{i,n+1}x_i + Q_{n+1,n+1}x_{n+1}^2}_{\text{borde de atrás}}$$

que es exactamente el telescopado que el núcleo anticipaba. Ensamblado eso con las dos filas 0
(la de $V(\mathrm{step}\,x)$ y la de $V(x)$), los sumatorios sobrevivientes son cuatro, y las
cinco identidades del núcleo los cierran uno por uno:

- **`groupA`** — $(1-\rho)S_1 - S_2 + S_3$, donde $S_1=\sum_j p_{0,j+1}x_j$,
  $S_2=\sum_j p_{0,j+1}x_{j+1}$, $S_3=\sum_j p_{i,j+1}x_{j+1}$. Es la **única inducción del
  archivo**, y es sobre el **número de retardos**, no sobre la dimensión de la matriz: en cada
  paso el término interior se anula por `cross_x0_xm_cancels` y sólo sobreviven los dos
  extremos.
- **`groupB`** — $\rho S_1 + S_4$, con $S_4=\sum_i p_{ij}(k-i)x_i$. **Puntual, sin inducción**:
  `cross_xi_xk_cancels` anula cada sumando, luego el sumatorio entero es cero.
- **El paso final** es un `ring`: `xk_squared_cancels`, `cross_x0_xk_cancels` (más
  `cross_xi_xk_cancels` en $i=0$) y `x0_squared_gives_decrement`.

**Resultado** (`delay_lyapunov_decrement_general_k`), sin hipótesis sobre $\rho$ y sin instanciar
$k$:

$$V_k(\mathrm{step}\,x) \;=\; V_k(x) \;-\; 4\rho(1-\rho)\,x_0^2 \qquad \text{para todo } k\ge1.$$

Ya no hay escalones: $k=1$ vuelve como corolario (`delay_lyapunov_decrement_k1`, $k'=0$).

**Consecuencias sobre la trayectoria, también generales en $k$** — las mismas tres que los
archivos $k=1$ y $k=2$ sacaban de su decremento:

- `delay_lyapunov_decreasing_general_k` ($0\le\rho\le1$: nunca sube);
- `delay_lyapunov_strict_general_k` ($0<\rho<1$ y $x_0\ne0$: baja estricto — **el único estado
  que no gasta energía en un paso es el que tiene el valor actual en cero**);
- `delay_lyapunov_conserved_general_k_rho_eq_one` (el borde $\rho=1$, canal enteramente
  retardado, conserva);
- **`delay_lyapunov_energy_telescoping_general_k`**: la energía gastada en $n{+}1$ pasos es
  **exactamente** $4\rho(1-\rho)$ por la suma de los cuadrados de los valores actuales
  visitados. Igualdad, no cota.

18 resultados, 0 `Admitted`, `coqc` nativo (Rocq 9.1.1) código 0 y `check.sh` (WASM) código 0.

### Lección de táctica (heredada de la plomería, pagada cara)

`rewrite` de un lema con lambda bajo `sum_f_R0` falla o dispara en el lugar equivocado, y el
error sale como «not a valid ring equation» en un `ring` **posterior**, apuntando al lugar
equivocado. La ruta que funciona: `pose proof` del lema instanciado + `cbv beta` + `lra` con
cada suma como átomo. En el archivo de cierre eso se usa sistemáticamente, y el paso final se
hace `unfold p00, p0j, pij; ring` una vez que los sumatorios ya fueron eliminados por
sustitución.

## Lo que sigue abierto

- **La definitud $V_k\ge0$ para $k$ general.** Los archivos $k=1$ y $k=2$ la prueban para sus
  propias instancias (identidades de cuadrados exactas, sin división); para $k$ general no está
  hecha. Por eso `delay_lyapunov_energy_budget_general_k` toma la no negatividad del $V$
  terminal como **hipótesis explícita** en vez de derivarla — el presupuesto finito se sigue del
  telescopado *sólo* con esa pieza puesta. Es el ∅ que queda de este arco.
- Todo esto sigue siendo la **reducción LQ de un canal**, no el potencial completo. La
  cocoercividad no lineal para el mapa aumentado (§3.a.2) es otro objetivo y no se toca acá.
- **No integrado al paper**: mismo estatus exploratorio que $K2$/$K3$; la integración narrativa
  queda pendiente de decisión del usuario.

## Reproducción

El cálculo exacto (solución de la ecuación de Lyapunov sobre `Fraction`, interpolación de
Lagrange exacta, y chequeo del decremento) es un script corto y autocontenido de Python
estándar, sin dependencias — descrito íntegramente arriba: construir $A$, resolver
$A^\top PA-P=-4\rho(1-\rho)e_0e_0^\top$ como sistema lineal en las entradas de $P$, e
interpolar cada entrada en $\rho$.
