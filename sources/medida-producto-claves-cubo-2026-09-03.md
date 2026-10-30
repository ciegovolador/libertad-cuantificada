src: empujando "¿qué habilita?" sobre la Observación 16 hasta el fondo, sesión 2026-09-03.
  Corrige además el alcance de `sources/cono-simetrico-negativo-claves-cubo-2026-09-03.md`,
  escrito una hora antes.
title: Sobre claves de cubo el softmax es un producto de monedas independientes — la
  conducta tiene forma cerrada tanh, y con transporte diagonal el sistema se desacopla en
  n copias de la Observación 7.
o/: Claude Code (sesión 2026-09-03)
coq: **mecanizado para la instancia $n=2$** en `ProductMeasureCubeKeysN2.v` (7 resultados,
  0 `Admitted`): la media y la covarianza salen de independencia por coordenada, que es la
  misma factorización de la Proposición 21(i) —hoy cerrada en general $n$ por
  `FourierWalshGeneralN.v`—. El encabezado decía «no mecanizado» y era falso.

# El softmax sobre claves de cubo es una medida producto

## 1. El hecho

Con $C_j=s(j)/\sqrt n$, $s(j)\in\{-1,+1\}^n$ (las claves del puente AC↔atención) y
consulta $N$ **cualquiera** —no sólo vértices—, los pesos softmax factorizan:

$$w(N)\;=\;\prod_{l=1}^{n} P(s_l=\pm1),\qquad \mathbb E[s_l]=\tanh\!\Big(\frac{N_l}{T\sqrt n}\Big),$$

coordenadas **independientes**. De ahí, exactamente:

$$\mathbb E_w[C]=\frac{\tanh(N/(T\sqrt n))}{\sqrt n},\qquad
\mathrm{Cov}_w(C,C)=\mathrm{diag}\!\Big(\frac{1-\tanh^2(N_l/(T\sqrt n))}{n}\Big),$$

y para transporte lineal $V=MC$, **la conducta en forma cerrada**:

$$\boxed{\;b(N)\;=\;\frac{1}{\sqrt n}\,M\,\tanh\!\Big(\frac{N}{T\sqrt n}\Big)\;}$$

Es decir: **sobre esta familia de claves, la capa de atención *es* —exactamente, no
aproximadamente— una capa tanh.**

## 2. Verificación

`analysis/medida_producto_claves_cubo.py`, a precisión de máquina, para $n=3,4,5,6$,
varias $T$ y consultas $N$ arbitrarias (incluidas muy fuera del cubo, escala $4\times$).

## 3. Conexión de 3er orden: es la Observación 7, n veces

La Observación 7 del paper ya tiene esta fórmula **para $R=2$**:
$b(p)=\frac{V_++V_-}{2}+\frac{V_+-V_-}{2}\tanh(p/T)$ (línea 4057). Lo de arriba es su
generalización a $R=2^n$: mismo tanh, una coordenada por bit.

Y con $M$ **diagonal** el sistema **se desacopla**: el Jacobiano de $b$ es diagonal
(verificado, fuera de la diagonal $\sim10^{-11}$ por diferencias finitas), de modo que la
capa rápida son $n$ copias **independientes** del sistema de la Observación 7.

Eso tiene una consecuencia que conviene decir sin adornos: la Observación 7 es el
resultado **negativo** del paper —ahí la estabilidad rápida *falla* para la recursión aditiva, y
`HopfieldResidualInstability.v` lo mecaniza—. Si el sistema de cubo con $M$ diagonal es
literalmente $n$ copias de ese, entonces **hereda la inestabilidad coordenada a
coordenada**, y toda la maquinaria ya construida para $R=2$ (criterio exacto de la
Observación 7, contracción de Banach de K.3 en el caso $R=2$) aplica directamente.

## 4. Corrección de alcance a un documento previo de hoy

`sources/cono-simetrico-negativo-claves-cubo-2026-09-03.md` afirma que
$\mathrm{Cov}_w(V,C)=\sigma M$ "en todo vecindario de consulta $i^\star$, sin excepción".
Eso es **cierto como está escrito** —$i^\star$ recorre vértices del cubo, y ahí todos los
$|N_l|$ coinciden, luego la diagonal es escalar— pero **se presta a leerse de más**: para
consulta $N$ arbitraria la covarianza sigue siendo diagonal pero **ya no escalar**, y
entonces la equivalencia «$M$ simétrica $\iff$ sin rotación» **deja de valer**. Medido: con
$M$ simétrica, $\max|A|\approx3\times10^{-2}$ en consultas aleatorias, contra $10^{-17}$ en
vértices.

Esto importa para la dinámica, no es un tecnicismo: la capa rápida itera
$p_{t+1}=p_t+\eta\,b(p_t)$, y $p$ **no** vive en los vértices. Luego el cono simétrico
negativo da el criterio local **en los vértices**, no uniformemente sobre la trayectoria.
El enunciado correcto y general es el de §1 de este documento.

## 5. Qué habilita

- **la estabilidad rápida sobre esta familia deja de ser analíticamente opaca**: la recursión es
  $p_{t+1}=p_t+\frac{\eta}{\sqrt n}M\tanh(W_qp_t/(T\sqrt n))$, una red tanh recurrente
  clásica. Con $M$ diagonal son $n$ problemas 1-D exactamente resolubles, del tipo que la
  Observación 7 ya resuelve en forma cerrada.
- **Explica la Proposición 21(i)** en una línea: la factorización por coordenada del
  kernel *es* la independencia de las coordenadas bajo la medida producto.
- **Explica por qué los vértices son especiales**: ahí $|N_l|$ es el mismo para todo $l$,
  la diagonal se vuelve escalar y aparecen las equivalencias limpias del §1 del documento
  del cono.

## 6. Alcance honesto

Vale para **claves de cubo**; no dice nada del campo libre general. La forma cerrada de
$b$ es para **transporte lineal** $V=MC$ (la familia de la Observación 10); para $V$
arbitraria vale la Observación 16. La herencia de la inestabilidad de la Observación 7 al
caso diagonal está **argumentada y verificada numéricamente en el Jacobiano, no
demostrada**. No mecanizado.

## 7. Integración propuesta — APLICADA (2026-09-06)

**Hecha.** La forma cerrada de $b$ y la lectura de medida producto están en el
**Apéndice F.6**, con las tres consecuencias (explica la factorización de la Proposición
21(i); explica por qué los vértices son especiales; con $M$ diagonal el sistema son $n$
copias de la Observación 7, o sea su fórmula a $R=2^n$) y con el alcance declarado en el
propio párrafo: transporte **lineal**, verificación a precisión de máquina $n=3..6$, y
**sin** afirmar la herencia de inestabilidad, que sigue argumentada y no demostrada. La
mecanización $n=2$ quedó registrada en la fila de la Proposición 21 de §6.4. Texto original
de la propuesta, abajo.

Fuerte candidato, pero **no aplicado, pendiente de autorización**: la forma cerrada de
$b$ y la lectura de medida producto merecen ir en Apéndice F.6 o L.4 —donde vive la
familia de claves de cubo—, con el puente explícito a la Observación 7. Es corto y exacto.
La herencia de inestabilidad debería enunciarse aparte y sólo tras demostrarla.
