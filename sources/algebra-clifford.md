src: síntesis (destilada; "ClifforNet", su tabla comparativa y el reclamo O(N) se descartan)
title: Álgebra de Clifford — una valencia multivector con término de conflicto (trabajo futuro)
o/: Claude Code

# Clifford / álgebra geométrica: la valencia que no descarta el conflicto

**Trabajo futuro.** No es un paso intermedio del argumento del paper: es una dirección de
modelado simbólico. Se anota para no perderla y para fijar qué afirma y qué no.

## 1. La identidad de grado 0: real pero trivial

El producto geométrico de dos vectores es `ab = a·b + a∧b` (parte simétrica escalar + parte
antisimétrica bivector). Proyectando al grado 0: `⟨q k⟩₀ = q·k`. Es decir: el `QKᵀ` de la
atención estándar es la componente escalar del producto geométrico.

Esto es **cierto y trivial**: re-etiqueta el producto punto. **No** refuerza la Observación 1
del paper (la identidad exacta conducta = atención; antes "Prop. 1"); escribir `α = ⟨N C⟩₀`
no gana ningún teorema. La fuente cruda lo vendía como subsunción profunda; no lo es.

## 2. La dirección genuina: el conflicto que `α` descarta

La valencia escalar `α = ⟨N,C⟩` retiene solo el **alineamiento** entre necesidad y
condición. El término cuña `N∧C` (bivector) es el plano orientado entre ambas: la parte de
la relación necesidad–condición que **no** es alineamiento — el **"conflicto"**, con
orientación, que el escalar tira. Una **valencia multivector**

    α_mv = ⟨N,C⟩ + N∧C

llevaría los dos términos. Lectura de campo: una valencia de Lewin con *dirección de
desacuerdo*, no solo signo y magnitud.

Estatus: **lenguaje de modelado a nivel del modelo** (agnóstico de implementación). Su
promesa plausible es simplificar la manipulación simbólica de la teoría —qué se conserva,
qué rota, qué conmuta—, no eficiencia ni superioridad empírica. Nada de esto está
desarrollado.

## 3. Trabajo real en el área (lo citable)

- **GATr** — Brehmer, de Haan, Behrends y Cohen (2023), *Geometric Algebra Transformer*,
  NeurIPS 2023, arXiv:2305.18415: atención sobre multivectores del álgebra geométrica
  proyectiva, equivariante E(3).
- **Clifford Group Equivariant Neural Networks** — Ruhe, Brandstetter y Forré (2023),
  NeurIPS 2023, arXiv:2305.11141: capas equivariantes construidas sobre el grupo de
  Clifford, respetando la graduación multivector y el producto geométrico.

Ambos muestran que redes/atención sobre multivectores existen y son sólidas; resuelven
**geometría** (equivariancia), no nuestra semántica `S/C`. La transferencia es exactamente
el trabajo futuro.

## Descartes de la fuente cruda

"ClifforNet", el reclamo de complejidad `O(N)` y la tabla comparativa: preprint marginal y
sobrevendido; nada de eso es carga estructural. Fuera.

Conexión: es el mismo puente simbólico de `godel-lagrange-wittegtein.md` §2 —un lenguaje
para `S`, no un mecanismo nuevo—. Identificadores: `bibliografia.md` §17.
