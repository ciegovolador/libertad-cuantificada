# Series plan: de un paper a un programa editorial

Estado: persistido 2026-09-14 a partir de la lectura completa de
`manuscript/paper.md` (v1, 5988 líneas, HEAD a37a781) y la restricción de
publicabilidad. La serie se construye sobre el mapa de pesos que el propio
texto declara (§6.1): el marco es la contribución; K es maquinaria de soporte;
L.4 es resultado de peso propio; la clasificación es el territorio; Prop 1 es
modesta búsqueda en diccionario.

## 0. La tesis que la serie conserva (columna vertebral)

- **La frontera a cuatro escalas**: γ=1, |λ|=1, Λ=0, κ₀=0 «son la misma
  frontera» (enunciado canónico en Ap B L1486; ecos L744–45, L957). P1 la
  enuncia y la hace cuantitativa; P2 la prueba a nivel reglas (Teorema 1 =
  literalmente la tabla de tres filas de Ap B re-escrita); P3 la lee como
  objetivo-sin-piso; P4 como T→0.
- **La escalera de medición**: §3.2 «no se siente; se mide» → un piso abajo
  (Ap C: covarianza) → un piso arriba (K.11: la Reina Roja). Principio de
  medición con sus cuatro instancias (L1642–47). Asimetría de protocolos:
  γ es una pendiente (dos mediciones simultáneas); |λ| es un destino (una
  perturbación y paciencia). Λ=ln ρ(J) exacto en hiperbólicos (Ap B).
- **El trueque cóncavo**: |λ|(L)=√(1−L) (G.8); su generalización (§5.10) es
  el Teorema-meta 2 de P1.
- El paper completo vive en estas cuatro escalas; la serie las separa como
  documentos.

## 1. Los papers

### P1 — «La libertad se mide» (hub · escala del esfuerzo)
- Contenido: Def 1–5; Obs 1 (definicional); Obs 4 (selección pura: la
  transmisión de Price idénticamente cero en las dos escalas); Obs 2 + Prop 2
  (test de dos niveles); Principio de medición + tabla de cuatro instancias;
  Prop 3 + Corolario 1 (incl. **Prop 3(ii)**); Prop 4 + B.4 (alineación);
  la independencia «por no especificación» de los dos ejes; Ap C (tres
  lecturas de la computación + KL/Gibbs + fluctuación-disipación); la
  prescripción algorítmica maximizar-L (§3.2); **Ap J como el instrumento que
  mide la frontera**; Ap E como **mapa de la serie**; §5 reformulado como
  «apuestas sobre el mundo».
- Teorema-meta 1 (frontera cuantitativa):
  sign(γ−1)=sign(|λ|−1)=sign(Λ)=sign(κ₀) bajo hipótesis H, con términos de
  error O(‖remanente no lineal‖). Piezas ya en el texto: Λ=ln ρ(J) exacta en
  hiperbólicos; cota de Euler η_s<2Reλ/|λ|² (L1536–38); «si alineado, la tasa
  es autovalor» (⊢ 2×2).
- Teorema-meta 2 (región factible): geometría/convexidad de (L,|λ|) de §5.10,
  fuera del caso lineal.
- Empírico: Ap J (R₀=gλ′/μ′; multiplicador 1+η(gλ′−μ′) cruza el círculo en
  R₀=1; residuo 10⁻⁵ en las 13 configuraciones; desvíos 0.4–12 % en
  gλ′=2μ′; lectura ciega λ′−μ′ falla por 6×10⁻³–8×10⁻²; γ explícitamente no
  se mide).
- Gates: **Prop 3(ii)** (ver §3) + fixes A1 (Λ condicional), A2 (κ₀ como
  límite), A3 (residuo F.6.1).
- Journal: J. Mathematical Psychology; material térmico de Ap C → PRE/JSTAT.

### P2 — «El juego lento de reglas: J=S_J+A y el criterio κ₀» (escala de las reglas)
- Contenido: Def 7; Teorema 1 (trichotomía κ₀=0; (i,iii) autocontenido, (ii)
  vía Khalil); Prop 9 LQ cerrado (dial β_fast−α_fast=2, ω=√(2/Δ_fast),
  uit √(2−1)); Prop 7 + gauge (iii-bis); Prop 8 (dos Reina Roja
  independientes); **Prop 10 + Obs 6: la medición de la Reina Roja** (p≠q);
  m=2 dócil / m≥3 salvaje; peso-decay en m=2 (umbral: cualquier J
  positivo-estable). La álgebra de Ap L.2 (Lema 3, Prop 11, Prop 12, Prop 14)
  se absorbe aquí como apéndice (no es paper aparte).
- Teorema-meta: el coeficiente de Hopf en κ₀=0 (K.1: estándar, **no instanciado
  en ninguna instancia**, LQ degenerado l₁≡0). Único sitio donde queda una
  computación dinámica real por hacer.
- Empírico: 7/24 multiestables; Schur 24/24–20/24–4/24; 144/144; 96 cabezas
  ratio≤0.34; márgenes de retardo ρ+κ.
- Journal: SIAM J. Applied Dynamical Systems / Dynamic Games and Applications.

### P3 — «Un objetivo sin piso» (escala del entrenamiento)
- Contenido: tabla K.13 como esqueleto: la estabilidad rápida **falsa en general (7/24),
  teorema local**; la Lipschitz global de los campos parcial; los pasos decrecientes no se cumple; la acotación casi segura **rápida ⊢, lenta sin
  piso (refutada como coercividad)**; teorema local (K.3: umbral estricto
  T>‖W_q‖‖W_k‖‖W_v‖R_E² ⇒ la estabilidad rápida, Banach, R general); paso constante→EDO (K.14
  ⊢); el denoiser de difusión = la atención vive en el punto donde la estabilidad rápida falla
  (V₊=1,V₋=−1, F′(0)=1+η/T>1); el peso-decay pagado en dos monedas (repara la acotación casi segura
  vía K.4 y compra margen vía J↦J+μI, L1565–70).
- Registro: negativos + un teorema condicional; formato JMLR.
- Journal: JMLR / Neural Computation / TMLR.
- Gate: fix A4.

### P4 — «Atención a temperatura cero y reglas que sobreviven el redondeo» (escala de la computación)
- Contenido (cadena autónoma, L67–70: Prop 1, 16, 21, Corolario 6, no dependen
  de K ni de L.1/L.2 más allá de Def 10): Prop 1 (semi-conjugación exacta +
  bisimulación; búsqueda en diccionario, y se dice así); Prop 16 (puente sin
  one-hot: tasa e^{−g/T}, umbral T*, grad de Gram 2/n); Prop 17/18 (cota de
  Kantorovich); Prop 21 + Corolario 6 (lineales no fallan; separables por
  coordenada con función interna no balanceada fallan; el universo balanceado
  de 3 bits explicado por mecanismo y no por enumeración); conjetura
  nivel-1.5; F.2 escalera de memoria; F.4 existencia≠alcanzabilidad; F.5 los
  cuatro anclas; Obs 12; empiria F.6 (8 vecindarios + 512 de la Vida;
  T*≈0.2526/0.0321; conservadurismo 1.96–4.33×) + LifeGPT (20 lecturas sobre 17
  de 96 cabezas; 19 en los 9 desplazamientos de Moore y 1 en (2,-1) fuera del
  vecindario; masa>0.4, T_m∈[1.25,2.3]).
- Teorema-meta (el hilo del título): cierre general-n de Prop 21(i)/(iii) y
  Obs 16 vía la librería de Fourier–Walsh finita — computación combinatoria
  explícita que convierte «contar por enumeración» en «contar por mecanismo».
- Abierto nº 2 declarado: criterio de alcanzabilidad (F.4/H.7; el lema de
  codimensión está, el criterio de Hautus falta).
- Journal: Artificial Life / J. Cellular Automata / Physica D.

## 2. Sustrato compartido y cortes

- Ledger Coq → `sources/coq-verification-table.md`, por paper, sin crónica.
- Ap E como el mapa de la serie (48 celdas: 20 ⊢, 9 ∅, 4 imposibles, 15
  mixtas — la serie completa casillas, no las borra).
- Enunciado canónico de la frontera: en P1, con análogos por paper.
- Glosarios por paper (A/I para P1).
- §5 re-compartido como «apuestas sobre el mundo».
- Cortes: Ap H → 3 punteros (H.1 SGA al sustrato; H.6′ y el lema de codimensión
  H.7 se salvan); **Ap D** → 1 párrafo; **Ap M** → puntero de 2 líneas; las dos
  «tres lecturas» (Ap C vs cruce tasa=0/R₀=1/|λ|=1) físicamente separadas en
  P1.

## 3. Tareas de mecanización (en orden de dependencia)

1. **Prop 3(ii)** — `Prop3iiBilateralFixedPoint.v`, importa
   `Libertad.Continuation`. **CERRADO 2026-09-14** — 572 líneas (por encima de la
   estimación 300–450: la prueba libre de división del punto fijo y la estrategia
   eps-N C+1 con descomposición par/impar, más arreglos de divergencia
   WASM/9.1.1), 34 `Qed`, 0 `Admitted`, `coqc` 9.1.1 y `check.sh`/jsCoq código 0.
   Bloques como estaban estimados: (a) punto fijo por sustitución →
   (a·ku+kv)/(1−ac), prueba libre de división; (b) motor M²=acI con
   δ_{2m}=(ac)^m δ₀ (par/impar, cierre lógico con oráculo de `pow_lt_1_zero`);
   (c) oráculo eps-N: `pow_lt_1_zero`/`Pow_x_infinity`, compartido, estatus
   Hecho 5; (d) tricotomía |ac|≷=1 con contraejemplo (1+fp1,fp2); (e) ac=1 como
   línea de puntos fijos p_v=a·p_u+kv syss aku+kv=0, testigo (0,ku), sin teoría
   de rango. Gate de P1 disparado: Corolario 1 ◐→ en revisión aparte (la
   dependencia que lo mantenía en ◐ está ⊢, `paper.md` §6.4 actualizado a
   176 teorías/37872 líneas). No desbloquea Prop 4 (n general).
2. Teorema-meta 1 de P1 (frontera cuantitativa) — piezas: Λ=ln ρ(J) en
   hiperbólicos ⊢, **cota de Euler ⊢ (2026-09-18,
   `coq/theories/EulerTruncationFromLipschitz.v`: la constante $M_2$ de la Lipschitz uniforme en $K$ deja
   de ser hipótesis — se deriva de la Lipschitz que la Lipschitz uniforme en $K$ ya declara, y la cadena
   completa de K.14 queda sin ese parámetro)**, alineación ⊢ (2026-09-17,
   `AlignedGapInTheInterior.v`). **Corrección 2026-09-19**: que las tres piezas estén ⊢
   NO dejaba sólo redacción — faltaba el **ensamblaje**, que nadie había probado: que
   $\gamma$, $|\lambda|$ y $\Lambda$ coincidan en **signo** y no sólo en ubicación. Hecho
   en `coq/theories/QuantitativeFrontier.v` (seis bicondicionales). Sigue **afuera** la
   cuarta pata $\mathrm{sign}(\kappa_0)$, que §5 ítem 7 da sólo en el límite
   $\eta_s\to0^+$, y el ensamblaje de los términos de error en una cota única.
3. Teorema-meta 2 de P1 (región factible (L,|λ|)).
4. Hopf κ₀=0 en K.1 (P2).
5. General-n Walsh (Prop 21(i)/(iii), Obs 16) (P4).
6. Alcanzabilidad F.4/H.7 (P4).

## 4. Programa editorial

| # | Paper | Teorema-meta | Empírico | Gate | Journal |
|---|---|---|---|---|---|
| 1 | P1 hub | frontera cuantitativa + región (L,‖λ‖) | Ap J (13, 10⁻⁵) | Prop 3(ii) + A1–A3 | J.MathPsych / PRE-JSTAT |
| 2 | P4 CA | general-n Walsh + alcanzabilidad | F.6 (8+512) + LifeGPT | — | ALife / Physica D |
| 3 | P2 reglas | Hopf en κ₀=0 | 7/24, Schur | — | SIAM-ADS |
| 4 | P3 entrenamiento | teorema local la estabilidad rápida | las cuatro hipótesis del puente negativos | A4 | JMLR / Neural Comp |

Orden editorial: P1 primero (vocabulario, gate Prop 3(ii), hub); P4 en
paralelo (independiente por el propio texto); P2 luego (reusa el lema de
Prop 3(ii)); P3 al final (cheap-to-own, apoya el resto). P2 absorbe la álgebra
de L.2; P5 como documento desaparece.

## 5. Veredicto de publicabilidad

Matemática elemental demostrada y verificada (TVM/TFC, 2×2, Routh–Hurwitz,
P–B, Oseledets, Gelfand). No entra a top-math como está («el resultado es el
marco, no los teoremas»); entra con blancos correctos a ALife/Physica D (P4),
JMLR (P3), SIAM-ADS (P2), J.MathPsych (P1). El salto de registro de P1 depende
de los Teoremas-meta 1 y 2. Cada paper es un teorema con su medida, no un
marco con su tema.

## 6. Decisiones del 2026-09-14

- Opción A adoptada: Ap J (la frontera medida) va a P1; la teoría de autómatas
  (Prop 1, 16–18, 21, Corolario 6, F.6/LifeGPT) y el hilo del título van a P4.
- Obs 5bis: la percepción reescribe enrutamiento (W_q,W_k); el paso de valor
  W_v queda fuera de su alcance. Dos ejes (enrutamiento/valor vs
  numerador/denominador) que no deben superponerse.
- «13/13» corregido a 13 configuraciones / 14 filas (cruce en (3.0,0.5)).
- Verificar antes de citar en P2: numeración de «Corolario 4» (K.11 árbol de
  decisión vs L.2 criterio RR, L5070–96). **Verificado 2026-09-14: sin conflicto.
  Hay UN solo «Corolario 4»** — el árbol de decisión completo a $m=2$, enunciado
  canónico en Apéndice L.2 (L5071, ancla `10b692c4-…`), con el criterio RR como
  ramas (iii)/(iv) vía Definición 9, no como corolario aparte. K.11 (L4096, «la RR
  tampoco se siente») lo cita como clasificador del protocolo de medición (L4133);
  §6.4 lo marca ⊢ (`BivectorLagrange.v` + `Corolario4TreeM2.v`). El registro
  (`result-ids.json`) tiene una sola entrada «Corolario 4» y el resolver devuelve
  una lectura. Citar en P2 como «árbol de decisión (Apéndice L.2)» sin desambiguador.