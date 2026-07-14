src: nota de trabajo (derivación, fase rigurosa)
title: La ecuación de Price como atención, γ vs. γ_SIR, y cultura como objeto de dos lados
o/: Claude Code, 2026-07-13

# La ecuación de Price como atención, y cultura simétrica en S

Parte de `sources/meme-levistein-complexity.md` (el dump crudo de memética, con la
ecuación de Price $\Delta\bar z=\mathrm{Cov}(w_i,z_i)+\mathrm E(w_i\Delta z_i)$ y el
$R_0=\beta/\gamma$ del modelo SIR) y de la revisión previa que estableció: (1) SIR/$R_0$
ya tiene hogar genuino en J.11 (`manuscript/paper.md` ~línea 2700, vía la matriz de
próxima generación, sin identificación formal reclamada — sólo mismo criterio
espectral); (2) la ecuación de Price no tiene hogar en el corpus — hueco genuino; (3)
$\gamma$ choca: la $\gamma(v):=u'(v)$ de la Definición 4 (pendiente de la curva de
reacción) no tiene relación algebraica con la $\gamma$ de recuperación del SIR que
aparece junto a $R_0=\beta/\gamma$ en el mismo dump de memética; (4) "cultura de dos
lados" está sólo a medias: hoy $\mu'$ (auto-destilación del lado $E$,
`cuadro-comparativo-teorias.md` §4, fila Memética) es la única pieza, sin componente
simétrico del lado $P$.

Notación: uso tal cual la de la Definición 1/2 del paper —
$N=W_qp$, $C_i=W_ke_i$, $V_i=W_ve_i$, $\alpha_i=\langle N,C_i\rangle$,
$w_i=\exp(\alpha_i/T)/Z$, $S:=\sum_i\exp(\alpha_i/T)V_i\in\mathbb R^d$,
$b=S/Z=\sum_iw_iV_i$ (Observación 1) — y la $\gamma(v):=u'(v)$ de la Definición 4. No
edito `manuscript/paper.md`; esto es material de preparación en `sources/` únicamente.

## Parte A — La ecuación de Price como identidad exacta de la atención (lectura sincrónica)

### A.1 El caso sincrónico: teorema, no metáfora

Fijo un instante $t$ y trato la población como las $R$ regiones $\{e_i\}$, con "aptitud"
$w_i$ (peso *softmax*, ya normalizado: $\sum_iw_i=1$) y "rasgo" $z_i:=V_i\in\mathbb R^d$
(vectorial; todo lo que sigue vale componente a componente, y $\mathrm{Cov}$/$\mathrm E$
son lineales, así que la extensión de escalar a vector es automática — no hay carga
extra).

Defino la **media no ponderada** $\bar V:=\frac1R\sum_iV_i$ (la conducta que resultaría
de atención uniforme, $T\to\infty$) y la **covarianza poblacional** en la convención
estándar de Price —promedio no ponderado sobre las $R$ regiones, cada una con peso
$1/R$—:
$$\mathrm{Cov}(w,V):=\frac1R\sum_iw_iV_i-\bar w\,\bar V,\qquad \bar w:=\frac1R\sum_iw_i=\frac1R.$$

**Lema A (identidad exacta).**
$$b=\bar V+R\cdot\mathrm{Cov}(w,V).$$

*Demostración.* $\mathrm{Cov}(w,V)=\frac1R\sum_iw_iV_i-\frac1R\bar V=\frac1R(b-\bar V)$
porque $\sum_iw_iV_i=b$ por definición. Despejando, $b-\bar V=R\cdot\mathrm{Cov}(w,V)$.
$\blacksquare$

Tres líneas, verificadas paso a paso — no hay salto. Esto **es** el término de
selección de Price, $\mathrm{Cov}(w_i,z_i)$, aplicado literalmente: la atención
ponderada por *softmax* menos la atención uniforme (el "antes de seleccionar") es
exactamente $R$ veces la covarianza peso–valor. La Definición 1 dice que $b$ es una
media ponderada de $V_i$ por $w_i$ — eso es *precisamente* el objeto que la ecuación de
Price toma como entrada, y la identidad de Price para una media ponderada (sin término
de mutación, porque aquí no hay generación siguiente — es una sola foto en $t$) es una
identidad algebraica universal para *cualquier* media ponderada frente a la media
simple. El Lema A no depende de que $w_i$ sea *softmax* en particular; vale para
cualquier $w_i\ge0$ con $\sum w_i=1$. Lo que hace la Definición 1 relevante es que
identifica $w_i$ y $V_i$ con objetos con nombre (peso de atención, valor), no que
invente una nueva identidad matemática.

**Qué mapea a qué (A.1):** generación → conjunto de regiones en un instante fijo $t$;
individuo → región $e_i$; aptitud $w_i$ → peso de atención; rasgo $z_i$ → valor $V_i$;
media de la población antes de seleccionar $\bar z$ → media no ponderada $\bar V$;
media de la población después de seleccionar $\bar z'$ → la conducta $b$ misma.

### A.2 El caso diacrónico: analogía estructural exacta, pero NO la misma fórmula

La lectura "generación → paso de atención" (pesos que cambian de $t$ a $t+1$, según
propone la tarea) es un objeto **distinto** del A.1, y hay que ser honesto sobre dónde
se parece y dónde no.

Sea $\Delta w_i:=w_i(t{+}1)-w_i(t)$ y $\Delta V_i:=V_i(t{+}1)-V_i(t)$ (el segundo sólo
tiene sentido si el entorno es no estacionario — ver A.3). Por sumación de Abel
(descomposición discreta exacta del producto, análoga a la regla de Leibniz — no es un
paso que requiera justificación adicional, es álgebra):
$$\Delta b:=b_{t+1}-b_t=\sum_i\Delta w_i\,V_i(t)+\sum_iw_i(t{+}1)\,\Delta V_i.$$

Esto **parece** la ecuación de Price (dos términos, "selección" + "mutación") y de
hecho el primer término *es* una covarianza exacta: como $\sum_i w_i(t)=\sum_iw_i(t{+}1)=1$,
se tiene $\sum_i\Delta w_i=0$, y entonces (mismo truco que en el Lema A, usando que la
media de $\Delta w$ es cero)
$$\sum_i\Delta w_i\,V_i(t)=R\cdot\mathrm{Cov}\big(\Delta w,\,V(t)\big).$$

Así que:
$$\Delta b = R\cdot\mathrm{Cov}\big(\Delta w_i,\,V_i(t)\big)\;+\;\sum_iw_i(t{+}1)\,\Delta V_i.$$

**Dónde se rompe la analogía, exactamente:** la ecuación de Price clásica tiene
$\mathrm{Cov}(w_i,z_i)$ — covarianza del *peso mismo* con el rasgo. Lo que aparece acá
es $\mathrm{Cov}(\Delta w_i,V_i(t))$ — covarianza del *cambio* de peso con el rasgo. Son
objetos distintos que coinciden sólo si se compara $b_{t+1}$ contra la línea base
$\bar V$ (Lema A, instante fijo) y no si se compara $b_{t+1}$ contra $b_t$ (esta
sección). La identidad de Abel de arriba es exacta — no hay error algebraico — pero
**no es una instancia literal de la fórmula de Price**, es una identidad hermana con la
misma forma cualitativa (selección + transmisión), obtenida por un argumento distinto
(sumación por partes, no la derivación de Price vía covarianza de aptitud absoluta).
Llamar a esto "la ecuación de Price" sin la salvedad sería sobreclamar.

Además, el término de "mutación" $\sum_iw_i(t{+}1)\Delta V_i$ es literalmente cero si
$\Delta V_i=0$ para todo $i$, es decir si $W_v$ y las regiones $e_i$ no cambian entre
$t$ y $t+1$. La Definición 1 fija $(p,\{e_i\},W_q,W_k,W_v,T)$ como una tupla — el juego
"rápido" de §3–§4 mueve $p$ (vía $p_{t+1}=p_t+\eta b_t$) pero dice explícitamente que
"las reglas $W$ están fijas" en ese régimen (§2.2, tras la Nota sobre $\lambda',\mu'$);
sólo el "juego lento" de §4.5 reescribe $W$. Entonces: a la escala de tiempo rápida
(persecución, §3–4, régimen de $\gamma(v)$), $V_i$ es constante porque $e_i,W_v$ no
cambian — el término de mutación de Price es idénticamente cero ahí, y todo el cambio
de $b$ viene del término de selección $R\cdot\mathrm{Cov}(\Delta w,V)$, que a su vez
viene enteramente de que $N=W_qp$ cambia con $p_t$. A la escala lenta (§4.5, reescritura
de $W$) el término de mutación puede ser no nulo, pero ese régimen no está desarrollado
en el paper al nivel de ecuación explícita — está fuera del alcance de la Definición 1
tal como está escrita hoy, no de una extensión trivial.

**Estado de A:** A.1 es un teorema exacto y verificado (tres líneas), no una metáfora.
A.2 es una identidad algebraica igualmente exacta (sumación de Abel) pero es
**estructuralmente análoga a Price, no una instancia de la misma fórmula** — la
covarianza que aparece es de $\Delta w$, no de $w$. Cualquier redacción futura debe
mantener esta distinción.

## Parte B — ¿Da esto $\gamma(v)$? Resultado condicional (revisión 2026-07-14)

La pregunta pedida: si $b_t=\sum_iw_i(t)V_i$ es la conducta al "tiempo" $t$ de la
persecución (§3–4), ¿la $\Delta\bar b$ de A.2 produce $\gamma(v)$ o $\mathcal L(v)$?

**Actualización: la reducción escalar no es libre — la fuerza la propia Definición 3.**
La brecha $s$ (Definición 3) sólo tiene sentido si $v,u$ son las proyecciones de las
conductas de ambos jugadores sobre la dirección de meta $g$ (el vector unitario de
$p_t$ hacia $p^\star$, ya implícito en "brecha" y "tasa de cierre"). Esto fija, sin
libertad de elección,
$$v_t:=\eta\langle b_t^P,g\rangle,\qquad u_t:=-\eta\langle b_t^E,g\rangle,$$
y con esa definición $\Delta s_t=u_t-v_t$ tiene la misma **forma** que $\dot s=u-v$ de
la Definición 3. ⚠ **Precisión (referí adversarial, 2026-07-14): esto es una
definición, no una derivación.** $v_t,u_t$ se *definen* así para que la igualdad
valga por construcción; no se ha escrito una ecuación de movimiento independiente
para $s_t$ (a partir de la geometría de $p_t$ y del movimiento de $E$) de la cual la
igualdad se siga como consecuencia. Es la proyección **más natural** dado que Definición
3 ya habla de "brecha" y "tasa de cierre" — y descarta las dos propuestas especulativas
de la versión anterior de esta sección ($\|b_t\|$, $\langle b_t,p^\star-p_t\rangle$,
que mezcla posición con conducta) — pero sigue siendo una elección motivada, no una
consecuencia forzada por un cálculo previo.

**Parte positiva, pero degenerada.** Una vez escalarizado así, la identidad de Abel de
A.2 se aplica literalmente sustituyendo $V_i\mapsto\langle V_i,g\rangle$ (la prueba de
`abel_identity` en `coq/theories/PriceAttention.v` es lineal en $V$, luego vale
coordenada a coordenada sin reprobar nada):
$$\Delta v_t=\bar R\cdot\mathrm{Cov}(\Delta w,\langle V(t),g\rangle)+\sum_iw_i(t{+}1)\langle\Delta V_i(t),g\rangle.$$
Esto **sí** es un desglose de Price genuino del progreso de $P$ hacia la meta: un
término de "selección" (realocación de atención hacia regiones alineadas con $g$) más
un término de "transmisión" (deriva de los propios valores). No es un teorema nuevo —
es una instancia directa del ya probado, sin admits adicionales.

**Lo que esto NO da: $\gamma$, en general.** $\gamma(v)=u'(v)$ exige que $u$ sea
función de $v$ **solo** — hipótesis $C^1$ ya señalada en el paper como "de régimen, no
universal" (Definición 3, nota). Tras escalarizar, $u_t,v_t$ son dos coordenadas del
**mismo** estado acoplado $(p_t,E_t)$ evolucionando conjuntamente; nada obliga a que
$u_t$ dependa sólo de $v_t$ y no de la componente de $(p_t,E_t)$ ortogonal a $g$.

**Obstrucción propuesta (⚠ motivada por analogía, no derivada — referí adversarial,
2026-07-14): $\gamma(v)$ bien definida tras la escalarización requeriría, plausiblemente,
que $g$ fuese dirección propia del Jacobiano acoplado $J$ de la Proposición 4**
($Jg=\zeta g$). La motivación es el contraejemplo que la Proposición 4(iii) ya exhibe
($J=\mathrm{diag}(2,1)$, $\delta_0=(0,1)$): para un acoplamiento lineal genérico, las
proyecciones sobre direcciones no invariantes no cierran en una recursión escalar
autocontenida. Pero esto no se ha escrito como un "si y sólo si" general — falta
plantear la recursión proyectada explícitamente y mostrar que el cierre falla fuera de
las direcciones propias, no sólo apelar al caso particular de 4(iii). Tratar como
hipótesis de trabajo, condición de codimensión $\ge1$ plausible — la misma familia de
advertencia que "autovector, caso raro" en NUCLEO.md §5 para $Ep=\lambda p$ — no como
teorema.

**Proposición 8 (caso LQ) no sirve de banco de pruebas.** El caso LQ **reemplaza**
deliberadamente la maquinaria de atención de la Definición 1 por mapas afines
escalares directos (el propio paper: "no la instancia softmax, que no es cerrada");
$x_P,x_E$ son escalares por construcción, nunca conductas vectoriales que necesiten
proyección — el problema que el puente intenta resolver no se presenta ahí. En LQ,
$\gamma$ es simplemente $c_0$ (Prop. 3(iv)), sin descomposición de covarianza
involucrada en absoluto.

**Estado de B (revisado tras referí adversarial, 2026-07-14): mejor que "conjetura
vaga", todavía no "resultado condicional" en sentido estricto.** Lo sólido: el
desglose de Price sobre la proyección $v_t=\eta\langle b_t^P,g\rangle$ es un teorema
(instancia directa de A.2/`abel_identity`, sin admits nuevos) — eso no cambió. Lo que
**no** está establecido, y quedó sobreclamado en una versión anterior de esta sección:
(i) que $g$ sea la proyección *forzada* por Definición 3 (es la más natural, no la
única definible sin más trabajo); (ii) que la condición "$g$ propio de $J$" sea un
si-y-sólo-si genuino (es, por ahora, una hipótesis motivada por un solo contraejemplo,
no una derivación general). El paso siguiente real, si se retoma: escribir la
recursión proyectada explícitamente y probar el cierre/no-cierre en función de $g$
frente a los autovectores de $J$. Ningún artículo conecta descomposición de covarianza
tipo Price con pendientes de curva de reacción / dinámica de mejor respuesta (búsqueda
verificada 2026-07-14; el precedente más cercano, Frank 2025, arXiv:2507.18549, conecta
Price con optimización por gradiente en general, no con curvas de reacción). Ver
`coq/theories/PriceAttention.v` (parte positiva, ya probada) y Proposición 4(iii) del
paper (motivación de la obstrucción, ya probada, no mecanizada en Coq todavía).

### B.1 Cerrado: Proposición 8 (caso LQ) no admite ningún puente de Price, por dos vías independientes — no incorporar al paper

Pregunta cerrada tras dos intentos (2026-07-14), para no reabrirla:

**Intento 1 — población = $(\theta_P,\theta_E)$.** Falla porque no hay estructura de
población/índice en la recursión lenta de Prop. 8 (`ḡ=J\theta`): $\theta_P,\theta_E$
son los parámetros propios de cada jugador, no miembros de una colección indexada
agregada por pesos. Forzar una "población" de dos automodos propios de $J$ produce una
identidad tautológica (los autovalores ya determinan la tasa de crecimiento; vestirlo
de notación de Price no añade contenido).

**Intento 2 — población = regiones/valencia de la Definición 1 (el mismo índice que sí
usa el Lema A).** También falla, por una razón estructural más fuerte y ya declarada
por el propio paper: cualquier instancia de $b=\sum_iw_iV_i$ es una combinación convexa
**acotada** de un conjunto fijo de valores — no puede depender del estado del oponente
con pendiente libre no acotada. La recursión de Prop. 8,
$x_P^{t+1}=a_0x_E^t+\theta_P$, es afín **no acotada** con $a_0$ libre (sujeto sólo a
$|a_0c_0|<1$); ni $T\to\infty$ (colapsa a una constante) ni $T\to0$ (escalón
discontinuo) producen ese mapa. El caso degenerado $R=1$ sí "embebe" la recursión
formalmente, pero anula el término de selección de Price por construcción (una sola
región, sin variación que seleccionar) — tautológico, igual que el intento 1. El propio
paper ya lo dice de sí mismo (línea ~708-709): Prop. 8 usa "el análogo LQ de $-\ln Z$,
**no la instancia softmax, que no es cerrada**" — es una construcción paralela
deliberada, no un límite de la Definición 1.

**Conclusión: negativo, por partida doble, con razón estructural distinta en cada
intento — no un mismo fallo repetido.** No mecanizar en Coq (no hay teorema no-trivial
que probar). No incorporar a `manuscript/paper.md`: el paper nunca reclamó lo
contrario, así que esto respondería una objeción que nadie planteó, e introduciría el
Lema A en la vecindad de la Proposición 8 sólo para descartarlo — diluye una sección
hoy autocontenida. Queda como memoria de proyecto, para no re-derivarlo una tercera vez.

## Parte C — Cultura como objeto simétrico $S^P$/$S^E$

### C.1 $S^E$ está genuinamente bien definido, por la simetría ya declarada

El paper ya dice, en §2.2: "Es un segundo jugador con la misma forma de la
Definición 1" — $E$ tiene su propia tupla $(E,\{p\text{-regiones}\},W_q^E,W_k^E,W_v^E,T^E)$
y produce $b^E=\sum_iw_i^EV_i^E$ (usado explícitamente en la actualización de
auto-destilación de $E$, §2.2). Esto ya está en el paper — no hace falta inventar
estructura nueva, sólo nombrarla. Por la Definición 2 aplicada al lado $E$ (que
"renombra" $b^E$, no introduce objetos), defino:
$$S^E:=\sum_iw_i^E \cdot Z^E\cdot V_i^E=\sum_i\exp(\alpha_i^E/T^E)V_i^E\in\mathbb R^{d},\qquad
S^E=N^E\cdot V^E\ \text{(eslogan, forma de Definición 2)},$$
con $N^E:=W_q^E\,E$ (la "necesidad" del entorno — qué busca en $p$) y
$C_i^E,V_i^E$ construidos con $W_k^E,W_v^E$ sobre las regiones del lado $P$. Esto **no
requiere una definición nueva** más allá de aplicar literalmente la simetría que la
Definición 1/§2.2 ya afirma. La única honestidad exigible aquí: el paper afirma la
simetría en prosa ("misma forma") pero nunca escribe la tupla de $E$ con el mismo
detalle notacional que la de $P$ — $S^E$ tal como lo escribo arriba es una
**instanciación directa**, no una extrapolación arriesgada, pero sí es la primera vez
que se escribe explícitamente en símbolos.

### C.2 $\Gamma$: tipo, no sólo fórmula

La tarea pide $\Gamma:=\mathrm{Cov}(S^P,S^E)$. Chequeo de tipos (obligatorio, punto
(ii) de la autorrevisión): $S^P,S^E\in\mathbb R^d$ son **vectores únicos** en un
instante fijo $t$ — no hay una "población" sobre la cual promediar todavía. Una
covarianza entre dos vectores fijos no está definida; hace falta un **ensamble**: una
familia de interacciones indexada por algo (tiempo $t=1,\dots,T$, o pares
persona–entorno en una población de campos). Tomo la lectura temporal (coherente con
cómo $b,b^E$ ya evolucionan en el tiempo en el paper) y defino, sobre una ventana de
interacciones $t=1,\dots,T$:
$$\Gamma:=\mathrm{Cov}_t(S^P_t,S^E_t)\in\mathbb R^{d\times d},\qquad
\Gamma_{jk}:=\frac1T\sum_t(S^P_{t,j}-\bar S^P_j)(S^E_{t,k}-\bar S^E_k).$$

Esto **sí está bien tipado**: es la matriz de covarianza cruzada estándar entre dos
series vectoriales de la misma dimensión $d$ — un objeto de $\mathbb R^{d\times d}$, no
un escalar. Si se quiere un resumen escalar (para comparar contra $\mu'\in[0,1]$, que
sí es un escalar), la elección natural es la traza normalizada,
$\hat\Gamma:=\mathrm{tr}(\Gamma)/d$, o el coeficiente de correlación tras normalizar por
las varianzas de cada lado — pero **cuál de las dos es "la" cultura** no está decidido
aquí; ambas son consistentes con la intuición ("cuánto correlacionan sistemáticamente
la subjetividad de $P$ y la de $E$"), y elegir una es una decisión de modelado abierta,
no un teorema.

### C.3 Conexión con $\mu'$: propuesta, no identificación

`cuadro-comparativo-teorias.md` §4 ya tiene cultura como $\mu'$ — la rigidez de
auto-destilación del **lado $E$** hacia su *teacher* $E'_t$ ("la cultura moldea la
subjetividad", fila Memética). $\mu'\in[0,1]$ es un escalar de diseño (parámetro de
arquitectura, no medido), mientras que $\hat\Gamma$ arriba es una cantidad
**medida/derivada** (una covarianza empírica sobre una ventana de interacciones). No
son el mismo tipo de objeto y no puede reclamarse una identidad $\mu'=\hat\Gamma$ o
similar sin trabajo adicional. Lo que sí puede proponerse, explícitamente como
propuesta y no como resultado: $\mu'$ podría leerse como una **apuesta a priori** sobre
cuánto va a valer $\hat\Gamma$ una vez medido — el diseñador fija $\mu'$ alto cuando
espera (o quiere imponer) alta correlación estructural $S^P\!\leftrightarrow\!S^E$, y
$\hat\Gamma$ sería la cantidad que, a posteriori, verificaría si esa apuesta se cumplió.
Esto conecta los dos objetos sin igualarlos, y es honesto sobre la dirección de la
conexión (diseño → predicción, no ecuación).

**Lo que sí es nuevo respecto al estado anterior:** antes de esta nota, la cultura era
puramente del lado $E$ ($\mu'$, sin análogo en $P$). C.1–C.2 dan un objeto ($\Gamma$)
que **por construcción** es simétrico en $P$ y $E$ — la primera vez que "cultura" tiene
una definición candidata que no privilegia un lado. Eso es lo sólido. Que $\Gamma$ sea
*la* noción correcta de cultura, o que se relacione con $\mu'$ de la forma propuesta en
C.3, es abierto.

**Estado de C:** C.1 (existencia de $S^E$) es una instanciación directa de simetría ya
declarada en el paper — sólido. C.2 ($\Gamma$ como covarianza cruzada, bien tipada) es
una definición correcta modulo la elección de ensamble (temporal vs. poblacional, no
zanjada) y la elección de resumen escalar (traza vs. correlación, no zanjada). C.3
(vínculo con $\mu'$) es una propuesta explícitamente no demostrada.

## Parte D — Disambiguación de la colisión $\gamma$

**El choque:** la Definición 4 del paper fija $\gamma(v):=u'(v)$ — la pendiente de la
curva de reacción del *otro jugador* frente al propio esfuerzo, un objeto **local, de
juego de dos jugadores, sin dinámica de recuperación/pérdida poblacional**. El dump de
memética (`sources/meme-levistein-complexity.md`, modelo SIR/Daley-Kendall) usa
$\gamma$ para la **tasa de decaimiento/recuperación** de un compartimento poblacional
($dR/dt=\gamma I$), con $R_0=\beta/\gamma$. No hay relación algebraica entre ambas: una
es una derivada de una curva de reacción en un punto de operación; la otra es una tasa
constante en un sistema de ecuaciones diferenciales poblacionales. Es exactamente el
mismo tipo de falso amigo que la tabla de concordancia de notación ya marca para
$\mathcal F$ (⚠ $\mathcal F\neq F$ ni $\Phi$) y para $\gamma=u'(v)$ mismo (⚠ ya
advierte contra la $\beta$ de Richardson y la de Wald — pero no contra la $\gamma$ de
SIR, que es la que aparece en el material nuevo de esta nota).

**Propuesta de símbolo distinto, sólo para material derivado de este archivo y de
`sources/meme-levistein-complexity.md`:** usar $\gamma_{\mathrm{SIR}}$ (o
$\gamma_{\mathrm{epi}}$) para la tasa de recuperación epidemiológica en cualquier
material de este proyecto, dejando $\gamma(v)=u'(v)$ intacto como está en la
Definición 4. Así, $R_0=\beta/\gamma_{\mathrm{SIR}}$, sin tocar $\gamma(v)$.

**Esto no es una edición de `paper.md`.** Si alguna vez se incorpora material de las
Partes A–C a `manuscript/paper.md`, la fila de $\gamma=u'(v)$ en la tabla de
concordancia de notación (~línea 1165) debe extenderse con una entrada ⚠ adicional:
"$\gamma$ de SIR/epidemiología (tasa de recuperación, $R_0=\beta/\gamma$) — no
$\gamma(v)$ de la Definición 4; ver J.11 para el puente $R_0\leftrightarrow\rho(J)$, que
usa una $\gamma$ distinta de ambas". Ese es el momento del renombre real; acá sólo
queda señalado.

## Autorrevisión de fase 2 (el crítico interno más duro)

**(i) Álgebra de A/B verificada paso a paso, no sólo asertada.** El Lema A (A.1) se
demostró en tres líneas explícitas, verificables a mano. La identidad de Abel de A.2 es
igual de verificable (es la regla de suma por partes de sumas finitas, no un teorema
citado sin prueba) y el paso $\sum_i\Delta w_iV_i(t)=R\cdot\mathrm{Cov}(\Delta w,V(t))$
se justificó explícitamente usando $\sum\Delta w_i=0$. Ningún paso de A o B se dejó como
"se puede ver que...". Donde B no tiene resultado (la reducción escalar a $v_t$), se
marcó como no hecho en vez de rellenarse con una elección arbitraria presentada como
natural.

**(ii) Tipo de $\Gamma$ revisado y corregido.** El borrador inicial de esta nota
(interno, no escrito arriba) habría escrito $\Gamma:=\mathrm{Cov}(S^P,S^E)$ sin más,
tratando $S^P,S^E$ como si fueran variables aleatorias escalares ya dadas — eso no
tipa, porque $S^P,S^E\in\mathbb R^d$ son vectores fijos en un instante. La versión
final (C.2) corrige esto: exige un ensamble explícito (ventana temporal) y da $\Gamma$
como matriz $d\times d$, con un resumen escalar opcional y explícitamente no decidido
entre traza y correlación. Esto es la corrección real que pedía el punto (ii) de la
tarea, no un matiz cosmético.

**(iii) Colisiones de notación nuevas, buscadas activamente.** Símbolos introducidos en
esta nota: $\bar V$ (media no ponderada de valores), $\mathrm{Cov}(\cdot,\cdot)$ con
convención de Price (promedio no ponderado sobre $R$ individuos), $\Delta w,\Delta V$,
$S^E$, $\Gamma$, $\hat\Gamma$, $\gamma_{\mathrm{SIR}}$. Revisé cada uno contra
`paper.md` (grep de $\Gamma$, $S^E$, $\bar V$: sin resultados previos) y contra la tabla
de concordancia — no hay colisión. Un riesgo real que sí encontré y corrijo aquí:
$\mathrm{Cov}$ en esta nota usa la convención de Price (promedio simple sobre $R$
individuos, no ponderado por $w_i$) — si en el futuro se usa $\mathrm{Cov}$ ponderada
por $w_i$ en otro lugar del corpus (p. ej. una covarianza bajo la medida de atención
misma, no bajo la medida uniforme sobre regiones), sería una tercera colisión de
notación silenciosa. Dejo esto marcado explícitamente: **toda ocurrencia de
$\mathrm{Cov}$ en este archivo es no ponderada (promedio uniforme sobre índices), no
la medida softmax.**

---

**Estado — sólido:**
- Lema A (§A.1): identidad exacta $b=\bar V+R\cdot\mathrm{Cov}(w,V)$, la ecuación de
  Price aplicada literalmente (no metafóricamente) a la atención en un instante fijo.
  Verificada línea por línea.
- §A.2: identidad de Abel $\Delta b=R\cdot\mathrm{Cov}(\Delta w,V(t))+\sum_iw_i(t{+}1)\Delta V_i$
  — exacta, pero **estructuralmente análoga** a Price, no una instancia literal (la
  covarianza es de $\Delta w$, no de $w$).
- §C.1: $S^E$ existe y está bien definido por instanciación directa de la simetría que
  §2.2 del paper ya declara — no es una extensión, es hacer explícito lo implícito.
- §D: la colisión $\gamma(v)$ vs. $\gamma_{\mathrm{SIR}}$ es real y se propone símbolo
  distinto; no se toca `paper.md`.

**Estado — abierto / no demostrado (actualizado 2026-07-14, referí adversarial x2):**
- §B: la reducción $v_t:=\eta\langle b_t^P,g\rangle$ ya no es arbitraria — es la
  proyección natural forzada por cómo Definición 3 usa "brecha"/"tasa de cierre" — y
  sobre ella el desglose de Price es un teorema (instancia de A.2). Pero si $\Delta b$
  produce $\gamma(v)$ de la Definición 4 sigue **no establecido**: la condición
  propuesta ("$g$ propio de $J$") es una hipótesis motivada por un contraejemplo, no
  una derivación iff general. Mejor que conjetura vaga, todavía no resultado
  condicional en sentido estricto.
- §B.1 (nuevo): la pregunta "¿sirve Proposición 8 (LQ) de banco de pruebas del puente
  Price⟹γ?" está **cerrada, negativa, por dos vías independientes** — no reabrir sin
  una idea genuinamente nueva.
- §C.2: $\Gamma$ como covarianza cruzada está bien tipada, pero la elección de ensamble
  (temporal vs. poblacional) y de resumen escalar (traza vs. correlación normalizada)
  quedan sin decidir — son grados de libertad de modelado, no derivados de nada
  existente.
- §C.3: el vínculo propuesto entre $\mu'$ (parámetro de diseño) y $\hat\Gamma$ (cantidad
  medida) es una propuesta de interpretación, no una identidad ni una ecuación
  derivada.
- El término de "mutación" de A.2 ($\Delta V_i\neq0$) requiere no-estacionariedad del
  entorno a la escala rápida del juego de persecución — el paper dice explícitamente
  que $W$ está fijo en ese régimen (§2.2), así que ese término vive, si acaso, en el
  juego lento de §4.5, no desarrollado a este nivel en ningún lugar del corpus.

**No incorporado a `manuscript/paper.md`.** Si se decide incorporar, el Lema A (§A.1)
es la pieza más defendible para entrar primero — es un teorema completo y corto—; §B y
§C.3 necesitan desarrollo adicional antes de proponerse como texto de paper, y §D exige
tocar la tabla de concordancia de notación en el momento de la incorporación, no antes.
