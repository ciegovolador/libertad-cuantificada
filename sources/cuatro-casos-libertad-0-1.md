src: nota de referencia (síntesis)
title: Las dos libertades en 0 y 1 — los cuatro casos límite
o/: Claude Code

# Los cuatro casos: γ, |λ| en 0 y 1

Verbatim de la discusión, para referencia futura y/o el paper. Las dos libertades:
**libertad-de-meta** `1−γ` (¿puedo cambiar el mundo?) y **libertad-de-continuación** `|λ|`
(¿puedo seguir siendo yo?). Aquí, sus valores en los dos puntos especiales `0` y `1`.

## Tabla de los cuatro casos

| valor | `γ` — libertad-de-meta `1−γ` | `\|λ\|` — libertad-de-continuación |
|---|---|---|
| **= 1** | **cinta** (filo de-meta): libertad-de-meta **nula** — el esfuerzo no cierra la brecha | **filo**: continuación **máxima** — la persona se preserva y sigue jugando |
| **= 0** | **entorno inerte**: libertad-de-meta **máxima** (`1−γ=1`); punto neutro (con `γ<0` = el entorno ayuda) | **aniquilación** (`E p = 0`): continuación **nula** — `</s>` por absorción total en un paso |

Los dos "unos" (`γ=1`, `|λ|=1`) son la misma frontera crítica a dos escalas (§5 del cuadro),
pero de **libertades opuestas** en valor; los dos "ceros" **no** son análogos (ver abajo).

---

## γ = 0 — el entorno inerte (máxima libertad-de-meta)

`γ = du/dv = 0`: la meta **no reacciona** a tu esfuerzo. Entonces `1−γ = 1`: cada unidad de
esfuerzo cierra una unidad entera de brecha. Es la libertad-de-meta **máxima**, y ya está en
NUCLEO §5 ("sin acoplamiento… P se autorregula sola").

- **Recupera el caso estático.** γ=0 = el segundo jugador **no juega**; la persecución de §3
  degenera en el problema de un cuerpo persiguiendo una meta fija (el trasfondo estático de §5).
  El acoplamiento es lo que hace del entorno un jugador; sin él, vuelve a ser decorado.
- **Es el punto neutro, no el tope.** El marco admite `γ < 0`: un entorno que **se corre a tu
  favor** cuando empujás (te ayuda), con `1−γ > 1`. Así que γ=0 es la frontera entre "el entorno
  ayuda" (γ<0) y "el entorno resiste" (0<γ<1), no el máximo absoluto. ⚠ **"Más ayuda" no es un
  régimen dinámicamente mejor** (`tabla-periodica-extensiva.md` §5): en el caso bilateral la ayuda
  **oscila** (`λ = ±i·√|γ|`), el mínimo de `|λ|` está exactamente en `γ=0`, y con `γ < −1` el
  sistema **sobre-corrige y escapa** — muerte, igual que `γ > 1`.
- En las dos rutas: γ=0 = la **ruta de acción** (cambiar `C`) tiene ganancia perfecta — actuar
  sobre el mundo siempre funciona, sin rebote.

## |λ| = 0 — la aniquilación (cero libertad-de-continuación)

`E p = 0`: la persona está en el **núcleo** (kernel) del entorno; `E` la mapea a **nada** en un
paso. Es la **disolución total** — el extremo de `|λ|<1` (absorción/socialización) llevado al
límite: no es encogerse gradual, es un `</s>` **instantáneo** por absorción. Libertad-de-
continuación = 0. (En el caso general no-autovector, el análogo es un **valor singular cero** en
la SVD: una dirección que el entorno colapsa entera.)

Y acá el punto lindo: **la muerte está en los dos lados del filo**. `|λ|=0` (implosión, te
disolvés) y `|λ|→∞` (explosión, escalás sin freno) son **ambos** `</s>`; sólo `|λ|=1` es vida.
En la escala de Lyapunov: `|λ|=0 ⇒ Λ=−∞` (aniquilación; Clase 1: se apaga) y `|λ|=∞ ⇒ Λ=+∞`
(**escape**; ⚠ no es la Clase 3 — el caos de Clase 3 es **acotado**, y el escape exige estado no
acotado), con el filo en `Λ=0`. El cuchillo tiene dos caídas.

## Por qué NO son simétricos (el insight)

Uno esperaría, por el emparejamiento de las dos libertades, que γ=0 y |λ|=0 fueran análogos.
**No lo son:** γ=0 es el **mejor** caso de-meta (sin resistencia → libertad máxima), y |λ|=0 es
el **peor** caso de continuación (aniquilación → muerte). La razón es estructural:

- **γ** mide **resistencia/acoplamiento** → su punto neutro es `0` (nada de resistencia = libre);
  la libertad es un **margen** `1−γ` con cruce en γ=1.
- **|λ|** mide **preservación** → su punto neutro es `1` (identidad intacta); la libertad es un
  **filo** con muerte a ambos lados (`0` y `∞`).

O sea: el "cero" cae en lugares morales opuestos porque son cantidades de tipo distinto — una
ganancia (0 = neutro) vs un factor de preservación (1 = neutro, 0 = borrado). En las dos rutas:
|λ|=0 es la ruta de **percepción** en su extremo fatal — la cultura (`μ'`) sobrescribe del todo
la identidad (`λ'→0`), la persona se vuelve puro entorno, sin sí-mismo.

**En una línea:** γ=0 = "estás solo y nada te frena" (de-meta máxima); |λ|=0 = "el mundo te
borra de un golpe" (continuación nula, un `</s>` por absorción total).

---

Relacionado: `NUCLEO.md` §5 (γ=0; regímenes por |λ|), paper §4 (las dos libertades + tabla de
los cuatro casos), `caso-autovector-y-general.md` (kernel/SVD/valores singulares nulos),
`cuadro-comparativo-teorias.md` §5 (el mismo umbral a tres escalas).
