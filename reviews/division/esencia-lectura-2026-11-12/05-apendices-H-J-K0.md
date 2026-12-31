# Tramo 05 — Apéndices H, I, J y la entrada del K (líneas 2641–3297)

**Cobertura.** Leí enteras, en orden y con Read, las líneas 2641–3297 de `manuscript/paper.md`.
Leí entero el origen (`git show af11d5a:manuscript/paper.md`) y el resumen y §1 (líneas 1–128).
Para las repeticiones leí además §4.6 (939–988), la apertura de §4.5 (878–900), §6.2 (1300–1330),
N.9 (7325–7332), la línea 4582 y el material suplementario (7760–7770). Las citas a H, I y J
fuera del tramo salen de grep. Palabras contadas con Python (`split()` sobre las líneas).

Peso del tramo: 7.955 palabras. H 1.816, I 1.947, J 2.603, entrada del K 1.572.

## 1. Señal

- **identidad-cultura (raíz 5), su único instrumento.** 2995–3001: $R_0$ es «la identidad
  transmitida sobre la norma». 3016: las tres fases «socialización, equilibrio, liderazgo». Es la
  socialización/liderazgo del origen, ahora medida. No se corta.
- **respuesta + medir (raíces 2 y 3).** 3035–3047, «La libertad-de-meta sola es degenerada»:
  $\mathcal L=1$ en un campo muerto y en uno dominado, y sólo $R_0$ los separa. Es el párrafo más
  fuerte del tramo para la tesis: dice por qué hacen falta las dos libertades. Merece subir.
- **medir (raíz 3).** 3021–3029: el estimador de dos niveles recupera $\hat\gamma=0.5491$ contra
  $0.5497$. Es el test operativo del origen («se acelera y se lee la respuesta»), ejecutado.
- **medir, honestidad del instrumento.** 3127–3128: «Un acuerdo citado dentro de un presupuesto
  $10^2$ veces mayor no es evidencia». Y 3167–3173, el alcance: la forma cerrada es exacta porque
  el instrumento la construye; la coincidencia con el espectro no.
- **lewin (raíz 1).** 3212–3227: el juego lento es «la misma locomoción de Lewin (§2.1), un piso
  más arriba»; camina «por el espacio de las formas». Buena imagen, pero repetida (ver §4).
- **respuesta (raíz 2), a nivel de reglas.** 3238–3243: dos jugadores impecables por separado
  cuyo juego acoplado escapa; «lo que decide el destino es el acoplamiento». Es la raíz 2 dicha en el
  segundo hilo.
- **Reina Roja, la imagen del origen.** 2817–2826 (glosario): «correr todo lo posible sólo para
  quedarse en el mismo lugar». La imagen vive aquí y en §3.1.
- **medir, predicción falsable.** 2711–2717 (H.4): el período del ciclo lento se achica como
  $(1-\rho^2)^{1/2}$. §4.4 (1070) la cita como experimento.

## 2. Texto sobre el texto

| Línea | Palabras | Qué dice | ¿Único hogar? |
|---|---|---|---|
| 2643–2649 | 101 | qué es H, en qué difiere de M y de §6.2 | no |
| 2803–2807 | 69 | qué es el glosario y qué no | no |
| 2814–2815 | ~35 | «el objeto formal ya está definido en el cuerpo; lo que se asume…» | no |
| 3188–3195 | 124 | índice de K entre paréntesis | no |
| 3197–3199 | 44 | nota de orden de lectura | no (lo dice §4.5) |
| 3208–3210 | ~30 | «el primer problema que quedaba abierto» | no |
| 3224–3227 | ~45 | «no es algo que este paper pruebe en general» | sí, la restricción de alcance: dejar 15 |
| 3245–3251 | 106 | «Este apéndice prueba lo que hoy es demostrable, y sólo eso» + inventario | no (duplica 3188) |
| 3253 | 112 | aviso notacional que remite a Apéndice A | no (A es el diccionario) |
| 3182–3183 | ~25 | «Navegable interactivamente… código y datos… Material suplementario» | no (7767) |

Total aproximado: 690 palabras cuyo sujeto es el texto.

## 3. Punteros que no ganan su lugar

- 2657 (H.1): una sola frase con siete punteros (Def. 9, Prop. 7(iii-bis), Prop. 12, Lema 3,
  Apéndice L, Prop. 9, 9(ii)). Es la frase más larga del tramo.
- 2789–2796 (H.8): seis punteros en 116 palabras (H.6, Obs. 4 y 5, H.7, H.5).
- 3255–3269 (alcance del Teorema 1): Hecho 5, K.14, K.10, Prop. 24, Obs. 7, 8, 9, K.13. Ocho.
- 3271–3295 (dirección neutra): K.4, Apéndice O tres veces, K.1 dos veces, K.6 dos veces, Prop.
  23(iii).
- Glosario: cada entrada cierra en «Usado en…». Suman 103 palabras. Son útiles como índice; no se
  proponen cortar, salvo las de entradas que salen.
- 3120: nombra `test_blind_reading_misses_the_spectrum`, un nombre de archivo de prueba en la prosa
  (STYLE_GUIDE §VIII).

## 4. Repetición

- **$R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$, logística $\dot u=g\lambda u(1-u)-\mu u$,
  transcrítica, multiplicadores espejo en $1$** (hip.: $g=\|b^P\|$, paso $\eta$). En §4.6
  (946–955), en la Observación 21 (962–970) y en J (2993–3006). Tres veces.
- **«Razón análoga al eslogan $S/C$, no la misma cantidad».** 950 y 3002, casi textual.
- **El desplazamiento del cruce gasta $2\times10^{-4}$ del presupuesto $O(\eta\mu)$.** 958–961
  y 3133–3137.
- **$\gamma$ no se mide en los barridos porque no varían $v$; se mide aparte con la Prop. 2.**
  3021–3029, 3177–3179 y §4.6 984–986. Tres veces.
- **Los «regímenes» de J son rangos de un punto fijo, no transiciones del juego lento.**
  3016–3019 y 3031–3033, dentro de J.
- **Cada lectura declara su unidad (adimensional, 1/tiempo, multiplicador).** 3011–3015 y
  3179–3182, dentro de J. También en la Obs. 21 (968).
- **El juego lento es la locomoción de Lewin un piso arriba.** §4.5 881–883 y K 3212–3213.
- **Dirección neutra: a $d\ge2$ ningún estacionario no trivial es hiperbólico; lo quita
  parametrizar por $\overline W$** (hip.: campo sin regularizar). §4.5 930–936 y K 3271–3295.
- **SGA actúa sobre $S_J+A$ con la salvedad de unidades de Prop. 7(iii-bis); juego lento =
  dinámica adaptativa** (sin desarrollar). H.1–H.2 y N.9 (7328–7332).
- **Dirac-GAN = Prop. 9; Theocharis $m=2$ vs $m\ge3$.** §6.2 (1316, 1327) y glosario (2836,
  2862).
- **Consensus optimization sólo modifica $S_J$; SGA abierto.** H.1 (2664, 2669) y glosario
  (2874–2875).
- **El umbral de Prop. 9 es frágil: cualquier $\mathrm{tr}\,S_J\neq0$ lo vuelve espiral.** H.4
  (2707–2709) y K (4582).

## 5. Frases que no ganan su lugar

- 2657: 170 palabras en una frase, con un aparte de 60 sobre Prop. 7(iii-bis).
- 3014–3015: historia del proceso. «Las filas que la lectura de «tasa =1» clasificaba…». Es la
  memoria de una corrección, no un hecho del instrumento.
- 3104–3109: un aparte de ~90 palabras para declarar la fila del 55 %. El hecho cabe en 30.
- 3146–3165: el protocolo de elección del autovalor (273 palabras). Es metodología de laboratorio:
  importa, pero vive mejor en el protocolo del material suplementario, con un resumen de dos frases.
- 3229–3231: «atribuida sin fundamento a Aristóteles». Una calificación que avisa que la cita no es
  cita. La cadena pensamiento → destino es andamio, y se dice así.
- 2753–2756 (H.6): Johari «es, por ahora, sólo una taxonomía» sin espacio medible. Si no es
  resultado ni herramienta, no gana lugar en el paper.
- 2721–2726 (H.5): «**es** esa misma complejidad leída como techo». Afirmación fuerte sin
  argumento propio, en un apéndice que se declara sin desarrollar.

## 6. Peso

| Parte | Palabras | Sirve a |
|---|---|---|
| J | 2.603 | la tesis (raíz 5, raíces 2–3): el único instrumento medido de identidad-cultura |
| H | 1.816 | el segundo hilo (juego lento, autómatas); H.5 y H.8 a ninguno de forma clara |
| I | 1.947 | ninguno: es aparato de lectura; las cinco últimas entradas ni son «externas» |
| K, entrada | 1.572 | el segundo hilo; ~700 son índice, avisos y repetición de §4.5 |

Juicio sobre H, entrada por entrada (citas desde fuera del tramo entre paréntesis):

- **H.1** (N.9). Gana lugar sólo su argumento propio: *consensus optimization* mueve el umbral
  en el filo de la Prop. 9. Eso es un resultado pequeño y demostrado. Va mejor junto a la Prop.
  12 (Apéndice L) que en un catálogo de «propuestas».
- **H.2** (N.9). Sin lema propio. Paralelismo de nombre: su sitio es la lista de §6.2.
- **H.3** (sin cita fuera). Paralelismo más una lectura de la Prop. 10. Va a `sources/`.
- **H.4** (§4.4 1070; K 4582). Gana lugar la ley de escala falsable. Lotka–Volterra es glosa.
- **H.5** (§3, 608). Sin argumento. Ya existe `sources/complejidad-combinatoria.md`.
- **H.6** (glosario 2923). Lema demostrado, pero sobre autómatas 1D y sin uso posterior en el
  cuerpo. Johari va a `sources/apendice-h-detalles-2026-08-31.md`, que ya lo desarrolla.
- **H.7** (K.13, 5516). Lema demostrado y usado: se queda.
- **H.8** (260, 1833, 1840, 2207). Es la entrada más citada; se queda, con menos punteros.

## 7. Lo que falta

- **La rigidez del origen se perdió en el instrumento.** El origen: $\lambda$ «rigidez de la
  persona… su identidad», $\mu$ «rigidez del entorno… norma o cultura». J usa
  $\lambda_{\mathrm{cult}}$ como **ganancia de transmisión** y avisa (§4.6) que no son las
  rigideces $\lambda',\mu'$. La raíz se mide con otra cosa que la que nombraba. Falta una frase
  que diga cómo se relaciona la ganancia con la rigidez, o que el instrumento no mide rigidez.
- **La frase humana del origen no está en J.** «Cuando la norma es más rígida que la persona, el
  individuo se pliega». J etiqueta las fases pero no dice qué es socializarse en palabras.
- **Descongelar → mover → recongelar** está en §4.6 (972–979), no en J. Bien así; J no lo repite.
- **Raíz 4, seguir-jugando.** La entrada del K llama a las reglas que «exploran para siempre» el
  juego infinito (4581), pero la apertura del K, que es donde el juego lento se presenta, no dice
  que el fin de reescribir reglas es seguir jugando. Una frase en 3203–3207 lo haría.
- **patron-persona.** El glider no aparece en la entrada del K, aunque §4.5 usa Conway como ancla.

## 8. Propuestas de corte

| # | Líneas | Hoy → después | A dónde va lo que sale |
|---|---|---|---|
| 1 | 2643–2649 | 101 → 30 | se corta |
| 2 | 2652–2671 (H.1) | 337 → 200 | aparte de 7(iii-bis) se corta; SGA y GAN ya están en N.9; el argumento de *consensus* junto a la Prop. 12 |
| 3 | 2674–2685 (H.2) | 164 → 30 | una viñeta en §6.2; desarrollo a `sources/apendice-h-detalles-2026-08-31.md` |
| 4 | 2688–2698 (H.3) | 139 → 29 | ídem |
| 5 | 2701–2717 (H.4) | 207 → 97 | Lotka–Volterra a `sources/`; queda la ley de escala |
| 6 | 2720–2731 (H.5) | 144 → 0 | `sources/complejidad-combinatoria.md`; 608 enuncia el principio sin puntero |
| 7 | 2734–2760 (H.6) | 328 → 155 | Johari y advertencia previa a `sources/apendice-h-detalles-2026-08-31.md` |
| 8 | 2763–2786 (H.7) | 237 → 217 | «Falta para ser resultado» se condensa |
| 9 | 2803–2807 + 2814–2815 | 104 → 25 | se corta |
| 10 | 2957–2979 (cinco términos internos) | 224 → 40 | a Apéndice A las dos que no tiene (balanceada, *one-hot*); las otras ya están |
| 11 | Lotka, ESS/*branching*, *opponent shaping* | 267 → 40 | salen con H.2–H.4; queda una línea de *consensus*/SGA |
| 12 | 3014–3015 | 25 → 0 | historia del proceso, se corta |
| 13 | 3031–3033 | 35 → 0 | repite 3016–3019 |
| 14 | 3104–3109 + 3119–3121 | 135 → 50 | aparte de la fila 55 % condensado; nombre de prueba fuera |
| 15 | 3123–3144 | 313 → 233 | se condensa |
| 16 | 3146–3165 | 273 → 63 | protocolo al material suplementario (7767) |
| 17 | 3167–3183 | 226 → 111 | repetición de $\gamma$ y de la unidad, punteros |
| 18 | 3188–3199 + 3245–3251 | 274 → 60 | un solo párrafo de inventario |
| 19 | 3203–3210 | 108 → 53 | se condensa; sumar la frase de seguir-jugando |
| 20 | 3212–3227 | 234 → 164 | queda el recorrido de segundo orden; sale lo que repite §4.5 |
| 21 | 3229–3243 | 190 → 90 | queda el resultado (destino decidido por el acoplamiento) |
| 22 | 3253 | 112 → 25 | a Apéndice A |
| 23 | 3255–3269 | 255 → 100 | el estado de las hipótesis ya vive en K.10 y K.13 |
| 24 | 3271–3295 | 383 → 183 | la instancia escalar y la regla nula a K.6, donde está la Prop. 23 |

Suma de lo que sale: 2.820 palabras de 7.955 (35 %), sumadas por script sobre esta tabla. Ninguna afirmación queda sin hogar:
H.2, H.3, H.5 y Johari tienen ya archivo en `sources/`, y la dirección neutra tiene su
resultado en K.6. El único movimiento que pide escribir es el 2 (*consensus* junto a la Prop.
12) y el 24 (comprobar que K.6 ya lleva la instancia escalar antes de cortarla aquí).

## Aplicado (2026-11-13)

Copia previa: `paper-before-05.md` en el scratchpad de la sesión. Palabras por apéndice (Python,
`split()`): H 1.821 → 1.748, I 1.951 → 1.653, J 2.606 → 2.191, entrada del K 1.576 → 1.353; el tramo
pierde 1.009 y el Apéndice A gana dos filas (≈45), neto −964 en el paper. Guardas de APLICAR.md más
`test_lab_paper_refs.py` y `test_paper_numbers_match_artifacts.py`: 159 verdes. Auditoría de
pérdida: 37 trozos, todos reformulados, duplicados o redundantes con destino; ninguna pérdida real.

| propuesta | decisión | razón | palabras |
|---|---|---|---|
| 1 entrada de H | aplicar | texto sobre el texto; queda qué es H y que los paralelismos viven en §6.2 | −61 |
| 2 H.1 | aplicar en parte | sale el paréntesis de punteros (Lema 3, Apéndice L, $\mathfrak{so}(m)$); queda la salvedad de 7(iii-bis): es alcance, no está en otro lugar con esa forma; el argumento de *consensus* queda en H.1 (mover junto a la Prop. 12 es editar fuera del tramo sin necesidad) | −12 |
| 3 H.2 | rechazar | sin desarrollo en `sources/`; trae dos objetos (convergencia/evolutiva, *branching*) que no viven en otro lado | 0 |
| 4 H.3 | rechazar | ídem; sin desarrollo en `sources/` | 0 |
| 5 H.4 | rechazar | §4.4 y K citan la ley de escala; Lotka–Volterra es la razón de la fragilidad, y el glosario la usa | 0 |
| 6 H.5 | rechazar | ancla citada por laboratorios, NUCLEO.md y MAPA_CONCEPTUAL.md | 0 |
| 7 H.6 | rechazar | ancla citada; Johari sostiene la cita Luft (guarda de referencias) | 0 |
| 8 H.7 | rechazar | lema usado en K.13; el «falta» es corto y es alcance | 0 |
| 9 entrada del glosario y glosa de Nash | aplicar | texto sobre el texto | −80 |
| 10 cinco términos internos | mover y cortar | partición, *gauge*, Clifford/bivector ya en Apéndice A; *one-hot* y balanceada pasan a filas nuevas del Apéndice A («Términos propios»); la afirmación balanceada-o-constante vive en la Proposición 21(iii) | −224 (+≈45 en A) |
| 11 Lotka, ESS, *opponent shaping* | rechazar | H.2–H.4 se quedan, y esas entradas los sirven | 0 |
| 12 «tasa = 1» clasificaba… | aplicar | historia de una corrección; el fallo ya lo da el argumento de unidades | −16 |
| 13 «regímenes» repetido | aplicar | repetía la advertencia del párrafo anterior | −29 |
| J: logística, $R_0$, transcrítica, espejo | aplicar | tercera copia de §4.6 y la Observación 21; J apunta a la Observación 21 y conserva la lectura, la medición y los acoplamientos que fallan | −80 |
| J: «La libertad-de-meta sola es degenerada» | aplicar | es la Observación 23 (§4.6), con su alcance; J deja una frase que apunta a ella | −161 |
| J: unidad, $a$, $m$ redefinidos | aplicar | ya definidos al apuntar a la Observación 21 | −2 |
| 14 fila del 55 % | aplicar | mismo hecho en menos palabras: fila, margen, residuo absoluto | −39 |
| 15 el cruce contra su presupuesto | rechazar | cada oración lleva un número guardado por `test_paper_numbers_match_artifacts.py` | 0 |
| 16 protocolo del autovalor | rechazar | guardado por la misma prueba (`CROSSING_TABLE`, `CROSSING_HANDOFF`); moverlo pide escribir fuera del tramo | 0 |
| 17 alcance de J | aplicar | salen la repetición de $\gamma$ medida aparte (tercera vez), la repetición del estatus de §4.6 y el puntero al laboratorio (el Material suplementario lo nombra) | −88 |
| 18 índice, nota de orden e inventario del K | aplicar | un solo párrafo; queda el inventario, «local y condicional», K.12/N y el orden de lectura | −106 y −36 |
| 19 apertura del K | aplicar | sale «primer problema que quedaba abierto»; queda la glosa humana (aprender a valorar distinto) | +13 |
| 20 Lewin un piso arriba | aplicar en parte | sale la frase que repite §4.5; queda el recorrido de segundo orden y la restricción de alcance | −27 |
| 21 cadena proverbial | aplicar en parte | sale la atribución calificada; la cadena y el resultado (destino decidido por el acoplamiento) quedan | −10 |
| 22 aviso notacional | aplicar | condensado; el diccionario es el Apéndice A | −57 |
| 23 alcance del Teorema 1 | diferir | reúne el estado de hipótesis; condensarlo arriesga perder calificadores (coherence-audit: las reformulaciones pierden hipótesis) | 0 |
| 24 dirección neutra | diferir | la instancia escalar (silla en $u^*$, $\kappa_0=\mu$ en el origen) no está entera en K.6; moverla pide escribir allí primero | 0 |
