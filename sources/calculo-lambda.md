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

## 5. ¿Suma o resta? (evaluación honesta)

- **Suma (riguroso):** la correspondencia formal→implementación (Curry-Howard) es el aporte
  central; identidad = punto fijo (Y); seguir jugando = no-terminación (Ω); finito/infinito =
  termina/no-termina.
- **Descartado:** el guiño `γ ↔ β-reducción` — misma letra, cosas distintas. Por eso el
  renombre `β → γ`.

Referencias: Church 1936, Barendregt 1984 (cálculo lambda); Howard 1980, Wadler 2015
(Curry-Howard). Ver `bibliografia.md` §12.
