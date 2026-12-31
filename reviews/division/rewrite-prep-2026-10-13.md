# Preparación para la reescritura — 2026-10-13

Este documento es el punto de partida de la reescritura del paper con el título
**«Libertad cuantificada y reglas de autómatas»**. Fija tres cosas: la línea de base desde la que
se parte, lo que la reescritura no puede romper, y las decisiones que hay que tomar antes de
escribir.

## 1. Línea de base

- **Commits.** Todo el trabajo de las pasadas 12–17 está commiteado en cinco grupos sobre
  `experiment/fly-brain-as-p`:
  - `682d413` coq;
  - `3ce48db` analysis+tests;
  - `d5ef372` web+build;
  - `776c4c0` paper;
  - `d746ecc` docs.

  Fuera queda sólo `artifacts/web/embed/`, de la sesión concurrente.
- **Corrida autoritativa.** `LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 pytest tests/`
  dio 1006 passed, 0 failed, 0 skipped, antes del despliegue de siglas y del título. Después de
  esos dos cambios pasan las guardas rápidas (109).
- **El PDF construye.** El pipeline separa solo los subíndices que pandoc pega.

## 2. Dónde están las palabras (medido sobre el archivo vivo)

| Bloque | Palabras | % |
|---|---|---|
| Resumen + §1–§5 (el argumento) | ≈12 900 | 13 % |
| §6 (contribuciones, trabajo relacionado, **tabla §6.4**) | 12 121 | 12.5 % |
| Apéndice K (juego lento de reglas) | 34 809 | **35.9 %** |
| Apéndice L (bivector, y la cadena de autómatas L.3–L.4) | 7 198 | 7.4 % |
| Resto de apéndices (A–J, M, N) | ≈25 800 | 27 % |
| Referencias + material suplementario | ≈4 700 | 5 % |
| **Total** | **96 846** | |

Lo que esto dice: el argumento que el título promete ocupa una octava parte del texto; el
aparato del juego lento ocupa más de un tercio, y la cadena de autómatas celulares —la que el
título nombra— vive al 90 % de profundidad, en L.3–L.4 y F.

## 3. Lo que ya estaba decidido o medido (no re-derivar)

- **Partir el paper.**
  - `PLAN.md` retiró «partir el paper en dos» el 2026-09-06.
  - Una medición del 2026-09-24 (memoria `split-the-paper-K-L-M-is-half`) la reabrió con datos:
    el cuerpo cita K 47 veces, pero sólo 17 desde el argumento (§1–§4) y 30 desde las secciones
    meta (§5–§6).
  - Con eso **K es separable**, y el objeto nuevo más claro del documento es el puente
    atención ↔ operador de ruido de Boole (Proposición 21(i), Apéndice L.4).
- **Ya tienen solución en el texto:**
  - un resumen de 245 palabras (antes 1 275);
  - §1.1 como mapa de lo demostrado;
  - §6.3 como convención de lectura;
  - siglas desplegadas en su primer uso (con test).
- **Ya están en `PLAN.md` Track A, sin cerrar:**
  - A4 «el mapa es más grande que el territorio»;
  - A5 «el cuerpo indexa en vez de argumentar»;
  - A6 «densidad de incisos»;
  - A8 «los muros están en las listas».

  Su diagnóstico sigue vigente.

## 4. Lo que la reescritura no puede romper

Quince tests leen `manuscript/paper.md` y fallan si la reescritura rompe lo que vigilan:

- **Registro de resultados** (`test_result_registry.py`):
  - 130 anclas `<!-- id: … -->`, una por resultado numerado y subsección de apéndice;
  - no se escriben a mano: se regeneran con `analysis/build_result_registry.py`;
  - los laboratorios citan por esos ids (`[[ref:<uuid>]]`), así que mover o renumerar
    resultados es gratis mientras el ancla viaje con el resultado.
- **Partición de §6.4** (`test_coq_table_drift.py`, `test_guards_are_healthy.py`): cada
  resultado numerado en exactamente una fila, con conteos de teorías y líneas iguales al árbol.
- **Afirmaciones vigiladas** (`test_floor_and_reading_claims.py`,
  `test_paper_restated_facts.py`, `test_paper_numbers_match_artifacts.py`):
  - frases retractadas que no pueden volver;
  - números citados que deben coincidir con artefactos y con los `Qed` de cada archivo.
- **Forma** (`test_markdown_tables_are_wellformed.py`, `test_paper_typst_lint.py`,
  `test_build_pdf.py`, `test_build_web.py`): tablas bien formadas, PDF y HTML que construyen.
- **Siglas** (`test_acronyms_spelled_out.py`): toda sigla registrada y desplegada en su primer
  uso.
- **Pérdida de información** (`test_information_loss_audit.py`, y `analysis/loss_audit.py` por
  tanda): una afirmación que desaparece tiene que ser una retractación declarada, no un descuido.
- **Estilo:**
  - `STYLE_GUIDE.md` §VIII: sin historia de edición, fechas ni rutas internas en la prosa;
  - §IX-bis: el alcance se declara, el mérito no se juzga;
  - §XI: siglas;
  - §XVIII: dependencias en el sitio dependiente.

## 5. Decisiones a tomar antes de escribir

1. **¿Qué paper?** Opciones:
   - (a) un solo paper reescrito para un lector nuevo, con K resumido en el cuerpo y entero en
     el apéndice;
   - (b) dos documentos: el marco con la cadena de autómatas como hilo central (coherente con
     el título), y el juego lento como texto aparte;
   - (c) sólo el hilo de autómatas y operador de ruido, con las dos libertades como encuadre.
2. **¿Para quién?** Revista de matemática (prueba primero), de sistemas complejos, o
   divulgación técnica. Decide cuánto de §6.4 y del aparato epistémico queda en el texto y
   cuánto pasa a material suplementario.
3. **Idioma.** Hoy es castellano; si el destino es una revista, ¿se reescribe en inglés?
4. **El subtítulo.** Hoy dice «Un marco con resultados locales y condicionales, y su instancia
   exacta en reglas de autómatas celulares». ¿Se mantiene con el título nuevo?

## 6. Cómo trabajar la reescritura

- **Rama propia** (p. ej. `rewrite/reglas-de-automatas`), sin cambiar la rama de la sesión
  concurrente sin avisar: las dos sesiones comparten el directorio, y la otra ya revirtió
  `paper.md` una vez a mitad de edición.
- **Por tandas temáticas**, cada una con:
  - `analysis/loss_audit.py` contra la tanda anterior;
  - las guardas rápidas;
  - commit al cerrar.

  Es lo que hace barato deshacer una tanda.
- **Cambios estructurales al cuerpo, con confirmación del autor antes**, según la regla del
  proyecto.
- **Primeras tandas propuestas, de bajo riesgo:**
  1. condensar el párrafo de estado de §1.1 (629 palabras, unos quince términos técnicos antes
     de que §2 defina nada) a un resumen corto, con el detalle donde ya vive (K.13, N, §5);
  2. partir §6.1 ítem 3 (671 palabras) y la entrada «Delta» de §6.2 (509).

## Addendum (pasada de accesibilidad, mismo día)

Lo de arriba describe el texto antes de esta pasada. Cambió, y la reescritura parte de esto:

- La **convención de lectura** pasó al final de §1 («Cómo está repartido el texto», con las marcas
  ⊢/◐/∅); §6.3 quedó como «Orden de los apéndices».
- El **estatus de la estabilidad rápida** tiene un solo hogar en el cuerpo, §5; §1.1 lo dice en un
  párrafo llano y apunta ahí, y §4.5 carga las obstrucciones del juego lento sobre $F$.
- La **tabla de verificación** salió del cuerpo al **Apéndice O**; §6.4 lleva sólo los conteos.
- El Resumen, §1 y §7 nombran el **hilo de los autómatas** con su resultado (Proposición 21,
  Corolario 6); el título ya no promete algo que el cuerpo deja a los apéndices.
- Las **siglas propias** (EDO, EMA, LQ, AC, RR1/RR2…) se escriben con palabras siempre, no sólo al
  primer uso; los términos propios del marco tienen tabla en el Apéndice A.
