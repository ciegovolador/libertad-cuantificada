src: idea del usuario, 2026-07-09 (checkpoint, sin destilar del todo)
title: Disonancia entre reglas — trabajo futuro, no desarrollado
o/: Claude Code

# Disonancia como relación entre la regla de P y la regla de E

**Trabajo futuro.** No está construido; esta nota fija qué existe realmente en la
literatura, qué hay ya en el paper que podría servir de andamiaje, y por qué no alcanza
todavía para una proposición.

## 1. El origen de la idea

El usuario señaló <https://aatishb.com/dissonance/>, la demostración interactiva de Aatish
Bhatia de la curva de disonancia sensorial entre dos tonos puros (y, para espectros
arbitrarios, la generalización de Sethares) y <https://sethares.engr.wisc.edu/ttss.html>,
la página de William Sethares sobre *Tuning, Timbre, Spectrum, Scale*. Ninguna de las dos
es una fuente académica citable por sí misma (son páginas web/demos), pero ambas apuntan a
trabajo real y sí citable:

- **Plomp, R. y Levelt, W. J. M. (1965).** Tonal consonance and critical bandwidth.
  *Journal of the Acoustical Society of America*, 38(4), 548–560.
  doi:10.1121/1.1909741 — el hallazgo empírico original: la disonancia entre dos tonos
  puros es máxima cuando su diferencia de frecuencia es aproximadamente un cuarto del
  ancho de banda crítico del oído, y decae a cero fuera de esa banda (consonancia).
- **Sethares, W. A. (2005).** *Tuning, Timbre, Spectrum, Scale* (2ª ed.). Springer.
  ISBN 978-1-85233-797-1 — generaliza la curva de Plomp–Levelt a espectros arbitrarios
  (no sólo tonos puros): la disonancia total de dos espectros es una suma de curvas de
  disonancia par a par sobre todas las parciales de ambos, función cerrada de las
  frecuencias y amplitudes.

## 2. La pregunta del usuario

¿Puede la interacción entre la regla de $P$ y la regla de $E$ (§2.2, §4.5 del paper)
leerse como una disonancia, en el sentido de Plomp–Levelt/Sethares? Es decir: ¿existe una
curva $d(\text{regla}_P, \text{regla}_E)$, máxima para cierta relación entre ambas reglas
y mínima (consonante) para otras, análoga a la curva de disonancia entre dos tonos?

## 3. Por qué no es inmediato

La disonancia de Plomp–Levelt/Sethares es una función de **dos frecuencias** (o dos
espectros de frecuencias): mide el conflicto entre **dos osciladores**. Para trasladarla,
cada regla necesitaría su propia frecuencia característica. El paper sí tiene una
frecuencia exacta —$\omega=\sqrt{2/D}$, Proposición 8(iv)— pero es la frecuencia del
**juego lento acoplado en su conjunto** (el ciclo de $\theta=(\theta_P,\theta_E)$
alrededor del punto estacionario), no una frecuencia propia de $\theta_P$ y otra,
distinta, de $\theta_E$. No hay en el paper, tal como está, dos osciladores separados que
comparar.

## 4. Lo que se necesitaría (no hecho)

1. Generalizar el caso lineal-cuadrático (Proposición 8) a una capa rápida donde cada
   jugador tenga su propio término oscilatorio con frecuencia propia
   $\omega_P \neq \omega_E$ antes del acoplamiento —algo más rico que la matriz
   $M=\begin{pmatrix}0&a_0\\c_0&0\end{pmatrix}$ actual, que no separa frecuencias propias
   por jugador—.
2. Sólo entonces preguntar si una curva tipo Sethares de $(\omega_P,\omega_E)$ —máxima
   lejos de razones simples $\omega_P/\omega_E\in\{1,2,3/2,\dots\}$— predice algo real
   sobre la estabilidad o el régimen del juego lento (Teorema 1, Proposición 7).
3. Decidir qué desempeña el papel de "amplitud"/"timbre" de cada regla (Sethares pesa
   cada pareja de parciales por sus amplitudes) — candidato: la norma de $\theta_X$ o de
   $\nabla_{\theta_X}\mathcal{F}_X$, sin verificar.

Nada de esto está construido. No se afirma ninguna relación entre disonancia musical y
estabilidad de reglas: es una analogía con un puente pendiente de construir, señalada
como problema abierto (paper §5, ítem 6).

## 5. Conexión con lo ya construido

Si el Apéndice E (`sources/algebra-clifford.md` §5) se lee como "acoplamiento entre dos
objetos de dos jugadores", la disonancia sería un candidato *alternativo* de lectura al
bivector $\kappa$ — pero mide algo distinto (conflicto entre frecuencias de oscilación,
no ángulo entre vectores estáticos $b^P,b^E$). No se identifican; son dos propuestas de
lectura independientes sobre el mismo par de reglas, ninguna demostrada.
