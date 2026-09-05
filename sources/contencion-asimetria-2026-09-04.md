# La contención es una asimetría, no una etiqueta

Fecha: 2026-09-04. Estado: `coq/theories/ContainmentAsymmetry.v`, 4 resultados,
0 `Admitted`, `check.sh` código 0 (9 resultados tras cerrar el reparto $1/R$, más abajo). Más `discount_scales_ceiling`,
`contained_is_the_min` y `containment_gap_is_the_factor` en `AgreementCeiling.v`.

## La pregunta

El mapa acoplado de `CoupledSmallGain.v` es formalmente **simétrico**: dos coordenadas
$(p,e)$, dos filas, dos ganancias cruzadas. Pero en la lectura del proyecto $P$ (la
persona) está **dentro** de $E$ (el entorno) — no son dos pares. Si la contención no
aparece en ningún teorema, entonces o no importa, o el formalismo la está perdiendo.

No la pierde. Aparece exactamente en un lugar: **la desigualdad entre las dos ganancias
cruzadas**.

## La asimetría ya estaba probada, sin ser leída así

[`canal-valor-coherente-vs-local-2026-09-03.md`](canal-valor-coherente-vs-local-2026-09-03.md)
probó los dos lados por separado, sin sacar esta consecuencia:

- `value_gain_coherent` — si el entorno se desplaza **coherentemente**, la ganancia sobre
  $P$ es $|W_v|$ **exacta**: el $1/R$ no descuenta nada.
- `value_gain_local` — la acción de $P$ es **una** de las $R$ regiones de $E$, y llega
  descontada por $1/R$.

Puestos uno al lado del otro dicen algo que ninguno dice solo:

> **Lo que hace el contenedor es sistémico para el contenido; lo que hace el contenido es
> local para el contenedor.**

Eso *es* la contención, escrita como matemática y no como etiqueta. No es un adorno
interpretativo sobre un modelo simétrico: es la razón por la que el modelo **no** es
simétrico.

## Consecuencia 1: las dos filas small-gain no son iguales

`containment_makes_rows_asymmetric`: con el **mismo** canal propio, la **misma**
$\lambda'$ y el **mismo** paso $\eta$, la fila del contenedor es **estrictamente menor**
que la del contenido, para todo $R>1$ y ganancia cruzada no nula.

`contained_player_binds` lo vuelve concreto: con canal propio $1/8$, $\lambda'=1$,
$\eta=1$, $s=1$ y ganancia cruzada $2$ sobre $R=4$ regiones, la fila del entorno vale
$5/8<1$ —**tiene** certificado small-gain— y la de la persona vale $17/8$, que **no** es
$<1$. El entorno está certificado y la persona no, con parámetros por lo demás idénticos.

**El jugador de adentro es el que liga.** Y eso responde una pregunta que
[`techo-del-acuerdo-2026-09-04.md`](techo-del-acuerdo-2026-09-04.md) había dejado abierta:
`joint_ceiling_is_min` probaba **que** el techo de la pareja es el mínimo de los dos, pero
no **cuál** de los dos es. La contención lo decide.

## Consecuencia 2: el techo del contenedor es $R$ veces el del contenido

En el lenguaje del techo (en `AgreementCeiling.v`): descontar la ganancia por $1/R$ es lo
mismo que dividir el paso por $R$, y eso **multiplica el techo por $R$**
(`discount_scales_ceiling`):

$$\text{techo}(\eta/R) \;=\; R\cdot\text{techo}(\eta).$$

De ahí `contained_is_the_min` — el mínimo de `joint_ceiling_is_min` es **siempre** el del
jugador contenido — y `containment_gap_is_the_factor`: la brecha es exactamente el factor
$R$, estricta en cuanto $R>1$ y el margen dinámico es positivo.

**El contenedor puede sostener $R$ veces el nivel de acuerdo que el contenido.** Cuanto más
finamente el entorno está dividido en regiones —cuanto más "grande" es respecto de la
persona— más desigual es el reparto.

## Consecuencia 3: un punto explícito de la región small-gain

`ValueChannelCriterion.v` ya había caracterizado **cuándo** la región small-gain es no
vacía ($\iff |1-\lambda'|+\eta c_V<1$). Lo que faltaba era **exhibir un punto de ella** con
conductas de verdad. `attention_smallgain_region_nonempty` lo hace: conductas concretas de
la familia $\tanh$ (`bsep` — la misma que la cadena de claves-cubo prueba que *es* la capa
de atención) que cumplen **a la vez** las dos hipótesis Lipschitz de `CoupledSmallGain.v` y
las **dos** filas small-gain, ya con la asimetría de contención puesta.

## Consecuencia 4: el reparto $1/R$ se **deriva**, ya no se postula

La primera versión de este archivo instalaba la asimetría **a mano**: ponía la cruzada de
$P$ como $\beta$ y la de $E$ como $\beta/R$, apoyándose en que
`value_gain_coherent`/`value_gain_local` justificaban ese reparto — pero el enlace entre
esos dos teoremas y las dos filas small-gain no estaba mecanizado. Ahora sí.

- `coherent_is_the_worst_case` — en norma del **máximo** sobre regiones, la constante de
  Lipschitz del canal de valor es $|W_v|$:
  $$|b(e')-b(e)|\;\le\;|W_v|\cdot\max_i|e'_i-e_i|.$$
  Es decir: la perturbación **coherente** no es un caso elegido por conveniencia, es el
  **peor caso**. La prueba pasa por $|\sum_i\Delta_i|\le R\max_i|\Delta_i|$, donde el $R$
  cancela exactamente el $1/R$ de $b$ — por eso el descuento desaparece.
- Y `value_gain_coherent_abs` lo **alcanza** con igualdad. Cota alcanzada $=$ constante de
  Lipschitz, no una cota cómoda.
- `containment_split_is_derived` empaqueta las dos mitades: cota alcanzada $|W_v|$ para el
  contenedor sobre el contenido, y valor **exacto** $|W_v|/R$ para el contenido sobre el
  contenedor —porque el contenido es **una** región—.
- `containment_ratio_is_exactly_R`: la razón entre las dos es exactamente $R$.

El reparto $\beta$ vs $\beta/R$ deja de ser una hipótesis de modelado y pasa a ser lo que
las dos ganancias **son**.

## Alcance — lo que NO se prueba

- La **separabilidad** de `bsep` ($b(p,e)=\beta_1\tanh(p/s)+\beta_2\tanh(e/s)$) es una
  elección de modelo **declarada** en `CoupledSmallGain.v`, no derivada de la instancia de
  atención. Sirve para exhibir, no para caracterizar.
- Escalar, una coordenada por jugador; *teachers* congelados.
- Lo que **sí** queda abierto del lado del modelo: la asimetría se deriva para el canal de
  **valor** a pesos uniformes; el canal de **enrutamiento** a $T$ finita no está cubierto.
- Nada de esto está en `manuscript/paper.md`.
