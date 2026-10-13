# Revisión de nonsense — paper.md (sliding window, 3305 líneas)

## Convenciones
- **⚠️** = dudoso / borderline / estructural
- **🚩** = probable nonsense
- **💀** = definitivo nonsense
- **✓** = limpio (marcador de control)

---

### Sección 2 (resumen extendido)

- **L115** "Ancla intuitiva" boxes: estilo textbook, no paper de investigación. No es nonsense per se pero es inusual. **⚠️**

### Sección 2.1 — Preliminares

- **L125-128**: El eslogan $S/C = (V\cdot N)/C$ se presenta como "identidad bajo redefinición de símbolos" pero la redefinición es ad hoc — se define $S$ y $C$ para que encajen. El paper lo admite ("un desempaque de definiciones"), pero la pretensión de que la teoría de campo de Lewin *es* atención es sólo una elección de modelado, no un descubrimiento. **⚠️** (admitido por el autor)

### Sección 2.2 — Dos jugadores

- **L202-211**: Parámetros $\lambda', \mu'$ se definen como "de diseño, no cantidades medidas" pero luego se usan como si tuvieran significado empírico. La nota aclara que son capas distintas, pero la distinción es frágil. **⚠️**

### Sección 3 — Libertad-de-meta

- **L243-248**: Se define $\gamma = u'(v)$ y se admite que donde $u$ es discontinua $\gamma$ no está definido. Esto hace que toda la teoría sea local, lo cual es honesto pero limita severamente el alcance. **⚠️**

### Sección 4.2 — Caso lineal bilateral (correcto)

- **L366-389**: Proposición 3 — análisis elemental de sistema 2x2 afín. Matemáticamente correcto y trivial. **✓**

### Sección 4.5 — El juego lento

- **L610-633**: Precisión sobre el Hecho 5: se admite que el paper usa pasos constantes $(\eta, \eta_s)$ mientras que el teorema importado (Borkar) exige pasos decrecientes. Luego se dice "con pasos constantes se espera tracking con error... que **no probamos aquí**". Esto significa que el resultado central (Teorema 1) no está demostrado para el sistema que el paper analiza. **🚩**

- **L955-965**: "Aviso crítico": el Teorema 1 es condicional a las cuatro hipótesis del puente, y para la instancia *softmax* que motiva todo el marco, **ninguna** de las hipótesis está verificada. Esto es una admisión devastadora: el resultado central del paper no aplica a su caso de uso principal. **🚩**

- **L978-985**: Observación 9 — en el único caso resuelto en forma cerrada con softmax, la estabilidad rápida es **falsa**, no sólo abierta. **💀**

### Sección 4.5.11 — Pasos constantes

- **L989-998**: Se admite que con pasos constantes el iterado "no converge casi seguramente a un equilibrio" y que el error de tracking "no probamos aquí." El paper construye una teoría sobre una EDO lente cuyo iterado real no converge a ella. **🚩**

### Sección 5 — Problemas abiertos

- **L1034-1055**: La lista de problemas abiertos incluye: los pasos constantes, verificar H1-H4, la dinámica lenta global, la métrica de bisimulación, alcanzabilidad, aperiodicidad de la regla 30, indecidibilidad estilo Gödel, disonancia entre reglas, dependencia de caminos, y observabilidad. Esto es esencialmente todo lo que el paper promete resolver. **🚩**

### Sección 6.1 — Contribuciones

- **L1158-1159**: "Advertencia epistémica: Fuera del ítem 1, no hay teoremas profundos nuevos en esta lista; su valor está en las definiciones operativas, en el ensamblaje y en el mapa epistémico." El paper admite que casi todo es taxonomía. Honesto, pero inusual. **⚠️**

### Sección 6.4 — Cobertura Coq

- **L1332-1354**: Tabla de verificación mecánica: de ~20 resultados, sólo ~8 están completamente demostrados en Coq. El Teorema 1 está marcado como "solo 2x2 Routh-Hurwitz" (parcial). Proposición 8: "incisos (ii–v) ⊢; (i) y (vi) ∅" — los incisos clave están sin verificar. **⚠️**

### Apéndice C — Tres lecturas

- **L1517-1522 (footnote)**: Cita a Odrzywołek (2026), "aún no revisado por pares", sobre un operador $\mathrm{eml}(x,y)=\exp(x)-\ln(y)$ que generaría todas las funciones elementales. El paper admite "no se afirma aquí ninguna consecuencia para el marco: es una curiosidad de vocabulario". Incluir un preprint no revisado irrelevante como footnote es inflación de referencias. **⚠️**

### Apéndice H — Puentes (propuesta, no desarrollada)

- **L2101-2438**: Apéndice entero con 14 puentes a literatura externa, explícitamente marcados como "propuesta, no desarrollada" y "nada en §2-§6 depende de este apéndice." Incluir 14 propuestas no desarrolladas como apéndice de un paper es inusual. **⚠️**

- **H.12 (L2426-2430)**: Discusión de "recursive self-improvement" (RSI). Cita a Weco (2026), un blog post de empresa, como "evidencia empírica reciente." No es revisado por pares. **🚩**

- **H.14 (L2438)**: Cita a Wolfram (2026) — otro blog post (writings.stephenwolfram.com). Wolfram no es una fuente académica peer-reviewed. Patrón de citar blogs como evidencia. **🚩**

### Apéndice L — Bivector

- **L2597-2600**: "Es el apéndice más largo del paper — cambio de vocabulario más una docena de resultados adicionales... junto con el Apéndice M que sigue, es la parte más especulativa y menos necesaria del texto." El paper admite que su apéndice más largo es innecesario. **⚠️**

### Apéndice M — Acoplamiento de Clifford

- **L3011-3018**: "Esta sección es distinta en estatus de todo lo anterior: es una **capa nueva y propuesta**, no una reinterpretación de algo ya demostrado. Nada en §2-§5 ni en ningún otro apéndice la usa ni la necesita." Todo un apéndice que no sirve para nada del resto del paper. **⚠️**

### Referencias

- **L3296 (ref 114)**: Weco (2026) — blog post. **🚩**
- **L3300 (ref 118)**: Wolfram (2026) — blog post. **🚩**
- **L3204 (ref 42)**: Gürcan et al. (2025) — arXiv preprint sobre "LLM-powered social digital twinning", tangencial. **⚠️**
- **L3262 (ref 80)**: Odrzywołek (2026) — arXiv preprint no revisado, irrelevante, incluido como footnote. **⚠️**
- **L3205 (ref 82)**: Orban (2026) — "Civilizational metamaterials", arXiv preprint aceptado en AGI-26. **⚠️**

---

## Resumen

| Categoría | Conteo |
|-----------|--------|
| 💀 Definitivo nonsense | 1 (Observación 9: H1 es falsa en el único caso softmax resuelto) |
| 🚩 Probable nonsense | 5 (resultado central condicional a hipótesis no verificadas; tracking no probado; citas a blogs como evidencia; footnote irrelevante) |
| ⚠️ Dudoso / estructural | 10+ |

## Juicio sintético

El paper no es **nonsense** en el sentido de ser incoherente o fraudulento. Es matemáticamente competente y excepcionalmente honesto sobre sus propias limitaciones. El problema es estructural: **el resultado central (Teorema 1) es condicional a hipótesis que no están verificadas para el caso de uso principal (softmax), y en la única instancia softmax resuelta en forma cerrada, una de ellas es falsa.** El paper construye una teoría elegante que no sabe si se aplica a su objeto de estudio. Los apéndices especulativos (H, L, M) y las citas a fuentes no revisadas (blogs, arXiv preprints) le dan un aire de manifiesto más que de paper publicado.
