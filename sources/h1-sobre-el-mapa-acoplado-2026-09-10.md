# la estabilidad rápida sobre el mapa acoplado: la cadena completa

Fecha: 2026-09-10. Estado —**corregido el 2026-09-10 tras revisión independiente**, el
titular original decía «la estabilidad rápida cerrada sobre el mapa acoplado» y era una sobre-declaración—:
**una de las tres cláusulas de la estabilidad rápida, sobre un subsistema reducido de dos jugadores** bajo la
condición *small-gain* global, con la existencia del punto fijo supuesta y el paso mapa→EDO
pendiente; las mitades rápidas de la Lipschitz global de los campos y la acotación casi segura salen de regalo. El umbral de temperatura del
Apéndice K.3 **no** compone hacia ella: lo mecanizado es la aritmética que va de cuatro
sensibilidades acotadas a la desigualdad *small-gain*, y que K.3 produzca esas cuatro cotas
—en particular las **cruzadas**, que ningún teorema de K.3 toca— está sin mecanizar. La
amortiguación resulta **necesaria para esa vía** (no para la estabilidad rápida). Y sobre la mitad **lenta**: **la acotación casi segura es falsa** para la energía libre
tal como está escrita, con reparación exacta y cotizada por el *weight decay*. **Ocho archivos
Coq nuevos**, 0 `Admitted`, `coqc` nativo y `check.sh` en cero los ocho.

## Por qué esto y no otra cosa

No fue un objetivo elegido: **salió de un arreglo aburrido**. Dos referees independientes en
Opus revisaron el manuscrito. El de matemática encontró que la Proposición 4 tomaba
$J:=\partial F/\partial p$ —el bloque de la persona con el entorno congelado— y lo llamaba «el
Jacobiano del mapa acoplado». Al corregirlo, el objeto correcto pasó a ser el sistema entero
$x=(p,p',E,E')$, y recién ahí la condición *small-gain* del Apéndice K.4 quedó hablando de la
cosa correcta.

Vale registrarlo porque contradice la intuición de dónde están los hallazgos: **la corrección
de forma destrabó el contenido**, no al revés.

## La cadena, en orden

### 0. El mapa $F$ no estaba escrito

Antes de todo esto, la Definición 7 declara $x=(p,p',E,E')$ y §2.2 escribía las
actualizaciones de $p$ y $E$ — **dos de las cuatro**. Los *teachers* aparecían del lado
derecho sin regla propia. La ecuación existía, enterrada en la Observación 5ter del apéndice,
que además admitía entre guiones que «§2.2 nombra el *teacher* sin escribir su actualización».

Se subió a §2.2:
$$p'_{t+1} = (1-\beta_P)p'_t + \beta_P p_t, \qquad E'_{t+1} = (1-\beta_E)E'_t + \beta_E E_t.$$

Sin esto, la estabilidad rápida, el Lema 2 y el Teorema 1 estaban enunciados sobre un objeto sin referente. No
es un teorema débil: es un enunciado que no habla de nada.

### 1. La contracción estaba; faltaba iterarla

`CoupledSmallGain.v` ya tenía, desde antes:

* `coupled_strict_contraction` — contracción estricta en max-norm sobre el par $(p,E)$;
* `coupled_fixed_point_unique` — a lo sumo un punto fijo conjunto.

Y el paper decía, correctamente, «dos de las piezas de la estabilidad rápida, no la hipótesis entera». La
pieza que faltaba es la que convierte una contracción en **estabilidad asintótica global**, y
no es corolario sin argumento: **hay que iterarla**. Nadie la había iterado.

`CoupledSmallGainGlobalDecay.v`:
$$d_\infty(x_k,x^\star) \le q^k\,d_\infty(x_0,x^\star)$$
y convergencia desde **cualquier** estado inicial. Se enunció genérico sobre una distancia
con la propiedad de contracción —compone con la max-norm del par y con la euclídea de
`BanachContractionDecay.v` por igual— y después se **instanció** contra el par acoplado real
(`coupled_globally_asymptotically_stable` (versión abstracta; la instanciada contra el par real es `real_pair_converges_globally`, `CoupledSmallGainGlobalDecay.v`) ``). Sin la instanciación sería un teorema abstracto y
no una clausura de nada.

### 2. La misma desigualdad paga la Lipschitz global de los campos y la acotación casi segura rápidas

El Hecho 5 pide cuatro hipótesis. Sobre la mitad rápida, tres salen de la misma condición:

* **la estabilidad rápida** por la iteración de arriba.
* **la Lipschitz global de los campos** *por concesión*: las constantes $\|D_pb^P\|,\|D_Eb^P\|,\dots$ que la condición
  *small-gain* usa **son** las de Lipschitz global que la Lipschitz global de los campos pide. Suponerla es concederla.
* **la acotación casi segura** *por derivación*: como $q^k\le1$, la órbita nunca se aleja del punto fijo más que
  su distancia inicial. **No hace falta converger para estar acotado — basta no alejarse**
  (`orbit_bounded_by_initial_distance`, `coupled_orbit_bounded`).

Quedan las **mitades lentas** de la Lipschitz global de los campos y la acotación casi segura —hablan de $\theta$, sobre el cual *small-gain*
no dice nada— y los pasos decrecientes, que son diseño del *schedule*. (Sobre la de la acotación casi segura hay respuesta, y es
**negativa**: §5 abajo. En este punto de la cadena todavía estaba abierta.)

Que una sola desigualdad cubra las tres mitades rápidas no es accidente de la demostración:
las tres preguntan lo mismo —si el acoplamiento devuelve menos de lo que recibe— medido de
tres maneras.

### 3. El umbral de temperatura NO compone hacia ella (tercer orden, titular corregido)

El paper guardaba en cajones distintos:

* **K.3**, régimen amortiguado: cierra la estabilidad rápida de **un** jugador bajo
  $T\ge\|W_q\|\|W_k\|\|W_v\|R_E^2$;
* **K.4**, cuarto aviso: la condición *small-gain*, que con §1 cierra la estabilidad rápida de **dos**.

Nunca se componen. Pero `attention_nonexpansive_paper` prueba que bajo el umbral vale
$\|(1/T)\mathrm{Cov}_w(V,C)W_q\|_{op}\le1$ — y esa norma **es** $\|D_pb\|$ por la identidad de
fluctuación-disipación del Apéndice C. Es decir: **el umbral acota exactamente las cantidades
que *small-gain* necesita acotadas.**

La composición es aritmética (`TemperatureImpliesSmallGain.v`): con las cuatro sensibilidades
bajo $C/T$ y rigideces $\lambda',\mu'\in(0,1]$,
$$T > \frac{2\eta\,C}{\min(\lambda',\mu')}$$
da **las dos** desigualdades *small-gain*. **El régimen amortiguado sube de un jugador a dos
sin hipótesis nueva — sólo pidiendo más temperatura.** *(Corregido el 2026-09-10: lo
mecanizado es la implicación aritmética a partir de cuatro sensibilidades acotadas por
hipótesis, más amortiguación estricta; el puente desde el umbral de K.3 hasta esas cotas
—sobre todo las cruzadas— sigue ∅, y `attention_nonexpansive_paper` no se aplica en el
archivo.)*

Todo se escribió en forma **multiplicada, sin división**: `lra` no encontraba testigo con las
divisiones, y es el estilo que el resto del proyecto usa por esta misma razón.

### 4. La amortiguación es necesaria — para esta vía, no para la estabilidad rápida

El umbral diverge cuando $\lambda'\to0$. Eso no es artefacto de la cota: con $\lambda'=0$ la
desigualdad pide $\eta(\|D_pb^P\|+\|D_Eb^P\|)<0$, imposible salvo acoplamiento nulo, y
**ninguna temperatura alcanza** (`no_damping_forces_zero_coupling`). Leída al derecho:
$$\eta\,\big(\|D_pb^P\|+\|D_Eb^P\|\big) < \lambda',$$
**paso por sensibilidad menor que rigidez de identidad**
(`small_gain_needs_damping_above_gain`). La temperatura entra por la izquierda achicando las
sensibilidades; $\lambda'$ entra por la derecha y no se compensa con ella.

**Y acá hubo un error propio que conviene dejar escrito.** El primer borrador decía que esto
«explica» la Observación 7. **Es falso, y verificarlo lo mostró.** La Observación 7 falla por
el **signo** de la realimentación ($V_+>V_-$), no por falta de amortiguación, y en la rama
$V_+<V_-$ da estabilidad **global con $\lambda'=0$**. De modo que $\lambda'>0$ **no** es
necesario para la estabilidad rápida; es necesario para la **vía** *small-gain*.

Lo correcto, y más interesante: **las dos condiciones suficientes son disjuntas y ninguna
contiene a la otra.** El criterio de signo mira la dirección y no le importa la magnitud;
*small-gain* mira la magnitud y no le importa el signo. La rama estable de la Observación 7 es
un caso donde la estabilidad rápida vale y *small-gain* no lo ve.

## Aparte: el modo neutro de la auto-destilación

La misma corrección de la Proposición 4 destrabó un hallazgo independiente. Con
$g:=\eta\,\partial b/\partial p$ y $\beta$ la tasa del *teacher*, el bloque $(p,p')$ cumple la
identidad exacta
$$\det(M-I) = -\,g\,\beta \qquad (\texttt{selfdist\_det\_minus\_id}).$$

Tres lecturas: con la conducta plana el bloque es estocástico por filas y $(1,1)$ queda fijo
—**mover a la persona y a su *teacher* juntos no cuesta nada**, un modo neutro que pone la
arquitectura—; con $\beta\neq0$ ese modo vale 1 **syss** $\partial b/\partial p=0$; y el signo
que lo rompe hacia adentro del círculo unidad es **el mismo** que la Observación 9 usa para
estabilidad local. Dos criterios que el paper trataba por separado son uno visto dos veces.

Alcance declarado en el archivo: es el bloque $2\times2$, y leerlo como $\rho(J)\ge1$ hereda
la hipótesis de invariancia del bloque.

## Estado de mecanización

| archivo | qué cierra | `Qed` |
|---|---|---|
| `CoupledSmallGainGlobalDecay.v` | la estabilidad rápida sobre el mapa acoplado + la acotación casi segura rápida | 8 |
| `TemperatureImpliesSmallGain.v` | temperatura ⟹ *small-gain*; necesidad de la amortiguación | 8 |
| `SelfDistillationNeutralMode.v` | el modo neutro y su ruptura por signo | 8 |
| `TwoRegionRealizesRankOne.v` | realizabilidad de la Observación 10 | — |
| `CubicRealRootExists.v` | la raíz de la Proposición 14(iii), vía IVT | 6 |
| `DiagonalGaugeSymmetrization.v` | el bicondicional de la Proposición 7(iii-bis) | 7 |
| `FreeEnergyUnboundedBelow.v` | la acotación casi segura lenta **refutada**, y su reparación coerciva | 10 |
| `WeightDecayBuysRuleMargin.v` | el *weight decay* cotizado: $\kappa_0\mapsto\kappa_0+\mu$ | 6 |

### 5. La mitad lenta de la acotación casi segura no está abierta: es **falsa**

`FreeEnergyUnboundedBelow.v`. La energía libre $\mathcal F=-\ln Z$ de la Definición 7, sin
regularizador, **no está acotada por abajo** a lo largo del rayo de escala $W_q\mapsto cW_q$.
Un solo término de la partición alcanza: $Z(c)\ge e^{c\alpha_1/T}$, luego
$\mathcal F(c)\le-c\alpha_1/T\to-\infty$ en cuanto **alguna** valencia sea positiva, que es el
caso genérico. El descenso no puede detenerse y $\|\theta_k\|$ diverge.

En el vocabulario del marco: **si el entorno es en promedio atractivo, el jugador afila su
atención sin límite y sus reglas divergen.** No es patología numérica ni artefacto del paso —
es lo que el objetivo pide. El agente no aprende sobre el mundo: aprende a que el mundo le
importe más, y eso no satura porque **él controla la vara con la que mide la atracción**.

**Qué rompe y qué no, con precisión.** El Teorema 1 es un enunciado sobre la EDO lenta y sólo
necesita la estabilidad rápida vía el Lema 2: sigue siendo cierto. Lo que necesita la acotación casi segura es el **Hecho 5**, la
reducción del algoritmo discreto a esa EDO. Sin la acotación casi segura la EDO **no es el límite del algoritmo
real**: el Teorema 1 no se vuelve falso, **deja de hablar del sistema que se corre**. Es la
diferencia entre un teorema equivocado y un teorema sobre otra cosa, y el paper tiene que
decir cuál.

### 6. La reparación, y su precio en la moneda del marco

Mismo archivo, `regularized_energy_coercive`: un término $\tfrac{\mu}{2}\|\theta\|^2$ —*weight
decay*— vuelve la energía **coerciva** con umbral explícito, y la acotación casi segura vale. El *weight decay*
deja de ser higiene de entrenamiento y pasa a ser **la condición que hace legítima la
reducción a dos escalas**.

Y `WeightDecayBuysRuleMargin.v` lo **cotiza**. Sumar $\tfrac{\mu}{2}\|\theta\|^2$ suma
$\mu\theta$ al gradiente lento, o sea $J\mapsto J+\mu I$, y eso corre el espectro rígidamente:
$$\kappa_0 \longmapsto \kappa_0 + \mu,$$
con $\kappa_0:=\min\mathrm{Re}\,\lambda$ el margen de estabilidad del Teorema 1(i). Compra
margen **uno a uno**, y a **precio fijo**: el corrimiento no depende de $J$, de modo que
cuesta lo mismo en un juego dócil que en uno adversarial. En $m=2$ hay umbral explícito
pasado el cual **cualquier** Jacobiano de juego se vuelve positivo-estable.

**El mismo término hace dos trabajos en dos pisos**: hacer válida la reducción (§5) y
estabilizar lo reducido (acá). Tener el precio escrito en las dos monedas es lo que un marco
que dice cuantificar puede ofrecer y una heurística no.

### 7. Una lectura sobre las definiciones, que no es un teorema

Las dos libertades del paper se definen sobre el **estado**: la de meta sobre la reacción del
entorno, la de continuación sobre el filo $|\lambda|=1$ de la iteración de $p$. **Ninguna mide
$\theta$** — verificado por grep, cero apariciones.

Pero $\kappa_0=0$ es el filo análogo un piso más arriba, y el propio Apéndice B lo dice con
todas las letras: «el mismo tipo de mapa discreto $E$ de la Definición 5, **un piso más
arriba, con $\theta$ en el papel de $p$**». Es decir: la estructura está reconocida y el
objeto está nombrado, pero se archiva como «una cuarta escala de la misma frontera» y no como
**libertad-de-continuación de la regla**.

Y hoy quedó probado que las dos se separan: sobre el mismo sistema, **el estado queda acotado
y la regla diverge**. Un agente puede pasar el test de continuación —no se disuelve ni
explota— mientras su forma de mirar se va al infinito. Sobrevive y deja de ser el mismo.

Esto es una lectura de las definiciones, **no un resultado**, y se registra como tal. Si es
correcta, el hueco es de **definición** y no de prueba: habría una tercera cantidad que medir,
y el marco tiene el vocabulario para nombrarla.

## Lo que queda, y no es bookkeeping

La mitad lenta de **la Lipschitz global de los campos**: Lipschitz global del campo lento. Es lo único abierto sobre este
mapa. Ni la temperatura, ni *small-gain*, ni el criterio de signo dicen nada de ahí, y —a
diferencia de todo lo de arriba— **no tiene la forma de una pieza que existe y nadie compuso**.
Es investigación abierta, sin plan de ataque conocido.

Y los pasos decrecientes, que son una decisión de diseño del *schedule* y no un hecho del sistema — lo que sigue
abierto ahí es lo de siempre: un $(\eta_k,\eta_{s,k})$ con convergencia casi segura **sin
ralentizar el aprendizaje**.
