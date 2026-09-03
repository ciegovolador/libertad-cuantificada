src: hallazgo de 3er orden de la auditoría full-project del 2026-09-03 — cruzar la
  identidad de fluctuación-disipación (Apéndice C) con la factorización de Fourier de la
  Proposición 21(i), dos resultados del propio paper que no se citan entre sí.
title: La covarianza de fluctuación-disipación tiene forma cerrada exacta sobre las claves
  de cubo: es el gradiente discreto de la regla, suavizado por el operador de ruido.
o/: Claude Code (sesión 2026-09-03)
coq: no mecanizado todavía. Alcanzable reusando `Proposicion21iInstanciaRegla30.v` para
  una instancia concreta; la identidad general necesitaría la misma librería de
  Fourier-Walsh finito que bloquea el caso general n de la Proposición 21.

# La covarianza, en forma cerrada, sobre las claves de cubo

## 1. El hallazgo

Dos resultados del paper que nunca se citan mutuamente:

- **Apéndice C** (identidad de fluctuación-disipación): $\partial b/\partial N =
  (1/T)\,\mathrm{Cov}_w(V,C)$, y por la Observación 9 el **signo** de
  $\mathrm{Cov}_w(V,C)$ es exactamente el criterio de estabilidad local de (H1).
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
explícita. El criterio de (H1) local se vuelve una **condición de Fourier booleano** sobre
la regla, no una pregunta de análisis.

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

**No es**: una solución del problema abierto de (H1) para el campo libre. Da la forma
cerrada de la covarianza sobre **una** familia de claves, no un criterio general sobre
$V$; y no dice nada sobre existencia ni estabilidad **global**, las otras dos piezas de
(H1). Tampoco está mecanizada.

## 6. Integración propuesta

Una Observación nueva en Apéndice K.13 —número al final de la secuencia, sin renumerar
nada—, con la identidad, el corolario de Chow y el alcance honesto de §5 de este
documento. Es el lugar donde el criterio de covarianza ya está enunciado una sola vez
(pasaje unificador al inicio de K.13) y donde la pregunta abierta está formulada.
