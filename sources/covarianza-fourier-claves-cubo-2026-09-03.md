src: hallazgo de 3er orden de la auditoría full-project del 2026-09-03 — cruzar la
  identidad de fluctuación-disipación (Apéndice C) con la factorización de Fourier de la
  Proposición 21(i), dos resultados del propio paper que no se citan entre sí.
title: La covarianza de fluctuación-disipación tiene forma cerrada exacta sobre las claves
  de cubo: es el gradiente discreto de la regla, suavizado por el operador de ruido.
o/: Claude Code (sesión 2026-09-03)
coq: **mecanizado el 2026-09-25, en general n**, y sin instanciar nada:
  `CharacterCovarianceUnderAttention.v` (el mecanismo — la covarianza de dos caracteres
  cualesquiera, de la que esta identidad es la instancia W={l}), `DiscreteDerivativeFromCovariance.v`
  (la instancia del singleton, con sus dos mitades) y `Observacion16ClosedForm.v` (el
  ensamblaje por linealidad sobre la expansión de la regla). La librería de Fourier-Walsh
  finito que esta nota daba por faltante se construyó el 2026-09-24
  (`FourierWalshGeneralN.v`); el resto resultó ser una cancelación exacta, no
  infraestructura. Sigue sin mecanizar el límite de Chow a T→∞.

# La covarianza, en forma cerrada, sobre las claves de cubo

## 1. El hallazgo

Dos resultados del paper que nunca se citan mutuamente:

- **Apéndice C** (identidad de fluctuación-disipación): $\partial b/\partial N =
  (1/T)\,\mathrm{Cov}_w(V,C)$, y por la Observación 9 el **signo** de
  $\mathrm{Cov}_w(V,C)$ es exactamente el criterio de estabilidad local de la estabilidad rápida.
- **Proposición 21(i)** (Apéndice L.4): sobre las claves de cubo $C_j=s(j)/\sqrt n$, el
  kernel factoriza por coordenada y $\sum_j w_j\chi_U(j)=\rho^{|U|}\chi_U(i^\star)$, con
  $\rho=\tanh(1/(nT))$.

Aplicando la segunda a la primera —vía multiplicatividad de caracteres,
$\chi_U\chi_{\{l\}}=\chi_{U\triangle\{l\}}$— todo cancela y queda:

$$\boxed{\;\mathrm{Cov}_w(V,C)_l \;=\; \frac{1-\rho^2}{\sqrt n}\;\bigl(T_\rho D_l V\bigr)(i^\star)\;}$$

con $D_l f:=\sum_{U\ni l}\hat f(U)\,\chi_{U\setminus\{l\}}$ la **derivada discreta** en la
coordenada $l$, y $T_\rho$ el mismo operador de ruido de la Proposición 21(i).

En palabras: sobre esta familia de claves, la covarianza que decide la estabilidad **es el
gradiente discreto de la regla, suavizado por el canal ruidoso**.

## 2. Verificación

`analysis/covarianza_fourier_cubo.py`, a precisión de máquina ($\sim10^{-16}$), para
$n=3,4,5$, temperaturas $T\in\{0.3,0.5,0.8,1.7,2.5\}$ y varios vecindarios de consulta
$i^\star$, con $V$ **generado al azar y sin ninguna atadura a $C$** —que es justamente el
caso que el paper declara abierto—.

## 3. Por qué importa: nombra un caso del problema abierto central

El paper pregunta, literalmente (Apéndice K.13, y §5 ítem 1(b)): *¿para qué familias de
$V$ es la parte simétrica de $\mathrm{Cov}_w(V,C)W_q$ definida negativa en un punto fijo?*
—y dice que nada controla ese signo cuando $V$ se desata de $C$.

Las claves de cubo **son** una de esas familias: $V=\varphi$ es una regla arbitraria, sin
atadura alguna. Y ahí la covarianza deja de ser un desconocido analítico y pasa a ser
explícita. El criterio de la estabilidad rápida local se vuelve una **condición de Fourier booleano** sobre
la regla, no una pregunta de análisis.

## 3bis. La forma que importa: el criterio es el gradiente de la conducta

$T_\rho$ y $D_l$ son **ambos diagonales** en la base de Fourier-Walsh, luego conmutan
salvo un factor: $T_\rho D_l=\rho^{-1}D_lT_\rho$. Sustituyendo:

$$\mathrm{Cov}_w(V,C)_l \;=\; \frac{1-\rho^2}{\rho\sqrt n}\;\bigl(D_l\,b\bigr)(i^\star),
\qquad b:=T_\rho\varphi$$

y $b$ **es la conducta blanda del paper** (Definición 1), no un objeto auxiliar.
Verificado a precisión de máquina para $n=3,4,5$ y varias $T$
(`analysis/covarianza_fourier_cubo.py`).

Leído así, el criterio de estabilidad de la Observación 9 —$\mathrm{Cov}_w(V,C)\prec0$—
dice, sobre esta familia de claves:

> **la conducta decrece en toda dirección de bit en el vecindario de consulta.**

La conducta actúa como **potencial** sobre el cubo, y la estabilidad local es la negatividad
de su gradiente discreto. Es la forma más corta del criterio y la única escrita en el
vocabulario que el paper ya usa en todas partes.

**Conexión que esto abre (no perseguida acá)**: la Observación 11 cierra la estabilidad rápida en la rama
saciada porque ahí la recursión *es* descenso de gradiente convexo sobre $T\ln Z$. Acá
aparece un segundo sentido de "gradiente", discreto y sobre el cubo. Si son el mismo
objeto en algún límite, sería un puente entre la rama saciada y el puente AC; si no, son
dos lecturas distintas que comparten palabra —exactamente el tipo de parecido que
`STYLE_GUIDE.md` §6.2 manda tratar como paralelismo de nombre hasta probar lo contrario—.
No verificado; se registra como pregunta, no como hallazgo.

## 4. Corolario gratis: el límite de alta temperatura son los coeficientes de Chow

Cuando $T\to\infty$, $\rho\to0$, luego $T_\rho D_l V\to\widehat{V}(\{l\})$ y

$$\mathrm{Cov}_w(V,C)_l \;\longrightarrow\; \frac{\hat\varphi(\{l\})}{\sqrt n},$$

los **coeficientes de Chow** (grado 1) de la regla. Verificado numéricamente, con
convergencia $O(1/T)$.

Esto es el compañero exacto, en grado 1, del argumento de grado 0 de la Proposición
21(iii): ahí $b(T)\to\hat\varphi(\emptyset)$ decide el **redondeo**; acá
$\mathrm{Cov}\to\hat\varphi(\{l\})/\sqrt n$ decide la **estabilidad**. Mismo límite, dos
niveles de Fourier consecutivos, dos preguntas distintas del marco.

En el otro extremo, $T\to0$ da $1-\rho^2\to0$: la respuesta se apaga, consistente con el
límite duro de la Proposición 1 (a temperatura cero el AC es determinista y no hay
susceptibilidad que medir).

## 5. Qué es esto y qué no es

**Es**: una identidad exacta, elemental una vez vista —tres líneas desde la Proposición
21(i) más bilinealidad de $\mathrm{Cov}_w(\cdot,C)$—, que hace explícito un objeto que el
paper trata como desconocido, sobre la familia de claves de su propio puente AC↔atención.

**No es**: una solución del problema abierto de la estabilidad rápida para el campo libre. Da la forma
cerrada de la covarianza sobre **una** familia de claves, no un criterio general sobre
$V$; y no dice nada sobre existencia ni estabilidad **global**, las otras dos piezas de
la estabilidad rápida. Tampoco está mecanizada.

## 6. Integración propuesta — HECHA (actualizado 2026-09-05)

**Esta sección quedó obsoleta.** Lo que propone ya está en el paper: es la **Observación 16**
del Apéndice K.13, con la identidad, el corolario de Chow y el alcance. Se deja el texto de
abajo como registro de lo que se propuso, no como trabajo pendiente.


Una Observación nueva en Apéndice K.13 —número al final de la secuencia, sin renumerar
nada—, con la identidad, el corolario de Chow y el alcance honesto de §5 de este
documento. Es el lugar donde el criterio de covarianza ya está enunciado una sola vez
(pasaje unificador al inicio de K.13) y donde la pregunta abierta está formulada.
