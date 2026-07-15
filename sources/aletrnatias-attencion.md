El uso de la función **Softmax** en los mecanismos de atención estándar (como los de la arquitectura Transformer) tiene una limitación fundamental: su complejidad computacional y de memoria es $O(N^2)$, donde $N$ es la longitud de la secuencia. Esto hace que el procesamiento de secuencias largas sea extremadamente costoso.

Para solucionar este cuello de botella computacional, la investigación en Deep Learning ha desarrollado varias alternativas que reemplazan o modifican el uso del Softmax tradicional.

### 1. Atención Lineal (Métodos basados en Kernels)

La atención lineal busca evitar el cálculo de la matriz completa de similitud cambiando el orden de las multiplicaciones matriciales. Al reemplazar la función Softmax (que impide la propiedad asociativa) con mapas de características (feature maps) basados en funciones kernel $\phi(\cdot)$, la complejidad se reduce a $O(N)$.

* **Mecanismo:** En lugar de calcular $(Q K^T) V$, se calcula $\phi(Q) (\phi(K)^T V)$.
* **Ejemplos:** * **Performer:** Utiliza un mecanismo llamado FAVOR+ para aproximar el Softmax matemáticamente mediante kernels aleatorios positivos.
* **Linear Transformer:** Utiliza funciones kernel de características como $\phi(x) = \text{elu}(x) + 1$.



### 2. Funciones de Activación Simples (ReLU / Squared ReLU)

Recientemente, se ha demostrado que no es estrictamente necesario convertir los puntajes de atención en una distribución de probabilidad que sume 1 (lo que hace Softmax).

* **Mecanismo:** Se sustituye Softmax por una función ReLU regular o elevada al cuadrado aplicada directamente a los logits, normalizando a veces por un factor escalar en lugar de una suma secuencial.
* **Ventaja:** Elimina el cálculo costoso de la función exponencial.
* **Ejemplos:** El modelo **Primer** descubrió que reemplazar Softmax por Squared ReLU mejoraba la eficiencia y la velocidad de convergencia.

### 3. Atención Esparsa (Sparse Attention)

En lugar de cambiar la función matemática en sí, estos métodos cambian *a qué* se le aplica el Softmax. Restringen la matriz de atención para que cada token no atienda a todos los demás, sino solo a un subconjunto estratégico.

* **Mecanismo:** Se utilizan patrones de atención combinados: atención local (ventana deslizante), atención global (tokens específicos que ven todo) y atención aleatoria.
* **Ejemplos:** **Longformer**, **BigBird** y **Sparse Transformer**.

### 4. Atención de Rango Bajo (Low-Rank Approximations)

Asumen que la matriz de atención Softmax de $N \times N$ tiene un rango bajo inherente y puede comprimirse sin perder mucha información.

* **Mecanismo:** Proyectan las matrices de Claves ($K$) y Valores ($V$) a una longitud fija mucho más corta $k$ (donde $k \ll N$) antes de calcular el Softmax, reduciendo la complejidad a $O(N \cdot k)$.
* **Ejemplos:** **Linformer**.

### 5. Alternativas Arquitectónicas (SSMs y RNNs Lineales)

Aunque no son un reemplazo directo de la función dentro del bloque de atención, estas arquitecturas reemplazan el mecanismo de atención auto-regresivo tradicional por completo para evitar el Softmax cuadrático.

* **Modelos de Espacio de Estados (SSMs):** Arquitecturas como **Mamba** modelan secuencias con complejidad lineal y alto rendimiento en la memoria dependiente del contexto.
* **RNNs Paralelizables:** Modelos como **RWKV** reformulan la red neuronal recurrente para que pueda entrenarse en paralelo como un Transformer, ofreciendo un costo de inferencia $O(1)$ por token.