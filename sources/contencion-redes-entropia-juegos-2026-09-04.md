# Contención, redes, entropía y juegos: qué conecta con qué

Fecha: 2026-09-04. Estado: `coq/theories/AttentionWeightedContainment.v` (9 resultados) y
dos teoremas nuevos en `coq/theories/RotationRequiresOppositeSigns.v` (pasa a 12),
0 `Admitted`, `check.sh` código 0.

## 0. El resultado que abre todo lo demás: el factor no es $R$, es $1/w_j$

Todo el arco de contención se hizo a **pesos uniformes**: $b=(W_v/R)\sum_i e_i$, de donde el
factor de contención salía $R$. Pero los pesos de la atención **no** son uniformes. Con pesos
generales $b=W_v\sum_i w_ie_i$:

| perturbación | ganancia |
|---|---|
| **coherente** (todo el entorno se mueve $d$) | $W_v\,d\sum_i w_i = W_v d$ si $\sum w=1$ |
| **local** (la región $j$ se mueve $d$) | $W_v\,w_j\,d$ |

$$\boxed{\text{factor de contención} = 1/w_j}$$

`containment_factor_is_inverse_weight`, con `uniform_weight_recovers_R` recuperando el caso
anterior. **Lectura**: la asimetría de contención de una persona es **el inverso de cuánta
atención recibe**. Deja de ser una propiedad del **tamaño** del entorno y pasa a ser una
propiedad de la **posición** de la persona en la distribución de atención — o sea, es
**desigual entre personas del mismo entorno**.

## 1. Ciencia de redes (Barabási–Albert)

La conexión es inmediata y no es decorativa. Si los pesos $w_i$ son homogéneos, todas las
personas del entorno tienen el mismo factor $R$. Si son **de cola pesada** —que es lo que
produce el *preferential attachment* de Barabási & Albert, *Science* 286:509–512, 1999,
[doi:10.1126/science.286.5439.509](https://doi.org/10.1126/science.286.5439.509)— entonces:

- los **hubs** ($w_j$ grande) tienen factor de contención **chico**: casi no están contenidos;
- la **periferia** ($w_j\to0$) tiene factor **enorme**: contención extrema.

**En un entorno *scale-free* la contención no es un número, es una distribución de cola
pesada.** Esto es de segundo orden respecto del arco: el arco decía «el contenido es el que
liga»; con pesos heterogéneos dice **quién** es el contenido, y que la respuesta es muy
desigual dentro del mismo entorno.

## 2. Entropía (Shannon → Rényi → Hill) — el «$R$ típico» es un número efectivo

`eff_number` $=1/\sum_i w_i^2$ es simultáneamente:

- el **índice de Laakso–Taagepera** (número efectivo de partidos), *Comparative Political
  Studies* 12(1):3–27, 1979,
  [doi:10.1177/001041407901200101](https://doi.org/10.1177/001041407901200101);
- el **inverso del índice de participación**;
- el **número de Hill de orden 2**, o sea $\exp(H_2)$ con $H_2$ la entropía de **Rényi** de
  orden 2 — Hill, *Ecology* 54(2):427–432, **1973**
  ([doi:10.2307/1934352](https://doi.org/10.2307/1934352)); nótese **1973**, no 1975 como se
  cita a veces.

`eff_number_uniform` da que a pesos uniformes vale $R$. Entonces el «$R$ típico» del arco es
la **perplejidad de la distribución de atención**.

**Consecuencia con filo**: la **temperatura** de la softmax mueve esa entropía directamente.
Un entorno **concentrado** (entropía baja, número efectivo chico) tiene **menos** asimetría
típica que uno **difuso** con las mismas $R$ regiones. Y eso **cruza** con
`ValueChannelCriterion.v`, que ya había probado que subir la temperatura **no** desacopla a
los jugadores: la temperatura no apaga el canal de valor, pero **sí** mueve el número efectivo
y por lo tanto el reparto de contención. No son el mismo efecto y conviene no confundirlos.

## 3. Teoría de juegos (Monderer–Shapley) — el eje de signo, exacto

Un juego suave tiene **función potencial** exactamente cuando las derivadas cruzadas
coinciden (Monderer & Shapley, *Games and Economic Behavior* 14(1):124–143, 1996,
[doi:10.1006/game.1996.0044](https://doi.org/10.1006/game.1996.0044)). En dinámica de
gradiente eso es $b=c$, o sea **antisimetría nula**. Mecanizado:

- `potential_iff_no_antisymmetry` — $A=0\iff b=c$: **la parte antisimétrica ES la obstrucción
  a que el juego sea un juego potencial**;
- `rotation_excludes_potential` — si hay rotación, $A\ne0$, luego **no hay potencial**.

Y el resultado del arco es más fuerte que «no potencial»: la rotación pide $bc<0$, o sea
cruzadas de **signo opuesto** — lo más lejos posible del potencial, no simplemente distinto.
Esto le da nombre de teoría de juegos al eje de signo: **Zenón/potencial vs Reina Roja/ciclo**,
que es justamente la razón por la que las dinámicas de mejor-respuesta convergen en un caso y
ciclan en el otro. Conecta además con el vocabulario «potencial/rotacional» que el proyecto ya
usaba por el lado del filtro KL.

## 3bis. Hidalgo: meritocracia vs **topocracia** — el nombre exacto del resultado

Borondo, Borondo, Rodriguez-Sickert & Hidalgo, *«To Each According to its Degree: The
Meritocracy and Topocracy of Embedded Markets»*, *Scientific Reports* **4**:3784, 2014
([nature.com/articles/srep03784](https://www.nature.com/articles/srep03784),
[PMC3896904](https://pmc.ncbi.nlm.nih.gov/articles/PMC3896904/)) — el título es un juego
deliberado con la fórmula de Marx («de cada cual según su capacidad, a cada cual según su
necesidad») y define la distinción que este arco necesitaba:

> Un sistema es **meritocrático** si lo que a uno le toca depende de sus **capacidades**;
> es **topocrático** si depende de su **posición en la red**.

Su modelo es **perfectamente meritocrático en redes completas** y se vuelve **topocrático en
redes ralas** — como las de la sociedad real. El grado medio de conexión controla la
transición.

**El factor de contención $1/w_j$ es topocrático por construcción.** No depende de **ningún**
atributo de la persona —ni de su $\lambda'$, ni de su $\eta$, ni de su conducta—: depende
**sólo** de cuánta atención recibe. Mecanizado:

- `topocracy_ratio` — la razón de contención entre dos personas es la razón **inversa** de sus
  pesos de atención, $(1/w_j)/(1/w_k)=w_k/w_j$;
- `uniform_weights_no_topocracy` — a pesos iguales la razón es $1$: la posición **no**
  diferencia, y la conducta vuelve a ser el único diferenciador. Ése es el extremo
  «meritocrático» del eje.

**Y el dial entre los dos extremos es `eff_number`** $=1/\sum_iw_i^2$. Número efectivo alto
(atención difusa) $\Rightarrow$ pesos parejos $\Rightarrow$ la posición importa poco. Número
efectivo bajo (atención concentrada) $\Rightarrow$ la posición domina. Es exactamente el eje
de Hidalgo, con la **concentración de la atención** en el papel de la **ralitud de la red**.

**Por qué importa para el núcleo**: el proyecto mide libertad con cantidades **propias** del
agente ($1-\gamma$, $|\lambda|$, su techo). Este resultado dice que hay una componente de la
libertad que **no es del agente en absoluto**: es de su lugar en la distribución de atención
del entorno. Dos personas idénticas —mismo $\lambda'$, mismo $\eta$, misma conducta— tienen
techos distintos si reciben atención distinta. **Eso es topocracia de la libertad**, y es una
lectura que el marco escalar no podía siquiera formular.

## 3ter. La consecuencia: **la libertad se parte en dos regímenes distributivos**

Si el factor de contención es $1/w_j$ y la atención es un recurso **conservado**
($\sum_iw_i=1$, porque es una softmax), entonces **no se puede aliviar la contención de una
persona sin agravar la de otra**. Mecanizado en `PositionalFreedomZeroSum.v`:

- `positional_freedom_is_zero_sum` — es **imposible** subirle el peso a $j$ dejando a todos los
  demás iguales o mejor;
- `someone_must_lose` — y el perdedor es **exhibible**, por búsqueda acotada con `Rlt_dec`,
  **sin lógica clásica**.

**El contraste es el resultado**:

| | régimen distributivo |
|---|---|
| **intrínseca** — margen $1-\lvert1-\lambda'\rvert$, canal propio | **no** es de suma cero: todos pueden maximizar la suya a la vez |
| **posicional** — $1/w_j$ | **suma cero**, estrictamente |

Una se **produce**; la otra se **reparte**. Y es una distinción **normativa**, no sólo técnica:
«que cada uno cultive la suya» tiene sentido para la intrínseca y **no** para la posicional,
porque ahí cultivarla es quitársela a alguien. El núcleo hablaba de «dos libertades» como dos
**medidas** del mismo tipo de cosa; esto dice que hay dos **tipos** de cosa.

**Lectura operativa** (declarada, no mecanizada — haría falta la softmax explícita): subir la
**temperatura** aplana los pesos, sube el número efectivo y por lo tanto **iguala** los
$1/w_j$. Cruzado con `ValueChannelCriterion.v`, que prueba que la temperatura **no** desacopla
a los jugadores, queda una frase precisa: **la temperatura compra igualdad posicional, no
estabilidad.** Dos efectos distintos del mismo parámetro.

## 4. Schelling — el aviso que hay que poner, y es serio

Todo lo anterior es **lineal** en $e$: la ganancia local es $W_vw_j$, y con $w_j$ chico la
persona «no mueve el agregado». **Schelling refuta eso fuera del régimen lineal**: *Dynamic
models of segregation*, *Journal of Mathematical Sociology* 1(2):143–186, 1971,
[doi:10.1080/0022250X.1971.9989794](https://doi.org/10.1080/0022250X.1971.9989794) muestra que
con **umbrales**, micro-motivos diminutos producen macro-comportamiento total: cerca de un
punto de volteo, la influencia de **una** región sobre el agregado es $O(1)$, **no** $O(w_j)$.

**Así que toda la lectura de contención de este arco es una afirmación del régimen lineal.**
No es un tecnicismo: es exactamente el régimen donde la sociología dice que la cosa se pone
interesante.

**Puesto a prueba el mismo día — y la conclusión cambia** (`TippingBreaksPositionalDestiny.v`).
Con la conducta en forma de **incrementos**, $dg_i$ la sensibilidad local de la región $i$:

$$\text{factor de contención}=\frac{\sum_i w_i\,dg_i}{w_j\,dg_j}
=\underbrace{\text{posición}}_{\text{conservada}}\times\underbrace{\text{sensibilidad}}_{\textbf{no}\ \text{conservada}}$$

Con sensibilidades **iguales** se recupera $1/w_j$ exacto. Con un punto de volteo —peso $1/10$,
sensibilidad $100$, contra peso $9/10$ y sensibilidad $1$— el factor cae de **10** a **1.09**:
el peso no cambió, cambió la sensibilidad. Y la sensibilidad **no es un recurso conservado**
($\sum$ de una sensibilidad uniforme $c$ es $(n{+}1)c$, sin cota).

**Consecuencia normativa, y es la mejor noticia del arco**: no se le puede dar **más atención**
a todos —eso es estrictamente de suma cero—, pero **sí** se puede hacer a todos más
**sensibles**. La **posición se reparte**; la **sensibilidad se produce**. Schelling no refuta
el resultado de suma cero: le agrega la salida que le faltaba, y es la salida **no**
distributiva.

## 5. Hidalgo–Hausmann — pista, NO afirmación

*The building blocks of economic complexity*, *PNAS* 106(26):10570–10575, 2009,
[doi:10.1073/pnas.0900943106](https://doi.org/10.1073/pnas.0900943106) mide complejidad por un
**método espectral** sobre una red **bipartita** (países × productos). La estructura
persona × regiones de este proyecto es también bipartita, y su libertad de continuación es
también un **hecho espectral** ($|\lambda|$). **La analogía es tentadora y no está
verificada**: no se afirma ninguna correspondencia entre el ECI y $|\lambda|$. Queda anotado
como pista, con la advertencia explícita —dos veces cara en esta sesión— de que dos objetos
con el mismo papel narrativo pueden tener referentes formales distintos.

## Alcance

- Lineal en $e$; $\sum w=1$ (softmax) para la lectura de «posición en la atención».
- La identidad `eff_number` $=\exp(H_2)$ **no** está mecanizada (haría falta `exp`/`ln`): se
  declara y se cita.
- El puente a juegos potenciales se mecaniza en su **forma algebraica** ($A=0\iff b=c$); que
  las cruzadas del Jacobiano sean derivadas segundas de pagos es la lectura de dinámica de
  gradiente, declarada, no derivada acá.
- Schelling entra como **límite del régimen lineal**, no como resultado propio.
- Nada de esto está en `manuscript/paper.md`.
