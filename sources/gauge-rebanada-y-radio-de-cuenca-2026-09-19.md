src: derivación de esta sesión (Claude Code, 2026-09-19), a partir de la redundancia
     de gauge que sale de la Definición 1; verificada numéricamente antes de mecanizar
     y **corregida** tras la sexta pasada de auditoría independiente
title: El espacio de reglas es redundante — la rebanada balanceada, la ley del
       observable, y por qué el weight decay fija el radio de la cuenca
o/: Claude Code
status: mecanizado en tres archivos; los autovalores del campo decaído están calculados,
        no mecanizados — y ése es exactamente el paso que salió mal una vez

# De la redundancia al radio de la cuenca

## 0. Para qué es este documento

`RuleSpaceGaugeRedundancy.v`, `BalanceContractsAlongTheSlowStep.v` y
`WeightDecaySetsTheBasinRadius.v` existían sólo como filas en `coq/TEST_SUMMARY.md` y en
`sources/coq-verification-table.md`. La derivación no estaba escrita en ninguna parte — y el
único paso que se equivocó en toda la línea fue justo uno que no estaba escrito. Esto lo repara.

## 1. La redundancia

Por la Definición 1, $\alpha_i=(W_qp)^\top(W_ke_i)=p^\top W_q^\top W_k\,e_i$: la conducta ve
$(W_q,W_k)$ **sólo** por el producto $A:=W_q^\top W_k$. Luego $(W_q,W_k)\mapsto(GW_q,G^{-\top}W_k)$
no cambia nada observable. En escalar, $(q,k)\mapsto(cq,k/c)$ deja $u=qk$ fijo.

**Consecuencia inmediata**: el generador de esa acción, $(q,-k)$, está en el núcleo del Jacobiano
lento en todo equilibrio **no trivial**, así que $0\in\mathrm{spec}(J)$ y ninguno es hiperbólico.
El Teorema 1(i) pide $\kappa_0>0$: sin regularizar, no aplica. (En el origen el generador se
anula; ahí $0\in\mathrm{spec}(J)$ igual, pero porque el Jacobiano es la matriz nula.)

## 2. La rebanada es atractora, no una hipótesis

Para $A=W_q^\top W_k$ el invariante correcto es $B:=W_qW_q^\top-W_kW_k^\top$ —**no**
$W_q^\top W_q-W_kW_k^\top$, que ni siquiera tiene formas compatibles; el error estuvo en el paper
una pasada—. Con $G:=\partial E/\partial A$ se tiene $\partial E/\partial W_q=W_kG^\top$ y
$\partial E/\partial W_k=W_qG$, de donde $\dot B=0$ sin regularizar y $\dot B=-2\mu B$ con weight
decay. Es la balancedness de Arora–Cohen–Hazan, y para atención es **arte previo cerrado**:
Marcotte, Gribonval y Peyré (arXiv:2506.06194, Cor. 3.9) dan la lista **completa** de leyes de
conservación de una capa de atención. Nada de esto es aporte; se mecaniza porque el puente lo
necesita explícito.

Escalar: $B=q^2-k^2$, y el paso de Euler lo multiplica por $(1-\eta^2m^2)$ —identidad exacta—, así
que **contrae** mientras $\eta^2m^2\le2$.

## 3. La ley del observable

$B\to0$ es $|q|=|k|$: **dos** ramas invariantes.

- En $q=k$: $u=q^2$ y $\dot u=2u\,(\tanh u-\mu)$.
- En $q=-k$: $u=-q^2$ y $\dot u=-2u\,(\tanh u+\mu)$, con umbral en $-\mathrm{artanh}(\mu)$.

Las dos por la equivariancia $\sigma(q,k)=(q,-k)$, así que la cuenca es simétrica:
$|u|<\mathrm{artanh}(\mu)$. **Sólo la rama $q=k$ está mecanizada.**

Con $\mu=0$ el lado derecho es $\ge0$ siempre: el score nunca decrece —la mitad lenta de la
acotación casi segura fallando, en una variable en vez de en un rayo de energía—. Con $\mu>0$ el
signo cambia en $\tanh u=\mu$, punto **único**, o sea $u^\star=\mathrm{artanh}(\mu)$.

## 4. Los autovalores — y el error que hubo acá

Con weight decay hay **dos** equilibrios y hay que separarlos, que es exactamente lo que falló:

| dónde | Jacobiano del campo | espectro de $J=-{\rm DF}$ | lectura |
|---|---|---|---|
| origen | $-\mu I$ | $\{\mu,\mu\}$ | $\kappa_0=\mu>0$: el Teorema 1(i) **sí** aplica |
| $u^\star$ | simétrico | $\{+2\mu,\,-2u^\star(1-\mu^2)\}$ | **silla**: no lo estabiliza, lo vuelve frontera |

Comprobación cruzada que cierra el círculo: el autovalor sobre la rebanada **es**
$f'(u^\star)=2u^\star(1-\mu^2)$ de la ley reducida. Dos resultados del proyecto que tienen que
coincidir, y coinciden.

**El error, para que quede escrito.** Una pasada afirmó que el weight decay corre el autovalor a
$-\mu$ y que $\kappa_0=\mu$ *en general*. Venía de leer el **nombre** del lema
(`weight_decay_moves_the_gauge_eigenvalue_to_minus_mu`) en vez de su enunciado: su hipótesis es
$m(qk)=0$, o sea un equilibrio del campo **sin** regularizar, y esos puntos dejan de ser
equilibrios apenas se enciende el weight decay. El factor 2 correcto ya estaba en el propio
proyecto, en $\dot B=-2\mu B$, escrito la misma hora. **Dos teoremas propios se contradecían y
nadie los cruzó.**

*Regla que deja*: si una afirmación tiene un número, calcular el número; y cruzar los resultados
nuevos entre sí, no sólo contra el paper.

## 5. Qué NO está probado

1. La lectura de EDO: «$\dot B=-2\mu B$» es una identidad algebraica; «decae exponencialmente» y
   «la rebanada es atractora» son inferencia del lector.
2. Los autovalores del campo decaído (tabla de §4): calculados, no mecanizados.
3. La existencia de $u^\star$ para $\mu\in(0,1)$: pide valor intermedio sobre $\tanh$. Están ⊢ el
   signo a cada lado y la unicidad.
4. La rama $q=-k$: derivada en prosa.
5. Todo fuera de la instancia escalar $R=2$, $c=(+1,-1)$, $T=1$.
