# Aplicado — cuarta pasada: 18-verificacion-3 (2026-11-26)

Fuente: `18-verificacion-3.md` (W1–W13, 3 medias y 10 bajas). Firma del autor: «fix them all from
root cause, double check before edit», que incluye las dos frases del paper de W3. Cada hallazgo se
encontró por su texto y se verificó contra el `.v` que cita antes de editar. Los trece se confirmaron;
ninguno se rechazó.

## Lo que cambió para el lector

Ninguna marca del Apéndice O cambia. Tres reformulaciones recuperan una hipótesis que habían perdido:
la continuidad del codificador (N.2), el paso lento chico de la Observación 26 (§1, su lectura, volumen
3) y $\rho\le1$ en la Proposición 11. Una cota que se decía «la misma» se escribe como es (Observación
12). La letra del factor de Cholesky deja de ser $T$, la temperatura, y queda declarada en el Apéndice A.

## W1–W13

| Hallazgo | Decisión | Verificación y razón; antes → después |
|---|---|---|
| W1 | aplicado | `kantorovich_bivector_sandwich`: `rmin * sqrt(wsq…) <= K <= rmax * sqrt(INR n) * sqrt(wsq…)`, sin $\sqrt{m-1}$ abajo; `kantorovich_onehot_sandwich` lo tiene en los dos lados. «la misma cota vale para» → «la distancia queda entre $d_{\min}$ y $d_{\max}\sqrt{m-1}$ veces». |
| W2 | aplicado | `stl_trajectory_rate` destruye `Q_cont (1/4)` en su primera línea. N.2 ítem 2: «En el campo medio determinista la distancia de trayectorias, en cualquier tablero, la acota» → «En el campo medio determinista, con una codificación continua con radio común, la distancia de trayectorias en cualquier tablero la acota». Clase: F.1 («En el campo medio determinista, con una codificación continua con radio común…»), G.11 y la fila ya la tenían. |
| W3 | aplicado (paper con firma, volumen 3) | `LewinCycleMoveIsFinite.v`: `lewin_q := rho + eps * L * Ls`, `Hypothesis lewin_small_coupling : lewin_q < 1`, que `lewin_move_is_finite` usa. §1: «si el estado vuelve con una contracción uniforme, lo que se mueve…» → «… también tiene forma. Si el estado vuelve con una contracción uniforme y las reglas aprenden despacio frente a ella, lo que se mueve…» (la frase se partió en dos: con el agregado pasaba de 40 palabras y rompía `test_paper_body_cadence_does_not_get_worse`). Lectura de la Observación 26: «…del Apéndice K.4.» → «…del Apéndice K.4, con un paso lento chico frente a ella ($q<1$).» Volumen 3: se reescribió sin «reglas», porque la guarda de términos (`test_series_symbols.py`) no registra «regla» en el volumen 3, que habla de «un aprendizaje»: «Mover es lo que se aprende mientras el estado vuelve. Si vuelve con una contracción uniforme, y el aprendizaje es lento frente a esa vuelta, mover es una cantidad finita y acotada por un múltiplo de ese empujón.» Clase: N ítem 13, la fila de O y `sources/coq-verification-table.md:177` ya dicen $q<1$ o no dan la condición. |
| W4 | aplicado | N.1(a) no define $P$, y $P$ es la persona. «con la norma $\Vert\cdot\Vert_P$ explícita» → «con una norma adaptada explícita». |
| W5 | aplicado, con declaración | Ninguna letra latina suelta está libre: $R$, $U$, $Y$, $W$, $Q$, $L$, $S$, $G$, $X$ ya tienen uso en el paper (conteo por grep). $\mathcal T$ tenía 0 apariciones. Se usa $\mathcal T$ y se declara en la fila de $T$ del Apéndice A: «· Nota: el horizonte … es $t_f$, no $T$» → «…, no $T$, y el factor de Cholesky de su norma adaptada es $\mathcal T$». K.14 en prosa: «$y=Tx$, con $T$ el factor de Cholesky de $P$» → «$y=\mathcal Tx$, con $\mathcal T$ el factor de Cholesky de $P$ ($\mathcal T^\top\mathcal T=P$)», y $\Vert\mathcal T\Vert$, $\Vert\mathcal T^{-1}\Vert$. Fila de K.14: las cuatro $T$, y «con $T=P^{1/2}$» → «con cualquier $\mathcal T^\top\mathcal T=P$». Verificado: `cholesky_closed_form` da $\sum_iT_{i0}^2=P_{11}$, …, o sea $\mathcal T^\top\mathcal T=P$. Las tablas de `sources/` y `TEST_SUMMARY` siguen con el nombre del `.v`. |
| W6 | aplicado | `normal_sigma_min_spectral (y) : Rle r 1 -> …`. «se alcanza (`nsm_sigma_attained`). Ésa es la forma $1-\rho$.» → «se alcanza (`nsm_sigma_attained`), y es al menos $1-\rho$.»; «La conclusión nativa es» → «Con $\rho\le1$, que da la estabilidad rápida, la conclusión nativa es». |
| W7 | aplicado | `stl_bad_encoder_breaks_the_limit` es un ejemplo. G.11: «Sin esa continuidad no convergen» → «Sin esa continuidad pueden no converger». |
| W8 | aplicado, con un retoque | `Q_cont` da un radio por tolerancia; `stl_trajectory_rate` usa $1/4$. Texto de la revisión, salvo el final: «queda a esa distancia de la dura» → «queda a no más de esa cota de la dura», porque con $r_{\mathrm{enc}}$ en la frase «esa distancia» podía leerse como el radio. |
| W9 | aplicado | Cabecera de `ConstantStepTrackingSharp.v`: «Without sums, the induction runs on…». «se suma por inducción, sin sumas» → «se acota por inducción, sin escribir la suma». |
| W10 | aplicado | `lq_bivector_zero_iff : B_A = 0 <-> c0 - a0 = -2`; `lq_antisym_nonzero_iff : mkMat2 0 A12 A21 0 <> mzero <-> B_A <> 0`. Se agregó `lq_antisym_nonzero_iff` a la fila del Corolario 3. Clase: la misma lista en `sources/coq-verification-table.md:51` tampoco lo citaba; agregado también ahí. |
| W11 | aplicado | `grep -n "Corolario\|BivectorLagrange\|corolario2" coq/README.md`: vacío, así que README no documenta nada de esto. `grep corolario2_` en `coq/`, `sources/`, `manuscript/`: sólo quedaba la frase misma. «los nombres internos ('corolario2_*') son numeración *antigua* … `coq/README.md` ya documenta esto como "Corolario 2 en el caso LQ" (mismo desfase de numeración)» → «los nombres internos se renombraron a `lq_*` el 2026-11-26; antes llevaban la numeración vieja `corolario2_*`, previa a la renumeración de 2026-08-07, y de ahí que faltara la fila.» |
| W12 | aplicado | La fila de la Proposición 11 marca ⊢ (i)–(iii). NUCLEO: «(parcialmente cerrado). A `m=2`:» → «(⊢ entera; para `D_xF` normal, `σ_min ≥ 1−ρ` en el bloque nativo). A `m=2`:». Única aparición. |
| W13 | aplicado | `Q_onehot` y `Q_cont` son `Hypothesis` del `Section`. TEST_SUMMARY: «así que el codificador extiende la one-hot y es continuo» → «así que el teorema pide un codificador que extienda la one-hot y sea continuo». |

## Pruebas

- `/usr/bin/python3 analysis/counts.py`: código 0.
- `/usr/bin/python3 -m pytest $(grep -lE "paper\.md|PAPER|TEST_SUMMARY|coq-verification-table|volumen|NUCLEO" tests/test_*.py) -q -p no:cacheprovider --deselect …site_pdfs… --deselect tests/test_coq_native_build.py --deselect tests/test_coq_check.py`:
  primera corrida 3 rojas, todas por el texto nuevo: una frase de §1 de más de 40 palabras
  (`test_paper_body_cadence_does_not_get_worse`, `test_the_prose_gets_no_noisier`) y «reglas» en el
  volumen 3 (`test_every_term_keeps_its_meaning_or_names_the_change`). Se arreglaron cortando la frase y
  reescribiendo la del volumen; ningún techo se tocó. Segunda corrida: 400 pasan, 1 deselect.

## Pendiente para la sesión principal

Nada. No se tocó ningún `.v` ni ninguna prueba.

## Pasajes escritos

- `manuscript/paper.md`, §1: «—descongelar, mover, recongelar— también tiene forma. Si el estado vuelve…»
- `manuscript/paper.md`, lectura de la Observación 26: «La hipótesis que carga el peso es la contracción uniforme…»
- `manuscript/paper.md`, Apéndice A, fila de $T$: «· Nota: el horizonte del teorema de *tracking*…»
- `manuscript/paper.md`, G.11: «pasos. Sin esa continuidad pueden no converger…»
- `manuscript/paper.md`, K.14: «coordenadas $y=\mathcal Tx$, con $\mathcal T$ el factor de Cholesky…»
- `manuscript/paper.md`, N.1(a): «**(a) Pasos constantes — cerrado condicional en horizonte finito…»
- `manuscript/paper.md`, N.2 ítem 2: «En el campo medio determinista, con una codificación continua…»
- `manuscript/paper.md`, Apéndice O, fila de la Proposición 11: «Sobre $\mathbb C$, el mínimo…»
- `manuscript/paper.md`, Apéndice O, fila del Corolario 3: «la existencia y unicidad de $B_A$…»
- `manuscript/paper.md`, Apéndice O, fila de la Observación 12: «Con claves cualesquiera la distancia queda entre…»
- `manuscript/paper.md`, Apéndice O, fila de K.14: «Con arranque rápido fuera del equilibrio…», «También vale en coordenadas lineales $y=\mathcal Tx$…», «Su factor de Cholesky $\mathcal T$…»
- `manuscript/paper.md`, Apéndice O, fila de la Proposición 1: «Para toda codificación de tableros reales…»
- `manuscript/volumen-3-identidad-y-cultura.md`, §5: «Mover es lo que se aprende mientras el estado vuelve…»
- `sources/coq-verification-table.md`, fila del Corolario 3: «`BivectorLagrange.v` (`lq_bivector_value`…» y «los nombres internos se renombraron a `lq_*`…»
- `NUCLEO.md`, retroalimentación pura: «(⊢ entera; para `D_xF` normal…»
- `coq/TEST_SUMMARY.md`, `Proposicion1TrajectoryLimit.v`: «Iterar la atención blanda lee tableros reales, así que el teorema pide…»
