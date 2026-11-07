# Comité editorial, proyecto entero — 2026-11-06

**Cobertura.** Cinco lectores independientes, sin editar nada:

1. **La serie en orden:** los ocho volúmenes completos, 1 → 8, y la guía de lectura. Se recalcularon todos los números de los ejemplos.
2. **Serie → paper → Coq:** los ocho volúmenes y el Apéndice O completos. Unos 70 nombres de Coq buscados, 35 enunciados leídos.
3. **El cuerpo del paper:** completo y en orden, del Resumen a §7 (líneas 7–1646). Además, el diff sin commitear del día, hunk por hunk en el cuerpo; en los apéndices, por muestreo y con un script.
4. **Paper → fuentes:** guiones sobre las 68 filas del Apéndice O, `_CoqProject`, las dos tablas suplementarias y NUCLEO/MAPA. De las 161 notas de `sources/`, sólo las 20 más recientes.
5. **Comité y proceso:** las once casas de la skill `editorial-review`, la puerta de entrada (README, CITATION, guía) y todas las skills.

Los apéndices del paper **no** se releyeron en orden: vale el relevo del 2026-10-31
(`relevo-2026-10-31/`). Cada hallazgo de abajo dice si se verificó contra el archivo vivo.

## 1. Estante y veredicto, por casa

| Casa | Pieza | Veredicto | El cambio que más sube las chances |
|---|---|---|---|
| *Nature* / *PNAS* | volumen 6 + Proposición 24, en inglés | declina: los dos resultados de cubo se achican a identidades de familia exponencial | abrir con el syss de la Proposición 24 y el delta frente a Ramsauer et al. (2020) en el primer párrafo; probar *Phys. Rev. E* o TMLR |
| Springer, monografía | los ocho volúmenes como un libro | revisar | un prefacio de ~600 palabras y un mapa resultado → id del paper |
| O'Reilly | laboratorios + jsCoq | declina tal como está | un cuaderno ejecutable por volumen, con su ejemplo |
| Random House / Planeta | el ensayo conceptual | declina: no existe, y §XXIV prohíbe la voz que esta casa compra | un fallo del autor: ¿§XXIV obliga a una pieza de divulgación? |
| Santillana | volumen 1 como unidad de clase | revisar | cinco ejercicios graduados con respuesta |
| Siglo XXI, *Ciencia que ladra* | volúmenes 1, 2, 6 y 7 | revisar; **el mejor encaje comercial** | el mismo fallo sobre §XXIV, después una historia por capítulo |
| Serie de autor (Wolfram, Taleb) | la serie entera | revisar | prefacio que diga la visión una vez, y un cierre que vuelva a «libertad» |

**Lo que cambia para la decisión:** las tres casas de divulgación esperan una sola regla de voz,
y la serie técnica ya está madura para Springer.

## 2. Mesa del forastero y del rigor

- **Crédito previo, verificado:** el volumen 7 dice que «agrega» tres familias de reglas. El paper (líneas 7039–7042) atribuye dos de ellas a Weinberger y Shayevitz: la Proposición 3.4, y su resultado sobre funciones balanceadas o constantes.
- **Crédito previo, reportado:** el empoderamiento (Klyubin y Polani) falta en el volumen 1. La distinción frente a la energía libre de Friston falta en el volumen 5. Ramsauer et al. falta en el resumen y en §6.2 del paper, aunque el paper lo cita en K.13.
- **Registro de manifiesto, reportado:** §1, párrafo 4 («un lenguaje común para la vieja tensión agencia ↔ estructura»), y las viñetas de RSI y DPO de §6.2. Ningún resultado las respalda.
- **Dos núcleos, reportado:** NUCLEO y la skill `calibration-check` nombran como núcleo γ ↔ espectro (§4.4, ◐). El resumen vende tres resultados ⊢.
- **Axiomas, verificado:** §6.4 nombra sólo `ClassicalChoice`. Diez archivos WASM importan `Classical`, entre ellos `Bisimulation.v`, que respalda el Lema 1.
- **Lema 3, reportado:** es ⊢ con la misma axiomatización por la que la Definición 11 es ◐. El archivo nativo `CliffordGeneralMDerivation.v` es un esqueleto de 28 líneas que se cuenta entre las 46 teorías.

## 3. Arreglado en esta pasada (verificado, con guarda)

Todo esto era un defecto de las ediciones del mismo día o de las guardas propias:

- **Cinco fórmulas rotas por los renombres:** `\lec_G`, `\led_{\max}` (×2), `\led_{\text{tab}}`, `\etac_{qv}`. Guarda nueva: `test_every_latex_command_in_the_paper_exists`.
- **§6.1, ítem 2, ponía ⊢ sobre la pertenencia del instrumento a la clase.** Ahora dice qué es ⊢ y qué no.
- **Línea 324:** «el flujo de reglas nunca toca $W_v$» perdía la condición de la Observación 5. Arreglada; la guarda `obs5_decay` ahora atrapa «nunca toca».
- **Obstrucciones:** «tres … la cuarta» en §4.5, y «tres obstáculos» en §1.1. Ahora son cuatro en los dos. Guarda en `RETIRED`.
- **§2.3 llamaba garantía a la temperatura de fusión medida.** Arreglado, con guarda.
- **«el margen $\mathcal L=1-\gamma$»** en el resumen y en §1.1, y «definimos» en primera persona. Arreglado; la guarda de «margen» tenía un hueco.
- **Los renombres no habían llegado a las capas de abajo:** la tabla suplementaria, `TEST_SUMMARY.md` y NUCLEO usaban $\rho+\kappa$, $\delta_A$, $\rho_k$/$M_\rho$, $e^{LT}$, $\dot B$, $w_t$, $A=cW_q^\top$ y «*teacher*». `RETIRED_DOCS` ahora escanea las dos tablas.
- **Retracciones que no habían llegado a una tabla:** «Lema 1 (acotado ⇒ periódico)» en la tabla suplementaria, y Teorema 1 ⊢ en NUCLEO (el paper dice ◐). Guarda nueva: `test_nucleo_marks_never_claim_more_than_the_paper`.
- **El puntero «(mecanizada, Apéndice O)» de F.6.1 es correcto:** lo cubre la fila de la Proposición 1. Era un falso positivo del lector.

## 4. Lista de trabajo

**Prioridad alta: lo que un referí encuentra**

1. Volumen 3, líneas 73–75: «Lo recíproco falla: un punto donde un jugador mejora … y empeora … es estacionario» es falso tal como está escrito. Debe decir «un estacionario donde…». *Verificado; no necesita decisión.*
2. Volumen 7, §6: dar el crédito de dos de sus tres familias a Weinberger y Shayevitz, y acotar «agrega». *Verificado; no necesita decisión.*
3. §6.4 del paper: agregar `classic` a los axiomas, con un censo de `Print Assumptions` como guarda. *Verificado; toca `paper.md`, pide visto bueno.*
4. Observación 6 del paper: agregar «con al menos dos coordenadas de regla», como piden el Coq y el volumen 4. *Verificado (`(1 <= m)%nat` con índices desde 0); toca `paper.md`.*

**Prioridad media**

5. Paper, Proposición 25 reformulada en §5 y §6.1 sin sus hipótesis (copias lentas congeladas, $M$ invertible) ni su marca ◐. Proposición 24 falta en §6.1. El ítem 9 de §6.1 presenta el juego lento sólo por la vía de Borkar. *Reportado; toca `paper.md`.*
6. Volumen 1: llevar al Resumen las condiciones del Resultado 2 («en promedio», el sesgo de curvatura). Volumen 4: «acoplamiento» cambia de sentido; usar «efectos cruzados» y agregar el término a `TERMS`. *Reportado; no necesita decisión.*
7. Volumen 5 no es autocontenido: parte simétrica y antisimétrica, envolvente convexa, la tolerancia de su Resultado 4. *Reportado; no necesita decisión.*
8. El volumen 8 promete un volumen 9 que no existe, contra «ocho volúmenes» de la guía. *Decisión del autor: «en preparación», o eximir al último volumen de la guarda.*
9. Skills: `claude-science-connection` todavía manda `git add -A && git commit && git push`. Tres skills dan tres lugares distintos para los informes. La regla de edición de `paper.md` tiene tres redacciones y ningún hogar en CLAUDE.md. CLAUDE.md da dos versiones de la corrida autoritativa. *Reportado; no necesita decisión.*
10. NUCLEO §14 llama «no formalizable» la cota del Jacobiano *softmax*, que K.3 ya cierra. MAPA marca la disonancia ∅ aunque tiene filas ⊢. Dos notas de `sources/` citan «Definición 6» por el juego lento, que hoy es la Definición 7. *Reportado; no necesita decisión.*

**Prioridad baja**

11. Resumen y §1: el gancho es filosofía, y el primer hallazgo nuevo llega en el párrafo 4. Hay oraciones de 63–88 palabras, autocalificaciones (§IX-bis), «Presentamos», y §6.3 como mapa de lectura (§XVIII). *Toca `paper.md`.*
12. Identificadores distintos entre los volúmenes y el paper (Bresnahan, Lau, Theocharis, O'Donnell). Pimm (1984) y Scheffer et al. (2009) están en el volumen 2 y no en el paper. *Reportado.*
13. Puerta de entrada: «qué es nuevo» dice tres cosas distintas en el resumen, el README y CITATION. CITATION tiene la fecha 09-26. El README llama «el paper completo» a un PDF que no está versionado. *Reportado.*

**Decisiones del autor que siguen pendientes:** si la serie es la puerta principal, el prefacio,
el estante, el fallo sobre §XXIV para divulgación y un núcleo declarado único.

**Lo que cambia para el lector:** los cuatro primeros ítems son los que un referí encontraría
primero, y los cuatro se arreglan sin reestructurar nada.
