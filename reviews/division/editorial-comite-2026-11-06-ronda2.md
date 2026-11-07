# Comité editorial, segunda ronda — 2026-11-06

**Cobertura.** Seis lectores independientes, con la skill `editorial-review` actualizada (mesas §5b,
§5c y §6c). Cada uno recibió el informe de la primera ronda (`editorial-comite-2026-11-06.md`).

1. **La serie en orden:** los ocho volúmenes y la guía de lectura, con todos los números recalculados.
2. **Alineación:** 71 filas de los volúmenes contra el paper, el Apéndice O y 62 enunciados de Coq.
3. **El cuerpo del paper:** completo y en orden, más el diff sin commitear.
4. **El paper contra las tablas, NUCLEO, MAPA y `sources/`.**
5. **El comité de casas y el proceso.**
6. **Capas y ediciones.**

Verificados por el coordinador: el homónimo `non_identifiability`, la licencia y las r contra m
rivales de F.6.1. El resto está **reportado**, todavía no verificado.

## Arreglado en esta ronda

- La guarda de nombres duplicados de Coq no enumeraba `Axiom`. `non_identifiability` es un teorema en `Pursuit.v` y un axioma en `ZeroKnowledgeProofSystem.v`. La guarda ahora cubre axiomas, parámetros y conjeturas, y el homónimo quedó reconocido después de verificar que ningún archivo importa los dos.
- La estrategia presentaba la licencia como abierta; el texto ya está bajo CC BY 4.0. Corregido.
- F.6.1 decía «r rivales» contra la «m» de su propia tabla, del Apéndice O y del Coq. Unificado en m.

## Las tablas «Dónde refutarlo»: lo que falta

La mesa de alineación armó las ocho tablas (71 filas). Ningún volumen afirma ⊢ algo que el Apéndice
O marque ◐. Lo que falta:

1. **Volúmenes 6, 7 y 8 afirman resultados que el paper no enuncia como numerados:**
   - el volumen 6 enuncia sus resultados 1, 2 y 4 para toda consulta real; el paper los tiene sólo dentro de la fila de la Observación 16 en el Apéndice O;
   - el volumen 7 afirma la órbita redondeada exacta en todos los pasos (`RoundedOrbitExact.v`), que no está en el paper ni en la tabla suplementaria;
   - el volumen 8 usa la cota de la cabeza de recolección, que en el paper es prosa de F.6.1.

   Arreglo: mecanizar hacia arriba, con resultados numerados nuevos en el paper. *Toca `paper.md`.*
2. **Siguen abiertos:** la Observación 6 sin $m\ge2$; el crédito del volumen 7 (el paper atribuye las tres familias a Weinberger y Shayevitz); la oración falsa del volumen 3; los axiomas de §6.4 (`classic`, que respalda el Lema 1); los identificadores distintos.
3. **Crédito que falta en el volumen 5:** Winston y Kolter (2020) y Bai, Kolter y Koltun (2019), que el paper cita; y la distinción frente a Friston.
4. **Enunciados simplificados en los volúmenes:**
   - volumen 1, Resultado 2, sin «en promedio» ni el sesgo de curvatura;
   - volumen 2, línea 18, sin el juego de dos;
   - volumen 3, lo local leído como global;
   - volumen 4, línea 182, sin G y H;
   - volumen 6, «para toda consulta» y la temperatura omitida;
   - volúmenes 7 y 8, una cota presentada como tasa.

## El cuerpo del paper (reportado)

- **Regresiones de las ediciones del día:**
  - la lista de §4.5 tiene tres ítems para «cuatro obstrucciones», y §6.2 todavía dice «tres»;
  - en §6.1 ítem 2, «la clase» perdió su definición;
  - la línea 657 identifica las dos rutas con la partición $S/C$, contra las líneas 642–650;
  - la nota del glosario de $T$ todavía dice que en K.14 $T$ es el horizonte;
  - la línea 308, «que su aprendizaje no toca», sin la condición de la Observación 5;
  - en el ítem 9, «Con él» ahora apunta a §5.
- **Crédito en el resumen, §1 y §7:** las «dos familias» decididas son de Weinberger y Shayevitz, y la energía de Lyapunov viene de Ramsauer et al. (2020), sin crédito ni delta.
- **Proposiciones 24, 25 y 21 reformuladas sin hipótesis:**
  - Proposición 24 sin $W_q$ invertible, con el «syss» extendido a la copia lenta;
  - Proposición 25 en §5 sin su ◐;
  - Proposición 21 sin «normalizados, con la consulta en una clave».

## Capas y ediciones

- Los volúmenes 5 y 8 no tienen laboratorio. Ningún laboratorio nombra un volumen, ningún volumen nombra un laboratorio, y la portada del sitio no menciona la serie.
- Ningún script de construcción procesa los volúmenes: no están en el sitio ni en ningún PDF.
- No hay número de edición, erratas, canal de impresión ni DOI de archivo. Conviven tres esquemas de versión, y la fecha y la línea de autor difieren entre CITATION, LICENSE y el paper.

## Tablas, NUCLEO y proceso (reportado)

- **Lema 3:** ⊢ sobre un álgebra axiomatizada, mientras la Definición 11 es ◐ por lo mismo. `CliffordGeneralMDerivation.v` es un esqueleto que cuenta entre las 46 teorías.
- **Sobre-anuncios de la tabla suplementaria frente al Apéndice O:** K.14, K.3, §4.4, K.1 y K.13. Ninguna guarda compara esas filas.
- **Huecos de las guardas:** «teacher» sin cursiva, «margen» para 1−γ en CITATION y MAPA, y `ρ+κ_A`. Restos en la tabla suplementaria y `TEST_SUMMARY`.
- **Proceso:** siguen abiertos todos los ítems de la ronda anterior. STYLE_GUIDE §VI y §VII contradicen la estrategia. La regla de voz §XXIV espera el fallo del autor.

## Lista de trabajo

1. Las cuatro discrepancias entre la serie y el paper, más los resultados sin numerar de los volúmenes 6, 7 y 8. *Lo que toca `paper.md` pide visto bueno.*
2. El generador de «Dónde refutarlo», con su guarda. *No necesita decisión.*
3. Los volúmenes en la construcción: una página y un PDF por volumen. *Publicar pide al autor.*
4. Barrer «teacher», «margen» y `ρ+κ_A`, y ampliar las guardas. *No necesita decisión.*
5. Las marcas de la tabla suplementaria contra el Apéndice O, con guarda. *No necesita decisión.*
6. Decisiones del autor: esquema de ediciones, voz de los volúmenes, licencia del código, si el paper nombra la serie.

## Arreglado después de la ronda (2026-11-06)

- Las seis regresiones del cuerpo: §4.5, §6.2, §6.1 «la clase», línea 657, la nota del glosario de $T$ y «Con él».
- Volumen 7, el crédito; volumen 3, la oración falsa; volumen 1, las condiciones del Resultado 2.
- «teacher» y «margen» en las capas de abajo, con las guardas ampliadas. `ρ+κ_A` quedó anotado en NUCLEO como nombre del archivo.
- La corrida autoritativa del día dio 2 fallos sobre 1195: el registro de duplicados (la corrida empezó antes de que la guarda enumerara axiomas) y `reviews/INDEX.md` sin regenerar. Los dos pasan ahora.

Sigue abierto lo que toca `paper.md` y pide visto bueno: Observación 6 con $m\ge2$, `classic` en §6.4, resultados numerados para los volúmenes 6 a 8, y el crédito y las hipótesis en el resumen. También siguen abiertos el generador de «Dónde refutarlo», la construcción de los volúmenes y las decisiones del autor.

