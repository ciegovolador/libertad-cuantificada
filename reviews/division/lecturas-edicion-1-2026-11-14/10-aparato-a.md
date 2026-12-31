# 10 — Aparato, líneas 1–432 (Apéndices A, I y N)

Lector 10, en los dos papeles. `artifacts/monografias/aparato.md` 11–431 es copia exacta de
`manuscript/paper.md` (A = 1269–1339, I = 2399–2537, N = 6198–6405; comprobado con `diff`), así que
cada «dónde» da la línea del paper.

## Hallazgos

| gravedad | dónde | qué dice | qué está mal | evidencia |
|---|---|---|---|---|
| alta | paper.md:6345 (N.10), y su tabla en 6337 | «Con $m$ la constante de monotonía del campo del juego … $\gamma_{\max}m=1\pm0.5\,\%$» | La Observación 25, que N.10 cita, llama a esa constante $\mu$, no $m$: «$\mu\lVert x_1-x_2\rVert^2\le\langle G(x_1)-G(x_2),\dots\rangle$», «$\gamma_{\max}\mu=1\pm0{,}5\,\%$». El Apéndice A reserva $\mu$ para el *weight decay* («$\mu\neq\mu'$») y usa $m$ para la dimensión de las reglas ($\Theta\cong\mathbb R^m$, fila de 1314). La misma constante tiene dos letras, N.10 vs Obs. 25, y las dos ya tienen otro dueño. | paper.md:769–776 (Obs. 25); 6467 (fila del Apéndice O: «a lo sumo $1/\mu$»); 1302 (fila $\mu$); 1314 |
| media | paper.md:1271 (cabecera del Apéndice A) | «Un símbolo, un significado: cada símbolo del cuerpo» | La tabla no cubre letras que el cuerpo usa mucho y con más de un sentido. $\eta$ (el paso, 183 líneas) no está. $m$ es la dimensión de $\Theta$, $\mu_{\mathrm{cult}}$ en la Obs. 21 y el número de claves en la Prop. 18. $N$ es la necesidad, el número de celdas del tablero (Prop. 18; N.2 dice «$N=\infty$») y el número de virtudes distintas (Obs. 13, fila O). $g$ es $\lVert b^P\rVert$ en J y la brecha de las claves en las Props. 16/18. $\beta$ es la tasa de la copia lenta (Obs. 18), $\beta=s^k$, $\beta_{\text{fast}}$ y el error de tipo II de Wald (Apéndice I), y sólo tiene fila como nota del rayo. La promesa «cada símbolo» es falsa como está escrita. | grep: `\eta` 0 veces en 1275–1314; paper.md:883 ($m=\mu_{\mathrm{cult}}$); 5752–5754 (Prop. 18: $N$ celdas, $(m-1)e^{-g/T}$); 6517 (Obs. 13: «$\ln N$ con $N$ el número de virtudes distintas»); 2821 (Obs. 18: $\beta$); 2554 ($g=\lVert b^P\rVert$); 6277 |
| media | paper.md:6247–6258 (N.1(c)) | «Lo que falta es exactamente el coeficiente cúbico $l_1$, no el cruce» | El mismo ítem dice antes que el cruce «no tiene instancia», y K.1 lo demuestra: sobre $F$, con $W_v$ inyectiva, el juego lento queda congelado. En la única instancia cerrada, la Prop. 9, $l_1\equiv0$. La prescripción («calcular el signo del coeficiente cúbico en el cruce») pide un número en un punto que no existe. Lo abierto es si hay un cruce en alguna instancia, no $l_1$. | paper.md:3185–3193 (K.1: «coeficiente cúbico no instanciado»; «el cruce no tiene instancia, porque el juego lento está congelado»); 6249–6251 |
| media | paper.md:2470–2474 (Poincaré–Bendixson, Apéndice I) y 6247–6248 (N.1(c)) | «una trayectoria acotada que no converge a un punto fijo tiene que caer en un ciclo» | La frase es falsa como está: el conjunto $\omega$-límite también puede ser una conexión homoclínica o heteroclínica, o un continuo de puntos fijos. La propia Prop. 13 lo enumera con cuidado. Además, la Prop. 13 tiene marca **◐**: el enunciado $C^1$ general es ∅, y sólo el caso lineal de la Prop. 9 es ⊢. N.1(c) y el glosario la citan como si cerrara $m=2$ sin decirlo. | paper.md:5480–5500 (Prop. 13); 6512 (fila O: «◐ … ∅ el enunciado $C^1$ general, que necesita Poincaré–Bendixson») |
| baja | paper.md:6477 (N.11, «Observación 16, Apéndice L») | «es el camino de la atención a esos coeficientes (Observación 16, Apéndice L)» | La Observación 16 está en K.13 (paper.md:4504), no en el Apéndice L. | `grep -n "Observación 16 ("` → 4504, dentro de «### K.13» (4213) |
| baja | paper.md:1296 (fila $\gamma$) | «no la $\beta$ de Richardson (fatiga) ni la de Wald (error II)» | La nota que separa letras va pegada a $\gamma$ y habla de $\beta$. Un lector nuevo no ve por qué. En cambio la $\alpha$ de Wald (error I, Apéndice I 2510–2518) choca con la valencia $\alpha$ y no tiene ninguna nota. | paper.md:1282 (fila $\alpha$); 2510–2518 |
| baja | paper.md:6403–6404 (N.11, prescripción) | «hipercontractividad, el teorema de Kahn–Kalai–Linial, Friedgut» | KKL y Friedgut se nombran sin entrada en las Referencias. Lo mismo vale para Routh, Hurwitz y Poincaré en el Apéndice I, y para Carroll (literario, aceptable). | grep sobre las Referencias (6521–6711): Kahn, Kalai, Friedgut, Routh, Hurwitz y Poincaré, 0 coincidencias |
| baja | paper.md:2483–2486 (Oseledets, Apéndice I) | «ese promedio existe y no depende de la trayectoria particular, para casi cualquier punto» | Oseledets da existencia casi segura. La independencia de la trayectoria exige además una medida ergódica, y el glosario no lo dice. | sin verificar contra el Apéndice B; es una afirmación estándar de la literatura |
| baja | paper.md:6216–6222 (N.1(a)) | «270 de 294 y 3410 de 3726 arranques … **Ningún** caso llega a un punto fijo único» | Es una medición que vive sólo en N y no tiene resultado numerado (aceptable, porque N declara que nada depende de él). Cuadra con la fuente, fila $p=1.0$, aunque el paper no nombra el script `analysis/h1_exploration.py schedule`, y la fuente avisa (línea 161) que otra de sus tablas «no está regenerada». | sources/umbral-rapido-lento-barrido-numerico.md:14–21, 185–211 |
| baja | paper.md:2454–2456 (Opponent shaping, Apéndice I) | «Tres familias … todas de los últimos años» | El título nombra cuatro (LOLA dentro de *opponent shaping*): se entiende, pero cuesta. «Últimos años» pone fecha relativa a trabajos de 2017–2018. | paper.md:2454–2462 |

## Lo que se comprobó y está bien

- **Ubicaciones del Apéndice I y de N.** Coinciden con el paper: Def. 8 (K.6), Def. 9 y Props. 7–8
  (K.8), Prop. 9 (K.9), Props. 12–14 (L.2), Props. 17–18 y Obs. 13 (L.3), Obs. 3/4 (Apéndice C),
  Obs. 22 y 25 (§4.4), Obs. 24 (§4.6), Hecho 5 (K.5), Prop. 5 (Apéndice B), Prop. 24 (K.13), H.1–H.6.
- **Referencias del Apéndice I y de N.** Todas están en las Referencias con identificador: Wald 1945,
  Wald–Wolfowitz 1948, Theocharis 1960, Kaldor 1934, Borkar 2002, Sarkar–Aggarwal arXiv:2606.14488,
  Weinberger–Shayevitz arXiv:1801.04103, Gurnee 2026, Achlioptas 2009 y Wolfram 1983/1984/2002.
- **Cuentas de N.11, rehechas a mano.**
  - La LTF de pesos $(8,27,58,8,23)$ tiene espectro de grado uno $(1,1,7,1,1)/8$ e $I[f]=11/8$.
  - En $x=(1,1,-1,1,1)$ vale $f=+1$, y $T_\rho f<0$ a $\rho=0{,}01$.
  - Las influencias totales de la mayoría: $I[\mathrm{Maj}_5]=1{,}875$, $I[\mathrm{Maj}_7]=2{,}1875$,
    $I[\mathrm{Maj}_9]=2{,}4609$.
  - En $n=3$ hay $70-14=56$ funciones balanceadas no lineales.
  - El contraejemplo de $n=5$ tiene casa en L.4 (paper.md:6009), y $n=4$ está tratado en 5985.
- **Marcas del Apéndice O.** Son ⊢ las de la Prop. 21, el Cor. 6, K.14 (N.1(a), «cerrado
  condicional»), las Props. 17–18 (N.2) y las Obs. 22, 24 y 25 (N.7 y N.10). En N.10, la concavidad
  de $|\lambda|=\sqrt{1-L}$ es correcta.
- **Resto de N.** No se encontró ninguna clausura en el Apéndice O de N.3–N.6, N.8 ni N.9: siguen
  abiertos o «no desarrollados», como dicen.

Cobertura: leí entero y en orden `aparato.md` 1–432 con Read. Comprobé contra paper.md: los
enunciados de las Obs. 13, 21, 22, 24, 25 y 18, de las Props. 13, 18 y 21 y de K.1 (3185–3200), las
filas O de las Props. 13, 18 y 21, el Cor. 6, las Obs. 16, 22, 24 y 25 y K.14, la lista de
Referencias y la fuente del barrido de N.1(a). No abrí ningún `.v` (las marcas se tomaron del
Apéndice O). Tampoco revisé Theocharis ni Kaldor en la fuente primaria.
