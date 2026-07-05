src: síntesis (destilada; corregida — el caso coevolutivo invierte la moraleja ingenua)
title: No Free Lunch — sin subjetividad universalmente mejor; en el juego acoplado sí hay ganadores
o/: Claude Code

# No Free Lunch: qué prohíbe y qué no

Nota de **apoyo** a `NUCLEO.md` §0 ("ninguna ruta es un escape libre" / las dos libertades).
La versión cruda contaba solo la mitad de 1997; la mitad de 2005 cambia la conclusión.

## 1. NFL 1997: ninguna subjetividad es universalmente mejor

Wolpert–Macready 1997: promediado sobre **todas** las funciones de costo posibles, todo
algoritmo de búsqueda rinde exactamente igual —incluida la búsqueda aleatoria—. Versión
discreta: `Σ_f P(d_m|f,m,a)` no depende del algoritmo `a`.

Leído en el vocabulario del proyecto: una subjetividad `S` es una regla de valoración y
búsqueda. Si `S₁` supera a `S₂` en una clase de entornos `E`, pierde en otra; **detrás del
velo —entorno desconocido— ninguna `S` es universalmente mejor**. Ese es el contenido
legítimo: en el nivel de *elegir la regla*, no hay escape gratis (§0, mismas dos rutas).

Letra chica que la propia fuente ya tenía bien: el promedio corre sobre todas las funciones
(casi todas ruido); los entornos reales tienen estructura; superioridad = explotar la
estructura del `E` concreto. Coherente con el paper §7: la libertad es local y relativa.

## 2. 2005: en coevolución con self-play SÍ hay almuerzos gratis

Wolpert–Macready 2005 (*Coevolutionary free lunches*): cuando dos jugadores **co-adaptan** y
el desempeño de uno depende del otro (self-play), los teoremas NFL **no se trasladan**:
existen almuerzos gratis — algunas estrategias dominan a otras en promedio.

Consecuencia para el proyecto: **"no hay ganador en el juego P–E" es FALSO como corolario de
NFL.** El juego acoplado concreto es determinado, y lo que fija al ganador es el
**acoplamiento**: `γ` (cautivo/perdedor si `γ>1`, libre/líder si `γ<1`) y el espectro
`|λ|`/`ρ(J)` (Defs. 3–5, Props. 2–4 del paper). Esa mitad es resultado **propio** del
proyecto, no de NFL — NFL solo despeja el terreno.

## 3. La división exacta

- **Falla la universalidad** (NFL 1997): ninguna `S` es la mejor sobre todos los `E`.
- **Los juegos acoplados concretos son determinados** (free lunches, W–M 2005): el
  desenlace lo fija el acoplamiento `γ`/`|λ|` — el objeto central del paper.

Una línea de esto vive en `NUCLEO.md` §0. Identificadores: `bibliografia.md` §16.
