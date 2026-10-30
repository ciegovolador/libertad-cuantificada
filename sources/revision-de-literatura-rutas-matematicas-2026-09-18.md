src: revisión de literatura (web, 2026-09-18) previa a cualquier demostración, sobre las
     dos únicas rutas del proyecto que sobreviven el test «¿queda algo si se borra el marco?»
title: Riesgo de redescubrimiento de las rutas A (umbral espectral) y B (funciones booleanas)
o/: Claude Code
status: primera pasada hecha; una lectura humana pendiente (Wang 2026) antes de decidir
verificación: PDFs descargados y leídos con pdftotext, no sólo resúmenes de búsqueda

# Qué ya existe, antes de demostrar nada

## 0. Por qué esta pasada

De los 62 resultados numerados del paper, sólo dos sobreviven el test de extracción —borrar
toda mención al marco y ver si queda una pregunta que le interese a alguien más—:

- **Ruta A**: el umbral de ruptura de simetría $T_c=\sigma_{\min}(C)$ de K.13, con la ley de
  amplitud $\|p-e\|^2/4\approx1-(T_c/T)^2$.
- **Ruta B**: el recíproco del Corolario 6 —qué funciones booleanas balanceadas sobreviven el
  redondeo de coeficientes—.

Antes de invertir en demostrarlas hay que saber si ya están hechas. Resultado: **las dos
tienen arte previo vivo**, y una recomendación mía del 2026-09-18 (probar el pitchfork por
coeficiente cúbico) **ya está publicada por otros**.

## 1. Ruta A — arte previo encontrado

### 1.1 El pitchfork en softmax ya está probado (mayo 2026)

**Wang? no: arXiv:2605.29121**, *A Minimal Bifurcation Model of Load Imbalance in a Softmax
Mixture-of-Experts Router*. Dos expertos compitiendo, softmax, reducción a una EDO escalar en
la diferencia de scores $y=r_1-r_2$. Prueban **pitchfork supercrítico por forma normal
cúbica**:

$$F_0(y)=\Big(\frac{a}{2T}-\gamma\Big)y-\frac{a}{24T^3}y^3+O(y^5),$$

coeficiente cúbico negativo ⇒ supercrítico. Umbral $a=2\gamma T$ (y $a=N\gamma T$ para $N$
expertos, vía el autovalor del «modo de contraste» $\lambda_{\text{contr}}=a/(NT)-\gamma$).
Derivan además el conjunto de pliegues bajo ruptura de simetría (catástrofe de cúspide) y
multiestabilidad por realimentación positiva.

**Consecuencia directa para el proyecto:** «cerrar la técnica de variedad central +
coeficiente cúbico» **ya no es una contribución**; es un paso previo que otros publicaron hace
cuatro meses. Lo que este paper **no** hace: no deriva **ninguna ley de amplitud asintótica**
(lo dice explícitamente), y su umbral es una condición **escalar** sobre una ganancia $a$
contra un decaimiento $\gamma$ — **no hay matriz, no hay cantidad espectral**.

### 1.2 El umbral espectral para puntos fijos logit ya existe (mayo 2026)

**arXiv:2605.15651**, Tongxi Wang, *Sharp Spectral Thresholds for Logit Fixed Points*. Objeto:
la ecuación de autoconsistencia logit afín sobre el símplex,
$x=F_\beta(x):=\sigma\big(\beta(Wx+b)\big)$, $x\in\Delta$. Resultado: el umbral euclídeo
**libre de dimensión** y **agudo**

$$\beta\,\|\Pi W\Pi\|_{T\to T}<2,$$

que mejora por un factor 2 el certificado clásico (constante 1) y —cita textual— «identifies
where the model genuinely undergoes a phase transition». Se sitúa explícitamente en las
literaturas de respuesta cuantal (McKelvey–Palfrey), modelos de interacción social
(Brock–Durlauf), Gibbs/campo medio (Dobrushin, Georgii) y dinámicas logit
(Hofbauer–Sandholm, Mertikopoulos–Sandholm).

**Es el paper que más cerca está de matar la Ruta A.** Pero la cantidad es distinta y la
dirección también:

| | Wang 2026 | K.13 de este proyecto |
|---|---|---|
| cantidad | $\|\Pi W\Pi\|$ — **norma de operador** (borde espectral **superior**) | $\sigma_{\min}(C)$ — **menor valor singular** (borde **inferior**) |
| qué certifica | **unicidad** y convergencia global (régimen pre-bifurcación) | **ruptura** del estado simétrico entre **dos** agentes |
| objeto | **una** distribución autoconsistente sobre el símplex | **dos** jugadores con *teachers* EMA, estado de cuatro componentes |
| amplitud | no | $\|p-e\|^2/4\approx1-(T_c/T)^2$, constante universal medida $1.95$–$2.15$ |

### 1.3 Lo que NO se encontró (negativos razonables, no concluyentes)

- Ninguna caracterización de un umbral de ruptura de simetría por el **menor** valor singular.
  Búsquedas dirigidas con «smallest singular value + critical temperature + symmetry breaking»
  y con «lower spectral edge + two populations + pitchfork exponent» no devuelven nada
  pertinente. El análogo clásico más cercano es el **criterio de Stoner**, que es de
  autovalor **máximo**, no mínimo.
- El Hopfield moderno **no** es el mismo objeto: arXiv:2311.18434 (Koulischer et al., taller
  NeurIPS 2023) estudia **una** red recuperando patrones equidistantes normalizados, y su
  $\beta_{\text{eff}}$ depende de «la distribución y el tamaño de los patrones almacenados»,
  no de una cantidad espectral de una matriz de repertorio. No es el caso de dos agentes
  rompiendo simetría entre sí.

### 1.4 Veredicto de la Ruta A

**No está muerta, pero el carril se angostó y hay que posicionarse contra dos papers de 2026.**
Lo que queda genuinamente abierto, por orden de fuerza:

1. **La ley de amplitud.** 2605.29121 dice explícitamente que no la deriva; Wang trabaja el
   régimen **pre**-bifurcación. Convertir $1.95$–$2.15$ en una constante exacta derivada de la
   forma normal es el carril más limpio que le queda al proyecto.
2. **El borde inferior.** Que el umbral sea $\sigma_{\min}$ y no una norma de operador es una
   afirmación distinta —gobierna la **ruptura**, no la **unicidad**— y no aparece en la
   literatura encontrada.
3. La estructura de dos jugadores con autodestilación (EMA), frente a una sola distribución
   autoconsistente.

### 1.5 Lectura completa de Wang 2026 — la Ruta A **no** se cierra, y la razón es fuerte

Leído el PDF entero (`pdftotext`, no el resumen automático). Sus resultados:

- **Teorema 2**: $q:=\tfrac\beta2\|W_{\text{tan}}\|_2<1$ ⟹ contracción, punto fijo único.
- **Teorema 3** ($W=W^\top$, $\kappa=\lambda_{\max}(W_{\text{tan}})$): si $\beta\kappa<2$, el
  potencial entrópico $\Phi_\beta$ es estrictamente cóncavo ⟹ único.
- **Teorema 5** (símplex producto, varias poblaciones):
  $\lambda_{\max}(B_\beta^{1/2}\Pi W\Pi B_\beta^{1/2})<2$ ⟹ único.
- **Proposición 6** (§3.4, «the two-action pitchfork»): con $W=\begin{pmatrix}0&-1\\-1&0\end{pmatrix}$,
  $\lambda_{\max}(W_{\text{tan}})=1$; único para $\beta\le2$, y **para todo $\beta>2$ aparecen
  exactamente dos puntos fijos no uniformes**.

Así que Wang **sí** tiene un umbral agudo de ruptura, multi-población, localizado por
$\lambda_{\max}$. Pero **la transición va en la dirección contraria a la de K.13**, y eso es lo
decisivo:

| | Wang 2026 (y Curie–Weiss, y Hopfield moderno) | K.13 de este proyecto |
|---|---|---|
| rompe simetría cuando | $\beta$ **grande** = $T$ **baja** (frío ordena/parte) | $T$ **alta** ($T>\sigma_{\min}(C)$) |
| borde espectral | $\lambda_{\max}$ (**superior**) | $\sigma_{\min}$ (**inferior**) |

Mecanizado y explícito en `coq/theories/SharedIdentityCriticalTemperature.v`: «shared identity
is a saddle ⟺ ∃v: $\sum_k\langle c_k,v\rangle^2<T^2|v|^2$ ⟺ $\sigma_{\min}(C)<T$ … **Hot
pairs (T > σ_min) differentiate**», con
`saddle_above_critical_temperature`, `stable_below_critical_temperature` y
`linearized_blowup_above_critical_temperature`.

**Por qué se invierte, que es el argumento que un árbitro va a pedir.** En Ising/Curie–Weiss y
en Wang la temperatura es **ruido añadido junto a** una interacción fija: subirla destruye el
orden. Acá $T$ es la temperatura del **softmax**, es decir vive **dentro** de la interacción:
subirla **diluye la fuerza que une a los dos agentes**, y el par se separa por la dirección más
débil del repertorio — que es precisamente $\sigma_{\min}$. El borde espectral que gobierna
cambia de extremo porque el rol de la temperatura cambia de lado.

**Veredicto:** la Ruta A **sobrevive**, con un carril más claro que antes: no es «otro umbral
espectral más» sino una **transición invertida**, con la cantidad que le corresponde. Y sigue
en pie que ninguno de los dos papers de 2026 deriva la **ley de amplitud**.

## 2. Ruta B — riesgo alto, y una prescripción que puede no ser un problema abierto

### 2.1 «Nivel de Fourier promedio = influencia total» es una identidad de libro

§5 ítem 11(b) prescribe «decidir si el invariante numérico que separa las dos familias —el
nivel de Fourier promedio— es la influencia total de la regla». En O'Donnell, *Analysis of
Boolean Functions*, la influencia total es

$$I[f]=\sum_{i=1}^n\sum_{S\ni i}\hat f(S)^2=\sum_{S\subseteq[n]}|S|\,\hat f(S)^2,$$

es decir, **exactamente** el nivel promedio de peso de Fourier bajo la muestra espectral. Si
«nivel de Fourier promedio» significa eso, la prescripción **no es una pregunta abierta**: es
la definición. Si significa otra cosa (p. ej. la media no ponderada de $|S|$ sobre los
coeficientes no nulos), hay que decirlo, porque hoy el texto sugiere lo primero.

**CERRADO el 2026-09-18, por enumeración.** Sí es la influencia total, y no por coincidencia:
el espectro de una booleana a valores $\pm1$ es una distribución de probabilidad (Parseval),
así que el nivel medio bajo ella es $I[f]=\sum_S|S|\hat f(S)^2$ — la definición. Verificado
contra los propios conteos del paper enumerando las **70** funciones balanceadas de $n=3$
(`tests/test_fourier_level_is_total_influence.py`):

| influencia total | cuántas | qué son |
|---|---|---|
| 1.0 | 6 | dictadores $\pm x_i$ |
| **1.5** | **32** | la familia que **sobrevive** del paper (Maj3 está acá: $I=1.5$ exacto) |
| 2.0 | 30 | de las cuales **6 son lineales** ($\pm(x_i\oplus x_j)$) … |
| 3.0 | 2 | $\pm$ paridad |

…dejando $30-6=$ **24 no lineales**, que es exactamente la cifra que imprime L.4. Los dos
conteos del paper (32 y 24) quedan explicados, incluida la asimetría de calificadores entre
ellos.

**Caveat que apareció al construir la guarda, y que importa para la prescripción de $n=9$:** la
lectura alternativa —media **no ponderada** de $|S|$ sobre el soporte— da en $n=3$ el **mismo
censo**, así que los conteos **no arbitran** entre las dos lecturas; lo que arbitra es Parseval.
Se espera que diverjan a $n$ mayor, que es justo donde §5 ítem 11(b) quiere la comprobación.

**Lo que esto cambia:** la conjetura pasa a enunciarse en vocabulario estándar —*sobrevive syss
la influencia total está por debajo de 2*— lo que la conecta con la teoría de funciones
booleanas de influencia total baja (Friedgut, Kindler–Safra, Bourgain: influencia baja ⟹ cerca
de una junta). Bueno para enunciarla; malo para la novedad. Prosa de §5 ítem 11(b) corregida.

### 2.2 El redondeo de umbrales es literatura clásica desarrollada

La pregunta extraída —qué funciones booleanas sobreviven el redondeo de sus coeficientes—
cae dentro de la teoría de **funciones de umbral lineales**, que está muy trabajada:

- **parámetros de Chow** (1961): una LTF queda determinada por sus coeficientes de Fourier de
  grado $\le1$; y las PTF de grado $d$ son *robustamente* identificables desde sus parámetros
  de Chow de grado $d$;
- **Servedio**, *Every Linear Threshold Function Has a Low-Weight Approximator* — la
  construcción es precisamente **redondear los pesos a una granularidad elegida** acotando el
  error;
- **Babai et al.**, *Weights of Exact Threshold Functions*; **Gotsman–Linial**, *Spectral
  properties of threshold functions*.

**Veredicto provisional de la Ruta B (2026-09-18):** riesgo de redescubrimiento **alto**. Hay
que enunciar el recíproco del Corolario 6 en el vocabulario de esa literatura y comprobar que
no es un corolario de lo ya conocido, **antes** de intentar demostrarlo.

### 2.3 Pasada de posicionamiento — hecha (2026-09-19): la Ruta B NO está cerrada

La pregunta que decidía todo: ¿«sobrevive al redondeo» es, en secreto, «es una función de
umbral lineal»? Si lo fuera, Chow (1961), Winder y la maquinaria de aproximación de bajo peso
de Servedio ya serían dueños del problema.

**No lo es**, y se resuelve por enumeración exacta —separabilidad decidida por factibilidad de
un LP, no por búsqueda sobre una grilla de pesos— sobre las 70 balanceadas de $n=3$
(`analysis/boolean_ltf_census.py`):

| $I[f]$ | ¿de umbral? | cuántas |
|---|---|---|
| 1.0 | sí | 6 |
| **1.5** | **no** | **24** |
| **1.5** | **sí** | **8** |
| 2.0 | no | 30 |
| 3.0 | no | 2 |

De las **32** que sobreviven, sólo **8** son funciones de umbral; las otras **24 no lo son**. Y
ninguna de las 30 de $I=2.0$ lo es. O sea que las dos propiedades **no se alinean en absoluto**:
el invariante no es separabilidad lineal con otro sombrero, y la literatura de lógica de umbral
no enmarca esta pregunta.

**Lo que sí la roza, y en qué régimen.** El marco clásico pertinente es
**Friedgut / Kindler–Safra**: influencia total baja ⟹ **cerca de** una junta, con
$k=2^{O(I/\varepsilon)}$. Dos desajustes que conviene decir antes de invocarla:

- es **aproximada** («cerca de una junta»), y la conjetura del Corolario 6 es de preservación
  **exacta**;
- es **asintótica** en $n$, y los números del paper son $n=3$, donde «junta» es vacuo.

**Veredicto de la pasada — RETRACTADO el 2026-09-19.** Decía: *«la Ruta B no está cerrada por
arte previo»*. Es **falso**. La cierra **Weinberger y Shayevitz, arXiv:1801.04103**
(*Self-Predicting Boolean Functions*, ITA/ISIT 2018, v3 2019), que esta pasada no encontró
porque buscó en lógica de umbrales y teoría de umbrales agudos —Chow, Winder, Servedio,
Gotsman–Linial, Friedgut, Kindler–Safra— y el objeto vivía en **teoría de la información**,
bajo el nombre *self-predictability*. La lección de proceso: el nombre de un objeto depende
del campo que lo estudió primero, y una búsqueda por técnica no lo encuentra.

Bajo la identificación $\rho=\tanh(1/(nT))$ de la Proposición 21(i), «sobrevive a toda
temperatura» **es** *uniformly self-predicting* (USP). De ahí: la Proposición 21(ii) es su
Proposición 3.4; la 21(iii) su resultado sobre balanceadas o constantes; el Corolario 6 sale
de su Proposición 3.9. Su **Problema 8.1** es la conjetura de §5 ítem 11(b), en letra
impresa. Y **refuta** dos afirmaciones del proyecto: su Ejemplo 3.3 (LTF balanceada en
$n=11$, monótona, irreducible, que falla en $\rho\approx0{,}4$) mata «irreducible ⟹
sobrevive»; su Teorema 3.5 («Majority is USP») mata «sobrevive syss influencia total $<2$»,
porque $I[\mathrm{Maj}_7]=2{,}1875$.

**Lo que queda en pie y es lo único nuevo**: el puente de la Proposición 21(i) —atención a
temperatura $T$ sobre claves de cubo **es** el operador de ruido $T_\rho$—, que W&S no
tienen. Usado en la dirección contraria a la del proyecto, importa el instrumental de
funciones booleanas (hipercontractividad, KKL, Friedgut) a la pregunta de qué puede
implementar una cabeza de atención. Ése es el carril de la Ruta B, no la conjetura.

## 3. Qué cambia esto de la recomendación del 2026-09-18

- **«Probar el pitchfork» deja de ser el blanco.** Ya está hecho (2605.29121). Pasa a ser
  prerrequisito.
- **El nuevo blanco de la Ruta A es la ley de amplitud**, que es justo lo que los dos papers
  de 2026 no tocan, y que el proyecto ya tiene medida en 36 instancias.
- **Ruta B: la mitad identificable del ítem 11(b) está cerrada** (§2.1) y la conjetura queda
  enunciada como «sobrevive syss influencia total < 2». Sigue necesitando la pasada de
  posicionamiento (Chow/Servedio/Gotsman–Linial, y ahora también Friedgut/Kindler–Safra) antes
  que una pasada de demostración.
- **Ruta A: el carril es la inversión, no sólo la amplitud** (§1.5). «Umbral espectral en un
  sistema softmax» está tomado; «la transición va al revés y por eso la gobierna el borde
  **inferior**» no lo está.
- Y se confirma el orden que se había propuesto: **la revisión de literatura antes de
  demostrar** era la decisión correcta; costó una sesión y evitó un mes.

## 4. Fuentes

- arXiv:2605.29121 — *A Minimal Bifurcation Model of Load Imbalance in a Softmax
  Mixture-of-Experts Router* (pitchfork supercrítico por forma normal cúbica; sin ley de
  amplitud; umbral escalar).
- arXiv:2605.15651 — Tongxi Wang, *Sharp Spectral Thresholds for Logit Fixed Points* (umbral
  agudo $\beta\|\Pi W\Pi\|<2$ para unicidad/convergencia global; borde superior).
- arXiv:2311.18434 — Koulischer et al., *Exploring the Temperature-Dependent Phase Transition
  in Modern Hopfield Networks* (una red, patrones equidistantes; $\beta_{\text{eff}}$ no
  espectral).
- R. O'Donnell, *Analysis of Boolean Functions* (influencia total = nivel de Fourier promedio).
- R. Servedio, *Every Linear Threshold Function Has a Low-Weight Approximator*; C.-K. Chow
  (1961), parámetros de Chow; Babai et al., *Weights of Exact Threshold Functions*;
  Gotsman–Linial, *Spectral properties of threshold functions*.
