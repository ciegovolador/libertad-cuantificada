src: derivación propia + referencia externa (verificación de una sugerencia de revisión Opus)
title: 𝓛=1−γ y el multiplicador de Kahn/Keynes; γ=1 como ganancia-de-lazo unitaria — exacto pero incremental
o/: Claude Code (sesión 2026-07-16)

# Estatus

Borrador de `sources/`, no promovido. Algebra exacta y trivial; el valor real está en
si conecta con algo que el paper no tenga ya — y, tras revisión, es poco.

# Lo exacto

Para `|γ|<1`: `1/(1−γ) = Σ_{n=0}^∞ γⁿ` (serie geométrica). Bajo esa lectura,
`𝓛:=1−γ` (Definición 4) es el **recíproco** del multiplicador keynesiano estático. La
atribución correcta es **Kahn (1931)**, "The Relation of Home Investment to
Unemployment", *The Economic Journal*, 41(162), 173–198, doi:10.2307/2223697 — quien
introdujo el multiplicador (de empleo); Keynes lo adoptó en la *Teoría General* (1936)
como multiplicador de inversión. **Samuelson (1939)**, "Interactions between the
Multiplier Analysis and the Principle of Acceleration", *Review of Economics and
Statistics*, 21(2), 75–78, es un modelo **distinto y más fuerte** (multiplicador +
acelerador, una ecuación en diferencias de **segundo** orden que genera ciclos) — citarlo
para la fórmula estática `1/(1−c)` sería una atribución incorrecta; si se cita, es para
la lectura *dinámica* (ver abajo), no para la identidad algebraica misma.

En lenguaje de control: `γ=1` es exactamente el punto de **ganancia de lazo unitaria**
(*unity loop gain*) de un lazo de realimentación negativa, el mismo objeto que la
condición de estabilidad de Nyquist (Nyquist, H. (1932). Regeneration theory. *Bell
System Technical Journal*, 11(1), 126–147) y el análisis de realimentación de Black
(Black, H. S. (1934). Stabilized feed-back amplifiers. *Electrical Engineering*, 53(1),
114–120) — la "diferencia de retorno" `1−γ` es la cantidad cuya anulación marca
inestabilidad.

# Por qué es incremental, no nuevo

El precedente de Kaldor (telaraña, `J.` en `manuscript/paper.md`, Apéndice K) ya cubre
el mismo fenómeno cualitativo (curva de reacción, pendiente crítica) con más precisión
para este paper —la telaraña de Kaldor tiene la MISMA estructura de "pendiente relativa
decide converge/oscila/diverge" que la Proposición 3, mientras que el multiplicador de
Kahn es estático (una sola razón, no una dinámica de ajuste). Agregar Kahn/Nyquist/Black
no reemplaza esa cita, sólo la complementa con un nombre más preciso para el caso
`γ=1` puntual — valor marginal.

# Lo que NO está derivado (igual que señaló la revisión)

Atar esto al criterio espectral `ρ(J)` (Proposición 4, caso general) — es decir,
mostrar que `γ=1` en el caso escalar es genuinamente el límite `m=1` del criterio
`ρ(J)=1` en dimensión general, no sólo una analogía de una sola variable — no se intentó
acá. Sin esa conexión, esta nota no aporta objeto matemático nuevo, sólo dos citas más
precisas que las ya presentes.

# Recomendación

No promover a Apéndice J como entrada propia — el valor marginal no justifica una
entrada nueva (a diferencia de J.14/gyroscopic, que sí tenían identificación algebraica
o cita directa sobre un resultado ya probado). Si se quiere aprovechar, la forma más
barata es una nota al pie de una línea en la Definición 4 o el Apéndice K existente
(glosario), no una entrada nueva de Apéndice J.

# Referencias

- Kahn, R. F. (1931). The relation of home investment to unemployment. *The Economic
  Journal*, 41(162), 173–198. doi:10.2307/2223697
- Samuelson, P. A. (1939). Interactions between the multiplier analysis and the
  principle of acceleration. *The Review of Economics and Statistics*, 21(2), 75–78.
- Nyquist, H. (1932). Regeneration theory. *Bell System Technical Journal*, 11(1),
  126–147.
- Black, H. S. (1934). Stabilized feed-back amplifiers. *Electrical Engineering*,
  53(1), 114–120.
