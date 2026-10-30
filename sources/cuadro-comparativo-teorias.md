src: síntesis de trabajo (cuadro comparativo)
title: Cuadro comparativo — todas las teorías y disciplinas del proyecto
o/: Claude Code

# Cuadro comparativo de teorías y disciplinas

Modelado sobre la tabla de "Gran Unificación" del final de `procesamiento-predictivo.md`
(Freud ↔ termodinámica ↔ Bayes ↔ neurociencia). Aquí se extiende a **todas** las teorías
que el proyecto usa. La tesis: cada disciplina es una **proyección del mismo esqueleto** —un
sistema, inmerso en un campo que responde, emite una conducta para cerrar una brecha/error;
el campo reacciona (acoplamiento) y el sistema **preserva su identidad, se disuelve o
explota**; la libertad es el margen que lo deja **seguir jugando**—. Notación de `NUCLEO.md`.

Los puentes se marcan **[ID]** (identidad matemática), **[AN]** (analogía evocadora) o
**[ref]** (referencia conceptual/histórica, no formalizada).

---

## 1. Tabla maestra (el esqueleto común, columna a columna)

| Disciplina / fuente | Qué persiste (el "yo") | El campo / lo otro | El problema (brecha/error) | El mecanismo (solución) | Parámetro / régimen | Símbolo del proyecto |
|---|---|---|---|---|---|---|
| **Teoría de campo** (Lewin 1936) | la persona `p` (su tensión) | el espacio vital / entorno `E` | tensión, barrera | locomoción hacia la valencia | — (cualitativo → el proyecto lo hace `γ`) | `B=f(P,E)`, `p`, `E` |
| **Atención / Transformers** (Vaswani 2017) · **H3** | el token/estado `p` (query `N`) | regiones `eᵢ` (keys `C`, values `V`) | qué atender (relevancia) | `softmax(QKᵀ/√d)·V`: valores pesados por afinidad | pesos softmax; conexión residual | `b=(V·N)/C`; `N→Q, C→K, V→V` |
| **Procesamiento predictivo** (Friston 2010; Helmholtz, Clark, Barrett) | el modelo interno / prior | el mundo / datos sensoriales | **error de predicción** / sorpresa | **un ciclo de atención**, con dos rutas: percibir (cambiar `S`) o **actuar** (cambiar `C`) | precisión (ponderación del error) | **caso base** de `b`; dos rutas = los dos términos de `S/C` (`S`=modelo, `C`=entorno) |
| **Física estadística / termodinámica** | el macroestado | reservorio / temperatura | entropía / desorden | distribución de Boltzmann `e^{−E/T}/Z`; minimizar `F=−T ln Z` | equilibrio | **`Z`= partición (= el softmax)**; `−ln Z`= energía libre |
| **Teoría de la información** (Shannon 1948; Jaynes 1957) | el mensaje / la distribución | el canal / el ruido | incertidumbre / sorpresa | reducir la entropía; codificar/comprimir | entropía `H`; `𝓕=⟨E⟩−T·H` | la **moneda** de la capa `𝓕`; `H` de la conducta `w`; ⚠ `H` ≠ complejidad |
| **Inferencia bayesiana / Kalman** | la creencia (prior→posterior) | la evidencia | incertidumbre | Bayes; media posterior = **regresión kernel (Nadaraya–Watson)**; filtro de Kalman | ganancia / precisión | `b`= media posterior; atención = un paso de filtrado |
| **Persecución** (Isaacs 1965) · **núcleo** | el perseguidor | la meta que se mueve (2º jugador) | la brecha `s`, `ṡ=u−v` | cerrar la brecha (esfuerzo `v`) | **`γ=du/dv`**: Zenón/cinta/Reina Roja | `s,u,v,γ`; libertad `1−γ` |
| **Acción-reacción / carreras** (Richardson 1960; Kaldor 1934) | cada parte (nación/mercado) | la otra parte | escalada / desequilibrio | curva de reacción **lineal** | coef. de reacción = pendiente; umbral pendiente=1 | **puente riguroso `γ↔λ`** (caso lineal) |
| **Coevolución / Reina Roja** (Van Valen 1973; Dawkins–Krebs 1979) | la especie | co-evolucionantes | "correr para quedarse en el lugar" | adaptación continua | `γ≥1` | régimen `γ>1` |
| **Autómatas celulares** (Conway 1970; Wolfram 1984; Langton 1990) · **H4** | el patrón (glider/oscilador) | el tablero + reglas | sobrevivir / persistir | regla local (vecindario de Moore) | **exponente de Lyapunov `Λ`**; 4 clases; borde del caos | `Λ` (no `ρ`); Clase 4 ≈ filo |
| **Sistemas dinámicos** (SVD/Jacobiano/Lyapunov) | la trayectoria | el flujo no lineal | estabilidad vs caos | **Jacobiano** (linealizar) → **SVD** (estiramiento) → **Lyapunov** (destino) | valores singulares/paso; `Λ` a largo plazo; **no-normalidad = crecimiento transitorio** | el puente entre escalas (§5) |
| **Álgebra lineal / autovalores** | el autovector `v` | la matriz `A=E` | ¿se preserva la dirección? | `E p = λ p` | `\|λ\|<1` absorbe / `=1` preserva / `>1` amplifica | caso ideal `E p=λ p`; `ρ`=radio espectral |
| **Autopoiesis** (Maturana–Varela 1980; Luhmann) · [ref] | el sistema que **se produce a sí mismo** | el medio (perturbaciones) | no desintegrarse; mantener la organización | cierre operacional, autoproducción | viabilidad = seguir siendo | eco conceptual de la identidad `λ'` (no formalizado); también de la **no-introspección** (§5 de `automatas-celulares.md`, `NUCLEO.md` §6/§8) — el organismo de Maturana no "lee" su propio estado, sólo sufre perturbaciones y reacciona para no desintegrarse, igual que el régimen del juego no se lee del estado, sólo se infiere perturbando (`sources/apoteiosis.md`, revisión 2026-07-09; eco, no resultado) |
| **Memética** (Dawkins 1976) · [ref] | el meme (replicador cultural) | la cultura / otras mentes | replicarse / difundirse | copia e imitación (se instala como priors) | fidelidad de copia; `μ'` (norma) vs `λ'` (identidad) | el **acoplamiento en `S`**: cuánto la cultura moldea la subjetividad |
| **Complejidad combinatoria** (Hidalgo–Hausmann 2009; Wolfram/Conway) | las capacidades / elementos | la red de combinaciones posibles | ¿qué se genera **combinando**? | combinación de building blocks / reglas simples | diversidad × ubicuidad | término del proyecto para `S` y `C` ("económica" = instancia sobre `C`) |
| **Percolación / umbral** (Broadbent–Hammersley 1957; Granovetter 1978) | el clúster conectado | la red de elementos | ¿conecta el sistema o no? | agregar elementos hasta el **umbral crítico** | umbral `p_c` (transición de fase) | el **elemento crítico**: insight (`S`) / tipping point (`C`); = borde del caos, umbral a 3 escalas |
| **Juegos finitos/infinitos** (Carse 1986) | el jugador | el juego / los otros | ganar (terminar) vs continuar | jugar para **seguir jugando** | juego infinito = diferir `</s>` | objetivo = seguir jugando; `<s>`/`</s>` |
| **Cálculo lambda** (Church 1936) | el término (su identidad) | las reglas de reducción | ¿termina (forma normal) o no? | β-reducción; combinador Y (punto fijo) | forma normal = muerte; `Ω=(λx.xx)(λx.xx)` = sigue | identidad `λ'` = punto fijo |
| **Embeddings / secuencias** (word2vec 2013; life2vec 2024) | el vector (significado) | el espacio de embeddings | representar significado / predecir la vida | geometría vectorial; secuencia autoregresiva | — | `p,eᵢ,V,N` vectores; vida `<s>…</s>` |

---

## 2. Tabla "problema ↔ solución" (estilo Friston, unificada)

| Disciplina | ¿Cómo llama al **problema**? | ¿Cómo llama a la **solución**? | En el proyecto |
|---|---|---|---|
| Psicoanálisis (Freud 1895) · [ref] | energía libre / excitación | principio de constancia (el ego "liga") | eco de la identidad `λ'` que sostiene la dirección |
| Física / termodinámica | entropía / desorden | minimizar energía libre `F=−T ln Z` | `Z` = partición del softmax `(/C)` |
| Estadística (Bayes) | incertidumbre / sorpresa | actualizar el posterior | `b` = media posterior; Nadaraya–Watson |
| Neurociencia (Friston) | error de predicción | procesamiento predictivo / inferencia activa | **caso base** de la atención; entorno-jugador (§3) |
| Campo (Lewin) | tensión / barrera | locomoción a la valencia | conducta `b=(V·N)/C` |
| Persecución (Isaacs) | brecha `s` que no cierra | lograr `v>u` | libertad `𝓛=1−γ` |
| Coevolución (Van Valen) | Reina Roja (`γ≥1`) | cambiar el juego | régimen cautivo `γ>1` |
| Autómatas (Wolfram/Langton) | orden congelado o caos | borde del caos (Clase 4, `Λ≈0`) | seguir jugando en el filo |
| Juego (Carse) | terminar (juego finito) | continuar (juego infinito) | diferir `</s>` |
| Cálculo lambda (Church) | forma normal (fin) | no-terminación `Ω` | seguir jugando |

**La gran semejanza:** todas nombran un **sistema que cierra una brecha / minimiza un error /
se mantiene a sí mismo** dentro de un campo que responde. **La gran diferencia es de escala de
descripción, no de fondo** (ver §5): la misma frontera crítica aparece como `γ=1`, `|λ|=1` y
`Λ=0`. La fidelidad del mapeo sí varía: **exacta** en el caso lineal (Richardson/Kaldor),
**heurística** en la alineación 4-clases ↔ `Λ` (paper Apéndice I y Ap. B; la lectura t-SNE fue
**retirada** del paper el 2026-07-04).

---

## 3. Dónde entra mejor cada concepto en el paper

| Concepto | Sección del paper | Rol | Tipo |
|---|---|---|---|
| **`Z` = función de partición; `−ln Z` = energía libre** | §2 (Nota de procedencia) + Apéndice A | fortalece la identidad de atención de **H3** | **[ID]** |
| **Atención = regresión kernel (Nadaraya–Watson)** | §2 (Nota) | anclaje estadístico de **H3** | **[ID]** |
| **Procesamiento predictivo** | §2 (caso base) | **la atención como un ciclo predictivo**: `N`=prior, `b`=posterior; inferencia activa conecta con el entorno-jugador (§3) y `γ` | **[AN]** promovido |
| **SVD / Jacobiano / Lyapunov** | §4 + Apéndice B (ya presente) | el puente entre escalas; régimen del mapa (no lineal, no normal) | **[ID]** (herramienta) |
| **Autopoiesis** | solo `sources/` | no formalizada matemáticamente → **referencia**, como Freud/Helmholtz | **[ref]** |
| **Freud / Helmholtz / Kalman** | solo `sources/` | genealogía histórica; no al manuscrito formal | **[ref]** |
| **Reina Roja / Richardson / Kaldor** | §3–§4 (ya presentes) | el puente riguroso `γ↔λ` en el caso lineal | **[ID]** parcial |

*(Holografía AdS/CFT: **abandonada**. La lectura t-SNE: **retirada** del paper el 2026-07-04;
queda sólo como trasfondo en `bibliografia.md` §9.)*

---

## 4. Cuáles adaptan a **H3** (la identidad `(V·N)/C = softmax(QKᵀ/√d)·V`)

Tres lecturas la acompañan, en orden de rigor:

1. **Termodinámica → [ID].** El denominador `Z=Σⱼ exp(αⱼ/√d)` **es** una función de partición
   (distribución de Gibbs, "energías" `−αⱼ`, "temperatura" `√d`); `softmax = ∇ ln Z`; y
   `−ln Z` es **energía libre**. Así "dividir por `C`" = formar el posterior de Boltzmann y
   restar la log-evidencia. El puente más fuerte: le da a `/C` un referente físico exacto.
2. **Bayes / Nadaraya–Watson → [ID].** `b = Σᵢ softmax(αᵢ)·Vᵢ` es exactamente una **media
   posterior** / **regresión kernel** (kernel exponencial). Identidad estadística clásica.
3. **Procesamiento predictivo → [AN], como CASO BASE.** La atención de §2 es **un ciclo
   predictivo**: `N` es el prior/predicción, la afinidad `⟨N,C⟩` la verosimilitud, el softmax
   la ponderación por precisión, y `b` el percepto (posterior). La **inferencia activa** —actuar
   para que el mundo coincida con la predicción— es el entorno-jugador (paper §2) y el acoplamiento
   `γ`. Es la interpretación del nivel instantáneo; el nivel dinámico la extiende.

   **Las dos rutas de la inferencia activa = los dos términos de `S/C` = las dos libertades.**
   Minimizar el error tiene dos caminos (Friston 2010): cambiar el **modelo** o cambiar el
   **mundo**. **Ninguno es un escape libre — el acoplamiento vive en los dos términos:**

   | | Ruta de PERCEPCIÓN (cambiarse) | Ruta de ACCIÓN (cambiar el mundo) |
   |---|---|---|
   | término de `S/C` | numerador **`S=V·N`** (revalorar `V`, re-necesitar `N`) | denominador **`C`** (actuar sobre `E`) |
   | el acoplamiento | **`μ'/λ'`**: la cultura (`μ'`) moldea la subjetividad —**memes** como priors (Dawkins 1976)— ⇄ la subjetividad moldea la percepción (aprendizaje clásico) | **`γ`**: el entorno reacciona al esfuerzo |
   | la libertad (la estabilidad rápida) | **continuación `\|λ\|`** (¿cambiarse sin disolverse en la cultura?) | **de-meta `1−γ`** (¿puedo cambiar el mundo?) |
   | timescale / LLM | **parámetros/pesos** (lento; el aprendizaje que la cultura imprime) | **tokens/contexto** (rápido) |
   | complejidad | **combinatoria de `S`** (modos de valorar/necesitar) | **combinatoria de `C`** (capacidades; Hidalgo–Hausmann 2009) |
   | criticidad | **insight** (percolación en `S`) | **tipping point** (percolación en `C`; Granovetter 1978) |

   Es la vieja distinción entre cambiar el mundo y cambiarse a uno mismo (Lewin: `E` vs `P`),
   pero con **acoplamiento en cada término**: la cultura ya está dentro de `S`. Esto **es** la
   base de **H1** (las dos libertades): `1−γ` (meta, ruta de acción) y `|λ|` (continuación/
   identidad, ruta de percepción). El "escape a lo interno" (cambiar `S`) no es gratis: exige
   defender la identidad `λ'` contra la norma `μ'` —la auto-destilación (paper §2)—.

**Homónimo a resolver** (si entra energía libre): el proyecto ya usa `F`=combustible (costo de
aprendizaje) y `Φ`=energía-potencial. La energía libre variacional necesita símbolo propio:
**`𝓕 = −ln Z`**. Nota al pie: `𝓕` y `F` (costo de saber, control dual §6) son primos
conceptuales —ambos son costos/cotas de información— pero **no** se fusionan.

---

## 5. El mismo umbral crítico a **tres escalas** (la unificación del "1/0")

El "1" (o el "0" de Lyapunov) no es una coincidencia notacional: es **la misma frontera
—entre contraerse (absorción) y expandirse (explosión), el filo donde el sistema se preserva—
descrita a tres niveles de generalidad crecientes.** Cada escala es la generalización natural
de la anterior:

| Escala | Objeto | Umbral crítico | Dónde |
|---|---|---|---|
| **Escalar** | `γ = du/dv` (una derivada: pendiente de reacción) | `γ = 1` (⇔ `dr/dv = 0`) | persecución 1-D (paper §3) |
| **Vectorial / operador** | `\|λ\|` (autovalor de `E`), `ρ` (radio espectral) | `\|λ\| = 1` | entorno como matriz lineal (paper §4) |
| **No lineal** | `Λ` (exponente de Lyapunov del flujo) | `Λ = 0` | atención (softmax), autómatas (paper Apéndice I) |

**El puente entre escalas es el propio `SVD/Jacobiano/Lyapunov`:** se **linealiza** el flujo no
lineal (Jacobiano) → se leen los **estiramientos por paso** (SVD, valores singulares) → se
**promedia a lo largo de la trayectoria** (Lyapunov). Así el escalar `γ` es el caso 1-D, `|λ|`
lo generaliza a muchas direcciones de un operador lineal, y `Λ` lo generaliza al régimen no
lineal. La misma criticidad —preservar la identidad, seguir jugando— a tres resoluciones.

*(Caveat técnico de H4: en la escala no lineal el objeto es `Λ`, **no** `ρ` —que no está
definido para autómatas no lineales—. No es conflación: es usar el objeto propio de cada escala.)*

Esta tabla es el resumen de un vistazo; el argumento completo —incluida ahora una
**desigualdad real** entre la escala del Jacobiano de reglas (etapa 4) y el margen de
contracción de la capa rápida, no sólo la analogía de nombres— vive en `paper.md` Apéndice
B y en la Proposición 12 (Apéndice L). No se repite aquí.

---

## 6. Advertencias de fidelidad (dónde hedgear)

- **Procesamiento predictivo:** la atención es **un ciclo/paso** (caso base), no el filtro de
  Kalman completo ni la jerarquía cortical. Promoverlo como lectura del nivel instantáneo, no
  como teoría de la mente.
- **Autopoiesis, Freud, Helmholtz:** conceptos **no formalizados** en el proyecto → quedan como
  **referencias** en `sources/`, no en el manuscrito.
- **t-SNE:** **retirada** del paper (2026-07-04); era proyección **con pérdida**, metáfora de
  visualización, no mecanismo. Queda como trasfondo (`bibliografia.md` §9).
- **Entropía ≠ complejidad:** la entropía de Shannon `H` mide desorden/incertidumbre; la
  complejidad combinatoria (borde del caos, Clase 4) está en entropía **intermedia**, no máxima.
  "Más entropía" no es "más libre" (máx `H` = ruido = Clase 3). Lo que mide la riqueza es la
  **información mutua / estructura**, no `H` sola.
- Los tres umbrales (`γ=1`, `|λ|=1`, `Λ=0`) son la misma frontera a distinta escala (§5): unir,
  pero usando el objeto correcto en cada nivel.

---

Fuentes releídas: `procesamiento-predictivo.md`, `svd-jacobiano-lyapunov.md`, `apoteiosis.md`
(autopoiesis; holografía descartada), `formula-sc-transformers.md`, `caso-autovector-y-general.md`,
`NUCLEO.md`, `manuscript/paper.md`.
Citas a verificar antes de citar en el paper: Friston 2010, Nadaraya 1964 / Watson 1964
(Huyen 2025 ya citada). Autopoiesis/Freud/Helmholtz: solo como referencia si se mencionan.
