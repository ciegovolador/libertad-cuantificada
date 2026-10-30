src: derivación en sesión (Claude Code, 2026-09-23), a partir de PLAN.md Track F
title: Hecho 5 local aplicado al iterado — enunciado de importación con premisas mecanizadas
o/: Claude Code
status: enunciado propuesto (no mecanizado, no integrado al paper); cada premisa
        apunta a su archivo/fila

# Hecho 5 local aplicado al iterado

## Lo que ya existe y no se repite

K.14 trae dos teoremas: rastreo a pasos constantes en horizonte finito
(condicional a la estabilidad rápida local y uniforme) y Hecho 5 aplicado al iterado con
pasos decrecientes bajo las hipótesis GLOBALES (la estabilidad rápida, Lipschitz global,
acotación casi segura). El segundo vale; sus hipótesis globales son falsas para
*softmax* en la mitad lenta. Lo que sigue es la versión cuyas hipótesis son las
que este proyecto sí tiene mecanizadas.

## Enunciado propuesto

> **Teorema (Hecho 5 local aplicado al iterado).** Con pasos decrecientes
> $\eta_k,\eta_{s,k}$ como en el teorema global de K.14, más *weight decay*
> $\mu>0$ fijo, bajo (i) la estabilidad rápida local y uniforme en $K$ (la misma
> del teorema de pasos constantes), (ii) Lipschitz del campo lento en toda
> caja, con constante explícita, y (iii) la hipótesis de ruido vacua
> ($M^{(i)}\equiv0$, el iterado es determinista), el interpolado lento con
> escala $\tau_k=\sum_{j<k}\eta_{s,j}$ es una pseudo-trayectoria asintótica de
> la EDO lenta $\dot\theta=-\bar g(\theta)$ (Benaïm 1999, Prop. 4.1, vía A2':
> $F$ Lipschitz y acotado en un entorno de los iterados), y $\theta_k$ converge
> al conjunto invariante internamente encadenado-transitivo de esa EDO
> (Benaïm 1999, §5–§6), condicional a permanencia en cuenca (*lock-in*:
> Benaïm 1999, Teo. 6.9).

## Mapeo premisa por premisa (todo verificable)

- **A2', Lipschitz**: `bilinear_slow_field_lipschitz_on_box`
  (`SlowFieldNotGloballyLipschitz.v`, ⊢, constante $M+KL_mQ+K^2L_m$; instancia
  *softmax* $M=L_m=1$ en `softmax_slow_field_is_lipschitz_on_every_box`) —
  vale en TODA caja, luego en cualquier entorno compacto de los iterados.
- **A2', acotación**: `regularized_energy_coercive` (⊢): con *weight decay* los
  conjuntos de subnivel son compactos; la caja de (ii) se toma conteniéndolos.
  La permanencia de los iterados en el subnivel con pasos decrecientes es la
  parte no mecanizada de (iii-bis) — declarada abajo, no escondida.
- **A2', campo reducido**: $\bar g(\theta)=g(x^*(\theta),\theta)$ hereda
  Lipschitz local vía Lema 2 ($x^*$ Lipschitz en compactos; K.15, demostrado en
  prosa importando el teorema de la función implícita — ∅ en Coq como el resto
  de la fila Lema 2 de §6.4) compuesto con (ii).
- **A1, ruido**: vacuo — la Definición 7 es determinista
  (`paper.md` K.4 cuarto aviso; Hecho 5 con $M^{(i)}\equiv0$).
- **Separación de escalas**: Borkar (importado, Hecho 5) con la estabilidad rápida
  local y uniforme de (i); el rastreo rápido es el del teorema de pasos
  constantes degradado a decrecientes (más fácil, no más difícil).
- ***Lock-in***: la conclusión de Benaïm §5–§6 vale condicional a que la
  trayectoria visite la cuenca del atractor; sin esa permanencia no hay
  convergencia a punto (Teo. 6.9). Para la EDO lenta con Reina Roja
  rotacional el límite puede ser un ciclo — cubierto por diseño
  (encadenado-transitivo), no una salvedad.

## Qué cambia respecto del teorema global de K.14

Nada en la conclusión salvo el *lock-in* declarado; todo en las hipótesis:
Lipschitz global $\to$ por cajas (⊢), acotación casi segura $\to$ coercividad con
*weight decay* (⊢ el piso; la permanencia en subnivel, declarada abierta), ruido
$\to$ vacuo. El *weight decay* aparece por tercera vez con rol distinto:
repara acotación, fija gauge, y ahora compra el entorno compacto de A2'.

## Qué NO se afirma

Que la permanencia en subnivel esté mecanizada (no lo está); que $x^*$ esté
mecanizado (Lema 2 es prosa, K.15); que esto valga a pasos constantes (eso es
el otro teorema, con su propia laguna de uniformidad ya declarada); nada sobre
$R>2$ más allá de lo que la caja cubre (general en $m$), ni sobre el campo
libre lejos de cajas (la refutación global sigue en pie).
