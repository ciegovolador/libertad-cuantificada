# Comité editorial, ronda 3 (2026-11-07)

Seis lectores independientes, cada uno en un agente aparte y sin editar nada. Cada uno recibió las
rondas 1 y 2, para revisar lo que sigue abierto en vez de volver a encontrar lo cerrado. El
coordinador verificó cada hallazgo contra los archivos antes de que entrara acá. Los que no
resistieron están en «Descartados».

## Cobertura

| Lector | Qué leyó y cómo |
|---|---|
| 1. La serie, en orden | los ocho volúmenes completos, del 1 al 8; la tesis del README; la estrategia §9; `TERMS`. Recalculó todos los ejemplos numéricos |
| 2. Alineación volumen → paper | las 63 filas de las ocho tablas «En el paper», cada una contra la frase del volumen, el enunciado del paper y su fila del Apéndice O. Recalculó los ejemplos de los volúmenes 3, 4, 5, 7 y 8 |
| 3. Árbitro del paper | el diff `cf78643..HEAD` del paper entero (340 cambios) y el cuerpo en orden (líneas 1–1661); las filas del Apéndice O de los resultados de hoy |
| 4. Paper → fuentes y Coq | de punta a punta: Lema 3, Definición 11, K.14, Teorema 1, Proposiciones 2, 16–18, 24 y 25, Observación 16 y Corolario 6. Además, dos guiones sobre todo el material: cada nombre de teorema de las 69 filas del Apéndice O y cada conteo de `Qed` de las tablas |
| 5. Editoriales y procesos | el skill editorial y las once casas de su tabla; CLAUDE.md contra AGENTS.md; los skills, CONTRIBUTING y STYLE_GUIDE contra las reglas vigentes |
| 6. Capas y ediciones | README, ERRATA, CITATION, `.zenodo.json`, las licencias, `test_layers.py`, `test_thesis.py`, `build_volumes_web.py`, `build_pdf_typst.py`; los volúmenes y los laboratorios por búsqueda |

**Verificado sin hallazgo:**
- **las marcas:** las 63 filas de los volúmenes coinciden con el Apéndice O;
- **los nombres de teoremas:** todos los del Apéndice O existen en el archivo que cita su fila;
- **la serie:** las transiciones entre volúmenes coinciden, ningún símbolo cambia de sentido entre volúmenes consecutivos, y no hay primera ni segunda persona;
- **lo de hoy en el paper:** no hay regresiones de LaTeX, y el paper no nombra la serie;
- **la ronda 2:** sus ítems de mayor riesgo están cerrados.

## El hallazgo central: la tesis no aterriza en la capa de abajo

Tres lectores (1, 5 y 6) llegaron por separado al mismo problema.

- **«Giro» tiene otro sentido en la serie.** En el volumen 3 (línea 12) las reglas «giran para
  siempre», y el volumen 4 (líneas 10–11) pregunta «qué produce ese giro». En la serie, el giro es
  que las trayectorias den vueltas. En la tesis es la parte antisimétrica, que según el §9 «no
  promete que las trayectorias den vueltas». El volumen 4 (línea 87) dice que la parte
  antisimétrica es la *causa* del giro, no el giro.
- **El paper lo agrava.** La Proposición 7(iii-bis), en la línea 4697, llama a $A\neq0$ una
  «etiqueta relativa a las unidades». Así, «la otra es un giro, que ningún paisaje produce» es falso
  sin fijar las unidades: si $bc>0$, esa parte es un paisaje en otras unidades.
- **Las palabras-imagen no están en ningún volumen.** «Paisaje», «pozo», «loma», «duda» y «vínculo»
  aparecen cero veces en los ocho. «Derivada» no aparece en los volúmenes 1, 2 y 4.
- **Dos «dos» en la puerta de entrada.** Las «dos partes» de la tesis (paisaje y giro) quedan seis
  líneas arriba de las «dos cosas» de «En tres frases» (las dos libertades), y nada dice que son
  particiones distintas.

**Por qué la guarda no lo vio:** «giro» no está en `TERMS`. Es la misma clase que «acoplamiento»
en la ronda anterior. La guarda cubre las palabras registradas, y no exige que cada palabra de la
tesis exista en algún volumen.

## Hallazgos verificados, por gravedad

### Alta

1. **La tesis: el «giro», las palabras sin lugar en la serie y los dos «dos»** (sección anterior).
   *Pide decisión del autor*: la tesis es su texto, y los volúmenes que la reciban también.
2. **Dos frases escritas hoy en el paper dicen más que el teorema** (lector 3). Son regresiones
   del coordinador.
   - `paper.md:3893` y `:5211` dicen que la acotación de los iterados lentos «ya no es hipótesis»,
     pero el teorema conserva tres condiciones: los iterados rápidos en la bola, que la cota quepa
     en el tubo, y que la trayectoria exista.
   - `:6026` y `:6034` apoyan el argumento del tubo en «la Lipschitz global restringida a $K$»,
     y la línea 5188 dice que la Lipschitz global está *refutada* en la mitad lenta. El argumento se
     salva con «localmente Lipschitz, y por eso Lipschitz sobre el tubo compacto», que es lo único
     que pide `ConstantStepTrackingVector.v`.
3. **El volumen 8 cita un resultado que no contiene su cota** (lector 2, abierto desde la ronda 2).
   - La fila «3, una cota para cada celda» cita la Proposición 1, que enuncia el límite $T\to0^+$
     con claves *one-hot* y no menciona rivales, ventaja ni $T\ln r\le h$.
   - La cota sólo vive en la prosa de F.6.1 (línea 2652) y en la fila de la Proposición 1 del
     Apéndice O.
   - `donde_refutarlo.py` lo aprueba, porque comprueba que el resultado citado tenga una marca, no
     qué dice.
   - El arreglo es un resultado numerado nuevo, ya mecanizado (`SoftmaxGatherMargin.v`). *Toca el
     paper.*
4. **Los PDF de los volúmenes no existen, y el PDF del sitio no es el de la edición** (lector 6).
   - `build_all.sh` nunca construye los PDF de los volúmenes, aunque `ERRATA.md` los promete con
     la etiqueta impresa.
   - El sitio publica el PDF del árbol actual, no el de la última edición etiquetada.

### Media

5. **El volumen 1 afirma una consistencia que el paper deja abierta** (lector 2). La línea 135
   dice: «repitiendo la medición, [dos ritmos] alcanzan para saber de qué lado del filo está».
   La Proposición 2 sólo da $\mathbb E[\hat\gamma]=\gamma(\xi)$, y el paper declara abiertas la
   varianza y la consistencia. Se arregla con un corolario de Chebyshev mecanizado en el paper, o
   bajando el volumen a «en promedio». *Pide decisión del autor.*
6. **Dos reformulaciones del paper que perdieron hipótesis** (lector 3).
   - La tabla de K.10 (línea 5208) extiende el «syss» de la Proposición 24 a la copia lenta y omite
     «$W_q$ invertible».
   - La fila de §5 (línea 1077) cita la Proposición 25 sin la reciprocidad, sin «$M$ invertible» y
     sin la ausencia de copias lentas.
   - §5 ya estaba corregido. Las correcciones no llegaron a las tablas de los apéndices: es la
     clase de `RESTATEMENTS`.
7. **El resumen dice más que la Proposición 24** (lector 3). La tercera viñeta presenta la
   log-partición como función de Lyapunov sin decir «con el lazo disipativo», y el «lo prueban» de
   Ramsauer et al. parece abarcar también el «syss». *Toca el resumen.*
8. **El crédito de «qué es nuevo»** (lector 3, abierto). Las dos primeras viñetas del resumen
   presentan construcciones estándar de O'Donnell (2014), a quien el paper cita sólo en L.4. La
   Observación 16, una de las tres novedades del resumen, no está en la tabla de §1.1. *Pide
   decisión del autor.*
9. **El crédito a Yang et al. (2024)** (lector 2). Los volúmenes 7 y 8 les atribuyen el umbral
   atado a la menor diferencia entre puntajes, y el paper no lo dice en la Proposición 16. Hay que
   verificarlo en arXiv:2412.09925.
10. **La tabla suplementaria marca ⊢ en filas que el Apéndice O marca ◐** (lector 4, abierto).
    - Son K.1 (línea 182, «⊢ … ∅ sólo el coeficiente cúbico»), K.3, K.13 y §4.4.
    - La guarda `test_detailed_table_never_claims_more_than_the_paper` no reconoce los sujetos
      «Apéndice K.n» ni «§n.n».
11. **28 filas ⊢/◐ del Apéndice O no nombran ningún archivo** (lector 4). Desde el paper no se
    llega al teorema, contra lo que dice §XXV. *Toca el paper.*
12. **Las capas se filtran por identificadores** (lectores 4 y 6).
    - `EmpujarUnaRegla.v` lleva el título del volumen 6 en el nombre del archivo, en la cabecera
      y en sus teoremas.
    - El techo de `test_layers.py` no ve `lema3_*`, `k14_*` ni «K.14».
    - `serie.html` y las ocho páginas de volumen no tienen capa registrada.
    - `coq/TEST_SUMMARY.md` y `coq/README.md` nombran el paper desde `coq/`.
    - *Pide decisión del autor*: si los nombres de teoremas cuentan, y el nombre nuevo del archivo.
13. **El README y los procesos, desactualizados por los cambios de ayer** (lectores 5 y 6).
    - El README dice que los laboratorios «todavía no tienen la suya asignada», marca «escrita» una
      capa de laboratorios introductorios que no existe, y llama a `coq/` «material de trabajo» de
      «dos capas».
    - El plan de volúmenes manda registrar teoremas en `THEOREM_TO_PAPER`, eliminado.
    - El skill editorial llama todavía «Dónde refutarlo» a la tabla y dice que nombra el teorema de
      Coq.
    - La estrategia §7 cita una guarda que no existe.
    - `deep-review-pass` reformula de forma más estrecha la regla de edición del paper.
14. **El volumen 6 no tiene laboratorio** (lector 6). `VOLUME_LABS` lo manda a `ac-lab`, que no
    tiene claves de cubo, ni empujón, ni mayoría. «El ejemplo, para correrlo» es falso, y el
    ejemplo es el de la tesis.
15. **Las ediciones, sin cerrar** (lector 6).
    - `.zenodo.json` declara sólo CC BY, sin MIT.
    - La línea de autor difiere: LICENSE dice «M.» y CITATION, «Proyecto libertad».
    - CITATION no tiene `doi` ni `repository-code`.
    - La regla de qué abre una edición no menciona los volúmenes.
    - La huella del PDF no dice «Edición N».
    - *Pide decisión del autor*: la línea de autor.
16. **Conteos escritos a mano** (lectores 5 y 6). «Ocho volúmenes», «66 resultados», las celdas del
    Apéndice E y los «diez» problemas del Apéndice N, en el README, la guía, CITATION, `.zenodo.json`
    y los skills. `counts.py` ya tiene `volumes` y `numbered_results`, y nadie los usa.

### Baja

17. **Volumen 5, el signo de la energía libre** (lectores 1 y 2). La línea 90 dice $F=\ln Z$, «la
    de la física … con el signo cambiado»; la línea 212 dice «la física, $-\ln Z$».
18. **Conteos de `Qed` desactualizados** en ocho filas de la tabla suplementaria. Verificados:
    `CoupledSmallGainInstance.v` tiene 15 y la tabla dice 8; `GoalFreedomMeetsContinuation.v`
    tiene 7 y la tabla dice 4. La guarda de conteos sólo revisa las cabeceras de los `.v`.
19. **La Proposición 2 en Coq pide más que el enunciado**: derivabilidad en todo ℝ, contra $C^1$ en
    $[v_1,v_2]$.
20. **La serie** (lector 1):
    - el volumen 4 tiene una oración de 68 palabras con la sintaxis rota;
    - en el volumen 1, «ese sesgo» no tiene antecedente;
    - la primera libertad tiene tres nombres;
    - en el volumen 5, $W_q$ «inyectiva» donde el paper pide invertible;
    - en el volumen 5 falta el crédito del lazo (Elhage et al., 2021);
    - hay cinco oraciones de más de 50 palabras.
21. **El paper** (lector 3):
    - una raya que abre antes de un punto y cierra dos oraciones después (línea 1214);
    - «Presentamos», en primera persona (línea 136);
    - «identidad» frente a «decisión de modelado» (líneas 203 y 216);
    - una referencia a §6.3, que es el orden de los apéndices (línea 950).
22. **`sources/algebra-clifford.md`** no registra el modelo general de hoy.

## Descartados en la verificación

- **«CLAUDE.md dice que los comentarios de Coq nombran un volumen por su título»** (lector 4).
  Falso: CLAUDE.md dice desde ayer que nada en `coq/` nombra un volumen, ni por número ni por título.
- **«§6.4 y una cabecera de Coq se contradicen sobre los axiomas»** (lector 4). No: la
  extensionalidad funcional viene con la construcción de $\mathbb R$ de `Coq.Reals`, y §6.4 dice
  «además de los axiomas que ya trae `Coq.Reals`». Lo comprobé con `Print Assumptions`.

## Lo que cada casa haría hoy (lector 5)

| Casa | Pieza | Veredicto | Lo que lo da vuelta |
|---|---|---|---|
| *Nature*/*PNAS*/*Science* | la Proposición 24, en inglés | declina; probar en TMLR o *Phys. Rev. E* | abrir con el «syss», no con la libertad |
| Springer | el paper | revisar | una edición etiquetada, con DOI |
| O'Reilly | los laboratorios y jsCoq | declina | un laboratorio introductorio por volumen |
| Random House / Planeta | la capa de divulgación | declina: no existe | escribirla |
| Santillana | el volumen 1 | revisar | ejercicios graduados con respuesta |
| Siglo XXI / Paenza | los volúmenes 1, 2, 6 y 7 | revisar; el mejor encaje comercial | la capa de divulgación, con una historia por capítulo |
| Manual de campo | el formato de cada volumen | **firma** | — |
| Serie de autor, Pearl, HoTT/Tao | la obra, las capas, las ediciones | revisar | la tesis con apoyo en las capas de abajo, y la etiqueta con DOI |

## Lista, en orden

1. **La tesis y el «giro».** Elegir el sentido. Puede ser el de la serie, que las trayectorias den
   vueltas, y entonces la tesis cambia de palabra. O puede ser el de la tesis, el giro de lo
   cercano, y entonces el volumen 4 y el paper reciben una oración que lo define y fija las
   unidades. Después, plantar cada palabra-imagen en el volumen que es su dueño, registrar «giro»
   en `TERMS`, y extender `test_thesis.py`: cada palabra de la tesis tiene que estar en algún
   volumen. *Decisión del autor.*
2. **Corregir las frases de hoy sobre K.14 y la acotación** (ítem 2). Son regresiones propias y no
   piden decisión.
3. **Un resultado numerado para la cota de cabeza de recolección**, y apuntar el volumen 8 a él.
   Que el generador compare el teorema que respalda la fila. *Toca el paper.*
4. **Las reformulaciones del paper** (ítems 6 y 7): extender `RESTATEMENTS` a las tablas de los
   apéndices. *El ítem 7 toca el resumen.*
5. **El volumen 1, la consistencia** (ítem 5). *Decisión del autor: el lado del arreglo.*
6. **Las guardas que dejaron pasar esto**:
   - la guarda de capas, que mire identificadores y nombres de archivo;
   - la tabla suplementaria, que reconozca los sujetos K.n y §;
   - los conteos de `Qed`, también en las tablas;
   - una fila del Apéndice O con marca, que nombre su archivo.
7. **El README, el plan, el skill y la estrategia**, al día con las capas (ítem 13).
8. **Los PDF y las ediciones** (ítems 4 y 15): los PDF de los volúmenes, el PDF de la edición en el
   sitio, la huella con la edición, `.zenodo.json` con las dos licencias. *Decisión del autor: la
   línea de autor.*
9. **El laboratorio del volumen 6** (ítem 14): un panel que corra la derivada de la regla sobre la
   mayoría, en la capa académica.
10. **El crédito** (ítems 8 y 9: O'Donnell, Yang). *Decisión del autor: cuánto pesa «nuevo».*
11. **Lo bajo** (ítems 16 a 22).
