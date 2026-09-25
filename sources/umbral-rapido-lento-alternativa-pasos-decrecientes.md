src: investigación original (búsqueda de literatura + adaptación)
title: Un ataque alternativo a la estabilidad rápida/los pasos decrecientes/la acotación casi segura — teorema local con pasos decrecientes, en vez del teorema global
o/: Claude Code (sesión 2026-08-06)

# ¿Hay un enunciado más débil pero demostrable, para la recursión softmax literal?

**Veredicto corto.** Sí, existe una ruta real en la literatura de aproximación
estocástica a dos escalas — no inventada aquí, activa hoy (el resultado más afín
tiene fecha 2026) — que reemplaza la exigencia de **estabilidad global** de la estabilidad rápida por
**estabilidad local + pasos decrecientes + una hipótesis de permanencia en la cuenca**.
Es progreso genuino: la hipótesis que hace falta demostrar deja de ser "existe un
único punto fijo global" (falso en el caso resuelto, Observación 5) y pasa a ser
"el punto fijo local certificado por la Observación 6 existe en $\theta_k$ y la
trayectoria entra y se queda en su cuenca" — estrictamente más débil, y **verificable
localmente con la maquinaria que el paper ya tiene** (la condición de signo
$\mathrm{Cov}_{w(p^*)}(V,C)<0$). Pero no cierra el problema: relocaliza la parte dura
(la permanencia en cuenca) en vez de eliminarla, y en el caso $R=2$, $V_+>V_-$ de la
Observación 5 el antecedente de la hipótesis local **falla exactamente igual que
antes** —no hay punto fijo localmente estable del que partir—, así que el enunciado
nuevo es vacuo ahí, tal como la estabilidad rápida lo era. Además tiene un costo narrativo: pasos
decrecientes matan la lectura "aprendizaje en línea, tasa constante" que motiva usar
atención como generador de conducta en tiempo real.

No encontré, en este pase, nada que **cierre** la estabilidad rápida para la recursión softmax
literal sin alguna de las dos relajaciones que K.2/K.3 ya declaran (núcleo o
cableado). El resultado de esta nota es una tercera opción **paralela**, del mismo
tipo que K.2/K.3: relaja la hipótesis de globalidad del Hecho 5, no el núcleo ni el
cableado — y por eso sí toca la Definición 1 literal, a cambio de tocar los pasos.

---

## 1. Lo que el Hecho 5, tal como está escrito, en realidad exige

Repaso exacto (no reinterpretado) de `manuscript/paper.md` §4.5.2, Hecho 5: importa
Borkar (1997; 2008, cap. 6) bajo las cuatro hipótesis del puente, donde la estabilidad rápida es la estabilidad
**global** asintótica del equilibrio rápido (única raíz, cuenca = todo el espacio) y
los pasos decrecientes exige pasos **decrecientes** $a_k,b_k\to0$ con $b_k/a_k\to0$. El paper ya es
honesto en que ninguna de las dos se cumple para la instancia motivadora: pasos
constantes por diseño (§4.5.11), y la estabilidad rápida abierta en general y **falsa** en el caso
resuelto (Observación 5, $R=2$, $V_+>V_-$). La pregunta de esta nota es si existe una
versión del teorema importado —no necesariamente el mismo Borkar 1997/2008— que pida
menos de la capa rápida a cambio de pedir más de los pasos.

## 2. Búsqueda: ¿existe una versión "local" de la reducción a dos escalas?

Sí. Es una línea activa, con instancias que van de 2002 a 2026.

### 2.1 El objeto correcto: *lock-in probability* en vez de estabilidad global

> Borkar, V. S. (2002). *On the Lock-in Probability of Stochastic Approximation*.
> Combinatorics, Probability and Computing, 11(1), 11–20.
> DOI: [10.1017/S0963548301004953](https://doi.org/10.1017/S0963548301004953).

Este es el paper que introduce el objeto que hace falta: en vez de "el iterado
converge casi seguramente al único equilibrio global", da una **cota inferior a la
probabilidad** de que, una vez que el iterado entra en la cuenca de atracción de un
equilibrio **localmente** estable, se quede ahí ("*lock-in*") y converja a él. La
estabilidad exigida es local —del equilibrio en cuestión—, no global del sistema.
Verificado: la página de Cambridge Core confirma autor único (Borkar), título,
volumen/año/DOI exactos.

### 2.2 La extensión a dos escalas con ruido controlado

> Karmakar, P., & Bhatnagar, S. (2017). *Two Time-Scale Stochastic Approximation
> with Controlled Markov Noise and Off-Policy Temporal-Difference Learning*.
> Mathematics of Operations Research, 43(1), 130–151.
> DOI: [10.1287/moor.2017.0855](https://doi.org/10.1287/moor.2017.0855). Preprint:
> arXiv:1503.09105.

Confirmado dos-escalas (título, DOI y venue verificados vía búsqueda cruzada
arXiv/INFORMS). Es el primer análisis asintótico de SA a dos escalas con ruido de
Markov "controlado" en ambas recursiones. No pude extraer del texto completo (el PDF
no se dejó parsear) la hipótesis exacta sobre la capa rápida; lo cito con esa
salvedad explícita —no verifiqué línea por línea si exige globalidad o admite
localidad—, y por eso el peso principal de esta nota recae en el paper de 2026
siguiente, que sí pude verificar hasta el nivel de la hipótesis textual.

### 2.3 El resultado más fuerte y más reciente: local por construcción

> Sarkar, D., & Aggarwal, V. (2026). *Nonlinear Two-Time-Scale Stochastic
> Approximation: A Sharp Phase Transition and How to Beat It*. arXiv:2606.14488.

Este es el hallazgo central de la búsqueda. Verificado por lectura directa del texto
completo (`arxiv.org/html/2606.14488v1`): las hipótesis estándar (Asunciones 2.1–2.3)
piden **contracción local** —$\|I-\alpha_kA\|\le1-\lambda\alpha_k$,
$\|I-\beta_kB\|\le1-b\beta_k$, con $A$ invertible— sobre la forma linealizada
alrededor de un punto fijo **ya asumido existente**, no una prueba de unicidad ni de
estabilidad global. El texto lo declara explícitamente: la Sección 4 ("*Localized
transfer to nonlinear TTSA*") dice que "el resultado es local en naturaleza: aplica
en horizontes temporales donde los iterados permanecen en una vecindad donde las
coordenadas de variedad rápida... son válidas", y la Proposición 4.3 exige "que los
iterados permanezcan en una vecindad acotada de $(\lambda(y^*),y^*)$". Los pasos son
**decrecientes**: $\beta_k=\Theta(k^{-1})$, $\alpha_k=\Theta(k^{-a})$, $a\in(1/2,1)$.

Esto es exactamente la estructura que el ítem 1 de la tarea preguntaba si existía: un
teorema de SA no lineal a dos escalas, de 2026, cuya hipótesis de estabilidad de la
capa rápida es **local** (una constante de contracción cerca de un punto fijo
asumido) en vez de **global** (unicidad + estabilidad asintótica en todo el espacio).
Y confirma, de paso, la honestidad que hace falta: el propio paper de 2026 declara
que su resultado "aplica en horizontes donde los iterados permanecen en la vecindad"
— es decir, la permanencia en cuenca **no sale gratis** ni siquiera en el estado del
arte 2026; sigue siendo una hipótesis, aunque una estrictamente más local y más
débil que la globalidad de la estabilidad rápida.

### 2.4 Una pieza complementaria para la acotación casi segura: criterio de estabilidad, no globalidad

> Lakshminarayanan, C., & Bhatnagar, S. (2017). *A stability criterion for two
> timescale stochastic approximation schemes*. Automatica, 79, 108–114.
> DOI: [10.1016/j.automatica.2016.12.014](https://doi.org/10.1016/j.automatica.2016.12.014).

Da las primeras condiciones suficientes para la **acotación casi segura** de los
iterados a dos escalas (el objeto de la acotación casi segura), extendiendo el método de Borkar y Meyn
(2000, *the ODE method*) —que analiza el comportamiento del campo "en el infinito"
(escalado), no en un punto—. No verifiqué el texto completo (bloqueado por
ScienceDirect), así que no puedo confirmar si su criterio se puede chequear
directamente contra el mapa de atención $b(p)$; queda identificada como la
herramienta correcta para la acotación casi segura, no como una verificación hecha. Nota honesta: esto
es identificar el instrumento, no aplicarlo — aplicarlo exigiría calcular el
comportamiento de $b$ en el infinito de $p$, lo que esta nota no hace.

### 2.5 Lo que no sirve, y por qué (con verificación)

- **Mokkadem & Pelletier (2006)**, *Convergence rate and averaging of nonlinear
  two-time-scale stochastic approximation algorithms*, Annals of Applied
  Probability 16(3), 1671–1702. DOI:
  [10.1214/105051606000000448](https://doi.org/10.1214/105051606000000448)
  (bibliografía y DOI confirmados vía Project Euclid). Da **tasas** (velocidad de
  convergencia, CLT) — no pude extraer del abstract si presupone convergencia a.s.
  ya establecida por otro teorema (lo típico en esta subliteratura) o si además
  relaja la hipótesis de estabilidad; no lo pude confirmar con el acceso disponible,
  así que lo cito solo como antecedente de tasas, no como fuente de la relajación
  buscada aquí.
- **Konda & Tsitsiklis (2004)**, *Convergence rate of linear two-time-scale
  stochastic approximation*, Annals of Applied Probability 14(2), 796–819. DOI:
  [10.1214/105051604000000116](https://doi.org/10.1214/105051604000000116)
  (confirmado). Estrictamente **lineal** — corresponde al régimen que K.2 ya cubre
  con teorema incondicional, no aporta nada nuevo para la capa rápida no lineal.
- **Kwon, Dotson, Chen & Xie (2024/2025)**, *Two-Timescale Linear Stochastic
  Approximation: Constant Stepsizes Go a Long Way*, AISTATS 2025, arXiv:2410.13067
  (confirmado vía fetch). Sí hay teoría madura de **pasos constantes** a dos
  escalas — pero, verificado en el texto, **solo para dinámica lineal**: converge a
  una distribución estacionaria con sesgo $O(\alpha)+O(\beta)$, no a un punto. Es la
  contraparte exacta, a pasos constantes, de lo que K.2 ya prueba a pasos
  constantes por otra vía (linealizar el núcleo). No se extiende a la capa rápida
  no lineal —softmax— **por esta vía importada**. *(Corrección 2026-08-08: la
  conclusión de que "la teoría de pasos constantes hoy solo alcanza al régimen que
  el paper ya relajó" ya no es cierta en general — `paper.md` Apéndice K.14 prueba
  un teorema de* tracking *a pasos constantes autónomo, sin importar Kwon et al. ni
  ninguna otra literatura de ruido, condicional sólo a la estabilidad rápida local y uniforme; ver
  `sources/umbral-rapido-lento-tracking-pasos-constantes.md`. Lo que esta sección sí
  sigue estableciendo, correctamente: la literatura de aproximación estocástica con
  ruido a pasos constantes específicamente no cubre la capa rápida no lineal —eso
  no cambió, sólo dejó de ser el único camino.)*
- **Attention by Synchronization in Coupled Oscillator Networks**, arXiv:2606.12059
  (2026): prueba punto fijo único y globalmente atractivo, pero para un mecanismo de
  atención **alternativo** (osciladores acoplados), no softmax real — mismo tipo de
  movimiento que K.2 (relajar el núcleo), no cierra la Definición 1 literal.
- Literatura de **dinámica de entrenamiento** de atención (p. ej. arXiv:2402.19442,
  *Training Dynamics of Multi-Head Softmax Attention for In-Context Learning*): trata
  la convergencia de los **pesos** bajo descenso de gradiente sobre una pérdida — un
  objeto matemático distinto del punto fijo $x^*(\theta)$ de la capa rápida a
  $\theta$ **fijo** que exige la estabilidad rápida aquí. No transfiere; forzarlo sería el error que
  la consigna pidió evitar explícitamente.

## 3. El teorema local propuesto, con su cadena lógica completa

Notación del paper: $F$ el mapa acoplado (Definición 6), $h(x,\theta):=F(x;\theta)-x$
el campo rápido, $x^*(\theta)$ un punto fijo (no necesariamente único),
$J(\theta)$ el Jacobiano del juego (Lema 1(ii)), $\bar g(\theta)=g(x^*(\theta),\theta)$.

> **la estabilidad rápida local — estabilidad local de la capa rápida, en vez de global.** Existe
> $\Theta_0\subseteq\Theta$ abierto tal que para cada $\theta\in\Theta_0$ el campo
> rápido tiene **algún** equilibrio $x^*(\theta)$ con
> $\rho\big(D_xF(x^*(\theta);\theta)\big)<1$ — la certificación exacta la da la
> Proposición 3(i) en el caso general y, en la instancia de atención, la
> Observación 6: $\mathrm{Cov}_{w(x^*(\theta))}(V,C)<0$ para $\eta$ bajo el umbral
> explícito que ahí se da. No se exige unicidad global ni que la cuenca de
> $x^*(\theta)$ sea todo el espacio.

> ****Pasos decrecientes acoplados**.** $\eta_k,\eta_{s,k}\to0$, con
> $\sum\eta_k=\sum\eta_{s,k}=\infty$, $\sum(\eta_k^2+\eta_{s,k}^2)<\infty$ y
> $\eta_{s,k}/\eta_k\to0$ — literalmente los pasos decrecientes del Hecho 5, en vez de los pasos
> constantes $(\eta,\eta_s)$ de la Definición 1.

> **(H-cuenca) permanencia en cuenca, con dos lecturas.** O bien **(a)** hipótesis
> de pie: $x_k\in\mathcal{B}(x^*(\theta_k))$ (la cuenca local) para todo $k\ge k_0$
> a partir de algún $k_0$ finito —análoga a la Proposición 4.3 de Sarkar y
> Aggarwal (2026)—; o bien **(b)** conclusión probabilística vía *lock-in*: si
> $x_{k_0}\in\mathcal{B}(x^*(\theta_{k_0}))$ para algún $k_0$ finito, entonces
> $\mathbb{P}\big(x_k\in\mathcal{B}(x^*(\theta_k))\ \forall k\ge k_0\big)\ge1-\delta(k_0)$
> con $\delta(k_0)\to0$ cuando $k_0\to\infty$ y los pasos decrecen lo bastante rápido
> (Borkar, 2002; extendido a ruido de Markov iterado-dependiente por Karmakar y
> Bhatnagar).

> **Teorema 1' (estabilidad local del juego lento, cuenca-restringida).** Bajo
> la estabilidad rápida local, la Lipschitz global de los campos [Lipschitz local, que $F\in C^\infty$ ya da en compactos —el paper
> lo señala en §4.5.10—], los pasos decrecientes acoplados y (H-cuenca)(a) [o, en su lectura probabilística,
> (H-cuenca)(b) con probabilidad $\ge1-\delta(k_0)$]: casi seguramente sobre el
> evento de permanencia en cuenca, $\|x_k-x^*(\theta_k)\|\to0$ y $\theta_k$
> converge a un conjunto invariante internamente encadenado-transitivo de
> $\dot\theta=-\bar g(\theta)$; si además $\theta^*$ estacionario en ese conjunto es
> positivo-estable en el sentido del Teorema 1(i), $\theta^*$ es localmente
> exponencialmente estable para esa EDO.
> *(Cadena de importación: Proposición 3(i) u Observación 6 dan la estabilidad rápida local
> localmente; Sarkar y Aggarwal (2026, Asunciones 2.1–2.3 y Proposición 4.3) o
> Karmakar y Bhatnagar (2017) dan la reducción a la EDO bajo la estabilidad rápida local+los pasos decrecientes acoplados, en
> vez de Borkar 1997/2008 bajo la estabilidad rápida global; el Teorema 1 del paper, ya probado
> incondicionalmente para la EDO lenta, se aplica sin cambios al punto estacionario
> resultante. Ningún paso de esta cadena está verificado línea por línea contra el
> mapa $b(p)$ exacto del paper —no es una demostración completa, es el enunciado y
> la ruta de importación—.)*

## 4. Qué compra esto, honestamente, y qué no

**Lo que sí es progreso real.**
1. Reemplaza una hipótesis **no verificable localmente** (unicidad + estabilidad
   global de $x^*(\theta)$ en todo $\Theta_0$) por una **verificable localmente con
   herramienta que el paper ya tiene** (el signo de $\mathrm{Cov}_w(V,C)$,
   Observación 6) — es estrictamente más débil como hipótesis matemática.
2. La ruta de importación existe y es activa: no es una extrapolación optimista, es
   lo que la literatura de SA a dos escalas está haciendo hoy (2026) precisamente
   porque los problemas no lineales interesantes (actor-crítico, TD off-policy) casi
   nunca tienen capa rápida globalmente estable tampoco — la comunidad de RL enfrenta
   exactamente este obstáculo y la solución estándar es localizar, no forzar
   globalidad.
3. La lectura probabilística (H-cuenca)(b), vía *lock-in probability*, da algo que
   el paper hoy no tiene en ningún régimen: una cuantificación de **cuánta
   probabilidad** se pierde por no tener globalidad, en vez de una disyuntiva binaria
   "funciona / no sabemos".

**Lo que NO compra, dicho sin eufemismo.**
1. **No cierra la estabilidad rápida.** Relocaliza el problema: antes había que probar "existe un
   único $x^*(\theta)$, globalmente estable, para todo $\theta\in\Theta_0$"; ahora
   hay que probar "la trayectoria $x_k$ entra en la cuenca de **algún**
   $x^*(\theta_k)$ localmente estable y se queda ahí". Es una hipótesis más débil,
   no una hipótesis demostrada. El paper no prueba (H-cuenca) para el mapa de
   atención en esta nota, ni podría hacerlo sin trabajo nuevo — es exactamente el
   ítem 1(b) de §5 sin resolver, con mejor herramienta pero sin resolver.
2. **El contraejemplo de la Observación 5 sigue siendo un contraejemplo.** En el
   caso $R=2$, $V_+>V_-$ (la única instancia del paper resuelta en forma cerrada,
   Apéndice C), **no existe ningún** punto fijo localmente estable —el punto fijo
   repele para todo $\eta,T>0$—. Ahí la estabilidad rápida local falla en su antecedente exactamente
   como la estabilidad rápida fallaba: el Teorema 1' es **vacuamente cierto pero inútil**, igual que
   el Teorema 1 original. Ninguna relajación de globalidad arregla un caso donde no
   hay *ningún* candidato local. Esto es justo la instrucción del proyecto: no
   ofrecer un enunciado más débil que solo parezca progreso.
3. **Tiene un costo que el paper tendría que reconocer explícitamente.** Pasos
   decrecientes $(\eta_k,\eta_{s,k}\to0)$ contradicen la motivación de usar atención
   como generador de conducta **en línea**, a tasa constante, del §1/§2.1 —"la
   conducta real es la ecuación de atención"—. Un *schedule* que decae rompe esa
   lectura: el agente deja de responder con la misma intensidad después de muchos
   pasos, que es exactamente el tipo de comportamiento que Definición 1 con $\eta$
   constante evita a propósito. §4.5.11 y §5 ítem 1(a) ya anticipan este costo
   ("sin ralentizar el aprendizaje" es la vara que la propia prescripción del paper
   se pone) — esta nota confirma que evitarlo del todo no es gratis: la única teoría
   de pasos **constantes** a dos escalas verificada aquí (Kwon et al. 2024/2025) es
   estrictamente lineal, aunque desde 2026-08-08 esto ya no es la única vía: paper
   Apéndice K.14 cierra pasos constantes + capa rápida no lineal por una vía
   autónoma, sin importar Kwon et al. ni ninguna literatura de ruido — condicional
   a la estabilidad rápida local, no a que la capa rápida sea lineal.
4. La Lipschitz global de los campos y la acotación casi segura locales no fueron verificadas aquí para el mapa de atención exacto;
   solo se identificó la herramienta correcta para la acotación casi segura (Lakshminarayanan y
   Bhatnagar, 2017), sin aplicarla.

## 5. Comparación honesta con K.2/K.3

K.2 (núcleo lineal) y K.3 (cableado amortiguado) cierran las cuatro hipótesis del puente **como
teoremas**, sin hipótesis pendientes, a cambio de tocar el núcleo o el cableado. La
ruta de esta nota no toca ni núcleo ni cableado —preserva la Definición 1 literal—,
pero no llega a teorema incondicional: llega a un teorema **condicional a una
hipótesis de permanencia en cuenca no demostrada**, más el costo de pasos
decrecientes. No es una alternativa mejor a K.2/K.3; es una tercera opción con un
trade-off distinto —conserva el núcleo *softmax* y el cableado aditivo real, paga
en velocidad de aprendizaje y en una hipótesis residual (H-cuenca) que sigue
abierta—. Si el paper quisiera adoptarla, el lugar natural es junto a K.2/K.3 en el
Apéndice K, o como refinamiento del ítem 1(a) de §5 con la cita exacta a Sarkar y
Aggarwal (2026) como candidato de "teorema importado" a verificar en detalle contra
$D_xF(x^*(\theta);\theta)$ — trabajo no hecho aquí.

## 6. Referencias con identificador verificado

- Borkar, V. S. (2002). On the Lock-in Probability of Stochastic Approximation.
  *Combinatorics, Probability and Computing*, 11(1), 11–20.
  DOI: 10.1017/S0963548301004953.
- Karmakar, P., & Bhatnagar, S. (2017). Two Time-Scale Stochastic Approximation with
  Controlled Markov Noise and Off-Policy Temporal-Difference Learning. *Mathematics
  of Operations Research*, 43(1), 130–151. DOI: 10.1287/moor.2017.0855.
  arXiv:1503.09105.
- Sarkar, D., & Aggarwal, V. (2026). Nonlinear Two-Time-Scale Stochastic
  Approximation: A Sharp Phase Transition and How to Beat It. arXiv:2606.14488.
- Lakshminarayanan, C., & Bhatnagar, S. (2017). A stability criterion for two
  timescale stochastic approximation schemes. *Automatica*, 79, 108–114.
  DOI: 10.1016/j.automatica.2016.12.014.
- Mokkadem, A., & Pelletier, M. (2006). Convergence rate and averaging of nonlinear
  two-time-scale stochastic approximation algorithms. *Annals of Applied
  Probability*, 16(3), 1671–1702. DOI: 10.1214/105051606000000448. (Citado solo
  como antecedente de tasas; hipótesis exactas no verificadas más allá del abstract.)
- Konda, V. R., & Tsitsiklis, J. N. (2004). Convergence rate of linear two-time-scale
  stochastic approximation. *Annals of Applied Probability*, 14(2), 796–819.
  DOI: 10.1214/105051604000000116.
- Kwon, J., Dotson, L., Chen, Y., & Xie, Q. (2025). Two-Timescale Linear Stochastic
  Approximation: Constant Stepsizes Go a Long Way. *AISTATS 2025*. arXiv:2410.13067.
