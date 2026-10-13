src: medición hecha en sesión (Claude Code, 2026-09-18) con `analysis/gamma_two_level.py`;
     artefacto `artifacts/gamma_two_level.json`
title: γ medido por primera vez — la Proposición 2 corrida sobre un instrumento entrenado,
       con su término de sesgo confirmado
o/: Claude Code
status: medido; alcance declarado en §4 (es validación del estimador, no descubrimiento de
        una γ desconocida)

# γ, medido

## 0. El agujero que esto tapa

El marco define la libertad-de-meta como $\mathcal L=1-\gamma$ con $\gamma=u'(v)$, prueba que
$\gamma$ **no es identificable** a esfuerzo constante (Observación 2) y da el estimador que sí
la identifica (Proposición 2):

$$\hat\gamma:=1+\frac{\Delta\dot s}{\Delta v},\qquad \dot s=u(v)-v.$$

Y nunca lo corría. El recuadro de estatus de §4.6 lo dice: «$\gamma=u'(v)$ **no se mide aquí**:
el instrumento nunca varía $v$». O sea: la cantidad que da título al marco tenía protocolo y no
tenía medición. Esto es la medición.

## 1. Por qué el *Lewin-former* es un test legítimo y no una circularidad

El instrumento se construyó para realizar $R_0=g\lambda'/\mu'$, **no** para exhibir una curva
de reacción. Pero tiene una, y no se la pusieron para esto: la cultura adoptada en el punto
fijo cumple

$$u^*(v)=\text{cap}\Big(1-\frac{\mu'}{v\lambda'}\Big)\quad\text{si } v\lambda'>\mu',\qquad 0
\text{ si no},$$

donde $v:=g=\|b_P\|$ es la magnitud del campo de $P$ — **cuánto empuja la persona**, que es un
esfuerzo— y $u^*$ es la respuesta del entorno. La curva de reacción aparece como **efecto
lateral** de realizar $R_0$, que es exactamente el estándar que el paper se pone para sus
propias apuestas: que un sistema que nadie construyó para producir el número lo produzca.

**Cómo se varía el esfuerzo.** $b=w\cdot\text{values}$ y los pesos $w$ del softmax dependen
sólo de $W_q,W_k$ y las condiciones — **no** de los valores. Escalar el banco de valores de $P$
por $\alpha$ escala $b$ por exactamente $\alpha$ y no toca su dirección: una perilla limpia
sobre el canal de valor, que es donde vive $W_v$. La dinámica de $P$ se corre con ella, así que
$v$ **no** es $\alpha g_0$; $v$ se **mide** en el estado asentado, nunca se supone.

## 2. Lo medido

Instrumento entrenado en $(\lambda',\mu')=(3.0,\,0.5)$, semilla 0, 400 pasos. Verdad de
referencia en forma cerrada: $\gamma(v)=\mu'/(\lambda' v^2)$, y curvatura
$u''(v)=-2\mu'/(\lambda' v^3)$.

En el punto de operación, $\gamma(v_1)=0.549659$.

| paso relativo | $\Delta v$ | $\hat\gamma$ | sesgo | sesgo predicho $\tfrac12u''\Delta v$ | razón |
|---|---|---|---|---|---|
| 0.400 | 2.065e-01 | 0.399748 | −1.50e-01 | −2.06e-01 | 0.727 |
| 0.200 | 1.038e-01 | 0.462481 | −8.72e-02 | −1.04e-01 | 0.841 |
| 0.100 | 5.205e-02 | 0.502196 | −4.75e-02 | −5.20e-02 | 0.914 |
| 0.050 | 2.606e-02 | 0.524834 | −2.48e-02 | −2.60e-02 | 0.954 |
| 0.025 | 1.304e-02 | 0.536984 | −1.27e-02 | −1.30e-02 | **0.974** |

**Dos cosas quedan medidas, no citadas:**

1. **El estimador funciona.** Con extrapolación de Richardson sobre los dos pasos más finos
   —el sesgo es de primer orden, así que $2\hat\gamma(h/2)-\hat\gamma(h)$ lo cancela—:
   $$\hat\gamma_{\text{extrap}}=0.549134\quad\text{contra}\quad \gamma=0.549659,$$
   **error relativo $9.5\times10^{-4}$**. Y de ahí la libertad-de-meta del instrumento en ese
   punto de operación: $\hat{\mathcal L}=1-\hat\gamma=0.4509$ — **régimen libre**, $\gamma<1$.
2. **El término de error de la Proposición 2 es el que la proposición dice.** El enunciado
   declara $\mathbb E[\hat\gamma]=\gamma(\xi)$ con sesgo $\gamma(\xi)-\gamma(v_0)=O(\Delta v)$
   «que depende de la curvatura $u''$ no observada». La razón entre el sesgo **medido** y el
   predicho por $\tfrac12u''\Delta v$ va $0.727\to0.841\to0.914\to0.954\to0.974$,
   monótonamente a 1 al partir el paso a la mitad. El $O(\Delta v)$ tiene ahora constante, y es
   la que la curvatura predice.

## 3. Observación 2, como aritmética y no como cita

En el punto de operación, una sola lectura da $v=0.5507$, $u=0.6973$, $\dot s=0.1467$. Eso es
**un número**. Fija el **nivel** de la reacción, no su pendiente: toda $\gamma$ es compatible
con esa observación. La no identificabilidad no es una cautela del texto, es que la pendiente
no está en el dato.

## 4. Alcance honesto

- Esto es **validación del estimador**, no el descubrimiento de una $\gamma$ desconocida: la
  verdad de referencia es la forma cerrada del punto fijo del **mismo** instrumento. Lo que se
  prueba es que el protocolo de la Proposición 2, corrido sobre la dinámica asentada real
  (no sobre la fórmula), recupera esa forma cerrada y con el sesgo que la proposición declara.
- Un punto de operación, una semilla, un instrumento. La varianza del estimador, su
  consistencia y el $\Delta v$ óptimo siguen siendo lo que la propia Proposición 2 llama
  «remark de primer orden, no un estimador desarrollado».
- La perilla de esfuerzo es el canal de valor. Otras perillas (el paso $\eta$, la temperatura)
  darían otras curvas $u(v)$; no se barrieron.
- Nada de esto mide $\gamma$ en un sistema externo, que es lo que §6.4 marca como faltante.

## 5. Regenerar

```bash
python3 analysis/gamma_two_level.py --out artifacts/gamma_two_level.json   # ~1 min, CPU
```

---

## 6. Lo que esto habilitó, el mismo día: la primera restricción conjunta entre las dos libertades

Medir $\gamma$ en el *Lewin-former* tiene una consecuencia que no es sobre $\gamma$: **es el
primer sistema del proyecto donde las dos libertades se miden sobre el mismo objeto.** Antes
$\gamma$ vivía en la persecución de §3 y $|\lambda|$ en el mapa acoplado de §4, y ninguna
instancia tenía las dos.

Y cuelgan del **mismo** esfuerzo $v=\|b_P\|$:

$$\gamma(v)=\frac{\mu'}{\lambda' v^2},\qquad R_0(v)=\frac{v\lambda'}{\mu'}
\quad\Longrightarrow\quad \boxed{\;\gamma(v)\,R_0(v)^2=\frac{\lambda'}{\mu'}\;}$$

constante en $v$ — **siempre que $R_0(v)>1$**. La condición es esencial y la primera versión de
este resultado la omitió: por debajo de la frontera la cultura adoptada colapsa a $0$, así que
$u^*\equiv0$, la pendiente es $0$ y el producto vale $0$, no $\lambda'/\mu'$. Con la
configuración medida ($\lambda'=3$, $\mu'=0.5$) la frontera está en $v=1/6$, la medición cae en
$v=0.5506$ —del lado bueno—, la constante es **6**, y el $\hat\gamma$ del estimador la
reproduce: $\hat\gamma R_0^2=5.994$, error $9.5\times10^{-4}$.

**Por qué importa.** §5 ítem 10 decía: «no hay hoy ninguna restricción conjunta demostrada de
la que derivar una frontera general; la concavidad del caso lineal es evidencia a favor de que
el patrón generalice». Ahora hay una, y **contradice el patrón**:

- el Corolario 1 liga las dos de forma **directa**, $|\lambda|^2=|\gamma|$;
- esta instancia las liga de forma **inversa**, $R_0^2=(\lambda'/\mu')/\gamma$;
- las dos relaciones no pueden valer juntas en más de un punto del rayo de esfuerzo
  (`linear_pattern_holds_at_most_once`);
- y el **signo** se invierte: acá empujar más **baja** $\gamma$ (sube $\mathcal L=1-\gamma$)
  **y** sube $R_0$ a la vez (`effort_lowers_gamma_and_raises_R0`), mientras en el caso lineal las dos
  se mueven juntas.

**Corrección posterior (12ª pasada de revisión).** La «inversión» compara $|\lambda|$, un
multiplicador, con $R_0$, una ganancia en el estado degenerado sin cultura, que corren en
sentidos opuestos por construcción. Leídas con la misma vara —el margen de continuación
$1-\rho$ en la identidad, Proposición 4— el margen del instrumento es
$\eta\mu'(R_0-1)=\eta\mu'(\sqrt{\lambda'/(\mu'\gamma)}-1)$, decreciente en $\gamma$ como el
$1-\sqrt\gamma$ del caso lineal: en las dos instancias más libertad-de-meta va con más margen
(`effort_buys_goal_freedom_and_margin`). Las viñetas de arriba quedan como álgebra sobre las dos
fórmulas, no como una afirmación sobre las libertades.

Mecanizado en `coq/theories/TwoFreedomsJointLaw.v` (8 `Qed`, 0 `Admitted`, las dos toolchains),
con la configuración medida dentro del archivo para que podar la generalidad rompa un chequeo
con números reales. §5 ítem 10 y el «alcance honesto» del Apéndice J reescritos.

**Alcance:** una instancia no determina la región factible general, que sigue abierta. Y la
identificación de $u^*$ con la curva de reacción $u(\cdot)$ de §3 es modelado declarado, no
derivado — la misma advertencia que §1.

---

## 7. Segunda consecuencia (2026-09-19): la libertad-de-meta sola es degenerada

El arreglo de §6 —que la ley conjunta vale **por encima** de la frontera y **falla** por debajo—
resultó no ser sólo una corrección de alcance. Mirando los dos lados de la frontera aparece algo
sobre la **medida**, no sobre la instancia:

| régimen | $\gamma$ | $\mathcal L=1-\gamma$ | $R_0$ | qué pasa de verdad |
|---|---|---|---|---|
| por debajo de la frontera | $0$ | **$1$** | $<1$ | la cultura colapsó; el entorno **no reacciona a nada**: campo muerto |
| esfuerzo grande | $\to0$ | **$\to1$** | $\gg1$ | el esfuerzo **domina** al entorno: campo vivo y establecido |

**El mismo número máximo, en dos situaciones opuestas.** $\mathcal L=1-\gamma$ no puede
distinguir «soy libre porque el entorno está muerto» de «soy libre porque lo domino». Lo único
que los separa es el otro eje: $R_0<1$ contra $R_0\gg1$.

Esto es **estrictamente más fuerte** que lo que §6.1 ya dice. El paper afirma que «un agente
puede ser máximamente libre en un eje y estar muerto en el otro», lo cual es una afirmación
sobre qué **pares** de valores son realizables, y lo justifica por **no especificación**
(Observación 14: nada ata los dos ejes en el marco) — es decir, por la generalidad del marco.
Acá la afirmación es sobre la **medida**: un solo eje no alcanza ni siquiera en la única
instancia donde los dos se miden, y el testigo es constructivo.

Mecanizado en `coq/theories/GoalFreedomIsDegenerate.v` (2 `Qed`, 0 `Admitted`, las dos
toolchains): `goal_freedom_alone_cannot_separate` toma cualquier $\delta>0$ y exhibe
$v_1=\mu'/(2\lambda')$ y $v_2=1+\mu'/\lambda'+\mu'/(\lambda'\delta)$ con
$|\mathcal L(v_1)-\mathcal L(v_2)|<\delta$ y $R_0(v_1)=1/2<1<R_0(v_2)$. Sin elección no
constructiva en ningún paso.

**Alcance:** una instancia, forma cerrada, misma advertencia de modelado sobre $u^*$ que §6. No
se afirma que $\mathcal L$ sea degenerada en general — se afirma que hay un sistema donde lo es,
que es lo que hace falta para que «uno solo no alcanza» sea un hecho y no una precaución.
