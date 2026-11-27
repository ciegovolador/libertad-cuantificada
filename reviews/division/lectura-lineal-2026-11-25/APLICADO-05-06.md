# Aplicado: tramos 05 y 06 (paper.md, Apéndice J y Apéndice K hasta K.7)

Aplicador de `05-J-K4.md` y `06-K1-K7.md`, 2026-11-26. Texto: de «## Apéndice J.» hasta antes de
«### K.8». Cada hallazgo se buscó por su texto y se verificó antes de editar. Se abrieron
`CoupledSmallGain.v`, `TemperatureImpliesSmallGain.v`, `ValueChannelCriterion.v`,
`AttentionNonExpansivePaperThreshold.v` y `opnorm2_le` de `BendixsonGeneralDim.v`; las secciones
`norm_comparison` y `cocoercivity_bounds` de `artifacts/delay_general_softmax.json` (4 de 24 por
bloques, sin $\lambda'$ en el bloque propio; cota de cocoercividad entre 0,939 y 0,9997 del valor
exacto); `scale_ray_no_nash_probe.json` (radios de la hoja) y `slow_game_saddle_node_probe.json`
(`rho_max_near_fold` 0,9998514); el `main` de `analysis/equilibrium_max_entropy_check.py` (el estado
se construye como $A^{-1}qT$); la Proposición 24 y la Observación 7.

**Cuenta**: 50 aplicados, 4 aplicados en parte, 3 rechazados, 5 diferidos. Una sola edición fuera
del paper, autorizada: la línea 27 de `SlowRuleGameFrozenAtFastEquilibrium.v` (comentario).

## La alta: «sin rigidez de identidad no hay vía *small-gain*»

Verificada. Los cuatro teoremas (`no_damping_forces_zero_coupling`,
`small_gain_needs_damping_above_gain`, `temperature_cannot_rescue`,
`value_channel_iff_smallgain_reachable`) hablan de la forma separada, `aP := Rabs (1 - lam) + eta * Lpp`.
La forma por bloques, $\Vert(1-\lambda')I+\eta D_pb^P\Vert+\eta\Vert D_Eb^P\Vert<1$, vale con $\lambda'=0$
cuando el campo propio es disipativo: el artefacto la da en 4 de 24, con bloque propio $I-\eta H_P$. La
Proposición 24 da estabilidad global de un jugador para todo $\lambda'\ge0$ con lazo disipativo.

Decisión: el encabezado pasa a «Sin rigidez de identidad, la forma separada no alcanza»; los dos
teoremas se citan para esa forma; un párrafo nuevo dice que es un límite de la forma y no de la vía,
con la forma por bloques y su 4 de 24. La *Lectura* cambia «aprender rápido» por «dar pasos grandes en el
estado» ($\eta$ es el paso del estado, no $\eta_s$). La consecuencia de diseño queda para la forma
separada y nombra el lazo consulta–valor de la Proposición 24 como el otro término. 357 → 432 palabras
en el bloque. La mecanización del par escalar con fila propia con signo queda pendiente (abajo).

## Tramo 05 (J, entrada de K, K.4)

| Hallazgo | Decisión | Razón | Palabras (antes → después) |
|---|---|---|---|
| A1 vía *small-gain* sin rigidez | aplicado | arriba | 357 → 432 |
| A2 $K/T^2$ contra $K/T$; forma supuesta | aplicado | `opnorm2_le M B` acota $\Vert Mx\Vert^2$. La norma queda bajo $K_{\mathrm r}/T$, con $K_{\mathrm r}=\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$ (la constante de K.3; no $K$, que ya es la cota de caja). La forma $\Vert D_Eb^P\Vert\le K_{\mathrm r}/T+c_V$ se declara hipótesis, y se dice que el criterio sólo usa que el término se anula | +45 |
| A3 tensión leída como libertad-de-meta; perder el certificado leído como inestabilidad | aplicado | `ValueChannelCriterion.v`: «ausencia de certificado, no presencia de inestabilidad» | 49 → 68 |
| A4 $\gamma$ del instrumento con unidad de tiempo | aplicado | verificado: $u^*$ nivel, $v$ velocidad. «Curva de equilibrio, que hace aquí de curva de reacción», y el cierre de J declara la unidad y que las Observaciones 23 y 24 no usan $\gamma=1$ | +45 |
| A5 «se mueve la regla ($S$…: no la forma)» | aplicado | contradecía la Observación 5. Ahora: se mueve $\theta$; sin *weight decay* cambian $W_q,W_k$ y con ellas $C_i$; $V_i$ no. No se escribe «sólo la forma», porque $N=W_qp$ también cambia | 38 → 52 |
| A6 Hecho 5 antes de enunciarse; «criterio exacto» | aplicado | nombra sus cuatro hipótesis y su lugar (K.5); «criterio de estabilidad local … bajo la estabilidad rápida local» | 26 → 52 |
| A7 «rigidez» de la copia lenta es $\tau$ | aplicado en parte | «La tasa de la copia lenta de §2.2, $\beta_P=\beta_E$, se llama $\tau$ en el instrumento». La frase «barrido usa $\beta=\tau=…$» se queda: `test_sweep_parameters_in_appendix_j_match_the_instrument` la lee. En K.4, la matriz del retardo pasa de $\tau$ a $\beta$. K.13 (línea ~4785) queda para el tramo 08 | 0 |
| A8 «mapa acoplado completo» en J | aplicado | tres apariciones: «mapa de $(p,E)$, sin las copias lentas» | +4 |
| A9 símbolos con dos dueños | aplicado en parte | $\eta\to\eta_s$ en los dos pasos de las reglas; $m\to\tanh(qk)$ en el desbalance; $\nu\to m_G$ en el certificado monótono, con «la constante $m_G$ de la Observación 25, aquí en la bola». $u$, $L$, $r$, $A$ y $B$ quedan: declarados en el Apéndice A o ligados en su párrafo. $g$ de la Observación 26: pendiente | — |
| A10 «$-\ln2$» | aplicado | $-\ln R$, con «mecanizado con $R=2$» en la cita de `regularized_energy_coercive` | +3 |
| A11 la acotación «sólo» en el caso lineal-cuadrático | aplicado | «sin regularizador», y con *weight decay* sobre el umbral también | +14 |
| A12 rama favorable sin su existencia | aplicado | $\lvert V_++V_-\rvert<\lvert V_+-V_-\rvert$ | +16 |
| A13 Proposición 24 sin $W_q$ invertible ni regiones admisibles | aplicado | | +5 |
| A14 con $m_2=0$ «se cumple sola» | aplicado | queda la condición de cada jugador | +5 |
| A15 con $y=0$ «se alcanza siempre» | aplicado | pide $0<\lambda'<2$ | +3 |
| A16 «$\varsigma=1/L$ a 2 %» | aplicado | la cota da $\varsigma\ge0{,}93/L$ (0,939 del exacto, que es $1/L$ a $2\times10^{-4}$). El lector proponía 0,94, que redondea hacia arriba | +12 |
| A17 Lema 2(i) sin la hoja | aplicado | `lema2_i_leaf_fixed`; conservar $\ell$ da $\ell D_\theta F=0$ | +24 |
| A18 Proposición 1 por el límite duro | aplicado | «cuando el máximo es único (§2.1)». El puntero a F.1 sumaba una cita a otra monografía sobre el techo de `test_monographs`; §2.1 dice lo mismo y es cuerpo | +4 |
| A19 «$\lvert\lambda_0\rvert\gtrless1$ syss $R_0\gtrless1$» | aplicado | el $<$ pide paso chico | +8 |
| C1 K.4 tiene el objeto de un paso | aplicado | la Observación 25 ya la corrigió la sesión principal; aquí el factor del certificado se nombra «de un paso, en norma: el objeto del lazo de un paso de la Observación 25» | +18 |
| C2 «el sistema de cuatro componentes es estable» | aplicado | «en la instancia saciada, linealizada, … en 144 de 144 corridas (medido y local, no un teorema)» | +14 |
| C3 «Hay una excepción», y siguen dos | aplicado | «tres excepciones, todas con las copias lentas congeladas» | +12 |
| C4 «esa misma desigualdad» | aplicado | «la desigualdad *small-gain*, donde vale» | +3 |
| C5 campos de `lewin_sweep_*.json` | diferido | fuera del paper: sesión principal | — |
| G1 la existencia por la iterada | aplicado | Banach ya la da dos frases antes | −33 |
| G2 «$d=16$, $R=8$» repetidos | rechazado | la guarda del barrido lee la frase entera | — |
| G3 cadencia | aplicado | partidos en «Desbalance nulo es», «Y conviene ponerla al lado», «La razón es estructural», «Cuándo la región» | 0 |
| F1 «seguir jugando» | aplicado | «Dentro de la cuenca la regla sigue jugando; fuera, escapa.» Sin «(Definición 6)»: vive en E, otra monografía, y subía el techo de citas cruzadas | +10 |

## Tramo 06 (K.1–K.3, K.5–K.7)

| Hallazgo | Decisión | Razón | Palabras (antes → después) |
|---|---|---|---|
| A1 «$W_v$ singular», dos núcleos | aplicado | «no inyectiva» donde el equilibrio admite $\ker W_v$; «no suprayectiva» para la hoja; el cuadro final vale con $W_v$ cuadrada, y el caso rectangular suprayectivo y no inyectivo se declara sin tratar. La Observación 11 llevada a $F$ cae en ese caso; el Teorema 1 dice «cuando $W_v$ no es suprayectiva» | +60 |
| A2 congelamiento sin «sin *weight decay*» | aplicado | con *weight decay*, $\bar g=\mu\theta$ y $J=\mu I$ (Proposición 23(iii)); la dicotomía lleva «sin *weight decay*» | +30 |
| A3 tres radios contra dos | aplicado | artefacto: 4 a menos de $2\cdot10^{-4}$, 2 a menos de $4\cdot10^{-5}$ | +9 |
| A4 «las únicas» | aplicado | «la parametrización con la que el Teorema 1(i) tiene instancia sobre $F$ (K.6); las factorizadas a $d\ge2$ no la tienen (Proposición 23(iii))» | +12 |
| A5 cuatro mediciones sin Material suplementario | diferido | tramo 11 (lista) y sesión principal (`null_rule_fast_stability.py` no escribe JSON) | — |
| A6 $\Delta_{\text{fast}}>0$ | aplicado | $\in(0,2)$, $\lvert\alpha\beta\rvert<1$ | +6 |
| A7 la coincidencia $3\cdot10^{-17}$ es construcción | aplicado | verificado en el guion; queda $\ln Z(q^*)=H(w^*)$ a $3\cdot10^{-11}$ | −12 |
| A8 «lo único que el Hecho 5 exige» | aplicado | las cuatro hipótesis | 43 → 34 |
| A9 dos celdas de K.2 | aplicado | «bajo las hipótesis de las Proposiciones 24 y 25»; $\sup_k\Vert p_k\Vert$ | +10 |
| A10 «$\le0{,}99985$» | aplicado | el máximo es 0,9998514: «$<0{,}9999$» | 0 |
| A11 tres convenciones para $Z$ | aplicado | $Z(q):=\sum_ie^{\langle q,e_i\rangle}$ declarada donde nace $q$; en K.6, «esa misma $\ln Z$, leída en el estado», sin otra $\varphi$ | +12 |
| A12 «simétrico, porque convexa» | aplicado | «simétrico por ser un Hessiano»; sin $r$, $q$ sueltas | 0 |
| A13 símbolos | aplicado en parte | $\beta=s^k\to s^k$; $\varphi(p)$ evitado (A11). $K$ diagonal de K.2: rechazado, declarada en el Apéndice A y nombre de lema Coq (`la_slow_field_is_KJK`). $s_i(\Theta)$, $R_e$ y $b_k$: diferidos, los usa K.26 o K.13 | — |
| A14 cabecera del `.v`, Definición 8 → 9 | aplicado | comentario de la línea 27, mismo ancho | 0 |
| A15 «existe y es único» sin de quién | aplicado | «Para un jugador…», y la unicidad es de $q^*$ | +4 |
| C1 «la dicotomía», dos pares | aplicado | «El cuadro completo, entonces»; la Observación 11 «se lee con el cuadro de K.1» | 0 |
| C2 $\kappa_0$ «margen» | aplicado | «margen asintótico; $\zeta$ tan cerca de $\kappa_0$ como se quiera, a costa de $c$» | +25 |
| C3 pendientes para el tramo 09 | sin acción | están en el libro | — |
| G1 Katharopoulos tres veces | aplicado | hogar: la tabla y la Definición del régimen | −49 |
| G2 auto-destilación «misma familia» | aplicado | «es este cableado con $\alpha=\lambda'$» | 70 → 50 |
| G3 cadencia | aplicado | partidos en «La silla del rayo es» y «Lo que el jugador hace» | 0 |
| F1 $\kappa_0$ y «seguir jugando» | aplicado | «el margen de la regla que sigue jugando, como $1-\rho$ el de la identidad (Apéndice B.3)» | +18 |

## Pendientes del registro 03-04 que eran de este tramo

| Pendiente | Decisión |
|---|---|
| J: $a=g\lambda_{\mathrm{cult}}$, $m=\mu_{\mathrm{cult}}$ → $a_{\mathrm c},m_{\mathrm c}$ | aplicado, también en «$a-m$ cambia al reescalar el reloj» |
| J: $\gamma$ del instrumento sin unidad común (02-A12, 05-A4) | aplicado (A4) |

## Rechazados

- 05-G2: la frase la lee `test_paper_numbers_match_artifacts.py`.
- 06-A13, $K$ diagonal de K.2: declarada en A; el lema Coq lleva el nombre.
- 05-A9, $u$, $L$, $r$, $A$, $B$: cada uno ligado en su párrafo o declarado en A. Renombrarlos en todo el
  paper lo prohíbe `APLICAR.md`.

## Pendientes para otros tramos y la sesión principal

- **Línea ~904 (§4.6, tramo 02)**: «Una fracción y una norma no comparten unidad». La razón verificada es
  otra: $p$ y $e$ comparten unidad; $u^*$ es un nivel y $v$ una velocidad, así que $\gamma$ tiene unidad de
  tiempo (05 §0). J ya lo dice así.
- **Observación 26 (tramo 02)**: el cambio $g\to h$ choca con $h(x,\theta):=F-x$ de K.4. Propuesta del
  lector 05: $\theta_{k+1}=\theta_k-\varepsilon\,g(\theta_k,p_k)$ con la $g$ de la Definición 7.
- **«$W_v$ singular» fuera del tramo**: §4 ítem 2 (línea ~806), glosario «hoja conservada» (~1317), filas
  de O de la proyección-I y de la Proposición 23 (~6474, ~6479). La hoja pide $W_v$ no suprayectiva.
- **K.13 (tramo 08)**: $\tau\to\beta$ en la tasa de la copia lenta (~4785).
- **Símbolos cruzados**: $s_i(\Theta)$ en la Proposición 23(vi), K.6 y K.26 (propuesta $\sigma_i$);
  $R_e$ en 23(vi) y K.26 (propuesta $R_E$); $b_k$ del Hecho 5 y la tabla de K.13 (propuesta $\epsilon_k$).
- **Tramo 11**: el Material suplementario no nombra `equilibrium_max_entropy_check.py`,
  `ray_degree_law_probe.py`, `regularizer_degree_probe.py` ni `null_rule_fast_stability.py` (06-A5).
- **Sesión principal, Coq y análisis**:
  - `ValueChannelCriterion.v`: `Ltot T := K/(T*T) + cV` y la cabecera «decae como 1/T^2» pasan a
    $K/T$. Los teoremas sólo usan que el término se anula. El paper ya dice $1/T$.
  - Mecanizar el par escalar con fila propia `Rabs (1 - lam + eta * bp)`, con el contraejemplo de la
    lectura vieja dentro: $\lambda'=0$, $b_p'=-1$, $b_E'=1/2$, $\eta=1/2$, fila $3/4<1$.
  - `null_rule_fast_stability.py` debe escribir su JSON, con una prueba que lea los tres conteos.
  - Una guarda que derive del JSON los conteos de radios de K.6 (06-A3) y el $0{,}9999$ (06-A10).
  - `analysis/lewin_former.py`: `gamma_hat`→`gap_rate`, `final_lambda_mag`→`r0` (05-C5).
  - `gamma_two_level.json` guarda `freedom_hat` $=1-\hat\gamma$, una resta entre un número y un tiempo.
- **Caso abierto nuevo**: $W_v$ rectangular, suprayectiva y no inyectiva sobre $F$, sin congelamiento ni
  hoja. Es donde cae la Observación 11 con regiones de dimensión mayor que $d$.

## Pruebas

`/usr/bin/python3 -m pytest $(grep -lE "paper\.md|PAPER" tests/test_*.py) -q -p no:cacheprovider
--deselect …test_site_pdfs_are_built_from_the_current_source`, sin tubería: 350 pasan, 1 falla. La que
falla es la tabla rota de `manuscript/GUIA_DE_LECTURA.md` (línea 66), tramo 14. En el camino rompieron
y se arreglaron en el texto: la guarda del barrido de J (la frase vuelve a la forma guardada), `\prime`
(se escribe $(u^*)'$) y el techo de citas cruzadas `juego-lento → reglas-de-automatas` (20 contra 18:
los punteros a F.1 y a la Definición 6 salieron). Ningún techo se subió. Una auditoría de pérdida por
frases contra la copia previa lista sólo los cortes decididos arriba.
