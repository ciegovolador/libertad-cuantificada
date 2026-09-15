src: auditoría de proyecto completo («¿hay problemas similares?») lanzada en la sesión
     2026-09-11 justo después de `gamma-cae-sobre-el-espectro-2026-09-11.md`; el problema
     similar apareció al mirar de nuevo el número que el test espectral acababa de validar.
title: Una tasa no es un multiplicador — la frontera |λ|=1 del instrumento de Apéndice J estaba
       en el lugar equivocado por una confusión de unidades; la frontera real es R₀ = gλ'/μ' = 1,
       que es la forma S/C, y el instrumento ahora la mide como autovalor.
o/: Claude Code (sesión 2026-09-11)

## 0. Estado

**Mecanizado + medido + instrumento corregido. Pendiente de propagar al paper (pide visto
bueno: es la tercera reescritura de Apéndice J en el día, y esta vez cambia las fases).**

- `coq/theories/RateIsNotAMultiplier.v` (17 resultados, 0 `Admitted`, `check.sh` 0).
- `analysis/lewin_former.py`: lectura $R_0=g\lambda'/\mu'$, tasa $g\lambda'-\mu'$ como
  objeto aparte, multiplicador neutro **medido** (`neutral_multiplier`), defecto de espejo,
  y la cultura **se disuelve** de verdad por debajo de la frontera (se quitó un `clamp` que
  la congelaba en la semilla). Barridos regenerados para cruzar $R_0=1$
  (`artifacts/lewin_sweep_{lambda,mu}_prime.json`). Tests: `test_lewin_former.py` 15,
  `test_gamma_hat_on_coupled_spectrum.py` 20. Lab web actualizado.

## 1. El problema, en una línea

El test espectral de la mañana validó que el multiplicador de la lectura es $1-\eta\hat\gamma$.
Eso dice, sin querer, que **la lectura $\hat\gamma=g\lambda'-\mu'$ es una tasa** (1/tiempo) y
su multiplicador está en el círculo unitario cuando $\hat\gamma=0$, no cuando $\hat\gamma=1$.
El paper llamaba «frontera $|\lambda|=1$» a $\hat\gamma=1$ y clasificaba socialización /
liderazgo a los lados. Pero en el instrumento no pasa **nada** en $\hat\gamma=1$: la
bifurcación (transcrítica: la cultura se establece o no) está en $g\lambda'=\mu'$.

Misma familia que P0.1 (el instrumento ciego) y que el incidente `disc`: el mismo número,
dos objetos matemáticos según la lectura. Y misma familia que la Proposición 7(iii-bis):
**unidades**. $a-m$ cambia con el reloj; $a/m$ no.

## 2. Lo mecanizado (`RateIsNotAMultiplier.v`)

Logística con decaimiento $f(u)=au(1-u)-mu$, $a=g\lambda'$, $m=\mu'$:

| resultado | contenido |
|---|---|
| `exact_taylor` | $f(u+h)=f(u)+f'(u)h-ah^2$, $f'(u)=a-m-2au$ — pendiente sin librería de análisis |
| `reading_is_additive_rate` | la lectura vieja $au^*=a-m$ |
| `multipliers_sum_to_two` | $f'(0)=a-m$, $f'(u^*)=-(a-m)$: multiplicadores de Euler espejo alrededor de 1 |
| `transcritical_frontier` | multiplicador neutro $>1\iff a>m\iff u^*>0\iff a/m>1$ |
| `multiplier_is_time_invariant`, `ratio_is_time_invariant` | reescalar el reloj deja fijos multiplicadores y $a/m$ |
| `additive_reading_is_not_time_invariant` + testigos | $a=2,m=1$: sobre la frontera aditiva; con $s=2$ lee $2$; $a/m=2$ siempre |
| `additive_frontier_moves_with_the_norm` | $a-m=1\iff a/m=1+1/m$ |

## 3. Lo medido

Con el instrumento corregido (semilla 0, `nsteps=2000`):

| $(\lambda',\mu')$ | $g$ | $R_0$ | tasa | mult. neutro medido | $1+\eta\cdot$tasa | fase |
|---|---|---|---|---|---|---|
| (0.5, 0.5) | 0.565 | 0.565 | −0.217 | 0.98913 | 0.98913 | socialización |
| (0.9, 0.5) | 0.565 | 1.017 | 0.008 | 1.00041 | 1.00042 | equilibrio |
| (1.5, 0.5) | 0.556 | 1.669 | 0.334 | 1.01671 | 1.01672 | liderazgo |
| (3.0, 0.5) | 0.551 | 3.304 | 1.152 | 1.05758 | 1.05760 | liderazgo |
| (3.0, 1.65) | 0.585 | 1.064 | 0.106 | 1.00530 | 1.00532 | equilibrio |
| (3.0, 2.6) | 0.591 | 0.682 | −0.826 | 0.95869 | 0.95872 | socialización |

- El multiplicador neutro **medido** (autovalor del Jacobiano acoplado en el estado sin
  cultura) coincide con $1+\eta(g\lambda'-\mu')$ a $10^{-5}$ y **cruza 1 exactamente donde
  $R_0$ cruza 1**. Ésa es la frontera $|\lambda|=1$ del paper, ahora medida y no leída.
- Defecto de espejo $(\lambda_0+\lambda_*)-2$: $\le4\times10^{-3}$ en las filas establecidas.
- En el régimen colapsado el residuo espectral baja a $10^{-5}$: sin cultura el acoplamiento
  cruzado $\eta\mu'(e-p)$ casi desaparece — coherente con la explicación del residuo.
- **Todas** las filas «socialización» de las tablas anteriores tenían $R_0\in[1.67,2.2]$:
  cultura establecida. No eran socialización.

## 4. Segundo y tercer orden

- **$R_0$ es $S/C$.** $g\lambda'$ es la identidad transmitida (subjetividad·necesidad
  empujando), $\mu'$ la norma (condición). El «gain» que carga la frontera unitaria es el
  cociente — la forma de la Definición 2 y la ganancia de lazo de Nyquist (multiplicativa),
  que §4.4 cita. La diferencia era una forma sin unidades correctas.
- **El instrumento no mide $\gamma$.** $\gamma=u'(v)$ necesita variar $v$ (NUCLEO §6,
  no-introspección; Observación 2). El instrumento nunca varía $v$. Lo que sí mide es
  $|\lambda|$ (multiplicador neutro) y la tasa de la brecha (lo que el teorema de §4.4
  restringe). La frase de §4.6 «$\gamma=|\lambda|$ leída de un punto fijo» era
  `test_gamma_equals_lambda`: un `float` contra sí mismo. Reemplazado por
  `test_gain_and_rate_are_one_reading` (tasa $=\mu'(R_0-1)$, no trivial).
- **Tercer orden, con `GapObservableClosesTheTwoFreedoms.v`:** el teorema conecta tasa y
  espectro; este archivo conecta tasa y multiplicador; juntos: **la frontera del paper es
  el punto donde la tasa de la brecha cambia de signo**, i.e. $\gamma$-tasa $=0$, no $=1$.
  Las «dos libertades como una sola frontera vista a tres escalas» de §4.4 tienen ahora una
  versión exacta en el instrumento: $R_0=1$ (gain), tasa $=0$ (brecha), $|\lambda_0|=1$
  (multiplicador) — tres lecturas del mismo cruce, dos de ellas medidas.
- **Conecta con Apéndice B ($\kappa_0$, cuarta escala):** allí $\mu=1-\eta_s\lambda$ relaciona
  tasa de la regla y multiplicador del iterado lento; aquí $1\pm\eta\cdot$tasa hace lo mismo
  a nivel de estado. Es la misma identidad en dos capas, y en la de estado ya está medida.

## 5. Qué toca en el paper (propuesta, no aplicada)

1. **§4.6** bloque + párrafo: la lectura es $R_0=g\lambda'/\mu'$ (multiplicador neutro
   medido $1+\eta(g\lambda'-\mu')$), no $g\lambda'-\mu'$; quitar «$|\lambda|=\gamma$ se lee»:
   $\gamma$ no se mide. Frontera medida como cruce de un autovalor por el círculo.
2. **Apéndice J**: fórmula, dos tablas (columnas $R_0$, tasa, multiplicador neutro medido,
   residuo, fase), párrafo «Qué la restringe» (dos multiplicadores espejo), «Alcance
   honesto» (la frontera aditiva anterior era artefacto de unidades — decirlo).
3. **§1** rango del barrido ($\lambda'$ 0.5–3.0, $\mu'$ 0.5–2.6).
4. **§4.4** una frase: la tasa de la brecha cruza 0 donde el multiplicador cruza 1.
5. **§6.4** fila «Apéndice J, el instrumento» + conteo (155 teorías).
6. **§5 tabla de apuestas**, fila 1: «desvío de tasa 0.3 %» sigue; añadir que el cruce
   unitario está medido como autovalor.


*Nota 2026-09-12*: las cifras de la tabla de arriba son de la primera corrida; el barrido se regeneró después y los artefactos (`artifacts/lewin_sweep_*.json`) y Ap. J llevan 1.0165 / 1.00531 / 0.95871 en vez de 1.017 / 1.00532 / 0.95872. Diferencias de redondeo, sin cambio de conclusión.
