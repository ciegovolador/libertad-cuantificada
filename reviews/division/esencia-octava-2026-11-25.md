# La esencia, octava pasada: el origen entero contra hoy (2026-11-25)

El autor: «double down on the review of these two early versions and compare with current … we want to
see the essence of this work. lets cut the fat. reduce noise to signal. every word should earn his place».

## Cobertura

- **Leídos enteros, por seis lectores**: la sesión del 07-02, el primer borrador del 07-02 y la síntesis
  del 07-03. Ninguna pasada anterior había leído la síntesis entera.
- **Leídos enteros, en orden, por tramos**: el paper de 1 a 6458 (todo salvo el Apéndice O, las
  referencias y el material suplementario) y los nueve volúmenes. Las notas por tramo están en
  `esencia-octava-2026-11-25/`, con el brief en su `README.md`.
- **Medido por script**: las raíces, el peso por clase y el ruido (`analysis/essence_check.py`). También
  las 51 ideas de `ORIGIN_IDEAS`, con cada coincidencia leída en su contexto.
- **Verificado contra el texto**: los errores marcados «(verificado)». Los demás llevan el número de su
  tramo y son hipótesis hasta aplicarlos.

## 1. El hallazgo

**La matemática ya demuestra frases del origen, y el texto dejó de decirlo donde están.** Cinco
lectores, cada uno en su tramo, encontraron el mismo mecanismo:

| Frase del origen | Dónde la demuestra el paper hoy | Lo que el texto dice ahí |
|---|---|---|
| «el arrastre de la meta en respuesta al esfuerzo es exactamente la curva de reacción» (07-02, §4) | Observación 25, en todo juego monótono | §3.1 abre al revés: «ejes independientes por no especificación» (00) |
| el entorno persigue su propia meta, «por eso la meta se mueve» (07-03, §3) | Proposición 25(i): los dos jugadores bajan una misma log-partición | nada; §3.1 no dice qué juega el otro (00) |
| el equilibrio es el cuasi-equilibrio estacionario de Lewin (sesión, §3.6) | Proposición 24(i): mínimo de la energía libre, global con la copia viva | no se lee como Lewin (03) |
| λ bajo = fluidez, disociación (sesión, §3.4) | el bloque *small-gain* de K: «aprender rápido o identidad floja, no las dos» | la frase vive al final del bloque, no al frente (02) |
| seguir jugando = mantener abiertas las conductas alcanzables (07-03, §4) | Observación 13 | su *Lectura* no nombra la raíz (04) |
| el juego adversarial, «dinámica grupal como GAN» (sesión, §3.3) | Proposición 25(v)–(vi), $c=-1$: el caso sin energía libre conjunta | no dice que es el adversario de la sesión (03) |
| la irreducibilidad de Wolfram es la no-introspección (07-03, §7, el clímax) | F.5 | el cuerpo no la nombra; en F.5 cierra una pared de 280 palabras (00, 01) |
| el patrón como persona, que sigue siendo él mismo | Resultado 3 del volumen 8 vale para un *glider* | los volúmenes 7–9 no lo dicen (05) |

Es el tercer mecanismo de estrategia §10, «el rigor movió las lecturas en vez de rotularlas», visto ahora
desde la prueba. La reparación no es texto nuevo: es **una frase rotulada como lectura junto al resultado
que ya la demuestra**. El ítem 31 del plan lo pedía el 11-12 y sigue propuesto.

**Lewin se apaga con la profundidad.** Por tramo, apariciones de «Lewin» / palabras: el cuerpo 15 / 15.546;
A–J 5 / 20.508; la primera mitad de K 5 / 18.766; la segunda 0 / 16.295; L–N 1 / 11.922. En cambio,
«Apéndice O» aparece 12, 14, 33, 31 y 8 veces en los mismos tramos. K habla más de dónde está probado que
de qué prueba.

## 2. Lo que el origen dice y hoy falta

Del 07-03, nunca registrado (00, H4):
- **el entorno como el inconsciente**, que también quiere y responde: ausente en todo el paper;
- **el entorno maximiza sus propias transiciones**, la razón de que la meta se mueva: ausente;
- ***insight* del lado de $S$, *tipping point* del lado de $C$** (Granovetter, percolación): ausente;
- **la irreducibilidad como respaldo independiente de «se mide»**: sólo en F.5.

De la sesión, **la guarda dice que están y no están** (00, H3; verificado). Tres patrones de
`ORIGIN_IDEAS` coinciden con otro texto:

| Idea | Lo que el patrón encuentra |
|---|---|
| S1 varias cabezas = sistemas de tensión coexistentes | las 96 cabezas de LifeGPT |
| S2 capas = diferenciación del espacio vital | «diferenciación automática» (K.6) |
| S3 máscaras aprendidas = barreras duras | el «enmascarado de tokens» de *life2vec* |

Es la clase de `three-findings-were-detector-artifacts`. Cada una se restituye en el paper o sale con su
razón en `ORIGIN_IDEAS_REMOVED`, y el patrón se ajusta a la frase del origen. Esa decisión es del autor.

**El cañón de *gliders* perdió su lectura en el cuerpo.** El 07-03 lo leía como juego infinito, que
posterga ⟨/s⟩. El cuerpo lo nombra una vez, para negarlo como imagen de explosión (511). La lectura
del 07-03 sigue en F.3 (1935).

**El ciclo de Lewin tiene dos tercios.** §4.6 da el recongelar (el juego lento se congela en el equilibrio
rápido) y dice que el mover «no está descrito» (906–911). Lo que falta es un teorema. Dentro del cono
disipativo el estado rápido converge geométricamente, así que la deriva de las reglas antes de congelarse
es finita y está acotada por el transitorio. Es el ítem 34, y es alcanzable con lo ya mecanizado.

## 3. Errores encontrados al leer

Ninguno es grasa: cada uno es falso o apunta mal.

| # | Dónde | Qué | Tramo |
|---|---|---|---|
| E1 | N.11, 6447 | «(Observación 16, Apéndice L)»: la Observación 16 está en K.13 (4532) | 04, verificado |
| E2 | C, 1551 contra 1555–1558 | una frase dice que $\mathrm{Cov}_w(V,C)$ se deriva sin sondeo; la siguiente, que sin perturbar la sensibilidad no se revela | 01, verificado |
| E3 | L.4, 6068 | «Falla ya en $n=5$ … porque *Majority* es USP»: el «porque» no se sigue | 04 |
| E4 | L.4, 6025 | «las 32 balanceadas-no-lineales restantes»: las 32 son las que sobreviven, el Corolario 6 explica las 24 que fallan | 04 |
| E5 | L.4, 6016 | el sándwich de Kantorovich «tras la Proposición 16» sigue a la 17 | 04 |
| E6 | Proposición 17(ii), 5771 | «queda abierta la extensión a trayectorias completas», que la Proposición 18 hace a continuación | 04 |
| E7 | Apéndice M, 6075 | llama «conjeturas» a identificaciones que M.3 niega y la Observación 15 refuta | 04 |
| E8 | Apéndice A, 1300 | la fila de $\kappa$ dice «propuesta, no demostrada»; la Definición 11 y las Proposiciones 19–20 son ⊢ | 04 |
| E9 | Proposición 15, 5679 | «acota la métrica de Kantorovich» sin la constante $d_{\max}\sqrt{m-1}$ | 04 |
| E10 | F.6.1 | dos rangos distintos para las mejores cabezas de LifeGPT | 01 |
| E11 | Apéndice B | tiene una sola subsección, B.4 | 01 |
| E12 | volúmenes 2 y 7 | «el patrón, la persona» contra «la celda es la persona» | 05 |

E1–E2 están verificados aquí. E3–E12 se verifican al aplicarlos, uno por uno.

## 4. La grasa, medida

| Tramo | Hoy | Después | Corte | Notas |
|---|---|---|---|---|
| cuerpo | 15.529 | unas 13.200 | −2.300 | `00-cuerpo.md` |
| A–J | 20.119 | 18.696 | −1.423 | `01-apendices-A-J.md` |
| K, primera mitad | 18.678 | 16.179 | −1.771 netas (728 se mudan) | `02-K-primera.md` |
| K, segunda mitad | 16.171 | 14.685 | −1.486 | `03-K-segunda.md` |
| L, M, N | 11.248 | 9.896 | −1.352 | `04-L-M-N.md` |
| **paper** | unas 97.100 | unas 88.800 | **unas −8.300, el 8,6 %** | cota superior: dos lectores pueden cortar la misma afirmación |
| serie | 18.515 | unas 16.950 | −1.560 | `05-serie.md` |

Las clases de grasa, en orden de peso:
1. **Repetición de un enunciado con sus hipótesis**: en §5, en las entradas de K y en M. El caso mayor son
   las tablas de apuestas de §5, unas 1.876 palabras que restatean K.13 (ítem 49, a medias).
2. **Anuncios y calificaciones**: «Ancla intuitiva. Esta sección hace preciso…», «Tres, y los tres
   importan», «Dicho en una línea», «es la discrepancia que el marco existe para hacer medible».
3. **Avisos de alcance repetidos**: 650 palabras antes de la Definición 7 (02); M dice cinco veces que
   no identifica nada (04).
4. **Literatura de nombre**: los cinco precedentes de §6.2 que dicen cada uno «no se afirma una
   identificación». Besicovitch aparece dos veces.
5. **Mediciones dentro de enunciados**: la Observación 25 y la Proposición 3(ii) cargan prueba o cifras
   que van después.

En la serie, el andamiaje mayor son los 53 rótulos «Lo que cambia para el lector», con 15 cierres que
repiten su párrafo. **El rótulo es un dispositivo deliberado**, no grasa sin dueño. STYLE_GUIDE §XXIII pide
cerrar «en lo que cambió para el lector», y dos skills lo nombran. Se cortan los 15 cierres que repiten;
quitar el rótulo es decisión del autor. El lector 05 decía que ninguna guarda lo pide, y era verdad sólo
de las guardas.

## 5. Qué hacer, por esencia devuelta por palabra cambiada

1. **La juntura a la puerta** (00, H1–H2). Unas 60 palabras. §3.1 abre con la frase del borrador, que la
   Observación 25 ya demuestra. El resumen cambia la ligadura del instrumento por la general,
   $\gamma(1-|\lambda|)\le\eta$. Paper, firma del autor.
2. **Una frase rotulada junto a cada resultado que ya demuestra una frase del origen** (§1 de esta
   síntesis, ocho filas). Unas 200 palabras en total, y Lewin vuelve a K, donde hoy tiene cero
   apariciones. Paper y volúmenes, firma del autor.
3. **El teorema del mover** (ítem 34). Completa el ciclo de Lewin donde §4.6 dice que falta. Coq primero,
   prosa después.
4. **Los doce errores** (§3). Correcciones, no cortes. Paper, firma del autor.
5. **La guarda de las ideas** (S1–S3, y E1, E2, E5 del 07-03 en `ORIGIN_IDEAS`). Sin ella la próxima
   pasada vuelve a no ver lo que el 07-03 decía.
6. **Los cortes por tramo** (§4), aplicados por el procedimiento de `esencia-lectura-2026-11-12/APLICAR.md`:
   cada propuesta es una hipótesis, se lee con sus vecinas, se busca el otro hogar, y se registra
   «aplicado / movido / rechazado / diferido». Un tramo del paper a la vez. Después de cada uno, todas las
   pruebas que leen el paper.
7. **§7 cierra en la libertad** (ítem 30). La línea del origen al final y el segundo hilo antes, en una
   frase.

Lo que cambia para el lector: la tesis del 07-02, que el arrastre del entorno *es* la curva de reacción,
deja de ser una analogía. Es un teorema, y hoy está tres secciones después de donde el lector lo necesita.

## Aplicado (2026-11-25, con la firma del autor: «fix them all from root cause»)

- **La juntura**: §3.1 abre con ella y el resumen cita la ligadura general. El ciclo de Lewin tiene su
  tercio que faltaba: la Observación 26 (`LewinCycleMoveIsFinite.v`).
- **Las lecturas**: cada una, rotulada, junto al resultado que la demuestra. Registro por tramo en
  `esencia-octava-2026-11-25/APLICADO-*.md`.
- **Los doce errores**: corregidos, cada uno verificado contra el texto antes de editarlo.
- **Las palabras**: el paper pasa de unas 97.100 a unas 92.300, y la serie de 18.515 a 17.615. Cada
  fórmula y cada número de la copia previa sigue en el paper, o su salida está registrada.
- **Las causas**, con su guarda. La guarda de punteros leía una sola de las dos formas de cita, y ahora
  lee las dos; validada sobre la copia previa, encuentra E1 y nada más. Los patrones de ideas que
  coincidían con otro texto tienen su frase y sus señuelos (`ORIGIN_IDEAS_DECOYS`). La lección está en
  `essence-finder` §3f.
