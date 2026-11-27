src: prueba cruzada de γ_max(1−|λ|_lenta)=η en el Lewin-former (Ap. J), 2026-09-12, que
     terminó encontrando un artefacto del detector espectral del instrumento.
title: El Lewin-former tiene d−1 autovalores a ~1e-7 de 1 (las componentes de la cultura
       ortogonales a la identidad son casi conservadas); las lecturas espectrales de Ap. J
       NO estaban contaminadas (verificado: |mult−1| ≥ 4e-4 en 13/13, guarda nueva), pero el
       punto fijo del instrumento es una casi-variedad, y el producto de libertades NO vale en
       él (no es monótono ni normal). Un artefacto de MI propio chequeo, registrado.
o/: Claude Code (sesión 2026-09-12)

> **Corrección (2026-11-25, lectura lineal en relevo).** La igualdad $\gamma_{\max}(1-|\lambda|_{\text{lenta}})=\eta$ llama «multiplicador del modo más lento» a $1-\eta\mu$, y eso vale sólo si la rotación anula un modo lento. En general el producto con la tasa asintótica puede pasar del paso: con $DG=\begin{pmatrix}1&3/2\\0&1\end{pmatrix}$ es $\mu=1/4$, todo autovalor del paso vale $1-\eta$ y, con $0<\eta\le1$, el producto es $\ge\tfrac{\sqrt{13}}{2}\eta$. Lo que vale siempre es el lazo con la contracción de un paso $c$: $c\ge1-\eta\mu$ y $\gamma_{\max}(1-c)\le\eta$ (`OneStepContractionTiesTheFreedoms.v`). La Observación 25 del paper ya lo dice así. Lo que sigue es el registro de la sesión del 2026-09-12, sin reescribir.

## 1. Qué se buscaba

`sources/libertad-de-meta-encuentra-a-la-continuacion-2026-09-12.md` predice
$\chi_{\max}=\eta/(1-\rho_{\text{lenta}})$ para el juego saciado. La prueba cruzada natural es el
instrumento de Ap. J, donde γ y $|\lambda|$ se miden por separado.

## 2. Qué apareció primero: $\sigma_{\min}(I-J)\approx0$

En el estado asentado del instrumento, $I-J$ es casi singular: **15 de 32 autovalores de $J$
están a $\sim10^{-7}$ de 1** ($d=16$). Razón, en `runtime_state`: la cultura $e$ sólo se mueve a
lo largo de la dirección de identidad de $P$ ($e'=e+\eta\,\dot u\,\mathrm{id}_p$); sus $d-1$
componentes ortogonales son conservadas por la propia actualización de $E$ y sólo entran en $P$
por el tirón débil $\eta\mu'(e-p)$. El «punto fijo» del instrumento es una **casi-variedad** de
dimensión $d-1$; su respuesta lineal a lo largo de ella es enorme ($\eta/\sigma_{\min}\sim10^8$)
y no significa nada. Pasada la saturación ($u=\mathrm{cap}$, `clamp`) esos autovalores valen
exactamente 1: **mi primer chequeo encontró «15 exactamente 1» porque yo mismo había
sobre-asentado el estado hasta el clamp** — un artefacto del chequeo, no del instrumento
(regla del 09-06: validar el detector contra una muestra leída a mano antes de que su salida
sea una recomendación; aquí la muestra fue el propio estado de `run()`).

## 3. ¿Estaban contaminadas las lecturas de Ap. J? No — verificado

`neutral_multiplier` y el residuo espectral eligen el autovalor **más cercano** a la
predicción. Cerca de $R_0=1$ el cúmulo casi-unitario es el segundo vecino (el «margen
espectral» de 4.1e-4 en λ′=0.9 es exactamente $|1-\text{pred}|$), pero en los 13 registros
$|\text{mult}-1|\ge4\cdot10^{-4}\gg10^{-7}$ y el residuo es menor que esa distancia: la lectura
fue siempre el modo de transmisión. Los barridos regenerados con la exclusión de unos exactos
(`nontrivial_eigs`) son **idénticos** dígito a dígito. Guarda nueva:
`test_spectral_reading_is_not_a_near_unit_mode`. Caveat que faltaba en J: el punto fijo del
instrumento es una casi-variedad y la estabilidad rápida local no vale para él; un instrumento futuro debe
hacer decaer $e_\perp$ (que $\mu'$ actúe sobre toda la cultura, no sólo sobre $u$).

## 4. La prueba cruzada, honesta

El instrumento no es monótono ni normal (no es un flujo de gradiente): la desigualdad
$\chi\le1/\mu$ no aplica (μ no es positivo) y la identidad $\chi_{\max}=\eta/\sigma_{\min}(I-J)$
es la respuesta lineal exacta sólo sobre el subespacio no trivial. Medido en tres
configuraciones (empujón constante al campo de $P$, $\|f\|=10^{-3}$):

| λ′ | $R_0$ | $\rho_{\text{lenta}}$ (no trivial) | $\chi$ medida | $\eta/(1-\rho_{\text{lenta}})$ | cociente |
|---|---|---|---|---|---|
| 1.2 | 1.34 | 0.9910 | 2.22 | 5.59 | 0.40 |
| 1.5 | 1.67 | 0.9822 | 2.21 | 2.81 | 0.78 |
| 3.0 | 3.30 | 0.9759 | 2.20 | 2.07 | 1.06 |

**El producto de libertades no vale en el instrumento** (cocientes 0.4–1.06 con $\rho_{\text{lenta}}$ el
modo no trivial más lento; 1.06 viola la cota que sería teorema si el mapa fuera monótono;
$\kappa/L=0.29$–$0.44$: el instrumento está lejos de simétrico). Eso no refuta el teorema —sus hipótesis no
se cumplen— pero fija su alcance: $\gamma_{\max}(1-|\lambda|)=\eta$ es propiedad de los juegos
monótonos (tipo gradiente), no de cualquier mapa acoplado. Predicción falsable nueva: en un
instrumento **sin** direcciones conservadas y con Jacobiano casi simétrico, el cociente debe
ser 1; en uno con rotación, no.

## 5. Números regenerados de Ap. J

Idénticos a los del 2026-09-11 en las 13 configuraciones (multiplicador, residuo, margen,
tasa): la exclusión no cambia ninguna lectura. Ap. J queda como está, más el caveat de §3.

## 6. Raíz corregida: el instrumento v3 (misma tarde)

`SweepConfig.transverse_decay=True` (`run_sweep.py --v3`): la norma μ′ disuelve también la
cultura ortogonal a la identidad ($e_\perp'=(1-\eta\mu')e_\perp$). Resultado:
- **Cero autovalores cerca de 1** (antes 15 a $10^{-7}$); punto fijo aislado; **la estabilidad rápida local vale**
  para el instrumento v3; y ahora el mapa es **monótono** ($\mu=0.03$–$0.15>0$).
- **Todas las lecturas de Ap. J sobreviven** (13/13): $R_0$, tasa y multiplicador a $<2\cdot10^{-3}$
  de los registrados; los residuos espectrales son iguales o menores (régimen colapsado: de
  $10^{-5}$ a $10^{-7}$); el margen espectral sube de $\sim4\cdot10^{-4}$ a $\ge5\cdot10^{-3}$.
  Guarda: `test_v3_instrument_reproduces_the_recorded_readings`. Ap. J no depende de la
  degeneración.
- **Producto de libertades en v3**: como el mapa ya es monótono, la cota $\chi\le1/\mu$ es
  teorema y se cumple ($\chi=2.3$ vs $1/\mu=6.5$–$30$), pero está lejos de saturarse
  ($\chi\mu=0.08$–$0.36$) porque el instrumento es fuertemente rotacional ($\kappa/L=0.3$–$0.4$):
  exactamente lo que `rotation_costs_goal_freedom_2d` predice — la Reina Roja rotacional cuesta
  libertad-de-meta sin comprar continuación. $\chi/(\eta/(1-\rho_{\text{lenta}}))=0.40,0.79,0.97$.

Recomendación (visto bueno): Ap. J lleva el caveat (casi-variedad del instrumento registrado)
y una frase: «el instrumento v3, con la cultura transversal disolviéndose, reproduce las 13
lecturas a $2\cdot10^{-3}$ con punto fijo aislado» — los números registrados se conservan.
