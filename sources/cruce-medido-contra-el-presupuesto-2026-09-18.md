# El cruce, medido contra su presupuesto — segunda mitad de A3 (2026-09-18)

Cierra la demanda que quedaba abierta de la revisión de árbitro del 2026-09-13:

> **A3.** «Exhibir parámetros alineados en el interior de un régimen ($|\gamma|\neq1$) y
> **acotar el desplazamiento del cruce medido contra el término $O(\mu')$**.»

La primera mitad cerró el 2026-09-17 con `coq/theories/AlignedGapInTheInterior.v` (la
alineación no vive sólo en la frontera). Ésta es la otra mitad, y es **medición**, no
álgebra: instrumento `analysis/crossing_budget.py`, artefacto
`artifacts/lewin_crossing_budget.json`.

## 1. Qué reclamaba el árbitro, exactamente

El Apéndice J afirma que el multiplicador medido «cruza $1$ exactamente donde $R_0$ cruza
$1$». Pero **ninguna fila de ninguno de los dos barridos tiene tasa $=0$**: el cruce se lee
**interpolando** entre filas de grilla ($\lambda'=0.7$ con tasa $-0.104$ y $\lambda'=0.9$
con tasa $+0.008$). Y el término de desalineación que el mismo apéndice concede —$E$ tira
de $P$ con ganancia $\eta\mu'$, así que la factorización triangular por bloques que
convierte la tasa de la brecha en autovalor es sólo aproximada— es $O(\eta\mu')$, que a
$\mu'=0.5$ vale $2.5\times10^{-2}$ en unidades de multiplicador: **dos órdenes de
magnitud más grande** que el residuo $2.3\times10^{-4}$ que la tabla reporta en su fila más
cercana. Un acuerdo citado a $10^{-4}$ dentro de un presupuesto de $10^{-2}$ no es
evidencia; hay que comparar el presupuesto contra lo que acota.

## 2. Qué se midió

Se deja de interpolar. Para cada $(\mu',\text{semilla})$ se bisecan **por separado**, en
$\lambda'$, los dos cruces —cada evaluación es una corrida completa del instrumento
(entrenar, asentar, diferenciar), así que no hay interpolación en ningún lado—:

$$\lambda'_{\text{tasa}}:\ g(\lambda')\lambda'-\mu'=0
\qquad\text{(frontera PREDICHA: }R_0=1\text{)}$$
$$\lambda'_{\text{mult}}:\ \lambda_0(\lambda')-1=0
\qquad\text{(frontera MEDIDA: el multiplicador del Jacobiano acoplado)}$$

y el desplazamiento $D:=\lambda'_{\text{mult}}-\lambda'_{\text{tasa}}$ se compara con el
presupuesto llevado al mismo eje ($\mu'/g$ en $\lambda'$; $\eta\mu'$ en multiplicador). El
cociente $\rho=|D|/(\mu'/g)$ —la **fracción del presupuesto gastada**— es el mismo número
en las tres unidades, y es la respuesta a A3.

**Cobertura**: 18 cruces, 595 corridas del instrumento. Eje $\lambda'$ con
$\mu'\in\{0.1,\,0.25,\,0.5,\,1.0,\,1.65,\,2.2\}$ (un rango de **22×**), tres semillas a
$\mu'=0.5$, el otro eje del Apéndice J ($\lambda'=3.0$ fijo, $\mu'$ barrido), y **las dos
variantes del instrumento** (la registrada y la v3 del 2026-09-12). Tolerancia de bisección
$10^{-6}$ en el eje.

## 3. El resultado

**(a) La forma $O(\eta\mu')$ es la correcta — y eso se midió, no se supuso.** El
desplazamiento escala como $\mu'^{0.96}$ (v3) y $\mu'^{0.95}$ (registrado) sobre el rango de
22×: es lineal en la norma, como la cota dice.

**(b) La constante es $2\times10^{-4}$.** La fracción gastada del presupuesto es
**constante** en las 18 configuraciones:

$$\rho\in[1.98\times10^{-4},\ 2.15\times10^{-4}],$$

a través de 22× en $\mu'$, tres semillas, los dos ejes y las dos variantes del instrumento
—un $\pm4\%$ alrededor de $2.06\times10^{-4}$—. En unidades de multiplicador el
desplazamiento peor es $2.31\times10^{-5}$ contra un presupuesto de hasta $0.11$.

Ésa es la respuesta a A3: **el cruce medido gasta el $0.02\,\%$ del presupuesto que la
teoría le concede**. La cota no está apretada por casualidad de la grilla; su forma es
correcta y su constante es chica, y ahora ambas están medidas.

**(c) El sesgo es sistemático, no ruido.** $D>0$ en los 16 cruces del eje $\lambda'$ y $D<0$
en los 2 del eje $\mu'$ — que es la misma afirmación dicha dos veces: **la frontera medida
pide un poco más de transmisión que la forma cerrada**. Con 18 de 18 del mismo signo y
$\rho$ constante a $\pm4\%$, es un sesgo del acoplamiento cruzado, no dispersión.

**(d) Verificación cruzada de linealidad.** El residuo evaluado en el cruce predicho,
convertido a unidades del eje ($-\delta/\eta g$), reproduce el desplazamiento biseccionado a
menos del $4.2\,\%$ en las 18: el cruce está en régimen lineal y las dos rutas —bisección y
primer orden— dan el mismo número.

**(e) Las dos variantes del instrumento dan el mismo cruce**: los desplazamientos de la
registrada y la v3 difieren en menos del $1.7\,\%$ en todo el barrido. El número no depende
de la degeneración que la v3 elimina.

## 4. Lo que apareció en el camino, y es sobre la lectura, no sobre la matemática

### 4.1 Un cero que no era un cero

La regla de selección del propio instrumento (`LewinFormer.neutral_multiplier`: el autovalor
**más cercano al multiplicador predicho** $1+\eta\,\text{tasa}$) **no sirve para localizar el
cruce** en el instrumento registrado. Ahí el punto fijo es una casi-variedad cuyo cúmulo
conservado vive a $|\lambda-1|\sim3\times10^{-9}$; al acercarse al cruce, la distancia del
modo genuino a $1$ se encoge por debajo del residuo, y la regla **entrega la selección al
cúmulo**. Ventana de traspaso medida a $\mu'=0.5$: $|\lambda'-\lambda'_{\text{cruce}}|<
2\times10^{-4}$ —**exactamente el intervalo sobre el que pregunta A3**— y ahí el autovalor
seleccionado deja de depender de $\lambda'$, de modo que la medición devuelve un
desplazamiento de **exactamente cero**. La primera corrida de este trabajo reportó ese cero
en las ocho configuraciones del instrumento registrado. No era acuerdo perfecto: era la
lectura desenchufada de su variable. Tercera vez en el proyecto que un cero exhibido tapa
una magnitud.

**Reemplazo**: seleccionar el modo por su **autovector** —el que lleva la coordenada de
cultura a lo largo de la dirección de identidad de $P$—. Es continua a través del cruce, no
necesita una predicción a la cual apuntar (y por lo tanto **no puede fabricar acuerdo con
aquello contra lo que se la compara**), y su margen es enorme: solapamiento $0.70$–$0.96$
contra un segundo de $0.00$–$0.06$. Con esa regla el instrumento registrado da
$D=1.82\times10^{-4}$ a $\mu'=0.5$, no $0$ — y coincide con la v3 ($1.82\times10^{-4}$).

### 4.2 Y una degeneración que ninguna regla puede deshacer

En el cruce **del multiplicador** del instrumento registrado, el modo de transmisión pasa
por $1$, que es exactamente donde vive su variedad conservada: los dos quedan degenerados
($|\lambda-1|\sim2\times10^{-9}$ los dos, con el solapamiento repartido sobre un
autoespacio bidimensional). **Ninguna regla los separa ahí, porque ahí coinciden.** La v3,
que disuelve la variedad, mantiene su competidor a $2.4\times10^{-2}$ e identifica limpio.

Conclusión de alcance, que conviene declarar tal cual: **el cruce lo *localizan* las dos
variantes (coinciden a menos del $1.7\,\%$), pero sólo la v3 lo *certifica*. El instrumento
de registro no puede, en principio, certificar su propia lectura en su propia frontera.**
Es otra razón por la que existe la v3, ahora con número.

## 5. Lo que esto NO toca: las 13 filas impresas

La pregunta obvia al cambiar la regla de selección es si la tabla publicada también estaba
contaminada. Se contestó midiendo, no razonando: las **13** configuraciones de las dos
tablas del Apéndice J se releyeron con la regla del autovector, independiente de la del
instrumento.

- `selection_agrees` = **verdadero en las 13**: las dos reglas eligen el mismo autovalor.
- Segundo solapamiento $\le 6\times10^{-4}$ contra $0.52$–$0.96$ del elegido: identificación
  inequívoca por tres órdenes de magnitud.
- La lectura por autovector reproduce el `neutral_multiplier` registrado a
  $8.2\times10^{-7}$ en las 13.

La fila más cercana a la frontera está a $|\lambda_0-1|=3.97\times10^{-4}$, **76×** el borde
de la ventana de traspaso —que también se biseca, no se estima: media anchura
$1.83\times10^{-4}$ en $\lambda'$, $5.16\times10^{-6}$ en unidades de multiplicador—. La
guarda `test_spectral_reading_is_not_a_near_unit_mode` (2026-09-12) ya exigía $>10^{-5}$;
ahora se sabe contra qué: el umbral queda a $1.9\times$ del borde medido, y las filas reales
a $76\times$.

## 6. Lo que queda abierto, dicho como tal

La explicación obvia de por qué la constante es chica —el cruce es transcrítico, así que la
cultura adoptada $u^*=1-1/R_0$ se anula ahí y apaga el acoplamiento— **no es lo que pasa**:
la cultura adoptada medida en el cruce vale $1.4$–$4.2\times10^{-2}$, no $0$ (300 pasos de
tiempo de ejecución no la drenan del todo en la frontera; enlentecimiento crítico). El
desplazamiento es lineal en $\mu'$ con una constante chica, y **la constante está medida, no
derivada**. De dónde sale $2\times10^{-4}$ sigue abierto.

## 7. Regenerar

```bash
python3 analysis/crossing_budget.py --smoke                        # una configuración, ~8 s
python3 analysis/crossing_budget.py --out artifacts/lewin_crossing_budget.json  # completo, ~4 min
```

Sin dependencias fuera de las del instrumento (torch, CPU). El entrenamiento queda en
float32 —tiene que ser **el** instrumento registrado, no uno sembrado distinto: el flujo de
números al azar de torch depende del dtype, y entrenar en float64 aterriza en $g=0.753$ en
vez de $0.565$—; sólo el Jacobiano se convierte a float64 antes de la descomposición, lo que
quita la cuantización de almacenamiento del multiplicador ($1.19\times10^{-7}$ cerca de $1$,
o sea $4\times10^{-6}$ en unidades de $\lambda'$ — del mismo orden que el efecto que se
quiere medir) sin cambiar el instrumento.
