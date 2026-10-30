src: revisión ruthless 2026-09-02, referee de síntesis. Fase 3 ejecutada sólo en su forma
  mínima (pasaje unificador en K.13, commit b7bfe1e); la fusión completa queda diferida y
  documentada acá.
title: Fusión completa del criterio de covarianza — plan diferido, con el costo real medido
  (y la corrección de un bloqueador que resultó falso)
o/: Claude Code (sesión 2026-09-02)
coq: no aplica todavía. Los siete archivos que corren el argumento tienen nombre
  **descriptivo**, no numérico — dato central para este plan, ver §3.

# Fusión completa del criterio de covarianza: qué falta, y qué costaría

## 1. Qué se hizo y qué no

**Hecho (b7bfe1e):** un pasaje al inicio de Apéndice K.13 enuncia el criterio compartido
una sola vez —el espectro de $I+(\eta/T)\mathrm{Cov}_{w(p^*)}(V,C)W_q$ en el disco
unidad— y una tabla de cinco filas dice qué familia de $V$ instancia cada Observación.
Los enunciados, números, demostraciones y respaldo Coq quedaron intactos.

**No hecho:** la propuesta original del referee — colapsar las cinco Observaciones en
**una** Proposición, con las cinco degradadas a filas de esa proposición. Eso es lo que
este documento planifica.

## 2. Qué sería la fusión completa

Una única Proposición, con la forma:

> En un punto fijo $p^*$ de $p_{t+1}=p_t+\eta\,b(p_t)$, la estabilidad local se decide
> por $\mathrm{spec}\big(I+(\eta/T)\mathrm{Cov}_{w(p^*)}(V,C)W_q\big)\subset\mathbb D$;
> condición suficiente: parte simétrica de $\mathrm{Cov}_{w(p^*)}(V,C)W_q$ definida
> negativa y $0<\eta<2T/\|\cdot\|$. Instancias: (a) $R=2$ con $C_\pm=\pm1$ …; (b) $R$
> general …; (c) perturbación …; (d) $V=C$ …; (e) rama saciada $V_i=cW_q^\top C_i$ …

con las Observaciones 7, 8, 9, 11/11bis y la nota de multiplicidad a $R\ge3$ como incisos.

**Salvedad que debe sobrevivir** (el referee la marcó explícitamente, y sigue vigente):
la conclusión **global** de Observación 11 no sale del criterio local. Sale de convexidad
(Baillon–Haddad + Opial). El inciso (e) tiene que llevar su propia cláusula global
separada, no heredarla de la proposición madre.

## 3. El bloqueador que creí tener, y que no existe

Al no hacer la fusión escribí que los números de estas Observaciones "viven en los nombres
de archivo Coq", y que renumerar desincronizaría el paper de sus artefactos de
verificación. **Eso es falso, y conviene dejarlo dicho para que nadie lo herede.**

Los archivos que corren este argumento tienen nombre **descriptivo**:
`FluctuationDissipation.v`, `FluctuationDissipationGeneralDim.v`,
`FluctuationDissipationGeneralDirection.v`, `AttentionStabilityExactCriterionN2.v`,
`PsdRepeller.v`, `SatiatedBranchExpansive.v`, `NearTiedLineLocalStability.v`. Ninguno
codifica un número de Observación en su nombre. (Los que sí codifican número son otros:
`Proposicion21*`, `Corolario6*`, `Teorema1*` — y esos no están en juego acá.)

Lo que sí existe es referencia **interna** por número, en comentarios y encabezados: 16
menciones a "Observacion 11", 5 a "Observacion 9". Son comentarios, no identificadores de
compilación: renumerar exige editarlos, no rompe ninguna prueba.

## 4. El costo real, medido

| Objeto | Citas en `paper.md` | Citas en `sources/`+`NUCLEO`+`TODOS` |
|---|---|---|
| Observación 7 | 22 | 13 |
| Observación 8 | 13 | 12 |
| Observación 9 | 7 | 40 |
| Observación 11 | 15 | 82 |

Total ≈ 57 en el paper, ≈ 147 fuera. Ése es el costo verdadero: **no** los nombres de
archivo Coq, sino ~147 citas en documentos de trabajo, muchos de ellos **fechados** —
registros de un momento, que reescribir falsifica y no reescribir deja rotos.

## 5. Cómo hacerlo bien, si se hace

El proyecto ya tiene el mecanismo sancionado (renumeración del 2026-08-07): marcadores de
anotación reconocidos por `tests/test_coq_table_drift.py`
(`test_every_cited_apendice_subsection_exists` y sus `_ANNOTATION_MARKERS`), que permiten
que una cita vieja siga siendo válida si lleva una anotación de renumeración cerca.

Secuencia propuesta:
1. Decidir el destino: ¿los cinco incisos van bajo una Proposición nueva (número nuevo al
   final de la secuencia, sin renumerar nada más) o reemplazan a las Observaciones?
   **Recomendado: proposición nueva que las cita**, no reemplazo — conserva las 147 citas
   externas intactas y aun así da el enunciado único. Es la opción barata que captura casi
   todo el valor.
2. Sólo si se elige reemplazo: renumerar en `paper.md`, actualizar los comentarios de los
   siete `.v` (no afecta compilación), y anotar las citas externas con el marcador
   sancionado en vez de reescribir los documentos fechados.
3. Correr `tests/test_coq_table_drift.py` — es el guardián que detecta citas colgantes.
4. Ronda de revisión independiente después, no en el mismo pase (regla aprendida tres
   veces esta sesión: un pase de corrección introduce sus propios bugs).

## 6. ¿Vale la pena?

El pasaje ya integrado captura el beneficio conceptual principal: el criterio se enuncia
una vez y el problema abierto de la estabilidad rápida para el campo libre queda formulado en una línea.
Lo que la fusión completa agregaría es *estructural* —cinco resultados dejan de parecer
independientes— a cambio de tocar ~204 citas.

Recomendación honesta: hacerlo por la vía (1) —proposición nueva que unifica por
referencia, sin renumerar— o no hacerlo. El reemplazo con renumeración no compra
suficiente para justificar el riesgo sobre registros históricos.
