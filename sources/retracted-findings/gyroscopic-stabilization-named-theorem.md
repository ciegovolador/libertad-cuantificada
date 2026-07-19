src: derivación propia + referencia externa (revisado)
title: "Estabilización giroscópica" — el nombre es correcto, la correspondencia con la paridad par/impar del teorema clásico NO lo es
o/: Claude Code (revisión independiente, sesión 2026-07-16; corregido tras lectura directa de la fuente primaria)

# Estatus

Segunda pasada. La primera versión de esta nota (de una revisión Opus independiente,
no verificada por mí en ese momento) afirmaba que el "grado par/impar de inestabilidad"
del teorema de Kelvin–Tait–Chetaev (KTC) correspondía exactamente al corte
`m=2`/`m≥3` de las Proposiciones 15/16 del paper. **Leí la fuente primaria
(Krechetnikov, R. y Marsden, J. E. (2007). Dissipation-induced instabilities in finite
dimensions. Preprint, Caltech — versión ampliada de *Reviews of Modern Physics*, §III.A,
Teoremas 3–4) y esa correspondencia no se sostiene.** Se corrige acá antes de que
llegara a proponerse para el paper.

# Lo que sigue siendo cierto

El paper (Proposición 13(b), `manuscript/paper.md`) ya prueba: a `m=2`, con
`J=S_J+A`, si `S_J` es una silla (`det S_J<0`) con `tr S_J>0`, el acoplamiento
antisimétrico **estabiliza** exactamente cuando `‖B_A‖>√(−det S_J)`. Esto **es** el
mismo fenómeno cualitativo que el corolario del teorema de Kelvin–Tait–Chetaev citado
en Krechetnikov y Marsden (2007), pág. 8: *"si un sistema con energía potencial
inestable se estabiliza con fuerzas giroscópicas, esa estabilidad se pierde al agregar
disipación arbitrariamente pequeña"* — la fragilidad Hamiltoniana que J.7 ya nota para
el umbral exacto `c₀−a₀=2` (órbita cerrada, espectro puramente imaginario) es una
instancia de esta misma fragilidad, y probablemente vale la pena nombrarla así.

# Lo que NO se sostiene (corrección)

El teorema de KTC (Teoremas 3–4 de Krechetnikov–Marsden 2007) se enuncia para sistemas
de **segundo orden** `q̈ + G q̇ + C₀ q = 0` (`G` giroscópica/antisimétrica, `C₀` matriz de
rigidez/potencial simétrica) — **no** para un sistema de primer orden `θ̇ = Jθ`. El
"grado de inestabilidad" del teorema es el número de autovalores negativos de **`C₀`**
(la matriz de rigidez del sistema de segundo orden), y el Teorema 4 dice: si ese grado
es **impar**, la estabilización giroscópica **pura** (sin disipación) es **imposible**.
La demostración (pág. 9) usa que el polinomio característico de la ecuación de segundo
orden, `det(λ²I+Gλ+C₀)=0`, es un polinomio de grado `2n` en `λ` cuyo término
independiente es `a_{2n}=c_1⋯c_n` (producto de los autovalores de `C₀`, **independiente
de `G`**) — el argumento de paridad depende esencialmente de esa estructura de
**problema de autovalores cuadrático** (`λ²` aparece, no `λ`), que es la firma de un
sistema de segundo orden. Un sistema de primer orden `θ̇=Jθ` no tiene esa estructura:
su polinomio característico es lineal en los coeficientes de `J`, grado `m` en `λ`, sin
el `λ²` que genera la paridad.

**Verificación directa de que la paridad NO transfiere.** La Proposición 13(b) del
paper estabiliza exactamente el caso `det S_J<0` — una silla, es decir **un único**
autovalor negativo de `S_J`, grado de inestabilidad **1, impar** en el vocabulario de
`C₀`-como-grado-de-inestabilidad. Si la correspondencia ingenua (primer orden `S_J` ↔
segundo orden `C₀`) valiera, el Teorema 4 diría que esto es **imposible** — y sin
embargo la Proposición 13(b) lo prueba posible, con una condición exacta (`‖B_A‖>√(−det
S_J)`), verificada además contra el caso LQ (Proposición 8). No es un error del
paper — es que el sistema de primer orden **no está sujeto a la obstrucción de
paridad** del teorema clásico, precisamente por no ser un problema de autovalores
cuadrático. La Proposición 15 (imposibilidad del caos-acotado a `m=2`, vía
Poincaré–Bendixson) es una restricción real y ya demostrada, pero **no** es la misma
restricción que la paridad de KTC — comparten sólo el sabor ("`m=2` dócil, dimensión
alta salvaje"), no el mecanismo.

# Qué hacer con esto

1. **No** citar KTC como "instancia exacta" de la Proposición 13 ni ligar Props. 15/16 a
   su condición de paridad — esa parte de la nota original se retracta.
2. Si se cita KTC en el paper, hacerlo únicamente por el fenómeno cualitativo
   compartido (estabilización por acoplamiento antisimétrico, fragilidad ante
   disipación) — con la salvedad explícita, en el propio texto, de que el paper opera
   en un régimen de primer orden distinto del clásico y por eso no hereda (ni necesita
   heredar) la restricción de paridad. Redactar como analogía cualitativa (`≈`), no como
   identificación (`⊢` o incluso `~` fuerte).
3. La cita de Krein (1950)/MacKay (1986) para la fragilidad del umbral `c₀−a₀=2`
   (colisión de Krein, espectro puramente imaginario) sigue siendo plausible —es un
   fenómeno de sistemas lineales/Hamiltonianos en general, no depende de la estructura
   de segundo orden— pero no fue re-verificada contra la fuente primaria en esta pasada;
   marcar como pendiente si se promueve.

# Referencias

- Krechetnikov, R. y Marsden, J. E. (2007). Dissipation-induced instabilities in finite
  dimensions. (Preprint ampliado; versión publicada: *Reviews of Modern Physics*.)
  Caltech. §III.A, Teoremas 3–4 (Kelvin–Tait–Chetaev), pp. 8–11 — **fuente primaria,
  leída directamente para esta corrección**.
- Krein, M. G. (1950). A generalization of some investigations of linear differential
  equations with periodic coefficients. *Doklady Akademii Nauk SSSR*, 73, 445–448.
  (No re-verificado en esta pasada.)
- MacKay, R. S. (1986). Stability of equilibria of Hamiltonian systems. En *Nonlinear
  Phenomena and Chaos* (ed. S. Sarkar), 254–270. Bristol: Adam Hilger. (No re-verificado
  en esta pasada.)
