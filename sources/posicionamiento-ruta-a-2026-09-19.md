src: escrito en sesión (Claude Code, 2026-09-19) como prerrequisito declarado de P1.2 en
     `PLAN.md`; basado en la lectura completa de los PDF de arXiv:2605.15651 y
     arXiv:2605.29121 y en `coq/theories/SharedIdentityCriticalTemperature.v`
title: Posicionamiento de la Ruta A contra el arte previo de 2026 — qué sobrevive, qué
       comparte, y qué ataca un árbitro primero
o/: Claude Code
status: posicionamiento escrito; la ley de amplitud (el contenido) sigue sin derivarse

# Ruta A, posicionada

## 0. Para qué es este documento

`PLAN.md` pone P1.2 —derivar la ley de amplitud de la transición invertida— como un mes de
trabajo, **con el posicionamiento escrito primero**. Esto es ese posicionamiento. Su función
no es defender la ruta sino decidir si vale el mes.

## 1. La afirmación que sería el paper

En el juego acoplado con **repertorio compartido**, el equilibrio simétrico $p=e$ pierde
estabilidad exactamente en

$$T_c=\sigma_{\min}(C),$$

y por encima el par se diferencia de forma continua con
$\|p-e\|^2/4\approx1-(T_c/T)^2$.

Estado: el **umbral** está mecanizado y es **general en dimensión y número de regiones** —
`saddle_above_critical_temperature` prueba la silla a partir de
$\sum_k\langle c_k,v\rangle^2<T^2\|v\|^2$, que es $\sigma_{\min}(C)<T$, sin fijar $d$ ni $R$—.
La **amplitud** está medida (36 instancias, $d\le8$, constante $1.95$–$2.15$) y **no** derivada.

## 2. El arte previo, con precisión

### 2.1 arXiv:2605.15651 (Wang, *Sharp Spectral Thresholds for Logit Fixed Points*)

Objeto: $x=\sigma(\beta(Wx+b))$ sobre el símplex, y su versión de **símplex producto** (varias
poblaciones). Resultados leídos del PDF completo:

- **Teorema 3** ($W=W^\top$, $\kappa=\lambda_{\max}(W_{\text{tan}})$): $\beta\kappa<2$ ⟹ el
  potencial entrópico es estrictamente cóncavo ⟹ punto fijo **único**.
- **Teorema 5** (producto): $\lambda_{\max}(B_\beta^{1/2}\Pi W\Pi B_\beta^{1/2})<2$ ⟹ único.
- **Proposición 6** (§3.4, «the two-action pitchfork»): con $W=\begin{pmatrix}0&-1\\-1&0\end{pmatrix}$,
  único para $\beta\le2$ y **para todo $\beta>2$ aparecen exactamente dos puntos fijos no
  uniformes**.

### 2.2 arXiv:2605.29121 (router softmax de mixture-of-experts)

Dos expertos, reducción escalar en la diferencia de scores, **pitchfork supercrítico probado
por forma normal cúbica**: $F_0(y)=(a/2T-\gamma)y-(a/24T^3)y^3+O(y^5)$, umbral $a=2\gamma T$.
Deriva además el conjunto de pliegues (cúspide) bajo ruptura de simetría. **No deriva ninguna
ley de amplitud asintótica** — lo dice explícitamente.

## 3. Las tres distinciones, en su forma más corta

| | Wang 2026 (y Curie–Weiss, Hopfield) | K.13 |
|---|---|---|
| rompe cuando | $\beta\,\lambda_{\max}$ es **grande** | $\beta\,\sigma_{\min}$ es **chico** |
| o sea | $T$ **baja** (frío ordena) | $T$ **alta** |
| borde espectral | **superior** | **inferior** |
| qué certifica | **unicidad** (régimen pre-bifurcación) | **ruptura** del estado simétrico |
| ley de amplitud | no | medida, no derivada |

La primera fila es la formulación que conviene usar, porque es simétrica y checkeable: **uno
rompe cuando $\beta\lambda_{\max}$ crece; el otro cuando $\beta\sigma_{\min}$ decrece.** Bordes
opuestos y direcciones opuestas, en la misma parametrización.

## 4. Lo que sí se comparte, dicho antes de que lo diga el árbitro

- La familia de objetos es la misma: autoconsistencia logit/softmax con una matriz de
  interacción y una temperatura.
- El **tipo** de bifurcación es el mismo (pitchfork supercrítico) y **ya está probado por
  otros** para el softmax de dos modos (§2.2). «Cerrar la técnica de variedad central +
  coeficiente cúbico» dejó de ser contribución en mayo de 2026.
- Wang **también** tiene multi-población y **también** llama pitchfork a su frontera. No es un
  paper de un solo agente al que se le pueda oponer «pero nosotros tenemos dos».

## 5. Lo que un árbitro ataca primero, y la respuesta honesta

> «Su $T$ vive **dentro** de la interacción: subirla no agrega ruido, diluye el acoplamiento.
> Entonces la inversión es trivial — están barriendo una fuerza de acoplamiento disfrazada de
> temperatura, y por supuesto va al revés.»

Tiene fuerza, y conviene concederla: en Ising la temperatura es ruido **junto a** un
acoplamiento fijo; acá $T$ reescala los logits, así que aplana la distribución **y** debilita
la interacción efectiva a la vez. Una vez que se nota dónde está $T$, la inversión deja de ser
sorprendente.

**Consecuencia para el paper, y es la conclusión operativa de este documento:** la inversión es
el **encuadre**, no el contenido. Lo que no se sigue de notar dónde está $T$ es que el umbral
caiga en el **menor valor singular del repertorio**, ni la **ley de amplitud** con su constante
universal. Si la amplitud no se deriva, el paper se reduce a «un umbral espectral más, con el
signo dado vuelta por una razón que se ve a ojo» — y eso no entra a ningún lado bueno.

## 6. Qué falta para que el paper exista

1. **La ley de amplitud, derivada** de la forma normal para la transición invertida, con la
   constante exacta en lugar del $1.95$–$2.15$ medido. Es el contenido.
2. Generalizar la amplitud más allá de $d\le8$.
3. La teoría de fluctuaciones en $T=T_c$, que cualquier árbitro de mecánica estadística va a
   pedir y que hoy no existe.

## 7. Veredicto sobre el mes

**Vale el mes sólo si (1) se cree alcanzable.** El umbral $\sigma_{\min}$ ya está mecanizado y
es general, así que ese activo no se pierde haga lo que haga la amplitud; pero por sí solo, con
la objeción de §5 encima, no sostiene un paper. La decisión no es «¿es novedoso el umbral?»
—lo es— sino «¿sale la constante?».

Recomendación: antes de comprometer el mes, **una semana** intentando la reducción de variedad
central para el caso invertido. Si la constante sale, el resto del programa es trabajo conocido.
Si no sale en una semana, la evidencia es que no es un mes sino un proyecto, y conviene saberlo
antes y no después.
