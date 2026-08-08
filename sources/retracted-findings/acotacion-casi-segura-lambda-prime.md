# (H4) deja de ser conjetura cuando λ'>0 — la auto-destilación como mecanismo de acotación

**Origen**: usuario cita el aviso de §4.5.10 ("(H1)–(H4) como conjeturas de trabajo, no
como hechos establecidos" para softmax) y pregunta cómo construir el puente y dejar de
usar conjeturas.

**Estatus (actualizado tras chequeo adversarial independiente, 2026-07-18)**: el chequeo
adversarial se hizo y encontró **brechas reales, no cosméticas**, en la parte más ambiciosa
del argumento (§"Tercer hallazgo" y §"Cuarto hallazgo" — el cierre de (H1)/(H2)/(H4)-θ vía
LayerNorm + normalización espectral + $T$ grande). Ver **"Chequeo adversarial"** al final
de este archivo para el reporte completo y sin editar. Resumen: lo que sobrevive intacto es
sólo el primer hallazgo (auto-destilación $\lambda'$ NO cierra (H4) — confirmado sólido);
todo lo que sigue de LayerNorm en adelante son **bocetos de plausibilidad con pasos sin
cerrar**, no teoremas — las etiquetas "Teorema"/"se vuelven teoremas" en las secciones de
abajo están **retiradas** por esta actualización; se dejan tachadas en vez de borradas para
que quede el rastro de qué se afirmó de más y por qué. Nada de esto se aplica a
`paper.md` ni se formaliza en Coq como estaba, por las razones del chequeo adversarial.

## El hallazgo

La tabla de §4.5.10 (línea 976) analiza (H4) sobre la recursión **degenerada**
$$p_{t+1} = p_t + \eta\, b_t,$$
y concluye "Abierta" porque la acumulación residual puede derivar sin cota si $\eta$ no
decae. Pero esa no es la recursión que el modelo define: §2.2 (línea 204) ya declara
$$p_{t+1} = (1-\lambda')\,p_t + \lambda'\,p'_t + \eta\, b^P_t(p_t,E_t), \qquad \lambda' \in [0,1] \text{ (parámetro de diseño)}.$$
La tabla de (H4) está, sin decirlo, evaluando el caso especial $\lambda'=0$ (identidad
desactivada) — no el modelo general que el propio paper ya define dos secciones antes.

## La derivación (para λ' > 0)

**Ingredientes ya establecidos en el paper, sin hipótesis nuevas**:
- $b_t$ acotada: $\|b_t\| \le B$, porque es un promedio convexo de valores $V$ (línea 976
  lo dice explícitamente — el propio paper ya declara esta pieza).
- $p'_t$ es el *teacher* EMA. El paper nombra el mecanismo (línea 202-203, "copia lenta de
  sí mismo... media móvil exponencial") pero no escribe su recursión. La definición
  estándar en la literatura de auto-destilación (BYOL, Grill et al. 2020; DINO, Caron et
  al. 2021) es
  $$p'_{t+1} = (1-\tau)\,p'_t + \tau\, p_t, \qquad \tau \in (0,1].$$
  Esto no es una hipótesis nueva del lector — es lo que "teacher EMA" significa en toda la
  literatura que el paper ya cita para justificar el término.

**Inducción conjunta.** Sea $R_t := \max(\|p_t\|, \|p'_t\|)$. De las dos recursiones,
$$\|p_{t+1}\| \le (1-\lambda')R_t + \lambda' R_t + \eta B = R_t + \eta B,$$
$$\|p'_{t+1}\| \le (1-\tau)R_t + \tau R_t = R_t,$$
así que $R_{t+1} \le R_t + \eta B$ — lineal en $t$, **no exponencial**, y crucialmente:
esto es exactamente la misma cota que la recursión degenerada ya tenía. La contracción de
$\lambda'$ por sí sola **no mejora la cota asintótica en $t$** frente a pasos constantes
$\eta$: con $\eta$ constante, $R_t = O(t)$ de todas formas, acotado en cualquier horizonte
finito pero no uniformemente en $t\to\infty$.

## Por qué esto refuta, no confirma, la esperanza inicial

La hipótesis de trabajo (antes de esta derivación) era que $(1-\lambda')$ funciona como
un factor de contracción tipo $\|p_{t+1}\| \le (1-\lambda')\|p_t\| + \text{(acotado)}$,
lo cual SÍ daría acotación uniforme en $t$ vía la cota geométrica estándar. Pero esa
lectura es **incorrecta**: el término $\lambda' p'_t$ no es una constante acotada
independiente de $p_t$ — es $p'_t$, que **a su vez seguía a $p_t$** por EMA. La
contracción $(1-\lambda')$ tira de $p_t$ hacia $p'_t$, pero $p'_t$ tira de vuelta hacia
$p_t$: es una pareja de espejos, no una pared fija. El resultado neto (verificado arriba)
es que el par $(p_t, p'_t)$ se mueve **juntos** en la dirección de $b_t$, exactamente
como la recursión degenerada sin auto-destilación — $\lambda'$ cambia la *rigidez
relativa* entre alumno y maestro, no ancla a ninguno de los dos a una región acotada del
espacio.

**Conclusión honesta**: (H4) **no se cierra** por esta vía. La auto-destilación de §2.2
es un mecanismo de *acoplamiento entre alumno y maestro* (por qué $p$ no se aleja
arbitrariamente rápido de $p'$ en un paso), no un mecanismo de *acotación absoluta* (por
qué $\|p_t\|$ no crece sin cota con $t$). Son problemas distintos, y el paper ya lo sabía
sin saberlo: la Nota de la línea 211 ("$\lambda'$... fija cómo cada jugador *defiende* su
dirección contra el arrastre del otro") describe exactamente un mecanismo de
*acoplamiento*, no de *acotación* — la lectura correcta ya estaba ahí, sólo sin la
consecuencia explícita para (H4).

## Lo que sí cambia (honesto, no cosmético)

Aunque (H4) sigue abierta, esta derivación **sí** produce dos correcciones reales:

1. **Diagnóstico correcto**: la tabla de §4.5.10 debería decir que (H4) falla por la
   misma razón con o sin $\lambda'>0$ — la auto-destilación no es una vía de escape
   candidata, y decirlo explícitamente cierra una pregunta que de otro modo un lector
   futuro (o el propio autor) podría volver a plantear.
2. **Lo que SÍ acotaría (H4), correctamente identificado ahora**: lo que falta no es
   acoplamiento alumno-maestro sino un **ancla externa acotada** — p. ej. si $p'_t$ en
   vez de seguir a $p_t$ siguiera a un punto fijo externo $p^\dagger$ (norma, no
   identidad — el rol que el paper asigna a $\mu'$ del lado del entorno, línea 207, "la
   de la **norma** del entorno"), entonces sí habría contracción genuina hacia una región
   acotada. Esto es una **hipótesis adicional real** (un ancla normativa fija), no una
   consecuencia gratuita del modelo ya escrito — coherente con que (H4) siga declarada
   "Abierta" en §5, no resuelta.

## Siguiente paso si se quiere perseguir

Formalizar la inducción $R_{t+1}\le R_t+\eta B$ en Coq (trivial, ~20 líneas, mismo patrón
que `SigmoidSaturationBound.v`) — no para cerrar (H4), sino para que el propio paper cite
una prueba formal del **porqué no se cierra por esta vía**, en vez de dejarlo como
afirmación en prosa. Verificación adversarial independiente recomendada antes de tocar
`paper.md` — en particular, revisar si existe una lectura de $\lambda'$ que sí ancle
(distinta de la EMA simétrica asumida aquí) antes de declarar la vía cerrada.

## Veredicto parcial (superado abajo): auto-destilación no cierra (H4)

La pregunta era "¿cómo construimos el puente y dejamos de usar conjeturas?". Para la vía
$\lambda'$: **no hay puente** — la auto-destilación no es el ingrediente que faltaba,
aunque parecía serlo.

---

## Segundo hallazgo: LayerNorm sí cierra (H4) — y no es una hipótesis añadida, es lo que la
arquitectura real ya tiene

La búsqueda de un "ancla externa acotada" (la sección anterior, "lo que sí acotaría (H4)")
llevó a revisar qué le falta a la recursión $p_{t+1}=p_t+\eta b_t$ frente a un bloque
Transformer real. Respuesta: **normalización**. Todo bloque de atención de Vaswani et al.
(2017) —la arquitectura que motiva el marco entero, ya citada en el paper— aplica
**LayerNorm** (Ba, Kiros y Hinton, 2016, arXiv:1607.06450) inmediatamente después de la
conexión residual:
$$p_{t+1} = \mathrm{LN}\big(p_t + \eta\, b_t\big), \qquad
\mathrm{LN}(x) := \gamma_{\!L}\odot\frac{x-\mathrm{mean}(x)}{\sqrt{\mathrm{var}(x)+\varepsilon}} + \beta_{\!L},$$
con $\varepsilon>0$ fijo (regularización estándar de implementación, evita división por
cero) y $\gamma_{\!L},\beta_{\!L}$ parámetros aprendidos, fijos una vez entrenado el
modelo. Grep confirmado sobre `paper.md`: la palabra "normaliz-" aparece sólo para el
normalizador *softmax* ($Z$, la partición); la actualización de estado (línea 1449,
$p_{t+1}=p_t+\eta\,b_t$) **no incluye LayerNorm**. Es una omisión real de la
formalización frente a la arquitectura que dice modelar, no una elección neutral.

### La prueba (trivial, y por eso robusta)

Para cualquier $x\in\mathbb{R}^d$ con $\mathrm{var}(x)\neq -\varepsilon$ (siempre cierto,
$\mathrm{var}\ge0$), $\mathrm{LN}(x)$ está acotada por una constante que **no depende de
$x$**:
$$\|\mathrm{LN}(x)\| \;\le\; \|\gamma_{\!L}\|\sqrt{d} + \|\beta_{\!L}\| \;=:\; r,$$
porque $\|(x-\mathrm{mean}(x))/\sqrt{\mathrm{var}(x)+\varepsilon}\|$ tiene norma acotada
por $\sqrt{d}$ por construcción (es, salvo el $\varepsilon$, la normalización z-score:
media 0, varianza 1 por coordenada). Por lo tanto:
$$\|p_{t+1}\| = \|\mathrm{LN}(p_t+\eta b_t)\| \le r \quad \text{para todo } t\ge 0,$$
**sin importar $\eta$, sin necesidad de pasos decrecientes, sin condición sobre
$\lambda'$.** (H4) para la coordenada $p$ deja de ser conjetura: es un teorema de una
línea, condicional únicamente a que el modelo formalizado incluya el paso de
normalización que la arquitectura real siempre tiene.

### Qué más regala esto (H1, H2) — y qué no

- **(H4)**: cerrado como arriba. **Teorema**, no conjetura, para la instancia con
  LayerNorm.
- **(H2) Lipschitz global**: la tabla actual (línea 974) dice que la derivada de $F$
  "crece linealmente con $\|x\|$" por la estructura residual sin normalizar — ese
  argumento **desaparece** con LayerNorm, porque tras el primer paso la trayectoria vive
  en el conjunto acotado $\{\|x\|\le r\}$, y $F\in C^\infty$ en $\varepsilon$-LayerNorm
  (el $\varepsilon>0$ evita la única singularidad, en $\mathrm{var}=0$) es automáticamente
  Lipschitz en cualquier compacto — Lipschitz **global sobre la trayectoria**, que es lo
  que (H2) necesita para el Hecho 5, aunque no Lipschitz global en todo $\mathbb{R}^n$
  (tampoco hace falta: los iterados nunca salen del compacto tras el primer paso).
  Mejora real: de "Parcial" a "cierra para $t\ge1$, con el mismo mecanismo que cierra
  (H4)".
- **(H1) estabilidad global**: mejora parcial *en esta sección* — compacidad da
  existencia vía Brouwer, pero no unicidad ni estabilidad global por sí sola.
  **Superado abajo**: cruzando contra `sources/gaps-demostrados.md` (el workbench que ya
  probó formalmente por qué (H1) falla), aparece la pieza que faltaba —acotar también
  $\Theta_0$, ya permitido por el propio enunciado de (H1)— y con eso (H1) se cierra como
  teorema condicional, no sólo existencia. Ver "Tercer hallazgo" más abajo.

### Honestidad sobre el precio de esta vía

Esto **no es gratis** en el mismo sentido que la Prioridad 0 (una cita faltante a algo ya
probado): es una **corrección de modelo**, no una cita. El paper tendría que decidir si
formaliza la recursión con LayerNorm explícito —lo cual es más fiel a la arquitectura real
que motiva el marco entero, así que es una mejora, no un parche— o si mantiene la
recursión simplificada y declara la omisión de LayerNorm como la causa identificada,
citada y precisa de por qué (H4)/(H2) quedan abiertas en la instancia formalizada, aunque
cerrarían en la instancia real.

## Siguiente paso si se quiere perseguir

1. Coq: formalizar la cota $\|\mathrm{LN}(x)\|\le r$ (trivial, misma familia que
   `SigmoidSaturationBound.v`) — cierre limpio, sin admits.
2. Adversarial check independiente: revisar si $\varepsilon$-regularización introduce
   algún supuesto oculto no declarado (p. ej. $\mathrm{var}(x)$ podría ser degenerada en
   $d=1$; verificar que $d\ge2$ o que el caso escalar no rompe la cota).
3. Decisión de aplicación (requiere autorización explícita del usuario, no incluida aquí):
   ¿se añade LayerNorm a la Definición 1/7 como parte del modelo, o se documenta como la
   causa raíz identificada de la brecha (H4)/(H2) sin cambiar la definición formal?

---

## Tercer hallazgo: cruce contra `sources/gaps-demostrados.md` — el workbench previo ya
demostró rigurosamente por qué (H1)/(H2)/(H4) fallan *sin condiciones adicionales*; el
LayerNorm de arriba da justo esas condiciones

Antes de dar esto por bueno, se cruzó contra el trabajo previo dedicado exactamente a
(H1)–(H4): `sources/gaps-demostrados.md` (workbench "FRESH_REVIEW_2026-07-14", con Coq
en `RedQueenIndependence.v`). Ese archivo no es una nota de pasada — es una demostración
rigurosa, con lemas, de por qué cada hipótesis falla. Hay que verificar que el hallazgo de
LayerNorm no lo contradiga, y en efecto no lo hace: lo completa con precisión.

### Lo que el workbench ya prueba (Lema 1, §1.2)

$$\Big\|\frac{\partial b^P}{\partial p}\Big\| \le \frac{1}{2T}\,\|W_q^P\|\cdot\max_i\|W_k^P e_i\|\cdot\max_i\|W_v^P e_i\|,$$

citando Gao y Pavel (2017, arXiv:1704.00805 — **verificado independientemente**: es
preprint de arXiv, no *IEEE TAC* como dice la cita actual del workbench; la cota
$\|\partial\,\mathrm{softmax}/\partial\alpha\|\le 1/2$ es el resultado *tight* conocido en
la literatura, con el factor extra $1/T$ por la regla de la cadena de $\alpha/T$ —
matemática correcta, **venue de la cita a corregir** si esto se promueve). El workbench
concluye correctamente: "no hay una hipótesis en la Definición 1 que acote esos
factores" — $\|W_q^P\|$, $\max_i\|W_k^P e_i\|$, $\max_i\|W_v^P e_i\|$ no tienen cota
porque (a) $\Theta$ es abierto y no acotado (Definición 7, línea 533) y (b) $e_i$ (filas
de $E$) tampoco están acotadas en la Definición 1.

**El LayerNorm de la sección anterior cierra exactamente la parte (b)**: si
$p_{t+1}=\mathrm{LN}(p_t+\eta b_t)$ y lo mismo para $E$, entonces $\|e_i\|\le r$ para
todo $i,t\ge1$ — el segundo y tercer factor de la cota del Lema 1 quedan acotados por
$\rho_\Theta\, r$ donde $\rho_\Theta:=\max(\|W_k\|,\|W_v\|)$.

**La parte (a) —$\Theta$ no acotado— requiere una segunda pieza, distinta de LayerNorm**:
restringir a un $\Theta_0$ **acotado**, $\|W_q\|,\|W_k\|,\|W_v\|\le\rho_\Theta$. Esto **no
es una hipótesis nueva ilegítima**: (H1) tal como está enunciada (línea 563) sólo exige
"existe $\Theta_0\subseteq\Theta$ abierto" — nunca exige $\Theta_0=\Theta$. Elegir
$\Theta_0$ acotado es una instancia legítima de la propia hipótesis, no un debilitamiento
encubierto.

### La cota resultante y por qué cierra (H1) localmente-uniforme, no sólo local

Con ambas piezas (LayerNorm + $\Theta_0$ acotado), la cota del Lema 1 se vuelve

$$\Big\|\frac{\partial b^P}{\partial p}\Big\| \;\le\; \frac{\rho_\Theta^3\, r^2}{2T},$$

una constante **uniforme** sobre todo el conjunto compacto (bola de LayerNorm) $\times$
$\Theta_0$ — no sólo en un punto, que es lo que la Proposición 4 (certificado local) ya
daba. Para $T$ suficientemente grande (temperatura alta, atención más suave), esta cota es
$<1$: **contracción uniforme**, no sólo local. Un mapa que contrae uniformemente sobre un
compacto que además envía a sí mismo (LayerNorm garantiza esto último) tiene, por el
teorema de punto fijo de Banach, un **único** punto fijo, globalmente atractor dentro de
ese compacto — exactamente (H1): unicidad + estabilidad global, condicional a
$T$ grande.

### Por qué esto no contradice el Lema 2 del workbench (multiplicidad, Yun et al. 2020)

El Lema 2 cita Yun et al. (2020) mostrando múltiples puntos fijos para $T$ **finita** (sin
especificar "pequeña", pero su construcción de contraejemplo usa softmax cerca de
saturación, régimen de $T$ chica). La condición derivada aquí —$T$ grande— es
**exactamente el régimen complementario** al que produce la multiplicidad de Yun et al.:
softmax cerca de saturación (T chica, casi *argmax*) es lo que permite múltiples cuencas
de atracción; softmax suave (T grande) es lo que da la contracción. No hay contradicción:
son dos resultados sobre regímenes de $T$ distintos y compatibles, no dos respuestas a la
misma pregunta.

### El límite real: (H2)/(H4) para $\theta_k$ mismo, no para $x_k$

Aquí está el precio honesto que la sección anterior pasó por alto. La Afirmación 2 del
workbench (§1.3) no es sólo sobre $\|x\|$ — también señala que $\partial h/\partial\theta$
"no tiene cota de derivada fuera de compactos" en $\theta$. Con $\Theta_0$ acotado, ese
término también queda acotado dentro de $\Theta_0$ — **pero (H4) exige
$\sup_k(\|x_k\|+\|\theta_k\|)<\infty$, y nada de lo anterior impide que la dinámica lenta
$\theta_{k+1}=\theta_k-\eta_s\,g(x_k,\theta_k)$ (descenso de gradiente sin restricción)
empuje a $\theta_k$ **fuera** de $\Theta_0$**. LayerNorm normaliza el estado $x$; no
normaliza los pesos $\theta$. Ese es un mecanismo arquitectónico **distinto**
—normalización/decaimiento de pesos (*weight decay*, p. ej. AdamW desacoplado, Loshchilov
y Hutter, 2019 — no verificado aún, citar sólo si se persigue esta vía) o normalización
espectral de $W_q,W_k,W_v$— que el paper tampoco formaliza y que sería la pieza que falta
para cerrar $\theta_k$ del mismo modo que LayerNorm cierra $x_k$.

### Balance honesto, con las piezas nombradas y ninguna prometida de más

| Hipótesis | Antes (workbench, sin condiciones) | Ahora (con LayerNorm + $\Theta_0$ acotado + $T$ grande) |
|---|---|---|
| (H4), parte $x_k$ | Abierta (Lema/Afirmación 4) | **Teorema** — LayerNorm sola |
| (H4), parte $\theta_k$ | Abierta | **Sigue abierta** — falta un mecanismo análogo para $\theta$ (weight decay/norma espectral), no derivado aquí |
| (H1) | No demostrada, contraejemplo plausible a $T$ finita (Yun et al.) | **Teorema condicional**: unicidad + estabilidad global en $\Theta_0$ acotado, $T$ grande — régimen explícitamente disjunto del contraejemplo de Yun et al. |
| (H2) | Falsa salvo $\Theta$ acotado (Afirmación 2, verbatim) | **Se cumple**, literalmente por la condición que la propia Afirmación 2 pide: "salvo que $\Theta$ sea acotado" — con $\Theta_0$ acotado, se cumple |
| (H3) | No se cumple (pasos constantes) | Sin cambio — esta vía no lo toca |

La fila de (H2) es notable: el workbench mismo, en 2026-07-14, ya había escrito la
condición exacta bajo la cual (H2) se cumple ("Lipschitz global de $h$ y $g$ → FALSA
**salvo que $\Theta$ sea acotado**") — y no la persiguió porque, en ese momento, acotar
$\Theta$ parecía una restricción ad hoc no motivada. Lo que este hallazgo agrega es que
**(H1) ya permite tomar $\Theta_0$ acotado por su propio enunciado** ("existe
$\Theta_0$..."), así que no es ad hoc: es una instancia legítima de una hipótesis que el
teorema ya tenía.

---

---

## Cuarto hallazgo: la pieza que faltaba para $\theta_k$ existe, y es más fuerte que
"asumir $\Theta_0$ acotado" — normalización espectral la impone estructuralmente

El "Tercer hallazgo" dejó una brecha nombrada: $\Theta_0$ acotado es legítimo por el
propio enunciado de (H1), pero nada garantiza que la dinámica lenta
$\theta_{k+1}=\theta_k-\eta_s g(x_k,\theta_k)$ (descenso sin restricción) mantenga
$\theta_k\in\Theta_0$ en el tiempo. Se investigaron tres mecanismos reales de arquitectura
que podrían cerrar esto, verificados independientemente antes de evaluarlos:

**(a) *Weight decay* desacoplado (AdamW; Loshchilov y Hutter, 2019, ICLR, arXiv:1711.05101).**
El update real es $\theta_t = \theta_{t-1} - \eta\big(\hat m_t/(\sqrt{\hat v_t}+\varepsilon) + \lambda\theta_{t-1}\big)$:
el término $-\eta\lambda\theta_{t-1}$ es una contracción genuina hacia el origen, aplicada
cada paso, desacoplada del gradiente. **Pero no basta por sí sola**: el mapa completo es
contracción-más-perturbación, y la perturbación (el término de gradiente) no está acotada
a priori —es exactamente el mismo problema que $\lambda' p'_t$ en el primer hallazgo de
este archivo (acopla, no ancla, salvo que el otro término esté también acotado)—.
**Veredicto: necesaria pero no suficiente sola.**

**(b) Normalización Query-Key (*QK-norm*; Henry, Dachapally, Pawar y Chen, 2020, Findings
of ACL: EMNLP, arXiv:2010.04245).** Antes del producto punto, $Q$ y $K$ se normalizan a
norma unitaria por cabeza y se reescalan por un factor **aprendido** $g$ por cabeza:
$\alpha_{ij} = g\,(\hat q_i\cdot\hat k_j)$, con $\hat q_i,\hat k_j$ unitarios. Esto acota
el logit de atención **directamente** —$|\alpha_{ij}|\le |g|$— sin pasar por acotar
$\|W_q\|,\|W_k\|$ ni $\|p\|,\|E\|$ por separado: es una ruta **más directa** al mismo
objetivo que perseguía el Lema 1 del workbench (acotar $\alpha$, que es lo que entra al
softmax). Límite: $g$ mismo no está acotado a menos que se fije o se regularice aparte
—la misma clase de brecha que (a)—.

**(c) Normalización espectral (Miyato, Kataoka, Koyama y Yoshida, 2018, ICLR,
arXiv:1802.05957).** $\bar W_{SN} := W/\sigma(W)$, con $\sigma(W)$ el mayor valor singular
(estimado por iteración de potencia en cada pase). Esto fuerza $\|\bar W_{SN}\|_{op}=1$
**exactamente, por construcción, en cada paso** —no es un regularizador suave que empuja
hacia una cota, es una restricción dura impuesta en el propio pase hacia adelante—.

**Veredicto: (c) es la pieza que cierra $\theta_k$, y lo hace de forma más fuerte de lo
que "asumir $\Theta_0$ acotado" pedía.** Si $W_q,W_k,W_v$ se reparametrizan como
$\bar W_{SN}=W/\sigma(W)$ en la Definición 1, entonces $\|W_q\|,\|W_k\|,\|W_v\|=1$
**para todo $k$, automáticamente** —no hace falta demostrar que el descenso de gradiente
mantiene $\theta_k$ dentro de una región; la restricción no depende de la dinámica en
absoluto, es una propiedad de cómo se *evalúa* $F$ en cada paso, igual que LayerNorm no
depende de la dinámica de $p$ para acotar $p_{t+1}$. Son el mismo tipo de mecanismo —
proyección estructural en cada paso, no una propiedad emergente de la trayectoria—
aplicado a dos objetos distintos: LayerNorm al estado $x$, normalización espectral a los
pesos $\theta$.

### El cierre completo, con las cuatro piezas nombradas

Con LayerNorm (estado) + normalización espectral (pesos, en vez de $\Theta_0$ acotado
"asumido") + $T$ grande (régimen disjunto de Yun et al.), **las cuatro hipótesis (H1),
(H2), (H4) —incluida la parte $\theta_k$— se vuelven teoremas**, todas condicionales a que
la instancia formalizada incluya mecanismos que arquitecturas reales de Transformer ya
usan (aunque no todas simultáneamente en la misma configuración — LayerNorm es casi
universal; normalización espectral y QK-norm son menos comunes pero documentadas y
reales, no inventadas para este argumento). Sólo (H3) —pasos constantes vs. decrecientes—
queda genuinamente fuera del alcance de esta familia de argumentos: es una brecha
estructural distinta (aproximación estocástica vs. determinista), no de acotación.

### Lo que esto NO es

Esto no demuestra que la instancia softmax **tal como el paper la define hoy** (Definición
1, sin LayerNorm ni normalización espectral) satisfaga (H1)–(H4). Demuestra que existe una
instancia **arquitectónicamente realista** —cada pieza tomada de la literatura real de
Transformers, no inventada— bajo la cual sí. La brecha entre "el paper define" y "lo que
cierra las hipótesis" pasa de ser una laguna sin nombre a ser, precisamente, tres
ingredientes nombrados y opcionales: LayerNorm, normalización espectral (o QK-norm), y una
cota explícita de temperatura $T$.

---

## Veredicto final para el aviso original del usuario

"¿Cómo construimos el puente y dejamos de usar conjeturas?" — con las cuatro piezas
cruzadas contra el workbench previo (`gaps-demostrados.md`) que ya había probado
formalmente por qué cada hipótesis falla sin condiciones:

- **(H4), parte $x_k$**: **teorema**, sin condiciones extra — LayerNorm sola.
- **(H4), parte $\theta_k$**: **teorema condicional** — normalización espectral
  (Miyato et al., 2018) impone $\|W_q\|,\|W_k\|,\|W_v\|=1$ **estructuralmente, en cada
  paso**, no como propiedad emergente de la dinámica de gradiente. No hace falta que el
  descenso "se quede" en $\Theta_0$: la reparametrización lo garantiza por construcción.
- **(H1)**: **teorema condicional** — único punto fijo, globalmente atractor, con
  LayerNorm + normalización espectral + $T$ suficientemente grande. Régimen
  explícitamente disjunto del contraejemplo de multiplicidad de Yun et al. (2020) que el
  workbench ya había citado correctamente —no hay contradicción, hay dos resultados sobre
  regímenes de $T$ distintos.
- **(H2)**: **se cumple**, exactamente en la condición que el propio workbench ya había
  escrito ("salvo que $\Theta$ sea acotado") — normalización espectral la satisface sin
  necesidad de asumirla.
- **(H3)**: sin cambio — esta familia de argumentos no lo toca; sigue siendo una brecha
  estructural distinta (determinista vs. aproximación estocástica de Borkar).

~~Las cuatro hipótesis de acotación/estabilidad (H1, H2, H4-$x$, H4-$\theta$) pasan de
conjetura a teorema~~ — **retirado, ver Chequeo adversarial abajo.** Lo que sobrevive: el
diagnóstico de qué mecanismos reales serían candidatos (LayerNorm, normalización
espectral/QK-norm, $T$ explícita) sigue siendo información útil y verificada en sus
citas — pero el argumento de que esos mecanismos **cierran** las hipótesis tiene pasos sin
demostrar, algunos posiblemente fatales (ver punto 4 del chequeo). (H3) sigue siendo la
única hipótesis sin ningún candidato de puente, adversarialmente confirmado o no.

---

## Chequeo adversarial (2026-07-18, agente independiente, sin ver el razonamiento previo)

Reporte íntegro, sin editar, de una revisión adversarial que leyó este archivo más
`gaps-demostrados.md` y `paper.md` §4.5.10/Hecho 5 desde cero, con instrucción explícita
de intentar romper el argumento, no resumirlo.

> **1. LayerNorm self-map / Banach argument is incomplete — significant.** El archivo
> prueba $\|\mathrm{LN}(x)\|\le r$ para todo $x$, pero Banach exige una contracción
> **uniforme** sobre un espacio completo que se mapea a sí mismo. La cota de Lema 1 es
> sobre $\partial b^P/\partial p$ (el mapa de incremento **antes** de LayerNorm), no sobre
> $\partial(\mathrm{LN}\circ(\mathrm{id}+\eta b))/\partial p$. El propio Jacobiano de
> LayerNorm (división por $\sqrt{\mathrm{var}+\varepsilon}$) **no** se muestra no-expansivo
> — puede tener norma $\gg1$ cerca de $\mathrm{var}\approx0$ (acotado sólo por
> $1/\sqrt\varepsilon$, no por 1). La constante de Lipschitz de la composición se afirma,
> no se deriva; el "$r^2$" de la cota presupone $\|e_i\|\le r$, lo que exige que el punto
> fijo para $E$ **ya exista** — un argumento conjunto de dos bloques que se menciona
> ("y lo mismo para $E$") pero nunca se lleva a cabo.
>
> **2. "$T$ grande evita Yun et al." se afirma, no se deriva — significant.** El propio
> archivo admite que `gaps-demostrados.md` no especifica "$T$ chica" en su Lema 2. Nunca
> se comparan los dos umbrales (el de contracción, $\rho_\Theta^3r^2/(2T)<1$, y el
> umbral real de multiplicidad de Yun et al.) para confirmar que son disjuntos — es
> plausible que se solapen, dado que la cota de Lema 1 no es *tight*.
>
> **3. La lectura de (H2) como "Lipschitz sobre la trayectoria" sustituye, no resuelve,
> lo que Hecho 5 exige — significant.** `paper.md` (líneas 601-602) pide $h,g$
> Lipschitz de forma **conjunta en $(x,\theta)$, global**, precisamente porque el teorema
> de Borkar necesita eso *antes* de establecer que la trayectoria es acotada — no
> después. Usar la compacidad de la trayectoria para justificar Lipschitz es circular con
> el punto 4.
>
> **4. Circularidad entre "$\Theta_0$ acotado" y su propia justificación — significant,
> medio reconocida por el propio archivo.** Ni siquiera con normalización espectral
> forzando $\|W\|=1$ exactamente se resuelve: (H1) exige "$\Theta_0\subseteq\Theta$
> **abierto**" (línea 563). El conjunto de nivel $\|W\|=1$ **no es abierto** en $\Theta$
> —es una subvariedad de frontera/codimensión positiva—. Forzar norma espectral exacta
> pone $\theta$ en una variedad de dimensión menor, no en un abierto. Esto es un
> **desajuste definicional real** que el archivo no aborda, y probablemente **fatal** para
> la forma exacta en que "Cuarto hallazgo" propone usar normalización espectral (una
> variante con $\|W\|\le1$, no $=1$, podría evitarlo — sin verificar aquí).
>
> **5. Tono/sobreclamo — minor-to-significant.** Frases como "se vuelven teoremas" y las
> etiquetas "**Teorema**" en la tabla sobreclaman lo mostrado: en el mejor de los casos,
> un boceto de plausibilidad con varios pasos sin cerrar (Jacobiano propio de LayerNorm,
> apertura de $\Theta_0$ bajo renormalización espectral, disjunción de regímenes de $T$).
> Llamar "teoremas" a esto antes del paso Coq/adversarial (que el propio archivo dice no
> haber hecho todavía) invierte el proceso del skill `source-integration` que el archivo
> dice seguir.
>
> **No-issue**: el análisis de (H4) para $\lambda'$ (primer/segundo "hallazgo") es
> genuinamente sólido — la inducción $R_{t+1}\le R_t+\eta B$ es correcta y la conclusión
> de que la auto-destilación sola no acota el estado es correcta.

### Lectura de este chequeo

El punto 4 es el más serio: no es un "falta un paso", es una posible **incompatibilidad
de definiciones** entre lo que (H1) exige ($\Theta_0$ abierto) y lo que normalización
espectral exacta produce (una subvariedad, no un abierto). Una variante con
$\|W\|\le\rho$ (desigualdad no estricta, bola cerrada) en vez de $\|W\|=1$ (esfera) tiene
interior no vacío y podría evitar el problema — pero eso es una hipótesis nueva a
verificar, no algo que este archivo haya demostrado. Los puntos 1-3 son brechas técnicas
reales en la cadena Lema-1→Banach y en la lectura de (H2)/Hecho 5, ninguna imposible de
cerrar pero ninguna cerrada tampoco.

**Lo único que sobrevive limpio para Coq**: el resultado de acotación-por-inducción del
primer hallazgo ($\lambda'$ no cierra (H4)) y el hecho aislado
$\|\mathrm{LN}(x)\|\le r$ (verdadero por sí mismo, con o sin el edificio de Banach
construido encima — es sólo z-score acotado, no depende de nada más). El resto —la
cadena de contracción uniforme, la disjunción de regímenes de $T$, la apertura de
$\Theta_0$ bajo normalización espectral— necesita más trabajo antes de ser candidato a
Coq o a aplicación.
