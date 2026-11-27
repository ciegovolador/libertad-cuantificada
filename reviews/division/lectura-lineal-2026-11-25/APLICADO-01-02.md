# Aplicado: tramos 01 y 02 (paper.md, del Resumen al Apéndice A)

Aplicador de `01-puerta-y-meta.md` y `02-continuacion-y-cierre.md`, 2026-11-25/26. Cada hallazgo se
buscó por su texto, se verificó contra el pasaje, sus vecinos y el resultado citado, y se aplicó en
su causa. La Observación 25 y sus repeticiones las aplicó la sesión principal; aquí se revisó que
leyeran bien.

**Cuenta**: 36 aplicados (4 de ellos ya por la sesión principal), 1 rechazado, 0 diferidos dentro
del tramo; 6 pendientes para otros tramos o para la sesión principal.

## Tramo 01

| Hallazgo | Decisión | Razón | Palabras (antes → después) |
|---|---|---|---|
| A1 resumen, margen como multiplicador | aplicado en la sesión principal | ya decía «fuertemente monótono cuya rotación no toca el modo más lento». Se partió la frase y se cortó «si lo toca, puede pasarlo», que la condición ya delimita; la guarda `obs25_asymptotic` sigue viendo el alcance | 37 → 29 |
| A2 §3.1, $m_G$ y $G$ antes de definirse | aplicado (completa lo de la sesión principal) | nombra el campo $G$ y la constante $m_G>0$; el «**es** la curva de reacción» cae (02-C1): la frase dice la cota, no una identidad | 34 → 39 |
| A3 §1, Corolario 6 sin hipótesis | aplicado | verificado en L.4: con $g$ constante sobrevive, y $s_1\cdot\mathrm{Maj}_3$ tiene $g$ balanceada | 14 → 22 |
| A4 §1, «criterio exacto» | aplicado | el Teorema 1 es local y condicional a la estabilidad rápida; la marca es ◐ | 17 → 22 |
| A5 §2.3, «sólo si» que F.6.1 no prueba | aplicado | F.6.1 dice que la cabeza con claves de posición y estado, en capa posterior, queda fuera de las tres obstrucciones. Las dos imposibilidades pasan al párrafo de LifeGPT y se cortan del «Alcance» | 30+56 → 31+19 |
| A6 pendiente leída como nivel | aplicado | ancla de §3: «si menos, empujar más acerca»; fila Zenón: «si además $v>u(v)$» | +4 |
| A7 §3.1, Corolario 1 sin $a=1$ | aplicado | la Proposición 3(ii) decide por $\lvert ac\rvert$ | +8 |
| A8 §3.1, «su tasa» | aplicado | §4.4: autovalor es la tasa de la brecha, no $\gamma$ | +5 |
| A9 Proposición 1, semi-conjugación y bisimulación | aplicado | es una factorización en el límite; Park, Milner y Rutten conservan hogar en §6.2 («Bisimulación») | 23 → 15 |
| A10 §2, puntero a Observación 1 | aplicado (por G1) | la Observación 1 no dice que toda función cumpla a Lewin | — |
| A11 §2.1, $b=V_{i^\star}$ sin máximo único | aplicado | con empates el límite promedia | +4 |
| C1 eslogan llamado libertad | aplicado | el eslogan es la conducta; la libertad es la respuesta del entorno (raíz «respuesta») | 25 → 30 |
| C2 «norma» con dos objetos | aplicado | §1 dice «la tasa con que la norma la disuelve»; la frase que separa $\mu'$ de $R_0$ va en la Nota de §2.2, que ya separa $\lambda',\mu'$ de $\gamma$ (así no crea una pared) | +24 |
| C3 §3.2, SPRT contra Corolario 8 | aplicado | el Corolario 8 ya da la regla de tamaño fijo con zona de indiferencia $M\Delta v$ | 63 → 66 |
| C4 *glider* «en su filo» | aplicado | 22 de 22 perturbaciones lo deshacen: margen negativo, no filo. §1 «sin margen» y «todo empujón lo deshace»; §2.3 cierra con «Es una imagen, no una instancia de la Definición 5» | +8 |
| C5 §2.2, «de cada jugador» | aplicado | la Proposición 4 pide el Jacobiano del mapa completo | +4 |
| C6 prescripción, «hasta convergencia» | aplicado | la caja misma niega la garantía de convergencia; la lista entre paréntesis no restringe | 19 → 13 |
| C7 $r$ con tres dueños | **rechazado** | la letra propuesta, $\ell$, ya es dueña de $s=\ell^\top x$ en §4.4: el arreglo creaba otra colisión. Se probó y se revirtió. Dentro de la Proposición 1 $r$ es un ligado local; la declaración de los tres $r$ va al Apéndice A (pendiente) | — |
| G1 §2, dos elecciones repetidas | aplicado | hogar: Observación 1 y resumen | 52 → 30 |
| G2 §3.2, el autómata «da el mismo límite» | aplicado | no es el mismo límite; hogares F.5 y §7 (Culik y Yu) | −24 |
| G3 nota sobre la nota | aplicado | queda sólo lo que delimita | 38 → 20 |
| F1 «seguir jugando» en §1 | aplicado | raíz 4 en la puerta | +12 |
| F2 ciclo de Lewin en la puerta | aplicado | raíz Lewin; puntero a la Observación 26 | +17 |

## Tramo 02

| Hallazgo | Decisión | Razón | Palabras (antes → después) |
|---|---|---|---|
| A1 Observación 25 | aplicado en la sesión principal | revisada: separa la contracción de un paso (todo juego monótono) del margen asintótico ($A_Gw=0$), con el contraejemplo dentro. Se lee bien | — |
| A2 susceptibilidad conjunta contra pendiente de §3.2 | aplicado en la sesión principal | el párrafo de las 24 instancias ya separa $0{,}012/m_G$–$0{,}21/m_G$ de la cota | — |
| A3 §6.1 ítem 2 | aplicado | el ítem atribuía a la Proposición 8 y la Observación 14 la independencia de $\gamma$ y $\lvert\lambda\rvert$; separan otros pares. Reescrito sin la razón «orden/métrico», que vive en la fila de la Proposición 8 del Apéndice O | 99 → 82 |
| A4 §6.2, regla nula sin su condición | aplicado | K.6: con $c_Pc_E>0$ hay un autovalor $>1$; sólo con canales opuestos es rápido-estable | 17 → 18 |
| A5 Observación 26 y Proposición 24 | aplicado | la Proposición 24 da estabilidad global para un jugador con $W_q$ invertible y regiones admisibles, no una tasa uniforme | 22 → 42 |
| A6 §4.5, «criterio exacto» | aplicado | clase 01-A4 | +5 |
| A7 §5, retardo citado a la Proposición 7(i) | aplicado | K.13 separa el caso escalar (signo) del general (bloques simétricos); el margen $r_S+r_A<1$ está mecanizado en K.13 | +14 |
| A8 §6.1 ítem 6, sin $a=1$ | aplicado | clase 01-A7 | +2 |
| A9 §7, claves de cubo | aplicado | la Proposición 21 vale con claves en los vértices del cubo | +8 |
| A10 §4.4, $\gamma\in\{0,1\}$ | aplicado | es la Proposición 3(iv) con $a=1$; partido en dos frases | +7 |
| A11 símbolos con dos dueños | aplicado en parte | Observación 26: $g,f,c_f\to h,\Psi,c_\Psi$ ($g$ es $\lVert b^P\rVert$ cuarenta líneas antes); Observación 21: $a,m\to a_{\mathrm c},m_{\mathrm c}$. $S$, $v$ y $r$ en la Observación 25 ya los resolvió la sesión principal ($S_G$, $w$, $r_G$). $\rho$ de la Proposición 21 queda para la guarda `OWNED` | 0 |
| A12 (sospecha) $\gamma$ del instrumento sin unidad común | aplicado | verificado: $u^*$ es una fracción y $v=\lVert b^P\rVert$ una norma; las Observaciones 23 y 24 no usan $\gamma=1$. Para J, pendiente | +24 |
| C1 §5, «ninguna definición liga todavía» | aplicado | verdadero tras la Observación 25 corregida; cita la Observación 14 | 22 → 25 |
| C2 «Reina Roja», tres objetos | aplicado | §4.1 «escalada» sin Reina Roja; Van Valen y Dawkins y Krebs conservan hogar en §6.2 | −8 |
| C3 §4, *glider* «caras del mismo filo» | aplicado | clase 01-C4 | +4 |
| C4 §4, «la norma $\mu'$» | aplicado | clase 01-C2: «la rigidez del entorno, $\mu'$» | +3 |
| G1 las dos lecturas, siete veces | aplicado | cortadas las de §4 (ancla) y §4.3; hogar §4.1 y Proposición 4 | −52 |
| G2 columna «En $S/C$» repetida | aplicado | hogar: la celda de la tabla y la Observación 5 | −52 |
| G3 caja de estatus | aplicado | «Material suplementario» y la lista de lo que hay en J se cortan; queda «regenerable (Apéndice J)» | 55 → 39 |
| F1 §7 sin Lewin ni identidad-cultura | aplicado | raíces 1 y 5 en el cierre | +31 |

## Pendientes (fuera de este tramo)

- **Apéndice O, fila de la Observación 26**: dice `c_fd_k`; con el cambio de símbolo, $c_\Psi$ (tramo 11).
- **Apéndice A**: declarar los tres $r$ (radio del vecindario, tasa de cierre $r(v)$, $r_G$),
  $a_{\mathrm c},m_{\mathrm c}$, y $h,\Psi$ de la Observación 26. $\Psi$ ya nombra un potencial en
  K (línea ~4585) y $h$ el campo rápido de K.4; ninguno aparece cerca de la Observación 26 (tramo 03).
- **Apéndice M, líneas ~6283–6286**: la misma identificación «susceptibilidad = pendiente de la
  reacción de §3.2» que 02-A2 corrigió en el cuerpo (tramo 11).
- **Apéndice J**: si lee «libre» o «cautivo» con la $\gamma$ del instrumento contra $1$, es error
  (02-A12; tramo 05).
- **G.11**: confirmar que dice «las trayectorias coinciden en el límite», que es lo que la
  Proposición 1 ahora cita en vez de «bisimulación» (tramo 03).
- **Sesión principal**: nada de Coq nuevo hace falta para este tramo; el `.v` de la Observación 25 ya
  está.

## Pruebas

`/usr/bin/python3 -m pytest $(grep -lE "paper\.md|PAPER" tests/test_*.py) -q -p no:cacheprovider
--deselect …test_site_pdfs_are_built_from_the_current_source`, sin tubería: 346 pasan, 5 fallan, y
ninguna de las 5 lee este tramo. Son `README.md` (cita «Proposición 25»), la guía de lectura (tabla
rota en la línea 67, frase media 26,4) y los volúmenes (cadencia, `frase_media` de la serie 19,7
contra 19,6, piso de raíces de la serie): son los tramos 12–14. Las cuatro que este tramo rompió
o heredó de la sesión principal pasan: `test_the_prose_gets_no_noisier` (frase media 21,6 → 21,3,
frases largas 1,6 % → 1,4 %, resumen 416 → 398 palabras, punteros 11,4 → 11,2),
`test_self_description_only_shrinks` (6,8 %), `test_paper_body_cadence_does_not_get_worse`
(paredes 14, frases largas 0) y `test_first_body_mention_of_an_appendix_result_names_the_appendix`.
Ningún techo se subió.
