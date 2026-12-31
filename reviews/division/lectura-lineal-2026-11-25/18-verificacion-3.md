# 18 — Verificación de la tercera pasada (lector de verificación, 2026-11-26)

## Cobertura

- `manuscript/paper.md`: los 22 trozos de `diff paper.before17.md paper.md`, leídos en orden con su
  párrafo. Son los 19 pasajes de `APLICADO-17.md` más los conteos de O.1. Además se releyeron el
  enunciado de la Proposición 9, el de la Proposición 11, el de la Proposición 23(vi), la Observación 26
  y el párrafo de §1 que la anuncia.
- Coq, abiertos y leídos los enunciados, no sólo los nombres: `Proposicion1TrajectoryLimit.v` (`Q_cont`,
  `stl_B`, `stl_trajectory_rate`, `stl_bad_encoder_breaks_the_limit`), `Proposicion23viExistence.v` (los
  seis `rqe_*` citados), `CycleBranchLyapunovTracking.v` (cabecera, `HD`, las hipótesis de
  `planar_game_tracking`, `cycle_branch_needs_the_P_norm`), `theories_native/NormalSigmaMinSpectral.v`
  (los cuatro citados), `BivectorLagrange.v` (los cuatro `lq_*`), `Observacion12KantorovichSandwich.v`,
  `obs6_sigma_surjective`, `asymptotic_tie_when_rotation_spares_a_slow_mode`, `LewinCycleMoveIsFinite.v`
  y las cabeceras de `Proposicion11SigmaBound.v` y `PerturbedBaillonHaddad.v`.
- Existen, en el archivo que nombra la fila, los 77 nombres de Coq de las ocho filas cambiadas del
  Apéndice O. También los 123 de las filas cambiadas de `sources/coq-verification-table.md` y de
  `coq/TEST_SUMMARY.md` (salvo `MVT_cor1`, `R_complete` y `ClassicalChoice`, que son de la biblioteca
  estándar). Los conteos de `Qed` de las filas coinciden con los archivos: 30, 31, 49, 14, 27, 44 y 16.
- Nombres viejos: ningún `corolario2_LQ_*`, `corolario2_A_zero_iff` ni `corolario2_A_nonzero_iff` queda
  en el árbol fuera de `reviews/`. La única copia es `coq/theories/._probe_BivectorLagrange.aux`, un
  residuo de compilación del 2026-09-06, ignorado por `.gitignore` y fuera de git. No hace daño.
- Fuera del paper: volumen 3 (líneas 108–125), las dos notas de `sources/`, `NUCLEO.md`, `README.md`,
  la GUIA y `MAPA_CONCEPTUAL.md`, por grep de cada resultado tocado (Proposición 1, 11, 23(vi), K.14).

Correctos y sin cambios: el enunciado de la Proposición 1 y su Alcance, la Observación 25 y G.13, F.1,
K.14 en prosa salvo la letra $T$, N.1(b), O.1 (axiomas y conteos), las filas de la Proposición 23(vi),
del Teorema 1 y de la Observación 6, y la cota $B(T)$ de `TEST_SUMMARY`. La fila de K.14 limita la
rama del ciclo a $\alpha_{\text{fast}}>0$. Con el $\vert\alpha_{\text{fast}}\beta_{\text{fast}}\vert<1$ de
la Proposición 9, eso ya implica el $a(a+2)<1$ que pide `cycle_branch_needs_the_P_norm`, así que no
falta ninguna hipótesis. `planar_game_tracking` sólo pide $ab<1$. Por eso «en la rama del ciclo», sin
más, es verdad en N.1(a) y en la fila del Teorema 1.

## Errores

Recuento: 0 altas, 3 medias, 10 bajas.

### W1 — media — paper.md:6615 (fila de la Observación 12: la cota con claves cualesquiera no es «la misma»)

Texto: «Con claves cualesquiera la misma cota vale para $\Vert\delta_{i^\star}\wedge w\Vert$».

`kantorovich_onehot_sandwich` da $d_{\min}\sqrt{m-1}\Vert\cdot\Vert\le K\le d_{\max}\sqrt{m-1}\Vert\cdot\Vert$.
`kantorovich_bivector_sandwich` da $d_{\min}\Vert\cdot\Vert\le K\le d_{\max}\sqrt{m-1}\Vert\cdot\Vert$:
la cota de abajo pierde el factor $\sqrt{m-1}$. `TEST_SUMMARY.md:269` lo dice bien; la fila del paper no.

Reemplazo: «Con claves cualesquiera la distancia queda entre $d_{\min}$ y $d_{\max}\sqrt{m-1}$ veces
$\Vert\delta_{i^\star}\wedge w\Vert$, que ya no es el grado 2 agregado (`kantorovich_bivector_sandwich`).»

### W2 — media — paper.md:6435–6436 (N.2, ítem 2: se cae la hipótesis de continuidad)

Texto: «En el campo medio determinista la distancia de trayectorias, en cualquier tablero, la acota».

`stl_trajectory_rate` pide `Q_cont`. G.11, F.1 y la fila de la Proposición 1 la escriben, y
`stl_bad_encoder_breaks_the_limit` muestra que sin ella el límite falla. Ésta es la única de las cuatro
reformulaciones que la omite. Es la misma clase que el informe de coherencia del 2026-10-15: una
reformulación que pierde una hipótesis.

Reemplazo: «En el campo medio determinista, con una codificación continua con radio común, la distancia
de trayectorias en cualquier tablero la acota el Apéndice G.11 a toda $T$ chica.»

### W3 — media — volumen-3-identidad-y-cultura.md:121–122 (y paper.md:74–75, 893: la contracción sola no basta)

Texto (volumen 3): «Si el estado vuelve con una contracción uniforme, mover, lo que se aprende».

La Observación 26 pide $q:=c_\Psi+\varepsilon LL_*<1$, no sólo $c_\Psi<1$. `LewinCycleMoveIsFinite.v`
toma $q<1$ para `lewin_move_is_finite`. Con una contracción lenta y un paso lento grande, $q\ge1$ y la
cota se pierde. V12 convirtió la contracción en la condición de las dos conclusiones, pero la frase sigue
sin el paso lento. El §1 del paper (líneas 74–75) dice lo mismo, y la línea 893 llama a la contracción
«la hipótesis que carga el peso».

Reemplazo (volumen 3): «Si el estado vuelve con una contracción uniforme, y las reglas aprenden despacio
frente a esa vuelta, mover, lo que se aprende mientras vuelve, es una cantidad finita y acotada por un
múltiplo de ese empujón.»

Reemplazo (paper.md:74–75, con la firma del autor): «si el estado vuelve con una contracción uniforme y
las reglas aprenden despacio frente a ella, lo que se mueve queda acotado por cuánto se lo sacó del
equilibrio (Observación 26).»

Reemplazo (paper.md:893, con la firma del autor): «La hipótesis que carga el peso es la contracción
uniforme, la estabilidad rápida del Apéndice K.4, con un paso lento chico frente a ella ($q<1$).»

### W4 — baja — paper.md:6356 (título de N.1(a): $\Vert\cdot\Vert_P$ sin definir)

Texto: «también en la rama del ciclo de la Proposición 9, con la norma $\Vert\cdot\Vert_P$ explícita».

$P$ es la persona en todo el paper. La $P$ de Lyapunov sólo se define en K.14, unos 1.300 renglones antes,
y N.1 no la nombra. Un lector de N lee «la norma de la persona».

Reemplazo: «(⊢ con cualquier arranque rápido, también en la rama del ciclo de la Proposición 9, con una
norma adaptada explícita; ver Apéndice O).»

### W5 — baja — paper.md:5068–5069 y 6619 (la letra $T$ es la temperatura)

Texto: «coordenadas $y=Tx$, con $T$ el factor de Cholesky de $P$, se aplica».

$T$ es la temperatura de la Definición 1, y K.14 trata el juego lento, donde la temperatura sigue
presente. La fila de K.14 tiene además dos $T$ distintas en tres frases: «con $T=P^{1/2}$» y «Su factor
de Cholesky $T$». La $\mathcal T$ caligráfica no se usa en el paper. Las tablas de `sources/` y
`TEST_SUMMARY` copian el nombre del `.v`, y ahí puede quedar.

Reemplazo (5068–5069): «En las coordenadas $y=\mathcal Tx$, con $\mathcal T$ el factor de Cholesky de $P$
($\mathcal T^\top\mathcal T=P$), se aplica el teorema, con constantes que cambian por $\Vert\mathcal T\Vert$
y $\Vert\mathcal T^{-1}\Vert$ (Apéndice O).»

Reemplazo (6619): poner $\mathcal T$ en lugar de $T$ en «$y=Tx$», «$\Vert T\Vert$ y $\Vert T^{-1}\Vert$», «con
$T=P^{1/2}$» y «Su factor de Cholesky $T$ da $\Vert x\Vert_P=\vert Tx\vert$». Cambiar también «con
$T=P^{1/2}$ es la norma» por «con cualquier $\mathcal T^\top\mathcal T=P$ es la norma».

### W6 — baja — paper.md:6578 (fila de la Proposición 11: «Ésa es la forma $1-\rho$»)

Texto: «se alcanza (`nsm_sigma_attained`). Ésa es la forma $1-\rho$. Sin normalidad».

$\min_i\vert1-\lambda_i\vert$ no es $1-\rho$: es al menos $1-\rho$, como dice el enunciado de (ii).
Además, `normal_sigma_min_spectral` pide $r\le1$. Con $\rho>1$, $\sigma=1-\rho$ no da `HKlow`, porque
$(1-\rho)^2$ crece. La estabilidad rápida da $\rho<1$, pero la fila no lo dice.

Reemplazo: «se alcanza (`nsm_sigma_attained`), y es al menos $1-\rho$. Sin normalidad la cota falla
(`normality_is_needed`). Con $\rho\le1$, que da la estabilidad rápida, la conclusión nativa es, con
$\sigma=1-\rho$, la hipótesis `HKlow` de `Proposicion11SigmaBound.v`, término a término.»

### W7 — baja — paper.md:2223 (G.11: «no convergen» dice más que el contraejemplo)

Texto: «pasos. Sin esa continuidad no convergen: con una extensión discontinua y la regla».

`stl_bad_encoder_breaks_the_limit` exhibe un codificador discontinuo que rompe el límite. No prueba que
todo codificador discontinuo lo rompa. La fila dice bien «La continuidad es necesaria» con el ejemplo.

Reemplazo: «Sin esa continuidad pueden no converger: con una extensión discontinua y la regla
identidad, la trayectoria blanda queda bajo $1/2$ al segundo paso, a toda $T>0$, mientras la dura vale $1$.»

### W8 — baja — paper.md:6629 (fila de la Proposición 1: «ese radio» sin tolerancia)

Texto: «con un mismo radio para todos y la distancia del supremo sobre las celdas, una vez».

`Q_cont` da un radio por cada tolerancia, y `stl_trajectory_rate` usa la de $1/4$. «Ese radio» no dice
cuál. G.11 sí lo dice, con $r_{\mathrm{enc}}$.

Reemplazo: «Para toda codificación de tableros reales que extienda la one-hot y sea continua en los
tableros del alfabeto, con un mismo radio para todos en la distancia del supremo sobre las celdas, sea
$r_{\mathrm{enc}}$ el radio que deja cada consulta a menos de $1/4$ del código one-hot. Una vez que
$2m\sum_i\vert V_i\vert\,e^{-1/(2T)}$ cae bajo $r_{\mathrm{enc}}$, la trayectoria blanda queda a esa distancia
de la dura en todo paso y toda celda (`stl_trajectory_rate`).»

### W9 — baja — paper.md:6619 (fila de K.14: «se suma … sin sumas»)

Texto: «la cola geométrica del residual rápido, $(1-\tfrac c2\eta)^kd_0$, se suma por inducción, sin sumas».

La frase se contradice. El `.v` dice «by induction, without sums», o sea, sin sumas finitas explícitas.

Reemplazo: «la cola geométrica del residual rápido, $(1-\tfrac c2\eta)^kd_0$, se acota por inducción, sin
escribir la suma (`kss_forced_gronwall`).»

### W10 — baja — paper.md:6603 (fila del Corolario 3: falta el eslabón $A=0\iff B_A=0$)

Texto: «con $A=0$ syss $\beta_{\text{fast}}-\alpha_{\text{fast}}=-2$ (`lq_bivector_value`, …, `lq_bivector_zero_iff`)».

`lq_bivector_zero_iff` enuncia $B_A=0\iff c_0-a_0=-2$, no $A=0$. El paso de $B_A$ a $A$ es
`lq_antisym_nonzero_iff`, que el renombre creó y la fila no cita.

Reemplazo: «… (`lq_bivector_value`, `lq_antisym_is_iota_bivector`, `lq_antisym_nonzero_iff`,
`lq_bivector_zero_iff`).»

### W11 — baja — sources/coq-verification-table.md:51 (fila del Corolario 3: frase vieja tras el renombre)

Texto: «los nombres internos ('corolario2_*') son numeración *antigua*, previa a la renumeración».

Después de V16 ningún nombre del archivo empieza con `corolario2_`. Además, `coq/README.md` no contiene
«Corolario 2» ni `BivectorLagrange` (grep vacío), así que la cola de la frase también es falsa.

Reemplazo: «los nombres internos se renombraron a `lq_*` el 2026-11-26; antes llevaban la numeración
vieja `corolario2_*`, previa a la renumeración de 2026-08-07, y de ahí que faltara la fila.» Hay que
borrar la frase sobre `coq/README.md`.

### W12 — baja — NUCLEO.md:141 (Proposición 11: «parcialmente cerrado» quedó viejo)

Texto: «el margen de contracción de la capa rápida (parcialmente cerrado). A `m=2`:».

La fila del Apéndice O marca ahora la Proposición 11 ⊢ en sus tres partes, con la forma $1-\rho$ en el
bloque nativo. NUCLEO dice lo contrario.

Reemplazo: «el margen de contracción de la capa rápida (⊢ entera; para `D_xF` normal, `σ_min ≥ 1−ρ` en
el bloque nativo). A `m=2`:».

### W13 — baja — coq/TEST_SUMMARY.md:267 (la hipótesis se lee como consecuencia)

Texto: «lee tableros reales, así que el codificador extiende la one-hot y es continuo».

Por el «así que», la continuidad parece derivada. Es una hipótesis (`Q_onehot`, `Q_cont`).

Reemplazo: «Iterar la atención blanda lee tableros reales, así que el teorema pide un codificador que
extienda la one-hot y sea continuo en los tableros del alfabeto, con un radio común (`Q_cont`).»

## Sin hallazgo, verificado

- Observación 25 y G.13: las dos lecturas de $\vert\lambda\vert$, el radio espectral y la tasa que acota
  órbitas, salen de que $w$ es autovector. La cota $\vert\lambda\vert\ge1-\eta m_G$ vale sin $\eta m_G<1$,
  así que no se cayó la hipótesis de `asymptotic_tie_when_rotation_spares_a_slow_mode`.
- Fila de la Proposición 23(vi): $r_C$ coincide con la tabla de símbolos, y $2\mu>R_e^4$ coincide con
  `R4 < 2 * mu`. `rqe_second_moment_runaway_composed` pide $r\le\Vert e_i\Vert^2$, y la fila lo dice.
- Notas de `sources/`: el contraejemplo da $\gamma_{\max}=2$ y $\vert\lambda\vert=1-\eta$, o sea un producto
  $2\eta\ge\tfrac{\sqrt{13}}2\eta$. La cota es correcta.
- Cabeceras de `Proposicion11SigmaBound.v` y `PerturbedBaillonHaddad.v`: sólo cambió el comentario, que
  ya no nombra K.13 y coincide con el nativo.
