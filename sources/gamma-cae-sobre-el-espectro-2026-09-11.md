src: PLAN-FALSABILIDAD.md, pregunta abierta 2, trabajada en vivo en la sesión 2026-09-11 sobre
     el instrumento reparado (P1.1) y el teorema `GapObservableClosesTheTwoFreedoms.v`.
title: La lectura del instrumento cae sobre el espectro del mapa acoplado — primera medición
       del proyecto en la que un número leído coincide con un número derivado de un teorema
       propio, sin sistema externo y sin parámetro libre.
o/: Claude Code (sesión 2026-09-11)

## 0. Estado

**Medido, no demostrado.** El teorema es lineal 2×2; la medición es sobre el mapa acoplado
real (no lineal, $2d=32$ dimensiones) linealizado en el estado asentado. Lo que se afirma es
que la predicción del teorema **se cumple en el instrumento** con residuo que escala como se
predijo; no que el teorema esté probado en dimensión general.

Archivos: `tests/test_gamma_hat_on_coupled_spectrum.py` (20 tests, veredicto a priori en el
docstring), `analysis/lewin_former.py` (`coupled_jacobian`, `gap_functional`, columnas
`field_mag`/`spectral_residual`/`spectral_margin` en `RunResult`), `analysis/run_sweep.py`
(las dos tablas regeneradas: `artifacts/lewin_sweep_{lambda,mu}_prime.json`).

## 1. La predicción, declarada antes de medir

`GapObservableClosesTheTwoFreedoms.v` (`a_gap_rate_is_always_a_coupled_eigenvalue`): si la
brecha tiene tasa propia, esa tasa anula el polinomio característico del mapa acoplado.
Contrapositivo (`no_gap_rate_outside_the_spectrum`): ninguna medición de $\gamma$ puede caer
fuera del espectro. Eso convierte al instrumento en algo chequeable **contra sí mismo**:

1. El instrumento lee $\hat\gamma = g\lambda'\,u^* = g\lambda'-\mu'$ del punto fijo no nulo
   de la logística de adopción, con $g=\|b_P\|$ (`mag_fixed_gain`).
2. Linealizar la logística en ese punto fijo da derivada $-(g\lambda'-\mu') = -\hat\gamma$ a
   lo largo de la dirección de identidad; el paso de Euler $e_{t+1}=e_t+\eta\,\mathrm{d}u$
   la convierte en el multiplicador $1-\eta\hat\gamma$.
3. **Predicción**: $1-\eta\hat\gamma$ es un autovalor del Jacobiano medido del mapa
   acoplado completo (`coupled_field`, autograd).

Lo que puede fallar, dicho antes: el mapa **no** es triangular por bloques —$E$ tira de $P$
con ganancia $\eta\mu'$ (`dp = mu'*(e-p)`), y la dirección de identidad $b_P/\|b_P\|$
depende de $p$—, así que la coincidencia es exacta sólo salvo un término de acoplamiento
cruzado, que debería **decrecer con $\mu'$**. Y la identificación sólo es inequívoca donde el
autovalor de adopción se separa del cúmulo de deriva de $P$, que vive en
$1-\eta\mu'+\eta\,\mathrm{eig}(D b_P)$: es decir, donde $\hat\gamma$ y $\mu'$ están lejos.

## 2. Lo medido

Régimen establecido, $\lambda'\in\{2,2.5,3\}$, $\mu'\in\{0.05,0.1\}$, `nsteps=300`, semilla 0:

| $(\lambda',\mu')$ | $\hat\gamma$ | residuo al autovalor más cercano | distancia al segundo | cociente | residuo autovector izq. | instrumento ciego ($\lambda'-\mu'$) |
|---|---|---|---|---|---|---|
| (2.0, 0.05) | 0.877 | $1.0\times10^{-4}$ | $3.9\times10^{-2}$ | 390 | $6.8\times10^{-4}$ | $5.4\times10^{-2}$ |
| (2.0, 0.1) | 0.876 | $1.8\times10^{-4}$ | $3.6\times10^{-2}$ | 207 | $1.8\times10^{-3}$ | $5.1\times10^{-2}$ |
| (2.5, 0.1) | 1.120 | $1.8\times10^{-4}$ | $4.9\times10^{-2}$ | 267 | $2.0\times10^{-3}$ | $6.4\times10^{-2}$ |
| (3.0, 0.1) | 1.364 | $1.9\times10^{-4}$ | $6.1\times10^{-2}$ | 323 | $2.1\times10^{-3}$ | $7.7\times10^{-2}$ |

- **Cae sobre el espectro**: residuo $10^{-4}$, 200–400× menor que la distancia al segundo
  autovalor. No es el multiplicador trivial 1 de las direcciones no tocadas:
  $\eta\hat\gamma\in[0.044,0.068]$, 250× el residuo.
- **El gradiente del observable de brecha es autovector izquierdo** del Jacobiano con
  autovalor $1-\eta\hat\gamma$, residuo relativo $\sim2\times10^{-3}$ — instanciación directa
  de `gap_autonomous_iff_left_eigen`. Es un orden más grande que el residuo del autovalor,
  como corresponde (perturbación de autovector = primer orden; de autovalor = segundo).
- **Control negativo**: la lectura del instrumento ciego, $\lambda'-\mu'$, falla el espectro
  por $5$–$8\times10^{-2}$: 300× peor. El test distingue el instrumento reparado del roto.
- **El residuo es el acoplamiento cruzado**: a $\lambda'=2$ fijo, $\mu'=0.5,0.1,0.05$ da
  $3.6\times10^{-3},\,1.8\times10^{-4},\,1.0\times10^{-4}$. Decrece con $\mu'$, como se dijo
  en §1 antes de medir.
- **No vacuidad**: inflar la lectura un 10 % rompe 8 de 13 tests.

**El residuo es lineal en $\eta$** — a $\eta=0.1,0.05,0.025,0.0125$ en $(3.0,0.1)$ da
$3.75,1.88,0.94,0.48\times10^{-4}$, cociente residuo$/\eta=3.8\times10^{-3}$ constante.
Lectura: el residuo del multiplicador es $\eta\cdot\Delta\gamma$, con $\Delta\gamma$
un desvío de **tasa** que no depende del paso. Eso vuelve honesta la comparación: lo que
importa no es el residuo (que $\eta$ achica) sino $|\Delta\gamma|/\hat\gamma$. A norma
baja ($\mu'\le0.1$) es $0.2$–$0.3\,\%$; en las tablas de Apéndice J ($\mu'\ge0.25$) va
del $0.4\,\%$ al $12\,\%$, con el máximo sobre la curva de no distinción. Se agregó como
columna «desvío de tasa» en las dos tablas del paper — la columna «residuo» sola
favorecía al instrumento.

**Seis semillas** en $(3.0,0.1)$: $g\in[0.49,1.18]$ (la magnitud del campo cambia mucho con
la semilla), $\hat\gamma\in[1.36,3.45]$; las seis caen sobre el espectro (residuo
$5\times10^{-6}$–$9\times10^{-4}$, margen 112× a $3.6\times10^4$×); el instrumento
ciego falla por $6\times10^{-3}$–$8\times10^{-2}$ — menos cuanto más cerca de 1 está
$g$, como debe (en $g=1$ los dos instrumentos coinciden). Dos de las seis no cumplen el
criterio de convergencia a 300 pasos y aun así caen sobre el espectro: la restricción es
sobre la linealización en el estado alcanzado, no sobre haber asentado. Tests
`test_residual_is_linear_in_the_step` y `test_reading_lands_on_the_spectrum_across_seeds`
(20 tests en total en el archivo).

**Alcance honesto** (medido, no sólo declarado): en $(\lambda',\mu')=(2.0,0.5)$, donde
$\hat\gamma=0.61\approx\mu'$, el residuo ($3.6\times10^{-3}$) y la distancia al segundo
autovalor ($4.3\times10^{-3}$) son del mismo orden: el autovalor de adopción entró al cúmulo
de deriva y la identificación deja de ser inequívoca. En el régimen colapsado ($u^*=0$,
$\hat\gamma=0$) el `clamp` hace el multiplicador exactamente 1 y la predicción es
consistente pero vacua. Ninguno de los dos se afirma.

## 3. Segundo y tercer orden

**2.º orden — la ambigüedad tiene forma predecible.** El cúmulo de deriva está en
$1-\eta\mu'$; el autovalor de adopción en $1-\eta\hat\gamma$. Se cruzan cuando
$\hat\gamma=\mu'$, o sea $g\lambda'=2\mu'$. Eso es una **curva** en el plano $(\lambda',\mu')$
donde el instrumento no puede distinguir «$E$ adopta la identidad de $P$» de «$E$ tira de
$P$»: los dos canales tienen la misma tasa. Es la versión medible de la no identificabilidad
de la Observación 2, que el archivo Coq ya conecta con la falla de alineación
(`no_gap_transition_function_without_alignment`). En el barrido de Apéndice J la fila
$(2.0,0.5)$ del barrido 1 cae **sobre** esa curva ($g\lambda'=1.11\approx2\mu'=1.0$), y es
exactamente la fila con margen degradado.

**2.º orden — el residuo mide la desalineación.** El teorema dice: alineación ⇔ tasa propia.
El residuo del autovector izquierdo mide cuánto falta para la alineación exacta; el residuo
del autovalor, su efecto sobre la tasa. Ambos son $O(\eta\mu')$: el instrumento está alineado
*hasta* la fuerza socializadora. Con $\mu'\to0$ la brecha es exactamente autónoma — que es el
caso donde el paper puede afirmar $\gamma=1\Leftrightarrow|\lambda|=1$ sin hipótesis.

**3.º orden — se cierra el bucle con la Proposición 3(iv).** §4.4 afirma que en el caso
lineal bilateral $|\lambda_\pm|=\sqrt{|\gamma|}$ y **fuera de él** «la relación general queda
declarada, no derivada». El archivo Coq la deriva bajo alineación (lineal 2×2); esta medición
muestra que la alineación **se cumple numéricamente** en la única instancia *softmax* del
proyecto, con residuo que es el precio de $\mu'$. La frase de §4.4 puede pasar de «declarada»
a «derivada bajo alineación, y la alineación medida en la instancia de §4.6» — pero eso es
integración al paper y va en §5 de este archivo, no aquí.

**Lo que NO cierra.** (i) El teorema sigue siendo 2×2 lineal; subir a $n$ general es
`theories_native/`. (ii) $\Lambda=0$ (pregunta abierta 4) no entra: aquí no hay exponente de
Lyapunov medido, sólo el espectro en un punto. (iii) Un solo instrumento, una semilla.

## 4. Regeneración de las tablas de Apéndice J (P1.1, propagación)

El instrumento reparado cambia las dos tablas: la lectura ya no es $\lambda'-\mu'$ sino
$g\lambda'-\mu'$ con $g\approx0.55$, así que la frontera $|\lambda|=1$ se corrió de
$\lambda'=1.5$ a $\lambda'\approx2.7$ (barrido 1, $\mu'=0.5$) y el barrido 2 se re-especificó
a $\lambda'=3.0$ con $\mu'\in\{0.25,\dots,1.4\}$ (frontera en $\mu'\approx0.65$;
$\mu'=0$ se excluye porque sin norma nada retiene a $P$ —`dp = mu'*(e-p) = 0`— y la adopción
no asienta). Las 13 configuraciones distintas convergen; la identidad
$|\lambda|=g\lambda'u^*$ es exacta a 4 decimales, y $g\lambda'-\mu'$ la predice a
$\le0.0002$ en todas menos $(1.0,0.5)$ ($0.0624$ vs $0.0626$, donde $u^*$ está a un paso del
colapso). Las dos columnas espectrales se leen en cada fila.

## 5. Integración al paper — qué se tocó

- **§4.6 (bloque de estatus y párrafo)**: *replace*. Decía que el acople entra por la
  dirección y la magnitud no participa — cierto del instrumento viejo. Ahora: acople por
  magnitud, $|\lambda|=g\lambda'-\mu'$, y la lectura cae sobre el espectro del Jacobiano
  medido con residuo $10^{-4}$–$10^{-3}$ salvo en la curva $g\lambda'=2\mu'$.
- **§4.4** (`declarada, no derivada`): *replace* de una frase — derivada bajo alineación
  (`GapObservableClosesTheTwoFreedoms.v`) y la alineación medida en §4.6.
- **Apéndice J**: *replace* de la fórmula, de las dos tablas (con columnas $g$, residuo
  espectral, desvío de tasa y margen), párrafo nuevo «Qué la restringe» (predicción y
  modos de fallo declarados antes de las tablas) y «Alcance honesto» reescrito (P0.1 dejó
  una frase exacta para el instrumento viejo y falsa para el nuevo). **Aplicado
  2026-09-11**, junto con §1 (rango del barrido), §6.4 (dos filas) y la tabla detallada
  (dos filas); el lab web `build_lewin_lab.py` gana el deslizador $g$ y lee el JSON
  regenerado.
- **§6.4 / tabla suplementaria**: la teoría nueva `GapObservableClosesTheTwoFreedoms.v`
  pasa a ser citada por el paper, así que necesita fila detallada
  (`test_every_theory_cited_in_the_paper_has_a_detailed_row`).

## 6. Bitácora de verificación

- `tests/test_gamma_hat_on_coupled_spectrum.py` (20) + `tests/test_lewin_former.py` (13): en verde.
- Inyección (lectura ×1.1): 8 failed / 5 passed — el test ve el defecto.
- `ruff check` limpio en los dos módulos tocados.
- Coq: no hay `.v` nuevo en este archivo; el que se instancia
  (`GapObservableClosesTheTwoFreedoms.v`) ya estaba en `_CoqProject` y `TEST_SUMMARY.md`.
