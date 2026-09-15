# Auditoría de Estilo — `manuscript/paper.md` vs `STYLE_GUIDE.md`

**Fecha:** 2026-07-29 | **Alcance:** Paper completo (3450 líneas, §1–§7 + Apéndices A–M)  
**Ordenamiento:** Por *approachability risk* — del fix más mecánico/seguro al más estructural/riesgoso

---

## 🟢 NIVEL 1 — FIXES MECÁNICOS (Riesgo ≈ 0, ganancia inmediata)
*Cambios puramente textuales, sin tocar matemática ni estructura. El detector de la guía los encuentra automáticamente.*

### 1.1 Acrónimos huérfanos — sin glosa en primera aparición
**Regla:** §XI — "Toda hipótesis, régimen o sigla que se repita >1 vez recibe, en su primera aparición, un nombre corto en español llano"

| Sigla | Primera aparición actual | Glosa requerida | Líneas |
|-------|--------------------------|-----------------|--------|
| **(H2)** | L660 (Hecho 5) | **Lipschitz global de $h,g$** | 660 |
| **(H3)** | L660 (Hecho 5) | **Pasos decrecientes** | 660 |
| **(H4)** | L663 (Hecho 5) | **Acotación casi segura** | 663 |
| **RR1 / RR2** | L817–820 (Prop 18) | **Reina Roja escalar / de reglas** | 817–820 |
| **RSI** | L2547 (Ap H.12) | **recursive self-improvement (auto-mejora recursiva)** | 2547 |
| **SGA** | L2229 (Ap H.1) | **Symplectic Gradient Adjustment** | 2229 |

> **Fix:** Insertar glosa entre paréntesis en la primera aparición de cada una. La tabla de §4.5.10 ya tiene los nombres para (H2)–(H4); reutilizarlos.

### 1.2 "Aviso de homónimo" duplicados
**Regla:** §IX — "Un símbolo, una nota, un lugar (Apéndice A). El cuerpo usa el símbolo sin comentario."

| Símbolo | Apariciones del aviso | Consolidar en Apéndice A |
|---------|----------------------|---------------------------|
| $J(\theta)$ vs $J$ (Prop 4) | L649, L1210, L1488 | ✓ Ya en Ap A (L1488) |
| $\mathcal{F}$ vs $\Phi$ | L1560, L1478 | ✓ Ya en Ap A (L1478) |
| $B$ (bivector) vs $B=f(P,E)$ | L2749, L1492 | ✓ Ya en Ap A (L1492) |
| $\kappa$ (Ap M) vs $B_A$ (Ap L) | L3228, L1493 | ✓ Ya en Ap A (L1493) |
| $\mathrm{Cl}(d,0)$ vs $\mathrm{Cl}(m,0)$ | L2749 (doble) | Consolidar a 1 nota en Ap A |

> **Fix:** Borrar las 5–6 notas inline; Apéndice A ya las cubre. Dejar solo puntero breve: "(ver Apéndice A)".

### 1.3 Anclas de Capa 1 faltantes en apéndices
**Regla:** §VII — "Cada sección `##` con objeto formal nuevo abre con 1–2 frases de anclaje en prosa, sin símbolos"

| Apéndice | Primera línea formal | Ancla sugerida |
|----------|---------------------|----------------|
| **A (L1459)** | "Esta tabla es el diccionario..." | ✓ Ya agregada en auditoría 2026-07-10 |
| **B (L1495)** | "El cuerpo mide la libertad-de-continuación con $\|\lambda\|$..." | "Este apéndice explica qué reemplaza al autovalor cuando la linealización deja de valer." |
| **H.1 / Def 6 (L1696)** | "Sea $\varphi: X \to X$ un mapa..." | "Todo sistema guiado por una regla que se repite termina en uno de seis finales cualitativos." |

> **Fix:** 2–3 frases por apéndice. 5 min c/u.

### 1.4 Glosa de notación en primera aparición (faltantes)
**Regla:** §VII — "Todo símbolo nuevo se explica en su primer uso con glosa entre paréntesis en español llano"

| Símbolo | Línea | Glosa faltante |
|---------|-------|----------------|
| $Z$ (partición) | L276 (Def 1) | "(la suma normalizadora de todo lo que compite por atención)" |
| $J(\theta)$ "Jacobiano del juego" | L641 (Lema 2) | "(quién empuja a quién, y con qué fuerza, cuando ambas reglas cambian a la vez)" |
| $\Sigma$ (sensibilidad cruzada) | L1261 (Prop 12) | "(el efecto indirecto que cada jugador siente a través del reajuste del equilibrio rápido, no de su propio Hessiano)" |

> **Fix:** Insertar parentesis en la línea indicada. Ya hecho para $Z$ y $J(\theta)$ en auditoría 2026-07-10; verificar $\Sigma$.

### 1.5 Fuga narrativa de proceso: "originalmente supuesta"
**Regla:** §VIII — "Sin numeración fantasma / sin narrar el proceso de edición"

| Línea | Texto actual | Fix |
|-------|--------------|-----|
| L59 | "más débil que la ortonormalidad **originalmente supuesta**" | "más débil que la ortonormalidad" (borrar "originalmente supuesta") |

---

## 🟡 NIVEL 2 — CLARIFICACIONES DE NOTACIÓN/TERMINOLOGÍA (Riesgo bajo, requiere juicio)
*Cambios que tocan definiciones o nombres pero no teoremas. Riesgo: inconsistencia si no se propaga a todos los usos.*

### 2.1 Colisión S/C — dos sentidos, mismo símbolo
**Problema:** $S/C$ denota tanto (a) el eslogan conducta = $(V·N)/C$ (Def 2) como (b) la partición percepción/acción (§4, Tabla rutas). El lector debe inferir del contexto.

| Uso | Sección | Sentido |
|-----|---------|---------|
| "la identidad tiene dos partes, y esa partición $S/C$ se repite" | §2.1 (L178) | Eslogan conducta = subjetividad/condiciones |
| Tabla "Ruta Percepción / Acción" | §4 (L335–L339) | Numerador = $S$ (percepción), Denominador = $C$ (acción) |

**Fix recomendado:** En §2.1, renombrar el eslogan como $\mathcal{S}/\mathcal{C}$ (caligráfico) o $S_{\text{subj}}/C_{\text{cond}}$ y añadir nota: "Este eslogan $\mathcal{S}/\mathcal{C}$ reaparece en §4 como la partición percepción/acción con el mismo mnemónico". Así el símbolo visual distingue los dos niveles.

### 2.2 Dos "Reina Roja" bajo mismo nombre — confusión garantizada
**Problema:** RR1 (escalar, §3.1, $\gamma>1$) y RR2 (rotacional, Def 9, $A\neq0$) comparten metáfora pero **Prop 18 prueba que son formalmente independientes**. El lector asume conexión que no existe.

**Fix recomendado:** Renombrar RR2 a **"Reina Roja rotacional"** o **"Ciclo de reglas"** en Def 9 y propagar. Mantener "Reina Roja" solo para RR1. En Prop 18, explicitar: "Comparten solo la metáfora de Van Valen (1973); sus firmas espectrales son disjuntas (real vs complejo) y ninguna implica a la otra."

### 2.3 Notación Prop 8 — disclaimers dentro del enunciado
**Regla:** §IX — "La demostración no es el lugar del descargo. Un enunciado se interrumpe sólo con lo que hace falta para que sea verdadero."

L843–845: Párrafo entero de "Notación: $a_0,c_0$ son... $\omega$ es... Ninguno se refiere a..."

**Fix:** Renombrar símbolos en Prop 8 a nombres no colisionantes:
- $a_0, c_0 \to \alpha_{\text{fast}}, \beta_{\text{fast}}$
- $D \to \Delta_{\text{fast}}$
- $\omega \to \omega_{\text{cycle}}$
Borrar el párrafo de disclaimers; Apéndice A ya mapea símbolos.

### 2.4 Apéndices L/M — colisiones de símbolos no resueltas en Ap A
| Símbolo | Ap L | Ap M | Ap A (L1492–1493) |
|---------|------|------|-------------------|
| $B$ / $B_A$ | bivector genérico / de $A$ | — | "B genérico no es $B=f(P,E)$" |
| $\iota$ | isomorfismo bivectores↔antisimétricas | — | "$\iota$ no es inclusión genérica" |
| $\kappa$ | — | $b^P b^E$ (Clifford) | "$\langle\kappa\rangle_2$ vive en $\Lambda^2(\mathbb{R}^d)$, no en $\Lambda^2(\Theta)$ — no es $B_A$" |
| $\mathrm{Cl}(d,0)$ / $\mathrm{Cl}(m,0)$ | dos álgebras distintas | — | Nota doble en L2749 |

**Fix:** Apéndice A debe tener una fila por cada uno con espacio distinguido (ej: $B_{\text{val}}$, $B_{\text{game}}$, $B_{\text{Lewin}}$). Borrar notas inline duplicadas.

---

## 🟠 NIVEL 3 — HUECOS DECLARADOS QUE SUSTITUYEN ARREGLO (Riesgo medio)
*La guía §X exige: "Proponer el arreglo de la causa antes que el aviso. El aviso es fallback, no primera opción."*

| Hueco | Estado actual | Arreglo intentado | ¿Es fallback legítimo? |
|-------|---------------|-------------------|------------------------|
| **(H1)–(H4) para softmax** | Abiertas / Falsa (Obs 9) | §4.5.7 (atención lineal) + §4.5.7bis (cableado amortiguado) | **Sí** — dos regímenes paralelos que *sí* cierran (H1)–(H4) relajando el modelo. No es pereza; es progreso condicional. |
| **Pasos constantes** (§4.5.11) | Abierto | Ninguno — "no probado aquí" | **Parcial** — no hay régimen alternativo que lo cierre. Debería al menos esbozar *tracking error bound* como conjetura con cita (Kushner & Yin 2003). |
| **Coeficiente de Hopf** (§5 ítem 1c) | Abierto | "Declarar abierto" | **No** — §X dice: verificar si hay camino razonable. El cálculo (variedad central + coef Lyapunov, Kuznetsov 2004) es rutinario para el caso LQ (Prop 8). **Proponer: calcularlo para Prop 8 como mínimo viable.** |
| **Métrica bisimulación $T>0$** (§5 ítem 2) | Abierta | Ninguna | **Parcial** — Prop 14 da cota exponencial + umbral $T^\star$ para redondeo. La métrica Kantorovich completa es el siguiente paso natural. Debería al menos esbozar la definición. |

---

## 🔴 NIVEL 4 — PROBLEMA ESTRUCTURAL CENTRAL (Riesgo alto, no "arreglable" en esta pasada)

### 4.1 Teorema 1 no aplica a la instancia que motiva el paper
**Hecho:** El Abstract (§1, L19–22) y la Introducción presentan el Teorema 1 como "el resultado técnico que extiende [la libertad] al caso en que ambos jugadores reescriben sus propias reglas — condicional a hipótesis verificadas para el régimen lineal (§4.5.7) y **todavía abiertas para softmax (§4.5.10)**".

**Realidad (§4.5.10, L1087–1101):**
- (H1): **Abierta** (y **falsa** en el caso $R=2$ resuelto — Obs 9)
- (H2): **Parcial** (Lipschitz global no probado)
- (H3): **No se cumple** (pasos constantes vs decrecientes)
- (H4): **Abierta** (acumulación residual puede derivar)

**Conclusión (§1101):** "La atención softmax **no verifica** las hipótesis del Hecho 5 en su forma estándar... El Teorema 1 se aplica **condicionalmente**; su aplicación a la atención real requiere trabajo futuro."

**Riesgo:** Un lector que lea solo Abstract + Introducción + Conclusión creerá que el teorema *resuelve* el caso softmax. La honestidad está en §4.5.10 y §5, pero **enterrada**.

**Fixes posibles (ordenados por invasividad):**
1. **Mínimo (texto):** En Abstract L19–22, cambiar "condicional a hipótesis verificadas para el régimen lineal y todavía abiertas para softmax" → "**no verificadas para la atención softmax real**; verificadas solo en regímenes relajados (linealizado §4.5.7, amortiguado §4.5.7bis)".
2. **Medio (estructura):** Mover §4.5.10 ("Verificación de (H1)–(H4) para softmax") **antes** del Teorema 1, o fusionar su tabla en el "Alcance del Teorema 1" (L563). Que la condicionalidad sea visible *antes* de leer la prueba.
3. **Máximo (arquitectura):** Reenmarcar el paper: "Teorema 1 = marco condicional; contribución principal = dos regímenes donde sí cierra (§4.5.7, §4.5.7bis) + mapa de huecos (§4.5.10, §5)". El softmax pasa a ser "instancia motivadora, no cubierta".

> **Recomendación:** Aplicar (1) + (2) en esta pasada. (3) es reescritura mayor — decidir con autor.

---

## 📋 PLAN DE ACCIÓN SUGERIDO (orden de ejecución)

| Paso | Acción | Nivel | Tiempo est. | Archivo(s) |
|------|--------|-------|-------------|------------|
| 1 | Insertar 6 glosas de acrónimos huérfanos | 🟢 1.1 | 10 min | `paper.md` |
| 2 | Borrar 5–6 "Aviso de homónimo" duplicados; consolidar en Ap A | 🟢 1.2 | 15 min | `paper.md` |
| 3 | Añadir 2 anclas Capa 1 (Ap B, Ap H.1) | 🟢 1.3 | 5 min | `paper.md` |
| 4 | Insertar 1–2 glosas de notación ($Z$, $\Sigma$) | 🟢 1.4 | 5 min | `paper.md` |
| 5 | Borrar "originalmente supuesta" (L59) | 🟢 1.5 | 1 min | `paper.md` |
| 6 | Renombrar RR2 → "Reina Roja rotacional" en Def 9 + propagar | 🟡 2.2 | 20 min | `paper.md` |
| 7 | Renombrar símbolos Prop 8 (no colisionantes) + borrar disclaimer | 🟡 2.3 | 30 min | `paper.md` |
| 8 | Disambiguar S/C (caligráfico o subíndice) en §2.1 + nota | 🟡 2.1 | 15 min | `paper.md` |
| 9 | Completar Ap A con filas $B_{\text{val}}$, $B_{\text{game}}$, $B_{\text{Lewin}}$, $\mathrm{Cl}(d,0)$ vs $\mathrm{Cl}(m,0)$ | 🟡 2.4 | 20 min | `paper.md` |
| 10 | Reescribir Abstract L19–22 + mover/integrar tabla §4.5.10 en "Alcance Teorema 1" | 🔴 4.1 | 45 min | `paper.md` |
| 11 | (Opcional) Calcular coeficiente Hopf para Prop 8 — cerrar §5 ítem 1c parcialmente | 🟠 3 | 2–4 h | `paper.md` + `analysis/` |

---

## ✅ LO QUE YA CUMPLE (no tocar)

- §IV: Demostraciones en apéndice — **perfecto**
- §V: 5 W en Abstract — **correcto**
- §VII Capa 2: Rigor intacto — **protegido**
- Honestidad epistémica (⊢/~/≈/∅/—) — **ejemplar**
- Sin referencias a archivos internos (`sources/`, `NUCLEO.md`, auditorías) — **limpio**
- Sin numeración fantasma / sin narrar proceso de edición — **limpio** (salvo L59)

---

**Generado por auditoría automática contra `STYLE_GUIDE.md` §I–§XI.**  
Próxima revisión sugerida tras aplicar Niveles 1–2.

---

## Addendum: registro de ejecución, revisión y corrección (2026-07-29/30)

Buena parte de este plan (Nivel 1 completo, Nivel 2.1–2.3, la línea 1 de Nivel 4) se
ejecutó sobre `manuscript/paper.md` fuera de esta conversación. La ejecución tuvo dos
clases de problemas, encontrados en una revisión posterior (Claude Code, "review new
edits" / "extensive review and fix", 2026-07-29):

**1. Reemplazos de texto mal cortados (bug real, no de estilo).** Varios de los
"Aviso de homónimo" comprimidos a puntero, y el renombre de `a_0,c_0,D` a
`α_fast,β_fast,Δ_fast` (Nivel 2.3), se aplicaron sin releer la oración completa
resultante: quedaron fragmentos rotos —un "Segundo:" sin su "Primero:", una oración con
paréntesis sin cerrar, "Reina Roja rotacional\nreglas)" partido por un salto de línea— y
el renombre de símbolo se propagó a la caja principal de la Proposición 8 pero no a los
~30 usos restantes en los Apéndices G.11/G.12, H.1/H.7/H.12 y L (Corolario 2,
Proposiciones 12–13), dejando dos nombres para el mismo objeto según la sección. Ambas
clases de bug, corregidas: gramática arreglada oración por oración; renombre completado
en todo el documento (protegiendo `D_θ`, `D_x` — operadores distintos que comparten
letra — y los usos no relacionados de "1D"/"2D" en autómatas celulares).

**2. Sobre-corrección al revisar (error del propio revisor, documentado para no
repetirlo).** Al encontrar los fragmentos rotos de (1), la primera pasada de corrección
restauró el contenido verboso original en vez de sólo arreglar la gramática del corte —
deshaciendo, sin quererlo, una aplicación correcta de §VIII (no narrar cobertura de Coq
inline) y §IX (una nota de homónimo, una vez, en Apéndice A). Corregido en una segunda
pasada, después de releer `STYLE_GUIDE.md` en vez de asumir la regla de memoria:

- Los 4 "Aviso de homónimo" vuelven a ser punteros breves (uno de ellos, "espacio-J" de
  Gurnee et al., no tiene fila en Apéndice A — se dejó como nota de una frase, no una
  restauración completa, por no haber dónde apuntar).
- Los dos párrafos "Verificación mecánica (parcial)" —que narraban qué incisos compilan,
  con `Admitted` y sin él— vuelven a ser `*(Verificación mecánica: §6.4.)*`.
- Lo sustantivo que esos párrafos sí llevaban y que no vive en ningún otro lado del
  documento **se incorporó**, no se descartó, per la instrucción explícita de §VIII
  ("si el contenido es sustantivo y falta, se incorpora"): §6.4 ahora dice qué incisos
  de la Proposición 8 son ⊢ y cuáles ∅, y por qué; §4.5.7bis vuelve a nombrar la
  desigualdad de Popoviciu + Cauchy-Schwarz ponderada como la razón matemática del
  umbral de no-expansividad —ninguna de las dos adiciones nombra un archivo `.v` ni
  narra su estado de compilación, sólo el resultado matemático.

**Lección codificada:** `STYLE_GUIDE.md` §XII (nueva, agregada en esta misma pasada) —
un reemplazo de texto no es una oración terminada hasta que se relee completa; antes de
restaurar contenido borrado hay que verificar si el borrado era la aplicación correcta
de una regla existente; narrar cobertura de Coq sin nombrar el archivo sigue violando
§VIII; un renombre de símbolo se propaga a todo el documento o no se hace.