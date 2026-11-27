# Aplicado: tramos 09 y 10 (paper.md, Apéndice K.14 a Apéndice L)

Aplicador de `09-K14-K26.md` y `10-L.md`, 2026-11-26. Texto: de «### K.14» hasta antes de «## Apéndice M.»,
más los pasajes del cuerpo y de otros apéndices que repetían un hallazgo de estos tramos: §6.2 (la
predicción sobre GAN), la Proposición 3(iv) y su G.6, K.5 y una cláusula de F.4. Cada hallazgo se buscó
por su texto y se verificó antes de editar. Se abrieron B.3, el Hecho 5, el Teorema 1, la Proposición 7,
la Observación 6 (ya corregida por el tramo 07), la Observación 9, la Definición 3, K.3 y F.4. En Coq se
leyeron las hipótesis de `ReducedObjectiveUniqueBelowThreshold.v` (`Hqs`) y `rso_runaway` /
`rso_second_moment_runaway` de `ReducedSlowObjectiveIsConvex.v`. Copia previa del paper en el scratchpad de
la sesión.

**Cuenta**: 50 aplicados, 4 aplicados en parte, 3 rechazados, 5 diferidos.

## La alta: el bivector y el iterado (10-A1)

Verificada a mano. El juego de la Definición 7 es el iterado $\theta_{k+1}=\theta_k-\eta_sg$. Linealizado, cada
modo contrae syss $\eta_s<2\,\mathrm{Re}\,\lambda/\vert\lambda\vert^2$ (B.3). Con $S_J=I$ y $\eta_s=\tfrac12$:
$\omega=0$ da $\lambda=1$ y factor $\tfrac12$; $\omega=2$ da $\lambda=1\pm2i$ y $\vert1-\tfrac12(1\pm2i)\vert^2=1{,}25$.

Dónde estaba y qué quedó:

- «Continuo vs. discreto»: la frase «El bivector nunca perjudica en el juego lento de reglas a $m=2$» se
  reescribió en un párrafo propio que separa ecuación e iterado y nombra el contraejemplo.
- Proposición 12: el enunciado pide las hipótesis del Teorema 1, dice «para la ecuación lenta», y (a)
  lleva «en la ecuación lenta».
- Verificación lineal-cuadrática de la 12: «la ecuación lenta de la Proposición 9 sólo pierde la
  estabilidad al cruzar $\mathrm{tr}\,S_J=0$ (en tiempo continuo …; para el iterado, ver …)».
- §6.2, la predicción sobre GAN: una frase nueva pide el paso menor que $2\,\mathrm{Re}\,\lambda/\vert\lambda\vert^2$
  en cada modo y dice que a paso fijo la rotación puede impedir la convergencia.
- Barrido: «nunca desestabiliza», «nunca perjudica», «giroscóp» en todo el paper, los volúmenes, README y
  la guía. La fila de la tabla de §6 sobre el retardo (línea ~992) es otro objeto y está bien.
  `NUCLEO.md` ya decía «en el iterado a paso $\eta_s$ sí puede».

## Tramo 09 (K.14–K.26)

| Hallazgo | Decisión | Razón | Antes → después |
|---|---|---|---|
| A1 contracción euclídea en el ciclo | aplicado en parte | verificado: la parte simétrica de $M-I$ tiene autovalor $\vert\alpha+1\vert-1$ con $\beta=\alpha+2$. Es positivo sólo con $\alpha\beta>0$ ($\alpha>0$ o $\alpha<-2$); con $\alpha\in(-2,0)$ el paso sí contrae en la norma euclídea. El hallazgo decía «la rama del ciclo» entera | + «con $\alpha\beta>0$ en la rama del ciclo … no contrae en la norma euclídea. Contrae en las coordenadas $y=P^{1/2}x$ … constantes que cambian por el número de condición de $P^{1/2}$» |
| A2 corolario sin arranque en equilibrio | aplicado | verificado: el término de arranque entra como $\eta_sL_g\Vert\delta_k\Vert$; la cola geométrica suma $\le\eta_sL_gd_0\cdot2/(c\eta)$, por Gronwall por $e^{L_{\bar g}t_f}$ | teorema: + la cota sumada, que se apaga, y la mecanizada, que no; corolario: «Con el arranque rápido en equilibrio, o fuera de él con la cota sumada de arriba» |
| A3 K.21 no llega a $A$ | aplicado | verificado a mano el paso $D_\theta\tilde x^*=yw^\top\Rightarrow\Sigma=uw^\top$; con rango $m$, el régimen (como dice ahora la Observación 6) | + párrafo final de K.21 |
| A4 Proposición 23(vi) sin existencia | aplicado | `Hqs : forall Th, rso_eq … (qs Th)` en el `.v`. Se pide el origen en el **interior** del casco: da la consulta de equilibrio, única (K.13, también con *prior*), y hace verdadero el «$\succ0$» del enunciado | enunciado: + «y el origen en el interior del casco convexo de las regiones —para que la atención de equilibrio exista (Apéndice K.13)—»; K.26: + «El mínimo en $q$ existe y es único porque …» |
| A5 tercer teorema, estabilidad local | aplicado | el primero pide los iterados rápidos en la bola; el tercero no | enunciado y demostración: «con los iterados rápidos en la bola donde vale la contracción», «la estabilidad rápida global reemplazada por la local más …» |
| A6 quién necesita $a=1$ | aplicado | Definición 3: $\gamma=u'(v)$; en $u_{t+1}=cv_t+u_0$ es $c$ para todo $a$ | Proposición 3(iv): «La curva de reacción del entorno tiene pendiente $\gamma=c$, para todo $a$. Si además … ($a=1$), $\vert\lambda_\pm\vert=\sqrt{\vert\gamma\vert}$»; G.6 igual; K.24: + «con $\alpha_{\text{fast}}=0$ la capa rápida no tiene la lectura $\vert\lambda\vert=\sqrt\gamma$ …» |
| A7 el testigo escalar gira | aplicado | espectro $0{,}25\pm1{,}39i$ | + 1 frase en K.24 |
| A8 valor medio y $O(\eta_s^2)$ | aplicado | la contracción y la Lipschitz de $x^*$ dan la cota sin resto | «el teorema del valor medio … $+O(\eta_s^2)$» → «la contracción del paso rápido y la Lipschitz de $x^*$ … sin resto» |
| A9 signo de $\Delta g_k$ | aplicado | | $+\eta_s\Delta g_k\to-\eta_s\Delta g_k$ |
| A10 separación de escalas como límite | aplicado | la cota es de pasos fijos | «$\eta_s/\eta\to0$» → «$\eta_s/\eta\le c/(2L_{x^*}L_g)$, y la cota no pasa de $r_\theta$» |
| A11 «casi segura», «genéricamente» | aplicado | iterado determinista; sin teorema de genericidad | «Convergencia casi segura» → «Convergencia»; «genéricamente orbita» → «puede quedar orbitando»; la vía de Lyapunov da una vecindad |
| A12 K.16(iii) | aplicado | el ejemplo de K.15 da el término extra no nulo | + la fórmula y el ejemplo |
| A13 «el recíproco es el contrapositivo» | aplicado | | → «$\mathrm{Im}\,\lambda\neq0$ exige $A\neq0$ por la cota de (i)» |
| A14 K.17 | aplicado en parte | exponente $t^{m-1}$; + la tasa tan cerca de $\kappa_0$ como se quiera ($M+\kappa_1I$), hogar de la frase del tramo 06; + (iii) como instancia ($\mathcal F_P=\pm\theta^4/4$). El renombre de $r$ a $\varrho$, rechazado: ligado en la demostración | — |
| A15 K.19(v) sin la clasificación | aplicado | | + 3 frases |
| A16 K.20, dos intervalos | rechazado | el texto ya dice «$\alpha_{\text{fast}}>0$», un ejemplo explícito y verdadero | — |
| A17 orden de los factores en K.21 | aplicado | | $\Delta(I-D_xF)=hD_\theta\tilde F$ → $(I-D_xF)\Delta=D_\theta\tilde F\,h$. La fila de O, pendiente |
| A18 K.23, $R$ y $\sigma$ | aplicado | $R$ era el número de regiones | radio $R\to r$, $k_R\to k_r$, $\sigma=1-\tanh^2(\xi/T)$, cota $(\vert p^*\vert+r)/T$ (`\varrho` no está en la lista de comandos del paper) |
| A19 K.25 sin $W_q$, sólo $R=2$ | aplicado | el enunciado da el umbral con $W_q$ y la covarianza en el origen para $R$ general | + $W_q$, + «fuera de $\vert F'\vert=1$ el criterio es exacto», + el origen con $R$ general |
| A20 K.26(iii) frase rota | aplicado | equivariancia, $J\Omega\theta=\Omega\bar g(\theta^*)=0$, y dónde entran $d\ge2$ y $\theta_X\ne0$ | reescrita |
| A21 $r=\min\Vert e_i\Vert^2>0$ | aplicado | `rso_subgradient` basta: $L$ sube $\ge t\sum_iw_i^*\Vert e_i\Vert^2>0$ | la hipótesis no escrita sale |
| A22 comprobación numérica sin entrada | diferido | el Material suplementario es del tramo 11 | — |
| A23 símbolos | diferido | $\tau_k$, $K$, $c$, $G$, $B$, $D$: cada uno ligado en su sección; renombrar en todo el paper lo prohíbe `APLICAR.md` | — |
| C1 K.5 sin horizonte | aplicado | | $O(\eta_s/\eta+\eta_s)$ → $C(t_f)(\eta_s/\eta+\eta_s)$ en horizonte finito, $C(t_f)$ exponencial |
| C2 «se cierra aquí» | aplicado | | «se cierra aquí en horizonte finito … En horizonte infinito queda abierta (ítem 2)» |
| C3 | aplicado | dentro de A6 | — |
| G1 la misma frase dos veces | aplicado | hogar: la frase anterior | −1 frase |
| G2 cadencia | aplicado | «Qué compra esto» partido en tres párrafos | 0 |

## Tramo 10 (L)

| Hallazgo | Decisión | Razón | Antes → después |
|---|---|---|---|
| A1 bivector e iterado | aplicado | arriba | — |
| A2 K.3 protege a temperatura alta | aplicado | K.3 es de un jugador y amortiguado; en la aditiva $D_pb\to0$ da $D_xF\to I$ | → «Esto no reabre la estabilidad rápida del cableado amortiguado de un jugador … En la recursión aditiva … subir $T$ no protege»; $\alpha\to\omega$ en la entrada antisimétrica |
| A3 Proposición 13 | aplicado en parte | título y «En particular» sobre la ecuación lenta; «Definición 6, leída sobre el flujo»; «la dimensión de la Proposición 9, con un campo lento $C^1$ cualquiera». Rechazado: «$\bar g\in C^1$ sólo en $U$». El enunciado pide la estabilidad rápida, no la local, y con ella el Lema 2 da $C^1$ en todo el plano | título → «a $m=2$, la ecuación lenta no tiene caos acotado; Poincaré–Bendixson» |
| A4 «lineal», 16 contra 8 | aplicado | | título de L.4 y de la 21 «afines»; (ii) «un **carácter con signo** (… en salida $\pm1$ son las 16 reglas afines …, que incluyen las 8 lineales y las 2 constantes)»; «Afín es suficiente»; «balanceadas no afines» (2); LTF «Su expansión de Fourier tiene grado 5». F.4: «llama lineales» → «cubre». Las frases del cuerpo («las reglas lineales se recuperan») son verdaderas y quedan |
| A5 «el bivector fija la tasa» | aplicado | claves opuestas: bivector nulo, $g=2$ | título de la 16 «la brecha de Gram fija la tasa»; (ii) y el párrafo previo: el bivector acota la brecha por debajo, no la fija |
| A6 títulos «Reina Roja» | aplicado | | Corolario 3 «la parte antisimétrica del Jacobiano es un bivector»; Proposición 11 «la parte antisimétrica del Jacobiano del juego es retroalimentación pura» |
| A7 «diverge exactamente» | aplicado | con $D_xF$ normal, $\sigma_{\min}=\min_i\vert1-\lambda_i\vert$ | → «sólo puede crecer sin límite cuando un autovalor … se acerca a $+1$, y su forma gruesa $1/(1-\rho)$ diverge en todo el borde» |
| A8 hipótesis del Teorema 1 | aplicado en parte | en la 12 y el Corolario 4; «ciclo exacto sólo en el caso estrictamente lineal» → «lo deciden los términos no lineales (el primer coeficiente de Lyapunov, si no se anula)». Rechazado: el puntero a la Proposición 7(iv), que sí dice $\mathrm{tr}\,J=\mathrm{tr}\,S_J$ | — |
| A9 cota de Kantorovich sin prueba | aplicado | verificado: Cauchy–Schwarz y la Nota | sale del enunciado de la 15; + 1 frase al final de la Observación 12 |
| A10 Proposición 17 | aplicado | | título «la distancia de Kantorovich de un paso»; $d$ métrica sobre vecindarios, $d_V(V_i,V_j):=d(i,j)$ |
| A11 $\varepsilon(T)$ | aplicado | | «la cota de la Proposición 16» → «la cota de la masa fuera de blanco … de la demostración de la Proposición 16(ii)» |
| A12 condición necesaria de $\langle/s\rangle$ | aplicado | la necesidad es de $d=1$ | + 1 frase antes de la tabla; la celda queda «sin opcionalidad y sin exploración» |
| A13 (sospecha) el intervalo de $n=11$ | aplicado | verificado: cálculo de $T_\rho f$ sobre los 2048 puntos, barrido en pasos de $10^{-5}$. Deja de ser $\rho$-SP exactamente en $(0{,}31292\ldots;\,0{,}54274\ldots)$; el texto excluía $(0{,}5427;0{,}544]$, donde sí lo es | → «$\rho$-SP salvo en un intervalo de extremos $0{,}31292\ldots$ y $0{,}54274\ldots$ (cálculo sobre sus 2048 puntos)» |
| A14 núcleo del Lema 3 | aplicado | | → «$\iota$ manda la base … en la base … de $\mathfrak{so}(m)$» |
| A15 `BivectorDiscreteSchurCohn.v` | aplicado en parte | en el paper, la frase de verificación ya dice «de la identidad y del cruce de $\delta$». El `.v`, pendiente | — |
| A16 símbolos | aplicado en parte | $\alpha\to\omega$ en «Continuo vs. discreto». $e_i$, $\omega$, $m$, $\rho$, $\varepsilon$, $g$, $d$, $N$, $\mathsf A$, $K_T$: ligados en su resultado | — |
| C1 «el criterio», «el umbral» | aplicado | | se escribe la lectura refutada, «sobrevive syss $I[f]<2$»; «A $n=3$ son exactamente las no separables (enumeración)»; «coincide con la separabilidad» |
| C2 «semi-conjugación puntual» | aplicado | pendiente de H.7 | → «una factorización exacta a temperatura finita» |
| C3 conflicto | aplicado | | → «lo que la necesidad y una condición no comparten; aquí la necesidad es una clave, así que mide lo que dos opciones no comparten» |
| C4 frase condicional | aplicado | | «pero si la órbita es acotada, para empezar, sigue …» → «Decidir si una órbita dada es acotada sigue abierto, caso por caso» |
| G1 paréntesis sobre «aislados» | aplicado | | −45 palabras |
| G2 «$n\ge1$; a $n=0$ degenera» | aplicado | | cortado |
| G3 cadencia | aplicado | la 13 bajó con A3, G1 y C4; «Continuo vs. discreto» partido en dos | — |
| F1 «conflicto» es palabra de Lewin | diferido | el lector no verificó la fuente, y la bibliografía no tiene el Lewin de los tipos de conflicto | — |

## Pendientes de otros registros que eran de este tramo

| Pendiente | Decisión |
|---|---|
| 07-08: K.18, caso $bc<0$ | aplicado: $t^2=-c/b$ anula el cruzado; la cota baja a $\max(a,d)$, el mínimo; el mayor $\mathrm{Re}\,\lambda$ queda por debajo salvo con $a=d$ |
| 07-08: título de la Proposición 13 | aplicado (A3) |
| 03-04: Proposición 16(iii), «semi-conjugación puntual» | aplicado (C2) |
| 06 C2: la tasa de K.7 tan cerca de $\kappa_0$ como se quiera | tiene hogar ahora en K.17 (A14) |
| 05-06: $s_i(\Theta)$, $R_e$, $b_k$ cruzados | diferidos: ligados en 23(vi) y K.26, mismo objeto en los dos |

## Pendientes para el tramo 11 (Apéndice O y Material suplementario)

- **K.14**: el corolario fuera del equilibrio descansa en la cola geométrica, en prosa. La aplicación a
  la Proposición 9 se hace en coordenadas $P^{1/2}$, no en la norma euclídea que dice la fila.
- **Proposición 23(vi)**: el enunciado pide ahora el origen en el interior del casco. La fila puede
  decir que `Hqs` lo supone y que K.13 lo da. El desborde sale de `rso_subgradient`, sin la cota $r>0$ de
  `rso_second_moment_runaway`.
- **Observación 6**: K.21 llega ahora a $A$ en prosa, y al régimen con $G$ de rango $m$. La fila escribe
  $D_\theta\tilde x^*=(D_\theta F+K)(I-D_xF)^{-1}$: pasa al orden del enunciado, $(I-D_xF)^{-1}(D_\theta F+K)$.
- **Corolario 3 y Proposición 11**: «bivector Reina Roja en dimensión general» → «parte antisimétrica en
  dimensión general».
- **Proposición 11(ii)**: `BendixsonGeneralDim.v` toma $\Vert\Sigma\Vert$ como hipótesis (`HSig_opnorm`). El
  paso por $\sigma_{\min}$ y la normalidad no está mecanizado: la ⊢ es más ancha que el `.v` en ese inciso.
- **Proposición 13**: lo mecanizado es el caso lineal-cuadrático; Poincaré–Bendixson es importado. La
  fila dice «el caso escalar de la Proposición 9 que el enunciado nombra», y el enunciado ya no lo nombra así.
- **Proposiciones 16 y 17**: títulos nuevos.
- **Material suplementario**: `analysis/reduced_slow_objective_check.py` →
  `artifacts/reduced_slow_objective_check.json` (09-A22), y un guion para el intervalo $\rho$-SP de la LTF de
  $n=11$ (10-A13), que hoy no tiene archivo.

## Pendientes para la sesión principal

- `k14_tracking_vector`: sumar la cola geométrica del residual rápido. Con eso el corolario queda ⊢ sin
  arranque en equilibrio (09-A2).
- `RedQueenIndependence.v`, líneas 41–44: «With the normalisation a = 1 (Corolario 1), γ = c» contradice sus
  dos testigos ($a_0=0$, $a_0=-11/10$). Las líneas 100–238 guardan la exploración con un «is FALSE»
  corregido después, citan una «Observación 4 (Apéndice E.3)» que no existe con ese contenido, y nombran
  resultados del paper (capa de abajo). Propuesta de comentario en `09-K14-K26.md`, A6.
- `BivectorDiscreteSchurCohn.v`: «Proposición 13» → «Proposición 12(a)», dos veces (10-A15).
- `BendixsonGeneralDim.v`: secciones `prop10_*` y «Section Proposicion10» para la Proposición 11.
- `APLICADO-07-08.md`, línea 48: el `` `|` `` dentro de la celda rompe la tabla
  (`test_every_markdown_table_renders_with_its_header_columns`). Basta escribir «barra vertical».
- `analysis/doc_refs.py` reescribió, como generador, el ancla de L.4 en `NUCLEO.md` y los volúmenes 7 y 8
  (`#l4-robustez-incondicional-para-reglas-afines`); `analysis/build_result_registry.py` regeneró los títulos
  de `manuscript/result-ids.json`. Son los dos generadores declarados; nada se escribió a mano.

## Rechazados

- 09-A16: K.20 ya dice $\alpha_{\text{fast}}>0$; el ejemplo es verdadero.
- 10-A3, la parte de $\bar g\in C^1(U)$: el enunciado pide la estabilidad rápida, que da $C^1$ en todo el plano.
- 10-A8, el puntero a la Proposición 7(iv): el inciso dice $\mathrm{tr}\,J=\mathrm{tr}\,S_J$.

## Pruebas

`/usr/bin/python3 -m pytest $(grep -lE "paper\.md|PAPER" tests/test_*.py) -q -p no:cacheprovider
--deselect …test_site_pdfs_are_built_from_the_current_source`, sin tubería: 354 pasan, 3 fallan, ninguna
por este tramo. Dos son el conteo de líneas de Coq, por `.v` editados fuera del tramo (ya en el registro
07-08). La tercera es la tabla de `APLICADO-07-08.md`. En el camino rompieron y se arreglaron en el texto:
`frases_largas_pct` del cuerpo (1,6 contra el techo 1,4, por la frase nueva de §6.2, partida; vuelve a 1,4),
`\varrho` (no está entre los comandos del paper), el registro de resultados y las etiquetas de los
documentos (por sus generadores). Ningún techo se subió. La auditoría de pérdida por frases contra la copia
previa lista sólo reescrituras decididas arriba y un corte, G1.
