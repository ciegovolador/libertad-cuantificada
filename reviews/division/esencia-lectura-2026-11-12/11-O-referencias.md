# Tramo 11: Apéndice O, referencias, material suplementario

**Cobertura**: leídas enteras, en orden, con Read, las líneas 7438–7841 de `manuscript/paper.md`
(Apéndice O, Referencias, Material suplementario). Antes: el brief entero, el borrador de origen
(`git show af11d5a:manuscript/paper.md`) entero y las líneas 1–128 del paper. Las referencias se
cruzaron por script contra las líneas 1–7562 y 7754–7841 (apellido y año); los casos dudosos se
leyeron a mano. Los conteos son de `split()` en Python.

Peso del tramo: 14.846 palabras. Apéndice O, 9.896 (O.1: 487; las 72 filas: 9.188). Referencias,
4.215. Material suplementario, 733.

## 1. Señal

Las filas que sostienen una raíz suman 1.567 palabras en 18 filas. Son las más cortas del ledger.

- **respuesta**: 7485, Definiciones 1–4. 7503, el umbral $\gamma=1$: «la resta de la Definición 3
  es lo que fuerza la conmensurabilidad». Es el $1-\beta$ del origen, con unidades.
- **medir**: 7490 y 7491 (Proposición 2 con ruido, Corolario 8), el test de dos niveles del origen.
  7526 (Proposición 5): «da la misma observación para toda matriz $G$». Es «no se siente; se
  mide», en forma vectorial. 7504: «sondear $\gamma$; reducir si $\ge1$», el «cambiar el juego».
- **seguir-jugando**: 7538 (Definición 5, la tricotomía de continuación), 7547 (Proposición 4),
  7507 (la libertad-de-meta sola es degenerada: hace falta la segunda).
- **identidad-cultura**: 7506 ($\gamma R_0^2=\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$), 7517 y
  7545 (el $R_0$ de la cultura), 7513 (Proposición 22, identidad compartida).
- **patron-persona**: 7543 (Proposición 1, el puente al Juego de la Vida).
- **lewin**: sólo en las referencias 101–102 (7665–7666) y en 7767, «el *Lewin-former*».

Las diez referencias del origen sobreviven todas: Lewin 1936 y 1943, Isaacs, Richardson, Kaldor,
Van Valen, Dawkins–Krebs, Feldbaum, Wald, Vaswani.

## 2. Texto sobre el texto

- 7468–7471 (52 palabras): «Cómo leer la tercera columna». Promete inventario «en una línea». Las
  filas lo desmienten: mediana 82 palabras, la del Teorema 1 tiene 707. No es hogar de nada.
- 7478–7481 (60): «Este apéndice es una partición». Afirma una propiedad del ledger que una
  guarda ya verifica. Hogar único de la regla de partición dentro del paper; se puede acortar.
- 7443–7449 (100): define las marcas y las contrasta con el eje E. §1, líneas 120–123, ya dice qué
  significan ⊢, ◐ y ∅.
- 7454–7455: «"Cero `Admitted`" no es, por sí solo, la medida de confianza, y conviene decir...».
  Anuncia lo que sigue en vez de decirlo.
- 7558–7559 (17): puntero al Material suplementario. Repite el final de 7524 y la línea 7761.
- 7756–7759 (52): «el único lugar del documento donde se nombran rutas». Describe el documento.
  Lo exige STYLE_GUIDE §VIII; basta media frase.

## 3. Punteros que no ganan su lugar

- 7508: cuatro «fila propia» en una celda (Proposiciones 24, 25, Observación 11).
- 7524: «(fila de la Proposición 23, K.6)» dos veces, más «fila de la ley reducida», más K.4 tres
  veces. La celda remite a otras filas para lo mismo que repite.
- 7540: remite a Proposición 24(iv), Proposición 25, Proposición 23 y K.1 dentro de un inciso.

## 4. Repetición

Cada una con sus hipótesis, para cruzar con otros tramos.

- *Weight decay* en la instancia escalar: origen $\mu I$; en $u^*$, silla con autovalores
  $\pm2\mu$, $\mp2u^*(1-\mu^2)$. Aparece en 7524 (206 palabras) y en 7534; vive en K.4.
- Regla nula con *weight decay*: único estacionario sobre $F$ con $W_v$ inyectiva, $J=\mu I$;
  Teorema 1(i) sólo si $c_Pc_E<0$. En 7524 y en 7514.
- Equilibrio rápido con $W_v$ inyectiva: existe syss el origen está en el casco convexo; el
  conjunto no depende de $W_v$. 7508; ya en 3844, 5522, 7208, 7219.
- Margen de recolección: brecha $\Delta$ sobre $m$ rivales, $w_{i^\star}\ge1/(1+me^{-\Delta/T})$.
  7543 y 7544.
- Tasa contra multiplicador: logística con $a,m,\eta>0$, multiplicadores espejo alrededor de 1,
  $R_0$ invariante al reloj. 7517 y 7545.
- Frontera $ac=1$ del caso bilateral lineal: punto fijo syss $aku+kv=0$. 7525 y 7546, casi igual.
- Acotación casi segura lenta, falsa sin regularizar: dos veces dentro de 7524.
- Censos de K.6: 14 249 y 3885 sorteos (7514; ya en 4341–4342), 56 rayos (7514; 4292), 300
  configuraciones (7509; 4390), 48 mediciones (7513; 5616), *small-gain* 24/24 y 4/24 (7524; 6944).
- Corolario 6, instancia Regla 30 a $T=2$: 7537 y 7812–7815.

## 5. Frases que no ganan su lugar

- Celdas que re-argumentan la prueba: 7508 («los pesos *softmax* son estrictamente positivos,
  luego»; «la unicidad porque»); 7510 («de $e^x\ge1+x$»); 7511 (el producto cruzado con $c=5$);
  7550 (la bilinealidad «no se toma por construcción: está demostrada»).
- Historia del proceso: 7510 «ya no es premisa»; 7533 «deja de ser hipótesis»; 7536 «no en una
  instancia»; 7493 y 7511 «no es decorativa»; 7506 «podar la hipótesis rompe la compilación».
- Contabilidad de archivo: 7515 «19 `Qed`, 0 `Admitted`»; 7546 «36 `Qed`... ambos toolchains».
- Suplementario 7799–7801: «reutilizando... que ya tenía, para otro propósito».
- Cadencia: 7452–7459 es un párrafo de 310 palabras. Las celdas de 7524, 7514, 7510, 7508 y 7511
  superan las 400.

## 6. Peso

- Tesis: 18 filas, 1.567 palabras (17 % de las filas).
- Segundo hilo, juego lento y estabilidad rápida: 13 filas, 4.423 palabras (48 %). Sólo el
  Teorema 1 y la Proposición 23 suman 1.380.
- A ninguno: los censos numéricos dentro de un ledger de mecanización, la historia de
  hipótesis, los conteos de `Qed`. Es el candidato más fuerte a salir.
- Orden de las filas: no es el de la numeración. Las Definiciones 5–9 están en 7538–7542, la
  Proposición 1 en 7543, la 3(ii) en 7546, la 4 en 7547. Es sedimento: cada fila entró donde cayó.
  La Proposición 5, el «se mide» del origen, queda enterrada en 7526.
- Referencias: todas citadas. Ninguna de las 188 carece de cita en el cuerpo o los apéndices.
  Las que sólo cuelgan de una cita periférica van a la síntesis: Rumsfeld y Luft (2753–2754),
  Gödel, Plomp y Sethares (7294–7296), Weco, Bostrom, Chalmers, Yudkowsky, Omohundro y
  Schmidhuber (1338–1373). Se juzgan en los tramos 02, 05 y 10, donde viven sus citas.

## 7. Lo que falta

- O.1 no dice qué filas llevan la tesis. Quien busca si «la libertad se mide» está mecanizada
  recorre 40 filas de juego lento antes de la Proposición 5.
- Lewin no aparece en el ledger. Es correcto (la Definición 1 lo formaliza), pero la fila 7485
  podría nombrar $B=f(P,E)$ en tres palabras.
- La imagen del cierre no tiene lugar aquí, y está bien.

## 8. Propuestas de corte

Palabras hoy → después, de la celda «Detalle» de la fila (o del tramo indicado). Lo que sale va a la fila o al apéndice indicado, o ya vive allí.

| Línea | Qué | Hoy → después | A dónde |
|---|---|---|---|
| 7443–7449 | marcas y eje E | 100 → 45 | §1 ya las define |
| 7452–7459 | axiomas; partir en dos, sin el anuncio | 310 → 260 | — |
| 7468–7471 | «Cómo leer la tercera columna» | 52 → 0 | — |
| 7473–7481 | marca en definiciones + partición | 116 → 60 | guarda de partición |
| 7558–7559 | puntero al suplementario | 17 → 0 | 7761 |
| 7524 | *weight decay*, *small-gain*, repetición final | 707 → 456 | 7534, 6944, K.4 |
| 7514 | censos «Medido» y prueba fuera de Coq | 673 → 544 | K.6 (4292, 4341) |
| 7508 | argumento, reparto, «No cierra» | 464 → 258 | K.13 (5522), N (7208) |
| 7509 | censo de 300 configuraciones | 133 → 111 | 4390 |
| 7510 | derivaciones, «ya no es premisa» | 466 → 431 | K.6 |
| 7511 | reciprocidad y simetría re-argumentadas | 432 → 390 | K.6 |
| 7550 | alcance retórico, validación | 312 → 190 | 2403, 5337 |
| 7515 | «Sobre $F$ mismo», conteo de `Qed` | 291 → 238 | 7514 |
| 7525, 7546 | frontera $ac=1$ duplicada; conteo de `Qed` | 168 → 131 | 7546 |
| 7543 | margen de recolección | 173 → 127 | fila 7544 |
| 7517 | tasa contra multiplicador | 96 → 53 | fila 7545 |
| 7493, 7506, 7533 | historia y «no decorativa» (tramos de 23, 13 y 48) | 84 → 33 | — |
| 7756–7759 | presentación del suplementario | 52 → 30 | — |
| 7799–7801 | «reutilizando... otro propósito» | 22 → 0 | — |
| 7812–7815 | instancia Regla 30 repetida | 28 → 0 | fila 7537 |

Total: unas **1.339 palabras** menos, el 9 % del tramo y el 13 % del Apéndice O.

Además, sin cambio de palabras: ordenar las filas por número de resultado, o abrir O.2 con las 18
filas de la tesis. Y separar «Archivos:» con punto donde está pegado (7492–7502).

Advertencia de hogar único: los números de la Proposición 23(vi) («30 de 30», «400 rectas», 7512)
sólo viven en el ledger. No se propone cortarlos; si se cortan, antes pasan a K.6, cerca de 4220.

## Aplicado (2026-11-13)

Verificado contra el texto vigente (las líneas de arriba estaban corridas en unas 480). Copia previa:
`paper-before-11.md` en el scratchpad de la sesión. Guardas de APLICAR.md más
`test_coq_restated_hypotheses.py` y `test_coq_header_qed_counts.py`: 150 verdes tras cada lote.
Total medido con `split()`: **924 palabras** menos en `paper.md` (Apéndice O al final: 14 856 → 13 921).

| Propuesta | Decisión | Razón | Palabras |
|---|---|---|---|
| 7443–7449, marcas y eje E | aplicar | el contraste con el eje E ya vive en E.3 («Es otro eje…») y §1 define las marcas; queda la definición de ◐ con su eslabón nombrado | −57 |
| 7452–7459, axiomas | aplicar | sin el anuncio «conviene decir»; partido en tres párrafos, nada cortado de contenido | −12 |
| 7468–7471, «Cómo leer la tercera columna» | aplicar | describe el ledger; sin usos | −52 |
| 7473–7481, marca en definiciones y partición | aplicar | acortado; la frase «partición sobre los resultados numerados» se conserva porque `analysis/counts.py` y `test_coq_table_drift.py` anclan en ella | −32 |
| 7558–7559, puntero al suplementario | aplicar | el suplementario ya nombra el Apéndice O; también cae el puntero gemelo al final de la fila del Teorema 1 | −17 |
| 7524, Teorema 1 | aplicar en parte | sale la silla de *weight decay* re-explicada (vive en K.4, 3155–3176, y en la fila de la ley reducida, con sus autovalores) y la frase final duplicada; **se queda** el *small-gain* 24/24 y 4/24, porque la tabla de K.13 cita «(4/24, Apéndice O)», y Horn y Johnson, citada sólo aquí; se repuso «reglas que divergen en la instancia escalar», que K.4 (3447) atribuye al Apéndice O | −140 |
| 7514, Proposición 23 | aplicar | censos de 14 249/3885/1295 y de 56 rayos ya en K.6 (4096, 4146); prueba del Nash miope re-argumentada; el testigo $46(91/92)^t$ se queda (hogar único) | −99 |
| 7508, existencia del equilibrio rápido | aplicar | argumento de la prueba, «reparto» y consecuencia para la Observación 11 ya en K.13 (5238–5247); se quedan el modo de fallo por **ausencia** (citado por la tabla de K.12), el canal de valor con sus teoremas y el «No cierra» con su alcance entero | −150 |
| 7509, atención y energía libre | mover y cortar | 300 configuraciones, $3\cdot10^{-11}$ y 1495 ya en K.6; los pesos idénticos hasta $3\cdot10^{-17}$ sólo vivían aquí y pasaron a K.6 | −22 (+11 en K.6) |
| 7510, Proposición 24 | aplicar | derivaciones de las desigualdades y «ya no es premisa» | −15 |
| 7511, Proposición 25 | aplicar en parte | «porque el encuentro es un logit…» vive en 4919; el testigo $c=5$ y el contraejemplo de lazos no simétricos son hogar único y se quedan, sin «no es decorativa» | −15 |
| 7550, Observación 16 | aplicar | validación numérica en 5063; énfasis retórico; los dos eslabones y sus archivos se quedan | −95 |
| 7515, K.1 | aplicar | la cadena re-argumentada vive en K.1 (3642–3669); «19 `Qed`»; «Sobre $F$ mismo» reducido a una frase que guarda la salvedad «medido, no demostrado» | −62 |
| 7525 y 7546, frontera $ac=1$ | aplicar | la frontera queda sólo en la fila de la Proposición 3(ii), que recibe el testigo $(0,ku)$; sale «36 `Qed`, ambos toolchains» | −20 |
| 7543, margen de recolección | aplicar | la cota y la condición $T\ln m\le\Delta$ son la fila de la Observación 20; se queda la copia salvo $(1-w_{i^\star})D$ | −10 |
| 7517, tasa contra multiplicador | aplicar | es la fila de la Observación 21 | −39 |
| 7493, 7506, 7533, historia | aplicar | «no es decorativa», «podar rompe la compilación», «deja de ser hipótesis» | −35 |
| 7756–7759, presentación del suplementario | aplicar | media frase; la excepción de las Figuras 1 y 2 se queda | −17 |
| 7799–7801, «reutilizando…» | aplicar en parte | la ruta se queda (regla: toda ruta del suplementario permanece) | −8 |
| 7812–7815, Regla 30 | aplicar en parte | las dos rutas se quedan; sale la prosa que repite la fila del Corolario 6 | −21 |
| (extra) Proposición 22, 48 mediciones | aplicar | el censo vive en §5 (5383); la salvedad ∅ se queda | −13 |
| (extra) Proposición 21, «no en una instancia» | aplicar | historia | −4 |
| (extra) «Archivos:» pegado | aplicar | punto antes de «Archivos:» en 23 celdas; sin cambio de palabras | 0 |
| Ordenar las filas por número / abrir O.2 con las filas de la tesis | rechazar | el encargo prohíbe reordenar: `counts.py` y las guardas cuentan y recorren las filas | 0 |
| Nombrar $B=f(P,E)$ en la fila de las Definiciones 1–4 | diferir | es un añadido, no un corte; a decidir con el tramo de §1 | 0 |
| 7540, punteros de la Definición 7 | diferir | cada puntero lleva una salvedad (instancia demostrada fuera de Coq, Lyapunov sin norma); no se tocó | 0 |
| Referencias | sin cambio | ninguna sin cita; no se quita ninguna | 0 |

Auditoría de pérdida por oraciones: 39 trozos. Reformulados o acortados: las marcas, «Cero `Admitted`»,
las definiciones, $c=5$, (ii) de la Proposición 23, K.14, la Regla 30. Duplicados con destino verificado:
la silla de *weight decay* (K.4 y la fila de la ley reducida), la consecuencia para la Observación 11
(K.13), 56 rayos (K.6), la validación de la Observación 16 (5063), la frontera $ac=1$ (fila de la 3(ii)).
Pruebas re-argumentadas: la unicidad por $\sum_ia_ib_i(e^{b_i}-1)$, la condición de primer orden. Texto sobre
el texto: «Cómo leer», punteros al suplementario. **Pérdida real, restaurada**: la divergencia de las reglas
en la instancia escalar, que K.4 dice mecanizada «Apéndice O». Ninguna afirmación falsa.
