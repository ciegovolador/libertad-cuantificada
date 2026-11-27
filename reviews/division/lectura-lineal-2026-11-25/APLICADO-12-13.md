# Aplicado: tramos 12 y 13 (la serie, volúmenes 1–9)

Aplicador 12-13, 2026-11-25/26. Cada hallazgo se buscó por su texto, se verificó contra el volumen y
contra `manuscript/paper.md` (sólo lectura), y se buscó su clase en los nueve volúmenes. Las palabras
son las del volumen entero (`essence_check._words`), antes → después de la pasada.

## Tramo 12, volúmenes 1–5

| hallazgo | decisión | razón | palabras |
|---|---|---|---|
| A1 (alta) vol. 5: de «$A$ no se identifica» a «el giro no se ve» | aplicado | La Observación 6 prueba la no identificación de $A$; el régimen pide además dependencia en todas las direcciones (con $J$ triangular no gira). Corregidos: glosa de $A$ en §3, resumen, título de §6, cierre del Resultado 5 (con el caso triangular), «Lo que cambia», §7 y la fila «lo quieto no distingue $A$». Clase en el vol. 5: «la parte que gira» en §3 también pasó a «la parte antisimétrica». | +60 |
| A2 (media) vols. 4–5: órbita cerrada de la ecuación lenta leída como la corrección | aplicado | Verificado: con paso fijo $h$, $\lvert1-ih\omega\rvert=\sqrt{1+h^2\omega^2}>1$; con $S_J\succ0$, $\lvert1-h\lambda\rvert<1$ syss $h<2\,\mathrm{Re}\lambda/\lvert\lambda\rvert^2$ (paper B.3). Resumen del vol. 4 dice «tratada como un movimiento continuo»; Alcance del 4 dice horizonte fijo y la órbita que no sobrevive; resumen, «De dónde viene» y Resultado 1 del vol. 5 dicen «continuo»; Alcance del 5 agrega la cota del paso. | +45 (vol. 4), +40 (vol. 5) |
| A3 (media) vol. 2: «cuando dos se responden» sin respuestas rectas y pendiente 1 | aplicado | Prop. 3/Cor. 1 son de $v_{t+1}=u_t+1$, $u_{t+1}=\gamma v_t+1$. Resumen y dos «Lo que cambia» llevan la hipótesis («así», «este juego»). | vol. 2 +10 |
| A4 (media) vol. 2: *glider* «en su filo» | aplicado | Paper §2.3: las 22 perturbaciones de una celda lo deshacen; es sin margen, no filo neutro. | ±0 |
| B1 vol. 1: Corolario 8 es una cota y pide varianza acotada | aplicado | Corolario 8: errores no correlacionados, varianza ≤ $\sigma^2$, cota Chebyshev. Se escribió «no correlacionados» (el paper), no «independientes». Fila: «acota el lado equivocado». | +10 |
| B2 vol. 1: Resultado 2 sin «quieta durante el sondeo» | aplicado | Prop. 2 pide $u$ estacionaria. El enunciado lo dice; partido en dos oraciones (cadencia). Se cortó «La pendiente puede cambiar de un ritmo a otro», que no restringe. | ±0 |
| B3 vol. 4: «sin demostrar» por «verificado en parte», y sin estabilidad rápida | aplicado | Teorema 1 (K.17) pide estabilidad rápida local y habla de todos los autovalores; su fila de O es ◐. Alcance corregido; fila nueva «alcance, la versión local \| Teorema 1 ◐» y la frase de ⊢ explica ◐. | (en A2) |
| B4 vol. 5: «y con ellas el destino» | aplicado | Teorema 1 es local y no decide en $\kappa_0=0$. | +10 |
| B5 vol. 5: excepción $\beta=1$, $\alpha=-1$ sólo del Nash estricto | aplicado | Prop. 9(vi). | ±0 |
| B6 vol. 5: caracterización 2D citada a la Definición 9 | aplicado | Agregado [Corolario 4] a la fila. La fila de O de la Def. 9 ya cubre $m=2$ (`definicion9_m2`), así que la Def. 9 se queda. | +3 |
| B7 vol. 5: «dice» por «calcula» de $J$ | aplicado | El Resultado 1 vale en toda dimensión. | ±0 |
| B8 vol. 3: «$a$ y $d$ son parámetros del montaje» | aplicado | $a=g\lambda_{\mathrm{cult}}$, $g=\lVert b^P\rVert$ se mide (paper §4.6). | +8 |
| B9 vol. 2: «estado no vacío … o ciclo» deja pasar otro patrón | aplicado | Con la definición vieja, un *glider* que termina en otro patrón «sigue siendo uno mismo». | +5 |
| B10 vol. 1: fila «la resta obliga a la misma unidad ⊢» sin número | rechazado en el volumen | La marca la genera `donde_refutarlo.py` desde la fila de O de §3, que sí incluye la conmensurabilidad forzada por la resta; lo que es prosa es el «1», que el volumen no pone en tabla. **Pendiente para la sesión principal:** el resultado de §3.1 (invariancia syss misma unidad) merece número propio. | 0 |
| B11 vol. 5: Carroll y Van Valen | aplicado | Vol. 1 atribuye el nombre a Carroll. | +6 |
| B12 vol. 3: rigidez del grupo y «norma» | aplicado | Una frase separa la rigidez del grupo de la norma de §3. | +10 |
| B13 vol. 5: «girar exige signos opuestos» sin «con dos reglas» | aplicado | Desde tres reglas no (permutación cíclica). Resumen y §3. | +6 |
| G1 «se puede leer solo» | rechazado | Lo exige `structure_problems` de `tests/test_series_volumes.py` («say it reads alone»). | 0 |
| G2 párrafo de ⊢ repetido | sin cambio | El lector lo deja: es su único hogar en cada volumen. | 0 |
| F1 (media) vol. 3: recongelar tiene hogar en el paper (Obs. 26) | aplicado | Verificada la Observación 26 y su lectura de Lewin. Párrafo en §5, sin la palabra «regla» (registrada sólo desde el vol. 4), y fila [Observación 26] ⊢. | +70 |
| F2 (baja) vol. 5: el ciclo y «seguir jugando» | diferido | Es una imagen, no un resultado, en un volumen del segundo hilo; con las demás correcciones la serie quedaba bajo el piso de raíz (`SERIES_ROOT_SHARE_FLOOR`). Escrita y retirada. | 0 |

## Tramo 13, volúmenes 6–9

| hallazgo | decisión | razón | palabras |
|---|---|---|---|
| A1 (media) vol. 6: «$V=C$ aleja» sin consulta igual al estado | aplicado | La Observación 8 supone $W_q=I$; con $W_q=-I$ el lazo es $-I$ y disipa. «Lo que cambia» del Resultado 4 y Trabajo previo llevan la hipótesis. Clase: ningún otro volumen lo dice. | +12 |
| A2 (media) vol. 6: «toda trayectoria llega» sin «tiempo continuo» | aplicado | Prop. 24(i): estabilidad global del flujo; la recursión sólo bajo el umbral. Resultado 2 y resumen («con un paso mayor puede no llegar»). | +12 |
| A3 (media) vol. 6: «Resultados 2 y 5 valen lejos» | aplicado | El 5 es lineal; son el 2 y el 3, como dice el Alcance. | ±0 |
| A4 (media) vol. 6: el lazo sin «valores que leen la clave» | aplicado | El lazo existe sólo si $V_i=W_vC_i$. Resumen: «El lazo existe cuando lo que obtiene de cada región es lineal en su clave» (sin «lectura», registrada desde el vol. 7). | +15 |
| A5 (media) vol. 7: operador de ruido sin claves de cubo | aplicado | Obs. 16 y Prop. 21(i) son sobre claves de cubo. Resumen («con cada vecindario como una esquina de un cubo», «en las esquinas») y Alcance («con otras claves, la cuenta del operador de ruido no se traslada sola»; no se afirma que falle, porque el paper no lo enuncia). | +35 |
| B1 vol. 6: volver al origen, ¿conservarse o apagarse? | aplicado | El origen es el centro de las claves, no el estado vacío; se nombra la primera interpretación del vol. 2. | +18 |
| B2 vol. 6: «un solo número separa» sin paso chico | aplicado | Con $c=-1$, $\eta\ge2$ no vuelve. | +5 |
| B3 vol. 8: tres familias sin claves de cubo | aplicado | Resumen y Alcance («Los Resultados 1 a 3 valen con cualquier familia de claves; el 4, con las esquinas del cubo»). | +20 |
| B4 vol. 7: «el empujón más chico posible es cambiar un bit» | aplicado | El Resultado 2 es una derivada. Sin $\tau$, que se define en §3. | ±0 |
| B5 vol. 7: «qué permite una regla» | aplicado | Un nombre que afirma: pasa a «cuánto responde». | ±0 |
| B6 vol. 6: $(V\cdot N)/C=b$ citado a la Definición 2 | aplicado | La identidad es la Observación 1; queda [Observación 1] ⊢, [Definición 2] ⊢. | +3 |
| B7 vol. 9: el sorteo es una lectura agregada | aplicado | Prop. 17: «lectura de política de muestreo», no la media $b$. | +15 |
| B8 vol. 9: el Resultado 2 junto a las métricas de bisimulación | aplicado | Prop. 18 no prueba la equivalencia. Se sacó «como el Resultado 2» de la definición y se agregó «se inspira en ellas, sin equivalencia probada». | +5 |
| B9 (sospecha) vol. 9: «Apéndice F.6» por F.6.1 | rechazado | `result-ids.json` no tiene id para F.6.1; F.6 es el ancla más cercana. **Pendiente para la sesión principal:** registrar F.6.1 si se quiere citar directo. | 0 |
| G1 «se puede leer solo» | rechazado | Igual que en el tramo 12. | 0 |
| G2 vol. 8: «la temperatura … pasa a tener un precio» | aplicado, con otro texto | La propuesta decía que $T^\star$ depende «sólo de la separación y del número de vecindarios»: falso, depende también de $V_{\max}$ y $\delta$. Queda «cuánta temperatura aguanta una regla pasa a ser un número que se calcula». | −5 |
| F1 (media) vol. 6: Prop. 24(iv) y el cuasi-equilibrio de Lewin | aplicado | Verificada la (iv) y la *Lectura* que la sigue. Párrafo en §7, junto a la lectura del vol. 2, y fila «la copia lenta, con cualquier rigidez, en tiempo continuo \| Proposición 24 ⊢». | +50 |
| F2 (baja) vols. 7–9: «seguir jugando» | sin corrección | El lector no propuso texto. | 0 |

## Lo que rompió y cómo se arregló

- **Piso de raíz de la serie** (`test_the_series_does_not_lose_roots`, 35,8 %): las hipótesis restauradas
  en los volúmenes 4–9 lo bajaron a 35,3. Se arregló con cortes, sin tocar el piso. Primero se acortaron
  las adiciones propias. Después se cortaron frases que no enuncian, prueban, delimitan ni dan la imagen
  de una raíz, cada una con su contenido en otro lugar del volumen: vol. 8, «El tablero redondeado de hoy…»
  (repite la frase anterior), la apertura de §5 (repite el Resultado 4) y la definición del producto
  escalar; vol. 9, la oración-índice del resumen y «calentarla baja la exactitud…» (repite la medición);
  vol. 7, la glosa logit/Boltzmann; vol. 6, «como el de ChatGPT», el caso $\eta=1$, la repetición de
  $\eta=3$ en §7 y media oración de Trabajo previo; vol. 5, «Las dos escalas no son independientes»; vol.
  4, «como en el volumen 2 pero en tiempo continuo». Quedó en 35,8.
- **Largo del vol. 6** (2.417 > 2.400): resuelto por los mismos cortes.
- **Gancho del vol. 5** (29 palabras): resumen partido en dos oraciones.
- **Términos y letras**: «regla» en el vol. 3 y «lectura» en el vol. 6 se reescribieron sin la palabra.
  $h$ en los vols. 3, 4 y 5 tiene el mismo sentido (la duración de un paso): registrado en
  `LATIN_SHARED_MEANINGS` de `tests/test_series_symbols.py`.
- **Ruido de la serie** (frases de más de 40 palabras): partidas las diez, entre ellas dos previas
  (vol. 5 Alcance, vol. 8 regla 90).
- **Cadencia** (`test_paper_readability.py`): vol. 1, el Resultado 2 pasó de 80 palabras y dejó de
  contar como enunciado; vol. 5, el Resultado 5 partido; vol. 9, Trabajo previo bajo 120.

## Pendiente para la sesión principal

1. Paper §3.1: el resultado «invariante para todo juego syss misma unidad» merece número (B10).
2. `result-ids.json`: un id para F.6.1, si los volúmenes deben citar la medición de LifeGPT directo (B9).
3. Paper, Observación 6: todavía dice «$A$ —y por tanto $B_A$ y el régimen Reina Roja— es no
   identificable»; el régimen pide además rango completo de $G$ (tramo 07 A1). El vol. 5 ya baja a $A$.
4. `GUIA_DE_LECTURA.md` falla la cadencia (oración media 26,4); no es de este tramo.
