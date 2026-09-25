src: investigación propia (Claude Code, sesión 2026-08-31), respondiendo al hallazgo de
  una cuarta ronda de revisión ruthless (Opus, vía subagente): Apéndice K.3 afirmaba que
  el cableado amortiguado "cierra la estabilidad rápida como teorema condicional" para R general, pero su
  propio Lema (Krasnoselskii-Mann/Opial, no-expansividad) sólo da existencia +
  convergencia a *un* punto fijo, nunca unicidad — salvo en la fila R=2, donde sí se
  invoca contracción de Banach explícitamente. La unicidad es una cláusula literal de
  la estabilidad rápida ("tiene un único equilibrio"), así que la fila general-R del teorema no estaba
  realmente cerrada como la estabilidad rápida exige.
title: El cableado amortiguado cierra la estabilidad rápida completa para R general — el mismo umbral,
  hecho estricto, da Banach en vez de sólo Krasnoselskii-Mann
o/: Claude Code (sesión 2026-08-31)

# Cierre de la estabilidad rápida para R general en el régimen amortiguado, vía Banach

## 1. El hueco encontrado

K.3 usa la cota de Jacobiano ‖Db(p)‖ ≤ ‖Wq‖‖Wk‖‖Wv‖R_E²/T (uniforme en p, vía Popoviciu +
Cauchy-Schwarz ponderada) para dar **no-expansividad** de b cuando T ≥ umbral, y de ahí
invoca Brouwer (existencia) + Opial (convergencia de Krasnoselskii-Mann a un punto fijo).
Eso no da unicidad: un mapa no-expansivo puede tener muchos puntos fijos (el caso extremo,
la identidad, es trivialmente no-expansiva con todo K como conjunto de puntos fijos). La
tabla de K.3 llamaba a esto "Teorema condicional" para la estabilidad rápida en general, cuando la estabilidad rápida exige
"único equilibrio" como cláusula literal — sólo la fila R=2 (con "T estricto") invoca
Banach genuinamente, y sólo ahí se obtiene la unicidad de verdad.

## 2. La derivación (verificada a mano, verificada numéricamente)

**Observación clave**: la MISMA cota de Jacobiano que da no-expansividad con T≥umbral da,
con **T>umbral estricto**, una cota **c<1** uniforme (c := umbral/T). Esto no es un hecho
nuevo — es la MISMA desigualdad, sin debilitar a "≤1" en el último paso.

Cadena completa:

1. **Cota de Jacobiano, puntual y uniforme**: ‖Db(p)‖ ≤ c := ‖Wq‖‖Wk‖‖Wv‖R_E²/T < 1, para
   todo p (ya mecanizado, `AttentionNonExpansivePaperThreshold.v`, salvo que ese archivo
   fija la cota final a exactamente 1, no a un c<1 parametrizado).
2. **Desigualdad del valor medio vectorial**: K=conv{V_i} es convexo; para x,y∈K, el
   segmento [x,y]⊂K, y la cota puntual del paso 1 se integra a lo largo del segmento
   (exactamente el argumento que `JacobianSegmentIntegralBound.v` ya mecaniza para la cota
   fija en 1 — `gammabar_opnorm2_le`/`nonexpansive_from_jacobian_bound`). Con c<1 en vez de
   1, el mismo argumento da b **c-Lipschitz** en K, no sólo no-expansiva.
3. **Banach**: K cerrado, acotado, convexo, no vacío; b:K→K con constante c<1 ⟹ único
   punto fijo p*, con convergencia geométrica de Picard (y de cualquier promedio
   (1-α)p+αb(p), α∈(0,1], con constante (1-α)+αc<1 — ya no hace falta excluir α=1 como en
   el Lema de Krasnoselskii-Mann, que necesita α<1 estricto precisamente porque ahí b sólo
   es no-expansiva).
4. **Estabilidad global de la EDO**: con V(x):=‖x-p*‖², dV/dt = 2⟨x-p*,b(x)-x⟩ =
   2⟨x-p*,(b(x)-b(p*))-(x-p*)⟩ ≤ 2c‖x-p*‖²-2‖x-p*‖² = 2(c-1)‖x-p*‖² < 0 para x≠p* —
   estabilidad exponencial global, Lyapunov de un renglón.
5. **ρ(D_xF(p*))<1 estricto**: D_xF(p*)=(1-α)I+α·Db(p*), ‖D_xF(p*)‖≤(1-α)+αc<1.

Las cuatro cláusulas de la estabilidad rápida —único equilibrio (paso 3), estabilidad global (paso 4),
ρ(D_xF)<1 (paso 5)— quedan cubiertas, para R **general**, sin restricción a R=2.

## 3. Verificación numérica (no Coq — sanity check independiente)

Instancia aleatoria, d=3, R=5, T=1.5×umbral: cota teórica c=2/3; máxima razón de Lipschitz
empírica observada sobre 20000 pares de puntos aleatorios ≈0.03, consistente con la cota
teórica (script en el propio turno de la sesión, no archivado — reproducible con
`Wq,Wk,Wv` aleatorios, `T:=1.5·‖Wq‖‖Wk‖‖Wv‖·R_E²`, muestreo de pares (p,q) y medición de
‖b(p)-b(q)‖/‖p-q‖).

## 4. Qué NO está hecho todavía

- **No mecanizado en Coq.** Los dos bloques que la derivación reusa
  (`AttentionNonExpansivePaperThreshold.v`, `JacobianSegmentIntegralBound.v`) están fijados
  a la cota exacta 1 (no-expansividad), no a un c<1 parametrizado. Generalizarlos —
  reemplazar el `1` hardcodeado por un parámetro `c` y rehacer las mismas desigualdades— es
  mecánica directa, no investigación: cada paso interno (`nsqFi_le_nsq_z`,
  `gammabar_opnorm2_le`, etc.) usa `<=` contra `nsq n z` y se generaliza multiplicando por
  `c*c` en vez de dejar el factor implícito en 1. No intentado esta sesión por presupuesto
  de tiempo, no por dificultad prevista.
- El paso 2 (valor medio vectorial) usa que K es convexo, lo cual ya vale (K=conv{V_i} por
  construcción) — no es una hipótesis nueva.
- No se tocó el caso $R=2$ (ya cerrado, cota exacta $T^*=2/3$) ni la rama saciada de
  Observación 11 (mecanismo distinto, convexidad vía Baillon-Haddad).

## 5. Integración al paper — hecha esta sesión

`manuscript/paper.md`, Apéndice K.3: tabla actualizada (dos filas para T=umbral exacto vs.
T>umbral estricto), un segundo Lema añadido (Banach, umbral estricto) con la derivación
completa inline, marcado explícitamente ◐ (demostrado en prosa, no mecanizado) en su
propio texto y en §6.4. Propagado a: abstract, "Alcance del Teorema 1", K.10 — las tres
citas de mayor visibilidad que antes decían "condicional" sin distinguir el caso con y sin
unicidad.

## 6. Próximo paso, si se retoma

**Hecho, mismo día (§6 original, ya no pendiente)**: la generalización a cota `c`
paramétrica de `JacobianSegmentIntegralBound.v`/`AttentionNonExpansivePaperThreshold.v` —
`contractive_from_jacobian_bound`, `attention_ratio_bound`/`_lt_1`(`_paper`) — está hecha,
ver §5 arriba y `coq/TEST_SUMMARY.md`.

**Lo que sigue pendiente**: el ensamblaje de Banach mismo. `coq/theories/BanachContractionDecay.v`
(mismo día, respondiendo "coq?" tras cerrar lo de arriba) construye el fundamento —norma
euclídea, Cauchy-Schwarz con raíz, desigualdad triangular, decaimiento geométrico de la
secuencia de Picard entre términos consecutivos, dimensión general, 7 `Qed`, 0 `Admitted`—
pero se detiene ahí, deliberadamente, antes de la parte que faltaba. El plan exacto para
completarlo, si se retoma:

1. **Cota de Cauchy entre términos no consecutivos**: por inducción en $j$, probar
   $\mathrm{nrm}(x_{k+j}-x_k) \le c^k \cdot S(j) \cdot D_0$ donde
   $S(j):=\sum_{i=0}^{j-1}c^i$ y $D_0:=\mathrm{nrm}(x_1-x_0)$, encadenando
   `nrm_triangle` con `nrm_xseq_step` (ya construidas). Acotar $S(j)\le 1/(1-c)$
   (geométrica estándar) da $\mathrm{nrm}(x_{k+j}-x_k)\le c^k/(1-c)\cdot D_0$,
   uniforme en $j$ — la propiedad de Cauchy en $k$.
2. **Completitud componente a componente**: de la cota anterior, cada coordenada
   $i<n$ de la secuencia $(x_k\,i)_k$ es una sucesión de Cauchy real escalar (vía
   $(x_k\,i - x_m\,i)^2\le \mathrm{nsq}(x_k-x_m)$, término único $\le$ suma de
   cuadrados). `Coq.Reals.Rcomplete`'s `R_complete : Cauchy_crit Un -> {l | Un_cv Un l}`
   (ya en el bundle stdlib de este proyecto, no verificado todavía contra `check.sh`
   específicamente para esta prueba) da un límite $p^\star\,i$ por coordenada.
3. **Ensamblar y verificar convergencia en norma**: la suma finita de $n$ límites
   coordenados converge también en $\mathrm{nsq}$ (suma finita de términos que
   individualmente $\to0$), estándar, inducción en $n$.
4. **Punto fijo**: $b$ es Lipschitz (dado, $c<1$) $\Rightarrow$ continua; $x_{k+1}=b(x_k)$,
   ambos lados convergen a $p^\star$ (mismo límite, sucesión desplazada), da $b(p^\star)=p^\star$.
5. **Unicidad**: si $b(p^\star)=p^\star$ y $b(q^\star)=q^\star$, $\mathrm{nrm}(p^\star-q^\star)
   =\mathrm{nrm}(b(p^\star)-b(q^\star))\le c\cdot\mathrm{nrm}(p^\star-q^\star)$, y $c<1$
   fuerza $\mathrm{nrm}(p^\star-q^\star)=0$.

Estimado: real, acotado, mecánica estándar de análisis real — no investigación — pero un
paso genuinamente distinto del "generalizar una cota ya probada" que cerró §5: cada uno de
los 5 pasos es contenido nuevo, no un port. Presupuestar una sesión dedicada, no un
añadido rápido.

## 7. Cerrado, mismo día (continuación)

Los 5 pasos de §6 están hechos: `coq/theories/BanachContractionDecay.v`, 30 `Qed`
(23 nuevos sobre los 7 del fundamento), 0 `Admitted`, `check.sh` código 0. Cada paso
siguió el plan casi literalmente, con dos ajustes reales encontrados sólo al mecanizar
(no visibles en la derivación a mano de §6):

1. **Cota de Cauchy no consecutiva** (`nrm_xseq_dist_S`/`nrm_xseq_dist_bound`/
   `nrm_xseq_dist_any`): el telescopado usa `nrm_triangle3` (forma de tres puntos,
   nueva) en vez de reconstruir la igualdad vectorial `vsub x z = vadd (vsub x y)
   (vsub y z)` como una igualdad de funciones — este proyecto evita
   `functional_extensionality` en todas partes; en su lugar, `nsq_vsub_split` prueba la
   igualdad de `nsq` (no de las funciones-vector mismas) vía `sum_f_R0_ext` +
   `ring`, y `nrm_triangle3` reutiliza `nrm_triangle` sobre eso. La combinación
   algebraica final ($c^{k+j'}D_0+c^k S(j')D_0=c^kS(j'+1)D_0$) se hizo con una
   igualdad `assert`+`ring` explícita y luego `Rplus_le_compat`, no con `lra`/`nra`
   directo sobre el paso combinado — exactamente la advertencia de este proyecto sobre
   no pedirle a `nra`/`lra` que multiplique hipótesis entre sí.
2. **Unicidad** (`banach_fixed_point_unique`): de $\|p-q\|\le c\|p-q\|$ y $c<1$ concluir
   $\|p-q\|=0$ no es lineal (necesita "si $\|p-q\|>0$, multiplicar $c<1$ por $\|p-q\|$")
   — resuelto con un `destruct (Rle_or_lt ... 0)` explícito y `Rmult_lt_compat_r`, en
   vez de esperar que `lra` lo derive solo (falló una vez con "Cannot find witness",
   confirmando la advertencia).

Integrado a `manuscript/paper.md` (§6.4, Apéndice K.3: el Lema de cierre completo y su
nota de alcance, de "◐, ensamblaje no mecanizado" a "⊢ completo"),
`sources/coq-verification-table.md` (fila K.3), `coq/TEST_SUMMARY.md`, `coq/README.md`.
`tests/test_coq_table_drift.py` en verde. No commiteado (regla estándar del proyecto).

**Qué NO cambia**: sigue sin mecanizar la especialización a las constantes literales del
paper como UN SOLO teorema empaquetado (`AttentionNonExpansivePaperThreshold.v` da la
$c<1$ concreta; `BanachContractionDecay.v` la consume como hipótesis abstracta — no hay
un lema que encadene ambos archivos en un solo `Theorem`, aunque matemáticamente la
composición es directa). Tampoco se tocó el cierre para el mapa acoplado de dos
jugadores (Definición 7) — sigue siendo la brecha real y conocida de la estabilidad rápida, ver
`sources/estado-nucleo-libertad-dinamica-y-trabajo-pendiente-2026-08-31.md`.
