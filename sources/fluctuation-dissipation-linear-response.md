src: derivación propia + referencia externa
title: Respuesta lineal / fluctuación-disipación — la sensibilidad de la conducta a la necesidad ES la covarianza de la atención
o/: Claude Code (revisión independiente, sesión 2026-07-16)

# Estatus

**Promovido a `manuscript/paper.md` (Apéndice C, párrafo "La respuesta es la
covarianza") y a la tabla de cobertura Coq §6.4** — no como fila nueva de la tabla de
lecturas (esa tabla exige rellenar las cuatro columnas con vocabulario ya establecido en
cada lectura; en vez de eso se agregó como párrafo aparte, mismo patrón que "La moneda
es la información"). El puntero a la Observación 2 se hizo desde el lado de Apéndice C,
explícitamente hedged ("variable distinta, misma idea"), sin editar el enunciado de la
Observación 2. Referencias (Kubo 1957, Amari 2016, Bridle 1990) agregadas a la
bibliografía del paper. `NUCLEO.md`/`MAPA_CONCEPTUAL.md` actualizados con nodo `resp` y
aristas correspondientes.

# Lo exacto (derivado a mano)

**Afirmación.** La sensibilidad de la conducta `b` (Definición 1) a la necesidad `N` es,
exactamente, `1/T` por la covarianza —bajo la propia distribución de atención `w`— entre
los valores `V` y las condiciones `C`:

$$\frac{\partial b}{\partial N} \;=\; \frac1T\,\mathrm{Cov}_w(V,C)
\;=\; \frac1T\Big(\sum_i w_i V_i C_i^{\top} - b\,\langle C\rangle_w^{\top}\Big),
\qquad \langle C\rangle_w := \sum_j w_j C_j.$$

Y el bloque que la genera es el Jacobiano del softmax, que es exactamente la matriz de
covarianza / **información de Fisher** de la distribución de Boltzmann `w`:

$$\frac{\partial w}{\partial \alpha} \;=\; \frac1T\big(\mathrm{diag}(w) - w\,w^{\top}\big)
\;=\; \frac1T\,\mathcal I(w),$$

con `α_i = ⟨N,C_i⟩` las valencias (Definición 1) y `T` la temperatura.

**Derivación.** `w_i = e^{α_i/T}/Z`, `Z=Σ_j e^{α_j/T}`. Derivando,
`∂w_i/∂α_j = (1/T)(δ_{ij} w_i − w_i w_j)`, que es la entrada `(i,j)` de
`(1/T)(diag(w)−ww^⊤)` — la covarianza del vector indicador bajo `w`, i.e. la información
de Fisher de la familia exponencial con parámetro natural `η=α/T`. Como `α_i=⟨N,C_i⟩`,
`∂α_i/∂N = C_i`, y `b=Σ_i w_i V_i`:
$$\frac{\partial b}{\partial N}=\sum_i V_i\,\frac{\partial w_i}{\partial N}
=\frac1T\sum_{i,j} V_i(\delta_{ij}w_i - w_i w_j)C_j^{\top}
=\frac1T\Big(\sum_i w_i V_i C_i^{\top} - \big(\textstyle\sum_i w_i V_i\big)\big(\textstyle\sum_j w_j C_j\big)^{\top}\Big),$$
que es `(1/T)Cov_w(V,C)`. `∎`

**Qué teorema externo es.** Esto es, literalmente, el **teorema de fluctuación-disipación
/ respuesta lineal** de la física estadística (fórmula de Kubo, 1957): la respuesta de un
observable medio `⟨V⟩` a un campo aplicado que sesga las energías (aquí `N`, que entra en
`E_i=−⟨N,C_i⟩`, exactamente el renglón "campo aplicado" del Apéndice C) es `1/T` por la
covarianza del observable con la cantidad acoplada al campo. En vocabulario de familias
exponenciales / geometría de la información (Amari, 2016): `𝓕=−T ln Z` es el generador de
cumulantes, su Hessiano es la métrica de Fisher `𝓘(w)=diag(w)−ww^⊤`, y esa métrica es el
Jacobiano del softmax. No hay nada que conjeturar: son identidades estándar aplicadas a
los objetos ya definidos.

# Por qué es nuevo para el proyecto (y con qué se enlaza)

El proyecto ya tiene la atención como **media** posterior/térmica (Apéndice C) y como
término de selección de Price (`b=V̄+R·Cov(w,V)`, Lema A). Lo que **no** tiene es el
**segundo momento como respuesta**: ningún archivo de `sources/` ni el paper mencionan
Fisher, Kubo, fluctuación-disipación ni el Jacobiano del softmax como covarianza
(verificado por grep, 2026-07-16). Enlaces internos que abre (segundo orden, dentro del
propio paper):

1. **Con Price (Lema A) y Obs. 6 / `H(w)`.** Tres resultados ya probados son lecturas del
   **mismo segundo momento de `w`**: Price usa `Cov(w,V)` (covarianza peso–valor); esto
   usa `Cov_w(V,C)` (covarianza valor–condición bajo `w`); Obs. 6 usa `‖w‖²−w_{i*}²` (la
   masa fuera de blanco, un funcional de varianza de `w`). "El segundo momento de la
   distribución de atención" es un objeto leído tres veces.
2. **Con la no-identificabilidad (Observación 2 / Proposición 2).** Da la razón profunda
   de por qué "a `v` constante no se lee `γ`": la información de Fisher en esa dirección
   es la covarianza `(1/T)Cov`, y sin excitación persistente esa covarianza (esa
   sensibilidad) no se activa — la señal identificable es exactamente el bloque de Fisher.
   "Perturbar para medir" (Obs. 2, Prop. 17) es, en este lenguaje, **excitar el sistema
   para leer su susceptibilidad**: la respuesta medida ES la covarianza. Es el puente
   limpio entre el eje de identificabilidad y el aparato de física estadística del
   Apéndice C, que hoy están desconectados.
3. **Con `T→0` (Proposición 5).** La covarianza `(1/T)Cov_w` colapsa (fuera de empates
   `w` es one-hot, `Cov→0`) salvo en la frontera de decisión, donde diverge como `1/T`:
   la respuesta infinita en el borde del argmax = la no-diferenciabilidad del AC duro. Da
   una lectura cuantitativa del filo del puente CA↔atención.

# Lo heurístico / a vigilar

- La lectura "identificabilidad = susceptibilidad" es exacta como afirmación sobre el
  bloque de Fisher, pero atarla formalmente a `γ` (no a `N`) exige la misma reducción
  `v:=η⟨b^P,g⟩` que en `price-atencion-cultura-doble.md` §B quedó como hipótesis motivada,
  no forzada. No sobreclamar: lo probado es `∂b/∂N=(1/T)Cov`, sobre `N`, no sobre `v`.
- "Geometría de la información del marco entero" es tentador (métrica de Fisher sobre el
  espacio de reglas `Θ`, conexión con `J=S_J+A`) pero no derivado acá; candidato aparte.

# Qué falta para promover al paper

1. ~~Formalizar en Coq el caso escalar~~ — **hecho.** `coq/theories/FluctuationDissipation.v`
   prueba `derivable_pt_lim behavior N0 ((Σ w_i V_i C_i − behavior N0·Σ w_j C_j)/T)` desde
   cero con `Coq.Reals` (`derivable_pt_lim`, sin límites informales), 0 admits, verificado
   con `check.sh`/jsCoq. No reusa `FieldTheory.v` directamente (duplica sus definiciones de
   `expw`/`Zpart`/`weight`/`behavior` con `N` ahora variable, porque `FieldTheory.v`'s
   Section generaliza sobre `alpha` como parámetro fijo, no como función de `N`) — sí seguía
   su estilo (mismos nombres, mismos helpers `sum_f_R0_*`). Notas de la prueba: (i) nombrar
   la susceptibilidad `S` colisiona con el constructor `nat` `S` — se usó `Susc`; (ii)
   `derivable_pt_lim_div`/`_comp` producen valores en la forma cruda del combinador
   (`Rsqr`, orden de términos) que no coincide sintácticamente con la forma cerrada
   objetivo — hace falta `pose proof` + `replace ... by field` explícito en cada paso, no
   `apply` directo; (iii) `ring` falla en cualquier paso con una división real de por medio
   (usar `field` con la hipótesis de no-nulidad como conjunción `A<>0 /\ B<>0` cuando hay
   dos denominadores).
2. Decidir destino: fila "respuesta / susceptibilidad" en la tabla del Apéndice C
   (`∂⟨O⟩/∂campo = (1/T)Cov`) + un puntero de una línea desde la Observación 2. No es
   Apéndice J (esto está derivado, no es una identificación no desarrollada).

# Referencias

- Kubo, R. (1957). Statistical-mechanical theory of irreversible processes. I.
  *Journal of the Physical Society of Japan*, 12(6), 570–586.
- Amari, S. (2016). *Information Geometry and Its Applications*. Springer. (Familias
  exponenciales: `𝓕=−ln Z` como generador de cumulantes; Hessiano = métrica de Fisher.)
- Bridle, J. S. (1990). Probabilistic interpretation of feedforward classification
  network outputs (softmax; Jacobiano `diag(w)−ww^⊤`). En *Neurocomputing*, Springer.
</content>
