src: revisión independiente en tres frentes (tres agentes opus sin contexto de la sesión,
  skill `deep-review-pass`, 2026-09-02), a pedido de "full paper review... ruthless
  rigorous top math journal review" + "look for improvement opportunities to synthesize".
title: Revisión ruthless 2026-09-02 — un error matemático real (Proposición 11(i-bis)),
  una definición colgante, y cinco resultados que son uno solo.
o/: Claude Code (sesión 2026-09-02)
coq: no aplica todavía — ningún hallazgo de esta revisión está mecanizado; el P0 de abajo
  NO está en Coq (verificado: grep en ambos bloques, nada prueba (i-bis)).

# Revisión ruthless 2026-09-02: rigor, legibilidad, síntesis

Tres referees independientes, ninguno con contexto de las ~10 rondas de auditoría
previas del mismo día. Cada hallazgo abajo lleva **estado de verificación explícito**:
este proyecto ya aprendió que una revisión puede estar construida sobre líneas obsoletas
o describir mal un archivo (`deep-review-pass` paso 6), y esta ronda lo confirmó otra vez
—un hallazgo resultó falso positivo justamente porque se verificó—.

## P0-1 — VERIFICADO: Proposición 11(i-bis) es falsa, y el paper ya se contradice solo

`manuscript/paper.md` línea 4027 (Apéndice L.2) afirma:

> *(i-bis)* Más aún, los bloques diagonales $\Sigma_{PP},\Sigma_{EE}$ son también
> simétricos (mismo argumento que (i): $J_{XX}=H_{XX}+\Sigma_{XX}$ con $J_{XX}$ Hessiano
> total de $\mathcal{F}_X$ —simétrico por Clairaut/Schwarz—...). Toda la parte
> antisimétrica de $J$ reside en el bloque cruzado (...): la Reina Roja de reglas exige,
> siempre, retroalimentación entre jugadores, nunca de un jugador sobre sí mismo.

**El error**: $J_{XX}$ **no** es el Hessiano total de $\mathcal F_X$. El propio Lema 2(ii)
(línea 2739) lo define como
$J_{XX} = \nabla^2_{\theta_X\theta_X}\mathcal F_X + \nabla^2_{\theta_X x}\mathcal F_X\,\partial_{\theta_X}x^*$
—el Jacobiano del gradiente **miope**, no un Hessiano—, y la línea 2742 dice
explícitamente lo contrario de (i-bis):

> En general $J$ **no es simétrico**: ni los bloques cruzados son transpuestos mutuos,
> **ni los diagonales son simétricos** (el término de sensibilidad no lo es).

O sea: Lema 2(ii) y Proposición 11(i-bis) se contradicen **dentro del mismo paper**, y
Lema 2 nombra exactamente el término que rompe la simetría (el de sensibilidad, que es
justamente el que la Proposición 6(iii) señala como lo que el algoritmo miope omite).
Clairaut no aplica a $J_{XX}$.

Contraejemplo del referee (no re-verificado a mano, pero el argumento estructural de
arriba basta por sí solo): $n=1$, $m_P=2$, $\mathcal F_P(x;\theta)=x(\theta_1+2\theta_2)$,
$F(x;\theta)=\tfrac12x+\tfrac12\theta_{P,1}$, luego $x^*=\theta_{P,1}$ y
$\Sigma_{PP}=\binom{1}{2}(1,0)$, no simétrica. La "Verificación" LQ que sigue a (i-bis) en
el paper **no puede** detectar esto: ahí $m_P=m_E=1$ y los bloques diagonales son
escalares (todo escalar es simétrico).

**Alcance del daño**: (i), (ii), (iii) de la Proposición 11 están bien. Lo que cae es
(i-bis) y su corolario retórico "nunca de un jugador sobre sí mismo". Verificado que **no
está mecanizado** (grep en ambos bloques Coq: nada prueba (i-bis)), así que no arrastra
ningún archivo `.v`.

**Prescripción**: borrar (i-bis) y la conclusión que cuelga de ella, o rebajarla a
conjetura con el caso LQ declarado como único testigo —y en ese caso decir explícitamente
que el testigo es escalar y por lo tanto no discrimina—.

## P0-2 — VERIFICADO: se cita una definición que no existe

Línea 2497: "*exactamente la cantidad que §4.4 define por construcción
($|\lambda|:=\lambda'-\mu'$)*". **Verificado**: §4.4 (líneas 601–652) no contiene ninguna
ocurrencia de $\lambda'$. Peor, Apéndice A línea 1316 dice lo contrario de frente:
"*$\lambda'$ no es un hecho espectral (§4.1) ... ninguna identidad entre ambos se prueba
aquí*". Hallado independientemente por dos de los tres referees.

**Prescripción**: o §4.4 define la cantidad de verdad, o §4.6/Apéndice J deja de decir
"define por construcción" y presenta $|\lambda|\approx\lambda'-\mu'$ como lo que es —una
regresión empírica sobre el instrumento, no una identidad—.

## P1 — REPORTADOS, NO VERIFICADOS POR MÍ TODAVÍA

Marcados así a propósito: son de los referees, y no los comprobé contra el archivo vivo.
Verificar **antes** de tocar nada (mismo paso 6 que atrapó el falso positivo de abajo).

1. §2.2 declara $\lambda',\mu'\in[0,1]$ pero Apéndice J barre hasta 2.0 y 1.8 — con
   $\lambda'>1$ la actualización es extrapolación, no la mezcla convexa que §2.2 describe.
2. Observación 11 marcada **⊢** mientras su archivo Coq importa como `Hypothesis`
   Baillon–Haddad, Opial **y** la mitad de existencia de la estabilidad rápida — el patrón de **◐** según
   el criterio que el propio paper aplica al Teorema 1.
3. La fila del Teorema 1 en §6.4 podría subdeclarar el hueco: el paso
   linealización→no lineal de K.17 no estaría mecanizado.
4. Apéndice C líneas 1613–1617: se iguala $\mathrm{Cov}_w(V,C)$ ($d\times d$) con
   $\mathrm{Var}_w(V)$ (escalar). Faltarían trazas en ambos lados.
5. Legibilidad: ~12 narraciones de cobertura Coq fuera de §6.4 (§XII), "(K.4, cuarto
   aviso)" repetido 9× (§IX), colisión dura del símbolo $A$ en 3257–3275 (matrices de capa
   rápida vs. parte antisimétrica de $J$, en el mismo párrafo).
6. Diez resultados nombrados pero sin numerar —incluidos **dos `Teorema`s más** en K.14—
   invisibles para la partición de §6.4, que sólo cubre "resultados numerados".

## Falso positivo atrapado (por qué el paso 6 de la skill existe)

Un referee reportó que §6.4 miente en el conteo: "dice 96 teorías/23094 líneas, el real es
97/23306". **Falso**: 97/23306 es el directorio `coq/theories/` completo; 96/23094 es
`coq/_CoqProject`, o sea lo que efectivamente compila. La diferencia es
`SatiatedDelayLyapunovK2.v`, excluido a propósito. El paper está bien. Se atrapó sólo
porque ese mismo número se había verificado en vivo horas antes, en la auditoría
full-project del mismo día.

Segundo semi-falso-positivo, más matizado: los tres avisos de numeración (Apéndice H,
Apéndice K, Apéndice M) que se agregaron ese mismo día fueron marcados como violación de
§XIII ("si el texto tiene que explicarle al lector cómo está numerado, la numeración ya
falló"). Es una lectura justa de la guía. Pero la alternativa —renumerar— rompería 150+
citas externas en `sources/` y `NUCLEO.md`, que es exactamente por lo que se eligió el
aviso. **Decisión pendiente del usuario**, no se revierte unilateralmente.

## Síntesis — la oportunidad grande (referee 3)

**Cinco resultados son un solo enunciado.** Observación 7 ($R=2$), Observación 9 ($R$
general), Observación 11/11bis (rama saciada), la nota de multiplicidad a $R\ge3$, y
Observación 8 (perturbación) **todas** se reducen al signo de
$\mathrm{Cov}_w(V,C)\,W_q$.

**Verificado**: la Observación 9 ya dice de sí misma "*la misma fórmula que usa la
Observación 10 más abajo*" —el paper nota el parentesco localmente y no lo factoriza—, y
del lado Coq hay **siete** archivos corriendo el mismo argumento
(`FluctuationDissipation{,GeneralDim,GeneralDirection}.v`,
`AttentionStabilityExactCriterionN2.v`, `PsdRepeller.v`, `SatiatedBranchExpansive.v`,
`NearTiedLineLocalStability.v` — todos existen, verificado).

El enunciado unificador: *en un punto fijo $p^*$, la recursión es localmente asintóticamente
estable sii $\mathrm{spec}(I+(\eta/T)\mathrm{Cov}_{w(p^*)}(V,C)W_q)$ cae en el disco
unidad; suficiente: parte simétrica de $\mathrm{Cov}_w(V,C)W_q$ definida negativa y
$0<\eta<2T/\|\cdot\|$.* Las cinco observaciones pasan a ser filas de una tabla (qué
familia de $V$, qué definitud, qué conclusión).

**Por qué vale la pena y no es cosmético**: reformula el problema abierto central del
paper en una línea —*la estabilidad rápida para el campo libre = ¿para qué familias de $V$ es la parte
simétrica de $\mathrm{Cov}_w(V,C)W_q$ definida negativa en un punto fijo, y globalmente?*—
que es exactamente lo que §5 ítem 1(b) hoy gasta un párrafo en rodear. **No necesita
matemática nueva** para la parte local.

**Salvedad que debe sobrevivir a la fusión**: la conclusión **global** de Observación 11
necesita convexidad (Baillon–Haddad), no el criterio local. El enunciado unificado tiene
que ser explícitamente local, con la mejora global como cláusula aparte, disponible sólo
en la rama gradiente.

Otras tres fusiones propuestas, menores pero reales: (a) un lema de módulo de "masa fuera
de blanco" que subsume 4 cotas de decaimiento (Prop 16(ii), 17(ii), Obs 12, $H(w)\to0$);
(b) Definiciones 10 y 11 son la misma construcción $uv=\langle u,v\rangle+u\wedge v$ en el
mismo $\mathrm{Cl}(d,0)$ —y `BivectorLagrange.v` ya carga las dos—; (c) $\det(S+A)=\det
S+\|B_A\|^2$ enunciado tres veces (Prop 12, Prop 14(i), nota continuo/discreto).

Y el inverso: **Observación 11bis hace demasiado** —cuatro afirmaciones en tres niveles
epistémicos, incluida una contracción de Lyapunov no lineal que depende de una hipótesis
importada ($\varepsilon$) enterrada a mitad de párrafo—. §5 ítem 1(b) y la Conclusión de
K.13 la citan como si fuera un solo estado; no lo es. Partir en 11bis (linealizado,
incondicional) / 11ter (dinámica real, condicional) / lema negativo aparte.

## Plan de acción, por orden

**Fase 1 — los dos P0 (verificados, bajo riesgo, sin cirugía estructural)**
1. Proposición 11(i-bis): borrar o rebajar a conjetura con el testigo LQ declarado escalar.
   Revisar qué más en el paper cuelga de "nunca de un jugador sobre sí mismo".
2. Línea 2497: arreglar la cita colgante a §4.4 (definir de verdad, o rebajar a relación
   empírica). Revisar si hay más sitios con la misma frase.

**Fase 2 — verificar y luego arreglar los P1** (paso 6 primero, siempre)
Los seis de arriba, empezando por el estado ⊢/◐ de Observación 11, que es una afirmación
de mecanización desalineada con el propio criterio del paper.

**Fase 3 — síntesis del criterio de covarianza** (la de mayor valor, y la más invasiva)
Requiere autorización explícita: toca Apéndice K.13 entero y §5 ítem 1(b). Hacer sólo
después de que las fases 1–2 estén commiteadas y verificadas, nunca en el mismo pase —
esta sesión ya vio tres veces que un pase de correcciones introduce sus propios bugs.

**Fase 4 — fusiones menores y el split de 11bis**, si la fase 3 sale limpia.

## Qué NO se propuso, a propósito

El referee de síntesis descartó explícitamente cuatro parecidos superficiales
(dócil/salvaje $m=2$ vs $m\ge3$; $J=S_J+A$ aplicado a tres objetos distintos; H.10 vs
"generación afín" de Obs 11; Gronwall discreto de K.14) por contrivados —el paper ya
explica por qué son mecanismos distintos—. Se registra para que una sesión futura no los
vuelva a proponer.
