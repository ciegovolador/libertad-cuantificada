# Revisión de `manuscript/paper.md` — 2026-07-14

**Contexto.** El paper ha pasado por 5+ rondas de revisión previas cuyos hallazgos ya fueron aplicados:
- MATH_AUDIT, math_review_*, COQ_COVERAGE (rigor matemático, Coq)
- MANUSCRIPT_REVIEW (cadencia, densidad, legibilidad)
- STYLE_GUIDE_AUDIT (cumplimiento de guía de estilo)
- TOP_JOURNAL_REVIEW (pase adversarial doble)

Los errores matemáticos encontrados están corregidos. Las colisiones notacionales (`S`, `A`, `J`)
fueron renombradas consistentemente (`S_J`, `M := -J`). El Resumen ya tiene saltos de párrafo.
Las referencias huérfanas fueron limpiadas.

Esta revisión es **adicional** — apunta a lo que sigue abierto después de leer el paper
completo (2923 líneas).

---

## Hallazgos

### 1. Teorema 1 condicional a (H1)–(H4), no verificadas para softmax

El "resultado central" (Teorema 1, §4.5) es local y depende del Hecho 5 (Borkar, 1997, 2008),
que exige:
- **(H1)** estabilidad global de la capa rápida (unicidad + estabilidad asintótica global del
  punto fijo $x^*(\theta)$)
- **(H2)** Lipschitz global de $h$ y $g$
- **(H3)** pasos **decrecientes** (no constantes como en la Definición 7)
- **(H4)** acotación casi segura de los iterados

Ninguna de estas hipótesis está verificada para la instancia de atención (softmax) que motiva
todo el marco. §4.5.8 y §5 lo declaran explícitamente, pero la estructura del paper —que
presenta Teorema 1 como "el resultado central"— puede llevar a un lector a preguntarse: ¿el
teorema central trata sobre el juego softmax real, o sobre una clase de sistemas que lo
incluye como caso especial cuyas hipótesis no se han verificado?

**Sugerencia:** Abrir §4.5 con una oración del tipo "El teorema de esta sección aplica a toda
instancia que satisfaga (H1)–(H4); la verificación de esas hipótesis para el mapa de atención
es uno de los problemas abiertos de §5." — Esto ya está implícito en §4.5.8, pero adelantarlo
evitaría que un revisor de revista formule la objeción antes de llegar allí.

---

### 2. PLACEHOLDER en línea 2922

```
*Material suplementario: [PLACEHOLDER — enlace a la versión web con notas de trabajo,
tablas periódicas completas y bibliografía verificada, a publicar].*
```

Sigue presente al final del documento. Si el paper circula como preprint, este placeholder
debe resolverse —incluso si es un enlace temporal— antes de cualquier envío.

---

### 3. Dos "Reina Roja" sin puente explícito entre ellas

El paper usa el nombre "Reina Roja" para dos fenómenos distintos:
- **§3.1**: $\gamma > 1$, un autovalor real que cruza 1 — escape monótono u oscilatorio.
- **§4.5.5, Definición 9**: régimen rotacional del juego de reglas, pares complejos
  conjugados que cruzan el eje imaginario.

El paper dice explícitamente que comparten sólo el nombre (Apéndice K) pero nunca las
compara lado a lado. Un cuadro pequeño o una oración disiparía cualquier confusión.

**Sugerencia:** Una línea al final de §4.5.5: "Nótese que esta Reina Roja (espectro complejo
cruzando el eje imaginario) no es la misma que la de §3.1 (autovalor real cruzando 1): allí
el escape es monótono u oscilatorio con $\gamma > 1$; aquí, rotacional con $A \neq 0$. Ambas
usan la metáfora de la Reina Roja de Van Valen (1973); el paper no postula una identidad
entre ellas."

---

### 4. §6.1 se abre con "No hay teoremas profundos nuevos"

La línea `No hay teoremas profundos nuevos; el valor está en las definiciones operativas, en
el ensamblaje y en el mapa epistémico` es admisible como honestidad, pero es inusual y
potencialmente contraproducente como encabezado de la lista de contribuciones. Un revisor o
lector podría interpretarlo como inseguridad sobre el valor del trabajo.

**Sugerencia:** Mover esta advertencia al final del ítem 1 o a un párrafo de cierre de la
sección. La honestidad epistémica del paper es una de sus fortalezas, pero no necesita
adelantarse al juicio del lector.

---

### 5. Marcas epistémicas en Apéndice H: alcance de "≈"

Las marcas `≈` (heurística/evidencia empírica) en las celdas de caos-acotado y
complejidad-marginal de las filas F2 (dos AC fijos), F4 (co-adaptación discreta) y F8
(co-aprendizaje continuo) se refieren a ejemplares específicos o simulaciones particulares,
no a afirmaciones genéricas sobre la clase entera. Esto no está explícito en la leyenda de
la tabla.

**Sugerencia:** Agregar una nota al pie de las tablas: "Las marcas ≈ en F2, F4, F8 se
refieren a ejemplares específicos reportados en la literatura (ver Notas), no a teoremas
sobre la clase completa."

---

### 6. Carga cognitiva de los "avisos de homónimo"

El paper tiene ~15 avisos de homónimo (S, A, J, H, M, B, F, Σ, etc.). Son necesarios por
honestidad notacional y el problema ya se redujo con el rename a `S_J`, pero la densidad de
avisos en §4.5–§5 y Apéndices D–E es alta. El aviso de `S_J` dentro de la Proposición 7
ocupa 6 líneas.

**Sugerencia:** Insertar una nota global al inicio de §4.5: "Aviso notacional para toda
§4.5 y Apéndices D–J: los símbolos con subíndice $J$ ($S_J$, $J_{PP}$, $J_{EE}$) viven en el
espacio de reglas $\Theta$; los símbolos sin subíndice ($S = V\cdot N$, $A$ de Lewin, $F$ de
combustible) viven en el espacio de estados. La tabla de Apéndice A es el diccionario
completo." Esto permitiría acortar los avisos inline.

---

### 7. NUCLEO.md desactualizado

Reportado originalmente en MATH_AUDIT (B.6–B.8, 2026-07-10). Sigue refiriendo a `S` (sin
subíndice) para la parte simétrica del Jacobiano y a un §2.3 inexistente. Si el paper es la
fuente de verdad, NUCLEO.md debe sincronizarse.

---

## Veredicto

Ninguno de los hallazgos anteriores invalida resultados ni requiere cambios matemáticos. El
paper es sólido, excepcionalmente honesto sobre su estatus epistémico, y está bien
estructurado. Los problemas abiertos de §5 son genuinos y están correctamente priorizados.

Los ítems 1 (hipótesis no verificadas), 2 (placeholder) y 7 (NUCLEO.md) son los únicos que
recomiendo atender antes de una circulación formal. Los ítems 3–6 son sugerencias de
presentación.
