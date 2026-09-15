src: nota de trabajo (derivación)
title: Cálculo lambda y la correspondencia de Curry-Howard (formal → computacional)
o/: Claude Code

# Cálculo lambda y Curry-Howard

Nota **intermedia**. El cálculo lambda **no** está acá por coincidencias nominales, sino por
la **correspondencia de Curry-Howard**: el puente *riguroso* de lo **formal** (el modelo
matemático que usamos) a lo **computacional / de implementación** (un programa, un
transformer). Con el acoplamiento renombrado a **`γ`** (`NUCLEO.md`), la letra `β` queda
libre para su significado propio: la **β-reducción**. Notación de `../NUCLEO.md`.

> No hay guiños. Lo que suma es **estructural**: Curry-Howard (formal↔programa), identidad =
> **punto fijo**, seguir jugando = **no-terminación**. El pun `β↔β-reducción` se descartó
> (por eso el renombre a `γ`).

---

## 1. Curry-Howard: el puente formal → computacional

La correspondencia (Howard 1980; Wadler 2015):

| lógica / formal | computación / implementación |
|---|---|
| proposición | **tipo** |
| prueba | **programa** (término) |
| normalización de la prueba | **evaluación** del programa (β-reducción) |

En nuestro caso:

- el **modelo formal** —la dinámica persona-entorno, `(V·N)/C`, la libertad `1 − γ`— es una
  **especificación**: una proposición / un tipo;
- la **implementación** —el transformer, `formula-sc-transformers.md`— es un **programa** que
  *habita* ese tipo: una prueba;
- **correr la vida** (la secuencia autoregresiva) es **evaluar** ese programa = **β-reducción**
  = normalización.

Por eso el modelo formal *tiene* implementación, y no por analogía: Curry-Howard **garantiza**
el pasaje formal↔programa. Es la versión rigurosa de "una cosa es el modelo elegante y otra la
implementación" (`caso-autovector-y-general.md`).

## 2. β-reducción = la dinámica (rigurosa)

- `(λx.M) N → M[x:=N]`: sustitución, el paso de cómputo. Correr al agente = **β-reducir** el
  término; la **vida = secuencia de β-reducciones**, de `<s>` a `</s>`.
- El acoplamiento `γ = du/dv` es **otra cosa** y por eso lleva otra letra: no hay coincidencia
  nominal que defender.

## 3. Identidad = punto fijo (rigurosa)

- El **combinador Y**, `Y F = F (Y F)`, es el operador de punto fijo. La identidad `λ'` = ser
  un **punto fijo** del entorno: `p = E p` (ideal `E p = λ p`: punto fijo *salvo escala* `λ`).
  Auto-reproducción bajo el entorno.
- **α-conversión** = igualdad salvo renombre de variables ligadas (`λx.x ≡ λy.y`): identidad
  "salvo renombre". `λ'` es `λ` salvo α — de ahí la prima.
- **η-conversión** = extensionalidad (`λx.(M x) ≡ M`): dos agentes son el mismo si actúan
  igual en todo entorno.

## 4. Seguir jugando = no-terminación (rigurosa)

- **Forma normal** = el cómputo **termina** = juego finito, alcanza `</s>`.
- **Sin forma normal** = se reduce para siempre = juego **infinito**, difiere `</s>`. El
  canónico es **Ω = `(λx.xx)(λx.xx)`**, que β-reduce a sí mismo eternamente.
- El **filo** (módulo de `λ` `= 1`, Lyapunov `0`, borde del caos): ni normaliza (muere) ni
  diverge sin estructura; donde el cómputo *con estructura* vive (Turing-completitud, regla
  110; `automatas-celulares.md`).

## 5. Alcance

El aporte riguroso es la correspondencia formal→implementación (Curry-Howard):
identidad = punto fijo (Y), seguir jugando = no-terminación (Ω), finito/infinito =
termina/no-termina. El renombre `β → γ` (que deja `β` libre para la β-reducción)
está declarado en el encabezado y en `NUCLEO.md`.

## 6. `S` y `C` no son "regla" y "dato" fijos — son la misma dualidad de cálculo lambda
(2026-07-28)

**Disparador.** El usuario, releyendo mecánica cuántica (un vector puede ser flecha,
función, matriz — no hay un tipo "correcto" fijo), pidió aplicar la misma idea a `S`
(reglas) y `C` (física): ambos pueden ser **dato o función**, según el nivel, tal como en
cálculo lambda no hay términos que sean "sólo dato" — todo término puede aplicarse o ser
aplicado, según el contexto de reducción.

**`S` es función (rápido) y dato (lento) — ya está en el paper, nunca nombrado así.** En
la capa rápida, `S` (los pesos `W_q,W_k,W_v`) es la **función**: transforma `p` en
conducta `b`. En el juego lento (§4.5 del paper), esa misma `S` —renombrada `θ`— pasa a
ser **el dato que evoluciona**: `θ̇=-ḡ(θ)` trata la regla como un punto que se mueve, no
como el operador que aplica. Es exactamente la dualidad término-que-reduce /
término-que-es-reducido: un **redex** (`(λx.M) N`) tiene `λx.M` actuando como función
sobre `N`, pero el término compuesto entero, `(λx.M) N`, es *a su vez* dato para
cualquier contexto que lo contenga. `S` es la función en un piso, el dato en el piso de
arriba — no dos objetos, el mismo objeto en dos posiciones de la misma reducción.

**`C` es dato (leído) y función (actuante) — también ya está, en `caso-autovector-y-general.md`.**
`C` (las condiciones, `C_i=W_ke_i`) es lo que se **lee** —dato que entra en la valencia
`⟨N,C_i⟩`—. Pero el entorno `E` es, literalmente, una **matriz**: `E` actúa sobre `p`
como `Ep`, un operador, no un valor. `caso-autovector-y-general.md` ya lo dice sin usar
este vocabulario ("la persona atiende al entorno... el entorno actúa sobre la persona").
Mismo patrón: `C` es dato desde adentro del cálculo de valencia, función desde la
dinámica que actualiza `p`.

**Por qué esto no es sólo una observación bonita — es Church encoding, con instancia
concreta.** La tesis de Church es que **no hace falta un tipo "dato" primitivo**: los
naturales, booleanos, pares, todo se codifica como función de orden superior (el
numeral de Church `n := λf.λx.fⁿx` es "aplicar `f`, `n` veces"). La iteración
`p_{t+1}=p_t+\eta b_t` de la Definición 1 **es**, estructuralmente, ese mismo patrón: `b`
(la conducta, una función de `p`) se aplica repetidamente, y el número de aplicaciones
—cuánto ha "corrido" el agente— juega el papel del numeral de Church que cuenta las
iteraciones. No se afirma una codificación formal (no se construyó el iterador de Church
explícito para `b`) — se señala la misma forma, disponible para desarrollar.

**Qué NO se afirma.** Esto no es una nueva demostración ni cambia ninguna definición del
paper — es una relectura del vocabulario ya existente (`S`↔regla/dato, `C`↔condición/
operador) bajo la lente que Curry-Howard ya trajo a este archivo. No aplicado a
`manuscript/paper.md`. Candidato, si se retoma: una nota breve en §2.1 o en
`ciencias-sociales-computacionales.md` (que ya tiene el marco `p`↔vector, `E`↔matriz)
señalando la dualidad dato/función explícitamente. No ejecutado, a la espera de
autorización.

Referencias: Church 1936, Barendregt 1984 (cálculo lambda); Howard 1980, Wadler 2015
(Curry-Howard). Ver `bibliografia.md` §12.
