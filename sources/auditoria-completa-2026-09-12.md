src: tres auditorías independientes (Opus) lanzadas el 2026-09-12 a pedido del usuario
     («busca contradicciones en todo el paper y el proyecto, auditoría completa, es falseable y
     lo más importante es publicable top math journal»), verificadas a mano contra los archivos.
title: Auditoría completa — contradicciones, falsabilidad y publicabilidad, con veredicto y plan.
o/: Claude Code (sesión 2026-09-11/12)

## 0. Corrida autoritativa (respaldo de «172 teorías, 0 Admitted»)

`LIBERTAD_REQUIRE_COQ=1 pytest tests/` (45 min): 750 passed, 7 failed, 2 skipped. Ninguno en la
matemática. Dos míos, corregidos (orden de `_CoqProject` para el build en frío; etiquetas de
filas «Teorema 1 — …» con ⊢ frente al ◐ de §6.4 → «la estabilidad rápida local, pieza de la fila Teorema 1»).
Cinco de la otra sesión (dos nativos sin registrar, `CoupledSmallGainVector.v` sin fila y con
duplicados sin reconocer, ancla de B.4).

## 1. Veredicto de árbitro (revista top de matemáticas): **reject**, con aliento a resometer
dos papers separados en inglés de 20–30 páginas (el núcleo del juego de reglas; el hilo AC /
operador de ruido). Verificado y compartido por mí, con matices:

- **El cambio único que más sube** (verificado en K.15/K.17): Teorema 1 está enunciado «bajo
  las cuatro hipótesis del puente», pero su prueba usa sólo Lema 2 (función implícita + ρ(D_xF)<1 en el equilibrio)
  y Hurwitz; las otras tres hipótesis del puente son hipótesis del Hecho 5. Y la estabilidad rápida tal como está definida (l. 3079) es
  la global, que el paper ahora declara falsa para su objeto → el teorema es vacuo para la
  atención softmax. Fix: definir **la estabilidad rápida local** en K.4 (rama C¹ de puntos fijos en un entorno de
  θ* con ρ(D_xF)<1), reenunciar Teorema 1 bajo la estabilidad rápida local sin las otras tres hipótesis del puente, y mover la estabilidad rápida global +
  las otras tres hipótesis del puente al corolario con Hecho 5. **Decisión del usuario (D1′).**
- **Cuantificador de la estabilidad rápida** (árbitro + auditor de contradicciones, coinciden): la estabilidad rápida es ∃Θ₀
  abierto; la Observación 7 exhibe una rama abierta donde vale (V₊<V₋) → no «refuta» un
  existencial, localiza Θ₀; la multiestabilidad (7/24 sorteos) excluye esos θ de Θ₀. Fix:
  la estabilidad rápida puntual «la estabilidad rápida en θ», Θ₀ := {θ : la estabilidad rápida en θ}; los negativos pasan a «θ ∉ Θ₀» y no se ha
  exhibido ningún θ* del juego de atención dentro de Θ₀. Encaja con la estabilidad rápida local. **D1′.**
- **Instrumento de Ap. J** (verificado en `lewin_former.py:174–232`): el mapa medido es la
  transmisión de identidad (adopción escalar logística + identidad vectorial); el campo de E y
  los teachers EMA sólo viven en el entrenamiento. El paper ya dice que la logística es de
  diseño y que lo falsable es el acoplamiento cruzado; pero «dos jugadores de campo de atención
  acoplados con auto-destilación EMA» describe el entrenamiento. Fix de prosa (§4.6, J, §5).
- **la acotación casi segura lenta**: `FreeEnergyUnboundedBelow.v` prueba «sin piso a lo largo del rayo» (dos
  logits); «‖θ_k‖ diverge» no está probado (el descenso puede estancarse). Tres estados
  simultáneos («refutada» K.4/§5/§6.4, «Abierta» K.13 l. 4143, «hipótesis» K.5 l. 3617,
  «cierra la acotación casi segura» Obs. 11 l. 4301). Fix: un solo estado, partido en la acotación casi segura rápida (acotada, ⊢) y
  la acotación casi segura lenta (sin coercividad, ⊢; divergencia observada con paso constante, no probada;
  weight decay la restaura, ⊢).
- **Novedad**: lo clásico reempaquetado es la mayoría (MVT, Gelfand, Lyapunov, Bendixson,
  Banach, Baillon-Haddad, Jury). Candidatos a contenido propio: L.4 (atención sobre el
  hipercubo = operador de ruido de Bonami–Beckner; qué reglas sobreviven al redondeo), Obs. 10
  (gradiente syss atado), T_c = σ_min(C), Obs. 7/8. Ningún teorema que una revista top de
  dinámica aplicada publique como resultado principal **en esta forma**.
- **Estructura/idioma**: 5945 líneas, cuatro auto-resúmenes, apéndices A–M, Lewin/LifeGPT/
  Clifford, en español. Núcleo mínimo (lista del árbitro, la comparto): Def. 1 + identidad
  fluctuación-disipación; Obs. 10/7/8/9/11; juego saciado de dos jugadores (cierre local
  monótono-cocoercivo, T_c, multiestabilidad); Def. 7 + Lema 2 + **Teorema 1 reenunciado** +
  Prop. 7/9 + Cor. 2 + puente Hecho 5 como corolario aparte; hilo AC como paper separado.
- **Apuestas más fuertes**: T_c=σ_min(C) con ley de amplitud; Obs. 8 sobre un modelo ajeno;
  la acotación casi segura lenta sin weight decay; multiestabilidad 7/24 (no está en la tabla de §5 — añadir);
  LifeGPT vs temperatura. **Más débiles**: «la brecha se comporta como alineada» (alineación
  de diseño); «weight decay corre el espectro con pendiente 1» (definicional); «dos libertades
  ejes independientes» (Obs. 14: independientes por no especificación); «retardo y signo»
  enunciado escalar cuando en d>1 con rotación el propio K.13 muestra que el retardo sí puede
  desestabilizar (26/400); Corolario 2 (exponente −½ en un toy LQ).
- **Coq**: «172, 0 Admitted» es literal (2 Axiom declarados). Sobre-afirmaciones en la prosa,
  no en las tablas: «V decae a tasa 2μ a lo largo de la EDO» (el lema es la desigualdad
  algebraica); T_c «mecanizado» con Hessiana a mano; «la acotación casi segura refutada» más fuerte que el archivo.
  «76 archivos con Hypothesis» (l. ~1338) está desactualizado: 82.

## 2. Contradicciones internas (auditor 2), verificadas

**P0-1 (real, la más peligrosa)**: λ′ tiene dos definiciones. §2.2 (l. 278–286): λ′ es la
rigidez EMA de la identidad, mezcla convexa, «el barrido de J recorre λ′ de 0.5 a 3.0 para
cruzar |λ|=1»; Obs. 5ter (l. 3073): «el barrido recorre λ′ hasta 2.0 … y ésta es la frontera
que cruza» (λ′+β=2); §4.6/J: λ′ es la **ganancia de transmisión** logística del instrumento
(`lambda_identity`), la EMA es τ, y la frontera cruzada es R₀=1 en λ′≈0.9. Tres fronteras
incompatibles. Fix: en §2.2 quitar la frase del barrido; en 5ter borrar «hasta 2.0 … ésta es
la frontera»; en §4.6 y J una frase: «λ′ aquí es la ganancia de transmisión del instrumento,
no la rigidez EMA de §2.2 (que en el instrumento es τ=0.05)».
**P1-2/3**: la estabilidad rápida «abierto» y «falsa» en la misma frase (l. 3004, §1.1 l. 134); cuantificador
(ver §1). **P1-4/5**: la acotación casi segura (ver §1). **P1-6**: mi fila de Teorema 1 en §6.4 atribuye los 7/24 a
la simetría de intercambio (son repertorios **distintos**; la simetría fuerza espejos con
repertorio compartido). **P1-7**: §4.6 «0.4–6 %» vs J «0.4–12 %». **P2-8**: «pasos decrecientes
rescatan la acotación casi segura» (K.14) vs «no es artefacto del paso» (K.4). **P2-9/10/11**: K.2 «incondicional»
vs «con umbral en T»; K.8 cuenta tres rutas donde K.2≡LQ; K.2 «cierra las cuatro hipótesis del puente» vs su propia
tabla (escape no acotado). **P2-12**: §6.2 «Teorema 1 necesario y suficiente». **P2-13**:
|λ|=1⇔γ=1 vs |γ|=1. **P2-14**: «libertad-de-meta máxima en γ=0» vs 𝓛>1 para γ<0. **P2-15**:
fila la estabilidad rápida de K.13, comentario «contracción local (Prop. 4)» contradice su estado. **P2-16**:
instrumento ciego 5×10⁻² vs 6×10⁻³–8×10⁻². **P2-17**: LifeGPT 20 vs 17 cabezas. **P2-18**:
sobrecarga de β (EMA / cocoercividad), μ (monotonía / weight decay / norma), γ (H.1).

## 3. Contradicciones entre documentos (auditor 3) — pendiente de recepción.

## 3. Contradicciones entre documentos (auditor 3), verificadas y ejecutadas

- **P0** «ganancia propia a menos de 0.05 de 1» era media verdad (0.58–0.99; lo cierto es
  «la cruzada supera al margen propio en 20/24») → corregido en paper, NUCLEO, TEST_SUMMARY,
  cabecera y docstring.
- **P0** tres números sin artefacto («36 instancias», «3 %/26 de 400», «‖K−K_pred‖≤3e-11»)
  → ahora regenerables: `universal_amplitude` (24 filas, d≤8), `random_block_survey` (dos
  escalas; símétricos 0/400, generales 113/400 a escala grande, 0/288 bajo el margen, 0/119
  entre 1 y 1.25) y `antisymmetric_part_structural_residual` en `cocoercivity_bounds`
  (≤2.5e-11). Prosa de K.13 actualizada a los números regenerados. Guarda nueva
  `test_paper_ratios_match_the_artifact` (24/24, 4/24, 144/144, 7/24, 42/48, 36, 94–100 %,
  2 %, 113/400, 0/288, 0/119, η₀=2β a 10 %).
- **P0** γ/μ en la cabecera de `GapObservableClosesTheTwoFreedoms.v` y en las dos tablas →
  corregido.
- **P1** tablas: «no en paper.md» (ya está), ∅ obsoletos una fila arriba del cierre, conteos
  de Qed (41/15/17/7/6), Clifford (◐ con `check.sh` 0), fila la acotación casi segura de K.13, 7/24 mal
  atribuidos, cabeceras (72→144, 0.99–1.00→0.91–1.02, μ 0.04–0.33, 1.5→0.5–4.6, «Not in
  Coq» cerrado, T_m cota no fórmula, 17 cabezas/9 desplazamientos, ruta nativa), PLAN §13.3
  P1(a) y «cierra la pregunta 3» (medido, no probado), NUCLEO §14 retractación parcial,
  NUCLEO 104, fuentes h1/tasa → todo corregido.
- **P2 pendiente**: `mu_beta_le_one` y `mu_le_L` como hipótesis (derivables); K.8/K.2
  enumeración de rutas y «K.2 cierra las cuatro hipótesis del puente» vs su tabla (escape); Obs. 14 «ejes
  independientes» (reformulación, decisión); §5 «weight decay pendiente 1» (definicional,
  decisión).
- Incidente: un `json.dump` con `int64` truncó el artefacto a mitad de escritura; reparado
  desde el prefijo válido y regenerado. Regla: construir el texto con `json.dumps` y escribir
  después.

## 4. Ejecutado en el paper (2026-09-12, dos tandas, auditoría de pérdida: 8 candidatos, todos
reemplazos intencionales)

λ′ desambiguado (§2.2, 5ter, §4.6, J); instrumento descrito como lo que es (§4.6, J, fila §5);
la acotación casi segura un solo estado en seis sitios; la estabilidad rápida «abierto/falsa» resuelto (§1.1, l. 3004); 7/24 bien
atribuidos; 0.4–12 %; 6e-3–8e-2; fila la estabilidad rápida comentario; 82 archivos; K.2 sin umbral; §6.2
«suficiente, salvo el filo necesario»; |γ|=1; «máxima sobre γ≥0»; 17 cabezas; β/μ
desambiguados en K.4; fila nueva de §5 «multiestabilidad» con refutador.

## 5. Decisiones pendientes del usuario

- **D1′ (la que más sube)**: la estabilidad rápida puntual + la estabilidad rápida local + Teorema 1 reenunciado sin las otras tres hipótesis del puente,
  con el puente Hecho 5 como corolario aparte. Cambia el enunciado del teorema central.
- **D-estructura**: dividir en dos papers en inglés (núcleo del juego de reglas; hilo AC /
  operador de ruido), cortar apéndices C, D, E, H, I, M, L.1–L.2 y tres de los cuatro
  auto-resúmenes. Veredicto del árbitro: reject en esta forma; el núcleo mínimo está en §1.
- **D-apuestas**: reformular o quitar «weight decay pendiente 1» y «dos libertades
  independientes».

## 6. D1′ aplicado (2026-09-12, visto bueno «vayamos paso a paso»)

- K.4: **la estabilidad rápida en θ** (puntual; Θ₀ := {θ : la estabilidad rápida en θ}; refutar es exhibir θ ∉ Θ₀) y
  **la estabilidad rápida local en θ*** (rama C¹ de equilibrios rápidos con ρ(D_xF)<1 en un entorno; es todo lo
  que Lema 2 y Teorema 1 consumen; la estabilidad rápida global la implica y no al revés).
- Lema 2: «Bajo la estabilidad rápida local en θ*»; prueba: la rama de la función implícita **es** la rama de
  la estabilidad rápida local (única bajo la estabilidad rápida global).
- Teorema 1: «bajo la estabilidad rápida local», sin las otras tres hipótesis del puente; paréntesis de alcance actualizado (la rama
  saciada de dos jugadores lo satisface en la cuenca del equilibrio calculado).
- Puente iterado→EDO: párrafo tras el teorema convertido en corolario explícito (sin número
  nuevo): la estabilidad rápida global + las otras tres hipótesis del puente se consumen **ahí**; la atención softmax real no las
  satisface: «el Teorema 1 vale ahí, el puente no».
- Alcance del Teorema 1, §1.1 «estatus de la estabilidad rápida», §4.5, fila de §6.4: alineados.
- Auditoría de pérdida: 0 unidades sin rastro. Guardas verdes.

## 7. Paso 2 aplicado: las apuestas débiles de §5 (2026-09-12)

- «*Weight decay* corre el espectro con pendiente 1» → «el optimizador real se comporta como
  gradiente + μθ»: con descenso puro la pendiente es 1 por definición (fila vacía); lo falsable
  es que momento/Adam/normalización/clipping preserven el corrimiento rígido.
- «Las dos libertades son ejes independientes, demostrado» (§6.1) → independencia **por no
  especificación** (Obs. 14): el marco no dice cómo γ surge del juego de atención; la única
  relación medida es condicional a alineación (§4.4, B.4, J). Prop. 8 da la razón de orden vs
  métrica.
- «Retardo y signo» acotada a su alcance real: canal escalar y bloques simétricos (0/400);
  con rotación dentro de un jugador el retardo sí desestabiliza (113/400) salvo dentro del
  margen ρ+κ<1; tres refutadores.
Auditoría de pérdida: 3 candidatos, los tres reemplazos. Guardas verdes.

## 8. P1 y P2 ejecutados (2026-09-12)

- **P1 — EMA en dimensión general** (`coq/theories_native/EmaSymmetricBlocksSafe.v`, 5 Qed,
  nativo 0): con $A,B$ simétricas y rango numérico de $A\pm B$ en $(-1,1)$, el modo con copia
  EMA es Schur-estable para todo $\tau\in(0,1]$ — reducción de Rayleigh a la cuadrática de
  Jury (`quadratic_root_in_disk`: Vieta con la conjugada si $l\notin\mathbb R$, factorización
  si $l\in\mathbb R$). Carencia (i) de Teorema 1 cerrada en dimensión general (idealización
  simétrica; el juego medido es casi simétrico). Fila de §6.4 y K.4 actualizadas; conteos
  nativos 37/7037. Lección de toolchain registrada: `From mathcomp Require Import lra ring`
  después de `Require Import Reals`, o `ring` es el de la stdlib y falla sobre $\mathbb C$.
- **P2 — rutas de K.8/K.10** (auditor 2, #10/#11): «tres rutas con mecanismos mutuamente
  distintos» → dos mecanismos (núcleo linealizado ≡ LQ; cableado amortiguado) + la rama
  saciada; K.2 «cierra las cuatro hipótesis del puente sin hipótesis pendientes» → las tres primeras hipótesis del puente sin hipótesis, la acotación casi segura
  salvo escape, $S_J\succ0$ comprobable; mismo ajuste en K.10.
Auditoría de pérdida acumulada desde la pasada de apuestas: 7 candidatos, todos reemplazos.
