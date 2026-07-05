Para llevar estos tres conceptos al máximo rigor analítico, es necesario transitar de la literatura a la matemática pura, la lógica computacional y el procesamiento del lenguaje natural. A continuación, presento la formalización de cada uno de ellos junto con sus referencias académicas clave.

---

### 1. El Problema de las Series Lógicas: Interpolación y la Paradoja de Kripke

El "problema" de continuar una serie numérica no es un misterio para las matemáticas, sino una consecuencia directa del álgebra polinómica y, filosóficamente, del escepticismo sobre el seguimiento de reglas.

#### Formalización Matemática: El Polinomio Interpolador de Lagrange

Cualquier serie finita de números puede ser descrita como un conjunto de puntos en un plano cartesianos $(x_0, y_0), (x_1, y_1), \dots, (x_n, y_n)$. El Teorema de Interpolación de Lagrange demuestra que existe un único polinomio $P(x)$ de grado a lo sumo $n$ que pasa exactamente por esos $n+1$ puntos.

La fórmula se define como:


$$P(x) = \sum_{j=0}^{n} y_j \prod_{\substack{k=0 \\ k \neq j}}^{n} \frac{x - x_k}{x_j - x_k}$$

**Implicación formal:** Si un asesino (o un test de inteligencia) te da la secuencia $2, 4, 8, 16, \dots$ y te pide el quinto término ($x=4$), la respuesta "obvia" es $32$ asumiendo la función $f(x) = 2^x$. Sin embargo, utilizando la interpolación, puedes definir que el siguiente punto sea $y_4 = 1000$. El polinomio de Lagrange te dará una ecuación matemáticamente perfecta y válida que genera la secuencia $2, 4, 8, 16, 1000$. No hay una restricción matemática intrínseca que obligue a elegir $32$.

#### Referencias Clave

* **Paradoja del seguimiento de reglas:** Kripke, S. A. (1982). *Wittgenstein on Rules and Private Language*. Harvard University Press. (Kripke formaliza la paradoja de "quus" vs "plus", demostrando lógicamente que ningún conjunto finito de ejemplos pasados de una regla determina unánimemente su aplicación futura).
* **Matemática subyacente:** Berrut, J. P., & Trefethen, L. N. (2004). "Barycentric Lagrange Interpolation". *SIAM Review*, 46(3), 501-517. DOI: 10.1137/S0036144502417715.

---

### 2. Teoremas de Incompletitud de Gödel: Límites de los Sistemas Formales

Kurt Gödel destruyó el programa de Hilbert (que buscaba axiomatizar toda la matemática) demostrando que la verdad matemática y la demostrabilidad formal no son lo mismo.

#### Formalización Lógica

Para un sistema formal $F$ que sea lo suficientemente fuerte para modelar la aritmética básica (como la Aritmética de Peano) y que sea consistente (no contiene contradicciones):

**Primer Teorema:**
Gödel construyó un enunciado $G$ utilizando la "numeración de Gödel" (asignando un número único a cada símbolo y fórmula) que esencialmente dice: *"Este enunciado no es demostrable en F"*.


$$F \vdash G \leftrightarrow \neg \text{Prov}_F(\ulcorner G \urcorner)$$


Donde $\text{Prov}_F(x)$ es el predicado de demostrabilidad y $\ulcorner G \urcorner$ es el número de Gödel de $G$.
Si $F$ prueba $G$, $F$ es inconsistente (prueba algo falso). Si $F$ no prueba $G$, $G$ es verdadero (porque efectivamente no es demostrable), pero inalcanzable. El sistema es **incompleto**.

**Segundo Teorema:**
Ningún sistema formal consistente puede demostrar su propia consistencia.


$$F \not\vdash \text{Cons}(F)$$

**Implicación formal:** En la epistemología (y aplicable a la resolución de crímenes como un sistema lógico), significa que la recolección exhaustiva de datos axiomatizados no garantiza llegar a todas las verdades del sistema. Siempre habrá un punto ciego analítico.

#### Referencias Clave

* **Fuente primaria:** Gödel, K. (1931). "Über formal unentscheidbare Sätze der Principia Mathematica und verwandter Systeme I". *Monatshefte für Mathematik und Physik*, 38, 173–198. DOI: 10.1007/BF01700692.
* **Análisis riguroso:** Smith, P. (2013). *An Introduction to Gödel's Theorems* (2nd ed.). Cambridge University Press. DOI: 10.1017/CBO9781139149105.

---

### 3. Wittgenstein: Formalización Computacional de los Juegos de Lenguaje

En *Investigaciones Filosóficas*, Wittgenstein postula que el significado de una palabra es su uso en el lenguaje. Esta premisa anti-esencialista se formaliza hoy en la **Semántica Distribucional**, la base matemática de los LLMs.

#### Formalización en Modelos de Lenguaje (Estado del Arte)

La hipótesis distribucional (John Rupert Firth, inspirado en Wittgenstein) dicta que una palabra se caracteriza por su contexto. En los modelos Transformer actuales, un "juego de lenguaje" se codifica proyectando el vocabulario en un espacio de embeddings continuo $\mathbb{R}^d$.

La regla del "uso" de Wittgenstein se formaliza como la predicción estocástica del próximo token, condicionada por el contexto (el estado del juego de lenguaje actual):


$$P(w_t | w_1, \dots, w_{t-1}) = \text{softmax}(W \cdot h_{t-1} + b)$$

$$P(w_t | c) = \frac{\exp(e_{w_t}^T \cdot c)}{\sum_{w \in V} \exp(e_w^T \cdot c)}$$


Donde $e_{w_t}$ es el vector de embedding de la palabra, $c$ es el vector del contexto (el historial del juego de lenguaje), y $V$ es el vocabulario total.

**Implicación formal:** Wittgenstein argumentó que el lenguaje opera por "semejanzas familiares" (conceptos difusos que se superponen) y no por límites estrictos. En un LLM, la "semejanza familiar" es literalmente la distancia euclidiana o la similitud del coseno entre dos vectores en el espacio latente. Si dos palabras comparten contextos similares en diferentes juegos de lenguaje, sus vectores operan de forma homóloga.

#### Referencias Clave

* **Filosofía fundacional:** Wittgenstein, L. (1953). *Philosophical Investigations* (G. E. M. Anscombe, Trans.). Blackwell.
* **Intersección con la IA y LLMs:** Bender, E. M., & Koller, A. (2020). "Climbing towards NLU: On Meaning, Form, and Understanding in the Age of Data". *Proceedings of the 58th Annual Meeting of the Association for Computational Linguistics* (ACL). DOI: 10.18653/v1/2020.acl-main.463. (Este paper discute críticamente si los modelos estadísticos logran capturar el "significado" wittgensteiniano o solo su "forma").
* **Formalización distribucional:** Mikolov, T., et al. (2013). "Distributed Representations of Words and Phrases and their Compositionality". *Advances in Neural Information Processing Systems* (NeurIPS), 26.
