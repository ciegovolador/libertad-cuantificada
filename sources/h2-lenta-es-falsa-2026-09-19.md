# La mitad lenta de la Lipschitz global de los campos no está abierta: es falsa

**2026-09-19.** `PLAN.md` la registraba como *«lo único que queda abierto sobre este mapa, y
no es bookkeeping ni una prueba a la que le falten tres líneas: es investigación abierta, sin
plan de ataque conocido»*. La etiqueta era incorrecta, y el error estaba en no haber mirado la
forma del campo: no hacía falta un plan de ataque, hacía falta un contraejemplo.

## Qué pedía la Lipschitz global de los campos, y por qué falla

El Hecho 5 —aproximación estocástica a dos escalas— pide **Lipschitz global** de los
campos rápido y lento. La mitad rápida ya la paga la desigualdad *small-gain* (Track F): las
constantes $\|D_pb^P\|,\dots$ que esa condición acota **son** las constantes de Lipschitz que
la Lipschitz global de los campos pide. La mitad lenta habla de $\theta$, sobre el cual *small-gain* no dice nada.

El campo lento es $g=-\nabla_\theta\mathcal F$ con $\mathcal F=-\ln Z$ y valencias
$\alpha_i=p^\top W_q^\top W_k e_i$. La observación que cierra el asunto es que $\alpha$ es
**bilineal** en $\theta$:

- como función de $A:=W_q^\top W_k$, $\mathcal F$ es un *log-sum-exp* benigno — su Hessiano es
  $\tfrac1{T^2}(\mathrm{diag}(w)-ww^\top)$ compuesto con coeficientes fijos, **acotado**;
- pero $\theta\mapsto A$ es **cuadrático**. El gradiente en $\theta$ crece linealmente en
  $\|\theta\|$ y su Jacobiano **cuadráticamente**. No hay constante global.

## El contraejemplo, en escalar

$R=2$, $d=1$, $c_i:=p\,e_i=(+1,-1)$, $T=1$. Entonces
$$g_q(q,k)=k\,m(qk),\qquad m(u)=w_1c_1+w_2c_2=\frac{e^{u}-e^{-u}}{e^{u}+e^{-u}}=\tanh u,$$
identidad exacta, no analogía (`softmax_mixture_is_mytanh`). Sobre el rayo
$\theta_n=(u/n,\;n)$, $\theta'_n=(u'/n,\;n)$:
$$|g_q(\theta_n)-g_q(\theta'_n)|=n\,|m(u)-m(u')|,\qquad \|\theta_n-\theta'_n\|_1=\frac{|u-u'|}{n},$$
de modo que el cociente de Lipschitz crece como $n^2$. Verificado numéricamente antes de
mecanizar: con $u=\tfrac12,u'=-\tfrac12$ el cociente va $0{,}92 \to 92{,}4 \to 9{,}24\times10^3
\to 9{,}24\times10^5 \to 9{,}24\times10^7$ para $n=1,10,10^2,10^3,10^4$ — exactamente
$n^2\,|m(u)-m(u')|/|u-u'|$.

## Es el mismo rayo que refuta la acotación casi segura lenta — y el *weight decay* no alcanza aquí

`FreeEnergyUnboundedBelow.v` refuta la mitad lenta de la acotación casi segura sobre el **rayo de escala**
$W_q\mapsto cW_q$; esto la refuta sobre el mismo rayo, visto en la **derivada** en vez de en el
valor. Pero la reparación no se hereda: el *weight decay* le resta $\mu q$ al campo, que es un
término **globalmente Lipschitz**, y una perturbación Lipschitz no puede reparar lo que no lo
es (`not_lipschitz_plus_lipschitz`). Comprobado también numéricamente: con $\mu=0{,}1$ el
cociente es el mismo $9{,}24\times10^7$ a $n=10^4$.

**Las dos mitades lentas fallan por la misma estructura y sólo una se repara con lo mismo.**

## Qué sobrevive, y qué hipótesis reemplaza a la Lipschitz global de los campos

El campo **sí** es Lipschitz en toda caja, con constante explícita $M+K L_m Q+K^2L_m$
(`bilinear_slow_field_lipschitz_on_box`; para la instancia *softmax*, $M=L_m=1$). La brecha es
entonces **exactamente global-contra-local**, no una falla de regularidad. La versión del
Hecho 5 que este mapa puede usar es la que pide **Lipschitz local + iterados acotados** —y los
iterados acotados son justo lo que el *weight decay* ya compra vía la acotación casi segura, con umbral explícito.

Dicho en la moneda del marco: el *weight decay* no es una hipótesis más, es **la que convierte
dos hipótesis globales falsas en dos hipótesis locales verdaderas**.

## Lo que NO se afirma

1. Que esa versión local del Hecho 5 esté importada y verificada. **No lo está.** Lo probado es
   qué hipótesis hace falta, no el teorema de dos escalas bajo ella. Es el siguiente paso
   acotado, y es una pregunta de literatura antes que de Coq.
2. Nada sobre $R>2$ ni $d>1$. El contraejemplo es escalar —que es cuanto hace falta para
   refutar una condición universal—; la cota por cajas sí es general en $m$.

## Registro

`coq/theories/SlowFieldNotGloballyLipschitz.v`, 11 `Qed`, 0 `Admitted`, `check.sh` y `coqc`
nativo en código 0. Testigo interno `constant_mixture_is_globally_lipschitz`: con mezcla
constante la misma forma bilineal **sí** es globalmente Lipschitz, de modo que la hipótesis de
no degeneración carga peso y podarla rompe la compilación.
