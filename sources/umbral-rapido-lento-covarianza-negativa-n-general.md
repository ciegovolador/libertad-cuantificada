src: derivación propia + verificación Coq
title: la estabilidad rápida local, general N — Cov_w(V,C)<0 en el punto fijo generaliza Observación 9
o/: Claude Code (sesión 2026-07-30)

# Criterio de estabilidad local para la estabilidad rápida, N general (caso escalar): Cov_w(V,C)<0

**Disparador.** Sesión de brainstorm sobre cómo cerrar el hueco central de la auditoría
de completitud matemática (`reviews/mathematical-completeness-audit-2026-07-30.md`):
la estabilidad rápida abierta/falsa para atención *softmax* real. Observación 9 ya da el criterio
**exacto** para $R=2$; la pregunta es si algo análogo existe para $R$ general.

## 1. El hallazgo

**La identidad de fluctuación-disipación ya probada para $R$ general** (Apéndice C,
$Db(p)=(1/T)\mathrm{Cov}_w(V,C)$, `FluctuationDissipation.v`, 0 *admits*, caso escalar)
**ya contiene** la respuesta — no hacía falta una demostración nueva, sólo leerla en el
lugar correcto.

En un punto fijo $p^*$ ($b(p^*)=0$), el mapa discreto $F(p)=p+\eta b(p)$ tiene
$F'(p^*)=1+\eta b'(p^*)=1+(\eta/T)\mathrm{Cov}_{w^*}(V,C)$. Estabilidad local exige
$|F'(p^*)|<1$, es decir $-2<(\eta/T)\mathrm{Cov}_{w^*}(V,C)<0$. Para $\eta$
suficientemente chico, la condición decisiva es simplemente:
$$\boxed{\mathrm{Cov}_{w^*}(V,C)<0}$$
—covarianza negativa entre valores y claves, bajo los pesos del propio punto fijo—, con
$\eta$ acotado explícitamente: $\eta<-2T/\mathrm{Cov}_{w^*}(V,C)$ (fórmula cerrada, no
sólo "para $\eta$ chico").

## 2. Por qué esto generaliza Observación 9, no la reemplaza

Con $R=2$, $C_\pm=\pm1$: expandiendo $\mathrm{Cov}_w(V,C)$ en el punto simétrico
$p^*=0$ (donde $w_+=w_-=1/2$, $E_w[C]=0$) da $\mathrm{Cov}_w(V,C)=(V_+-V_-)/2$ — negativo
**si y sólo si** $V_+<V_-$, exactamente la condición de Observación 9. Verificado a mano,
expansión directa, no una coincidencia de notación.

## 3. Chequeo adversarial independiente: contra AttentionFixedPointMultiplicityN3.v

**El chequeo más fuerte, porque usa una demostración completamente distinta.**
`AttentionFixedPointMultiplicityN3.v` (instancia $R=3$, $C=(-1,0,1)$, $V=(-1,10,-1)$, $T=1$) prueba, por
la regla del cociente aplicada directamente a $\mathrm{Num}/Z_n$ (sin pasar por
covarianza en absoluto), que en cualquier raíz $p_0$ la derivada tiene el signo de
$-\mathrm{sign}(p_0)$ — raíz positiva estable, negativa inestable.

**Con la fórmula de este archivo:** en $T=1$, $b'(p_0)=\mathrm{Cov}_{w(p_0)}(V,C)$
directamente (sin factor $T$). Como $b'(p_0)=\mathrm{Num}'(p_0)/Z_n(p_0)$ en cualquier
raíz (mismo argumento de cancelación de AttentionFixedPointMultiplicityN3.v) y $Z_n>0$ siempre,
$\mathrm{sign}(\mathrm{Cov}_{w(p_0)}(V,C))=\mathrm{sign}(\mathrm{Num}'(p_0))=
-\mathrm{sign}(p_0)$ — **exactamente** "positivo estable, negativo inestable". Dos
derivaciones independientes (covarianza vs. cociente directo) llegan al mismo veredicto
para la misma instancia. Esto no es circular: son dos caminos matemáticos distintos que
convergen, el tipo de chequeo cruzado que este proyecto ya usa como estándar de rigor.

## 4. Verificado en Coq (2026-07-30)

`coq/theories/FluctuationDissipation.v`, teorema nuevo
`local_stability_from_negative_covariance`, agregado directamente sobre el teorema
`fluctuation_dissipation` ya existente (sin repetir su prueba, sólo aplicando la cota de
estabilidad estándar $|1+\eta D|<1$ dado $D<0$ y $\eta$ acotado). Compila limpio
(`check.sh theories/FluctuationDissipation.v`, código de salida 0, 0 `[Error]`), 0
`Admitted`. Un bug de comentario atrapado y corregido en el camino (el mismo patrón que
`PopoviciuVarianceBound.v` ya tuvo esta sesión: `p*)` cierra el comentario Coq de forma
prematura — corregido reformulando, no hay contenido perdido).

## 5. Qué NO se afirma — alcance honesto

- **Esto es estabilidad LOCAL de un punto fijo YA EXISTENTE**, no existencia, no
  unicidad, no estabilidad GLOBAL — la misma limitación que Observación 9 ya tiene para
  $R=2$ ("existencia y estabilidad local... se resuelve por completo", no estabilidad
  global). La estabilidad rápida tal como está definida en el paper (L599) pide **globalidad**; este
  resultado, como Observación 9, es un criterio necesario/suficiente para la parte
  local, no una prueba de la estabilidad rápida completa.
- **Caso escalar únicamente** ($d=1$, $N,C_i,V_i\in\mathbb R$) — mismo alcance que
  Observación 9, `AttentionFixedPointMultiplicityN3.v`, y la fila de la tabla de verificación que ya
  marca "versión matricial $d>1$ ∅". No se intentó extender a $d>1$ aquí.
- **No resuelve existencia** del punto fijo para $R$ general — sigue siendo una pregunta
  aparte (Observación 9 la resuelve para $R=2$ vía $|V_++V_-|<|V_+-V_-|$; no hay,
  todavía, un análogo para $R$ general en este archivo).
- **No cierra la estabilidad rápida para *softmax* real** — sigue habiendo instancias (como
  Apéndice C, $V_+=1,V_->-1$... es decir $V_+>V_-$) donde el criterio da inestabilidad,
  exactamente como ya se sabía. Lo que este resultado agrega es el **vocabulario y la
  herramienta** para decidir, en cualquier instancia con $R$ regiones, de qué lado cae
  — antes sólo existía esa herramienta para $R=2$ y para la instancia particular de
  `AttentionFixedPointMultiplicityN3.v`.

## 6. Candidato de aplicación a `paper.md` (aplicado — hoy Observación 9 del paper, texto casi idéntico)

Como nueva Observación en §4.5.10, inmediatamente después de Observación 9, con puntero
de demostración a un nuevo apéndice G.n citando `local_stability_from_negative_covariance`
indirectamente (sin nombrar el archivo `.v` en el cuerpo, per STYLE_GUIDE §VIII) —
enunciado en términos de $\mathrm{Cov}_w(V,C)$ ya presente en el vocabulario del paper
(Apéndice C ya usa esta covarianza). Ver turno de aplicación en la sesión — este archivo
es el registro de la derivación, no el lugar de aplicación.

## 7. Estatus

Demostrado (álgebra elemental + la identidad ya probada), verificado dos formas
independientes (reducción a Observación 9, consistencia con `AttentionFixedPointMultiplicityN3.v`),
Coq-verificado (0 Admitted, checker corrido). Candidato limpio y de bajo riesgo para
`paper.md` — no depende de ninguna construcción nueva, sólo lee una consecuencia directa
de un resultado ya publicado en el paper.
