src: síntesis (consolidación)
title: Complejidad combinatoria — los tokens que forman cada vector y matriz
o/: Claude Code

# Complejidad combinatoria

Consolida el material disperso en `NUCLEO.md §10`, `cuadro-comparativo-teorias.md` y
`bibliografia.md §10`. Idea central: **la complejidad no está en la cantidad de elementos sino
en cómo se combinan.**

## 1. Los tokens forman el vector y la matriz

Todo agente está hecho de **building blocks** (tokens). El **vector `p`** (la persona) y la
**matriz `E`** (el entorno/red) son cada uno una **combinación** de sus tokens:

- **`p`** (individuo): sus valores `V` y necesidades `N` son sus tokens; `S = V·N` **ya es una
  combinación** de ellos.
- **`E`** (estructura): sus regiones/agentes `eᵢ` son sus tokens; la matriz es cómo se enlazan.

La conducta `b = Σ wᵢ Vᵢ` es el **producto** de esas combinaciones: el espacio de conductas
posibles. Más modos de recombinar = más **libertad** en esa ruta.

## 2. Combinatoria de `S` vs de `C`

- **combinatoria de `S`** — los modos de valorar y necesitar (ruta de **percepción**; en un LLM,
  los **parámetros**).
- **combinatoria de `C`** — las capacidades (ruta de **acción**; en un LLM, los **tokens /
  contexto**).

El término del proyecto es **combinatoria**; "económica" es sólo la **instancia sobre `C`**.

## 3. La instancia externa: complejidad económica

- **Hidalgo–Hausmann 2009** (`building blocks of economic complexity`): la riqueza de un país =
  cómo se combinan sus **capacidades** (building blocks) en productos. Medida por **diversidad ×
  ubicuidad**. Es la complejidad combinatoria de **`C`**, ya cuantificada.
- **Hidalgo 2015** (*Why Information Grows*): la información como el sujeto que crece al
  combinarse; el ancla más cercana a la complejidad de **`S`** (la red de `S`, aún abierta —
  ver `ciencias-sociales-computacionales.md` §4).
- Mismo principio en **Wolfram/Conway**: reglas simples que se combinan → comportamiento
  complejo (§8).

## 4. El punto crítico: percolación

Al combinar, **un solo** elemento nuevo (un meme, un token, una capacidad) puede cruzar un
**umbral** y reorganizar todo de golpe: **percolación** (Broadbent–Hammersley 1957), **modelos
de umbral** (Granovetter 1978). **Insight** del lado de `S`; **tipping point** del lado de `C`.
Es la misma criticidad del **borde del caos** (§8) y del umbral a tres escalas
(`γ=1`/`|λ|=1`/`Λ=0`).

## 5. ⚠ Entropía ≠ complejidad

La entropía máxima es **ruido** (Clase 3); la nula es **orden congelado** (Clase 1). La
complejidad combinatoria vive en entropía **intermedia** (información mutua máxima) — el borde
del caos, Clase 4. "Más entropía" **no** es "más complejo".

## 6. Dónde vive y con qué se conecta

- Definición y rutas: `NUCLEO.md §10`.
- Tabla comparativa (complejidad combinatoria de `S` vs `C`): `cuadro-comparativo-teorias.md`.
- Bibliografía: `bibliografia.md §10` (Hidalgo–Hausmann 2009, Hidalgo 2015) y §11 (redes:
  Barabási–Albert, Watts–Strogatz, Borondo–Hidalgo).
- Es la **complejidad del vector `p` y la matriz `E`** — el lado cuantitativo del encuadre
  `p` (psicología) ↔ `E` (sociología/redes) de `ciencias-sociales-computacionales.md`.
