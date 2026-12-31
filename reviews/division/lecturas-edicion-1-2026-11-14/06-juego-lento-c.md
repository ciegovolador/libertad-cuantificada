# 06 — juego-lento.md, líneas 1756–2485 (Apéndice K.13)

Lector 06, en los dos papeles: recién llegado y árbitro hostil. Las líneas de «Dónde» son de `manuscript/paper.md`, salvo que diga «mono» (`artifacts/monografias/juego-lento.md`).

## Hallazgos

| Gravedad | Dónde | Qué dice | Qué está mal | Evidencia |
|---|---|---|---|---|
| alta | 4557 (Obs. 7); 4566 | «estabilidad asintótica global del punto fijo— se cumple si y sólo si … y $\eta$ menor que un umbral» | El bicondicional global vale para la EDO, no para el mapa $p+\eta b(p)$. El umbral que da K.23 es local ($2/s$, en $p^*$). Ningún texto da ni prueba el umbral global del mapa: la prosa lo afirma («el umbral … traslada esto … al mapa, controlando el sobrepaso») y no lo demuestra. Aun así el Apéndice O marca la Obs. 7 con ⊢ y fila «—». | `coq/theories/Observacion7GlobalStability.v`, cabecera: «Es la EDO p' = b(p), no el mapa … no se prueba aca»; la existencia entra como hipótesis `Hfix`. K.23 (5239–5253) sólo prueba $\lvert F'(p^*)\rvert<1\iff\eta<2/s$. |
| alta | 4221 (tabla K.13, fila 1); 4352–4407 (Prop. 25) | «convergencia global sin unicidad con los dos lazos disipativos (Proposición 25)» | La fila de estado presenta como cerradas la convergencia global (ii), el paso de montaña y Poincaré–Hopf (iii) y Bendixson (vi). El enunciado termina en «Verificación mecánica: Apéndice O». Pero la fila O de la Prop. 25 es ◐, y marca ∅ la existencia del mínimo de $\Phi$, LaSalle, el paso de montaña, Poincaré–Hopf, Bendixson–Dulac y la composición de la similaridad de (iv) con el teorema espectral. La pieza sólo avisa que Łojasiewicz no está mecanizado. | Apéndice O, fila «Proposición 25 … ◐», bloque «**∅**: Bendixson–Dulac …, el paso de montaña …, la existencia del mínimo de $\Phi$ …, el paso al límite (LaSalle …)». |
| media | 4222 (tabla K.13, fila Lipschitz) | «la derivada crece linealmente con $\Vert x\Vert$ por la estructura residual $x_{t+1}=x_t+\eta b_t$» | El término residual aporta $I$, una derivada constante. Con las regiones fijas, $D_pb=(1/T)\mathrm{Cov}_w(V,C)W_q$ está acotada, y la Obs. 11(b) prueba Lipschitz global. El crecimiento sólo puede venir de que la región del otro es estado (encuentro bilineal), y el mecanismo que se nombra no es ese. | Obs. 11(b), 4673; fila O «Observaciones 11, 19»: `observacion11_b_lipschitz`. |
| media | 4715 | «la cota se cumple en las 96 cabezas con cociente $\le0.34$» | El artefacto da 0.347 como cociente máximo en las 84 cabezas no recolectoras, así que lo correcto es $\le0.35$. | `artifacts/lifegpt_probe.json`, `covariance_response.other_heads.max_bound_ratio = 0.347` (gather: 0.244). |
| media | 4298 (demostración de la Prop. 24(i)) | «$\nu=e^{-2L}\rho^2\min_iw_i^*$» | $\rho$ no tiene dueño en ese párrafo. El radio de la bola que se definió es $r_C$, y en K.13 $\rho$ también es $\tanh(1/(nT))$ (Obs. 16) y el radio espectral. Es una letra sin dueño, y la guarda OWNED debería verla. | La misma demostración, 4292: «si la bola de radio $r_C$ está en $\mathrm{conv}\{C_i\}$». |
| media | 4773 | «contra $0$ de $11\,884$ … en un $30\,\%$ de los casos estables» | Estos números no salen de ningún script del Material suplementario. Están sólo en `sources/retardo-eje-de-signo-2026-09-11.md` (tabla, líneas 73–74: 0/11 884; 5 836/19 286). `delay_general_softmax.json` no los tiene. | El Material suplementario, ítem «El juego saciado de dos jugadores», nombra sólo `delay_general_softmax.py`. |
| baja | 4239 (tabla «Un solo criterio»), 4605, 4916 | fila «"Multiplicidad a $R\ge3$" \| $V=C$ \| … nunca atractor» | El rótulo nombra dos cosas. La fila es el hecho $V=C$, pero el párrafo «Multiplicidad» que trae ese nombre exhibe una instancia, $V=(-1,10,-1)$, con un cero **estable** (4603–4608, 4937–4939). Un recién llegado lee una contradicción. | La instancia: $2\cosh x=10$, el cero positivo tiene $b'<0$. |
| baja | 4605 | «las configuraciones centradas con $\Sigma_C\succ0$ son abiertas y densas entre las centradas» | Se afirma sin prueba. La densidad falla con $R\le d$, donde $\Sigma_C$ no tiene rango completo, y la misma Obs. 8 lo deja en claro ($R\ge d+1$). | Obs. 8, 4598–4601. |
| baja | 4493 | «Lo medido sigue siendo local (144 de 144)» | El 144 aparece antes de definirse: es el barrido de la copia lenta (tau × instancias) y se explica recién en 4797. | `delay_general_softmax.json`, `ema_extended`: 144 de 144 con radio $<1$. |
| baja | 4714 | `NearHardHeadCovarianceBoundVec.v` en el cuerpo | Es una ruta interna en prosa terminada. El vínculo con Coq es la fila del Apéndice O (STYLE_GUIDE §VIII). | — |
| baja | mono 107–136 y 2115–2144 | Obs. 8 dos veces | «Lo que usa del artículo» copia la Obs. 8, que es de esta misma pieza (K.13). Además su título nombra la Obs. 7, que en ese punto no apareció. Parece un error de `analysis/monographs.py`. | La lectura de la monografía. |
| baja | 4789 | «el contraejemplo rotacional tiene $r_S+r_A=1.28$» | Sin verificar. El número figura en `coq/theories_native/DelayBendixsonMargin.v`, pero no comprobé el valor. | — |

## Comprobado sin hallazgo

- Prop. 25: el barrido de reciprocidad suma 568+559+572+526 = 2225, y las 2225 concuerdan en signo. Las cuentas 7/24, 288 = 24×12, Poincaré–Hopf 0 violaciones, 7 con patrón [0,0,1] y 108 ciclos, uno marcado y ninguno sostenido, coinciden con `coupled_free_energy_check.json`.
- Retardo en el juego saciado: 24 instancias con $d\in\{2,3,4,6\}$, $R\in\{4,\dots,9\}$ y seis semillas. El umbral es idéntico de $k=0$ a $10$, $r_S+r_A\le0.990$ con $r_A\le0.0097$, y la asimetría va de $9.6\cdot10^{-3}$ a $2.7\cdot10^{-11}$ con $\eta_0$ a $9\cdot10^{-13}$. Las cuentas 113/400 y 0/400, 288 = 2+286 y 119 = 15+104 coinciden, igual que el detector de rotación (0.91–0.99 y 1.24→1.23) y la amplitud sintética (2.009–2.074 y 2.068–2.127, $d\le8$). Todo contra `delay_general_softmax.json`.
- Álgebra comprobada a mano:
  - $\det(M-I)=-\eta b'\beta$;
  - las raíces de $x_{t+1}=(1-a)x_t-ax_{t-k}$ quedan dentro del disco para $0<a<1$;
  - la raíz $0.9+0.6i$ con $b_1=-b_2=39/50$;
  - las condiciones de Schur con $\lvert a_1+a_2\rvert<2$ bastan, porque las raíces son reales;
  - la Prop. 24: la fórmula de $\dot\varphi$, el paso discreto y $\dot\varphi_{\mathrm{par}}$;
  - el umbral $\eta^*$ de la Obs. 11 es consistente con $L$.
- Filas O revisadas: Prop. 24 ⊢, Prop. 22 ⊢, Obs. 8 ⊢, Obs. 10 ⊢, Obs. 11/19 ⊢, Obs. 16 ⊢ y K.13-retardo ◐. Concuerdan con la prosa salvo lo anotado arriba.

Cobertura: leí entera la monografía, líneas 1–230 y 1756–2485, en orden. De las filas del Apéndice O de las Prop. 24 y 25, la Prop. 22, las Obs. 7/9 (con K.23 y K.25), 8, 10, 11/19 y 16 y K.13-retardo, más el Material suplementario 6712–6800, leí las partes que hacían falta. De Coq leí entera la cabecera de `Observacion7GlobalStability.v` y la lista de sus lemas. Los dos JSON se leyeron por claves. Las demás afirmaciones de Coq no se abrieron.
