# Tramo 13: la serie, volúmenes 6 a 9

**Cobertura.** Leídos enteros y en orden, línea por línea: el origen (`git show af11d5a:manuscript/paper.md`),
las secciones 7 a 9 y «Lo que sigue» del volumen 5, y los volúmenes 6, 7, 8 y 9 completos. Palabras
contadas con Python (`split`), cuerpo sin las definiciones de referencias: volumen 6, 2.398; volumen 7,
2.027; volumen 8, 1.921; volumen 9, 1.950. Total del tramo, 8.296. Las raíces se buscaron además con
`grep -c` en los cuatro archivos. No se leyó el paper: las afirmaciones sobre él son las de los volúmenes.

## Hallazgo del tramo, antes de los volúmenes

La persona sale de la serie en una frase. El volumen 7, línea 61–62, renombra la conducta: «el
volumen 6 la llamó conducta, porque allí movía a una persona». Desde ahí, «persona» aparece una vez en
el volumen 7 (esa), cero en el 8 y una en el 9, en «Lo que sigue» (línea 199), al anunciar el volumen 10.

Tres volúmenes seguidos no dicen qué tienen que ver con la libertad. «Lewin», «patrón», «identidad»
(en sentido de raíz), «cultura» y «seguir jugando» suman cero en los cuatro archivos. El origen
(07-03) tenía la frase que falta: en un autómata, el tablero es el entorno y un patrón es la persona.

## Volumen 6, *La atención tiene energía libre*

### 1. Señal

- L26: «Volver al punto de asiento después de que algo empuja es seguir siendo uno mismo». Raíz
  seguir-jugando, con la glosa única del STYLE_GUIDE §XXIV.
- L29–30: el punto de asiento «no es la nada… conservarse y no desaparecer». Sostiene la misma raíz.
- L186–190: la tesis dicha en el lenguaje del volumen 2: vuelve «desde cualquier arranque y en
  cualquier entorno» si el lazo disipa. Es la frase que conecta el volumen con la tesis.
- L46–50: la atención como conducta de una persona. Es la forma de la raíz lewin, sin Lewin.
- L18–20 y L178–180: si el lazo expande en alguna dirección, hay un entorno donde la persona deja de
  volver. Es la raíz respuesta: lo decide el entorno, no la persona sola.

### 2. Texto sobre el texto

- L14, 13 palabras: «Cinco resultados lo sostienen, demostrados y verificados paso a paso en el paper».
  No es único hogar: la tabla de §10 lo dice.
- L31–32, 17 palabras: «La sección 2 define todo… se puede leer solo». No es único hogar de nada.
- L216–217, 33 palabras: «Lo que este volumen agrega…». Único hogar en el volumen de la afirmación de
  novedad; el paper la contrasta con la literatura (verificar antes de cortar).
- Los siete cierres «Lo que cambia para el lector» suman 164 palabras. Son obligatorios (STYLE_GUIDE
  §XXIII, «cierre de campo»); no se proponen cortes, sólo se anota su peso.

### 3. Punteros que no ganan su lugar

- L117–120, 50 palabras: compara el signo con el del volumen 5 («allá las reglas se movían en contra
  de $J$»). Para un lector sin matemática no informa; el volumen 5 no hace falta para seguir.
- L24–25: «la pregunta del volumen 2» gana su lugar: es el puente con la tesis.

### 4. Repetición

- El lazo se define tres veces: L13 (lo que lee, compuesto con lo que obtiene), L82–83 (en el ejemplo,
  el número $c$), L96–97 ($W_{qv}=W_qW_v$). Hipótesis: valores que leen la clave, $V_i=W_vC_i$.
- «Punto de asiento» se define en L11 y otra vez en L38.
- Energía libre = la de la física con el signo cambiado y sin $T$: L91–92 y L213–214.
- Recíproca: Resumen L19–20, Resultado 5 L178–180, y dos veces más en L182–184 y L186–190. Hipótesis:
  las cuatro de la sección 2 (persona sola, regiones quietas, $W_q$ invertible, claves que rodean el
  origen); en L182 «en tiempo continuo».
- El borde semidefinido sin decidir: L183–184 y L223–224.

### 5. Frases que no ganan su lugar

- L136–139, 71 palabras: el umbral propio $\eta<2$ con la fórmula $V_i=c\,W_q^\top C_i$. Una glosa
  técnica en un aparte; lo que el lector necesita es que el umbral garantiza y no marca el límite.
- L167–168, 39 palabras: cómo se lee la tolerancia del Resultado 4. Es detalle del paper.

### 6. Peso

Tesis: Resumen, «De dónde viene», §1, §7 (unas 700 palabras). Segundo hilo: §2–§6, la mecánica de la
energía libre. Ninguno: el aparte de L117–120 y el de L136–139. Es el único volumen del tramo que dice
en una frase cómo se conecta con la tesis (L26, L186–189).

### 7. Lo que falta

- Lewin. L50 dice «La serie modela así la conducta de una persona», 9 palabras. El origen dice que la
  atención sale de formalizar a Lewin: valencia = parecido entre consulta y clave, contemporaneidad =
  pesos que suman uno, locomoción = sumar la conducta al estado. Es el volumen donde esa frase cabe.
- La barrera. Una región cuyo peso se anula es la barrera del origen; el volumen no la nombra.

### 8. Propuestas de corte

| Línea | Hoy → después | A dónde va |
|---|---|---|
| L14 | 13 → 0 | la tabla de §10 |
| L31–32 | 17 → 0 | nada |
| L96–97 | 33 → 12 | «En general el lazo es $W_{qv}=W_qW_v$»; la glosa ya está en L82–83 |
| L117–120 | 50 → 20 | queda «mira sólo la parte simétrica»; sale el volumen 5 |
| L136–139 | 71 → 25 | «el umbral garantiza; con $\eta=3$ el estado salta y no llega»; $\eta<2$ queda en la tabla (Observación 11) |
| L167–168 | 39 → 0 | Observación 8 del paper |
| L182–184 | 52 → 0 | L186–190 dice lo mismo con la tesis; el borde queda en §9 |
| L213–214 | 29 → 17 | sale la repetición de L91; queda Friston |
| L216–217 | 33 → 0 | el paper (contrastar) |

Suma: 337 → 74, **263 palabras menos**. A cambio, +25 palabras por la frase de Lewin en L50.

## Volumen 7, *Empujar una regla*

### 1. Señal

- L34–36: «medir una libertad es empujar y observar la respuesta, porque mirar en reposo no alcanza».
  Raíz medir, casi con las palabras del origen. Es la frase que conecta el volumen con la tesis.
- L38–41: empujar con dos intensidades da la pendiente promedio. Es el test $\hat\beta$ del origen
  («con dos niveles de esfuerzo»), y el volumen muestra que aquí el error desaparece.
- L124–125: «el autómata es el límite de temperatura cero de la atención». Núcleo del segundo hilo.
- L43: «qué permite una regla» pasa a ser una cuenta. Roza la raíz respuesta, sin nombrarla.

### 2. Texto sobre el texto

- L13, 14 palabras: «Cuatro resultados lo sostienen, todos demostrados y verificados…». No único hogar.
- L23–24, 20 palabras: «La sección 2 repite… se puede leer solo». No único hogar.
- L194–196, 58 palabras: «Lo que este volumen agrega es el puente…». Repite el Resumen (L10–17).
- Cinco cierres «Lo que cambia para el lector», 131 palabras (obligatorios).

### 3. Punteros que no ganan su lugar

- L54, 6 palabras: «(el volumen 6 la escribía $W_q\,p$)».
- L61–62: «el volumen 6 la llamó conducta, porque allí movía a una persona». Es el puntero que saca a la
  persona de la serie (ver el hallazgo del tramo).
- L64–67, 52 palabras: qué se hace después con $b$; termina en «acá no importa». Un párrafo que
  anuncia su propia irrelevancia.
- L87–89, 56 palabras: el ejemplo del volumen 6 como caso $n=1$. Es un puente real entre los dos
  hilos, pero para el lector sin matemática pesa más de lo que da.
- L145–147: «Es el paso siguiente al del volumen 6…». Puntero dentro de una glosa.

### 4. Repetición

- La atención (consulta, clave, valor, promedio pesado): L48–52 repite casi literal el volumen 6,
  L46–50. Temperatura baja/alta: L59–60 repite volumen 6, L58–60. Producto escalar: L58 y vol. 6 L58.
- El teorema del valor medio: L38–41 y L171–173. Hipótesis: la respuesta depende del bit por
  $\tanh(\tau a_l)$, conocida.
- «Regla 90» con su glosa: L80–81, y otra vez en el volumen 8, L141–142.

### 5. Frases que no ganan su lugar

- L95, 43 palabras con el aparte «Lo que sigue vale también para $a$ real cualquiera» en medio de la
  definición de $\tau$. Partirla.
- L60–61: «Es el modelo de elección logit de la economía y la distribución de Boltzmann»: gana su lugar
  como ancla para el lector; no se corta.

### 6. Peso

Tesis: §1 (L34–41), unas 100 palabras de 2.027. Segundo hilo: todo lo demás. Ninguno: L64–67 y la
segunda vuelta del valor medio. El volumen se conecta con la tesis por la raíz medir, pero nunca dice
qué es, para una persona o un patrón, que una regla «deje hacer» algo en la dirección de un bit.

### 7. Lo que falta

- Patrón-persona (07-03): el tablero es el entorno y un patrón es la persona. El volumen define el
  autómata (L28–30) sin esa frase, y es donde el segundo hilo entra a la serie.
- La lectura del empujón como respuesta del entorno: la regla es el entorno de la celda, y el
  Resultado 4 es el test del origen hecho exacto. El volumen tiene las dos piezas (L34–41 y L165–173)
  y no las une en una frase.

### 8. Propuestas de corte

| Línea | Hoy → después | A dónde va |
|---|---|---|
| L13 | 14 → 0 | la tabla de §8 |
| L23–24 | 20 → 0 | nada |
| L48–52 | 76 → 20 | «La atención del volumen 6 compara una consulta con claves y promedia los valores por parecido» |
| L54 | 6 → 0 | nada |
| L60–62 | 33 → 13 | queda logit/Boltzmann; sale el renombre |
| L64–67 | 52 → 0 | nada |
| L87–89 | 56 → 25 | «El ejemplo del volumen 6, $c\tanh p$, es este caso con una celda» |
| L145–147 | 50 → 20 | sale el puntero al volumen 6 |
| L171–173 | 35 → 0 | ya en L38–41 |
| L194–196 | 58 → 0 | el Resumen |

Suma: 400 → 78, **322 palabras menos**. A cambio, +20 palabras por la frase patrón-persona en §1.

## Volumen 8, *Reglas que sobreviven al calor*

### 1. Señal

Ninguna raíz. El volumen no nombra persona, libertad, entorno ni continuación. La señal del segundo
hilo es fuerte: L80–83 (la separación decide el límite), L104–107 ($T^\star$), L126–128 (el recorrido
redondeado coincide con el del autómata en todos los pasos), L149–150 (la Vida no está balanceada).

### 2. Texto sobre el texto

- L14–15, 13 palabras: «Cuatro resultados lo sostienen, demostrados y verificados…».
- L29–35, 111 palabras: «De dónde viene» resume el volumen 7 (L30–32, 35 palabras) y repite la
  pregunta de §1; L34–35 «se puede leer solo», 16 palabras.
- L174–177, 53 palabras: «Lo que este volumen agrega». Único hogar en el volumen de la novedad
  frente a Weinberger y Shayevitz («un umbral explícito donde el resultado original es existencial»);
  el paper debe llevarla (contrastar).
- Cinco cierres obligatorios, 136 palabras.

### 3. Punteros que no ganan su lugar

- L63–64: «El ejemplo es el del volumen 7» con la mayoría redefinida: el puntero no ahorra la definición.
- L112–117, 108 palabras: re-deriva el operador de ruido del volumen 7 («es el operador de ruido del
  volumen 7»). O se cita o se repite; hoy hace las dos cosas.

### 4. Repetición

- Autómata celular definido por tercera vez: L39–40 (antes vol. 7 L28–30; además L10 del Resumen).
- La atención, por tercera vez en la serie: L50–58; producto escalar, L55–56.
- Operador de ruido: L112–117 = volumen 7, Resultado 1. Hipótesis: claves en las esquinas del cubo,
  divididas por $\sqrt n$, consulta en una esquina.
- «La mayoría acierta a toda temperatura» cuatro veces: L123–124, L135–136, L156–159, L181–184.
- Weinberger y Shayevitz: L158, L169–172, L183.
- «decae como una exponencial de la separación sobre la temperatura»: L19–20 y luego volumen 9, L83.
- L181 y volumen 9, L176 son la misma frase: «Las cotas valen para toda regla y por eso son conservadoras».

### 5. Frases que no ganan su lugar

- L141–142: la regla 90 vuelve a glosarse dentro de una viñeta, 15 palabras.
- L113, 43 palabras: el aparte «Con estas claves el parecido… es una suma sobre celdas» encadenado a
  los caracteres del volumen 7.

### 6. Peso

Tesis: nada. Segundo hilo: todo. Ninguno: las tres vueltas extra de la mayoría y la re-derivación del
ruido. **El volumen flota libre de la tesis.** No hay una frase que diga por qué importa a la libertad
que una regla aguante el calor.

### 7. Lo que falta

- Una frase de raíz. Candidata para el autor, a verificar contra el paper antes de escribirla: si un
  patrón es la persona y la regla es su entorno, la temperatura es duda en la lectura, y $T^\star$ dice
  hasta dónde esa duda no cambia lo que el entorno responde. Sin esa frase, el título promete
  supervivencia («reglas que sobreviven») y el texto no dice de quién.
- Seguir jugando: «en todos los pasos» (L126–128) es la forma del segundo hilo de seguir jugando. El
  volumen no lo dice.

### 8. Propuestas de corte

| Línea | Hoy → después | A dónde va |
|---|---|---|
| L14–15 | 13 → 0 | la tabla de §8 |
| L29–35 | 111 → 60 | sale el resumen del volumen 7 (L30–32) y «se puede leer solo» |
| L39–43 | 75 → 40 | queda la pregunta; la definición del autómata está en el volumen 7 |
| L50–58 | 109 → 55 | queda lo propio: clave por vecindario, valor = regla, consulta = clave actual, redondear |
| L112–117 | 108 → 30 | «por el Resultado 1 del volumen 7, cada término de $k$ celdas se multiplica por $\sigma^k$» |
| L135–136 | 21 → 0 | ya en L123–124 |
| L141–142 | 15 → 3 | «como la regla 90» |
| L174–177 | 53 → 0 | el paper (contrastar) |
| L181–184 | 53 → 20 | queda «la clasificación completa no existe»; la mayoría ya está en L156–159 |

Suma: 558 → 208, **350 palabras menos**. A cambio, +30 palabras por la frase de raíz en §1.

## Volumen 9, *El peso de la clave correcta*

### 1. Señal

Ninguna raíz dicha. La más cercana es medir: L141–155, la medición de LifeGPT frente a la cota, y
L153–154: la cota «dice dónde la red está segura, no dónde se rompe». Es el único lugar del tramo
donde se mide algo fuera de un teorema, y la serie no lo une a «se mide perturbando». Señal del
segundo hilo: L88–90 (los errores se acumulan porque el tablero equivocado es lo que lee el paso
siguiente) y el Resultado 2.

### 2. Texto sobre el texto

- L13, 9 palabras: «demostrados y verificados paso a paso en el paper».
- L23–27, 73 palabras: resume el volumen 8; L26–27 «se puede leer solo», 16 palabras.
- L171–172, 37 palabras: «Lo que este volumen agrega».
- L193–194, 30 palabras: «La medición de LifeGPT no es un teorema». Gana su lugar: distingue una
  medición de un resultado en la tabla. No se corta.
- Cinco cierres obligatorios, 148 palabras.

### 3. Punteros que no ganan su lugar

- L59: «El ejemplo es el del volumen 8», seguido de la cuenta entera de $g=\tfrac23$ (L59–62), idéntica
  a volumen 8, L76–78.
- L200–201, 27 palabras: «Lo que los volúmenes 4 y 5 dicen… y por eso es otro volumen». Explica la
  estructura de la serie, no el contenido del volumen 10.

### 4. Repetición

- Autómata celular, cuarta definición: L31–32.
- Atención, cuarta vez: L42–52; producto escalar, L47–48 (idéntico a volumen 8, L55–56).
- Separación $g$ y su cuenta en el cubo: L54–62 = volumen 8, L71–78. Hipótesis: claves de largo 1.
- Resultado 1, $d_{\max}(m-1)e^{-g/T}$, es la forma del Resultado 2 del volumen 8,
  $2V_{\max}(m-1)e^{-g/T}$, con el sorteo en lugar del promedio. El volumen no lo dice.
- L176 = volumen 8, L181, palabra por palabra.
- Yang, Strobl, Chiang y Angluin: volumen 7 L190, volumen 8 L166–167, volumen 9 L162–163, con la
  misma frase en los dos últimos («con una temperatura atada a la menor diferencia entre puntajes»).

### 5. Frases que no ganan su lugar

- L92–95, 52 palabras con el aparte «de modo que el paso $s$ cuenta con peso $\mu^s$» en el enunciado.
- L106–109: el ejemplo donde la cota «no informa» (178 sobre un máximo de 100). Gana su lugar: es
  honesto y lo usa el cierre de L111–113.

### 6. Peso

Tesis: nada. Segundo hilo: todo, con la única medición del tramo. Ninguno: las dos re-definiciones
(atención y separación) y la explicación de por qué el volumen 10 es otro volumen. **El volumen flota
libre de la tesis**, igual que el 8.

### 7. Lo que falta

- Medir, no sentir. La ventana de LifeGPT (L141–155) es una medición que corrige una cota: el origen
  dice que la libertad se mide perturbando. Calentar las cabezas es perturbar la red y mirar la
  respuesta. Una frase lo une, y es la conexión más barata del tramo con la tesis.
- La persona vuelve en L199 («dos personas que se leen una a la otra») sin aviso de que se había ido.

### 8. Propuestas de corte

| Línea | Hoy → después | A dónde va |
|---|---|---|
| L13 | 9 → 0 | la tabla de §8 |
| L23–27 | 73 → 25 | sale el resumen del volumen 8 y «se puede leer solo» |
| L31–35 | 84 → 45 | queda la pregunta |
| L42–52 | 117 → 40 | queda lo propio del cálculo de una regla, citando el volumen 8 |
| L54–62 | 98 → 30 | «la separación $g$ del volumen 8; en el ejemplo, $g=\tfrac23$ y $m=8$» |
| L171–172 | 37 → 0 | el paper (contrastar) |
| L200–201 | 27 → 0 | nada |

Suma: 445 → 140, **305 palabras menos**. A cambio, +25 palabras por la frase de medir en §5.

## Lo que un lector de 6 a 9 encuentra dos veces o más

- La atención explicada cuatro veces (6 L46–50, 7 L48–52, 8 L50–51, 9 L42–43), con la temperatura
  baja/alta y el producto escalar cada vez.
- El autómata celular definido tres veces (7 L28–30, 8 L39–40, 9 L31–32).
- «La sección 2 repite… se puede leer solo», cuatro veces, y «verificados paso a paso en el paper»
  en los cuatro resúmenes, además de la cabecera de cada tabla.
- La separación $g=\tfrac23$ calculada dos veces con las mismas palabras (8 y 9).
- «Lo que este volumen agrega», cuatro veces, 181 palabras.

La tensión es de diseño: cada volumen «se puede leer solo», y la serie se lee en orden. La
propuesta corta la repetición y deja un puntero; si el autor prefiere volúmenes sueltos, la
repetición es el precio y los cortes de las filas «atención» y «autómata» no aplican (56 + 54 + 77 +
35 + 39 = 261 palabras).

## Total

Cortes propuestos: 263 + 322 + 350 + 305 = **1.240 palabras**, de 8.296 (15 %). Agregados propuestos,
cuatro frases de raíz: unas 100 palabras.

## Aplicado (2026-11-13)

Cada propuesta se verificó contra el texto del 2026-11-13 (las líneas de arriba ya no coinciden). Palabras
contadas con Python (`split`) sobre el texto quitado menos el puesto. Tres raíces ya estaban escritas el
2026-11-12 y no se tocaron: volumen 7, «la celda es la persona, y su vecindario es el entorno que lee»;
volumen 8, «Es la pregunta del volumen 2 hecha a una regla»; volumen 9, «Se mide como en el volumen 1».

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| 6, «Cinco resultados lo sostienen…» (Resumen) | aplicada | la cabecera de la tabla de §10 lo dice | −13 |
| 6, «La sección 2 define todo… se puede leer solo» | rechazada | «De dónde viene» debe decir que se lee solo (STYLE_GUIDE §XXV, `test_series_volumes.py`) | 0 |
| 6, el lazo $W_{qv}$ con su glosa (§4) | aplicada | la glosa está en el Resumen y en §3; queda la matriz | −12 |
| 6, la comparación del signo con el volumen 5 (§5) | aplicada en parte | sale el marco «como la condición suficiente del volumen 5»; queda la frase del signo opuesto, único uso de «regla» en el sentido de los volúmenes 4–5 que `TERMS` registra para el volumen 6 (cambiar el registro de la guarda no es de este tramo) | −10 |
| 6, el umbral propio $\eta<2$ (§5) | aplicada en parte | sale la fórmula $V_i=c\,W_q^\top C_i$; quedan $\eta<2$, $\eta=1$ y $\eta=3$, porque la fila «umbral propio del ejemplo» de §10 y el $\eta=3$ de §7 los usan | −32 |
| 6, la tolerancia del Resultado 4 | rechazada | único lugar del volumen que dice qué es la tolerancia, y «no un radio alrededor del origen» impide leer mal el resultado | 0 |
| 6, «Por lo tanto, en tiempo continuo…» y el borde (§7) | aplicada | el párrafo siguiente dice lo mismo con el paso; el borde queda en §9; «esas mismas condiciones» pasa a «las condiciones de la sección 2» | −49 |
| 6, la energía libre de la física repetida (§8) | aplicada | ya en §4; queda Friston | −12 |
| 6, «Lo que este volumen agrega» | rechazada | es la afirmación de novedad frente a los trabajos que §8 cita, único hogar en el volumen; el paper la contrasta, pero el volumen se lee solo | 0 |
| 6, la frase de Lewin en §2 | aplicada (agregado) | el paper, §2.1, «Cada pieza realiza un término de Lewin»; se dice como la forma que la serie le da, no como consecuencia (paper, ancla de §2); párrafo propio por la cadencia | +45 |
| 7, «Cuatro resultados lo sostienen…» (Resumen) | aplicada | la cabecera de la tabla de §8 | −14 |
| 7, «La sección 2 repite… se puede leer solo» | rechazada | requisito de «De dónde viene» | 0 |
| 7, la atención repetida (§2) | diferida | decisión del autor: volúmenes que se leen solos (las 261 palabras) | 0 |
| 7, «(el volumen 6 la escribía $W_q\,p$)» | rechazada | puente de notación para quien lee en orden: el mismo objeto cambia de letra | 0 |
| 7, el renombre conducta → lectura | rechazada | sostiene la frase de raíz «la celda es la persona», y `TERMS` registra «conducta» en el volumen 7 | 0 |
| 7, «Qué se hace después con $b$…» | aplicada en parte | sale «acá no importa» (§7 Alcance lo dice); queda en una frase la actualización del autómata, $p\leftarrow b$, único lugar que la escribe | −28 |
| 7, el ejemplo del volumen 6 como $n=1$ | aplicada en parte | queda el puente con $c\tanh p$ y la definición de $n$; sale la re-descripción del ejemplo | −18 |
| 7, «Es el paso siguiente al del volumen 6…» | aplicada | puntero; la identidad general queda en la frase anterior | −27 |
| 7, el valor medio en el Resultado 4 | rechazada | es donde §1 cobra su promesa con la función $\tanh(\tau a_l)$; las notas mismas piden unir esas dos piezas | 0 |
| 7, «Lo que este volumen agrega» | rechazada | novedad frente a Gilpin y O'Donnell, único hogar en el volumen | 0 |
| 7, partir la oración de $\tau$ | rechazada | no ahorra palabras; el aparte prepara el «para todo $a$» de los Resultados 1, 2 y 4 | 0 |
| 8, «Cuatro resultados lo sostienen…» | aplicada | la cabecera de la tabla de §8 | −13 |
| 8, el resumen del volumen 7 en «De dónde viene» | aplicada en parte | sale «Mostró que…»; queda el nombre del volumen 7 y «se puede leer solo» (requisito) | −35 |
| 8, el autómata repetido (§1) | diferida | decisión del autor, las 261 palabras | 0 |
| 8, la atención repetida (§2) | diferida | decisión del autor, las 261 palabras | 0 |
| 8, la re-derivación del operador de ruido (§4) | rechazada | única definición en el volumen de $\sigma$ y $\tau$, que usan el ejemplo, el Resultado 4 y la regla separable | 0 |
| 8, «$T^\star$ vale para toda regla… conservadora» (§5) | aplicada | ya en §4, con el mismo vecindario | −21 |
| 8, la glosa de la regla 90 en el Resultado 4 | rechazada | única definición en el volumen; «regla 90» está en `RESTATED` | 0 |
| 8, «Lo que este volumen agrega» | rechazada | novedad frente a Weinberger y Shayevitz y a Yang y otros, único hogar en el volumen | 0 |
| 8, la mayoría repetida en el Alcance | aplicada | ya en §5 con el Teorema 3.5; queda el alcance abierto | −23 |
| 9, «demostrados y verificados paso a paso» | aplicada | la cabecera de la tabla de §8 | −9 |
| 9, el resumen del volumen 8 en «De dónde viene» | aplicada en parte | queda una frase que nombra el volumen 8 y «se puede leer solo» | −26 |
| 9, el autómata repetido (§1) | diferida | decisión del autor, las 261 palabras | 0 |
| 9, la atención repetida (§2) | diferida | decisión del autor, las 261 palabras | 0 |
| 9, la separación y su cuenta (§2) | rechazada | única definición de $g$ en el volumen, y el ejemplo $7e^{-20/3}$ la usa | 0 |
| 9, «Lo que este volumen agrega» | rechazada | novedad frente a Ferns y otros, único hogar en el volumen | 0 |
| 9, «Lo que los volúmenes 4 y 5 dicen…» (Lo que sigue) | aplicada | explica la estructura de la serie, no el volumen 10 | −27 |

Auditoría de pérdida por oraciones contra la copia previa: toda pérdida es reformulada, duplicado con
destino en el mismo volumen (§4, §5, §9 o la tabla) o puntero; ninguna pérdida real. Neto medido sobre el
archivo entero: volumen 6, −78; volumen 7, −87; volumen 8, −92; volumen 9, −62. Guardas de la serie en verde.
