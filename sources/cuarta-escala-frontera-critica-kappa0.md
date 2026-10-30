src: derivación (Claude Code) — escrita retroactivamente; el resultado ya estaba integrado en `manuscript/paper.md` (Apéndice B) y `NUCLEO.md` antes de que este archivo existiera, cerrando un hueco de proceso (ver §4)
title: κ₀=0 como cuarta escala de la frontera crítica γ=1/|λ|=1/Λ=0 — discretización de Euler del juego lento y su umbral de paso finito
o/: extensión de Apéndice B (γ/|λ|/Λ, "tres umbrales, una frontera") y Apéndice K.14 (tracking a pasos constantes), sesión 2026-08-08

# κ₀ como cuarta escala de la frontera crítica

## 0. Planteamiento

Apéndice B del paper establece que $\gamma=1$ (escalar, esfuerzo), $|\lambda|=1$ (operador
lineal, estado) y $\Lambda=0$ (flujo no lineal) son la misma frontera crítica —entre
contraerse y expandirse— vista a tres escalas. El juego lento de reglas (Definición 6,
Apéndice K) tiene su propio criterio de estabilidad, Teorema 1: $\theta^*$ es
exponencialmente estable syss $J:=D\bar g(\theta^*)$ es positivo-estable,
$\kappa_0:=\min_{\lambda\in\mathrm{spec}(J)}\mathrm{Re}\,\lambda>0$. La pregunta: ¿$\kappa_0=0$
es la misma frontera, en una cuarta escala (reglas), o es un objeto no relacionado que sólo
comparte el nombre "umbral de estabilidad"?

## 1. La construcción

El iterado lento real de la Definición 6 es $\theta_{k+1}=\theta_k-\eta_sg(x_k,\theta_k)$.
El Apéndice K.14 (Teorema de *tracking*) ya establece que este iterado, para $\eta_s/\eta$
pequeño, rastrea la EDO lenta $\dot\theta=-\bar g(\theta)$ con error $O(\eta_s/\eta+\eta_s)$.
Tomando esa EDO como el objeto de referencia y discretizándola por Euler a paso $\eta_s$
cerca de un equilibrio $\theta^*$ (linealizando $\bar g(\theta)\approx J(\theta-\theta^*)$):

$$\theta_{k+1}-\theta^*\approx M(\theta_k-\theta^*), \qquad M:=I-\eta_sJ.$$

Este es, estructuralmente, el mismo mapa discreto $E$ de la Definición 5 ($p_{t+1}=Ep_t$),
con $\theta$ en el papel de $p$. Para cada autovalor $\lambda$ de $J$, el autovalor
correspondiente de $M$ es $\mu=1-\eta_s\lambda$.

## 2. El cálculo (elemental, verificado)

Álgebra directa de números complejos:
$$|\mu|^2 = |1-\eta_s\lambda|^2 = (1-\eta_s\mathrm{Re}\,\lambda)^2+(\eta_s\mathrm{Im}\,\lambda)^2
= 1-2\eta_s\mathrm{Re}\,\lambda+\eta_s^2|\lambda|^2.$$

De donde, para $\eta_s>0$:
$$|\mu|<1 \iff \eta_s<\frac{2\,\mathrm{Re}\,\lambda}{|\lambda|^2} \quad(\mathrm{Re}\,\lambda>0).$$

Esto es una equivalencia **exacta** (no una aproximación a primer orden en $\eta_s$) para el
sistema linealizado — la única aproximación está en linealizar $\bar g$ cerca de $\theta^*$,
la misma que ya usa el propio Teorema 1 para su conclusión de estabilidad "local".

**Verificación numérica.** 200.000 pares aleatorios $(\lambda,\eta_s)$ con
$\lambda\in\mathbb C$, $\mathrm{Re}\,\lambda,\mathrm{Im}\,\lambda\in[-2,2]$ uniforme,
$\eta_s\in(0,2]$ uniforme: la predicción $|\mu|<1 \iff \eta_s<2\mathrm{Re}(\lambda)/|\lambda|^2$
(falso si $\mathrm{Re}\,\lambda\le0$) coincidió con el cálculo directo de $|\mu|$ en el 100%
de los casos, 0 discrepancias.

## 3. Qué dice esto sobre la frontera de tres escalas

$\kappa_0>0$ (Teorema 1) es **necesario pero no suficiente** para que el iterado discreto
contraiga en todo modo: hace falta además $\eta_s$ por debajo del umbral
$2\mathrm{Re}(\lambda)/|\lambda|^2$ para cada autovalor — la misma estructura de "cota de
paso finito, nunca gratis" que ya exige cada régimen que cierra la estabilidad rápida a nivel de estados: $T$
en Apéndice K.3, $\eta^*$ en Observación 9. En el límite $\eta_s\to0^+$ se recupera
exactamente $\kappa_0>0$, sin condición adicional. En el filo mismo, $\kappa_0=0$
(algún $\mathrm{Re}\,\lambda=0$), ningún $\eta_s>0$ hace contraer a ese modo linealizado —la
misma inconclusión que la tabla de Apéndice B ya documenta para $\Lambda$ en $|\lambda|=1$:
deciden los términos no lineales.

Esto hace de $\kappa_0=0$ una **cuarta escala** genuina de la misma frontera, con la misma
estructura de salvedades (umbral de paso finito, inconclusión exacta en el filo) que las
otras tres ya tienen — no una coincidencia de vocabulario.

## 4. Nota de proceso (por qué este archivo se escribe después del hecho)

Este resultado se derivó, verificó numéricamente y se integró directamente en
`manuscript/paper.md` (Apéndice B) y `NUCLEO.md` en la misma sesión, sin pasar primero por
un archivo de `sources/` — una desviación del proceso establecido (`.claude/skills/
source-integration/SKILL.md`), que asume que la derivación vive en `sources/` *antes* o
*junto con* la integración a `paper.md`, no después. Este archivo cierra esa brecha
retroactivamente. Ver la actualización del propio `SKILL.md` (paso 0 nuevo) para la regla
que evita que esto se repita.

## 5. Estado y qué falta

- **Álgebra**: exacta, verificada numéricamente (no analíticamente mecanizada en Coq —
  mismo estatus que el resto de Apéndice B, que se declara "álgebra lineal estándar, no
  resultados de este paper").
- **Alcance**: sólo local (cerca de un $\theta^*$ ya supuesto estacionario y positivo-estable
  bajo Teorema 1) y sólo para el sistema **linealizado** — no dice nada sobre la dinámica no
  lineal real más allá de lo que la propia "estabilidad local" de Teorema 1 ya declara.
- **No cerrado**: ninguna versión global (más allá de un entorno de $\theta^*$) fue
  intentada ni se propone aquí — heredaría la misma falta de maquinaria espectral en
  dimensión general que ya limita a Teorema 1 (Routh-Hurwitz sólo a $2\times2$).
