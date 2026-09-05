# El techo del acuerdo

Fecha: 2026-09-04. Estado: `coq/theories/AgreementCeiling.v`, 30 resultados,
0 `Admitted`, `check.sh` código 0.

## La pregunta

[`error-prediccion-mueve-wv-2026-09-04.md`](error-prediccion-mueve-wv-2026-09-04.md)
dejó el criterio aprendido en forma implícita y con un objetivo **exógeno**: el $W_v$ al
que converge el descenso es estable si y sólo si $|1-\lambda'|+\eta|y|/|\bar e|<1$, con $y$
dado desde afuera. Pero en el juego de dos jugadores nadie da el objetivo desde afuera: lo
natural es que **cada jugador aprenda a predecir al otro**. Endogenizar $y$ abre dos
preguntas que el caso exógeno no podía formular, y las dos se cierran acá.

## 1. Qué es el punto fijo conjunto: el acuerdo, y hay un continuo

Con $b_P=W_P\bar e_P$ y $b_E=W_E\bar e_E$, y cada jugador tomando como objetivo la conducta
del otro, el punto fijo conjunto del aprendizaje es (`jointfix_iff_agreement`)

$$W_P=\frac{b_E}{\bar e_P},\quad W_E=\frac{b_P}{\bar e_E}\iff b_P=b_E.$$

**El punto fijo conjunto es el acuerdo y nada más.** No hay ninguna condición extra
escondida. Y entonces no hay *un* acuerdo: para cada nivel $c$ la pareja
$(c/\bar e_P,\,c/\bar e_E)$ es un punto fijo (`agreement_continuum`), y niveles distintos
dan puntos distintos (`agreement_levels_distinct`). El aprendizaje mutuo fija el **qué**
—que las conductas coincidan— y no fija el **cuánto**. Es la misma degeneración que
[`recta-de-consenso-ema-2026-09-04.md`](recta-de-consenso-ema-2026-09-04.md) encontró en el
bloque EMA, ahora en el eje del acuerdo en vez del eje del *teacher*.

## 2. Cuáles de esos acuerdos se sostienen: el techo es exacto

El criterio del canal de valor evaluado en el acuerdo de nivel $c$ es
$|1-\lambda'|+\eta|c|/|\bar e|<1$, **monótono en $|c|$**. Despejando (`band_sharp`, que es
un **si y sólo si**, no una cota):

$$\boxed{\;|c| \;<\; \frac{|\bar e|\,\bigl(1-|1-\lambda'|\bigr)}{\eta}\;=:\;\text{techo}\;}$$

Lo que ya había eran los **extremos**: el nivel $0$ es estable, y un nivel grande explícito
no lo es. `ceiling_below_crude_witness` prueba que el techo queda **siempre por debajo** de
aquel testigo grosero $|\bar e|/\eta$, de modo que el SSI lo subsume: los dos resultados
previos son ahora casos particulares de uno solo.

### Cómo se lee el techo

`ceiling_factorises` lo separa en tres factores independientes:

$$\text{techo} \;=\; \underbrace{|\bar e|}_{\text{escala del entorno}}\times\underbrace{\bigl(1-|1-\lambda'|\bigr)}_{\text{margen dinámico}}\;/\;\underbrace{\eta}_{\text{tasa}}$$

El factor del medio es exactamente la forma $1-\gamma$ del **margen de libertad dinámica**
del núcleo — el mismo objeto que
[`espectro-autodestilacion-2026-09-04.md`](espectro-autodestilacion-2026-09-04.md) encontró
como segundo autovalor del bloque EMA. `ceiling_pos_iff`: el techo es positivo si y sólo si
$|1-\lambda'|<1$, o sea **si y sólo si el jugador tiene margen**; sin margen, ningún acuerdo
no trivial se sostiene. Las dos monotonías (`ceiling_mono_env`, `ceiling_antitone_rate`):
más entorno sube el techo, más tasa de aprendizaje lo baja.

## 3. El techo de la pareja lo pone el más frágil

Esto es lo que no se veía y es la consecuencia más fuerte. Cada jugador tiene **su** techo,
con su propio $\bar e$, su $\lambda'$ y su $\eta$. Un acuerdo se sostiene sólo si lo
sostienen **los dos**, y la conjunción de dos desigualdades estrictas es la desigualdad
contra el **mínimo** (`joint_ceiling_is_min`):

$$|c|<\min\bigl(\text{techo}_P,\ \text{techo}_E\bigr).$$

Dos corolarios con lectura directa:

- **Mejorar al fuerte es inerte** (`raising_the_strong_is_inert`): si $P$ ya no es el que
  liga, subirle el techo —más entorno, menos tasa— deja el techo conjunto exactamente donde
  estaba. La capacidad de sostener acuerdo no se promedia: se cuella.
- **No es vacío** (`fragile_member_binds`, con `witness_ceilings`): con
  $\bar e_P=\bar e_E=1$, $\lambda'_P=\lambda'_E=1$, $\eta_P=1$ y $\eta_E=4$, los techos son
  $1$ y $1/4$; el nivel $c=1/2$ **lo sostiene $P$ sola y la pareja no**. El jugador que
  aprende más rápido es el que baja el techo de los dos.

### El mínimo es una norma ponderada, y los techos son los pesos

`joint_ceiling_is_weighted_norm`: para $A,B>0$,

$$|c|<\min(A,B)\iff\max\Bigl(\tfrac{|c|}{A},\tfrac{|c|}{B}\Bigr)<1 .$$

Con $A,B$ los dos techos, el lado derecho es exactamente la **norma del máximo ponderada**
`dsupw` de [`small-gain-ponderado-obstruccion-ema-2026-09-04.md`](small-gain-ponderado-obstruccion-ema-2026-09-04.md),
con pesos $d_i:=\text{techo}_i$. O sea: **los techos individuales son los pesos del
small-gain**, y el mínimo es lo que queda cuando se obliga a los dos jugadores a una escala
común. Es la razón estructural de por qué ponderar rescata filas que la max-norm lisa
declara imposibles — el mismo mecanismo, visto desde el lado del acuerdo.

## 4. Tercer orden: la auto-destilación colapsa la banda a su centro

`consensus_cut_by_behaviour` (en `ConsensusLineEMA.v`) dice que, sobre la diagonal de
consenso, un punto es fijo bajo la actualización EMA **si y sólo si la conducta se anula
ahí**. `selfdistillation_collapses_the_band` lo cruza con el continuo de acuerdos y da
$\text{EMA-fijo}\iff c=0$.

### Sin hipótesis de enlace: la conducta real de claves-cubo

La versión abstracta anterior necesitaba una hipótesis que identificara el nivel acordado
con la conducta en el consenso. Esa hipótesis **no hace falta**: la conducta ya está
mecanizada. Sobre claves-cubo con transporte diagonal, la capa de atención *es* una capa
tanh (ver [`cadena-contraccion-capa-tanh-2026-09-03.md`](cadena-contraccion-capa-tanh-2026-09-03.md)),
o sea $b(p)=m\tanh(p/s)$. Con `mytanh_zero_iff` de `FixedPointUniquenessOrbit.v`:

- `bcube_zero_iff` — $b(p)=0\iff p=0$: la conducta tiene **un solo cero**.
- `selfdistillation_forces_zero_agreement` — sin ninguna hipótesis de enlace, el consenso
  EMA fuerza $c=0$ **y además** $p=0$. No sólo el nivel acordado colapsa: el **estado**
  colapsado queda determinado, y es único.

### La banda entera se pierde, no sólo los niveles altos

`stable_agreements_are_lost`: para **todo** $c\ne0$ —en particular para todo nivel
*estable*, por debajo del techo— ningún estado cuya conducta valga $c$ es punto fijo EMA.
De modo que la auto-destilación no recorta la banda: la **vacía**. El intervalo entero de
acuerdos sostenibles, de ancho exactamente el techo, queda inaccesible.

### La tensión vive en un solo parámetro

Y acá está el filo. El margen dinámico $1-|1-\lambda'|$ es **máximo en $\lambda'=1$**
(`dyn_margin_max_at_one`, con `dyn_margin_le_one` como cota), o sea que el techo del
acuerdo es lo más ancho posible exactamente ahí. Pero $\lambda'=1$ es
`ema_at_one_is_pure_teacher`: $\mathrm{ema}_P(1,p,p')=p'$, el jugador se reemplaza **entero**
por su *teacher* — auto-destilación pura.

**El ajuste que ensancha la banda es exactamente el que la vacía.** Es el mismo $\lambda'$
en los dos lugares: en el criterio del canal de valor, donde da margen, y en la
actualización EMA, donde borra el acuerdo. No son dos parámetros que haya que balancear:
es uno solo tirando en las dos direcciones.

**Lectura.** Ya se sabía que *«se compra estabilidad bajando la ambición»*
(`error-prediccion-mueve-wv`). El techo cuantifica cuánta ambición se puede permitir una
pareja antes de desestabilizarse, y dice que el límite lo fija su miembro más frágil. La
auto-destilación, en cambio, no negocia el nivel: lo lleva a cero. Un jugador que se
destila a sí mismo compra su estabilidad **borrando todo acuerdo no trivial** con el otro —
y cuanto más lo hace, más ancho es el acuerdo que está renunciando a tener.

## 5. El margen ES el hueco espectral (`CeilingSpectralGap.v`)

Arriba el factor $1-|1-\lambda'|$ se llamó «margen dinámico» y se dijo que *tiene la forma*
$1-\gamma$ del núcleo. Eso era una analogía. Ahora es una identidad.

[`espectro-autodestilacion-2026-09-04.md`](espectro-autodestilacion-2026-09-04.md) probó que
el bloque EMA tiene espectro exactamente $\{1,\,1-(\lambda'+\beta)\}$: la dirección de
consenso es neutra y la otra contrae por $|1-(\lambda'+\beta)|$. Su margen es
$\mathrm{sgap}(\lambda',\beta)=1-|1-(\lambda'+\beta)|$.

**La pieza que lo vuelve no trivial** es que $\beta=0$ no es una especialización elegida para
que cierre: es exactamente el régimen de **teacher congelado** que el mapa acoplado ya
suponía ($\mathrm{map}_P=(1-\lambda')p+\lambda'\bar p+\eta b$, con $\bar p$ constante). El
margen del techo es el hueco espectral **evaluado donde el modelo ya estaba**.

$$\text{techo}=|\bar e|\cdot\mathrm{sgap}(\lambda',0)/\eta$$

Dos consecuencias:

- `ceiling_pos_iff_selfdistillation_contracts` — **hay techo positivo exactamente cuando la
  auto-destilación contrae** en la dirección no-consenso, es decir $0<\lambda'<2$. La
  condición para que **dos** agentes puedan acordar algo no nulo es la misma tricotomía que
  gobierna a **uno** destilándose solo.
- `unfreezing_buys_speed_not_ceiling` — $\beta>0$ mejora **estrictamente** el margen
  espectral y **no mueve el techo**. Descongelar al *teacher* compra velocidad de
  convergencia al consenso, no capacidad de acuerdo. Y
  [`small-gain-ponderado-obstruccion-ema-2026-09-04.md`](small-gain-ponderado-obstruccion-ema-2026-09-04.md)
  ya había probado que descongelar además **rompe** el small-gain en max-norm lisa: el mismo
  movimiento no da techo y sí quita certificado.

El impacto de todo el arco sobre el núcleo está escrito en `NUCLEO.md` §15.

## Alcance — lo que NO se prueba

- Escalar: una coordenada por jugador. La versión vectorial pediría normas de operador.
- $\bar e$ de cada jugador **congelado** durante el descenso; en el juego real se mueve con
  $W_q,W_k$.
- `value_channel_ok` entra como **definición importada**: que sea suficiente para el
  small-gain se prueba en `ValueChannelCriterion.v`, no acá.
- El enlace conducta↔nivel sobrevive como hipótesis **sólo** en la versión abstracta del
  colapso; la versión de claves-cubo no lo necesita.
- La forma $b(p)=m\tanh(p/s)$ se **importa** de la cadena de claves-cubo (donde está
  probada), no se re-deriva acá. Fuera de esa familia de claves la conducta no tiene por
  qué tener un único cero, y entonces el colapso no está probado.
- Nada de esto está en `manuscript/paper.md`.
