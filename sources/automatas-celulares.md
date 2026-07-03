src: nota de trabajo (derivación)
title: Cómo la teoría se traduce a autómatas celulares (Life, Wolfram, Langton)
o/: Claude Code

# La teoría en un autómata celular

Nota **intermedia**. Expande `../NUCLEO.md` §8: cómo el marco persona–entorno–libertad
se instancia en un autómata celular (AC), usando el *Game of Life* de Conway y las
clases de Wolfram como realizaciones concretas. Notación canónica de `../NUCLEO.md`;
referencias verificadas en `bibliografia.md` §8.

---

## 1. El mapeo base

Un AC es una grilla `L`, una configuración global `c: L → {estados}` y una **regla
local** `φ` (vecindario → próximo estado de la celda) que se aplica en paralelo,
`c ↦ Φ(c)`.

| teoría | autómata celular |
|---|---|
| entorno `E` | la configuración global `c` (todo el tablero) |
| persona `P` | un **subconjunto** de celdas `Σ ⊂ L` que seguimos como entidad coherente (un patrón) |
| estado `p` | la sub-configuración `c|Σ` (el patrón y su soporte) |
| interacción / acoplamiento `γ` | cómo la regla `φ` acopla las celdas de `P` con las de `E` en su vecindario |
| conducta `b` | la transformación del patrón por paso (su *output*): `b = Φ(c)|Σ` recentrado |
| locomoción | el patrón se traslada: el soporte `Σ` se desplaza |

La regla es **única y global**, pero la dinámica *efectiva* de `P` depende de `E`: sus
vecinos son celdas del entorno (fondo, otros patrones, muros). Por eso `P` no evoluciona
en el vacío —su conducta responde a `E`— y eso es el acoplamiento. El **entorno también
juega**: otros patrones y el fondo cambian y reaccionan; la "meta móvil" de la persona es
`E` corriendo su propia dinámica.

## 2. Diccionario de fenómenos (Game of Life)

En *Life* (Conway; Gardner, 1970) toda la dinámica emerge de reglas locales de
nacimiento / supervivencia / muerte (B3/S23). Cada concepto del núcleo tiene su patrón:

- **glider / nave** = **locomoción**: `p_{t+1} = p_t + η·b_t` con `b` = traslación (un glider avanza (1,1) cada 4 pasos).
- **still life** (bloque, colmena) = **`b → 0`**: punto fijo, equilibrio dinámico.
- **oscilador** (blinker, pulsar) = **autovector**: órbita periódica; el patrón es un modo propio del mapa a `k` pasos.
- **cañón / puffer** = **seguir jugando** (juego infinito): actividad no acotada, difiere `</s>`.
- **semilla inicial** = `<s>` (**nacimiento**) · **extinción del patrón** = `</s>` (**muerte**).
- **eater / muro / still life bloqueante** = **barrera**.

## 3. Regímenes: la tricotomía y las cuatro clases de Wolfram

La **tricotomía** (`γ<1 / γ=1 / γ>1`) es la versión **local y escalar** —qué pasa cuando
`P` "empuja" un poco más—. La clasificación de **Wolfram (1984, 2002)** es la versión
**global**: el comportamiento asintótico de todo el AC cae en cuatro clases, que **se
alinean** con nuestros regímenes. ⚠ El objeto correcto es el **exponente de Lyapunov `Λ`**
(el AC es no lineal), **no** el radio espectral `ρ` —que sólo tiene sentido para el operador
lineal de `NUCLEO.md` §5, no para el autómata—:

| clase | comportamiento | nuestro régimen |
|---|---|---|
| 1 | se apaga a un estado homogéneo | colapso a un `</s>` trivial (`Λ<0`) |
| 2 | fijo o periódico | orden `Λ≤0` (`b→0` punto fijo, u osciladores `\|λ\|=1`) |
| 3 | caótico (regla 30) | expansivo `Λ>0` (fuga) |
| 4 | estructuras complejas que interactúan (regla 110, Turing-completa; Cook, 2004) | **cerca del filo del caos** `Λ≈0`: juego infinito |

⚠ `|λ|=1` es **necesaria y no suficiente** para la Clase 4: los osciladores de la Clase 2
también la cumplen. La estabilidad marginal lineal no equivale a la complejidad de la Clase 4.

## 4. El "esfuerzo" y el borde del caos (Langton)

¿Cuál es el "esfuerzo" `v` que se perturba para medir `γ` en un AC? Un candidato natural
es un **parámetro de control de la regla**. Langton (1990) define uno —la fracción de
transiciones de la tabla de reglas que van a un estado no-quiescente— que, al crecer,
lleva al AC por una **transición de fase** de orden a caos; el máximo de complejidad
(cómputo, estructuras persistentes) estaría en un valor crítico, el **borde del caos**, que
se asociaría con la Clase 4 de Wolfram. ⚠ Esto es una **hipótesis** (Langton/Packard),
**objetada** por Mitchell, Hraber y Crutchfield (1993): al evolucionar AC por algoritmo
genético, las reglas capaces de computar **no** se concentraron en el valor crítico. Tratar
la correspondencia como analogía, no como hecho establecido.

> ⚠ **Homónimo.** El parámetro de Langton se nota `λ` en su literatura; **no es** nuestra
> `λ'` (identidad de `P`). Acá lo llamamos `λ_L` (Langton) para no pisarlo.

Barrer `λ_L` barre el campo: `λ_L` bajo → Clase 1/2 (orden congelado); `λ_L` alto →
Clase 3 (caos); `λ_L ≈ λ_c` → Clase 4 (borde). Esto obliga a una distinción fina entre
**dos libertades**:

- **local** (`1-γ`, respecto de una meta): puede ser alta en el orden (Clase 2), donde
  todo converge predeciblemente.
- **de continuación** (poder **seguir jugando**, juego infinito): es **máxima en el borde
  del caos** (Clase 4), no en el orden.

En el orden (Clase 1/2) la vida se congela pronto —hay convergencia pero no juego: un
`</s>` temprano—. En el caos (Clase 3) ninguna estructura persiste —dissolución, otro
`</s>`—. Sólo en la Clase 4 hay estructuras que interactúan indefinidamente: el juego
continúa. **La libertad-como-continuación no vive en el orden ni en el caos, sino en el
filo.** Predecir bien no es lo mismo que seguir jugando.

En el lenguaje de autovalores (`NUCLEO.md` §5): el borde es el módulo de `λ = 1` —el
entorno preserva a la persona como su propio modo (identidad, `E p = λ p`)—; el orden es
módulo `< 1` (absorción) y el caos, módulo `> 1` (explosión). Ojo: `E p = λ p` es el caso
**ideal y raro**. En Life, esos autovectores son justo los patrones que **sobreviven**
(gliders, osciladores, still-lifes); una sopa genérica **no** es autovector y se transforma
o se disuelve. El caso general y su implementación (doble atención + destilación) están en
`caso-autovector-y-general.md`.

## 5. Irreducibilidad computacional ≡ no-introspección

Wolfram llama **irreducibilidad computacional** al hecho de que, para saber qué hará un AC
de Clase 4, no hay atajo analítico: hay que *correrlo*. Es exactamente nuestra
**no-introspección** (`NUCLEO.md` §6): el régimen no se lee del estado; hay que perturbar
y observar. El AC da una prueba independiente de la tesis central —la libertad se mide, no
se siente— y también del **costo de saber**: correr la simulación (o la vida) es el precio.

## 6. Cómo medir γ en un autómata (experimento)

Operacionalizar `γ̂ = 1 + Δṡ/Δv` en un AC:

1. Definir una **meta**: una región/configuración objetivo; la **brecha** `s` = distancia
   (p. ej. Hamming) del patrón `P` a esa meta.
2. Definir un **esfuerzo** `v`: la tasa a la que `P` inyecta/voltea celdas, o el parámetro
   `λ_L` de la regla local en el vecindario de `P`.
3. **Perturbar** `v` (dos niveles) y medir `Δṡ` → estimar `γ̂`; clasificar el régimen
   (Zenón / cinta / Reina Roja) y ubicarlo respecto de las cuatro clases.

## 7. Próximos pasos (→ `analysis/`)

- Simulador de *Life*: seguir un glider frente a un eater; medir locomoción y `b→0`.
- AC elemental 1D: barrer las 256 reglas, clasificar la clase de Wolfram y relacionarla
  con `λ_L` y con `γ̂`; ubicar el borde del caos (regla 110, Clase 4).
- Conectar con el juego persona–entorno de `formula-sc-transformers.md`: un patrón
  aprendido (`P`) que maximiza su continuación en un tablero adversario (`E`).

Referencias: Conway/Gardner 1970; Wolfram 1984, 2002; Cook 2004; Langton 1990
(ver `bibliografia.md` §8).
