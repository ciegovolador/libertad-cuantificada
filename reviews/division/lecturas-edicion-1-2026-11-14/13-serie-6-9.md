# 13 — Serie, volúmenes 6 a 9 (lectura de edición 1)

Lector: recién llegado y árbitro hostil. Ningún archivo editado fuera de este. No se corrió `coqc`,
`check.sh` ni la suite. Las cuentas de los ejemplos se rehicieron con `python3` en el momento.

## Hallazgos

| Gravedad | Dónde | Qué dice | Qué está mal | Evidencia |
|---|---|---|---|---|
| media | `volumen-9-…md:192-194` | «ahora en dos personas que se leen una a la otra y ajustan sus matrices» | La Proposición 25 mueve los **estados** $p,e$; las matrices $M$, $W_P$, $W_E$ están fijas. Lo que se ajusta por gradiente es el juego lento del Apéndice K, que no es la Proposición 25. El anuncio describe otro objeto. | `paper.md:4352-4366` (enunciado: «estados $p,e$», «$\dot p=W_P\bar g_P$», matrices dadas); fila O `paper.md:6472`. |
| media | `volumen-9-…md:192` | «El volumen 10, *Dos jugadores, una energía libre*, junta los dos hilos» | Se anuncia como el siguiente un volumen que no existe en `manuscript/`. El lector de la edición 1 lo va a buscar. El README sí dice que falta (`README.md:33`, «Falta un volumen»). El volumen no lo dice: sólo dice que «una parte de su resultado central todavía no está demostrada». | `ls manuscript/volumen-*` da sólo 1–9; `README.md:33`; `plan-volumenes-2026-10-30.md:50`. |
| media | `volumen-6-…md:139-140` y fila `:228` | «En el ejemplo el límite propio es $\eta<2$» | La fila cita la Observación 11, que prueba sólo la **suficiencia**: converge si $\eta<\eta^*=2T/(\lvert c\rvert\lVert W_q\rVert^2\lVert W_k\rVert^2R_E^2)$, que aquí da 2. Que $\eta<2$ sea el **límite**, que para $\eta>2$ no llegue (el ejemplo $\eta=3$), no lo enuncia ningún resultado. La afirmación es cierta: el linealizado $1-\eta$ tiene módulo $\ge1$ si $\eta\ge2$, y para $\eta<2$ no hay 2-ciclo simétrico, porque haría falta $\eta=2p/\tanh p\ge2$. Pero la oración de certeza «el límite propio» no tiene fila que la respalde. | `paper.md:4659-4672` (Obs. 11: «para todo $0<\eta<\eta^*$», sin recíproca). Cuenta propia: $p\mapsto p-3\tanh p$ desde 1 da $-1{,}2848, 1{,}2885, -1{,}2877$. |
| media | `volumen-8-…md:170-171` | «agrega … un umbral explícito donde el resultado original es existencial» | Para las tres familias el umbral explícito existe sólo en la segunda: Proposición 21(iii), $\rho\sum\lvert\hat\varphi\rvert<\lvert\hat\varphi(\emptyset)\rvert$. El Corolario 6 (las separables) es existencial en el paper: «algún $T$ suficientemente grande». Y la primera familia no tiene umbral. El $\sigma<\sqrt2-1$ de `:149` es una cuenta del volumen para un ejemplo, no un resultado. | `paper.md:5976-5990` (Cor. 6, «para algún vecindario y algún $T$ suficientemente grande»); `paper.md:5936-5946` (atribución: lo cuantitativo es sólo (iii)). |
| baja | `volumen-6-…md:66-72` y `:162` | «valores que leen la clave: $V_i=W_v\,C_i$» / «se apartan de ellas menos que una tolerancia» | El Resultado 4 admite valores $V_i=C_i+\Delta_i$, que en general no son de la forma $W_vC_i$. El volumen dice que trata «un caso, con cuatro condiciones», y el Resultado 4 sale de ese caso sin avisarlo. El enunciado sí es fiel a la Observación 8. | `paper.md:4571-4580` (Obs. 8: $V_i=C_i+\Delta_i$, $\sum V_i=0$, $W_q=I_d$). |
| baja | `volumen-8-…md:106-107` | «$T^\star=\tfrac23/\ln 14\approx0{,}25$. A $T=0{,}25$ … el redondeo acierta» | Redondeado, el ejemplo parece estar en $T=T^\star$, donde la hipótesis estricta $T<T^\star$ no vale. En realidad $T^\star=0{,}2526$ y $0{,}25<T^\star$. Conviene dar $T^\star\approx0{,}253$. | Cuenta: $(2/3)/\ln14=0{,}2526$; cota $14e^{-8/3}=0{,}973$. |
| baja | `volumen-8-…md:152-155` | «la mayoría … Acierta a toda temperatura» | Oración de certeza sin fila: la tabla no tiene renglón para la mayoría. Se acredita bien a Weinberger y Shayevitz, Teorema 3.5, como hace el paper (`paper.md:6383`). En $n=3$ se comprueba a mano con la fórmula del propio volumen: $b=\tfrac\sigma2(3-\sigma^2)>0$ en $(1,1,1)$ y $\tfrac12(\sigma+\sigma^3)>0$ en $(1,1,-1)$. Podría decirlo. | `paper.md:6383`; cuenta propia. |
| baja | `volumen-7-…md:118` y fila `:208` | «$b=\sum_U\hat\varphi(U)\,\sigma^{\lvert U\rvert}\chi_U(a)=(\mathsf R_\sigma\varphi)(a)$» con la regla $c\cdot$bit (`:86-87`) | La Proposición 21 enuncia $\varphi:\{0,1\}^n\to\{-1,+1\}$. El volumen aplica la identidad a reglas con valores reales ($c$ veces el bit). Vale por linealidad, y la Observación 16 la da para una regla arbitraria. La fila de las esquinas podría citar también la Observación 16. | `paper.md:5888-5893` (Prop. 21, $\varphi$ a $\pm1$); `paper.md:4505-4507` (Obs. 16, «regla arbitraria»); fila O `paper.md:6511` (`CubeExpectationIsLinear.v`). |
| baja | fila `volumen-7-…md:214` | «4, ejemplo de la paridad → Observación 16 ⊢» | La Observación 16 no trae el ejemplo $x_1x_2$ en $(1,-1)$: el número sale de su fórmula. La cuenta es correcta: $-\tau(1-\sigma^2)\sigma=-0{,}3199$ con $\tau=1$. La fila podría decir «sale de la fórmula». | `paper.md:4503-4545`; cuenta propia. |
| baja | fila `volumen-9-…md:185` | «la medición de LifeGPT → Apéndice F.6» | La medición está en F.6.1. El ancla apunta a F.6, que es la verificación numérica de las Proposiciones 16–17. | `paper.md:2002`, `paper.md:2040`. |
| baja | `volumen-9-…md:136-137, 148` | «mediana por cabeza de entre 1,25 y 2,3» / «queda por debajo de la ventana» | Los números coinciden con el artefacto. Pero la ventana es de **medianas**: en una cabeza (capa 2, cabeza 2) el percentil 10 de fusión es $T=0{,}05$. O sea, una décima de sus celdas pierde la mitad del peso muy por debajo de la ventana y de la garantía mediana (0,257). El indicador del artefacto dice que la garantía nunca supera la fusión, celda por celda. «Enfriar no la daña» se sostiene por la exactitud, no celda por celda. | `artifacts/lifegpt_probe.json`, `melting_temperatures`: once cabezas, medianas de 1,253 a 2,303, garantías de 0,242 a 0,877, `guarantee_never_exceeds_melting` true en todas, `melting_T_p10` mínimo 0,05; exactitud 0,9984 / 1,0 / 0,999 / 0,9362 / 0,7295 / 0,6702 / 0,6732 / 0,654. |
| baja (recién llegado) | `volumen-6-…md:122-123` | «El signo es el opuesto al del volumen 5 porque … allá las reglas se movían en contra de $J$» | El volumen dice que «se puede leer solo» (`:32`), pero esta oración pide recordar la convención de signo del volumen 5. Sin eso no se entiende. | `volumen-6:32`. |
| baja (recién llegado) | `volumen-6-…md:72, 121, 131` | «una bola … cabe dentro de la figura que forman»; $W_{qv}^\top$; «velocidad geométrica» | Tres cosas se usan sin definir: «la figura que forman» (el casco convexo), la traspuesta $\top$ y «geométrica». | lectura. |
| baja (recién llegado) | `volumen-7-…md:159-165` | «fijar el bit $l$ de la consulta en $+1$ y en $-1$» | No queda claro si se fija un bit del vecindario o una coordenada de la consulta real $a$. Es lo segundo, y el $\tanh\tau$ del lado izquierdo del Resultado 4 se entiende sólo después del párrafo siguiente. | `volumen-7:162-170`. |
| baja (recién llegado) | `volumen-9-…md:90` | «sea $\mu<1$ un descuento por paso» | El volumen 6 usa $\mu$ para otra cosa en el paper (Prop. 24(iii)), y el paper llama $c_{\text{disc}}$ a este descuento. Dentro del volumen no choca. Además, «sumada sobre todos los pasos con ese descuento» incluye el paso 0 con peso 1. Eso queda claro sólo en `:101-102`. | `paper.md:5764` ($c_{\text{disc}}^k$ desde $k=0$). |

## Comprobado y correcto

- **Volumen 6.**
  - Iteración $p\leftarrow p-\tfrac14\tanh p$ desde 2: 1,759; 1,523; 1,296; 1,081; … 0,014 a los 20 pasos.
  - $F$ de 2,018 hacia $\ln2$.
  - Umbral $\tfrac12$ de la fórmula, con $\kappa=\lVert W\rVert=R_C=1$.
  - Con $\eta=1$, $p=0{,}006$ al tercer paso.
  - Con $c=+1$: 0,1249; 0,1560; 0,1947.
  - $\dot F=c\tanh^2p$.
  - Los resultados 1, 2, 3 y 5 coinciden con la Proposición 24 (i)–(iii) (`paper.md:4249-4277`).
  - Fila O de la Proposición 24: ⊢, con existencia, recursión, tiempo continuo y la parte (ii) en el estado con lazo semidefinido (`paper.md:6471`).
  - La tolerancia del Resultado 4 es el $r^*=\lambda_{\min}(\Sigma_C)/R_C$ de la Observación 8. Observación 8 ⊢ (`:6489`); Observaciones 11 y 19 ⊢.
  - Créditos con identificador, iguales a la bibliografía: Ramsauer, Geshkovski (los dos DOI), Elhage, Winston–Kolter, Bai, Friston.
- **Volumen 7.**
  - Regla 90 $=-x_1x_3$.
  - $\mathrm{Maj}=\tfrac12\sum x-\tfrac12x_1x_2x_3$.
  - $D_1$ de la regla 90 $=-x_3$; $D_1\mathrm{Maj}=\tfrac12(1-x_2x_3)$.
  - $\tau=1/(nT)$ desde claves y consulta divididas por $\sqrt n$.
  - Los resultados 2, 3 y 4 se rederivaron y coinciden con la Observación 16, «Para toda consulta real» (`paper.md:4527-4535`), ⊢ (`:6511`).
  - Proposición 16 ⊢ (`:6513`); Proposición 21 ⊢ (`:6497`).
  - O'Donnell con DOI y arXiv correctos; Gilpin; Yang et al.
- **Volumen 8.**
  - $g=\tfrac23$.
  - Los resultados 1, 2 y 3 coinciden con la Proposición 16 (i)–(iii), incluida la órbita.
  - $\sigma(0{,}25)=0{,}870$; $b(1,1,-1)=0{,}7645$.
  - La Vida da viva en 140 de 512 ($56+28+56$).
  - $x_1\mathrm{OR}$ desarrollada correctamente; falla sii $\sigma^2+2\sigma-1<0$, es decir $\sigma<\sqrt2-1$.
  - Crédito a Weinberger–Shayevitz: las Proposiciones 3.4 y 3.9 y el Teorema 3.5 coinciden con `paper.md:5936-5946, 5978, 6383`.
  - Corolario 6 ⊢ (`:6498`).
- **Volumen 9.**
  - $7e^{-20/3}=0{,}0089$.
  - $2\cdot10^4\cdot7e^{-20/3}=178{,}2$ y $2\cdot10^4\cdot7e^{-40/3}=0{,}227$.
  - Máximo posible 100.
  - $L\varepsilon=0{,}89$.
  - Los resultados 1, 2 y 3 coinciden con la Proposición 17(ii), la Proposición 18 (cada celda sortea por separado, descuento desde $k=0$) y la Observación 20. Todas ⊢ (`:6505`, `:6513-6514`).
  - La tabla de exactitud y las ventanas 1,25–2,3 y 0,24–0,88 coinciden con el JSON.
  - Créditos con identificador: Ferns, Larsen–Skou, Berkovich–Buehler.
- **Marcas.** Ninguna marca de las cuatro tablas es más fuerte que su fila del Apéndice O.

## Cobertura

Leí enteros y en orden `volumen-6`, `volumen-7`, `volumen-8` y `volumen-9`, más las §9 y «Lo que sigue» del volumen 5.

Del paper leí:
- Proposición 24 con su demostración;
- Observaciones 8, 11, 16 y 20;
- Proposiciones 16, 17, 18 y 21, y el Corolario 6;
- la atribución a Weinberger–Shayevitz y `paper.md:6362-6392`;
- F.6.1;
- el enunciado de la Proposición 25;
- las filas del Apéndice O de cada resultado citado;
- las entradas bibliográficas.

No leí los `.v`: las filas del Apéndice O se tomaron como dicen.
