# $\rho(P)=1$ exacto para propagación fila-estocástica: real, pero NO es "el filo" de
Corolario 1, y NO es consecuencia de la diagonal cero — corregido tras chequeo adversarial

**Origen**: instrucción del usuario, "do it" — instanciar el criterio de diagonal cero
(`gamma-lambda-zero-diagonal-criterion.md`) en un modelo real de $N\ge3$ entidades, no
sólo nombrarlo. Se elige GCN sin auto-lazos (Kipf y Welling, 2017).

**Resultado (corregido tras chequeo adversarial — la versión original tenía tres
problemas reales, dos de ellos serios).** El hecho algebraico central
—$\rho(D^{-1}A)=1$ exacto— **sobrevive**, verificado y Coq-parcial. Pero:
1. **La diagonal cero no es la causa.** La prueba nunca usa $P_{ii}=0$ — sólo usa
   no-negatividad y fila-suma-1. **Cualquier** matriz fila-estocástica no negativa tiene
   $\rho=1$ exacto, con o sin auto-lazos. El "truco" $\tilde A=A+I$ de Kipf y Welling,
   si se normalizara por fila ($D^{-1}(A+I)$), **también** daría $\rho=1$ por el mismo
   argumento — la historia causal "sin auto-lazo → $\rho=1$ → inestable; $+I$ lo
   arregla" **no puede ser correcta como estaba escrita**. (Nota adicional: K&W usan en
   realidad la normalización **simétrica** $\tilde D^{-1/2}\tilde A\tilde D^{-1/2}$, no
   $D^{-1}(A+I)$ fila-estocástica — una matriz distinta, con comportamiento espectral
   genuinamente distinto, que este archivo no distinguía.)
2. **No es "el filo" de Corolario 1.** El $\gamma=1$ de Corolario 1 viene de un sistema
   **afín** $x=Mx+k$, donde el borde es la degeneración de esa ecuación de punto fijo.
   La propagación de GCN, $x_{t+1}=Px_t$, es **lineal homogénea** ($k=0$) — siempre
   tiene el punto fijo trivial $x=0$, una estructura distinta. La analogía se afirmaba,
   no se verificaba.
3. **"Ni converge ni escapa" es, en el caso genérico, incorrecto.** Para $P$
   fila-estocástica, la teoría estándar de cadenas de Markov/Perron-Frobenius dice: si
   el grafo es irreducible y no bipartito (aperiódico), $x_t$ **converge** —a un
   múltiplo del vector de unos, consenso—, no "ni converge ni escapa". El colapso a un
   subespacio de baja dimensión (Oono y Suzuki, citado en la versión original como
   "consistente") **es exactamente convergencia**, lo opuesto de la indeterminación del
   filo. Sólo en el caso especial bipartito hay oscilación de período 2, más cercana a
   "filo" pero no el comportamiento genérico.

**Estatus**: derivación propia, corregida tras chequeo adversarial. Coq parcial
(el hecho de norma, más tratable que el radio espectral completo) intentado en este
turno.

## La derivación

Sea $A$ la matriz de adyacencia de un grafo simple (sin auto-lazos: $A_{ii}=0$ para
todo $i$ — diagonal cero, exactamente la condición estructural del archivo anterior,
ahora para $N$ entidades, no sólo 2), y $D=\mathrm{diag}(\deg(1),\dots,\deg(N))$. La
propagación normalizada de GCN (sin el "truco de renormalización" $+I$ de Kipf y
Welling) es $P:=D^{-1}A$.

**Hecho 1 (diagonal cero se preserva).** $P_{ii}=A_{ii}/\deg(i)=0/\deg(i)=0$ para todo
$i$ con $\deg(i)>0$ — la propiedad estructural del archivo anterior, ahora para $N$
entidades genéricas, no sólo el caso $N=2$.

**Hecho 2 ($P$ es fila-estocástica).** Cada fila de $P$ suma exactamente 1:
$\sum_jP_{ij}=\frac{1}{\deg(i)}\sum_jA_{ij}=\frac{\deg(i)}{\deg(i)}=1$ (para todo nodo
sin aislar, $\deg(i)>0$) — por construcción, no por elección de parámetros.

**Hecho 3 (el vector de unos es autovector con autovalor 1).** $P\mathbf1=\mathbf1$
—consecuencia directa del Hecho 2—, así que $1\in\mathrm{spec}(P)$.

**Hecho 4 (ningún autovalor excede 1 en módulo).** Para cualquier autovalor $\lambda$ de
$P$ con autovector $x$ ($Px=\lambda x$), tomando la coordenada $i$ de mayor módulo
($|x_i|=\|x\|_\infty$):
$$|\lambda|\,\|x\|_\infty=|\lambda x_i|=\Big|\sum_jP_{ij}x_j\Big|\le\sum_jP_{ij}|x_j|\le\|x\|_\infty\sum_jP_{ij}=\|x\|_\infty$$
(usando $P_{ij}\ge0$ y el Hecho 2). Como $\|x\|_\infty>0$ (autovector no nulo), $|\lambda|\le1$.

**Conclusión: $\rho(P)=1$ exactamente**, combinando Hechos 3 y 4 —$1$ es alcanzado
(Hecho 3) y nada lo excede (Hecho 4)—, **para cualquier grafo sin nodos aislados**, sin
hipótesis de regularidad, conectividad, ni ningún parámetro ajustable. Este es el hecho
de Perron-Frobenius/cadenas de Markov más elemental posible —no requiere el teorema
completo de Perron-Frobenius, sólo la cota de norma de operador $\rho(P)\le\|P\|_\infty$
combinada con un autovector explícito—.

## Lo que realmente pasa bajo iteración: consenso (Markov/Perron-Frobenius), no "el
filo" — retirado y corregido

**Retractado.** La sección original de este archivo argumentaba que $\rho(P)=1$
significaba que GCN sin auto-lazo está "siempre en el filo de Corolario 1" —el régimen
donde la linealización no decide—. El chequeo adversarial mostró que esto es, en el caso
genérico, **lo opuesto de lo que ocurre**: para $P$ fila-estocástica con el grafo
irreducible y no bipartito (aperiódico) —el caso típico, no una excepción—, la teoría
estándar de cadenas de Markov dice que $x_t=P^tx_0$ **converge** a un múltiplo del
vector de unos (consenso) — la linealización **sí decide**, y decide convergencia, no
indeterminación. El colapso a subespacio de baja dimensión de Oono y Suzuki (2020) —que
la versión original citaba como "consistente con el filo"— es, precisamente,
**convergencia**, no el "ni disuelve ni explota" del filo. Sólo el caso especial
bipartito (grafo 2-coloreable, sin ciclos impares) da oscilación de período 2, más
cercana en espíritu al filo de $\gamma=-1$ de Corolario 1 —pero es el caso especial, no
el genérico—.

**Lo que sí es real y sobrevive**: $\rho(P)=1$ exacto, para cualquier matriz
fila-estocástica no negativa (con o sin diagonal cero — ver corrección #1 arriba), es un
hecho elemental y cierto, verificado y parcialmente formalizado en Coq
(`RowStochasticSpectralBound.v`). Es, simplemente, **un hecho distinto** del que la
sección original afirmaba: no es un umbral de indeterminación análogo a $\gamma=1$, es
la condición que garantiza —vía Perron-Frobenius, en el caso aperiódico— convergencia a
consenso. Genuinamente interesante por derecho propio, pero no la generalización de
Corolario 1 que se había prometido.

## La salvedad honesta: esto NO se transfiere automáticamente a la atención *softmax* real

**Diferencia estructural real, que hay que nombrar antes de generalizar de más.** En
GCN, la propagación es **lineal**: $P=D^{-1}A$ es, literalmente, su propio Jacobiano en
todo punto (no hay dependencia del estado en los pesos $P_{ij}$). En atención *softmax*,
los pesos $w_i(p)$ **dependen del estado** $p$ —son la variable, no una constante—, así
que el Jacobiano relevante ($\partial b/\partial p$, ya derivado en
`network-science-combinatorial-bridge.md` vía $\mathrm{Cov}_w(V,C)$) **no es la matriz
de pesos misma**, es su **derivada respecto al estado** —un objeto de curvatura,
distinto—. La cota de no-expansividad ya derivada esta sesión
($\|\partial b/\partial p\|\le(1/T)\|W_q\|\|W_k\|\|W_v\|R_E^2$) **no** da
automáticamente $\rho=1$ exacto —da una cota que depende de $T$ y de las normas de los
pesos, ajustable, no un hecho estructural fijo como en GCN—. **La atención softmax NO
hereda gratis el resultado "$\rho=1$ siempre" de GCN** —tiene su propia estructura, ya
investigada por separado esta sesión (con resultados mixtos: inestable en el ejemplo de
un solo agente, dicotomía exacta en el criterio $N=2$)—. Presentar esto como una
resolución de (H1) para atención sería exactamente el tipo de sobreclamo que los
chequeos adversariales de esta sesión han corregido repetidamente; se evita aquí
explícitamente.

## Qué es esto, con precisión (revisado tras chequeo adversarial)

**No es** la generalización del criterio de diagonal cero de
`gamma-lambda-zero-diagonal-criterion.md` a $N\ge3$ —esa pieza sigue pendiente: la
diagonal cero resultó no ser la causa de nada aquí—. **Sí es** un resultado real,
autocontenido, sobre propagación fila-estocástica en GNNs: $\rho=1$ exacto para
cualquier grafo, con la lectura correcta siendo convergencia a consenso
(Perron-Frobenius/Markov), no indeterminación tipo filo. Interesante por sí mismo,
correctamente acotado ahora, pero **no** cierra el pendiente de instanciar el puente
$\gamma\leftrightarrow|\lambda|$ para $N\ge3$ entidades —ese hallazgo sigue por hacerse—.

## Siguiente paso

1. **Hecho.** Chequeo adversarial — encontró tres problemas reales (diagonal cero no es
   la causa; conflación con la normalización simétrica real de K&W; "filo" incorrecto,
   el caso genérico converge). Corregido inline arriba en todo el archivo.
2. **Hecho, y sigue siendo válido pese a las correcciones**: Coq del hecho de norma
   $\infty$ para listas de longitud $N$ arbitraria —
   `coq/theories/RowStochasticSpectralBound.v`— sigue siendo correcto como fact
   independiente (fila-substocástica $\Rightarrow$ acotado), sólo cambió la
   interpretación de qué significa, no el álgebra.
3. **Sigue pendiente, sin resolver por este archivo**: instanciar el criterio de
   diagonal cero de `gamma-lambda-zero-diagonal-criterion.md` para $N\ge3$ con un
   ejemplo real donde la diagonal cero **sí** sea la causa estructural relevante (no
   sólo un efecto colateral de otra propiedad, como ocurrió aquí con la
   fila-estocasticidad). GCN no lo logró; sigue siendo una brecha abierta.
4. Si se persigue: dado que el caso genérico de propagación fila-estocástica converge
   (no es indeterminado), preguntar si ESO —convergencia a consenso vía
   Perron-Frobenius— es en sí mismo relevante para (H1)/(H4) de atención, por una vía
   distinta a la ya explorada (no-expansividad + Brouwer + Opial,
   `network-science-combinatorial-bridge.md`) — podría ser una conexión real, no
   perseguida aquí.
