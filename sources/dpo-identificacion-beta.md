src: síntesis
title: DPO (Rafailov et al. 2023) como instancia estructural del objeto de atención;
    reward hacking como régimen de escape
o/: manuscript/paper.md Apéndice H.13, relocalizado desde el cuerpo (2026-07-31, ver
    reviews/ para el audit que lo motivó); trasfondo crudo en sources/dpo.md

## La forma cerrada

Rafailov et al. (2023) elimina el modelo de recompensa explícito de RLHF mostrando que la
política óptima tiene una forma cerrada cuya recompensa implícita es
$r(x,y)=\beta\log\frac{\pi_\theta(y\mid x)}{\pi_{\text{ref}}(y\mid x)}+\beta\log Z(x)$: un
log-cociente de verosimilitudes contra una política de referencia fija, escalado por el
parámetro inverso de temperatura $\beta$.

Estructuralmente, $\beta$ juega el mismo papel que la temperatura $T$ de la Definición 1:
controla cuán abrupta es la respuesta del sistema a una diferencia de puntaje entre
alternativas, con $\beta\to\infty$ análogo a $T\to0$ (colapso a la alternativa preferida)
y $\beta\to0$ análogo a $T\to\infty$ (indiferencia). La identificación es sólo estructural
(`~`), no una equivalencia formal: DPO no tiene un segundo jugador que reescribe reglas,
y $\pi_{\text{ref}}$ es un ancla fija, no un entorno acoplado en el sentido de la
Definición 1.

## Donde la analogía sí es concreta: los modos de fallo

La política de referencia $\pi_{\text{ref}}$ actúa como el único mecanismo que evita que
la optimización se aleje sin límite del comportamiento inicial; cuando el entrenamiento se
empuja agresivamente más allá de ese ancla, el modelo explota los márgenes matemáticos de
la función de pérdida y degrada — el mismo patrón cualitativo que el régimen de escape
($|\lambda|\to\infty$, §5): sin un término que acote la amplificación, el sistema crece
sin control hasta romper la coherencia que se supone debía preservar.

Los otros modos reportados — sesgo de longitud, complacencia (*sycophancy*), estilo sobre
sustancia — son, bajo esta lectura, instancias del mismo problema de no-identificabilidad
que la Observación 2 formaliza: el proceso de optimización sólo tiene acceso al margen de
preferencia observado (el análogo de medir $u(v)$ a $v$ casi constante), no al objetivo
verdadero (ayuda real, corrección factual), y sin variar deliberadamente qué se mide — la
misma condición de excitación persistente que la Proposición 1 exige para estimar $\gamma$
— el sistema optimiza la proxy en vez del objetivo sin que haya forma interna de notar la
diferencia.

## Falta para ser resultado

(i) verificar si $\beta$ mapea *exactamente* a $\gamma$, a $T$, o a ninguno de los dos —
hoy es sólo un paralelismo de rol (parámetro que ancla/escala la respuesta a una
diferencia de puntaje), no una identidad algebraica derivada de las Definiciones 1–4; (ii)
si el mapeo (i) se estableciera, la tricotomía cerrada de la Proposición 7 predeciría un
umbral exacto de $\beta$ para la aparición de sobre-optimización en una instancia de
juguete de DPO — no intentado aquí; (iii) el marco de este paper no tiene, todavía, un
objeto que corresponda al conjunto de datos de preferencias en sí — el sesgo de longitud y
la complacencia son propiedades del *dataset*, no sólo de la dinámica de optimización, y
ninguna Definición 1–4 actual modela esa entrada.
