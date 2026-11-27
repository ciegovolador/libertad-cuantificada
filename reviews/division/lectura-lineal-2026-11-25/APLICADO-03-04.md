# Aplicado: tramos 03 y 04 (paper.md, Apéndices A–I)

Aplicador de `03-apendices-A-D.md` y `04-apendices-F-I.md`, 2026-11-26. Cada hallazgo se buscó por su
texto y se verificó contra el pasaje, sus vecinos, el resultado citado y, donde había, el `.v` o el
artefacto: `TweediePosteriorIsAttention.v`, `OneStepContractionTiesTheFreedoms.v`,
`artifacts/ca_bridge_sweep.json`, `artifacts/ca_bridge_general_neighborhood.json`, la Proposición 9 y
la Observación 13. También se aplicaron los pendientes que `APLICADO-01-02.md` dirigía a estos apéndices.

**Cuenta**: 47 aplicados (1 de ellos ya cubierto por la sesión principal), 1 aplicado en parte,
0 rechazados, 1 diferido. El tramo pasó de 17 573 a 18 625 palabras; la mayor parte es la prueba nueva
de G.13 (unas 420) y las dos entradas de Lewin y Carse del glosario.

## Tramo 03 (A–E)

| Hallazgo | Decisión | Razón | Palabras (antes → después) |
|---|---|---|---|
| A1 «un símbolo, un significado» | aplicado | la frase la contradecía la línea siguiente. Ahora «un significado principal», y la lista declara $r$ (radio, tasa de cierre; con subíndice, otro objeto), $a_{\mathrm c},m_{\mathrm c}$, $h,\Psi$, $\alpha$ de K.3 y $\mathcal F$. Renombrados en su sitio: $M\to M_s$ en B.3, $\mu\to\tau$ en B.4, $u\to\Phi_s$ en B.4, el SVD sin letras, $N,\mu_i\to R,c_i$ en Tweedie, el logístico sin $r$. $M$ queda con un dueño y no entra en la lista | 75 → 190 |
| A2 $\gamma_{\max}$ sin fila | aplicado | fila nueva $\gamma_{\max},r_G$ con la nota «no es $\gamma=u'(v)$». La fila $m_G$ dice que acota la contracción de un paso, $c\ge1-\eta m_G$, y que el margen asintótico lo da el espectro (B.5) | 25 → 85 |
| A3 libertad-de-continuación con objeto y umbral cruzados | aplicado | Definición 5 en el vacío, Proposición 4 alrededor de una identidad formada | 17 → 45 |
| A4 Tweedie sin «igual norma» | aplicado | verificado en el `.v`: `tw_posterior_is_softmax` lleva el sesgo $-\lVert\mu_i\rVert^2/2$; `tw_equal_norms` lo cancela. Las dos frases citan los dos teoremas | 20 → 62 |
| A5 la tasa de la selección a escala lenta | aplicado | las claves se mueven con $W_k$; y «cambio de $S$» pasa a «de $b$» | 45 → 62 |
| A6 «el espectro no depende de la norma» | aplicado | depende de las unidades: $D_u\Gamma D_v^{-1}$ es semejante sólo con $D_u=D_v$ | 17 → 36 |
| A7 «el $J$ de la Prop. 4» | aplicado | la Proposición 4 sólo usa $D_xF$ | 9 → 14 |
| A8 colapso de umbrales y «por completo» sin $a=1$ | aplicado | B.3 cita la Proposición 3(iv) con $a=1$ y la Observación 22; E.4 vía C4 | +6 |
| A9 K.14 y el precio del origen sin hipótesis | aplicado | $C(t_f)$ y las tres hipótesis de K.14; el margen del origen sirve al Teorema 1 sólo con estabilidad rápida en el origen (K.6) | +34 |
| A10 la Proposición 1 no da el vecino más cercano | aplicado | lo da el límite duro del *softmax* (F.1) más el sesgo de A4 | 14 → 13 |
| A11 escape con $\Lambda>0$ | aplicado | $x\mapsto x+1$ escapa con $\Lambda=0$ | +2 |
| A12 ✓ del Corolario 1 en F2 | aplicado | F2 son autómatas; F6 ya cita la Proposición 3 | −10 |
| A13 lazo consulta–valor sin $W_q$ invertible | aplicado | la Proposición 24 lo pide | +4 |
| A14 $EP=PM$ | aplicado | $L_EQ_P=Q_PM_P$ | 0 |
| A15 «filas» que son columnas | aplicado | columna de física estadística y lecturas bayesianas de la de codificación predictiva | 28 → 36 |
| A16 «(b) disponible sin explotar» | aplicado | la Proposición 5 la usa con $n$ sondeos | 3 → 6 |
| C1 B.3 y B.5 contra la Observación 25 | aplicado en la sesión principal | la Observación 25 corregida ya separa el lazo de un paso del asintótico, con el contraejemplo. Aquí la fila $m_G$ remite a B.5 | — |
| C2 complejidad-marginal «en entropía intermedia» | aplicado | $H(w)$ es nula en todo patrón de la Vida a $T=0$ (D); la escala de Langton no se traspasa | 40 → 38 |
| C3 $\mathfrak E>0$ en la banda central | aplicado | verificado contra la Observación 13: con la conducta determinista $\mathfrak E$ no tiene contenido. La segunda mitad (sospecha sobre el horizonte largo) no hace falta: la frase ya no afirma el valor | 13 → 33 |
| C4 $\gamma\ne0$ en las ocho filas | aplicado | §2.3: las dos libertades no pasan solas al autómata. También A8 en E.4 | 76 → 66 |
| C5 la muerte como estado absorbente | aplicado | el escape no es un estado; «vacío (un estado absorbente) y escape» | +4 |
| C6 «disolución por la norma» | aplicado | «tasa con que esa cultura se disuelve» | 0 |
| C7 «reglas factorizadas», dos familias | aplicado (por G1) | la frase se cortó | — |
| C8 duplicados leídos al revés | aplicado | la objeción se recupera cuando $V_i=b$ | +6 |
| G1 primer párrafo de E | aplicado | cuarta copia; hogares §1 (línea 86) y L.4 verificados con grep | −72 |
| G2 recuento que habla de la tabla | aplicado en parte | se corta «los dos recuentos miden cosas distintas…». La cuenta por marcas se queda: `test_e3_census_matches_tables` la compara con las tablas | 50 → 41 |
| G3 «la misma frontera a cuatro escalas», dos veces | aplicado | B.3 la enuncia con sus salvedades | −20 |
| F1 Lewin en el glosario | aplicado | la fila del lazo nombra el cuasi-equilibrio estacionario de Lewin (§4.1) | +16 |

## Tramo 04 (F–I)

| Hallazgo | Decisión | Razón | Palabras (antes → después) |
|---|---|---|---|
| A1 G sin prueba de la Observación 25 | aplicado | G.13 nueva prueba el enunciado corregido tal como está: la cota, el corchete y cuándo se alcanza, el lazo de un paso para todo $\eta$ por Cauchy–Schwarz sobre un modo lento, el asintótico con $A_Gw=0$ y el contraejemplo $\bigl(\begin{smallmatrix}1&3/2\\0&1\end{smallmatrix}\bigr)$ con el empujón $(0,1)$ de `cx_push`. No lleva la igualdad simétrica que el borrador del lector agregaba, porque el enunciado no la afirma. La entrada de G lista lo que prueba; las Observaciones 21–24 y 26 quedan como sólo mecánicas, y el Corolario 8 se prueba en su lugar. Ancla generada con `build_result_registry.py` | 26 → 470 |
| A2 «para ningún $T_0>0$», falso para la regla constante | aplicado | verificado a mano: igualar a $T_0$ obliga a $V_i=\tfrac1m\sum V_j$. La Proposición 1 (§2.3) lleva «si la regla no es constante»; G.11 prueba la cláusula y dice las trayectorias (pendiente 01-02) | +70 |
| A3 Dirac-GAN «coincide» | aplicado | $S_J=\tfrac{1+\alpha}{\Delta}\bigl(\begin{smallmatrix}-1&1\\1&1\end{smallmatrix}\bigr)\ne0$ en el umbral; antisimétrico pediría $\alpha\beta=-1$. Corregido en I y en §6.2 | 45 → 70 |
| A4 Kalman vacío para un jugador | aplicado | verificado: $D_pb$ tiene imagen en $\mathcal V$, así que todo autovector con $\lambda\ne1$ ya está ahí. $E_\lambda$ pasa a ser la proyección de un autoespacio de $D_xF$; $g\to k_{\mathrm{gen}}$. La sospecha sobre regiones móviles no se afirma | 55 → 85 |
| A5 barrido «a $T=T^\star$» | aplicado | el artefacto: el caso elemental se barre en una grilla y registra el redondeo exacto sólo por debajo de $T^\star$; la Vida, en $T^\star$ mismo, 0 de 512 | 50 → 75 |
| A6 cuatro descuidos en G.9 | aplicado | Schur triangular superior con $D_\varepsilon=\mathrm{diag}(\varepsilon^{-i})$; $T\to U$, margen $\nu=1-\rho$; $(1+1/(t+1))^t\le e$ en vez de Bernoulli; norma de máxima suma por filas | 115 → 105 |
| A7 G.5 sin la cota del sesgo | aplicado | | +30 |
| A8 G.7, qué derivada es cero | aplicado | la parcial con el estado congelado; el *weight decay* da $\dot W_v=-\mu W_v$ | 10 → 40 |
| A9 H.1, $bc=0$ y $b,c$ sin definir | aplicado | Proposición 7(iii-bis): irremovible con $bc<0$ o $bc=0$, $b\ne c$; $J$ escrita | 60 → 70 |
| A10 H.6, puntero y objetos 2D | aplicado | Proposiciones 17 y 18; «dos palabras de soporte de 5 y 4 celdas» | 0 |
| A11 corolario de F.1 sin máximo único | aplicado | «único»; el salto es la métrica $c$ de C y H.8, costo de sustitución de H.6 con $\phi=W_v$, no «exactamente la distancia de edición». La sospecha de los costos de borrado queda sin afirmar | +12 |
| A12 «exponencial en $T$» | aplicado | $2V_{\max}(m-1)e^{-g/T}$ en un paso | +5 |
| A13 copias $R=2$ | aplicado | con $W_q=I$; temperatura $T\sqrt n$, virtudes $\pm M_{ll}/\sqrt n$ | +12 |
| A14 «lineal», 8 o 16 | aplicado | F.4 dice que la Proposición 21(ii) llama lineales a las 16 | +18 |
| A15 glosario, cinco entradas | aplicado | Nash sin H.3; Poincaré–Bendixson para la ecuación lenta bajo estabilidad rápida; Oseledets con ergodicidad; Kripke sin H.6; clase I «homogéneo» | +10 |
| C1 tablero como entorno con $\gamma$ | aplicado | entrada de F y *glider* de F.3, como imagen sin margen | +15 |
| C2 «semi-conjugación» en H.7 | aplicado | «la Proposición 1 factoriza el autómata a través de la atención». La Proposición 16(iii), pendiente | 0 |
| C3 Reina Roja, la pendiente como nivel | aplicado | «empujar más cierra la brecha más lento, o la abre más rápido» | +4 |
| C4 símbolos con dos dueños | aplicado en parte | $n=96\to$ «96 cabezas», $T_m$ cortada, «triplas»→«palabras de $n$ bits», G.9 $T,\delta\to U,\nu$, G.12 $e_i\to\varepsilon_k$, G.4 $g\to\gamma_0$ (no $s$, que es la brecha). $\alpha$ de K.3 se declara en A en vez de renombrar en K. $c$ queda declarada en su sitio | — |
| G1 nota de verificación de G.12 | aplicado | | 60 → 30 |
| F1 Lewin y Carse en el glosario | aplicado | entradas nuevas al principio de I, con las citas de la bibliografía (Lewin 1936, Carse 1986). El ciclo de 1947 no se agrega sin su cita | +95 |

## Pendientes del registro 01-02

| Pendiente | Decisión |
|---|---|
| Apéndice A: los tres $r$, $a_{\mathrm c},m_{\mathrm c}$, $h,\Psi$ | aplicado (A1). El $r$ logístico se quitó del texto en vez de declararse |
| G.11: «las trayectorias coinciden en el límite» | aplicado: G.11 lo dice (el mapa límite es $F_{CA}$) y remite a las Proposiciones 17 y 18 para $T>0$. La frase de Milner sale de G.11; Park, Milner y Rutten conservan hogar en §6.2 |

## Fuera del tramo, tocado por arrastre

- §2.3, Proposición 1: «Si la regla no es constante» (A2). §6.2: el ítem del Dirac-GAN (A3).
- Apéndice O.1: «WebAssembly» se escribía sólo en la nota de G.12 que G1 cortó; ahora va en la frase
  siguiente al conteo de O.1, para que `test_acronyms_spelled_out` y la frase que lee
  `test_guards_are_healthy` sigan pasando.

## Diferido y pendiente

- **Proposición 16(iii)**, «semi-conjugación puntual» (5615): la misma corrección que H.7 (tramo 10).
- **Apéndice J**, línea ~2555: «con $a=g\lambda_{\mathrm{cult}}$, $m=\mu_{\mathrm{cult}}$» usa los
  nombres viejos de la Observación 21; pasan a $a_{\mathrm c},m_{\mathrm c}$ (tramo 05).
- **`analysis/` del barrido de F.6** (sesión principal): registrar el redondeo exacto en $T=T^\star$ para
  las reglas 110 y 30 (hoy `rounding_recovers_F_CA_exactly: null` ahí, aunque `max_dev` $0{,}365<1$).
- **`tests/test_essence.py`** (sesión principal): `APPENDIX_NOISE_CEILING["frases_largas_pct"]` puede
  bajar de 3,4 a lo medido al cierre (3,3 con los otros tramos en curso). El tramo A–I pasó de 14 a 12
  frases de más de 40 palabras.
- **Fila de la Observación 25 en el Apéndice O** (tramo 11): puede citar G.13 como su prueba en prosa.
- Diferido: la sospecha de 04-A11 (con borrado barato, la distancia de edición puede ser menor que la
  sustitución) no se verificó; el texto ya no afirma «exactamente».

## Pruebas

`/usr/bin/python3 -m pytest $(grep -lE "paper\.md|PAPER" tests/test_*.py) -q -p no:cacheprovider
--deselect …test_site_pdfs_are_built_from_the_current_source`, sin tubería: 350 pasan, 1 falla. La que
falla es la tabla rota de `manuscript/GUIA_DE_LECTURA.md` (línea 66), tramo 14. En el camino rompieron
y se arreglaron en el texto: el techo de frases largas de los apéndices (3,6 → 3,3, partiendo seis
frases nuevas), el ancla de G.13, la guarda `obs25_asymptotic` (la frase del lazo asintótico en G.13
nombra $A_Gw=0$), el censo de E.3 (la cuenta por marcas es dato de una prueba, no grasa), `\epsilon`
(no existe en el renderizador: `\varepsilon`), la sigla WASM y el techo de citas cruzadas entre
monografías (el puntero «Apéndice L.3» en H.6 sumaba una cita de lecturas a juego-lento; se quitó, las
Proposiciones 17 y 18 se ubican por número). Ningún techo se subió.
