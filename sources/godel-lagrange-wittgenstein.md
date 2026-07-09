src: síntesis (destilada; tres piezas en orden de prioridad, con sus alcances corregidos)
title: Lagrange–Kripke, Wittgenstein, Gödel — existencia de regla, significado como uso, límites
o/: Claude Code

# Tres piezas: existencia de regla, puente simbólico, límites del sistema

Nota **intermedia**. Tres piezas independientes, en orden de prioridad. Cada una con lo que
prueba y lo que no. Identificadores: `bibliografia.md` §15 y §18.

## 1. Lagrange + Kripke: siempre existe una regla por los puntos — y nunca alcanza

**Existencia (⊢).** Para cualquier conjunto finito de pares (condición → valor deseado)
`(x₀,y₀),…,(xₙ,yₙ)` con condiciones distintas, existe un polinomio de grado ≤ n que pasa
exactamente por todos (interpolación de Lagrange; forma moderna estable: Berrut–Trefethen
2004). Y las reglas polinómicas viven dentro del espacio de reglas de AC: las reglas
aditivas 90/150 son exactamente las lineales sobre GF(2) (paper, Ap. B), y toda tabla de
regla booleana es un polinomio sobre GF(2) (su forma normal algebraica — álgebra elemental).
En vocabulario del proyecto: para finitas demandas "en la condición `Cᵢ`, valer `Vᵢ`"
siempre existe una `S` que las satisface **sobre la muestra**.

**Subdeterminación (Kripke 1982).** Infinitas reglas pasan por la misma muestra finita y
divergen fuera de ella (*quus* vs *plus*: ningún conjunto finito de casos pasados determina
la aplicación futura). Elegir "la" regla exige un prior —simplicidad, uso, la norma `μ'`—
que no está en los datos.

⚠ **Qué afirma y qué no.** Esto es existencia de una regla que **ajusta** finitos pares
entrada→salida. Es estrictamente **más débil** que alcanzar un *estado* deseado como
atractor dinámico: la alcanzabilidad —que la dinámica lleve la forma `C` a la forma-meta y
la retenga— es una afirmación aparte y más fuerte, que la interpolación **no** da. La
versión fuerte queda abierta.

≈ Contracara de la Prop. 2 (lectura, no teorema): medir `γ` con finitos sondeos también
deja la curva `u(v)` subdeterminada fuera del tramo sondeado —el valor medio de la Prop. 2
da `γ(ξ)` solo en `(v₁,v₂)`—. El mismo fantasma de Kripke, en versión `C¹`.

## 2. Wittgenstein: del significado-como-uso al modelo formal (puente conceptual)

Significado = uso en el lenguaje (*Investigaciones filosóficas*, 1953). La hipótesis
distribucional lo operacionaliza: una palabra se caracteriza por sus contextos de uso. En
el modelo formal, los pesos `w = softmax(⟨N,C⟩/√d)` sobre el contexto son una
**cuantificación del uso-en-contexto**, y la subjetividad simbólica `S = V·N` se realiza
como embeddings (word2vec; `NUCLEO.md` §0 "S se cuantifica").

Estatus exacto: es el **puente conceptual** que autoriza pasar de la subjetividad simbólica
al modelo de atención. **No** es una formalización de los juegos de lenguaje, y **no**
afirma que la atención *sea* el significado.

**Advertencia (se cita como tal, nunca como apoyo):** Bender–Koller 2020 argumentan que la
forma sola no da el significado. El puente es una elección de modelado con ese límite
declarado.

Es el mismo puente simbólico de `algebra-clifford.md` §2: un lenguaje para `S` a nivel del
modelo, no un mecanismo nuevo.

## 3. Gödel: ¿dónde cae el sistema entero? (trabajo futuro)

Primer teorema de incompletitud (Gödel 1931): todo sistema formal consistente que contenga
la aritmética tiene enunciados verdaderos indecidibles; segundo: no prueba su propia
consistencia.

Para el proyecto esto es una **pregunta abierta, no un paso de carga**: si el marco
—reglas, juegos acoplados, la tabla periódica— se formaliza como sistema con aritmética
suficiente (y el peldaño Turing-completo de la escalera de memoria, `bisimulacion.md` §2,
dice que la hay), entonces preguntas sobre su propio largo plazo pueden ser indecidibles
*dentro* del marco. Es el techo del hilo de la irreducibilidad ("predecir exige correr",
`bisimulacion.md` §3): de "sin atajo general" a "sin respuesta dentro del sistema".

Lo que **no** se hace: usar a Gödel como metáfora psicológica ("puntos ciegos" del
detective, etc.) — sobre-alcance descartado de la fuente cruda.
