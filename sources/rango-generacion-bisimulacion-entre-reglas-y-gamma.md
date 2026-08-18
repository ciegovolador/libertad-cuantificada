src: derivación original (Claude Code) — §1-2 y §3.3 integrados a `manuscript/paper.md`; §3.1-3.2 (γ vectorial completo, vía S+A) derivados y verificados por completo, no integrados — decisión de adopción pendiente del usuario; ver §5 para el desglose exacto
title: Codimensión de generación entre dos reglas distintas (H.10 extendido, integrado), Proposición 2/7 generalizadas a matrices (verificado, integrado en K.9), y γ vectorial completo vía S+A — no SVD — con Proposición 1 vectorial y su costo real
o/: pedido del usuario, sesión 2026-08-09 — "check b first... a rule should generate a vectorial space..."; "both safe first, full generalización after..."; "yes do whatever it takes"; "let work on a source file go full vec witout toching paper"; "I want to simplify by generalising" (§6: un Principio general subsume §3/Proposición 1, K.11/Proposición 8, y §3.1-3.2 de este documento como tres instancias)

# Rango de generación entre reglas y su obstrucción a la bisimulación exacta

## 0. La pregunta del usuario, tal como se planteó

Tres afirmaciones encadenadas: (1) verificar primero que $b$ (la conducta) es, por
definición, el objeto correcto para hablar de "el espacio vectorial que una regla genera";
(2) una regla debería generar un espacio vectorial, y $\mathbb R^n$ nunca puede simular
$\mathbb R^{n-1}$ (ni, por extensión, $\mathbb R^{n+1}$) — para que una regla simule a otra,
ambas deberían generar espacios de la misma dimensión; (3) esto se relaciona con la
libertad-de-meta ($\gamma$).

## 1. Punto (1): $b$ y el espacio que genera — ya está en el paper, en H.10

No hace falta construir nada nuevo aquí: el Apéndice H.10 del paper ya define exactamente
este objeto. La conducta $b=\sum_iw_iV_i$ (Definición 1) sólo puede apuntar dentro de

$$\mathcal V:=\mathrm{span}\{V_a:a\in A\}\subseteq\mathbb R^d,$$

el espacio generado por los tokens de virtud disponibles. El Lema de H.10 ("codimensión de
generación", ya demostrado en el paper) mide exactamente cuánto le falta a $\mathcal V$ para
cubrir el autoespacio $E_\lambda$ que decide la continuación (Apéndice B/Proposición 3), vía
$g(\mathcal V,E_\lambda):=\dim E_\lambda-\dim(E_\lambda\cap\mathcal V)$. Esto ya es, en
efecto, "una regla genera un espacio vectorial, y su dimensión importa" — para **una sola**
regla comparada contra el autoespacio que su propia dinámica de continuación necesita, no
contra otra regla.

## 2. Punto (2): la obstrucción de rango, generalizada a DOS reglas

Lo que H.10 no hace —y es la extensión real que pide el usuario— es comparar $\mathcal V_A$
de una regla $A$ contra $\mathcal V_B$ de una regla **distinta** $B$, para preguntar si $A$
puede **bisimular** a $B$ (no sólo si $A$ alcanza su propio autoespacio de continuación).

**Hecho elemental (rango-nulidad, no un resultado nuevo).** Si $\dim\mathcal V_A=n_A$ y
$\dim\mathcal V_B=n_B$ con $n_A<n_B$, ningún mapa **lineal** $\mathcal V_A\to\mathcal V_B$
puede ser inyectivo: el rango de la imagen es a lo sumo $n_A<n_B$, así que el mapa no puede
distinguir todos los puntos de un espacio de $n_B$ dimensiones dentro de una imagen de a lo
sumo $n_A$. Ninguna combinación de los generadores de $A$ puede, entonces, reproducir de
forma fiel (inyectiva) el repertorio de comportamientos que $B$ sí puede generar. Esto es
exactamente la misma desigualdad de dimensión que el Lema de H.10 ya usa
($\dim(E_\lambda\cap\mathcal V)\le\dim E_\lambda$), aplicada ahora entre dos espacios
generados por reglas distintas en vez de entre un espacio generado y un autoespacio de
continuación.

**Consecuencia para bisimulación.** Una bisimulación genuina entre dos sistemas exige
simulación en **ambas** direcciones. Si $n_A\neq n_B$, la dirección "de menor a mayor" está
bloqueada por el hecho de arriba (sin importar cuál es cuál) — así que $\dim\mathcal
V_A=\dim\mathcal V_B$ es una condición **necesaria**, no suficiente, para que $A$ y $B$ sean
exactamente bisimilares. Cuando las dimensiones difieren, lo máximo alcanzable es una
**métrica** que acote la discrepancia (una distancia, no una equivalencia estructural exacta)
— exactamente el tipo de objeto que las Proposiciones 16/17 del paper ya construyen.

**Verificación adicional: §2.2 ya exige el espacio ambiente común.** El juego acoplado de
§2.2 hace de $E$ "un segundo jugador con la misma forma de la Definición 1", y actualiza a
$P$ con $b^P_t(p_t,E_t)$ — la valencia de $P$ es $\langle N^P,C_i^E\rangle$, que sólo está
definida si $N^P=W_q^Pp$ y $C_i^E=W_k^Ee_i$ viven en el **mismo** $\mathbb R^d$. La
compatibilidad dimensional entre dos reglas que interactúan no es una hipótesis nueva que
este documento introduce: **ya está exigida, implícitamente, por la propia Definición 1
acoplada** — sólo nunca se nombra como tal.

> **Lema (la dimensión de $\mathcal V$ es una obstrucción a la bisimulación exacta entre
> dos reglas).** Sean $A,B$ dos instancias de la Definición 1 (dos reglas, p. ej. los dos
> jugadores de §2.2) con espacios generados $\mathcal V_A,\mathcal V_B\subseteq\mathbb
> R^d$ (mismo $d$, por la compatibilidad de arriba), $n_A:=\dim\mathcal V_A$,
> $n_B:=\dim\mathcal V_B$. Si $n_A\neq n_B$, ningún mapa lineal $T:\mathcal
> V_A\to\mathcal V_B$ es a la vez inyectivo y sobreyectivo — en particular, ninguna
> bisimulación exacta que identifique de forma biunívoca las conductas alcanzables de $A$
> con las de $B$ vía un isomorfismo lineal puede existir. La dimensión es un certificado
> de no-bisimulación que no requiere examinar la dinámica en absoluto.
>
> *Demostración.* Rango-nulidad: para cualquier lineal $T:\mathcal V_A\to\mathcal V_B$,
> $\dim\ker T+\dim\mathrm{im}\,T=n_A$, luego $\dim\mathrm{im}\,T\le\min(n_A,n_B)$.
> Inyectivo exige $\dim\ker T=0$, i.e. $\dim\mathrm{im}\,T=n_A$, que con
> $\dim\mathrm{im}\,T\le n_B$ da $n_A\le n_B$. Sobreyectivo exige $\dim\mathrm{im}\,T=n_B\le
> n_A$. Ambos a la vez fuerzan $n_A=n_B$. $\blacksquare$
>
> **Nota.** Esto reusa la misma maquinaria que el Lema de H.10, no una nueva: la función
> $g(\mathcal V,E_\lambda):=\dim E_\lambda-\dim(E_\lambda\cap\mathcal V)$ de H.10, con
> $E_\lambda$ reemplazado por $\mathcal V_B$, da $g(\mathcal V_A,\mathcal
> V_B)=\dim\mathcal V_B-\dim(\mathcal V_B\cap\mathcal V_A)$: exactamente cuánto de lo que
> $B$ alcanza queda fuera de lo que $A$ puede generar. $g=0$ y su versión simétrica
> ($g(\mathcal V_B,\mathcal V_A)=0$) juntas son necesarias (no suficientes) para la
> bisimulación exacta.

**Chequeo contra las Proposiciones 16/17 (verificado, no supuesto).** Se leyó el enunciado
completo de ambas: comparan la transición blanda $w(T)$ **contra su propio límite duro**
$\delta_{V_{i^\star}}$ — el mismo codebook $\{V_1,\ldots,V_m\}$ en ambos lados, nunca dos
reglas distintas. La pregunta de dimensión-entre-reglas nunca se plantea ahí porque nunca
hace falta: por construcción, $\dim\mathcal V_A=\dim\mathcal V_B$ trivialmente, al ser el
mismo espacio. La extensión de este documento (comparar dos reglas genuinamente distintas)
es un caso que el paper **no cubre todavía**, no una corrección a lo que ya cubre.

## 3. Punto (3): el eco en γ — nota segura integrada; generalización completa pendiente

**Decisión del usuario (2026-08-09): "both safe first, full generalización after, the goal
is to have a full sound theory."** La nota segura (sin cambiar ninguna definición de §3) ya
está integrada en Apéndice B de `manuscript/paper.md`, inmediatamente después de la
discusión de $E$ no cuadrada/no normal — documenta la analogía sin tocar Definición 4,
Proposición 1, Proposición 2 ni Corolario 1. La generalización completa (§3.2 más abajo)
queda como el siguiente paso explícitamente solicitado, no como una posibilidad abierta sin
dueño.

El Apéndice B del paper ya trata el caso análogo a nivel de **estado**: cuando $E$ (el
operador de continuación) no es cuadrada ("espacio-persona ≠ espacio-entorno") o no es
normal, no hay autovalor que leer directamente — el objeto correcto es el **valor singular**
(SVD), no $\lambda$. Pero Apéndice B también trata, por separado, el caso **cuadrado pero
no normal** vía la parte simétrica de $E$ (reactividad). Es esta segunda vía, no la SVD,
la que resulta natural para $\gamma$ — desarrollado abajo, corrigiendo el borrador inicial
de esta sección (2026-08-09, primera versión de "go for it"), que había ido directo a SVD.

### 3.1 La generalización vectorial, desarrollada — vía $S+A$, no SVD

**Planteamiento.** Generalizar Definición 3: $\vec s,\vec v,\vec u\in\mathbb R^n$ (misma
dimensión $n$ en los tres, exigida por $\dot{\vec s}=\vec u(\vec v)-\vec v$), $\vec
u(\vec v)$ la reacción de la meta. El Jacobiano $\Gamma(\vec v):=Du(\vec v)\in\mathbb
R^{n\times n}$ generaliza $\gamma=u'(v)\in\mathbb R$; es **cuadrado** siempre que $n$ sea
el mismo en efecto y reacción —el caso relevante aquí, a diferencia de H.10/§2 donde dos
reglas distintas pueden generar espacios de dimensión distinta—.

**Descomposición $\Gamma=S+A$ (misma herramienta que Proposición 5, $J=S_J+A$, y que
Apéndice B para $E$ no normal).** $S:=(\Gamma+\Gamma^\top)/2$, $A:=(\Gamma-\Gamma^\top)/2$.

> **Hecho (elemental, verificado).** Para todo $w\in\mathbb R^n$: $w^\top\Gamma w=w^\top
> Sw$ — la parte antisimétrica **no contribuye nunca** a una forma cuadrática, porque
> $w^\top Aw=(w^\top Aw)^\top=w^\top A^\top w=-w^\top Aw\Rightarrow w^\top Aw=0$.
> Verificado numéricamente, 1000 casos aleatorios ($n=2..5$), error máximo $7\times10^{-15}$.

**La generalización de $\gamma<1$/$=1$/$>1$: autovalores de $S$, en cualquier dirección
propia.** El margen direccional es $w^\top(I-\Gamma)w=1-w^\top Sw$ para $\|w\|=1$ —
depende **sólo** de $S$, nunca de $A$, por el Hecho de arriba—. Como $S$ es simétrica,
sus autovalores $\lambda_1(S)\ge\cdots\ge\lambda_n(S)$ son reales, y por el cociente de
Rayleigh $\lambda_n(S)\le w^\top Sw\le\lambda_1(S)$:
- $\lambda_1(S)<1$: **toda** dirección de esfuerzo es libre en el sentido fuerte —
  generaliza $\gamma<1$ exactamente (en $n=1$, $S=\Gamma=\gamma$, $A=0$ siempre —
  ninguna matriz $1\times1$ tiene parte antisimétrica no nula—).
- $\lambda_n(S)>1$: **toda** dirección es cautiva.
- $\lambda_n(S)<1<\lambda_1(S)$: régimen **mixto**, algunas direcciones libres, otras
  cautivas — a lo largo de los autovectores de $S$, donde la lectura direccional es
  exacta (fuera de ellos, $w^\top Sw$ interpola entre $\lambda_n$ y $\lambda_1$, no hay
  "la" dirección cautiva o libre, hay un continuo).

**$A$ no está de más: crea una tercera forma de rotación, distinta de las otras dos que
el paper ya tiene.** $A\neq0$ no cambia ningún margen direccional propio (por el Hecho de
arriba), pero sí acopla direcciones entre sí —empujar en $w_1$ afecta la componente de
cierre en $w_2\perp w_1$—, un efecto puramente **cruzado**, nunca visible mirando una sola
dirección a la vez. El paper ya tiene **dos** mecanismos de rotación por parte
antisimétrica, y ninguno es este:
1. Proposición 2/Corolario 1: $M=\begin{pmatrix}0&a\\c&0\end{pmatrix}$ con $ac<0$ da
   autovalores imaginarios — rotación del **par** $(v,u)$ como sistema dinámico bilateral,
   con $v,u$ cada uno escalar.
2. Proposición 5/Reina Roja rotacional: $A\neq0$ en $J=S_J+A$ — rotación **a nivel de
   reglas** $\theta$, capa lenta.
3. **Esto** ($\Gamma=Du(\vec v)$, $A\neq0$): rotación a nivel de **esfuerzo**, dentro de
   una sola función estática $u(\cdot)$, sin necesitar que $v$ sea dinámico (Proposición 2)
   ni que haya una capa lenta de reglas (Proposición 5) — el fenómeno más simple de los
   tres en su maquinaria, el más nuevo en aparecer en el marco, exige sólo $n\ge2$ en un
   único $\vec v$ estático.

**El caso genuinamente rectangular ($n_u\neq n_v$) sigue siendo SVD, no $S+A$** —$S,A$
exigen $\Gamma$ cuadrada—: si efecto y reacción viven en espacios de dimensión distinta
(pregunta más rara, no motivada aquí por ningún caso concreto del marco, a diferencia del
caso cuadrado que sí generaliza algo que Definición 3 ya define), los valores singulares
siguen siendo el objeto correcto, y la obstrucción de rango de H.10/§2 sigue aplicando
igual: si $n_v>n_u$, al menos $n_v-n_u$ valores singulares son cero, direcciones de
esfuerzo invisibles para la meta por vacío de acoplamiento, no por acoplamiento débil.

### 3.2 Proposición 1 vectorial — más se salva de lo que la primera versión de esta sección decía

**Corrección (2026-08-09, "let work on a source file... go full vec").** La primera
versión de este documento decía que sólo sobrevivía una desigualdad, con sesgo. Es
demasiado pesimista — **la identidad exacta sí sobrevive, sólo cambia lo que dice**.

El teorema fundamental del cálculo, versión vectorial, da —sin ningún supuesto extra,
para cualquier $\vec u\in C^1$—:
$$\vec u(v_2)-\vec u(v_1)=\bar\Gamma\,(v_2-v_1), \qquad
\bar\Gamma:=\int_0^1 \Gamma\big(v_1+t(v_2-v_1)\big)\,dt,$$
**exactamente**, no una cota. Verificado numéricamente (cuadratura de 20.000 pasos contra
diferencia finita del Jacobiano, $\vec u$ no lineal en $\mathbb R^2$): error
$3\times10^{-9}$, al nivel de la propia cuadratura. El estimador
$\hat\Gamma(v_2-v_1):=\hat{\vec u}(v_2)-\hat{\vec u}(v_1)$ (con ruido de media cero como
en Proposición 1) es **insesgado para $\bar\Gamma(v_2-v_1)$, sin aproximar**.

**Lo que sí se pierde, con precisión —no "insesgadez", sino la lectura puntual.** El TVM
escalar da $\gamma(\xi)$ para un $\xi$ **puntual** dentro de $(v_1,v_2)$: se puede decir
"el acoplamiento en algún punto intermedio es esto". $\bar\Gamma$ es un **promedio a lo
largo de todo el segmento** ($\int_0^1\Gamma(\cdot)\,dt$), no la evaluación de $\Gamma$ en
ningún punto — para $\Gamma$ no constante, en general no existe $\xi\in[v_1,v_2]$ con
$\Gamma(\xi)=\bar\Gamma$ (el TVM vectorial falla en esto, exactamente como decía la
versión anterior de esta sección). La pérdida real es **interpretativa**: de "el
acoplamiento aquí" a "el acoplamiento promedio en el camino recorrido" — no es pérdida de
insesgadez, es pérdida de localización.

**Costo adicional, distinto del anterior: estimar $\Gamma$ completo, no sólo $\bar\Gamma
\delta$, exige $n$ sondeos independientes, no dos.** Un solo par $(v_1,v_2)$ da
$\bar\Gamma(v_2-v_1)$ — un vector, la acción de $\bar\Gamma$ sobre **una** dirección. Para
reconstruir $\bar\Gamma\in\mathbb R^{n\times n}$ completo hacen falta $n$ pares
linealmente independientes (una base de $\mathbb R^n$), exactamente como estimar una
matriz Jacobiana por diferencias finitas exige un sondeo por columna. El sondeo activo de
Proposición 1 (control dual, Feldbaum) ya declara que "conocer la propia libertad cuesta";
acá el costo escala con $n$, no es más una constante.

### 3.2b Conexión perdida, encontrada al revisar contra el resto del paper (importante)

**Todo §3.1-§3.2 de este documento es una instancia de un patrón que el propio paper ya
nombra explícitamente como recurrente, y que ya lo aplicó una vez a un objeto vectorial
antes que esta sesión lo hiciera para $v,u$.** Observación 2 (§3.1 del cuerpo), tras
establecer la no-identificabilidad de $\gamma$ a esfuerzo constante, dice: *"Reaparece,
siempre la misma idea a otra escala, cada vez que este marco necesita medir una
sensibilidad —Apéndice K.11, Apéndice C..."* Apéndice K.11 —Observación 4 y Proposición
8— es exactamente ese "otra escala": no identificabilidad de $D_\theta x^*$ (el análogo
de $\gamma$) a reglas quietas, y un test de sondeo activo para medirlo, con $\theta$ **ya
vectorial**. El propio texto de Observación 4 lo dice sin ambigüedad: *"Es el principio
de medición por perturbación (§3.2) un piso más arriba... con $(v,u,\gamma)$
reemplazados por $(\theta,x^*,D_\theta x^*)$."*

**Esto no invalida §3.1-§3.2 de este documento** —$v$ (esfuerzo) y $\theta$ (reglas) son
objetos distintos, a escalas de tiempo distintas, así que generalizar $v$ a vector no es
lo mismo que generalizar $\theta$, ya hecho—, pero sí muestra que debí revisar K.11 antes
de derivar desde cero, no después: es precisamente el paso 1 del proceso de integración de
fuentes ("check NUCLEO.md y archivos hermanos... por objetos relacionados que no
menciona"), que esta sesión no siguió hasta este chequeo de "conexiones perdidas".

**Hallazgo útil, no sólo la omisión: Proposición 8 usa una técnica más limpia que la de
§3.2 de este documento.** Proposición 8 sondea **eje por eje** ($\theta'=\theta_0+\Delta
e_l$) y toma el límite $\Delta\to0$ **por coordenada** —un TVM escalar genuino en cada
componente, ensamblando columnas—, evitando por completo la ambigüedad
promedio-vs-puntual del TVM vectorial que §3.2 encontró (el límite $\Delta\to0$ da la
derivada parcial exacta, no un promedio a lo largo de un segmento finito). La versión de
§3.2 de este documento (par finito $v_1,v_2$, dando $\bar\Gamma$ promediada) es la
generalización más fiel del **enunciado finito** de Proposición 1 tal como está escrito
—dos niveles, no un límite—; la técnica de Proposición 8 (infinitesimal, eje por eje) es
una alternativa **ya usada y vetada en este mismo paper**, para un objeto distinto, que
evita el costo interpretativo de §3.2 a cambio de exigir un límite en vez de una sola
medición finita. Ambas rutas son legítimas; cuál es más fiel al espíritu de Proposición 1
depende de si se prioriza "una sola medición finita" (§3.2, con su costo) o "exactitud
puntual" (Proposición 8, con su propio costo: un límite, no una medición real).

**Segunda conexión perdida, verificada: la parte antisimétrica $A$ de $\Gamma$ (§3.1)
califica para el mismo isomorfismo bivector↔antisimétrica que ya usa el resto del
marco.** El Lema 3 (Apéndice L) está enunciado en generalidad completa —para **cualquier**
matriz antisimétrica $m\times m$, no específicamente para $J$—: $\iota:\Lambda^2(\mathbb
R^m)\to\mathfrak{so}(m)$ isomorfismo lineal, verificado por construcción explícita. La
$A$ de este documento ($\Gamma=Du(v)$, esfuerzo vectorial) es una matriz antisimétrica
genuina de $\mathbb R^{n\times n}$, así que $A=\iota(B_A)$ para un bivector $B_A$ propio,
exactamente como Proposición 5 ya hace para la $A$ de $J=S_J+A$ (nivel de reglas). No se
desarrolla más aquí —qué significaría ese bivector concretamente para el esfuerzo, más
allá de existir formalmente, es una pregunta nueva, no resuelta—, pero la maquinaria para
hacerlo, si se quisiera, ya está en el paper y no exige nada nuevo.

### 3.3 Proposición 2 / Corolario 1 son un modelo distinto — verificado, generalización propia y no intentada

Se leyó Proposición 2 completa: es un juego bilateral **discreto**,
$v_{t+1}=au_t+v_0$, $u_{t+1}=cv_t+u_0$, con $v_t,u_t\in\mathbb R$ **ambos dinámicos** (dos
jugadores, cada uno reaccionando al otro), $M=\begin{pmatrix}0&a\\c&0\end{pmatrix}$,
$\lambda^2=ac$. Esto **no** es una instancia de la Definición 3 de §3.1 (una curva
estática $u(v)$ con un solo esfuerzo dinámico $v$ y una meta que sólo reacciona, no
juega) — es el modelo bilateral de §4.2, presentado como "el caso lineal completo" de la
misma idea, pero con su propia mecánica algebraica: no usa el TVM en absoluto (la
recursión ya es afín exacta, sin linealizar nada), así que **no hereda el problema de
§3.2**. Corolario 1 usa "$\gamma$" para el parámetro $c$ bajo $a=1$ — mismo nombre, rol
distinto al de Definición 4.

Generalizar $v_t,u_t\in\mathbb R^n$ requiere matrices $A,C\in\mathbb R^{n\times n}$ en vez
de escalares $a,c$, con $M=\begin{pmatrix}0&A\\C&0\end{pmatrix}\in\mathbb R^{2n\times2n}$.

**Corrección (2026-08-09, "do whatever it takes" del usuario): la nota anterior de este
documento decía que $\mathrm{spec}(M)^2=\mathrm{spec}(AC)$ exigía que $A,C$ conmuten. Es
falso — se verificó lo contrario.** Cálculo directo: si $M\binom pq=\mu\binom pq$
($\mu\neq0$), entonces $Aq=\mu p$, $Cp=\mu q$, luego $ACp=A(\mu q)=\mu(Aq)=\mu^2p$ — así
que $\mu^2\in\mathrm{spec}(AC)$, **sin usar en ningún paso que $A$ y $C$ conmuten**. La
dirección inversa también vale: dado $ACp=\nu p$ ($\nu\neq0$), $q:=Cp/\sqrt\nu$ da un
autovector genuino de $M$ con autovalor $\sqrt\nu$. La relación $\mathrm{spec}(M)^2=
\mathrm{spec}(AC)$ (autovalores no nulos, con multiplicidad doblada) es **general**, no
condicional. Verificado numéricamente: 2000 pares aleatorios $A,C$ **no conmutativos**,
error de coincidencia máximo $5\times10^{-14}$ (precisión de punto flotante).

**Consecuencia inmediata:** $\rho(M)<1 \iff \rho(AC)<1$ — la generalización exacta,
sin hipótesis extra, de $|\alpha_{\text{fast}}\beta_{\text{fast}}|<1$
(Proposición 2(i)/Proposición 7) a $\rho(AC)<1$.

**El punto fijo y el Jacobiano lento generalizan limpio, verificado a precisión de
máquina.** Con $x_P^{t+1}=Ax_E^t+\theta_P$, $x_E^{t+1}=Cx_P^t+\theta_E$
($\theta_P,\theta_E\in\mathbb R^n$ en el papel de las reglas), $P:=(I-AC)^{-1}$,
$Q:=(I-CA)^{-1}$ (ambas invertibles: $\rho(AC)=\rho(CA)<1$):
$$x_P^*=P\theta_P+PA\theta_E,\qquad x_E^*=QC\theta_P+Q\theta_E,$$
$$\bar g(\theta)=J\theta,\qquad J=\begin{pmatrix}P-QC & PA-Q\\ P+QC & PA+Q\end{pmatrix}.$$
Verificado dos formas independientes, 500 casos aleatorios con $\rho(AC)<0.9$: (a) contra
el punto fijo real, iterando la recursión 2000 pasos hasta convergencia; (b) contra
$\bar g(\theta)=J\theta$ directamente. Error máximo en ambos: $1.8\times10^{-15}$. **Y
reduce exactamente a la fórmula del paper**: con $A=\alpha_{\text{fast}}$,
$C=\beta_{\text{fast}}$ escalares, $P=Q=1/\Delta_{\text{fast}}$ (los escalares siempre
conmutan), y las cuatro entradas de $J$ de arriba colapsan, término a término, a
$J=\frac1{\Delta_{\text{fast}}}\begin{pmatrix}1-\beta_{\text{fast}}&\alpha_{\text{fast}}-1\\
1+\beta_{\text{fast}}&1+\alpha_{\text{fast}}\end{pmatrix}$ de Proposición 7(ii) — no una
analogía, la misma fórmula, caso $n=1$.

$S_J:=(J+J^\top)/2$, $A_{\text{antisim}}:=(J-J^\top)/2$ (Proposición 7(v)) generalizan
trivialmente: están definidos para cualquier matriz cuadrada, sin hipótesis adicional.

**Dónde se rompe, con contraejemplo explícito — no un supuesto.** Proposición 7(iv)
decide los tres regímenes (convergente/ciclo/escape) leyendo el **signo de la traza** de
$J$, válido porque en $2\times2$ con $\det J>0$ el signo de la traza determina el signo de
$\mathrm{Re}\,\mathrm{spec}(J)$. Para $J$ de $2n\times2n$ con $n\ge2$ esto **no**
sobrevive: búsqueda dirigida sobre 20.000 casos aleatorios ($n$ hasta 5) encontró 233
contraejemplos; el más simple, $n=4$: $\mathrm{tr}\,J=3.35>0$ pero un par de autovalores
con $\mathrm{Re}=-0.153$ —positivo-estabilidad falla pese a traza positiva—. Esto **no es
una obstrucción nueva**: es exactamente el hueco de dimensión general que Teorema 1 ya
declara en `manuscript/paper.md` (§6.4, ◐: "el certificado de Lyapunov... en dimensión
general" resuelto sólo parcialmente) — la misma maquinaria de Routh-Hurwitz/Lyapunov que
falta ahí es la que faltaría acá.

**Conclusión sobre "la misma pregunta hecha dos veces" (verificado, no sólo plausible
como decía la versión anterior de esta sección).** El párrafo que precede a K.9 en
`manuscript/paper.md` conecta explícitamente Corolario 1 (autovalores $\pm\sqrt{ac}$,
capa rápida) con la Reina Roja rotacional de reglas ($A\neq0$ en $J=S_J+A$, capa lenta)
como "el mismo mecanismo, un piso arriba". K.9/Proposición 7, verificado en su propio
texto, es "estados escalares, reglas escalares" — escalar en ambos lados de esa conexión.
Ahora verificado: **la generalización de la capa rápida (Proposición 2, $\rho(AC)<1$) y
del punto fijo/Jacobiano lento (Proposición 7(i)-(ii), fórmulas de arriba) son limpias,
sin hipótesis extra, y de hecho son la misma cuenta** (el $J$ de Proposición 7 se
construye directamente de $P,Q$ que vienen de $\rho(AC)<1$) — es, literalmente, una sola
generalización, no dos preguntas que resultan coincidir. Lo que **no** generaliza es la
clasificación limpia de tres regímenes de (iv), y eso es el hueco de dimensión general ya
conocido del proyecto, no uno nuevo que este documento haya descubierto.

## 4. Segundo-orden encontrado al verificar: una conexión ya existente, nunca citada

Al chequear H.10 contra el resto del paper se encontró que **la Observación 9 (Apéndice
K.13) usa la hipótesis "generación afín" — $\{C_i\}$ genera afínmente $\mathbb R^d$ con
$W_q$ invertible, $R\ge d+1$ — como una de las dos condiciones geométricas que cierran
(H1)**. Es la misma pregunta de H.10 ("¿mi conjunto finito de vectores genera suficiente
dimensión?"), aplicada a $\{C_i\}$ en vez de a $\{V_a\}$, en un apéndice distinto, sin
ninguna referencia cruzada entre ambas —verificado con `grep`, cero ocurrencias mutuas—.
No se propone unificarlas aquí (son hipótesis sobre objetos distintos, $C_i$ para (H1),
$V_a$ para continuación, con roles distintos en el marco), pero **sí** vale una nota cruzada
mínima en ambos lugares señalando que son la misma pregunta de rango/generación aplicada
dos veces, si esto se integra al paper.

## 5. Estado, y qué falta para que esto sea un resultado citable

- **§1 (b y H.10)**: ya es un hecho del paper, no una propuesta — sólo se verificó que es el
  ancla correcta.
- **§2 (obstrucción de rango entre dos reglas)**: ✅ **escrita como lema con demostración**
  (sesión 2026-08-09, "go for it" del usuario) — reusa la función $g$ de H.10 sin
  introducir maquinaria nueva; verificado que §2.2 ya exige el espacio ambiente común entre
  dos reglas que interactúan, así que la hipótesis del lema no es una restricción nueva.
  **Integrado a `manuscript/paper.md` como Corolario de H.10** (ver Apéndice H.10).
- **§3 (γ/SVD), nota segura**: ✅ **integrada** en Apéndice B de `manuscript/paper.md`
  (sesión 2026-08-09) — no cambia ninguna definición de §3, sólo documenta la analogía,
  igual que el resto de Apéndice B documenta el caso de $E$.
- **§3.1 (γ vectorial completo)**: ✅ **derivado, corregido dos veces** (sesión
  2026-08-09) — primero de SVD a $S+A$ ("go full vec"); después, tras chequear el paper
  contra sí mismo ("full sounding framework"), de "hecho nuevo verificado numéricamente"
  a **cita directa de Proposición 5** (Apéndice K.18), ya demostrada en generalidad
  completa (cualquier matriz real cuadrada) y ya mecanizada en Coq — mi verificación
  numérica del caso cuadrático era un corolario débil de la cota de Bendixson de
  Proposición 5(i), no un hallazgo propio. Identificados y distinguidos **tres**
  mecanismos de rotación por parte antisimétrica en el marco (Proposición 2, capa lenta
  vía Reina Roja, y este nuevo a nivel de esfuerzo) — antes sólo se conocían dos. SVD se
  mantiene como la herramienta correcta, mencionada aparte, sólo para el caso genuinamente
  rectangular $n_u\neq n_v$, no motivado hoy por ningún caso concreto del marco.
- **§3.2 (Proposición 1 vectorial)**: ✅ **re-derivado, más se salva de lo que la primera
  versión decía** — la primera versión de esta sección subestimó el resultado (decía que
  sólo sobrevivía una desigualdad con sesgo). El teorema fundamental del cálculo
  vectorial da una identidad **exacta**, verificada numéricamente (cuadratura de 20.000
  pasos, error $3\times10^{-9}$): el estimador es insesgado para $\bar\Gamma\delta$, un
  Jacobiano **promediado a lo largo del segmento**, no aproximado. Lo que realmente se
  pierde es la lectura **puntual** del TVM escalar (que da $\gamma$ en un punto específico
  $\xi$) — una pérdida interpretativa, no de insesgadez. Costo adicional identificado:
  reconstruir $\Gamma$ completo exige $n$ sondeos independientes, no dos — el costo de
  sondear (ya declarado en Proposición 1 para el caso escalar) escala con $n$.
- **§3.2b (conexión perdida, encontrada al chequear "missing connections")**: ⚠️
  **hallazgo real de proceso, no de matemática** — Apéndice K.11 (Observación 4,
  Proposición 8) ya generaliza el mismo principio de medición-por-perturbación a $\theta$
  vectorial, y Observación 2 (§3.1 del cuerpo) ya anuncia explícitamente que este patrón
  "reaparece... a otra escala" citando K.11 por nombre. Debí revisar K.11 antes de derivar
  desde cero — paso 1 del proceso de integración, no seguido hasta este chequeo. No
  invalida §3.1-§3.2 ($v$ y $\theta$ son objetos distintos), pero sí aporta una técnica
  alternativa ya vetada en el paper (sondeo infinitesimal eje-por-eje de Proposición 8,
  que evita la ambigüedad promedio-vs-puntual de §3.2 por completo) y confirma que $A$ de
  $\Gamma$ (§3.1) califica para el mismo isomorfismo bivector↔antisimétrica del Lema 3
  (Apéndice L), enunciado en generalidad completa, sin desarrollar qué significaría ese
  bivector para el esfuerzo.
- **§3.3 (Proposición 2/Corolario 1 → Proposición 7/K.9)**: ✅ **resuelto, no sólo
  intentado** (sesión 2026-08-09, "do whatever it takes") — corrección de una
  afirmación propia incorrecta (no hace falta que $A,C$ conmuten), demostración elemental
  de $\mathrm{spec}(M)^2=\mathrm{spec}(AC)$ en general, y generalización completa y
  verificada a precisión de máquina del punto fijo y el Jacobiano lento de Proposición 7
  (i)-(ii)-(v) a $x,\theta\in\mathbb R^n$ por jugador. La fórmula generalizada reduce
  exactamente a la del paper en $n=1$. Límite real, con contraejemplo explícito (no
  supuesto): la clasificación de tres regímenes de (iv) (signo de la traza) falla a partir
  de $n\ge2$ — mismo hueco de dimensión general que Teorema 1 ya declara en el paper, no
  uno nuevo. **Integrado a `manuscript/paper.md`, Apéndice K.9**, como extensión inmediatamente
  después del Corolario 2 (antes de K.10) — sin tocar la Proposición 7 ni el Corolario 2
  originales.
- **§4 (H.10 ↔ Observación 9)**: hallazgo verificado (grep, lectura de ambos pasajes
  completos), **integrado** como referencia cruzada bidireccional en `manuscript/paper.md`.
- **DOI/literatura**: ninguna cita externa nueva se usó ni se propone en este documento — el
  hecho de rango-nulidad, el TVM vectorial, y la generalización de Proposición 7 son
  álgebra/análisis elemental, sin necesidad de respaldo bibliográfico (igual que el resto
  de H.10 y Apéndice B). Una mención anterior, en el chat que originó este documento, de
  "bisimulación para sistemas lineales (Van der Schaft)" como posible literatura de
  respaldo **no fue verificada** y se descarta explícitamente — no citar sin antes
  confirmar con una búsqueda real.
- **Coq**: nada de esto está mecanizado todavía. §2 y §3.3 son ahora candidatas razonables
  a mecanización (demostraciones elementales, cortas, con verificación numérica ya hecha
  como guía) si se decide que esto entra al paper — no intentado en esta sesión.
- **Qué falta para "una teoría completa y sólida" (meta declarada por el usuario)**: con
  §1, §2, §3.1, §3.2 y §3.3 ahora todos derivados y verificados por completo (a precisión
  numérica o por demostración elemental, sin huecos de "no intentado" restantes en este
  documento), lo único que falta es de **alcance, no de matemática**: (a) decidir si
  vectorizar $v,u$ en Definición 3/4 es un movimiento de modelado deseado para
  `manuscript/paper.md` — la instrucción "go full vec" de esta sesión autorizó *derivar*
  la teoría completa, ya hecho, no *adoptarla* como definición viva del cuerpo (instrucción
  explícita: "witout toching paper"); (b) si sí, dónde vive en el paper (apéndice nuevo
  junto a H.10, o una extensión de Apéndice B análoga a la ya integrada) y si la
  Proposición 1 vectorial reemplaza o acompaña a la escalar (recomendado: acompaña —
  Proposición 1 sigue siendo exacta y más simple en el caso que de verdad motiva al
  proyecto). §3.3, en cambio, ya está en `manuscript/paper.md` — no depende de esta
  decisión, extiende un resultado ya vivo (Proposición 7/K.9) sin cambiar su alcance.

## 6. Simplificación por generalización (pedido del usuario, 2026-08-09): un solo principio, tres instancias

**Objetivo del usuario, explícito: "I want to simplify by generalising."** §3.2b ya
mostró que §3.1-§3.2 de este documento, Observación 2/Proposición 1 (§3 del cuerpo) y
Observación 4/Proposición 8 (K.11) son tres apariciones del mismo argumento. En vez de
sumar una tercera derivación paralela, se enuncia una sola vez, en generalidad, y las
tres se leen como instancias.

> **Principio (medición por perturbación, forma general).** Sea $f:\mathbb R^p\to\mathbb
> R^q$ de clase $C^1$, $x_0$ un punto de operación, $\Phi(x):=Df(x)\in\mathbb
> R^{q\times p}$.
>
> **(a) No identificable en reposo.** Observar $f(x_0)$ solo —sin variar $x$— no revela
> $\Phi(x_0)$: para cualquier $K\in\mathbb R^{q\times p}$, $\tilde
> f(x):=f(x_0)+K(x-x_0)$ coincide con $f$ en $x_0$ y tiene $D\tilde f(x_0)=K$
> arbitrario. *Demostración*: inmediata de la definición de $\tilde f$.
>
> **(b) Medición exacta, sondeo infinitesimal eje por eje.** Para $l=1,\ldots,p$, el
> límite $\lim_{\Delta\to0}\big(f(x_0+\Delta e_l)-f(x_0)\big)/\Delta$ da exactamente la
> columna $l$ de $\Phi(x_0)$ (definición de derivada parcial); ensamblando las $p$
> columnas se obtiene $\Phi(x_0)$ **exacto**, sin promediar.
>
> **(c) Medición por par finito, sólo exacta si $p=q=1$.** Para $p=q=1$, el TVM escalar
> da $f(x_2)-f(x_1)=f'(\xi)(x_2-x_1)$ para un $\xi\in(x_1,x_2)$ **puntual**. Para $p$ o
> $q>1$, sólo sobrevive la versión promediada: $f(x_2)-f(x_1)=\bar\Phi(x_2-x_1)$ con
> $\bar\Phi:=\int_0^1\Phi(x_1+t(x_2-x_1))\,dt$ (TFC vectorial) — exacta como identidad,
> pero $\bar\Phi$ no es, en general, $\Phi$ en ningún punto del segmento.
>
> **(d) Cuando $p=q$: $\Phi=S+A$ — no es un hecho nuevo, es Proposición 5 citada, no
> re-probada.** **Corrección (2026-08-09, "full sounding framework"): la primera versión
> de esta sección derivaba $w^\top\Phi w=w^\top Sw$ como hecho nuevo, verificado
> numéricamente. Es innecesario — Proposición 5 (Apéndice K.18, ya demostrada, ya
> mecanizada en Coq) ya da, para cualquier matriz cuadrada real $\Phi=S+A$
> ($S=(\Phi+\Phi^\top)/2$, $A=(\Phi-\Phi^\top)/2$), la cota de Bendixson **más fuerte**:
> $\lambda_{\min}(S)\le\mathrm{Re}\,\lambda\le\lambda_{\max}(S)$ y $|\mathrm{Im}\,\lambda|
> \le\|A\|_2$ para todo $\lambda\in\mathrm{spec}(\Phi)$ — el hecho de forma cuadrática que
> yo derivé es un corolario débil de esto, no un hallazgo independiente.** Proposición 5
> está enunciada para $J$ pero su demostración no usa nada específico de $J$ —es álgebra
> lineal de cualquier matriz real cuadrada—, así que se aplica a $\Phi$ verbatim, sin
> demostración nueva. $A$ admite lectura de bivector vía el isomorfismo del Lema 3
> (Apéndice L), también enunciado en generalidad completa.

**Las tres instancias del marco, como sustituciones de $(p,q,f,x_0)$:**

| Instancia | $p=q$ | $f$ | $x_0$ | Ruta usada en el paper/este documento |
|---|---|---|---|---|
| §3 del cuerpo (Def. 3/4, Prop. 1) | $1$ | $u(\cdot)$ | $v_0$ | (a) Observación 2; (c) Proposición 1, exacta por ser $p=q=1$ |
| K.11 (Obs. 4, Prop. 8) | $m$ (dim. de $\theta$) | $x^*(\cdot)$ | $\theta_0$ | (a) Observación 4; (b) Proposición 8, eje por eje |
| **Apéndice C (fluctuación-disipación)** | $d$ (dim. de $N,b$) | $b(\cdot)$ | $N_0$ | (a) citada explícitamente en la línea de Observación 2 ("Apéndice K.11, **Apéndice C**"), nunca chequeada hasta este pase; $\Phi=\mathrm{Cov}_w(V,C)/T$, cerrado, sin sondeo |
| §3.1-§3.2 de este documento | $n$ (dim. de $v$) | $u(\cdot)$ vectorial | $v_0$ vectorial | (a) trivial por (a) general; (c) primero (con el costo de §3.2); (b) disponible, no explotada hasta §3.2b |

**Cuarta instancia, encontrada al re-chequear el propio texto que motivó §6 (la línea de
Observación 2 nombra dos apéndices, K.11 y Apéndice C; sólo se había revisado K.11).**
Apéndice C da $\partial b/\partial N=\mathrm{Cov}_w(V,C)/T$ —un Jacobiano vector-a-vector
**ya cerrado**, sin necesitar sondeo activo, porque $\mathrm{Cov}_w(V,C)$ se deriva del
propio softmax, no se mide—. Es, en la forma, la instancia **más parecida** a §3.1-§3.2
de este documento de las tres ya existentes: mismo tipo de objeto (una función estática,
vector a vector, sin capa lenta ni dos jugadores dinámicos de por medio), a diferencia de
K.11 (objeto distinto, $\theta$, otra escala de tiempo).

**Corrección tras chequear K.25/Observación 6 directamente (2026-08-09): la mitad real de
esto ya está hecha; sólo la mitad imaginaria/antisimétrica sigue abierta.** Observación 7
(K.25) usa la identidad de fluctuación-disipación **en el caso escalar** ($d=1$: $F'(p^*)
=1+\eta b'(p^*)$, $b'(p^*)=\mathrm{Cov}_{w(p^*)}(V,C)/T$ con $\mathrm{Cov}$ ya un
escalar) — no es el caso matricial general de este documento, así que no compite con (d)
directamente. Observación 6, en cambio, sí trabaja en $d$ general con $D_pF(0)=I+
(\eta/T)\mathrm{Cov}_w(V,C)$, una matriz — y su demostración dice, explícitamente,
"cota de Bendixson [Proposición 5(i)... **reutilizada verbatim para $D_pb(0)$** en vez de
$J$]": **la mitad de (d) que usa $S$ (parte real, $\lambda_{\min}(S)\le\mathrm{Re}\,
\lambda$) ya se aplicó a este objeto exacto**, para probar inestabilidad en una bola
abierta alrededor de $V=C$. Lo que Observación 6 **no** hace, en ningún punto de su
demostración: usar la mitad de $A$ (parte antisimétrica, $|\mathrm{Im}\,\lambda|\le\|A\|_2$,
o la lectura de bivector). $\mathrm{Cov}_w(V,C)$ es simétrica sólo si $V_i=C_i$ para todo
$i$ ($\mathrm{Cov}_w(V,C)^\top=\mathrm{Cov}_w(C,V)$); en el campo libre genérico
$A=\tfrac12(\mathrm{Cov}_w(V,C)-\mathrm{Cov}_w(C,V))\neq0$ es plausible. **Verificada una
familia completa en Coq (2026-08-11):** `coq/theories/AntisymmetricFD_Bivector.v` da el
campo libre de dos regiones ($V$ = identidad, $C=(1,1)\|(1,-1)$, $T=1$) cuyos pesos
colapsan estructuralmente a $1/2$ ($\alpha_0=\alpha_1=s$), y prueba
$\mathrm{beta\_nonzero}:\forall s,\;A_{12}(s)=1/4\neq0$ para **todo** query $N=(s,0)$,
$s\in\mathbb R$ — toda una familia, no un punto —, con $A_{12}(s)=1/4$ constante en $s$.
Mecaniza además el enlace Lema 3 ($\mathrm{beta\_bivector\_nonzero}$: $\iota(\mathrm{beta})\neq\mathrm{mzero}$, 0 admits, pasa `check.sh`) y completa el $S+A$ (`Cov00=0$, `Cov11=-1/2`). Es una negación existencial **sobre una familia de un parámetro** —no "para todo" campo libre—: siguen sin probarse (y no se afirman) las degeneraciones ($V=C$ los hace simétricos) y la afirmación general "genéricamente ≠0" sobre todo el espacio $V,C,N$ (medida cero, no mecanizada). Distinto de lo que Observación
6 ya prueba (que usa sólo $S$), no una duplicación.

**Estructura general-n (2026-08-11, ampliación).** El mismo archivo mecaniza ahora la
identidad estructural para `n` regiones cualesquiera y `V,C,T,N` **sin hipótesis**
(Parte 1.5 del `.v`): $A_{12}=\tfrac14\sum_{i,j}w_iw_j\,\mathrm{wedge}(V_i-V_j,\,C_i-C_j)$,
teorema `beta_pair_sum`, con pasos `weight_sum_one` (Σw=1), `cov_pair_ident`
(identidad clásica de covarianza por pares), `cov_cross_ident`
($W=2(\mathrm{Cov}_{01}-\mathrm{Cov}_{10})$) y `beta_bivector_pair_sum`
($\iota(\beta)\neq mzero\iff W\neq0$). Corolario inmediato que también queda
mecanizado (`A12_zero_iff_wedge_sum_zero`): **la rotación existe si y sólo si la suma
de wedges ponderada es no nula** — la condición "$V_i=C_i$ para todo i" de arriba es el
caso diagonal de $W=0$, y el criterio general de degeneración es exactamente $W=0$. Con
esto la afirmación "genéricamente ≠0" queda **reducida a su ancla exacta**: el lado de
suficiencia se cerró mecanizando una región abierta no vacía — teorema
`beta_pos_if_wedges_pos` (Parte 1.5 del `.v`, verificado: 0 admits, `check.sh`): si todos
los wedges son $\ge 0$ y el par $(0,1)$ es positivo, entonces $\beta=A_{12}>0$, así que la
rotación existe en una condición de dimensión completa (Zariski-abierta, $\beta\neq0$
garantizado); lo único no mecanizado es el lado de medida cero (~las direcciones con
$W=0$ dentro de ese abierto), que es exactamente la clase de degeneración. El régimen
`n=2` con pesos no colapsados que antes vivía sólo como verificación numérica externa
(V,C,N fijos, `Cov01=-2.944`, `Cov10=+1.568`, `A12=W/4=-2.256`, W=-9.024, coincidencia a
1e-12) está ahora **mecanizado en la Parte 2b del `.v`** (sección
`ConcreteNonCollapsedField`): sus logits autoconsistentes `nc_alpha_calc_0/1/2`
($\alpha=[-3,3,4]$), la no-colapsación de los pesos `nc_weight_distinct_01/02/12`
(pares distintos vía `exp_increasing`), y la identidad para ese campo
`nc_concrete_field_pair_sum` (`beta=W/4`), 0 admits. Lo que queda numérico es sólo la
expansión decimal de los `exp` (p.ej. $W=-9.023\ldots$), no demostrable sin cotas
analíticas completas de `exp`. **Nota de auditoría:** el borrador en git HEAD de ese
ejemplo numérico tenía $\alpha=[-1,5,4]$ que **no** se sigue de sus propios $V,C,N$ (los
consistentes son $\alpha=[-3,3,4]$); la cifra corregida vive ahora en el `.v`. Registro
de qué se verificó/quedó confirmado: (i) `check.sh`/jsCoq 0 errores, 0 `Admitted`; (ii)
DOI — ninguna cita externa nueva; Kubo/Amari/Bridle ya con DOI real en la bibliografía
del paper (`manuscript/paper.md` 4213/4236/4277); (iii) integración: propuesta de una
línea en `manuscript/paper.md` Apéndice C (fila β del §6.4 o párrafo "La respuesta es la
covarianza") — no aplicada aún.

**Qué compra esto, concretamente.** Nada de §1-§5 cambia matemáticamente —el Principio no
prueba nada nuevo, empaqueta lo ya probado tres veces bajo una demostración común,
exactamente (a)-(d) de arriba, cada una un párrafo—. Lo que se gana: si esto se integrase
al paper, sería **una** entrada nueva (el Principio, con su demostración de cuatro líneas)
más **tres** filas de sustitución, en vez de tres derivaciones independientes —Observación
2/Proposición 1 y Observación 4/Proposición 8 podrían, en principio, reescribirse como
corolarios directos del Principio, aunque esto **no se propone aquí**: son resultados ya
publicados y estables del cuerpo/K.11, y STYLE_GUIDE §XIV ("un review limpio no gradúa el
documento") aconseja no tocarlos sin razón que no sea esta consolidación en sí. Lo que sí
es enteramente nuevo y sin costo de tocar nada existente es la fila de este documento
(γ vectorial): se integra citando el Principio general en vez de repitiendo su
demostración.

**Estado:** el Principio general está enunciado y verificado (cada parte (a)-(d) es
elemental o ya verificada numéricamente en secciones anteriores de este documento). No
integrado a `manuscript/paper.md` — vive aquí, a la espera de la misma decisión de alcance
que §3.1-§3.2 (¿se adopta γ vectorial en el paper?), más una segunda decisión, más chica
y de menor riesgo: si se adopta, ¿entra como el Principio general con tres instancias, o
sólo como la instancia nueva (γ vectorial) con una nota que menciona el paralelo con K.11
sin reescribir Observación 2/Proposición 1 como corolarios? La segunda opción es
estrictamente más segura (cero riesgo sobre texto ya publicado) al costo de no capturar
toda la simplificación que "generalizar" podría dar.
