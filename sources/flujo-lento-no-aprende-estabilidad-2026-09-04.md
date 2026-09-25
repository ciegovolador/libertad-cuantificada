# El juego lento no puede aprender a ser estable

Fecha: 2026-09-04. Estado: `coq/theories/SlowFlowCannotLearnStability.v`, 7 resultados,
0 `Admitted`, `check.sh` código 0.

## Cómo apareció

Aplicando la regla registrada unas horas antes —*releer qué afirma el paper **sobre** los
objetos con los que se viene trabajando, en vez de seguir trabajándolos*— esta vez a $W_v$.

El paper ya tenía la pieza que faltaba, probada y a la vista:

> **Observación 5 ($W_v$ no aprende de $\mathcal F$).** En la instancia de atención, $Z_X$
> no contiene $W_v^X$; por lo tanto $\nabla_{W_v^X}\mathcal F_X=0$ y el flujo lento deja
> $W_v$ intacto. La sorpresa reescribe cómo el jugador consulta y gatea ($W_q,W_k$), no lo
> que devuelve ($W_v$). *(Verificación: Apéndice G.7.)*

Y del otro lado, el criterio del canal de valor
([`canal-valor-coherente-vs-local-2026-09-03.md`](canal-valor-coherente-vs-local-2026-09-03.md)):
la región *small-gain* del mapa acoplado es no vacía si y sólo si
$$|1-\lambda'| + \eta\,|W_v| < 1.$$

Los dos resultados llevaban meses y horas respectivamente en el repositorio. Nadie los había
puesto uno al lado del otro.

## El resultado

**El único parámetro que decide si el juego acoplado se estabiliza es exactamente el único
que el aprendizaje no puede tocar.**

`estabilidad_invariante_bajo_flujo_lento`: tras $n$ pasos del juego lento, la regla cumple el
criterio si y sólo si lo cumplía al empezar. Los dos corolarios dicen lo mismo en cada
dirección: un juego inestable no puede aprender a estabilizarse, y uno estable no puede
desestabilizarse aprendiendo.

`estable_solo_depende_de_Wv`: dos reglas con el mismo paso de valor son indistinguibles para
el criterio, por distintos que sean sus $W_q,W_k$. El flujo lento se desplaza dentro de una
rebanada $W_v=\text{const}$, y esa rebanada está **entera dentro o entera fuera** de la
región estable.

## Qué significa

Un jugador puede aprender **qué** mirar y **cómo** filtrarlo; no puede aprender **cuánto** lo
mueve lo que ve. La sorpresa reescribe el enrutamiento, no el paso de valor. Y como es el
paso de valor el que fija el acoplamiento —y por lo tanto la estabilidad—, la estabilidad de
la relación queda decidida en la **inicialización**.

Para la estabilidad rápida esto dice algo operativo: **dónde no buscar**. La estabilidad rápida postula un abierto $\Theta_0$
de reglas donde la capa rápida es estable; lo que se prueba acá es que ese abierto no se
alcanza aprendiendo desde afuera. La trayectoria del aprendizaje no cruza la frontera.

Y le da un peso nuevo a una frase que la Observación 5 ya traía: *«Mover $W_v$ exige otro
objetivo (p. ej. un error de predicción completo); queda declarado»*. Ese cambio de objetivo
no es un refinamiento opcional del modelo — es la **única** vía por la que el aprendizaje
podría alterar la estabilidad del juego.

## Alcance honesto

- $\Theta$ y el paso lento son **abstractos**, y la Observación 5 entra como **hipótesis**
  ($W_v(\text{slow}\,\theta)=W_v(\theta)$). No se re-demuestra aquí: se demuestra en G.7. Lo
  que este archivo aporta es la **composición**, no ninguna de las dos mitades.
- El criterio usado es el del régimen de pesos uniformes con perturbación coherente, donde
  $|W_v|$ es la constante óptima. **Fuera de ese régimen** hay que sumar el término de
  enrutamiento $K/T^2$, que **sí** depende de $W_q,W_k,T$ y por lo tanto **sí** se mueve con
  el flujo lento. La invariancia es exacta para el criterio del canal de valor y aproximada
  a $T$ finita. Este matiz no debe omitirse al citar el resultado: sin él, se lee como una
  imposibilidad más fuerte de lo que es.
- Escalar y con teachers congelados: hereda el alcance de la cadena.

## Qué abre

La pregunta interesante deja de ser «¿cómo se estabiliza el juego?» y pasa a ser **«¿qué
objetivo movería $W_v$, y en qué dirección?»**. La Observación 5 nombra un candidato —error
de predicción completo— y lo deja declarado. Instanciarlo y ver si su gradiente en $W_v$
apunta hacia la región estable es una pregunta acotada, con técnica conocida, y es la
continuación natural de esta línea.

Segundo: a $T$ finita, el término de enrutamiento sí se mueve. ¿Puede el aprendizaje de
$W_q,W_k$ cruzar la frontera por esa vía, aunque no pueda por la de $W_v$? Eso pide la cota
cruzada $D_Eb$ fuera del régimen uniforme —el hueco que sigue necesitando diferenciar la
*softmax*—.
