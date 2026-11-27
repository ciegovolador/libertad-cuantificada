# Libro mayor de la lectura lineal (2026-11-25)

Sólo se agrega al final. Ver `README.md`.

---

## Tramo 01 — paper.md 1–490 (resumen, §1–§3), lector 01

### Símbolos y términos

- L15–16 **libertad-de-meta** $\mathcal L=1-\gamma$; $\gamma$ = cuánto se aleja la meta por empujón extra. Formal en L55 ($\gamma=u'(v)$) y Def. 4 (L368).
- L18–20 **libertad-de-continuación**: si el estado se preserva, se disuelve o explota; umbral $|\lambda|=1$ por paso (L59). Se precisa en §4.
- L29 **estabilidad rápida**: con las reglas quietas, el estado vuelve a un equilibrio. Abierta para dos jugadores *softmax* en general.
- L29, L71 $R_0$: transmisión de la identidad sobre la tasa con que la norma la disuelve (definido en §4.6, L843: $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$, $g=\|b^P\|$).
- L63 persona = vector $p$, entorno = matriz $E$ («una red *es* una matriz»).
- L66–67 $(V\cdot N)/C$: «lo que uno quiere y necesita, $V\cdot N$, sobre sus condiciones materiales, $C$».
- L92–94 marcas ⊢ (mecanizado entero), ◐ (en parte), ∅ (sin archivo Coq, no sin prueba).
- L106–110 vocabulario de Lewin: espacio vital, contemporaneidad, valencia, tensión, barrera, locomoción.
- Def. 1 (L116): campo $(p,\{e_i\}_{i=1}^R,W_q,W_k,W_v,T)$; $p\in\mathbb R^{d_p}$, $e_i\in\mathbb R^{d_e}$, $R$ regiones, $T>0$ temperatura; $W_q\in\mathbb R^{d\times d_p}$, $W_k\in\mathbb R^{d\times d_e}$, $W_v\in\mathbb R^{d_v\times d_e}$, **de la persona** (en el juego lento, sus reglas). $N=W_qp$ necesidad; $C_i=W_ke_i$ condiciones; $V_i=W_ve_i$ virtudes, $d_v=d_p$; $\alpha_i=\langle N,C_i\rangle$ valencia; $w_i=\exp(\alpha_i/T)/Z$, $Z=\sum_j\exp(\alpha_j/T)$; $b=\sum_iw_iV_i$ conducta; $p_{t+1}=p_t+\eta b_t$, $\eta>0$. Transformer estándar: $T=\sqrt d$.
- L138 tensión = distancia a $p_{\mathrm{meta}}$; barrera = región con $w_i\to0$ (a $T>0$ ninguna es dura).
- Def. 2 (L149): $S:=\sum_i\exp(\alpha_i/T)V_i$ (numerador, «$V\cdot N$»), $Z(C)=\sum_j\exp(\alpha_j/T)$ («$/C$»).
- Obs. 1 (L159): usa $Q,K,V$ matriciales sin definirlos (Apéndice A los mapea: $N\leftrightarrow Q$, $C_i\leftrightarrow K$, $V_i\leftrightarrow V$).
- L180–191 **bits y átomos**: $S$ = lado informacional (qué produce cada región); $Z(C)$ = lado físico (cuánto encaja). Lectura, no teorema. En un autómata: $C$ = forma, $V$ = tabla de la regla.
- §2.2 (L223–239): copia lenta $p'_t$, $E'_t$ (EMA, *teacher*); $p_{t+1}=(1-\lambda')p_t+\lambda'p'_t+\eta b^P_t(p_t,E_t)$, el entorno con $(\mu',E',b^E)$; $p'_{t+1}=(1-\beta_P)p'_t+\beta_Pp_t$, $E'$ igual con $\beta_E$; $\beta_P,\beta_E\in(0,1]$. Estado $x=(p,p',E,E')$, mapa $F$. $\lambda',\mu'\ge0$ de diseño: rigidez de la **identidad** y de la **norma**. $\lambda'\in[0,1]$ mezcla convexa; $>1$ extrapolación.
- L254–257 autómata: tablero = entorno $E$; patrón = persona $P$; regla = $S$ (tabla $V$ indexada por vecindarios); forma = $C$.
- Prop. 1 (L263): $\varphi:\mathsf A^{2r+1}\to\mathsf A$, $\mathsf A\subset\mathbb R$ finito, **$r$ = radio del vecindario**, $m=|\mathsf A|^{2r+1}$; $\mathrm{enc}$ codificador; $G_{att}(T)$.
- Def. 3 (L341): brecha $s$, $v\ge0$ esfuerzo propio, $u\ge0$ de la meta, $\dot s=u-v$; $u=u(v)$ curva de reacción $C^1$ local; **$r(v)=v-u(v)$ tasa de cierre** (choca con $r$ de Prop. 1); $\gamma(v)=u'(v)$, $r'=1-\gamma$.
- L355 alcanzabilidad: existe $v$ con $v>u(v)$.
- L359–363 regímenes: Zenón $\gamma<1$, cinta $\gamma=1$, Reina Roja $\gamma>1$.
- Def. 4 (L368): $\mathcal L(v)=r'(v)=1-\gamma(v)$, con signo; libre / cinta / cautivo.
- L382 «syss» = si y sólo si (definido aquí).
- L392 taxonomía de campos: libres, de cinta, cautivos.
- L412 principio de medición por perturbación: la pendiente sólo se revela variando el insumo.
- Prop. 2 (L423): $\hat\gamma=1+\Delta\dot s/\Delta v$, $\Delta\dot s=\dot s_2-\dot s_1$, $\Delta v=v_2-v_1$; $M$ = cota de $|u''|$.
- L461 barrera dinámica: $\gamma>1$ en el acoplamiento, sin región bloqueada.
- L335 $m_G$ y $G$ **usados antes de definirse** (definidos en Obs. 25, L742).

### Resultados numerados (hipótesis → conclusión)

- **Obs. 1** (L159): bajo la convención de Def. 2 → $(V\cdot N)/C\equiv S/Z\equiv b\equiv\mathrm{softmax}(QK^\top/T)V$. Desempaque de definiciones, no teorema. G.1.
- **Prop. 1** (L263): $\varphi$ regla local, alfabeto finito $\mathsf A\subset\mathbb R$, $m$ vecindarios, claves one-hot $C_i=\delta_i\in\mathbb R^m$, $V_i=\varphi(i)$, consulta $N=\delta_{i^\star}$, **reemplazo** del estado (sin residual) → $F_{CA}=\lim_{T\to0^+}G_{att}(T)\circ\mathrm{enc}$; no vale para ningún $T_0>0$ fijo. Prueba G.11 sólo usa vecindarios finitos (vale en 2D, Vida $m=512$, L313). Coq ⊢ `proposicion1_bridge`.
- **Obs. 2** (L406): esfuerzo constante $v_0$ → se observa $u(v_0)-v_0$, nada de la pendiente; no distingue Zenón de Reina Roja. G.4.
- **Prop. 2** (L419): $u\in C^1[v_1,v_2]$, estacionaria en el sondeo, $\dot s_k=u(v_k)-v_k+\varepsilon_k$, $\mathbb E\varepsilon_k=0$ → $\mathbb E\hat\gamma=(u(v_2)-u(v_1))/\Delta v=\gamma(\xi)$, $\xi\in(v_1,v_2)$; sesgo respecto de $\gamma(v_1)$ a lo sumo $M\Delta v$ si $|u''|\le M$; insesgado si $\gamma$ constante. G.5; Coq ⊢.
- **Cor. 8** (L438): $k+1$ repeticiones, mismos niveles, errores no correlacionados, varianza de cada estimación $\le\sigma^2$, $|u''|\le M$, $M\Delta v<|\gamma(v_1)-1|$ → $P(\bar\gamma$ no estrictamente del lado de $\gamma(v_1))\le\sigma^2/((k+1)(|\gamma(v_1)-1|-M\Delta v)^2)$. Coq ⊢ `rp_wrong_side_bound`.
- Resultados citados en el tramo y enunciados más abajo (para que los tramos siguientes comparen la cita con el enunciado): Obs. 25 (L335, L26–27 resumen), Obs. 5 (L199–205), Obs. 4 (L209), Prop. 3 y 4 (L244–246), Cor. 1 (L397), Teorema 1 (L89, L234), Def. 7 (L120, L221), Prop. 16 (L303), Prop. 21 (L82), Cor. 6 (L85), Obs. 14 (L337), Obs. 26 no citada.

### Afirmaciones fuertes no numeradas

- L22–23 «Las dos libertades se miden, con teoremas mecanizados en Coq.»
- L24–25 En la primera instancia *softmax* medida, $\mathcal L$ sola no distingue entorno que no reacciona de uno dominado (es la Obs. 23).
- L26–27 «En todo juego monótono, con paso chico, … $\gamma(1-|\lambda|)\le\eta$.» **Falsa en general** (tramo 01, A1): vale sólo si $DG$ no rota; el `.v` toma $\rho=1-\eta m_G$ como hipótesis. Contraejemplo $DG=\begin{pmatrix}1&1.5\\0&1\end{pmatrix}$, producto $2\eta$.
- L29–31 Sin estabilidad rápida el entorno no tiene curva de reacción ni hay $\gamma$ que medir.
- L34–37 y L80–85: con claves en vértices normalizados del cubo, la atención a $T$ es el operador de ruido (Prop. 21); lineales se recuperan a toda $T$; separables con $g$ no balanceada y no constante fallan a $T$ alta (Cor. 6). L84 suelta la hipótesis sobre $g$.
- L89 juego lento con «criterio exacto» de estabilidad (Teorema 1): el teorema es local y condicional, ◐.
- L200 sin *weight decay*, el flujo de reglas deja $W_v$ intacta (Obs. 5); L204–205 $W_k$ sí la reescribe la sorpresa.
- L207–211 con entorno quieto, $S$ se redistribuye sobre un repertorio fijo al ritmo de la covarianza de fluctuación-disipación; el repertorio cambia sólo por regiones que mueve el otro y por tokens nuevos.
- L283–291 Gilpin (2019) ya da la representación exacta con convoluciones; Yang et al. (2024) la atención blanda simula la dura; las dos libertades **no pasan solas** al autómata (reemplaza el estado).
- L297–298 «una cabeza sola es el Juego de la Vida sólo si su consulta ya trae la configuración»: más fuerte que F.6.1, que deja fuera las cabezas mixtas.
- L305–310 el puente de Prop. 1 no distingue necesidad de condición (invariante bajo intercambio); sí fuerza la ranura de virtud.
- L320 *glider*: cada 4 pasos recupera su forma una celda más allá en diagonal; las 22 perturbaciones de una celda que lo tocan lo deshacen en tableros 24, 32, 48 (verificado: 9 vacío, 13 otro). Still life = punto fijo $b=p$; oscilador = órbita periódica.
- L322 semilla = $\langle s\rangle$, extinción = $\langle/s\rangle$ (§4.4).
- L334–336 en juego de campo monótono el corrimiento del equilibrio ante empujón constante **es** la curva de reacción, pendiente $\le1/m_G$; fuera de eso y del caso alineado nada liga la curva a las matrices de lectura; el modelo de §3 es escalar.
- L380–390 $\gamma$ invariante para todo juego syss $u$ y $v$ comparten unidad; sin eso el signo de $\mathcal L$ se da vuelta ($1/2\to2$); el $1$ lo elige la resta de Def. 3. Coq ⊢ `gamma_invariant_iff_commensurable`.
- L394–399 con $\gamma<0$, $\mathcal L>1$; con $\gamma<-1$ (Cor. 1, **con $a=1$**, omitido en L397) oscilación creciente y escape.
- L453–458 SPRT exacto sólo para hipótesis simples; «la estimación compuesta … no desarrollada aquí» (choca con Cor. 8).
- L462–467 $\gamma>1$ es cautividad invisible para toda medida de libertad negativa basada en obstáculos (Berlin, Carter).
- L483–487 el lazo sondear/ajustar **no tiene punto fijo** a través de una frontera de continuación con reacción plana debajo y pendiente $>1$ encima; mecanizado; la instancia de §4.6 es un ejemplo.

---

## Tramo 02 — paper.md 491–1233 (§4–§7), lector 02

### Símbolos y términos

- L493 **libertad-de-continuación**: seguir siendo uno mismo mientras se cambia el mundo; factor $\lambda$, filo $|\lambda|=1$; imágenes de la Vida: *still life* $\lambda=1$, oscilador de período dos $\lambda=-1$ (analogía, no instancia).
- L524 $L_E$ acción lineal del entorno sobre la persona ($E$ sigue siendo el estado de §2.2).
- L551 **banda central** (Apéndice E.1): la órbita no se vacía ni escapa; punto fijo no degenerado, ciclo o dinámica acotada.
- L555–565 dos lecturas de la linealización: alrededor de $p=0$ continuar es $|\lambda|=1$; alrededor de $p^*\neq0$ es $\rho<1$; **margen de continuación** $1-\rho$ (L564).
- L575, L675 $\Lambda$: exponente de Lyapunov máximo (Oseledets); en un punto fijo $\Lambda=\ln\rho$.
- Prop. 3 (L585): $a,c$ pendientes de reacción; $M=\begin{pmatrix}0&a\\c&0\end{pmatrix}$ matriz de acoplamiento rápido; $k_0=(v_0,u_0)$ términos independientes.
- L638 $\rho(D_xF)$ radio espectral del Jacobiano del **mapa completo** $x=(p,p',E,E')$.
- L716 brecha general $s=\ell^\top x$; **alineación**: $\ell$ autovector izquierdo del Jacobiano acoplado (B.4).
- Obs. 25 (L742): $G$ campo de un juego; $f$ empujón constante; $m_G$ constante de monotonía fuerte (entre los dos equilibrios) y, en el punto fijo, menor autovalor de $S$; $\gamma_{\max}$ susceptibilidad del equilibrio **conjunto** (cociente de normas, $\ge0$); $|\lambda|_{\text{lenta}}:=1-\eta m_G$ (llamado multiplicador del modo más lento: **no lo es en general**, tramo 02 A1); $DG=S+A$ (**$S$ choca con el de Def. 2**); $v$ modo lento (**choca con el esfuerzo**); $r=\lVert Av\rVert/(m_G\lVert v\rVert)$ (**tercer $r$**).
- L790 $\theta=(W_q,W_k,W_v)$ reglas; $\bar g$ campo lento promediado; $\dot\theta=-\bar g$; $J=S_J+A$; $\kappa_0:=\min\mathrm{Re}\,\mathrm{spec}J$.
- L799 «Reina Roja rotacional» (Def. 9); L528 «escalada tipo Reina Roja» con $|\lambda|>1$ (**tercer objeto con ese nombre**).
- L820 $\overline W=W_q^\top W_k$.
- §4.6 (L836–843): *Lewin-former*; $u$ fracción de la cultura de $E$ adoptada de $P$ (**choca con $u$ de Def. 3**); $\lambda_{\mathrm{cult}}$ ganancia, $\mu_{\mathrm{cult}}$ «norma» (tasas del instrumento, distintas de $\lambda',\mu'$); $g=\lVert b^P\rVert$; $R_0:=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$; multiplicador del estado sin cultura $1+\eta(g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}})$.
- Obs. 21 (L862): $a=g\lambda_{\mathrm{cult}}$, $m=\mu_{\mathrm{cult}}$ (**$m$ choca con $m_G$ y Prop. 1**), $u^*=1-m/a$.
- Obs. 26 (L887): $\theta_k$, $p_k$, $\varepsilon$, $g(\theta,p)$ campo lento (**choca con $g=\lVert b^P\rVert$**, L843), $f(\theta,p)$ mapa rápido (**choca con el empujón $f$**), $p^*(\theta)$, $L$, $L_*$, $c_f$, $q:=c_f+\varepsilon LL_*$, $d_0$.
- L908 reacción del instrumento $u^*(v)=1-\mu_{\mathrm{cult}}/(v\lambda_{\mathrm{cult}})$, $\gamma(v)=\mu_{\mathrm{cult}}/(\lambda_{\mathrm{cult}}v^2)$ ($u$ fracción, $v$ norma: sin unidad común).
- Obs. 24 (L925): $R_0(v)=v\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$.
- §5 (L995–997): $T_c=\sigma_{\min}(C)$; $f:=T_c/T$ (**tercer $f$**); $r_S,r_A$ radios numéricos; $r^*=\lambda_{\min}(\Sigma_C)/R_C$; $\Sigma_C$; $R_C$.
- L977 **sustrato externo**: conectomas de *Drosophila* (larva, MaleCNS) y *C. elegans*.
- L1026 **estabilidad rápida**: con las reglas quietas, el estado vuelve a su equilibrio.
- L1095 $\rho$ del operador de ruido (Prop. 21) (**choca con el radio espectral**).

### Resultados numerados (hipótesis → conclusión)

- **Def. 5** (L534): $L_Ep=\lambda p$, $p\neq0$ → $\lVert L_E^tp\rVert=|\lambda|^t\lVert p\rVert$; continúa syss $|\lambda|=1$; $<1$ se disuelve, $>1$ explota.
- **Prop. 3** (L582): $v_{t+1}=au_t+v_0$, $u_{t+1}=cv_t+u_0$, $a,c\in\mathbb R$ → (i) $\lambda^2=ac$, $|\lambda_\pm|=\sqrt{|ac|}$; (ii) $ac\neq1$ → punto fijo único; converge syss $|ac|<1$; $|ac|>1$ toda otra trayectoria diverge; $|ac|=1$ neutro ($ac=-1$ período 4); $ac=1$ sin punto fijo aislado; (iii) pendiente compuesta $ac=\lambda_\pm^2$; (iv) $a=1$ → $\gamma=c$, $|\lambda_\pm|=\sqrt{|\gamma|}$, $|\lambda|=1\iff|\gamma|=1$. G.6.
- **Cor. 1** (L608): $a=1$ → tabla: $\gamma<-1$ escape oscilante; $\gamma=-1$ rotación período 4; $-1<\gamma<0$ amortigua; $0\le\gamma<1$ contrae ($\gamma=0$: $M^2=0$); $\gamma=1$ filo sin punto fijo único; $\gamma>1$ escape. G.8.
- **Prop. 4** (L643): $F$ de §2.2 de clase $C^1$, $x^*$ punto fijo, $D_xF$ del mapa completo → (i) $\rho<1$ toda perturbación muere (disolución si $x^*$ degenerado, persistencia si no); (ii) $\rho>1$ existe $\delta_0$ que explota; (iii) para $\delta_0$ genérica $\rho=1$ es la frontera; con $\rho=1$ crecimiento a lo sumo polinómico. Caso ideal: $\rho=|\lambda|$. G.9. Límites (L672–685): en el filo deciden términos no lineales; $\Lambda$ no particiona destinos.
- **Obs. 22** (L736): $\gamma\ge0$, $|\lambda|=\sqrt\gamma$ (caso bilateral, $a=1$), $\Lambda=\ln|\lambda|$, $|\lambda|>0$ → $\gamma<1\iff|\lambda|<1\iff\Lambda<0$, y con $=$, $>$. Coq.
- **Obs. 25** (L742): $G(x_1)=0$, $G(x_2)=f$, $m_G\lVert x_1-x_2\rVert^2\le\langle G(x_1)-G(x_2),x_1-x_2\rangle$, $m_G>0$ → $m_G\lVert x_1-x_2\rVert\le\lVert f\rVert$ (**verdadero**). Con $|\lambda|_{\text{lenta}}:=1-\eta m_G$ → $(1-|\lambda|_{\text{lenta}})\lVert\Delta x\rVert\le\eta\lVert f\rVert$ (**álgebra; el nombre «multiplicador más lento» es falso sin $A$ nula en un modo lento**). Punto fijo, $DG=S+A$, $Sv=m_Gv$ → $\lVert DGv\rVert^2=m_G^2\lVert v\rVert^2+\lVert Av\rVert^2$; $1/\sqrt{1+r^2}\le\gamma_{\max}m_G\le1$; $1/m_G$ alcanzada syss $A$ anula un modo lento; «ahí» igualdad $\gamma_{\max}(1-|\lambda|_{\text{lenta}})=\eta$ (**con el margen verdadero sólo $\le\eta$**). Coq: `GoalFreedomMeetsContinuation.v` (toma `rho = 1 - eta*mu` como hipótesis), `SusceptibilityRotationBracket.v`. Forma correcta: tramo 02, §0 y A1.
- **Teorema 1** (citado L786–795, enunciado L3666): estacionario de $\bar g$, estabilidad rápida local (rama $C^1$, $\rho(D_xF)<1$, relativa a la hoja si $W_v$ singular) → (i) $\kappa_0>0$ localmente exponencialmente estable; (ii) algún $\mathrm{Re}\lambda<0$ inestable; (iii) $\kappa_0=0$ inconcluso.
- **Prop. 7(ii)** (citada L804): $S_J\succ0$ → $J$ positivo-estable con cualquier $A$. **Prop. 7(i)** es Bendixson, no el margen de retardo (L996 la cita mal).
- **Obs. 21** (L860): $\dot u=au(1-u)-mu$, $a,m>0$, Euler $\eta>0$ → puntos fijos $0$ y $u^*=1-m/a$; multiplicador en $0$ $>1$ syss $u^*>0$ syss $R_0=a/m>1$; multiplicadores suman 2; con $R_0>1$ y $0<\eta(a-m)<2$ el de $u^*$ está en $(-1,1)$; sin histéresis. Coq.
- **Obs. 26** (L886): $\theta_{k+1}=\theta_k+\varepsilon g(\theta_k,p_k)$, $p_{k+1}=f(\theta_k,p_k)$, $f(\theta,p^*(\theta))=p^*(\theta)$, $g(\theta,p^*(\theta))=0$, $g$ $L$-Lipschitz en el estado, $f$ contrae a tasa $c_f<1$ con reglas quietas, $p^*$ $L_*$-Lipschitz, $q:=c_f+\varepsilon LL_*<1$ → distancia $\le q^kd_0$, recorrido de las reglas $\le\varepsilon Ld_0/(1-q)$, convergen; $d_0=0$ no se mueven. Coq.
- **Obs. 23** (L912): en el instrumento, $\mathcal L=1$ bajo la frontera y $\to1$ a esfuerzo grande; $\forall\delta>0$ dos esfuerzos con $\mathcal L$ a menos de $\delta$ y $R_0$ a lados opuestos de 1; vale para toda reacción con pendiente 0 bajo una frontera y acotada por un techo. Coq (la pertenencia del instrumento a la clase no).
- **Obs. 24** (L924): $R_0(v)>1$ → $\gamma(v)R_0(v)^2=\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$; por debajo producto 0; multiplicador $1-\eta\mu_{\mathrm{cult}}(R_0-1)$; con $\eta\mu_{\mathrm{cult}}(R_0-1)\le1$ margen $\eta\mu_{\mathrm{cult}}(R_0-1)=\eta\mu_{\mathrm{cult}}(\sqrt{\lambda_{\mathrm{cult}}/(\mu_{\mathrm{cult}}\gamma)}-1)$; paso mayor margen $2-\eta\mu_{\mathrm{cult}}(R_0-1)$; pasado 2 inestable. Coq. Convexidad en $\mathcal L$ no mecanizada (L935).
- Citados en el tramo (enunciados en otro): Obs. 5, 18, 8, 14; Def. 8, 9; Prop. 6, 7, 8, 9, 12, 13/14, 15, 21, 23, 24, 25; Cor. 2, 3, 6, 8; Lema 1, 2; Prop. 5. Prop. 24 da estabilidad global con función de Lyapunov para un jugador ($W_q$ invertible, regiones admisibles), **no** una tasa de contracción uniforme.

### Afirmaciones fuertes no numeradas

- L531 el cuasi-equilibrio de Lewin es la identidad sostenida de Prop. 4 ($\rho<1$), no el filo neutro.
- L567–576 medir $|\lambda|$ pide una perturbación y paciencia, no dos niveles (método de la potencia).
- L629–631 con términos independientes, $\gamma<0$ sube $1-\gamma$ y baja el margen $1-\sqrt{|\gamma|}$; pasado $\gamma=-1$ escapa; sobre $0\le\gamma<1$ los dos márgenes crecen juntos.
- L719 sin alineación no existe función de transición para $s$, lineal o no.
- L722–724 si alineado, la tasa propia de la brecha es un autovalor del mapa acoplado; $\gamma$ cae en el espectro sólo en $\{0,1\}$ (vale en el caso bilateral, $a=1$).
- L728 $\gamma=1$, $|\lambda|=1$, $\Lambda=0$ una sola frontera (rama $\gamma\ge0$, fuera de $\rho=1$).
- L756 en las 24 instancias $\gamma_{\max}m_G\in[0{,}9996;1]$, $r<0{,}1$; empujón finito $1{,}004$ (verificado en `artifacts/delay_general_softmax.json`; lo que satura es el empujón **conjunto** sobre el modo lento; el entorno ante un empujón a la persona sola llega a $\le0{,}21/m_G$).
- L786 «criterio de estabilidad exacto» (Teorema 1) — local y condicional.
- L797 con paso lento chico, $\kappa_0=0$ es una cuarta lectura de la frontera.
- L803 si $S_J\succ0$ converge con cualquier $A$ (Prop. 7(ii)).
- L811–821 cuatro obstrucciones sobre $F$: congelamiento ($W_v$ inyectiva → $J=0$, con *weight decay* $J=\mu I$), hoja conservada ($W_v$ singular), silla (reglas factorizadas, ningún estacionario no trivial es Nash miope), dirección neutra ($d\ge2$, ninguno hiperbólico). L823 aprender $\overline W$ con penalización cuadrática quita silla y dirección neutra; instancia no trivial del Teorema 1 con prueba asistida por computadora (K.6).
- L846–852 el cruce medido coincide con $R_0=1$ salvo un desplazamiento de signo sistemático que gasta $2\times10^{-4}$ del presupuesto $O(\eta\mu_{\mathrm{cult}})$.
- L854 la rigidez de la identidad no entra en $R_0$.
- L873–876 el instrumento no representa el recongelar (la norma no tiene contenido); una cultura adoptada dura lo que la ventaja de quien la transmite.
- L879 sin *weight decay* y $W_v$ inyectiva: o la capa rápida equilibra y el juego lento se congela, o no hay equilibrio (K.1).
- L899–900 la contracción uniforme la «decide» el cono disipativo (Prop. 24) — sobredicho (tramo 02, A5).
- L902–905 la predicción de §4.4 se cumple en el instrumento (alineación de diseño); una variante ciega la viola; $\gamma$ medida con Prop. 2 coincide con la forma cerrada.
- L952 ninguna definición liga el juego de dos matrices a $\gamma$ (contradice Obs. 25 L746 y L335 tal como están escritas).
- L989 multiestable en 7 de 24 sorteos (verificado: `multistability`, 17 con 1 punto fijo, 7 con 2).
- L995 identidad compartida sólo bajo $T_c=\sigma_{\min}(C)$; amplitud $\Vert p-e\Vert^2/4\approx1-(T_c/T)^2$, banda $1{,}95$–$2{,}15$.
- L996 retardo: bloques escalares, $b_1b_2>0$ nunca desestabiliza, $b_1b_2<0$ puede; margen $r_S+r_A<1$ (K.13, no Prop. 7(i)).
- L997 Obs. 8: $\Sigma_C\succ0$, $\sum V_i=0$, $W_q=I$, cada $V_i$ a menos de $r^*$ de $C_i$ → $\rho(D_pF)>1$; premisa sin medir en LifeGPT (96 cabezas).
- L1012 LifeGPT: $0{,}998$ en $T=0{,}5$, $1{,}000$ en $T=1$, $0{,}73$ en $T=2$, $0{,}65$–$0{,}67$ en $T\ge3$.
- L1027–1036 estabilidad rápida: local donde las dos constantes de la bola están certificadas; global falsa (ausencia, repulsor, multiestabilidad); con canal lineal decidida para uno (Prop. 24) y para dos recíprocos con copias congeladas (Prop. 25, unicidad no vale); abierta con canal no lineal, no recíproco o copias vivas.
- L1067–1068 «En todo juego monótono quedan atados (Observación 25)» — sobredicho (tramo 02, A3).
- L1095 umbral efectivo $\rho\sum|\hat\varphi(U)|<|\hat\varphi(\emptyset)|$ en general $n$ (coincide con L5839).
- L1167–1168 la regla nula «donde la capa rápida es estable» — sólo con canales de valor cruzados opuestos (K.6; tramo 02, A4).
- L1206–1209 Theocharis: Cournot estable con dos firmas, oscila o diverge con tres o más.
- L1226 reglas lineales sobreviven a toda $T$ (falta «claves de cubo»); L1227 para reglas universales ni perturbar alcanza (Culik y Yu).
- L1229 cierre: libre es aquel cuyo esfuerzo no cancela el campo y que sigue jugando sin disolverse ni explotar; saberlo exige perturbarse.

---

## Tramo 03 — paper.md 1234–1847 (Apéndices A–D, E.1–E.4), lector 03

### Símbolos y términos

- L1236 A declara «un símbolo, un significado»; falso (tramo 03, A1). Usos locales declarados: $N$ (Prop. 18, Obs. 13), $m$ (dim $\Theta$, vecindarios, grado en Prop. 23(v)), $g$ (§4.6/J y margen de Prop. 16), $\beta$ (Obs. 18, rayo). **No declarados**: $r$ (4 objetos), $f$ (3), $S,A,v$ de Obs. 25, $g$ de Obs. 26, $m$ de Obs. 21, $\mu$ de B.4, $M$ (3), $u$ (B.4 transición, B.5 vector singular), $\mathcal F$ (4), $N$ en 1552, $\gamma_{\max}$, $|\lambda|_{\text{lenta}}$.
- L1254–1255 $\mathcal F=-\ln Z$ (tabla); $\varphi=\ln Z$ como función del estado $=-\mathcal F$, o $-\mathcal F/T$ con $\mathcal F=-T\ln Z$ (C, Prop. 24). Obs. 11: $\varphi(p)=\ln Z(W_qp)$; Prop. 24: $\varphi(p)=\ln Z(W_qp/T)$ (**sospecha** para tramo 07: ¿$T$ dos veces?).
- L1263 $u$: esfuerzo meta; además cultura adoptada (§4.6, J), coordenada de $\overline W$ (K.4), vector de prueba (Prop. 24(iii)).
- L1268 $m_G$: monotonía fuerte; susceptibilidad $\le1/m_G$ (verdadero; la tabla no tiene $\gamma_{\max}$).
- L1270 $\lambda$ autovalor de $L_E$; $\rho(D_xF)$; $J$ sin más = juego lento. Prop. 21: $\rho=\tanh(1/(nT))$ (verificado 5822).
- L1273 $\overline W=W_q^\top W_k$. L1274 $\mu$ *weight decay* ($\neq\mu'$). L1275 $R_E,R_C$. L1276 $r_C$ (bola en $\mathrm{conv}\{C_i\}$), $c_{qv}=-\lambda_{\max}(\mathrm{sym}\,W_{qv})$. L1277 $r_S,r_A$ radios numéricos (K.13). L1278 $s$, $\beta=s^k$ del rayo.
- L1279 $J=S_J+A$ Jacobiano del juego lento; la nota cita un «$J$ de la Prop. 4» que no existe (Prop. 4 usa $D_xF$).
- L1280–1281 $\alpha_{\text{fast}},\beta_{\text{fast}},\Delta_{\text{fast}}=1-\alpha\beta$, $\omega_{\text{cycle}}=\sqrt{2/\Delta}$, $\kappa_0=\min\mathrm{Re}\,\mathrm{spec}J$. L1284 $\kappa(P,E)=b^Pb^E$ Clifford. L1285 $\Gamma=D\vec u(\vec v)$.
- L1293 glosario: libertad-de-continuación «si una perturbación … se apaga, se preserva o crece; umbral $|\lambda|=1$» (mezcla las dos lecturas; tramo 03, A3).
- L1295 Zenón/cinta/Reina Roja por la pendiente (bien: «empujar más cierra más rápido»).
- L1302 rama saciada $V_i=cW_q^\top C_i$, $c<0$ (Obs. 10–11). L1303 regiones admisibles: $0\in\mathrm{int\,conv}\{C_i\}$, generación afín. L1306 lazo $W_{qv}=W_qW_v$ (o $W_k^\top W_qW_v$); omite $W_q$ invertible.
- L1309 regla balanceada $\varphi:\{0,1\}^n\to\{-1,+1\}$, $\hat\varphi(\emptyset)=0$.
- B.3 L1366 $M:=I-\eta_sJ$, $\lambda_M=1-\eta_s\lambda$. B.4 L1399 funcional de brecha $h$ (en §4.4 es $\ell$); $u$ = función de transición; L1403 $\mu$ = tasa de la brecha.
- B.5 L1424 $L_Ev=\sigma u$ (SVD); L1430 reactividad $\lambda_{\max}(\tfrac12(L_E+L_E^\top))$. L1443 Principio: $f:\mathbb R^p\to\mathbb R^q$, $\Phi=Df$, (a)–(d). L1496 $EP=PM$ subespacio invariante (usa $E$ por $L_E$).
- C L1515 energía $E_i=-\alpha_i$; L1530 $\mathcal F[q]=\sum q_iE_i-TH(q)$; L1537 $\mathrm{Cov}_w(V,C)=\sum w_iV_iC_i^\top-b\langle C\rangle_w^\top$; L1567 $\mathrm{Cov}(w,V)$ no ponderada (Price); L1604 $\mathrm{Var}_w(V)$; L1630 $\varepsilon$ peso de la opción añadida.
- D L1654 $\mathfrak E=\max_{p(\text{acción})}I(\text{acción}_{1:k};\text{sensor}_{t+k})$; $\mathfrak E\le\ln|\mathcal A|$.
- E L1701 Def. 6: seis destinos (vacío, atractor-fijo, ciclo, complejidad-marginal, caos-acotado, escape), con precedencia c-marginal sobre caos. L1755 marcas ✓ ~ ≈ ∅ — (eje distinto de ⊢/◐/∅). L1797 $r=3.2$ logístico (cuarto $r$).

### Resultados numerados (hipótesis → conclusión)

- **Principio** (L1443, no numerado): $f\in C^1$ → (a) $f(x_0)$ no revela $Df(x_0)$; (b) sondeo eje por eje da cada columna; (c) par finito puntual sólo si $q=1$, si no $\bar\Phi$ promediado; (d) $p=q$: $\Phi=S+A$.
- **Prop. 5** (L1470): $\vec u\in C^1$ en un entorno de $[\vec v_1,\vec v_2]\subset\mathbb R^n$ → $\vec u(\vec v_2)-\vec u(\vec v_1)=\bar\Gamma(\vec v_2-\vec v_1)$ exacta; $n$ sondeos eje por eje reconstruyen $\Gamma$ (minimalidad no probada); $\Gamma$ cuadrada → $\Gamma=S+A$. «El espectro no depende de la norma» (sí de las unidades; tramo 03, A6). Coq (Apéndice O).
- **Obs. 3** (L1565): $w_i\ge0$, $\sum w_i=1$ → $b=\bar V+R\,\mathrm{Cov}(w,V)$ (Price sincrónico). G.2.
- **Obs. 4** (L1578): $\Delta b=R\,\mathrm{Cov}(\Delta w,V(t))+\sum w_i(t{+}1)\Delta V_i$; con regiones fijas y sin *weight decay*, transmisión $\equiv0$ en las dos escalas (Obs. 5). La tasa «exactamente $\partial b/\partial N$» vale sólo a escala rápida (tramo 03, A5). G.3.
- **Lema 1** (L1739): $X$ finito, $\varphi$ determinista → toda órbita eventualmente periódica; escape imposible. G.10.
- **Def. 6** (L1701): ver arriba.
- Hechos con nombre no numerados de C: $\mathcal F[q]-\mathcal F[w]=T\,\mathrm{KL}(q\Vert w)\ge0$, $w$ único minimizador, $\min=-T\ln Z$ (Coq, $R$ general). $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$ (Coq). Con $W_v=W_k$: $\mathrm{tr}(\partial b/\partial N)=(1/2T)\sum_{ij}w_iw_j\lVert V_i-V_j\rVert^2$ (Coq). Tweedie: posterior = *softmax* de $\langle x,c_i\rangle-\lVert c_i\rVert^2/2$; bilineal sólo con igual norma (`TweediePosteriorIsAttention.v`); dos puntos $\pm1$: $\tanh(x/t)$.
- Citados en el tramo: Obs. 7 (K.13, L4482: $R=2$, $C_\pm=\pm1$; estable syss $|V_++V_-|<|V_+-V_-|$, $V_+<V_-$, $0<\eta<2/s$; $V_+>V_-$ repele) — la cita de C (1557) es correcta. Prop. 9 (regímenes $\beta_{\text{fast}}-\alpha_{\text{fast}}\lessgtr2$) — E.3 F8 correcta. Prop. 23(iii) (autovalor cero con $d\ge2$, $\theta_X\ne0$, con o sin *weight decay*) — B.3 1389 correcta. Obs. 13 (5761: con Def. 1 determinista, $\mathfrak E$ sin contenido). Prop. 24 (pide $W_q$ invertible).

### Afirmaciones fuertes no numeradas

- L1318, L1353–1359 $\gamma=1$, $|\lambda|=1$, $\Lambda=0$, $\kappa_0=0$ «la misma frontera a cuatro escalas»; colapso exacto en el caso bilateral (necesita $a=1$, $\gamma\ge0$).
- L1371 $|1-\eta_s\lambda|<1\iff\eta_s<2\mathrm{Re}\lambda/|\lambda|^2$ ($\mathrm{Re}\lambda>0$) (verificado). $\kappa_0>0$ necesario, no suficiente; $\kappa_0=0$ ningún paso contrae ese modo.
- L1379 $\kappa_0$ es a la regla lo que $1-\rho$ a una identidad (objeto espectral correcto; contrasta con Obs. 25).
- L1381–1390 *weight decay*: $\kappa_0\mapsto\kappa_0+\mu$ exacto sólo en el origen; en otro estacionario la penalización mueve el punto.
- L1399 brecha con función de transición syss el funcional es autovector izquierdo (Coq $2\times2$; general ∅). L1401 $\gamma$ raíz de su polinomio sólo en $\{0,1\}$ (caso bilateral). L1403 sin pesos fuerza $\gamma=1$, $\mu=-1$; con $h=(1,-\sqrt\gamma)$ vale todo $\gamma>0$ (verificado a mano).
- L1406 tasa $=0$, $R_0=1$, $|\lambda|=1$ tres lecturas del mismo cruce (J).
- L1425–1431 operador no normal: autovalores deciden el destino, la parte simétrica / valor singular el tránsito; $\|L_E\|_2>1$ posible con $\rho<1$.
- L1491 el espectro no depende de la norma (no dice: sí de las unidades).
- L1532 el *softmax* es el único minimizador de $\mathcal F[q]$; mecanizado con $R$ general.
- L1557 Obs. 7: con $V_\pm=\pm1$, $F'(0)=1+\eta/T>1$ (verificado).
- L1561 «la media posterior es esta atención, con $R$ puntos» (sólo con igual norma; tramo 03, A4).
- L1617 «complejidad-marginal vive en entropía intermedia» (choca con L1642).
- L1625–1627 $T\to\infty$: $e^{H(w)}\to R$ (Pattanaik y Xu); a $T$ finita $e^{H}\le R$. L1630 opción añadida vale $\varepsilon\lVert V_{R+1}-b\rVert$ (verificado).
- L1640–1643 $H(w)$ sola no distingue vida de muerte: disolución $H$ en el techo; a $T=0$ $H=0$ en todo patrón.
- L1662–1664 absorbente $\mathfrak E=0$; banda central $\mathfrak E>0$ (choca con Obs. 13).
- L1732 $\Lambda$ ordena el eje, no lo particiona; «escape tiene $\Lambda>0$» (falso para $x+1$).
- L1763–1766 tablero infinito: escape imposible (compacidad); finito: todo cae en ciclo (Lema 1).
- L1815 reglas escalares: caos de la ecuación lenta excluido (Poincaré–Bendixson, Prop. 13), bajo estabilidad rápida y estacionarios aislados; el iterado sí puede.
- L1819 recuento de E.3: 22 ✓, 9 ∅, 4 —, 13 = 3+8+2; marcas ~ 6, ≈ 12 (verificado a mano).
- L1830–1832 las ocho filas tienen $\gamma\neq0$; el tablero es $E$ y el patrón $P$ (imagen tomada por instancia; tramo 03, C4).
- L1843–1845 continuación = eje de columnas; meta = eje de interacción; F8 (y F4) = juego lento.

---

## Tramo 04 — paper.md 1848–2538 (Apéndices F, G, H, I), lector 04

### Símbolos y términos

- L1850–1855 F abre con la imagen tablero = $E$, patrón = $P$, regla = $S$, forma = $C$, y dice que $\gamma$ está «presente ya con una sola regla compartida» (**choca con §2.3**; tramo 04, C1).
- L1860–1864 salvedad (i): el autómata **reemplaza** ($p_{t+1}=b$, punto fijo $b=p$), la Def. 1 **suma** ($b=0$); el reemplazo es el extremo $\alpha=1$ del cableado amortiguado de K.3, $p_{t+1}=p_t+\alpha(b_t-p_t)$ (**$\alpha$ choca con la valencia**). Lo que depende sólo de $b(T)$ se traslada; Prop. 24 no.
- L1866 salvedad (ii): claves *one-hot* en $\mathbb R^m$, virtudes escalares $\varphi(i)\in\mathsf A$; $d_v$ no atada a $d$.
- L1869–1873 salvedad (iii): autodominancia de Gram $g$ (Prop. 16); a $T>0$, **métrica de bisimulación** (Ferns, Panangaden y Precup, 2004) = distancia entre conducta blanda y su sombra dura.
- L1880 «Corolario» **sin número** (rincón $T\to0$): $b=V_{i^\star}$, paseo discreto por celdas poliédricas, fronteras $\langle W_qp,C_i-C_j\rangle=0$, salto $\lVert V_{j^\star}-V_{i^\star}\rVert$ = «distancia de edición ponderada por *embedding* $c$ de H.8» (H.8 remite al Addendum de H.6, en Material suplementario, con $\phi$).
- F.2 Hecho 1 (Pérez, Barceló y Marinković, 2021): *transformer* con memoria no acotada, precisión arbitraria y atención dura, Turing-completo. Hecho 2 (Cook, 2004): regla 110 Turing-completa. Precisión logarítmica → TC⁰ (Merrill y Sabharwal, 2023).
- F.3: Clase 1 → vacío, 2 → atractor-fijo o ciclo, 3 → caos-acotado, 4 → complejidad-marginal (heurística). Figura 2: reglas 128, 108, 110, 30; semilla 7, ancho 121, 90 pasos (verificado en `analysis/fig_ca_regimes.py`).
- F.4 **lineales** = 8 sumas módulo 2 (0, 60, 90, 102, 150, 170, 204, 240); **afines** = 16 (verificado). Prop. 21(ii) llama «lineal» a las 16 (**dos objetos**).
- F.5 Hecho 3 (Turing), Hecho 4 (Culik y Yu, 1988). Cuatro límites: identificabilidad, falta de atajo (Wolfram, principio), indecidibilidad, ningún test certifica (Wolfram, 2026, blog).
- F.6 claves = vértices normalizados de $\{-1,+1\}^n$; $\langle C_i,C_j\rangle=(n-2k)/n$; $g(n)=2/n$; $V_{\max}=1$, $\delta_{\mathsf A}=2$; $T^\star=g/\ln(4(m-1)/\delta_{\mathsf A})$. Factorización: $\mathbb E[s_l]=\tanh(N_l/(T\sqrt n))$, $\mathrm{Cov}_w(C,C)$ diagonal, $b(N)=M\tanh(N/(T\sqrt n))/\sqrt n$ con $V=MC$.
- F.6.1 **lectura de recolección**: cabeza que pone $>0{,}4$ de su masa en un desplazamiento; **temperatura de fusión**: cruce $w_{i^\star}=\tfrac12$; $\Delta$ brecha de logits; $m$ rivales; **$n=96$ cabezas** (choca con $n$ bits); $T_m$ no definido antes.
- G.9 usa $T$ para la triangular de Schur y $\delta$ para un margen (**chocan** con temperatura y perturbación).
- G.12 usa $e_i$ para regiones y para la base canónica en la misma prueba.
- H.6 $\bar d$ Levenshtein sobre palabras de soporte módulo traslación (1D). H.7 $\mathcal V=\mathrm{span}\{V_a\}$, $E_\lambda$ «autoespacio» sin decir de qué mapa, $g$ codimensión (**otro $g$**). H.8 «red de $S$»: nodos $\{V_a\}$, medida $w_t$, baricentro $b$.
- I: glosario externo (Nash/miope, Reina Roja, *best-response*, Cournot, telaraña, Lotka–Volterra, potencial/Hamiltoniano, GAN/Dirac-GAN, LOLA/consensus/SGA, Routh–Hurwitz, Poincaré–Bendixson, variedad central/Hopf, Oseledets, ESS/*branching*, Price, Kripke, Wald/SPRT, autómata elemental, numeración de Wolfram, clases de Wolfram, vecindario y radio $r$). **No glosa a Lewin ni a Carse.**

### Resultados numerados (hipótesis → conclusión)

- **Obs. 20** (L2054): una cabeza cuya clave objetivo supera por $\ge\Delta>0$ el logit de cada una de sus $m$ rivales, $T>0$ → $w_{i^\star}\ge1/(1+me^{-\Delta/T})$, no creciente en $T$; $w_{i^\star}\ge\tfrac12$ si $T\ln m\le\Delta$ (suficiente). Coq ⊢ `SoftmaxGatherMargin.v`.
- **Afirmación de realizabilidad** (G.12, L2205): $W_k$ de rango $d$ → el generado de las covarianzas $\mathrm{Cov}_w(C,C)$ realizables (variando regiones, $R$, $p$, $T$) es $\mathrm{Sym}(d)$; basta $R=2$: $\mathrm{Cov}_w=w_1w_2(x-y)(x-y)^\top$. Verificada; prueba correcta.
- **Lema H.6'** (L2335): en 1D, Levenshtein sobre palabras de soporte módulo traslación es métrica en clases y $\le d_{Ham}$ a igual longitud. **Corolario** (L2342): $T<T^\star$ → $d_{Ham}=0$ → $\bar d=0$.
- **Lema de codimensión** (H.7, L2361): $g=\dim E_\lambda-\dim(E_\lambda\cap\mathcal V)\ge0$, $=0$ syss $E_\lambda\subseteq\mathcal V$; cada token sube la intersección en $\le1$; mínimo de tokens $=g$ si se eligen en $E_\lambda$. Álgebra correcta; **vacío para un jugador con $\lambda\ne1$** (tramo 04, A4). **Corolario**: $\dim\mathcal V_A\ne\dim\mathcal V_B$ → no hay biyección lineal de virtudes.
- **Pruebas de G contra el libro**: G.1 Obs. 1 ✓. G.2 Obs. 3 ✓ (usa sólo $\sum w_i=1$; $w_i\ge0$ no hace falta). G.3 Obs. 4 ✓ (la identidad; «transmisión $\equiv0$» viene de Obs. 5). G.4 Obs. 2 ✓. G.5 Prop. 2 ✓ el valor medio; **no prueba la cota $M\Delta v$** (A7). G.6 Prop. 3 ✓ (i)–(iv), verificado paso a paso. G.7 Obs. 5 ✓ como derivada **parcial con el estado congelado** (K.4), no a través del equilibrio (A8). G.8 Cor. 1 ✓; concavidad $|\lambda|(L)=\sqrt{1-L}$ ✓, margen $1-|\lambda|$ convexo y creciente en $L$ (con $a=1$). G.9 Prop. 4 ✓ en sustancia; Schur debe ser triangular inferior, «en $\mathbb C$ no hay máximo» es falso, «Bernoulli» es la cota $e$ (A6). G.10 Lema 1 ✓. G.11 Prop. 1 ✓ el límite y la uniformidad $2V_{\max}(m-1)e^{-1/T}$; **no prueba «para ningún $T_0>0$», falso para la regla constante** (A2). G.12 ✓.
- **Sin prueba en prosa en ningún lugar**: Obs. 21–26 y Cor. 8 (sólo Apéndice O). Para la Obs. 25 eso deja el `.v` con `rho = 1 - eta * mu` como única prueba (tramo 04, A1, con G.13 propuesto).
- Citados en el tramo y verificados contra su enunciado: Prop. 16(i)–(iii) (L5594; $T<T^\star$ **estricto**; «si ninguna virtud difiere, $b(T)=V_{i^\star}$ a toda $T$»), Prop. 21 ($\rho=\tanh(1/(nT))$, (ii) lineales sin umbral, (iii) no balanceadas fallan), Obs. 7 ($R=2$, $C_\pm=\pm1$, consulta $=p$), Obs. 10 ($W_{cv}=cW_q^\top$ syss gradiente; rango $d$ de $W_q,W_k$), Prop. 7(iii-bis) (simetrizable syss $bc>0$ o $b=c=0$), Prop. 9 ($\det J=2/\Delta$, $\mathrm{tr}J=(2+\alpha-\beta)/\Delta$, umbral $\beta-\alpha=2$), Cor. 2 ($\omega^2(1-\mathrm{sgn}(\alpha\beta)\rho^2)=2$), Prop. 11 ($A=\tfrac12(\Sigma-\Sigma^\top)$), Prop. 12 ($\det J=\det S_J+\lVert B_A\rVert^2$), Prop. 13 (ecuación lenta, estabilidad rápida, estacionarios aislados), Def. 6 (vacío = tablero homogéneo).

### Afirmaciones fuertes no numeradas

- L1870 «cualquier familia de vectores unitarios **distintos**» cumple $g>0$ (Prop. 16(i)).
- L1873–1875 la métrica a $T>0$ tiene tasa «exponencial en $T$» (es $e^{-g/T}$); tablero no acotado abierto (N).
- L1915–1917 los modelos reales viven en TC⁰, varios peldaños abajo de Turing.
- L1934–1936 ningún umbral fija la Clase 4: ni $|\lambda|=1$ (sin referente en autómata no aditivo) ni $\Lambda\approx0$ (el *blinker*).
- L1956 alcanzar un estado-meta **como atractor** y retenerlo es abierto (N, ítem 3).
- L1971 «predecir exige correr», nunca «verificar exige correr».
- L1987–1989 «sentir no alcanza nunca, medir exige intervenir, y en el caso universal ni intervenir alcanza» (raíz «medir»).
- L2011–2015 barrido «a $T=T^\star$»: cota de 16(ii) en el 100 %, redondeo exacto en las tres reglas; conservadurismo $3{,}34\times$ en la Vida (verificado; el caso elemental no registra el redondeo en $T^\star$, A5).
- L2037–2040 heredar la inestabilidad de la Obs. 7 al caso diagonal: argumentado y numérico, **no demostrado**.
- F.6.1 (verificado contra `artifacts/lifegpt_probe.json`): 20 lecturas, 17 cabezas, 19 en el Moore; ablación 0,54; al azar 0,92–0,99; 12 MLP 0,68; peor MLP solo 0,98; fusión mediana 1,25–2,3; garantía 0,24–0,88, nunca sobre el cruce; exactitud $\ge0{,}998$ a $T\le1{,}25$, 0,94 a 1,5, 0,73 a 2, 0,65–0,67 a $T\ge3$ (coincide con el libro, tramo 02, L1012).
- L2074–2081 tres obstrucciones: (i) un *decoder* no tiene $\mathrm{enc}$; (ii) recolección ciega al contenido es afín, la Vida no (0,1,0 en 2,3,4); (iii) cabeza por estado da Möbius monótona. Una cabeza de posición y estado en capa posterior queda fuera de las tres (coincide con tramo 01, A5).
- L2263 H.1: rotación irremovible «es $bc<0$» (falta $bc=0$, $b\ne c$; A9). *Consensus optimization* en el filo de Prop. 9 lo vuelve espiral convergente para $\varepsilon$ chico (verificado).
- L2308–2309 el umbral $\beta-\alpha=2$ es estructuralmente inestable; perturbación simétrica de traza nula deja el centro.
- L2313–2314 predicción falsable: rama $\alpha\beta>0$, $\omega\sim(1-\rho^2)^{-1/2}$; rama $\alpha\beta<0$, $\omega=\sqrt2(1+\rho^2)^{-1/2}$; no verificada contra sistema real.
- L2380 «la Proposición 1 es una [semi-conjugación no lineal]» (choca con tramo 01, A9).
- L2391–2395 con regiones fijas y sin *weight decay*, los nodos de la red de $S$ son fijos a las dos escalas; sólo insertar un símbolo mueve el esqueleto.
- L2415–2418 «Reina Roja» con **dos** regímenes (tramo 02, C2 contó tres).
- L2451–2453 (y L1198) el Dirac-GAN «coincide» con la Prop. 9: **falso**; comparten el espectro en el umbral, no el Jacobiano (A3).

---

## Tramo 05 — paper.md 2539–3161 (Apéndice J, entrada del K, K.4), lector 05

### Símbolos y términos

- J L2547–2551 *Lewin-former*: dos jugadores de atención, 8 regiones, $d=16$, entrenados con auto-destilación (EMA); mapa medido = $(p,E)$, $2d=32$ estados, **sin** copias lentas ni campo de $E$ (L2550; L2557 y L2582 lo llaman «completo», tramo 05 A8). $\lambda_{\mathrm{cult}}$ ganancia de transmisión, $\mu_{\mathrm{cult}}$ «norma» (disuelve la cultura adoptada y tira de $P$ con ganancia $\eta\mu_{\mathrm{cult}}$). $\tau$ = tasa de la copia lenta, llamada «rigidez» (es $\beta$, no $\lambda'$; tramo 05 A7). Barrido: $\beta=\tau=\eta=0.05$, $T=2$.
- J L2552 $u$ = componente del estado de $E$ a lo largo de la dirección de $b^P$; en el código, techo `cap = 1` en unidades de estado. L2579: **la brecha es $u$**; L2569: $u^*(v)$ es «la curva de reacción» (tercer objeto $\gamma$: nivel sobre velocidad, unidad de tiempo; tramo 05 A4).
- J L2553 logística de Obs. 21 con $a=g\lambda_{\mathrm{cult}}$, $m=\mu_{\mathrm{cult}}$, $g=\Vert b^P\Vert$. L2554 $R_0=g\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$ adimensional; $\lambda_0$ multiplicador del estado sin cultura, forma cerrada $1+\eta(g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}})$; tasa $g\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}$ ($1/$tiempo).
- J L2564 fases: socialización $R_0<0.85$, equilibrio, liderazgo $R_0>1.15$ (umbral de lectura; la frontera dinámica es $R_0=1$).
- J L2585 cúmulo de deriva de $P$ en $1-\eta\mu_{\mathrm{cult}}$; cruce con el autovalor de adopción sobre $g\lambda_{\mathrm{cult}}=2\mu_{\mathrm{cult}}$. L2586 residuo espectral = distancia del multiplicador predicho al autovalor más cercano en el estado asentado.
- J L2641 dos variantes del instrumento: la de registro (punto fijo en variedad casi conservada) y la que disuelve la cultura transversal (punto fijo aislado).
- K L2702 «regla» = $S$ (subjetividad) en el paréntesis, $\theta$ en el resto (tramo 05 A5). L2710–2715 cadena pensamiento → … → destino: pensamiento $=\alpha_i$, comportamiento = órbita rápida, hábito = juego lento, carácter = $\theta^*$ con $(S_J,A)$.
- K L2723 aviso: subíndice $J$ = espacio de reglas; sin él, estados ($S=V\cdot N$, $B$ bivector); $H$ entropía o Hessiano congelado. ($B$ choca con $B=f(P,E)$ en L2721; $A$ sin subíndice vive en reglas.)
- K L2736 redundancia: la conducta depende de $(W_q,W_k)$ sólo por $W_q^\top W_k=\overline W$; gauge de escala y de rotación $(OW_q,OW_k)$.
- Def. 7 (L2755): $x\in\mathbb R^n$, $x=(p,p',E,E')$; $\theta=(\theta_P,\theta_E)\in\Theta\subseteq\mathbb R^{m_P}\times\mathbb R^{m_E}$ abierto; $\theta_X=(W_q^X,W_k^X,W_v^X)$; capa rápida $x_{t+1}=F(x_t;\theta)$, $F\in C^1$; $\mathcal F_X$ de clase $C^2$, instancia $\mathcal F_P=-\ln Z_P$, $\alpha_j^P=(W_q^Pp)^\top(W_k^Pe_j)$, regiones de $P$ leídas de $E$ y viceversa; capa lenta $\theta_{k+1}=\theta_k-\eta_sg(x_k,\theta_k)$, $g$ = gradiente del juego (**parcial y miope**, estado congelado), $\eta_s\ll\eta$. (**$g$ choca** con $\Vert b^P\Vert$ de J y con la $g$ de signo opuesto de Obs. 26.)
- L2821 $h(x,\theta):=F(x;\theta)-x$ campo rápido (choca con la corrección $g\to h$ del tramo 02). $\Theta_0$ = reglas con estabilidad rápida.
- L2820 **estabilidad rápida en $\theta$** (global): $h$ tiene un único equilibrio $x^*(\theta)$, GAS para $\dot x=h$, y $\rho(D_xF(x^*))<1$. «Global alrededor de $\theta^*$» = $\Theta_0$ contiene un abierto con $\theta^*$.
- L2829 **estabilidad rápida local en $\theta^*$**: entorno $U$, rama $C^1$ de puntos fijos con $\rho<1$ en $U$; con funcionales lineales conservados (hojas de $\ker W_v^\top$), $x^*$ en una hoja y $\rho$ sobre su tangente. Global ⇒ local (función implícita), no al revés.
- L2854 condición *small-gain* (forma **separada**): $|1-\lambda'|+\eta(\Vert D_pb^P\Vert+\Vert D_Eb^P\Vert)<1$ y la de $E$ con $\mu'$; $q:=\max\{\cdot,\cdot\}<1$ (choca con $q$ de Obs. 26 y con $q$ escalar de K.4). $d_\infty$ norma del máximo por bloques.
- L2885 $\nu$ monotonía (es la $m_G$ de Obs. 25), $\varsigma$ cocoercividad, $c$ raíz del factor, $r$ radio de la bola (quinto $r$), $L$ parte simétrica, $r_A$ antisimétrica, $\mathcal P^{1/2}$ unidades de Prop. 25.
- L2926 $c_V=\Vert W_v\Vert$ piso del canal de valor; $K/T^2$ enrutamiento (debería ser $K/T$; tramo 05 A2). L2931 **criterio del canal de valor** $|1-\lambda'|+\eta c_V<1$.
- L2980 instancia escalar: $q,k$ escalares, $u=qk$ score; L3050 rebanada balanceada $W_qW_q^\top=W_kW_k^\top$, desbalance $\Delta_{qk}$; L3042 $g(q,k)=k\tanh(qk)$ ($R=2$, $c=\pm1$, $T=1$). L3046 caja $|q|\le Q$, $|k|\le K$; $M,L_m$ cota y Lipschitz de la mezcla. L3048 $m$ = valor de $\tanh$; banda $|q^2-k^2|\le c_{qk}$.
- L3061 claves de cubo, $V=MC$, $b_1=\tfrac{m_1}s\tanh a_1+\tfrac{m_2}s\tanh a_2$ ($m_i$ entradas del transporte, $s$ normalización).
- L3076 $\tau$ tasa de la copia en la matriz $\begin{pmatrix}a&b\\\tau&1-\tau\end{pmatrix}$. L3113 $\bar e:=\sum_iw_ie_i$; $y$ objetivo de predicción; $W_v^\star=y/\bar e$.
- L3139 umbral rápido-lento: $b=(V\cdot N)/C$ ↔ $\dot\theta=-\bar g(\theta)$.
- Lema 2 L3150 $\bar g(\theta):=g(x^*(\theta),\theta)$; **Jacobiano del juego** $J:=D\bar g$.

### Resultados numerados (hipótesis → conclusión)

- **Def. 7** (L2755): ver arriba. O: ◐ (la capa rápida acoplada sólo con copias congeladas, escalar; $F$ entero sin instanciar en Coq).
- **Obs. 5** (L2779): instancia de atención → $Z_X$ no contiene $W_v^X$, $\nabla_{W_v^X}\mathcal F_X=0$ (derivada **parcial**, estado congelado, por L2773), el flujo lento deja $W_v$ intacta; con *weight decay* la lleva a $0$; con $W_v=0$ la capa rápida tiene autovalor $1$. G.7; O ⊢.
- **Obs. 17** (L2789): $b=\sum w_iV_i$ acopla por enrutamiento ($W_q,W_k,T$) y valor ($W_v$); $W_v=0$ ⇒ $b\equiv0$; pesos uniformes ⇒ $b=\tfrac1R\sum V_i$. O ⊢.
- **Obs. 18** (L2800): $\beta=\beta_P\in(0,1]$, conducta apagada → $d=p-p'$ cumple $d_{t+1}=(1-(\lambda'+\beta))d_t$, $\beta p+\lambda'p'$ se conserva, espectro $\{1,1-(\lambda'+\beta)\}$; consenso neutro; $0<\lambda'+\beta<2$ contrae, $=2$ período 2, $>2$ separa. El barrido de J no recorre $\lambda'$. Verificado a mano. O ⊢.
- **Lema 2** (L3146): estabilidad rápida local en $\theta^*$, $F\in C^1$, $\mathcal F_X\in C^2$ → (i) $x^*\in C^1(U)$, $D_\theta x^*=(I-D_xF)^{-1}D_\theta F$ (con hojas, sobre la tangente: en el `.v`, no en el enunciado; tramo 05 A17); (ii) $\bar g\in C^1$, $J_{XX}=\nabla^2_{\theta_X\theta_X}\mathcal F_X+\nabla^2_{\theta_Xx}\mathcal F_X\,\partial_{\theta_X}x^*$, $J_{XY}=\nabla^2_{\theta_Xx}\mathcal F_X\,\partial_{\theta_Y}x^*$; $J$ no simétrico en general. K.15; O ⊢.
- **Afirmaciones mecanizadas sin número** (K.4): *small-gain* separada → el par escalar con copias congeladas contrae en $d_\infty$, punto fijo único y existente, convergencia geométrica $q^k$, flujo con $\mu_\infty(D_xF-I)\le q-1$; región no vacía syss $|1-\lambda'|+\eta c_V<1$ bajo la **forma supuesta** $K/T^2+c_V$; con $\lambda'=0$ la forma separada es imposible. Escalar: $u_{n+1}\ge u_n(1+\eta_s(\tanh u_n-\mu))^2$; $\dot u=2u(\tanh u-\mu)$ en $q=k$, $\dot u=-2u(\tanh u+\mu)$ en $q=-k$; $u^*=\mathrm{artanh}\,\mu$ syss $\mu<1$; $\dot\Delta_{qk}=-2\mu\Delta_{qk}$; desbalance por $(1-\eta_s^2\tanh^2)$; campo Lipschitz en cajas con $M+KL_mQ+K^2L_m$; no globalmente Lipschitz (rayo $(u/n,n)$, cociente $\sim n^2$); $\sup_u|u\tanh'u|\le1$ (real $\approx0.45$, verificado); $\begin{pmatrix}a&b\\\tau&1-\tau\end{pmatrix}$ Schur-estable para $0<\tau\le1$ si $|a|+|b|<1$ (verificado por Jury).
- Citados en el tramo y verificados: Obs. 7 (L4482: existencia $|V_++V_-|<|V_+-V_-|$, $V_+<V_-$, $0<\eta<2/s$; en esa rama ODE global y mapa con $\eta L<2$; K.4 L2952 omite la existencia). Prop. 9 (capa rápida afín, $|\alpha\beta|<1$, estabilidad rápida global por Prop. 3; Nash miope estricto; tres regímenes por $\beta-\alpha\lessgtr2$) ✓. Prop. 6(iii) (estacionario del flujo no implica de los objetivos reducidos) ✓. Hecho 5 (K.5, L3407: Borkar; pasos decrecientes, Lipschitz global, estabilidad rápida, acotación casi segura) **usado nueve veces antes de enunciarse**. Prop. 24 citada sin $W_q$ invertible ni regiones admisibles (L3107). K.13 L4711: copia lenta, 144 de 144, medido y local.

### Afirmaciones fuertes no numeradas

- L2543 la frontera medida cae donde $R_0=1$ con corrimiento acotado. L2619 $|\lambda_0|$ coincide con $1+\eta\cdot$tasa a $3\times10^{-5}$ en las 13 configuraciones (verificado contra `lewin_sweep_*.json`).
- L2621–2625 residuo sin cultura $\le9\times10^{-5}$; establecido $10^{-4}$–$4\times10^{-3}$; desvío de tasa $1{,}7$–$10{,}5\,\%$ en 7 de 8 con $R_0>1$; la octava $55\,\%$ (verificado a mano).
- L2632 la lectura ciega $\lambda_{\mathrm{cult}}-\mu_{\mathrm{cult}}$ falla el espectro por $>10^{-2}$, razón $>20\times$ (no verificado: el espectro no se archiva por barrido).
- L2640–2651 18 cruces, 595 corridas, $\mu_{\mathrm{cult}}\in[0.1,2.2]$; desplazamiento $\propto\mu_{\mathrm{cult}}^{0.96}$; fracción del presupuesto $1{,}98$–$2{,}14\times10^{-4}$; signo sistemático (más transmisión que la forma cerrada); origen de la constante **abierto**; cultura en el cruce $1{,}4$–$4{,}2\times10^{-2}$ (verificado contra `lewin_crossing_budget.json`).
- L2653–2663 selección por autovector, solapamientos $0{,}70$–$0{,}73$ (segundo $\le0{,}06$) y $0{,}52$–$0{,}96$ (segundo $\le6\times10^{-4}$); ventana $5{,}2\times10^{-6}$, fila más cercana a $76\times$ (verificado).
- L2569–2571 $\hat\gamma=0.5491$ contra $0.5497$, error $9{,}5\times10^{-4}$, razón sesgo/predicho $\to0.97$ (verificado contra `gamma_two_level.json`). Esa $\gamma$ tiene unidad de tiempo (tramo 05 A4); ninguna frase la compara con $1$.
- L2575–2576 $u^*$ colapsa a $0$ y tiene techo $1$: cumple la clase de Obs. 23; no mecanizado.
- L2696–2698 Teorema 1 «criterio exacto», «local y condicional».
- L2717–2721 el destino no se hereda del carácter individual (Prop. 9: dos jugadores impecables, juego que escapa); lo decide $\beta_{\text{fast}}-\alpha_{\text{fast}}$ — «el $B=f(P,E)$ de Lewin, leído en las reglas».
- L2735–2749 dirección neutra: $0\in\mathrm{spec}(J)$ en todo equilibrio no trivial sin regularizar (⊢ escalar); con *weight decay* en la instancia escalar, $J=\mu I$ en el origen y silla en $u^*$; regla nula único estacionario sobre puntos fijos de $F$ con $W_v$ inyectiva, Nash miope estricto, $J=\mu I$; su estabilidad rápida pide canales cruzados opuestos (K.6); a $d\ge2$ queda el gauge de rotación.
- L2839–2849 cuatro avisos: Prop. 4 = certificado local; la estabilidad rápida se enuncia para la ODE (Hecho 5); en Prop. 9 es teorema; **ninguna clausura de K analiza $F$ con las copias**; excepción Prop. 25 (copias congeladas, canal lineal, recíproco, convergencia sin unicidad). L2851 copias vivas: **abierto**.
- L2879–2882 la instancia saciada viola *small-gain*: Schur-estable y contractiva euclídea 24/24, bloques 4/24, cruzada > margen propio 20/24, ganancia propia $0.58$–$0.99$ (verificado; la cuenta usa la forma **por bloques**, sin $\lambda'$).
- L2892 $r_A<1\,\%$ de $L$, «$\varsigma=1/L$ a 2 %» (la cota llega a 6 %; tramo 05 A16); en unidades $\mathcal P^{1/2}$, $r_A=0$ y $\eta_0=2/\lambda_{\max}(\mathcal P^{1/2}H\mathcal P^{1/2})$.
- L2898–2901 estabilidad rápida local del par = teorema bajo $\nu,\varsigma$; certificadas en las 24 por cálculo; unicidad global falsa (multiestabilidad, K.13).
- L2936–2963 «sin rigidez de identidad no hay vía *small-gain*»; «aprender rápido o identidad floja, no las dos»; la auto-destilación «es lo único que pone el término del lado derecho» — **falso fuera de la forma separada** (tramo 05 A1).
- L2965–2968 de las cuatro hipótesis del Hecho 5 quedan las mitades lentas (falsas en su forma global) y los pasos decrecientes (diseño).
- L2974–2984 sin regularizador $\mathcal F$ no tiene piso por el rayo $W_q\mapsto cW_q$; en la instancia escalar los iterados divergen desde todo $\theta_0$ fuera de los ejes.
- L2992–2995 el Teorema 1 sigue cierto; sin acotación, la ecuación lenta deja de ser el límite del algoritmo.
- L3009 con $\mu>\Vert p\Vert R_E/T$ la energía es coerciva; por debajo, sin piso ($-\ln(2\cosh u)+\mu u$, $\mu<1$). L3022 con $\mu>\sup_k\Vert p_k\Vert R_E/T$ los iterados van al origen; por encima, único estacionario $\theta=0$ (la regla nula, rápido-estable sólo con canales cruzados opuestos).
- L3039–3040 aprender $\overline W$ con $\tfrac\mu2\Vert\overline W\Vert_F^2$ da piso para todo $\mu>0$.
- L3042–3044 la Lipschitz global del campo lento es **falsa**; el *weight decay* no la repara.
- L3048 el contraejemplo del rayo no es alcanzable: el desbalance se contrae (Marcotte, Gribonval y Peyré, 2025, referencia 105).
- L3053 logística de J y ley $\dot u=2u(\tanh u-\mu)$: misma forma normal con papeles invertidos; $T_c=\sigma_{\min}(C)$ rompe al calentar, Curie–Weiss al enfriar; *weight decay* = radio de la cuenca.
- L3056 Lipschitz sobre la banda: composición abierta; la banda no es convexa; pendiente numérica $\to1/T$.
- L3058–3067 con claves de cubo y transporte lineal, la ganancia cruzada es el fuera-de-diagonal del transporte, $\le|m_2|/s$; alcance $n=2$.
- L3069–3089 descongelar las copias: imposible en norma del máximo, también ponderada (filas estocásticas); posible en euclídea; la unicidad se decide contando ceros de $b$ (único en claves de cubo).
- L3093–3101 a pesos uniformes, $c_V=\Vert W_v\Vert$ exacto: un desplazamiento coherente del entorno no tiene descuento $1/R$; criterio $|1-\lambda'|+\eta|W_v|<1$.
- L3103–3111 por *small-gain*, la región estable queda fijada en la inicialización ($W_v$ quieta); la condición exacta (Prop. 24/25) depende de $W_q$, que el flujo sí mueve.
- L3118–3122 aprender a predecir cumple el criterio syss $|1-\lambda'|+\eta|y|/|\bar e|<1$.
- L3130–3133 «la libertad-de-meta cobra continuación … se desestabiliza» — tensión por pendiente y certificado por estabilidad (tramo 05 A3).
- L3135 Prop. 9 es el único resultado con dos jugadores co-evolucionando sin congelar nada, sin copias lentas.
- L3142–3143 la estabilidad rápida local es todo lo que consumen Lema 2 y Teorema 1; la global la pide el Hecho 5 y es falsa en instancias (K.13).
- **Hecho verificado para la Observación 25** (tramo 05 C1): para todo $DG$ con $S_G\succeq m_GI$ y todo $\eta>0$, $\Vert I-\eta DG\Vert_2\ge1-\eta m_G$, luego $\gamma_{\max}(1-\Vert I-\eta DG\Vert_2)\le\eta$. El lazo vale sin condición con el margen **de un paso**; con el radio espectral, sólo si $A_G$ anula un modo lento.

---

## Tramo 06 — paper.md 3162–3699 (K.1, K.2, K.3, K.5, K.6, K.7), lector 06

### Símbolos y términos

- L3168 $m$ = dim $\Theta$ (cruce de Hopf a $m=2$); $l_1$ primer coeficiente de Lyapunov; convención: se calcula sobre $\dot\theta=-\bar g$, parte lineal $-J$.
- L3179 $\langle e\rangle_w$ centroide ponderado de las regiones; $b=W_v\langle e\rangle_w$.
- L3189 **dicotomía** (1): con $W_v$ inyectiva, o la capa rápida equilibra (juego congelado) o no equilibra (falla por **ausencia**). L3241 «dicotomía completa» (2): inyectiva / singular (**otro par**).
- L3207 «$W_v$ singular» = no inyectiva; L3237 = no suprayectiva (**dos núcleos**, tramo 06 A1).
- L3213 **consulta efectiva** $q=W_k^\top W_qp/T\in\mathbb R^{d_e}$; $\alpha_j/T=\langle q,e_j\rangle$; $Z(q)=\sum e^{\langle q,e_i\rangle}$ sin $T$ (choca con $q$ de *small-gain*, K.4). $q^*$, $w^*$ de equilibrio; $p^*=T(W_k^\top W_q)^{-1}q^*$.
- L3220 $H_{\max}(\text{regiones})$ entropía máxima entre distribuciones de centroide cero; $\mathcal F_P(x^*)=-H_{\max}$.
- L3244 **hoja**: $\{\ell\cdot(\beta p+\lambda'p')=c\}$, $\ell^\top W_v=0$; estabilidad rápida **relativa a la hoja**: $\rho(D_xF|_{\text{hoja}})<1$.
- L3254 $DG$ jacobiano del sistema conjunto, $H_s$ su bloque rápido; $\det J=\det DG/\det H_s$ (Schur). L3257 «constante de hoja» = parámetro del pliegue.
- K.2 L3286 $b=Q(K^\top V)$ ($Q,K,V$ matrices; $K$ choca con $K=\mathrm{diag}(\upsilon_P,\upsilon_E)$ de L3288). L3290 $M_{\text{lin}}$ matriz lineal de la capa rápida del régimen. L3305 $V_i=v_ix+c_i\theta$, $\alpha=\sum\langle q,k_i\rangle v_i$, $\upsilon=\sum\langle q,k_i\rangle c_i$, $b=\alpha x+\upsilon\theta$.
- K.3 L3344 cableado amortiguado $p_{t+1}=(1-\alpha)p_t+\alpha b(p_t)$, $\alpha\in(0,1)$ (choca con valencia); $K=\mathrm{conv}\{V_i\}$ (**tercer $K$**); $c=\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2/T$.
- K.5 L3410 Hecho 5: pasos $a_k$ (rápido), $b_k$ (lento; choca con conducta); $h$ campo rápido, $g$ gradiente miope (signo de Def. 7); $M^{(i)}$ martingalas.
- Def. 8 (L3445): estacionario $\bar g(\theta^*)=0$ (primer orden propio, estado congelado); **Nash local miope**: cada $\theta_X^*$ mínimo local de $\theta_X\mapsto\mathcal F_X(x^*(\theta^*);\theta_X)$; pide estabilidad rápida local (K.4).
- Prop. 23 L3478: $\mathcal F_X^\mu=-\ln Z_X+\tfrac\mu2\Vert\theta_X\Vert^2$; $s$ parámetro del rayo; $k$ grado de la valencia, $m$ de la penalización (**otro $m$**); $\varphi(\beta)=\ln Z$ sobre el rayo, $\varphi'=\langle\alpha\rangle_w/T$, $\varphi''=\mathrm{Var}_w(\alpha)/T^2$. (vi): $s_i(\Theta)$ inclinación propia (**otro $s$**), $L(\Theta)=\min_q\ln Z$, $R_e=\max\Vert e_i\Vert$ (choca con $R_E$).
- L3542 grupos de simetría: $GL(d)$ con $\mu=0$, $O(d)$ con $\mu>0$; variedad normalmente hiperbólica (Fenichel).
- L3587 regla nula: $c_X=\eta W_v^X/R$; $\chi(z)$ polinomio característico escalar.
- L3612 $\beta=s^k$ temperatura inversa (choca con tasa de la copia $\beta$, L3570); $\varphi''$ capacidad calorífica.
- L3628 **proyección-I** del *prior* $\pi_\Theta\propto e^{s(\Theta)}$ sobre distribuciones de centroide cero (Csiszár).
- L3660 «el algoritmo miope es el agente que no sondea».
- Teorema 1 L3666: $\kappa_0:=\min\mathrm{Re}\,\mathrm{spec}J$ (margen **asintótico**); $\delta,c,\zeta$.

### Resultados numerados (hipótesis → conclusión)

- **Hecho 5** (L3407, Borkar): esquema de dos escalas con ruido; estabilidad rápida (global; $x^*$ Lipschitz en compactos), Lipschitz global de los dos campos, pasos decrecientes ($\sum a_k=\sum b_k=\infty$, $\sum(a_k^2+b_k^2)<\infty$, $b_k/a_k\to0$), martingalas con segundo momento acotado, acotación a.s. → a.s. $\Vert x_k-x^*(\theta_k)\Vert\to0$ y $\theta_k$ a un conjunto internamente encadenado-transitivo de $\dot\theta=-\bar g$. Importado. Pasos constantes: error $O(\eta_s/\eta+\eta_s)$ (K.14; **comparar en tramo 09**).
- **Def. 8** (L3445): ver arriba.
- **Prop. 6** (L3454): (i) Nash local miope ⇒ estacionario; (ii) recíproco falso; con $\nabla^2_{\theta_X\theta_X}\mathcal F_X\succ0$ en ambos y continuo → Nash local miope estricto; (iii) estacionario del flujo no implica estacionario de los reducidos $\bar{\mathcal F}_X(\theta)$; término extra $(\partial_{\theta_X}x^*)^\top\nabla_x\mathcal F_X$. K.16.
- **Prop. 23** (L3477): $\theta_X=(W_q,W_k)$, $\mu\ge0$, todo estado $x$, $\theta_X\neq0$ estacionario del objetivo propio → (i) curvatura del rayo $-\tfrac4{T^2}\mathrm{Var}_w(\alpha)$; (ii) valencias no todas iguales → no es Nash miope en ningún estado; (iii) $d\ge2$ → $0\in\mathrm{spec}J$, Teorema 1(i) no se aplica en ningún estacionario no trivial factorizado; en $\theta=0$ con $\mu>0$ y $W_v$ inyectiva, $J=\mu I$, y el Teorema 1(i) se aplica donde la capa rápida es estable; (iv) $\mu>0$ → balanceado, $\overline W\propto p\langle e\rangle_w^\top$ de rango $\le1$, $\tfrac12\Vert\theta\Vert^2=\Vert\overline W\Vert_F$, silla sobrevive al cociente ($-\mathrm{Var}/T^2$); (v) grado $k$, penalización $m$, $\mu>0$: $f''(1)=k(m-k)\varphi'-k^2\varphi''$; $m\le k$ silla forzada; mínimo syss $(m-k)T\langle\alpha\rangle>k\mathrm{Var}$; coercividad: $m>k$ siempre, $m=k$ syss coeficiente $>\alpha_{\max}/T$ (factorizadas: $\mu>\Vert p\Vert R_E/T$); (vi) $\alpha_i/T=s_i(\Theta)+\langle q,e_i\rangle$, $s$ afín → $L=\min_q\ln Z$ convexa, $\nabla L=\langle\partial s/\partial\Theta\rangle_{w^*}$; con $s_i=\langle e_i,\Theta e_i\rangle$ sin mínimo local; con $\mu\Vert\Theta\Vert_F^2$, $2\mu>R_e^4$ → fuertemente convexo, único $\Theta^*=\langle ee^\top\rangle_{w^*}/(2\mu)$. K.26; O ◐ (las cinco primeras ⊢; la instancia por intervalos fuera de Coq). Verificado a mano (i)–(v).
- **Teorema 1** (L3666): $\theta^*$ estacionario de $\bar g$, estabilidad rápida local (rama $C^1$, $\rho(D_xF)<1$ en un entorno; sobre la tangente de la hoja si $W_v$ «singular») → (i) $\kappa_0>0$ ⇒ localmente exponencialmente estable ($c e^{-\zeta t}$); (ii) algún $\mathrm{Re}\lambda<0$ ⇒ inestable; (iii) $\kappa_0=0$ inconcluso. K.17; O ◐ (2×2 completo; dim. general sólo el núcleo de (i)). Coincide con libro L105.
- **Lema KM** (K.3, L3351): $K$ convexo, cerrado, acotado, no vacío; $b:K\to K$ continua no expansiva → (i) punto fijo (Brouwer); (ii) $\alpha\in(0,1)$, KM converge a un punto fijo, no necesariamente único (Opial).
- **Lema Banach** (K.3, L3366): $T>\Vert W_q\Vert\Vert W_k\Vert\Vert W_v\Vert R_E^2$ estricto, $c<1$ → (i) $b$ $c$-Lipschitz; (ii) único $p^*$, todo $\alpha\in(0,1]$ converge con factor $(1-\alpha)+\alpha c$; (iii) $\dot x=b(x)-x$ GES; (iv) $\Vert D_xF(p^*)\Vert<1$. Un jugador, $R$ general. O ◐ (`opnorm2_le` con $K/T^2$ = norma al cuadrado, coherente con $c$).
- **Afirmaciones mecanizadas sin número**: K.1 congelamiento (`SlowRuleGameFrozenAtFastEquilibrium.v`, 0 Hypothesis; con *weight decay* $J=\mu I$, dicho en el `.v` y en O, **no en K.1**); hoja conservada (`value_kernel_gives_a_conserved_leaf`: toma $\ell\cdot u=0$ como hipótesis); proyección-I (`EquilibriumIsIProjection.v`); regla nula escalar ($\chi(1)=-c_Pc_E\beta_P\beta_E$; testigo $46(91/92)^t$).
- Citados y verificados: Prop. 9 ($|\alpha\beta|<1$, $\Delta\in(0,2)$; K.2 L3314 cita sólo $\Delta>0$), 9(iv), 9(v), 9(vi) existen; Def. 9 ($0\notin\mathrm{spec}J$) ✓; Obs. 11 $\varphi=\ln Z(W_qp)$ con $T$ dentro de $Z(N)$ y Prop. 24 $\ln Z(W_qp/T)$ con $Z(q)$ sin $T$: **mismo $\varphi$, no hay $T$ doble** (pendiente del tramo 03 cerrado).

### Afirmaciones fuertes no numeradas

- L3164–3166 en la instancia lineal-cuadrática $\bar g=J\theta$ exacto, $l_1\equiv0$.
- L3176–3187 en un punto fijo de $F$ con $W_v$ inyectiva, para todo $\lambda'$: $p'=p$, $b=0$, $\langle e\rangle_w=0$, $\bar g\equiv0$, $J=0$ — **sin *weight decay*, no dicho** (tramo 06 A2).
- L3211–3229 con $W_v$ inyectiva, regiones dadas, origen interior: $w^*$ depende sólo de las regiones; $\mathcal F_P(x^*)=-H_{\max}$, independiente de reglas y $T$; contra entorno inerte el objetivo reducido es constante; «la agencia es propiedad del acoplamiento: el $B=f(P,E)$ de Lewin, leído en las reglas».
- L3234 300 configuraciones: pesos $3\times10^{-17}$ (por construcción, tramo 06 A7), $\ln Z=H$ a $3\times10^{-11}$.
- L3241–3243 «$\rho(D_xF)<1$ y $J\neq0$ nunca a la vez» — vale con $W_v$ cuadrada y sin *weight decay* (A1, A2).
- L3249–3261 con $\overline W$: espectro de $J$ real (imag. $\le1{,}6\times10^{-7}$); nodo-silla dentro de la región rápido-estable en la rama vecina; la rama propia pliega con $\rho>1$. «Las únicas» reglas con instancia (A4: medido, no probado).
- L3266–3271 dos ejes de relajación (núcleo, cableado); la esquina *softmax* + aditivo en K.10.
- L3288 si el campo fuera $-H\theta$ con $H\succeq0$ simétrica, ciclo y escape imposibles.
- L3290 multiestabilidad 7/24 (coincide con L989).
- L3396–3400 familia $C=V=(-1,0,1)$: umbral verdadero $T^*=2/3$ (verificado), la cota da $T\ge1$, brecha 50 %.
- L3421–3428 Hecho 5 no exige equilibrio global de la lenta; cubre ciclos y órbitas neutras.
- L3466–3474 Hessianos propios $\succ0$ no implican estabilidad del flujo (Prop. 9, Hessianos $\equiv1$).
- L3537–3545 a $d\ge2$ un atractor no-Nash con $\kappa_0>0$ es imposible con factorizadas; a $d=1$ el *weight decay* quita el cero.
- L3548–3555 en los 12 factorizados, $J$ tiene un autovalor negativo además del cero; 5 con hoja estable; «tres a menos de $4\times10^{-5}$» (**son dos**, A3); un rayo rescatado por el término indirecto.
- L3557–3566 $k=3$: 34 estacionarios, 56 rayos, curvatura = (v) a $10^{-10}$, $\le-\mu$, $\kappa_0<0$ en todos; dos ceros por jugador. Grado uno ($\mu\Vert\overline W\Vert_F$): 4 estacionarios, $\kappa_0<0$; grado dos: 3 de 25 instancias.
- L3568–3581 instancia del Teorema 1(i) sobre $F$ por intervalos: $d=2$, 3 regiones de banco + estado del otro, $W_v$ rango uno, $\lambda'=\beta=0{,}3$, $\eta=0{,}1$, $T=1$, $\mu=0{,}05$; Krawczyk, $\rho<1$ y $J$ positivo-estable por Lyapunov; peso máximo $0{,}29$, $\kappa_0\approx0{,}033$, $\rho\approx0{,}9998$; control: signo de $W_v$ invertido a $\eta=0{,}01$ da $\rho\approx1+7\times10^{-6}$. Fuera de Coq.
- L3593–3602 regla nula: $c_Pc_E>0$ autovalor $>1$; $=0$ autovalor 1; signos opuestos necesarios; 20 000 sorteos: 0/14 249, 3885/4456, 2/1295 (verificado corriendo el guion; **sin artefacto**, A5).
- L3604–3623 congelamiento y silla = primeros dos cumulantes de las valencias bajo $w$; el congelamiento clasifica los acoplamientos lineales homogéneos (O: a lo sumo tres regiones).
- L3622 «con regiones de dimensión mayor que $d$ … aparece la hoja conservada» — **falso** bajo las hipótesis de la Obs. 11 ($\ker W_v^\top=0$; A1).
- L3625–3646 el juego lento es un juego sobre *priors*: primer momento → congelado; medida de referencia → vive; sin normalizar, energía cóncava, el jugador infla su partición; la lectura KL de Friston exacta sólo con *priors* normalizados (óptimo: cualquier *prior* centrado); 300 configuraciones, 1495 sin violación.
- L3648–3660 Obs. 2 (epistémica) ≠ Prop. 6(iii) (algorítmica); el miope es el agente que no sondea.
- L3687–3689 la hipótesis del Teorema 1 la satisfacen la rama saciada de dos jugadores (K.4) y $F$ con copias vivas relativa a la hoja (K.6).
- L3696–3697 para *softmax* real ninguna instancia satisface las cuatro hipótesis del Hecho 5: el Teorema 1 vale, el puente no.
- Pendientes del relevo: Obs. 25 **no se repite** en el tramo; «sin rigidez no hay *small-gain*» **no se repite**; $T$ doble en $\varphi$: **no** (dos convenciones de $Z$).

---

## Tramo 07 — paper.md 3700–4131 (K.8–K.12), lector 07

### Símbolos y términos

- L3703 $J=S_J+A$, $S_J=\tfrac12(J+J^\top)$ cooperativa, $A=\tfrac12(J-J^\top)$ adversarial (juego **lento**).
- L3717 $b,c,d$ entradas de $J$ en $m=2$ **sin definir** en el enunciado; $D=\mathrm{diag}(d_1,d_2)$ similaridad (unidades por jugador).
- Def. 9 (L3744): Reina Roja rotacional, ver abajo. L3764 Reina Roja **escalar** $:=\gamma=u'(v)>1$ (Prop. 8).
- L3774 $\mathrm{vel}_P=f(e-p)$, $\mathrm{vel}_E=g(e-p)$, $f,g$ estrictamente crecientes (**$f,g$ chocan**).
- L3800 $M=\bigl(\begin{smallmatrix}0&1\\\gamma&0\end{smallmatrix}\bigr)$ (bilateral, $a=1$), parte antisimétrica $\tfrac12(1-\gamma)$.
- Prop. 9 (L3833): $\alpha_{\text{fast}},\beta_{\text{fast}}$ pendientes rápidas; $\Delta_{\text{fast}}=1-\alpha\beta\in(0,2)$ (definido dos veces; llamado «discriminante», no lo es); $\omega_{\text{cycle}}=\sqrt{2/\Delta}$; $x_i^+$ próximo estado propio; $\mathcal F_P=\tfrac12(x_P^+-x_E)^2$, $\mathcal F_E=\tfrac12(x_E^++x_P)^2$.
- L3879 $\bar{\mathcal F}_X(\theta):=\mathcal F_X(x^*(\theta);\theta_X)$ objetivo reducido; Nash diferencial estricto (Mazumdar, Ratliff y Sastry, 2020).
- Cor. 7 L3931 $J^{\text{full}}$ Jacobiano no miope; $D:=\mathrm{diag}(J_{PP},J_{EE})$ (**otro $D$**).
- L3948 extensión: $A_{\text{fast}},C_{\text{fast}}\in\mathbb R^{n\times n}$, $x_P\in\mathbb R^n$ (**$n$ = dim de cada jugador**), $P_{\text{fast}}=(I-AC)^{-1}$, $Q_{\text{fast}}=(I-CA)^{-1}$.
- K.10 L3973 cuatro ejes relajados: núcleo, cableado, rama, lazo. $W_{qv}=W_qW_v$.
- Obs. 6 L4010: $G$ = bloques apilados $\nabla^2_{\theta_Xx}\mathcal F_X$; $\Sigma=G\,D_\theta x^*$; $H$ blockdiag de Hessianos propios; $K\in\mathbb R^{n\times m}$ (usado antes de definirse); $n=\dim x$, $m=\dim\theta$; $\tilde F=F+K(\theta-\theta_0)$; $g$ pendiente arbitraria en $\tilde u$ (**otro $g$**).
- Prop. 10 L4035: $\widehat\Sigma$, $\widehat A$, $\widehat B_A=\iota^{-1}(\widehat A)$, $\widehat H$ exacto, $\widehat S_J=\widehat H+\tfrac12(\widehat\Sigma+\widehat\Sigma^\top)$.
- K.12 L4079 $L=\min_q\ln Z$ mínimo parcial; $\Phi$ log-partición de la unión (Prop. 25); L4084 fila con $\dot p=W_v\langle e\rangle_w$ y $g$ **sin definir** (Prop. 24 usa $\langle C\rangle_w$); L4088 $\beta=s^k$, $m$ grado de la penalización.
- L4100 tres modos de fallo de la estabilidad rápida global (canal lineal): ausencia, repulsor, multiestabilidad; la rotación no es fallo.

### Resultados numerados (hipótesis → conclusión)

- **Prop. 7** (L3703): $J$ real, $J=S_J+A$ → (i) $\lambda_{\min}(S_J)\le\mathrm{Re}\lambda\le\lambda_{\max}(S_J)$, $|\mathrm{Im}\lambda|\le\Vert A\Vert_2$; (ii) $S_J\succ0$ → positivo-estable, $\theta^*$ estable (Teorema 1(i), con sus hipótesis); (iii) $A=0$ → espectro real; $\mathrm{Im}\lambda\neq0$ exige $A\neq0$; (iii-bis) $m=2$: $DJD^{-1}$ simétrica syss $bd_1^2=cd_2^2$; existe syss $bc>0$ o $b=c=0$; $A\neq0$ es etiqueta de unidades; la cota (i) optimizada es exacta si $bc>0$; **dice además** «en $m=2$ el mínimo se alcanza» (falso con uno solo de $b,c$ nulo) y el retardo (resultado de K.13 sobre la capa **rápida**; K.18 no lo prueba); (iv) $\mathrm{tr}S_J<0$ → inestable. K.18; O ⊢.
- **Def. 9** (L3744): $\theta^*$ estacionario, $0\notin\mathrm{spec}J$, $J$ no positivo-estable, todo $\lambda$ con $\mathrm{Re}\lambda\le0$ tiene $\mathrm{Im}\lambda\ne0$. Necesarias: $A\ne0$, $S_J\not\succ0$ (⊢ en dim. general).
- **Prop. 8** (L3764): Reina Roja escalar ($\gamma>1$) y rotacional (Def. 9) independientes, testigos LQ: $(\alpha,\beta)=(0,3/2)$ y $(-1{,}1;0{,}9)$ (K.24, verificado). O ⊢.
- **Prop. 9** (L3833): $x\in\mathbb R^2$, $\theta\in\mathbb R^2$, capa rápida afín, $|\alpha\beta|<1$, objetivos de arriba → (i) estabilidad rápida global (mapa y EDO); $x^*=((\theta_P+\alpha\theta_E)/\Delta,(\beta\theta_P+\theta_E)/\Delta)$; (ii) $\bar g=J\theta$, $J=\frac1\Delta\bigl(\begin{smallmatrix}1-\beta&\alpha-1\\1+\beta&1+\alpha\end{smallmatrix}\bigr)$, $\mathrm{tr}J=(2+\alpha-\beta)/\Delta$, $\det J=2/\Delta$, único estacionario $0$; (iii) Hessianos congelados $\equiv1$, Nash miope estricto; (iv) global: convergente $\beta-\alpha<2$, ciclo $=2$ ($\pm i\omega$), escape $>2$; espiral syss $(2+\alpha-\beta)^2<8\Delta$; (v) $S_J$, $A=\frac{2+\beta-\alpha}{2\Delta}\bigl(\begin{smallmatrix}0&-1\\1&0\end{smallmatrix}\bigr)$; ciclo y escape en espiral = Def. 9; escape real = escalada sin rotación; (vi) $\bar{\mathcal F}_X=\tfrac12\bar g_X^2$, $0$ mínimo global, Nash diferencial estricto del reducido salvo $\beta=1$ o $\alpha=-1$. K.19; O ⊢. **Todo verificado a mano.**
- **Cor. 2** (L3912): $\rho=\sqrt{|\alpha\beta|}$ → $\omega^2(1-\mathrm{sgn}(\alpha\beta)\rho^2)=2$; rama $\alpha\beta>0$: $\omega\to\infty$ con $\rho\to1^-$; $\alpha\beta<0$: $\omega<\sqrt2$. Cita la forma $(1-\rho)^{-1}$ de Prop. 11(ii), que pide $D_xF$ normal (aquí no lo es). K.20; O ⊢.
- **Cor. 7** (L3928): LQ, $n=1$ → $J^{\text{full}}=\mathrm{diag}(J_{PP},J_{EE})J$; $\det J^{\text{full}}<0\iff\alpha<-1\lor\beta>1$ (dentro de $|\alpha\beta|<1$), región abierta que corta $\mathrm{tr}J>0$; $\alpha\ge-1$ y $\beta\le1$ unilaterales evitan la silla. `CouplingNonMyopicLQ.v` (además: $\mathrm{tr}J^{\text{full}}\ge0$ siempre). O ⊢.
- **Extensión vectorial** (L3947, sin número): $\mathrm{spec}(M)^2=\mathrm{spec}(AC)$ sin conmutar; punto fijo y $J$ por bloques; la clasificación por traza falla para $n\ge2$ (contraejemplo verificado: $\mathrm{tr}J=2/3$, par con $\mathrm{Re}\approx-0{,}142$). Sin mecanizar.
- **Obs. 6** (L4008): $F$ contracción uniforme en $x$ (norma equivalente a la del máximo), $G\ne0$, $m\ge2$, $K$ cualquiera → $\tilde F(\cdot;\theta_0)=F(\cdot;\theta_0)$ y $D_\theta\tilde x^*=(I-D_xF)^{-1}(D_\theta F+K)$ recorre $\mathbb R^{n\times m}$; $A$, $B_A$ no identificables. **«y el régimen Reina Roja»: falso con $G$ de rango $<m$** (tramo 07, A1); vale con $G$ de rango $m$. K.21; O ⊢ (sólo $A$).
- **Prop. 10** (L4030): estabilidad rápida + Lema 2 → sondeo eje por eje da $\widehat{D_\theta x^*}\to D_\theta x^*$; $\widehat A$, $\widehat S_J$ convergen; a $m=2$ la terna alimenta el Cor. 4. K.22; O ⊢.
- Citados y verificados: Prop. 11(i) $A=\tfrac12(\Sigma-\Sigma^\top)$ ✓; Prop. 11(ii) forma $(1-\rho)^{-1}$ sólo con $D_xF$ normal; Prop. 13 (ecuación lenta, $m_P=m_E=1$, estabilidad rápida, estacionarios aislados; O ◐, sólo lineal); Prop. 24 (admisibles, $W_q$ invertible, canal $V_i=W_vC_i$, $\dot\varphi=\langle C\rangle^\top W_{qv}\langle C\rangle/T$; (iv) en tiempo continuo); Prop. 25(ii) ($M$ y $W_X$ invertibles, recíproco, ω-límite de equilibrios), (v), (vi) ✓; Obs. 11 (bola de radio $r_C$ en $\mathrm{conv}\{C_i\}$ ya implica la generación afín); K.13 retardo: mismo signo, bloques escalares → ningún retardo desestabiliza (⊢), opuesto puede; margen $r_S+r_A<1$ sobre $G_{\mathrm p}\pm G_{\mathrm c}$.

### Afirmaciones fuertes no numeradas

- L3752–3761 Reina Roja de reglas: (a) existe (Prop. 9), (b) exige $A\ne0$ y $S_J\not\succ0$, (c) el umbral es el eje imaginario, análogo de $\gamma=1$ es $\kappa_0=0$; el cruce exacto y la dinámica lejos, no teoremas.
- L3771–3779 signo = eje de orden (secantes, sin derivadas), magnitud = eje métrico; ninguno implica al otro.
- L3781–3783 «la Reina Roja escalar como origen del signo»: **falso**; el signo negativo vale para toda $\gamma=k_E/k_P$ (`PursuitMarginBridge.v` lo dice) y el par persecución-huida tiene espectro real (tramo 07, A2).
- L3787–3792 en dimensión dos, todo régimen rotacional tiene fuera de la diagonal signos opuestos (identidad de anillo); desde tres no (permutación cíclica).
- L3805–3807 Reina Roja escalar «un autovalor real que cruza 1» (sólo con $a=1$) y producto cruzado positivo (caso bilateral): **contradice L3782**. K.13 L4684 llama a la persecución-huida contraparte de la **rotacional**. «Reina Roja» suma así cinco objetos.
- L3812–3819 el ciclo de Prop. 9 = juego infinito (Carse, sin nombrar), continúa con margen nulo; «baja-meta» asignado a la rotacional (sin $\gamma$ definida).
- L3907 la capa rápida estable en todo el rango mientras la lenta cicla o escapa.
- L3963 en $n\ge2$ el juego lento puede escapar con traza positiva.
- L3969–4000 cuatro regímenes cierran la estabilidad rápida de un jugador con entorno congelado; ninguno trata $F$ acoplado; Prop. 25 da convergencia (no unicidad) para dos recíprocos con copias congeladas; $F$ y canal no lineal abiertos.
- L4049–4056 sobre $F$ con $W_v$ inyectiva el protocolo da siempre «degenerado» ($J\equiv0$) o, con *weight decay*, «atractor-fijo» en la regla nula; relativo a la hoja sí tiene sentido con $\overline W$; factorizadas: degenerado (falta $d\ge2$).
- L4062–4069 protocolo ejecutado sólo en LQ: 447/447, 441/2/4, error $<10^{-10}$ (verificado corriendo el guion; **sin artefacto**).
- L4070–4072 con multiestabilidad el protocolo debe nombrar la rama; no especificado.
- L4090 «la capa rápida es un descenso de gradiente» (contra L3997: disipación, no gradiente).
- L4106–4114 la rotación no es fallo; no recíproco: sin $\Phi$, giro amortiguado en todo lo medido; rama saciada escalar: contrae área, sin órbitas periódicas para todo $c$.
- L4118–4122 «a $m=2$ el caos acotado es imposible» y «pide $m\ge3$»: vale para la ecuación lenta, no para el iterado (tramo 07, A4).
- L4124–4129 $F$ con $W_v$ inyectiva: $J=0$, o $J=\mu I$ con *weight decay* (aquí sí dicho); acotación y Lipschitz global refutadas en su mitad lenta (la Lipschitz, también con *weight decay*: K.4 L3044).
- Pendientes del relevo: Obs. 25 **no se repite**; «sin rigidez no hay *small-gain*» **no se repite**; Reina Roja: cinco objetos y una contradicción (A2); medición como teorema: no, pero sí teorema estirado más allá de su objeto (A1, A4).

---

## Tramo 08 — paper.md 4132–4830 (K.13), lector 08

### Símbolos y términos

- L4138 tabla de las cuatro hipótesis del Hecho 5 contra la atención *softmax*: estabilidad global (falsa en instancias; local, teorema; Prop. 24 un jugador; Prop. 25 el par; sobre $F$ con copias vivas, abierta), Lipschitz global (rápida condicional, lenta **falsa**), pasos decrecientes (no se cumplen; K.14), acotación (rápida ⊢, lenta sin piso).
- L4148 **un solo criterio**: en $p^*$, $D_pb=(1/T)\mathrm{Cov}_{w(p^*)}(V,C)W_q$; siete instancias (Obs. 7, 9, 8, «Multiplicidad a $R\ge3$», Obs. 11/19, Prop. 24, Prop. 25).
- L4171 **regiones admisibles**: $0\in\mathrm{int\,conv}\{C_i\}$ y generación afín (la segunda redundante; tramo 08, A11). L4172 canal lineal $V_i=W_vC_i$, $W_v\in\mathbb R^{d_p\times d}$ sobre la clave (en Def. 1, $W_vW_k$). L4174 $\varphi(p):=\ln Z(W_qp/T)$, $Z(q)$ sin $T$ (mismo $\varphi$ que Obs. 11, tramo 06). L4176 **lazo** $W_{qv}:=W_qW_v$ (en K.1, $W_k^\top W_qW_v$), circuito QK∘OV. L4184 $c_{qv}:=-\lambda_{\max}(\mathrm{sym}W_{qv})$, $R_C:=\max\Vert C_i\Vert$. L4194 $\varphi_{\mathrm{par}}:=\varphi(p)+(\lambda'/\beta_P)\varphi(p')$.
- Prueba de Prop. 24: $g=\langle C\rangle_w$ (otro $g$); $\nu=e^{-2L}r_C^2\min w_i^*$ monotonía en el subnivel; en (iii) $a:=W_{qv}u$, $\mu:=u^\top W_{qv}u$ (**choca con *weight decay***), $g_j$ ejes proyectados, $e_j$ base canónica.
- Prop. 25 (L4276): estados $p,e$; bancos $\{c_i\},\{d_j\}$; logits $p^\top Mc_i$, $p^\top Me$, $e^\top Nd_j$, $e^\top Np$ (**$N$ choca con la necesidad**); canales $\dot p=W_P\bar g_P$, $\dot e=W_E\bar g_E$, $\bar g_X$ centroide de Gibbs (**choca con el campo lento $\bar g$**); **recíproco**: $N=M^\top$; $\Phi:=\ln Z$ de la unión; $Z_P,Z_E$ propias; $Z=Z_P+Z_E-e^{p^\top Me}$; $W^P_{qv}:=M^\top W_P$, $W^E_{qv}:=MW_E$; $Z_E^\circ$ banco propio de $E$; $\mathcal P(x)\succ0$ diagonal por bloques; $H=\nabla^2\Phi$; $\eta_0=2/\lambda_{\max}(\mathcal P^{1/2}H\mathcal P^{1/2})$; en (v) $c$ razón de puntuaciones, $M=g$ escalar, $h$ (choca con $h=F-x$); $\pi_X,\pi'_X$ pesos en el encuentro (4378 los llama $w^P_e,w^E_p$ sin definir).
- **«persecución–huida» nombra tres objetos**: K.8 par de velocidades (espectro real); Prop. 25(v), L4337, L4403: atención con $c=-1$ (espectro $-h\pm ig$ en el punto simétrico); L4684: clase $b_1b_2<0$ de bloques escalares.
- Obs. 16 (L4423): claves de cubo; $D_lf:=\sum_{U\ni l}\hat f(U)\chi_{U\setminus l}$ derivada discreta; $T_\rho$ operador de ruido, $\rho=\tanh(1/(nT))$; $a=\sqrt nN$, $\tau=1/(nT)$.
- Obs. 7 (L4482): $s:=\frac{|V_+-V_-|}{2T}(1-z^2)$, $z=\tanh(p^*/T)$; $L:=|V_+-V_-|/(2T)$.
- Obs. 8 (L4505): $\Sigma_C:=\frac1R\sum C_iC_i^\top$, $r^*:=\lambda_{\min}(\Sigma_C)/R_C$, $\delta:=\max\Vert\Delta_i\Vert$, $\delta_q:=\Vert W_q-I\Vert$, $\delta_C$.
- L4561 bloque $(p,p')$: $\det(M-I)=-\eta\,b'\beta$ ($M$ el bloque $2\times2$; otro $M$).
- Obs. 10 (L4572): $W_{cv}$, $V_i=W_{cv}C_i$; $\Psi=cT\ln Z$. Obs. 11 (L4590): $\eta_{\mathrm{ef}}:=\eta|c|T$; **admisibilidad** = bola de radio $r_C$ en el casco; $\eta^*:=2T/(|c|\Vert W_q\Vert^2\Vert W_k\Vert^2R_E^2)$; $L$ suavidad ($/T^2$); $m$ monotonía fuerte en cada bola; $S(p)$ paso.
- L4641 cabeza **posicional casi dura**: $\Vert\mathrm{Cov}_w(V,C)\Vert\le(1-w_{i^\star})(2-w_{i^\star})D_VD_C$.
- Retardo (L4656): $k$ pasos; $a$ ganancia; un canal $x_{t+1}=(1-a)x_t-ax_{t-k}$ (es el **modo de volteo** de dos simétricos con sólo la lectura cruzada retardada, no el canal de Def. 1; tramo 08, A1); $G_{\mathrm p}$ bloque propio, $G_{\mathrm c}$ cruzado; $a_1,a_2$ ganancias propias, $b_1,b_2$ cruzadas; $f(\lambda)=(\lambda-a_1)(\lambda-a_2)-b^2$; $r_S$ radio numérico de $S_{\mathrm p}\pm S_{\mathrm c}$, $r_A:=r_{\mathrm p}+r_{\mathrm c}$.
- Prop. 22 (L4723): banco $C=\{c_0,\dots,c_R\}$ ($R+1$ regiones), $Q_C(v):=\sum\langle c_k,v\rangle^2$, $T_{op}$ operador transversal, $N=R+2$ (**otro $N$**), $J_\perp$; $T_c=\sigma_{\min}(C)$. L4761 $f:=T_c/T$; «razón» $=\Vert p-e\Vert/\sqrt{1-f^2}$ (en el guion; sin definir en el texto).
- Obs. 19 (L4778): $V=cW_q^\top C+\Delta$; $K=\{\Vert p-p^*\Vert\le r\}$ (**otro $K$**); $r_0$ margen; $D<r_0$; $c_K$ factor; $M$ cota de logits; $r_0=(-c/T)e^{-2M}r_C^2/(R(\Vert W_q^{-1}\Vert_F^2+1))$.

### Resultados numerados (hipótesis → conclusión)

- **Prop. 24** (L4169): un jugador, regiones admisibles, canal lineal $V_i=W_vC_i$, $W_q$ invertible → $\dot\varphi=\frac1T\langle C\rangle_w^\top W_{qv}\langle C\rangle_w$; (i) $\mathrm{sym}W_{qv}\prec0$ → $p^*$ GAS; mapa con $\eta/T<\min\{c_{qv}/(2\Vert W_{qv}\Vert^2R_C^2),1/(2\Vert W_{qv}\Vert R_C^2)\}$ converge geométricamente; (ii) $\succ0$ → $\varphi$ crece fuera de $p^*$; $\succeq0$ → ninguna órbita se acerca, todo $\eta$; (iii) $u^\top W_{qv}u>0$ → existe configuración admisible con equilibrio linealmente inestable (todo $\eta$); estabilidad global uniforme sobre configuraciones syss $\mathrm{sym}\prec0$, salvo borde; (iv) **tiempo continuo**, $\dot p=\lambda'(p'-p)+b$, $\dot p'=\beta_P(p-p')$ → $\dot\varphi_{\mathrm{par}}\le0$; con $\mathrm{sym}\prec0$, $(p^*,p^*)$ GAS para todo $\lambda'\ge0$, $\beta_P>0$. O ⊢ (incluida la recursión de (i)). **Verificado a mano** (fórmula, umbral, (iii), (iv)).
- **Prop. 25** (L4275): dos jugadores, bancos con origen interior, logits arriba, canales lineales, **recíproco** ($N=M^\top$), $M$ invertible → (i) $\partial_p\Phi=(Z_P/Z)M\bar g_P$, $\partial_e\Phi=(Z_E/Z)M^\top\bar g_E$, $\dot\Phi$ = suma de lazos pesados, sin término cruzado; potencial ordinal (Monderer–Shapley); (ii) $\Phi$ coerciva; $W_P,W_E$ invertibles → existe equilibrio (mínimo); con los dos lazos disipativos, $\Phi$ decrece fuera de equilibrios, órbitas acotadas, **$\omega$-límite de equilibrios**, sin órbitas periódicas; por turnos sin cota de paso conjunta; (iii) $\Phi$ no conjuntamente convexa; dos mínimos estrictos → paso de montaña; Morse: $\sum(-1)^{\text{índice}}=1$; (iv) además $W^X_{qv}$ simétricas y disipativas → campo $-\mathcal P\nabla\Phi$, espectro real en unidades $\mathcal P^{1/2}$, no degenerado estable syss mínimo local, umbral $\eta_0$ exacto; (v) $E$ puntúa $c$ veces → sin $\Phi$ salvo $c=1$; canal escalar, rama saciada: signo del producto cruzado $=c(1+g\,pe)(1+cg\,pe)$; $c=-1$, bancos isótropos → $-h\pm ig$; (vi) rama saciada $M=I$, $W=-I$ → traza $<0$ para todo $c$; **canal escalar**: sin órbitas periódicas (Bendixson). O ◐ (identidad, paso, reescalado; existencia, LaSalle, Morse, Bendixson sin mecanizar). Łojasiewicz (L4406) da convergencia de cada órbita a un equilibrio, sin mecanizar.
- **Obs. 16** (L4423): claves de cubo, $N=C_{i^\star}$, $V=\varphi$ arbitraria → $\mathrm{Cov}_w(V,C)_l=\frac{1-\rho^2}{\sqrt n}(T_\rho D_lV)(i^\star)=\frac{1-\rho^2}{\rho\sqrt n}(D_lb)(i^\star)$, $b=T_\rho\varphi$; $T\to\infty$: $\hat\varphi(\{l\})/\sqrt n$ (Chow; ∅ en O); toda consulta real: $\partial b/\partial a_l=\tau\mathrm{Cov}_a(\varphi,x_l)$ y $\tanh(\tau)\partial b/\partial a_l=\tau(1-\tanh^2(\tau a_l))\tfrac12(b|_{a_l=1}-b|_{a_l=-1})$. O ⊢. Verificado a mano.
- **Obs. 7** (L4482): $R=2$, $C_\pm=\pm1$, $V_\pm\in\mathbb R$ (consulta $=p$, $W_q=1$ implícita) → punto fijo existe, único, $|F'|<1$ syss $|V_++V_-|<|V_+-V_-|$, $V_+<V_-$, $0<\eta<2/s$; en esa rama la ODE GAS y el mapa global si $\eta L<2$; $V_+>V_-$ repele todo $\eta,T$. K.23.
- **Obs. 8** (L4505): $d\ge1$, $\sum V_i=0$, $\Sigma_C\succ0$, $W_q=I_d$, $V_i=C_i+\Delta_i$, $\delta<r^*$ → $p^*=0$ punto fijo y todo autovalor de $D_pF(0)$ con módulo $\ge1+\frac\eta T[\lambda_{\min}(\Sigma_C)-\delta R_C]>1$, todo $\eta,T$; radios explícitos fuera de $W_q=I$ y con $\delta_C$; positivo exige $R\ge d+1$. O ⊢.
- **Obs. 9** (L4542): punto fijo, **$d=1$** → estable local syss $\mathrm{Cov}_{w(p^*)}(V,C)W_q<0$ con $\eta<-2T/(\mathrm{Cov}\,W_q)$; origen punto fijo syss $\sum V_i=0$, con $\mathrm{Cov}_{w(0)}=\frac1R\sum V_iC_i$. K.25. (La fila de la tabla L4156 omite $d=1$.)
- **Obs. 10** (L4572): $V_i=W_{cv}C_i$, $\mathrm{rank}W_q=\mathrm{rank}W_k=d$, variando regiones → $b$ gradiente syss $W_{cv}=cW_q^\top$, $c$ único; $\Psi=cT\ln Z$. **$V=C$ es $c>0$ sólo con $W_q\propto+I$; con $W_q=-I$ es saciada ($c=-1$).** G.12; O ⊢.
- **Obs. 11** (L4590): $V_i=cW_q^\top C_i$, $c<0$; admisibilidad (bola $r_C$), $W_q$ invertible, $0<\eta<\eta^*$ → (a) punto fijo único, convergencia desde todo arranque, $\rho(D_pF(p^*))<1$; (b) $b$ globalmente Lipschitz; (c) $\Vert p_t-p^*\Vert$ no creciente; $c>0$ estrictamente expansiva. Un jugador, subsistema reducido, no $F$. O ⊢.
- **Prop. 22** (L4723): dos jugadores, mismo banco centrado $\{c_0..c_R\}$, $W_q=I$, rama saciada, cada uno lee al otro como región → (i) origen punto fijo; (ii) modo $p-e$ invariante, operador transversal autoadjunto; (iii) $Q_C(v)\ge T^2\Vert v\Vert^2$ y paso acotado ($\eta\sum\Vert c_k\Vert^2\le2NT^2$ basta) → no expande transversalmente (neutro en la frontera); (iv) $Q_C(v)<T^2\Vert v\Vert^2$ para algún $v$ → crece geométricamente; $T_c=\sigma_{\min}(C)$ por caracterización variacional (definición). Linealizado. O ⊢. Ley de amplitud **medida**.
- **Obs. 19** (L4778): $V=cW_q^\top C+\Delta$, $c<0$, $\Delta$ no lineal en $C$, $p^*$ de Obs. 11, bola $K$ de radio $r$, margen $r_0>0$ → (i) forma cuadrática de $(1/T)\mathrm{Cov}_w(\Delta,C)W_q$ bajo $D\Vert v\Vert^2$, $D<r_0$ → linealización contracción cuadrática estricta; (ii) además $\eta\Vert\sum w_i(p^*)\Delta_i\Vert\le(1-c_K)r$ y $\eta$ bajo umbral → el paso no lineal contrae en $K$, único punto fijo en ella. O ⊢.
- **Afirmaciones mecanizadas sin número** (retardo): un canal (modo de volteo), $0<a<1$, todo $k$ estable; decremento y presupuesto ⊢ todo $k\ge1$ condicionales a $V_k\ge0$ (⊢ $k=1,2$); dos jugadores escalares: modo $-1$ invariante bajo retardo (toda dimensión, bloque nativo); **mismo signo con $b_1=b_2$** y Schur en $k=0$ → todo modo retardado dentro (el caso $b_1b_2>0$ general por cambio de unidades a mano); signo opuesto: raíz exacta $\tfrac9{10}+\tfrac6{10}i$ con $a=\tfrac12$, $b=\pm\tfrac{39}{50}$, $k=1$; bloques simétricos: rango numérico de $G_{\mathrm p}\pm G_{\mathrm c}$ en $(-1,1)$ → ningún modo alcanza el círculo; margen $r_S+r_A<1$ suficiente (necesidad abierta). Sólo la lectura **cruzada** se retarda. O ◐ (K.13 retardo).
- Hecho de C con $V=C$ («Multiplicidad a $R\ge3$», L4816): $R\ge3$, ceros simples alternan; $C=(-1,0,1)$, $V=(-1,10,-1)$: dos ceros, $p=\pm\mathrm{arccosh}5$, positivo estable (clasificación ⊢, existencia numérica); $V=C$ con **$W_q=I$** (omitido) → nunca atractor.
- `FastEquilibriumNeedsOriginInHull.v`: si una dirección ve todas las regiones estrictamente positivas, no hay equilibrio; un equilibrio pone el origen como combinación convexa **estricta** (interior relativo). Interior → existencia y unicidad (nativo).

### Afirmaciones fuertes no numeradas

- L4134–4136 «$\gamma$ se mide como la respuesta del equilibrio conjunto» (identificación de tramo 02 A2; tramo 08 A5).
- L4141 «la instancia saciada viola esa condición (4/24)»: al revés; la viola en 20, la cumple en 4 (tramo 08 A7).
- L4149 «exactamente cuando el espectro … cae en el disco unidad» (frontera sin decidir).
- L4163 sólo las filas Obs. 11/19, Prop. 24, Prop. 25 exceden el criterio local.
- L4240 Lewin: el cuasi-equilibrio es el mínimo de $\varphi$; vale con toda $\lambda'$ (en tiempo continuo).
- L4257 basta la **disipación** del lazo, sin simetría, con recíproca exacta. L4265 parametrización $W_{qv}=-(\Xi^\top\Xi+\varepsilon I)+(\Upsilon-\Upsilon^\top)$ «garantiza convergencia» (falta paso; tramo 08 A8).
- L4334 «Es, como teorema, la frase de origen del marco: el entorno es un segundo jugador.»
- L4338 $c=-1$ gira; «en todo lo medido, el giro se amortigua» (medido). L4401 «(vi) dice que acá el giro se amortigua» (sólo canal escalar; contra L4415–4416).
- L4372 multiestabilidad 7/24 (12 inicios, residuo $10^{-8}$); conectoma 0/24 (`bank_pairs_probe.json`, sin entrada en Material suplementario); Morse 24/24, las siete = dos mínimos y una silla (verificado).
- L4377–4387 $r_A$ es efecto de unidades; el saciado recíproco es **siempre** simetrizable; Prop. 22(ii) es el caso $\mathcal P$ escalar.
- L4388–4393 2225/2225 signos; reales 568/568 con $c=1$; complejos 22/559 ($c=0{,}2$), 36/572 ($c=5$) (verificado).
- L4401–4403 ninguna oscilación sostenida en 108 instancias no recíprocas (verificado). L4403–4405 persecución-huida pura con covarianzas dominantes: Rosen, equilibrio único y GAS (sin número, sin mecanizar).
- L4410–4416 copias vivas sobre el mapa acoplado: no cubiertas; 144/144 local (verificado); ciclos límite no recíprocos en $d\ge2$ ni excluidos ni exhibidos.
- L4476–4479 equilibrio = primer momento, estabilidad = segundo; diagonal en Fourier-Walsh; el reparto por orden de momento mecanizado en general.
- L4493–4502 Obs. 7: las tres piezas de la estabilidad rápida; entre $2/L$ y $2/s$ sin decidir; $V_\pm=\pm1$ estabilidad rápida **falsa**.
- L4536 centradas con $\Sigma_C\succ0$ abiertas y densas.
- L4563–4568 modo neutro $(1,1)$ del bloque de auto-destilación; vale 1 syss $\partial b/\partial p=0$.
- L4636 el campo libre queda fuera de Obs. 11 por esta vía. L4641 cabeza posicional casi dura: cota de covarianza ⊢; LifeGPT 96 cabezas con cociente $\le0{,}35$, parte simétrica indefinida.
- L4649 el conjunto de equilibrios es el mismo para todo canal de valor inyectivo; la atadura compra la convergencia. L4653 «coercividad … condición necesaria de la existencia»: **falso** (interior relativo basta; tramo 08 A3).
- L4658 «Con potencial, el retardo sólo enlentece; con rotación, produce Hopf»: **falso para el retardo propio** ($x_{t+1}=x_t-ax_{t-1}$, $a\in(1,2)$) (tramo 08 A1).
- L4686–4688 barrido: 30 % de los estables de signo opuesto se desestabilizan; 0 de 11 871 del mismo signo ($k\le6$) (verificado, artefacto sin seguir en git).
- L4699 contraejemplo rotacional $r_S+r_A=1{,}28$ (verificado).
- L4705–4713 instancia: umbral idéntico $k=0..10$; modo de volteo; $\eta_0$ a $9\cdot10^{-13}$; conectoma 24 corridas, margen $<1$; copia lenta $\tau\in\{0{,}05;0{,}2;0{,}5\}$, 144/144, umbral nunca menor (verificado). «$r_A$ de $9{,}6\cdot10^{-3}$ a $2{,}7\cdot10^{-11}$» son dos cantidades (antes y después de reescalar).
- L4716–4718 detector de rotación: radio $0{,}91$–$0{,}99$ en $k=0$, desestabiliza desde $r_S+r_A\approx1{,}24$, radio hasta $1{,}23$ (verificado).
- L4749–4752 bajo $T_c$ la identidad compartida no se separa; encima, la diferencia crece; en la frontera, neutro.
- L4761–4768 amplitud: sintético $2{,}009$–$2{,}074$ ($f=0{,}95$), $2{,}068$–$2{,}127$ ($f=0{,}90$), 48 mediciones; conectoma 16 corridas, 8 asentadas, $2{,}05$–$2{,}14$; MaleCNS $2{,}19$ a $f=0{,}90$ (verificado; coincide con la banda $1{,}95$–$2{,}15$ de L995).
- L4771–4775 la temperatura no mueve la atención de equilibrio; $T_c$ cambia la estabilidad.
- L4794 «esa familia ($\Delta=W_{cv}C$) ya la cubre globalmente la Prop. 24» (sólo dentro del cono). L4805 «muro espectral de la Prop. 14(iv)»: puntero sin destino.
- L4819 «dócil a dos, salvaje a tres» de K.12 aplicado a regiones ($R$), no a reglas ($m$).
- Pendientes del relevo: Obs. 25 **no se repite** su lazo, sí la identificación $\gamma$ = respuesta conjunta (L4135); «sin rigidez no hay *small-gain*» **no se repite**, y la Prop. 24 lo contradice ($\lambda'=0$ basta con lazo disipativo); Reina Roja: una aparición (L4684, rotacional aplicada a la capa rápida); «persecución–huida»: tres objetos; teorema estirado: cuatro instancias (A1, A2, A4, A17).

---

## Tramo 09 — paper.md 4831–5239 (K.14–K.26), lector 09

### Símbolos y términos

- L4838 $K$ compacto que contiene la trayectoria lenta en $[0,t_f]$ (**sexto $K$**); $t_f$ horizonte temporal; $r$ radio de la bola de contracción rápida; $r_\theta$ radio del tubo alrededor de la trayectoria.
- L4843 $c>0$ tasa de contracción del paso de Euler rápido $x\mapsto x+\eta h(x,\theta)$, uniforme en $\theta\in K$, $\eta\in(0,\bar\eta)$ (**otro $c$**; en el `.v`, norma euclídea).
- L4846 $L_{x^*},L_g,L_{\bar g}$ constantes de Lipschitz en $K$; $\Vert g\Vert_\infty,\Vert\bar g\Vert_\infty$ cotas; $M_2:=L_{\bar g}\Vert\bar g\Vert_\infty$; $\tau_k$ error de truncación de Euler (L4882) y **también** $\tau_k=\sum_{j<k}\eta_{s,j}$ (L4928): dos dueños en una sección.
- L4863 $C(t_f)=e^{L_{\bar g}t_f}\max\{2L_{x^*}L_g\Vert g\Vert_\infty/(cL_{\bar g}),M_2/(2L_{\bar g})\}$. L4867 $\delta_k:=x_k-x^*(\theta_k)$; L4876 $B=L_{x^*}\Vert g\Vert_\infty$ (choca con el bivector); L4881 $e_k:=\theta_k-\theta(k\eta_s)$, $\Delta g_k=g(x_k,\theta_k)-\bar g(\theta_k)$.
- L4890 $\hat\theta(t)$ interpolado escalonado. L4971 $\mathcal O$ atractor.
- K.17 L5014 $M:=-J$ (local); $r(\delta\theta)$ resto (**otro $r$**); $P=\int_0^\infty e^{M^\top t}e^{Mt}dt$; $\kappa_1<\kappa_0$; L5020 exponente $t^n$ (debería ser $m-1$).
- K.18 L5051 $J=\bigl(\begin{smallmatrix}a&b\\c&d\end{smallmatrix}\bigr)$ (aquí sí definidas), $D=\mathrm{diag}(d_1,d_2)$, $t=d_1/d_2$, $s=(bt+c/t)/2$.
- K.21 L5118 $\nu$ norma de la contracción; $\Delta=\tilde x^*(\theta_0+h)-x_0$; convención de filas en $\Delta(I-D_xF)$ (el Lema 2 usa columnas).
- K.23 L5147 $\sigma=1-\tanh^2$ (falta $/T$); $R$ radio de la bola (**choca con $R=2$ regiones**); $k_R$ factor.
- K.26 L5185 $t=s^2$, $c=\mu\Vert\theta_X\Vert^2$ (otro $c$); L5198 $G$ gradiente de $-\ln Z$ en $\overline W$ (**choca con el $G$ de la Observación 6**); $W_q=su^\top$, $W_k=rv^\top$; L5226 $r=\min_i\Vert e_i\Vert^2$ (otro $r$).
- Títulos: K.19 «persecución–**evasión** de reglas» (= Proposición 9, 3833): **cuarto objeto** con el nombre «persecución» (objetivos LQ de encuentro y anti-coordinación; espectro según $\beta-\alpha$).

### Resultados (hipótesis → conclusión) y demostraciones

- **Teorema (*tracking* a pasos constantes)** (L4858, K.14): estabilidad rápida uniforme en $K$ (paso de Euler contrae con tasa $c$, iterados rápidos en la bola $r$); $x^*,g,\bar g$ Lipschitz en $K$ y $g,\bar g$ acotadas; separación de escalas (en la prueba, $\eta_sL_{x^*}L_g\le c\eta/2$; en el `.v`, además que la cota quepa en el tubo, `Hsmall`); $\theta_0=\theta(0)$ → para $k\le t_f/\eta_s$: $\Vert\theta_k-\theta(k\eta_s)\Vert\le C(t_f)(\eta_s/\eta+\eta_s)$ con $x_0=x^*(\theta_0)$ (si no, $+e^{L_{\bar g}t_f}L_gd_0/L_{\bar g}$, que **no** se apaga); $\Vert x_k-x^*(\theta_k)\Vert\le(1-\tfrac c2\eta)^kd_0+\tfrac{2L_{x^*}\Vert g\Vert_\infty}{c}\tfrac{\eta_s}\eta$. Truncación de Euler derivada (sin Taylor); iterados lentos en el tubo derivados por inducción. O ⊢ `ConstantStepTrackingVector.v` (euclídea). Prueba verificada; detalles en 09 A8–A10.
- **Corolario** (L4889): interpolado → $\sup_{[0,t_f]}\Vert\hat\theta-\theta\Vert\to0$ cuando $\eta_s/\eta\to0$, horizonte fijo; no pseudo-trayectoria asintótica (no uniforme en $t_f$). **Necesita $x_0=x^*(\theta_0)$ con la cota escrita** (09 A2).
- **Teorema (Hecho 5 aplicado al iterado)** (L4920): pasos decrecientes ($\sum=\infty$, $\sum\eta^2<\infty$, $\eta_{s,k}/\eta_k\to0$), estabilidad rápida, Lipschitz global, acotación casi segura, ruido nulo → $\Vert x_k-x^*(\theta_k)\Vert\to0$, $\theta_k$ al conjunto internamente encadenado-transitivo. Importado.
- **Teorema (Hecho 5 local aplicado al iterado)** (L4939): pasos decrecientes, *weight decay* $\mu>0$, estabilidad rápida **local** y uniforme en $K$, Lipschitz del campo lento en cajas, determinista → pseudo-trayectoria asintótica (Benaïm Prop. 4.1) y convergencia al conjunto internamente encadenado-transitivo, **condicional a permanencia en cuenca** (de los iterados lentos; por encima del umbral de K.4, dada). Falta la permanencia de los **rápidos** en su bola (09 A5). No mecanizada.
- **K.15 (Lema 2)**: (i) regla de la cadena sobre $x^*=F(x^*;\theta)$, inversión de $I-D_xF$; con hoja fija (que no depende de $\theta$ porque $W_v$ no aprende, K.1), sobre la tangente; (ii) bloques; continuidad de $J$; ejemplo no simétrico $F=\theta_{P,1}$, $\mathcal F_P=\theta_{P,2}x$, $\mathcal F_E=\theta_Ex$. Prueba el enunciado. O ⊢.
- **K.16 (Prop. 6)**: (i) primer orden; (ii) segundo orden con Hessiano continuo y Lagrange ✓; el recíproco falso lo da el enunciado («una silla») y O; (iii) da la fórmula, **no** un caso con término extra no nulo (09 A12 lo da con el ejemplo de K.15).
- **K.17 (Teorema 1)**: (i) $P$ de Lyapunov, $\zeta=1/(4\lambda_{\max}(P))$, $c=\sqrt{\lambda_{\max}/\lambda_{\min}}$ ✓ (la tasa cerca de $\kappa_0$ **no** está probada; 09 A14); (ii) importado (Khalil); (iii) $\dot x=\mp x^3$. Usa la estabilidad rápida sólo vía Lema 2.
- **K.18 (Prop. 7)**: (i)–(iv) ✓; (iii-bis) sólo $bc>0$ (confirma tramo 07 A3: «el mínimo se alcanza» y el retardo no se prueban aquí).
- **K.19 (Prop. 9)**: (i)–(vi) ✓ verificados; (v) no argumenta la clasificación de la Definición 9 (09 A15).
- **K.20 (Cor. 2)** ✓; la rama $\alpha\beta>0$ del ciclo es $(0,\sqrt2-1)\cup(-1-\sqrt2,-2)$.
- **K.21 (Obs. 6)**: prueba existencia, unicidad y diferenciabilidad de la rama y que $D_\theta\tilde x^*$ recorre $\mathbb R^{n\times m}$. **No llega a $A$**: $G\neq0$ y $m\ge2$ no se usan (el `.v` sí: `G i1 j != 0`, `i1 != i2`). El régimen no lo prueba nadie (tramo 07 A1). 09 A3 da el paso.
- **K.22 (Prop. 10)**: valor medio coordenada a coordenada + Prop. 11(i) ✓.
- **K.23 (Obs. 7)**: existencia, unicidad, $F'(p^*)$, repulsor con $V_+>V_-$, umbral $2/s$, global del mapa con $\eta L<2$ ✓; la ODE GAS está en el texto de 4493–4497, no en K.23.
- **K.24 (Prop. 8)**: testigos $(\alpha,\beta)=(0,3/2)$ (escalar sin rotacional; espectro $0{,}25\pm1{,}39i$, espiral convergente) y $(-1{,}1;0{,}9)$ (rotacional sin escalar; $\pm1{,}0025i$). $\gamma=\beta_{\text{fast}}$ «para todo $\alpha_{\text{fast}}$»: **correcto** por la Definición 3; contradice la Prop. 3(iv) (L602), que pone $a=1$ delante de $\gamma=c$, y el comentario de `RedQueenIndependence.v` (L43). 09 A6.
- **K.25 (Obs. 9)**: prueba $W_q=1$ y $R=2$; el enunciado da $W_q$ y $R$ general (09 A19).
- **K.26 (Prop. 23)**: (i)–(ii) ✓; (iii) gauge de rotación, frase rota, la cláusula $\theta=0$, $J=\mu I$ vive en K.6/O; (iv) ✓ verificada; (v) ✓ (la hipótesis «valencias no todas iguales» está en el enunciado); (vi) ✓ con Hoeffding, **pero la existencia de la atención de equilibrio para todo $\Theta$ es hipótesis del `.v`** (`Hqs`) y no del enunciado (pide origen interior al casco; 09 A4).

### Afirmaciones fuertes no numeradas

- L4834–4836 «Esa brecha … se cierra aquí»: sólo en horizonte finito (09 C2).
- L4848–4849 la Lipschitz global de la mitad lenta es falsa sin *weight decay* (coincide con K.4; con *weight decay* también, tramo 07 A11).
- L4893–4898 Benaïm Thm. 5.7 no se aplica a pasos constantes sin uniformidad en $t_f$, «que este documento no prueba».
- L4906–4910 el ciclo de la Prop. 9 es, hasta $C(t_f)(\cdot)$, el iterado real: **la contracción euclídea falla en la rama del ciclo** (parte simétrica de $M-I$ con autovalor $\alpha>0$; $\Vert I+\eta(M-I)\Vert_2>1$); vale en coordenadas $P^{1/2}$ (09 A1).
- L4911–4914 vía distinta de Kwon et al. (2024), Shen y Chen (2022), Borkar (2025) (referencias 91, 147, 22 existen).
- L4935–4937 pasos decrecientes no compran la acotación; «en ningún caso aparece unicidad» (no verificado).
- L4962–4965 escape lineal de la Obs. 7 ($R=2$): la capa rápida no es acotada; «el jugador explota en vez de seguir jugando» (raíz).
- L4968 «genéricamente orbita el atractor» (sin teorema); L4970 la vía de Lyapunov da vecindad, no convergencia exacta (09 A11).
- L5152 $V_\pm=\pm1$: estabilidad rápida falsa ($F'(0)=1+\eta/T$).
- L5165–5166 las dos Reina Roja «comparten sólo el nombre y la metáfora de Van Valen (1973)».
- L5233–5235 (vi) numérico: 400 rectas, envolvente $3\cdot10^{-9}$, 30/30 (verificado contra `artifacts/reduced_slow_objective_check.json`; guion sin entrada en el Material suplementario).
- Pendientes del relevo: Obs. 25 **no se repite** (el único margen es $\kappa_0$, asintótico, correcto); «Reina Roja»: 4902 (rotacional, ecuación lenta, correcto) y K.24 (escalar = $\beta_{\text{fast}}$, testigo con $\alpha=0$, no bilateral); «persecución»: **cuarto objeto** en K.19/Prop. 9; teorema estirado: cuatro (09 A1, A2, A4, A5); K.24 y el `.v`: K.24 correcto, la Prop. 3(iv) y el comentario del `.v` atan $\gamma=c$ a $a=1$ sin necesidad; K.21 no llega ni a $A$.

---

## Tramo 10 — paper.md 5240–5976 (Apéndice L, el bivector), lector 10

### Símbolos y términos

- L5243, L5271 **conflicto** = $N\wedge C_i$, grado 2 de la valencia multivector (necesidad contra una condición). L5559 lo glosa como «cuánto compiten entre sí las opciones» y L5610 lo usa para $C_i\wedge C_j$ (**dos objetos**; coinciden en el autómata, $N=C_{i^\star}$).
- Def. 10 (L5260): $\mathrm{Cl}(d,0)$, base $\varepsilon_1..\varepsilon_d$; $\alpha_i^{\mathrm{mv}}:=NC_i=\langle N,C_i\rangle+N\wedge C_i$, $N\wedge C_i:=\tfrac12(NC_i-C_iN)$; $\alpha_i=\langle\alpha_i^{\mathrm{mv}}\rangle_0$; $b$ sólo consume $\alpha_i$.
- Lema 3 (L5281): $\Lambda^2(\mathbb R^m)$, base $e_1..e_m$ (**$e_i$ choca con las regiones**), $\mathfrak{so}(m)$, $\iota(e_i\wedge e_j):=E_{ij}-E_{ji}$, $E_{ij}$ matriz elemental.
- Cor. 3 (L5307): $B_A:=\iota^{-1}(A)\in\Lambda^2(\Theta)$, $\Theta\cong\mathbb R^m$ (**$m$ = dim $\Theta$**).
- Prop. 11 (L5340): $H:=\mathrm{blockdiag}(\nabla^2_{\theta_P\theta_P}\mathcal F_P,\nabla^2_{\theta_E\theta_E}\mathcal F_E)$; $G$ bloques apilados $\nabla^2_{\theta_Xx}\mathcal F_X$ (= el $G$ de Obs. 6); $\Sigma:=G\,D_\theta x^*$; $J=H+\Sigma$.
- Prop. 12 (L5377): $\Vert B_A\Vert=|A_{12}|$; prueba: $S_J=\bigl(\begin{smallmatrix}s_1&s_2\\s_2&s_3\end{smallmatrix}\bigr)$, $\omega=A_{21}$. Cor. 4: $\omega:=\Vert B_A\Vert$ (escalar). Prop. 14: $\Vert B_A\Vert^2:=\sum_{i<j}A_{ij}^2=\tfrac12\Vert A\Vert_F^2$; $e_2$ segunda función simétrica elemental; en $m=3$, $A=[\omega]_\times$, **$\omega$ vector axial** (choca con el escalar); $\mu_k$ tasas de rotación en la métrica de $S_J$.
- L5541 «Continuo vs. discreto»: $\tau$ traza, $\delta$ determinante, **$\alpha$ entrada antisimétrica** (choca con valencia, $\alpha_{\text{fast}}$ y el amortiguamiento de K.3 en la misma frase).
- Prop. 15 (L5563): $C_i=\delta_i$, $N=\delta_{i^\star}$; **$m$ = número de vecindarios** (segundo dueño en L).
- Prop. 16 (L5598): $g:=\min_i(\langle C_i,C_i\rangle-\max_{j\ne i}\langle C_i,C_j\rangle)$ brecha de autodominancia de Gram; $V_{\max}:=\max|V_i|$; $\delta_{\mathsf A}$; $\psi$ redondeo; $T^\star:=g/\ln(4V_{\max}(m-1)/\delta_{\mathsf A})$.
- Prop. 17 (L5650): $w(T)$ como distribución sobre el *codebook*; $d_V$ métrica (dicha sobre valores, usada sobre vecindarios); $\mathcal K(T):=W_1(w(T),\delta_{V_{i^\star}})$; $d_{\max}$; Nota: $d_{\min}$.
- Prop. 18 (L5690): **$N$ celdas** (choca con la necesidad); $d_{\text{tab}}$ Hamming; $\varepsilon(T):=(m-1)e^{-g/T}$ (es la cota de la masa fuera de blanco, no «la cota de la Prop. 16»); $X_k$, $Y_k$; $c_{\text{disc}}$; $D_T(c_0)$; en la prueba $\mu_k$ ley de $Y_k$, $K_T$ núcleo, $q_c^{(\ell)}$, $P_k$.
- Obs. 12 (L5734): $\langle\alpha_{\mathrm{mv}}\rangle_2^{\mathrm{agr}}:=\sum_iw_i(N\wedge C_i)$; **$\varepsilon:=1-w_{i^\star}$** (choca con el $\varepsilon(T)$ de Prop. 18).
- Obs. 13 (L5761): lectura de **política de muestreo** (adicional, no del marco); $\mathcal A$ acciones (choca con el alfabeto $\mathsf A$). L5797 **$d:=\#\{V_i$ distintos$\}$** (choca con la dimensión $d$).
- L.4 (L5826): $\varphi:\{0,1\}^n\to\{-1,+1\}$; $\hat\varphi(U)$; $\chi_U(x)=\prod_{l\in U}s_l(x)$, $s_l=2x_l-1$; **$\rho:=\tanh(1/(nT))$** (choca con el radio espectral de Prop. 11(ii)); $T_\rho$ operador de ruido; $\theta:=1/(nT)$ en la prueba (choca con las reglas). **«lineal»** en Prop. 21(ii) = carácter con signo, 16 reglas (F.4: 8). Atribución: $\rho$-SP, USP (Weinberger y Shayevitz). Nota: canal binario simétrico, $p(T)=(1-\rho)/2$.
- Cor. 6 (L5920): regla separable por coordenada $\varphi=s_i\cdot g$ (**$g$ choca con la brecha de Gram**); $g_\rho$.
- L5945 $I[f]=\sum_S|S|\hat f(S)^2$ influencia total = nivel de Fourier promedio. LTF función umbral lineal. $\mathrm{Maj}_n$.

### Resultados numerados (hipótesis → conclusión)

- **Def. 10** (L5260): ver arriba. O ⊢.
- **Lema 3** (L5281): $\iota$ isomorfismo lineal $\Lambda^2(\mathbb R^m)\to\mathfrak{so}(m)$; $\iota(B)v=\tfrac12(Bv-vB)$ (grado 3 se cancela). Prueba por casos ✓ (el paso «núcleo trivial» es débil; 10 A14). O ⊢ (`CliffordModelGeneralM.v`).
- **Cor. 3** (L5307): $J=S_J+A$ (Prop. 7) → único $B_A$ con $A=\iota(B_A)$; $A\ne0\iff B_A\ne0$; Def. 9 ⇒ $J$ no simétrica ⇒ $B_A\ne0$; recíproco falso ($m=4$, $\{-1\pm i\omega,-2,3\}$); LQ: $B_A=-\frac{2+\beta-\alpha}{2\Delta}e_1e_2$, $A=0$ syss $\beta-\alpha=-2$ (interior del régimen convergente), en el umbral $\Vert A\Vert_2=2/\Delta$. O ⊢. Verificado.
- **Prop. 11** (L5340): estabilidad rápida (local, vía Lema 2), $\mathcal F_X\in C^2$ → (i) $A=\tfrac12(\Sigma-\Sigma^\top)$; $D_\theta x^*=0$ ⇒ $J=H$ simétrico, espectro real, Def. 9 imposible; (ii) $|\mathrm{Im}\lambda|\le\Vert A\Vert_2\le\Vert\Sigma\Vert_2\le\Vert G\Vert_2\Vert D_\theta F\Vert_2/\sigma_{\min}(I-D_xF)$; **con $D_xF$ normal**, $\sigma_{\min}\ge1-\rho$; (iii) $\lambda_{\min}(H)>\Vert\Sigma\Vert_2$ ⇒ $S_J\succ0$ ⇒ estable (Prop. 7(ii), Teorema 1(i)). Verificación LQ ✓. O ⊢; el `.v` (`BendixsonGeneralDim.v`) llega a $\Vert A\Vert\le\Vert\Sigma\Vert$ con $\Vert\Sigma\Vert$ hipótesis; el paso por $\sigma_{\min}$ y la normalidad no están.
- **Prop. 12** (L5376): $m=2$, $J=S_J+A$ → $\det J=\det S_J+\Vert B_A\Vert^2$, $\mathrm{tr}J=\mathrm{tr}S_J$; exponencialmente estable syss $\mathrm{tr}S_J>0$ y $\det S_J+\Vert B_A\Vert^2>0$ (**ecuación lenta; hipótesis del Teorema 1 no escritas**); (a) la rotación nunca desestabiliza (tiempo continuo); (b) silla con $\mathrm{tr}>0$ estabiliza syss $\Vert B_A\Vert>\sqrt{-\det S_J}$; (c) Def. 9 syss $\mathrm{tr}S_J\le0$ y $\Vert B_A\Vert>\tfrac12(\lambda_1-\lambda_2)$. O ⊢. Verificado.
- **Cor. 4** (L5405): $m=2$, todo estacionario → cinco ramas exhaustivas por signo de $\det S_J+\omega^2$ y de $\mathrm{tr}S_J$: (i) silla; (ii) atractor (nodo/espiral por $\omega\lessgtr\tfrac12(\lambda_1-\lambda_2)$); (iii) repulsor, Def. 9 syss espiral; (iv) $\mathrm{tr}=0$: centro lineal, siempre Def. 9, no lineal inconcluso; (v) $\det J=0$ degenerado. O ⊢ (`Corolario4TreeM2.v`, álgebra). Verificado.
- **Prop. 13** (L5434): $m_P=m_E=1$, estabilidad rápida, $\mathcal F_X\in C^2$, órbita acotada hacia adelante **de la ecuación lenta**, estacionarios del $\omega$-límite aislados → $\omega$-límite = punto, ciclo o conexión finita; sin aislados, puntos fijos y conexiones; caos-acotado imposible **para el flujo** (título y L5451 dicen «juego»); acotación es hipótesis; el iterado no está cubierto (L5479). Prueba: Poincaré–Bendixson; caso LQ por $W=\det\tilde J|\theta|^2+|\tilde J\theta|^2$. O ◐ (⊢ sólo el LQ, `PlanarLinearNoBoundedChaos.v`).
- **Prop. 14** (L5486): (i) todo $m$: $e_2(J)=e_2(S_J)+\Vert B_A\Vert^2$; (ii) $m=3$: $\det J=\det S_J+\omega^\top S_J\omega$; (iii) $m=3$ positivo-estable syss $\mathrm{tr}S_J>0$, $\det J>0$, $\mathrm{tr}S_J(e_2(S_J)+\Vert\omega\Vert^2)>\det J$; (iv) $S_J\succ0$: $\det J=\det S_J\prod(1+\mu_k^2)$; (v) $m=3$: la rotación profundiza una silla ($S_J=\mathrm{diag}(1,1,-1)$), estabiliza ($\mathrm{diag}(2,1,-1)$, $\omega_2>\sqrt2$) y desestabiliza ($(0,2,0)\to(0,2,2)$, $\det J=-2$). O ⊢. Verificado. **No hay «muro espectral» en (iv)** (confirma tramo 08 A18).
- **Prop. 15** (L5563): claves one-hot, $N=\delta_{i^\star}$ → (i) $N\wedge C_{i^\star}=0$; (ii) $\Vert N\wedge C_i\Vert=1$ para todo $i\ne i^\star$, independiente de $T$ y $V$. El enunciado añade una cota $\mathcal K$ entre $d_{\min}$ y $d_{\max}\sqrt{m-1}$ veces la norma del grado 2 agregado, **sin demostración escrita** (10 A9; verdadera por Cauchy–Schwarz). O ⊢.
- **Prop. 16** (L5594): construcción de Prop. 1, $N=C_{i^\star}$, claves arbitrarias → (i) $|\mathsf A|\ge2$: puente para toda regla syss $g>0$; unitarias distintas $g>0$; para una regla fija el «sólo si» falla; (ii) $T>0$: $|b(T)-V_{i^\star}|\le2V_{\max}(m-1)e^{-g/T}$; unitarias: $g\ge\tfrac12\min\Vert C_i\wedge C_j\Vert^2$ (cota por debajo; **no la fija**: claves opuestas, bivector 0, $g=2$); (iii) $T<T^\star$ estricto ⇒ $\psi\circ G_{att}(T)\circ\mathrm{enc}=F_{CA}$ exacto, y toda la órbita si la regla no es constante. O ⊢. Verificado.
- **Prop. 17** (L5649): condiciones de 16, lectura de muestreo → (i) $\mathcal K(T)=\sum_iw_id_V(V_i,V_{i^\star})$ (acoplamiento único); (ii) $\mathcal K\le d_{\max}(m-1)e^{-g/T}$; con $|\cdot|$, $|b(T)-V_{i^\star}|\le\mathcal K$. Nota: $d_{\min}(1-w_{i^\star})\le\mathcal K\le d_{\max}(1-w_{i^\star})$. O ⊢ (sobre índices).
- **Prop. 18** (L5690): $N<\infty$ celdas, muestreo por celda independiente, $c_{\text{disc}}\in(0,1)$ → $D_T(c_0)\le\frac{c}{(1-c)^2}N^2\varepsilon(T)\to0$; $N=\infty$ fuera; no se prueba equivalencia con Ferns et al. O ⊢. Verificado.
- **Obs. 12** (L5732): one-hot → $\Vert\text{agr}\Vert^2=\sum_{i\ne i^\star}w_i^2\le$ masa fuera de blanco; $\varepsilon=1-w_{i^\star}\le(m-1)e^{-1/T}$; $(m-1)\Vert\cdot\Vert^2=\varepsilon^2$; $H=\ln(1+(m-1)e^{-1/T})+\varepsilon/T$; $\varepsilon/T\le H\le(m-1)e^{-1/T}(1+1/T)$. O ⊢. Verificado.
- **Obs. 13** (L5761): **bajo la lectura de muestreo** → $I(\text{acción};p_{t+1})=H(w)$ con $V_i$ distintos, $\le$ en general; techo $\ln\#\{V_i\}\le\ln|\mathcal A|$; absorbente ⇒ techo nulo, $\#\{V_i\}=1$ (recíproca falsa: $V\neq0$ deriva). O ⊢.
- **Prop. 21** (L5822): claves de cubo normalizadas, $N=C_{i^\star}$, $\varphi:\{0,1\}^n\to\{\pm1\}$ → (i) $b(T)=\sum_U\hat\varphi(U)\rho^{|U|}\chi_U(i^\star)$, $\rho=\tanh(1/(nT))$; (ii) carácter con signo (16 reglas; el texto dice «lineal» y remite a F.4, que dice 8) ⇒ $b/\varphi(i^\star)=\rho^{|U_0|}>0$ para todo $T$; (iii) no balanceada ni constante ⇒ existe vecindario minoritario donde falla si $\rho\sum_U|\hat\varphi(U)|<|\hat\varphi(\emptyset)|$. O ⊢ en general $n$. (ii) = W&S Prop. 3.4; (iii) su resultado sobre balanceadas o constantes.
- **Cor. 6** (L5918): $\varphi=s_i\cdot g$, $g$ no balanceada ni constante → falla para algún vecindario y $T$ grande ($b/\varphi=\rho\,g_\rho/g$, Prop. 21(iii) sobre $g$); a $n=3$ «balanceada y no un carácter» lo implica; a $n\ge4$ no ($s_1\mathrm{Maj}_3$). O ⊢ en general $n$. Verificado.

### Afirmaciones fuertes no numeradas

- L5244–5246 $A$ es un bivector «en otro espacio, y ningún resultado ata el uno al otro» (grado 2 de la valencia vs. parte antisimétrica de $J$).
- L5250 «Ningún resultado del cuerpo requiere este apéndice»; L.2 cae si cae K.
- L5537–5552 Props. 12–14 son de tiempo continuo; capa rápida por Schur–Cohn ($|\delta|<1$, $|\tau|<1+\delta$); la rotación puede romper $|\delta|<1$. **L5549 «el bivector nunca perjudica en el juego lento de reglas a $m=2$»: falso para el iterado de la Def. 7** ($\eta_s<2\mathrm{Re}\lambda/|\lambda|^2$, B.3; $S_J=I$, $\eta_s=\tfrac12$, $\omega=2$; 10 A1). **L5550–5552 «$T$ suficientemente grande sigue protegiendo» (K.3): sólo para el cableado amortiguado de un jugador; en el aditivo $D_xF\to I$** (10 A2).
- L5574–5576 la Prop. 1 vive entera en el grado 0; lo que depende de $T$ es el peso, no el bivector.
- L5643–5646 precedente: Yang, Strobl, Chiang y Angluin (2024); lo propio es $T^\star$ explícito y su mecanización.
- L5791–5795 con $\mathfrak E>0$ el jugador no está en estado absorbente: «sigue jugando» (§4.4); recíproca falsa. Raíz «seguir jugando».
- L5797–5807 tabla $(H(w),d)$: cuatro casos; fila 1 «condición necesaria de $\langle/s\rangle$» (la necesidad es de $d=1$ sola; 10 A12).
- L5809–5812 abierto: un flujo lento sobre el grado 2, o una valencia multivector que alimente $b$.
- L5874–5888 la identidad de (i) es el par $\rho$-correlacionado (O'Donnell, cap. 2); (ii)/(iii) son de Weinberger y Shayevitz; lo añadido: forma cuantitativa de (iii) y mecanización en general $n$; verificación numérica a $n=3$, $n=9$, Regla 110.
- L5890–5898 $T_\rho$ = canal binario simétrico, cruce $(1-\rho)/2$; capacidad $n(1-H_2(p))$, $\to n$ a $T\to0$, $\to0$ a $T\to\infty$.
- L5903 cubo: $w_{i^\star}(T)=e^{n\theta}/(2\cosh\theta)^n$ exacto.
- L5908–5915 de 70 balanceadas + 2 constantes sobreviven 48 a todo $T$ (Sturm a $n=3$); 16 afines; 32 balanceadas no afines sobreviven; 24 fallan (verificado por enumeración propia y contra `balanced_rule_level_distribution.json`).
- L5944–5952 «irreducible ⇒ sobrevive» refutado; nivel promedio $=I[f]$ (Parseval); a $n=3$: 24 de nivel 2,0 separables, 32 de nivel 1,5 ninguna (verificado). La lectura «sobrevive syss $I[f]<2$» nunca se escribe (10 C1).
- L5954–5960 LTF $n=5$, pesos $(8,27,58,8,23)$: balanceada, grado 5, no separable, $I=11/8$, grado uno $(1,1,7,1,1)/8$, falla en $x=(1,1,-1,1,1)$, $\rho=1/100$ (verificado exacto).
- L5962–5964 W&S Ej. 3.3, $n=11$: SP en $[0;0{,}312]\cup(0{,}544;1]$ (cálculo propio: frontera superior $0{,}5427$; sospecha de redondeo, 10 A13).
- L5968–5970 Majority USP para $n$ impar (W&S Teorema 3.5); $I[\mathrm{Maj}_{5,7,9}]=1{,}875;2{,}1875;2{,}4609$ (verificado).
- L5971–5974 mecanizado en general $n$: el camino a los coeficientes (Obs. 16); Parseval sin archivo Coq.
- Pendientes del relevo: Obs. 25 **no se repite**; la Prop. 11(ii) es la forma correcta (margen $1-\rho$ sólo con $D_xF$ normal). «Reina Roja»: siete usos, cinco = Def. 9 sobre $J$, dos títulos (Cor. 3, Prop. 11) la pegan a $B_A$; la escalar no aparece. «persecución»: no aparece. «lineal»: cuatro objetos (16 afines, 8 de F.4, 56 «no lineales», la LTF). «norma»: sólo norma matemática. Título de la Prop. 13: confirmado, y el «En particular» (L5451) lo repite; causa de K.12 y Apéndice I. Teoremas estirados: cinco (10 A1, A2, A3, A5, A7); nueva clase dominante: **ecuación lenta leída como juego (iterado)**.

---

## Tramo 11 — paper.md 5977–6688 (Apéndices M, N, O, Referencias, Material suplementario), lector 11

### Símbolos y términos

- M L5987 Def. 11: $b^P,b^E\in\mathbb R^{d_v}$ como vectores de un mismo $\mathrm{Cl}(d_v,0)$ (supone espacio de salida compartido); **acoplamiento de Clifford** $\kappa(P,E):=b^Pb^E=\langle b^P,b^E\rangle+b^P\wedge b^E$.
- M L6019 $\theta\in[0,\pi]$ **ángulo entre conductas** (choca con las reglas $\theta$; Obs. 15 usa $\theta^*=0$ de reglas entre Prop. 20 y Cor. 5).
- M L6039 grado 0 = candidato a **alineamiento**; L6063 grado 2 = plano orientado de **desacuerdo**, en el espacio de estados (no en $\Lambda^2(\Theta)$, donde vive $B_A$).
- M L6074 Obs. 15(b): $b^X:=-\nabla_x\mathcal F_X$ (tercera lectura de $b$); $e_1,e_2$ base de $\mathbb R^2$ (choca con regiones).
- M L6128 recodificación one-hot de virtudes $\tilde V_i:=e_{\varphi(i)}\in\mathbb R^{|\mathsf A|}$.
- N L6274 **Definición (ligadura)**, sin número: parámetro compartido que ata los dos ejes, con dominio declarado.
- N L6266, 6270 «caso lineal» = bilateral con $a=1$ (**quinto objeto de «lineal»**).
- O L6308 marcas ⊢/◐/∅ de O.2 = mecanización; «la marca es la del enunciado numerado» (L6311).
- O L6369 $\mu:=u^\top W_{qv}u$ en la recíproca (iii) (choca con *weight decay*); L6416 $N$ = número de virtudes distintas (L lo llama $d$).

### Resultados numerados (hipótesis → conclusión)

- **Def. 11** (L5987): ver arriba. O ⊢ (`definicion11_geometric_product`, `definicion11_wedge_coef`).
- **Prop. 19** (L5999): (i) grado 0 simétrico; (ii) grado 2 antisimétrico; (iii) grado 2 nulo syss $b^P,b^E$ linealmente dependientes. Prueba correcta. O ⊢ (`BivectorLagrange.v`).
- **Prop. 20** (L6014): todo par → $\langle b^P,b^E\rangle^2+\Vert b^P\wedge b^E\Vert^2=\Vert b^P\Vert^2\Vert b^E\Vert^2$; coseno y seno de un ángulo. Prueba correcta. O ⊢.
- **Obs. 14** (L6047): $u(\cdot)$ y $W_q,W_k,W_v$ datos libres; para todo $\gamma$ y signo de $\langle b^P,b^E\rangle$ existe instancia ($R=1$); «no existe ninguna relación que probar». O ⊢ (fila sin archivo; `Observacion14GenericIndependence.v` según `sources/`). **Choca con L335 y el título de la Obs. 25** (tramo 02 C1; tramo 11 C1).
- **Obs. 15** (L6068): caso LQ (Prop. 9) → (a) con conductas escalares $b^P\wedge b^E\equiv0$, $B_A\neq0$ salvo $\beta-\alpha=-2$; (b) con $b^X=-\nabla_x\mathcal F_X$ en $x^*$: $b^P\wedge b^E=-(\alpha-1)(1+\beta)\bar g_P\bar g_E\,e_1\wedge e_2$; con $\alpha=1$, $b^P\equiv0$ y $B_A=-\frac{1+\beta}{2\Delta}e_1e_2\neq0$. **Verificado a mano.** O ⊢ (`observacion15_*` en `Proposicion9FromTheFastFixedPoint.v`).
- **Cor. 5** (L6108): misma regla **y** mismo vecindario ($b^P=b^E$) → grado 2 nulo. En la codificación literal de F, vacío ($\Lambda^2(\mathbb R)=0$); con virtudes one-hot y $T\to0$, $\langle\kappa\rangle_0=\mathbb 1\{\varphi_P(i)=\varphi_E(i)\}$, $\Vert\langle\kappa\rangle_2\Vert=\mathbb 1\{\neq\}$. O ⊢.
- **Apéndice O, fila por fila**: 75 filas, 66 ⊢, 9 ◐, 0 ∅ (contado). Todo teorema nombrado existe y vive en un archivo de su fila (comprobado con guion). Partición: todo resultado numerado (Def. 1–11, Obs. 1–26, Prop. 1–25, Cor. 1–8, Lemas 1–3, Teorema 1) tiene fila. Filas ⊢ más anchas que su `.v`: Obs. 25 (`rho = 1 - eta * mu` como argumento), Prop. 23(vi) (`Hypothesis Hqs`: existencia de la atención de equilibrio para todo $\Theta$, no declarada), Obs. 10 (sólo cuadradas; «estrechamiento declarado»), Obs. 6 (sólo $A$), Prop. 7 («el mínimo se alcanza»), Prop. 11 (sin $\sigma_{\min}$ ni normalidad), Prop. 15 (cota $\mathcal K$ sin prueba).

### Afirmaciones fuertes no numeradas

- L5980 «Ningún resultado de §2–§5 ni de otro apéndice lo usa como hipótesis» (M; cierto por grep).
- L6097 «Que ninguna relación sobreviva está probado sólo en el caso lineal-cuadrático».
- L6150 N.1(a) K.14 «cerrado condicional (⊢)» — **sin «en horizonte finito»**; la uniformidad en $t_f$ abierta vive sólo en K.14.
- L6160–6166 barrido de pasos decrecientes: 720 combinaciones × 6 arranques; con $\eta_0/(1+t)$, 270/294 y 3410/3726 quietos con $\Vert b\Vert\ge10^{-2}$; ningún punto fijo único (verificado contra `sources/umbral-rapido-lento-barrido-numerico.md`; guion `analysis/h1_exploration.py`, sin artefacto ni entrada en el Material suplementario).
- L6172 título de N.1(b) lista como abiertas la Lipschitz global y la acotación; **sus mitades lentas están refutadas** (K.4, fila del Teorema 1).
- L6179–6180 «la deciden la Prop. 24 … y la Prop. 25»: la 25 da $\omega$-límite de equilibrios, sin unicidad ni recíproca; LaSalle ∅ en O.
- L6181–6182 «calcular $J$ en un estacionario del juego de atención real» como abierto: **hecho** en K.6 (intervalos, $\kappa_0\approx0{,}033$; 12 factorizados medidos).
- L6192–6200 a $m=2$ Poincaré–Bendixson excluye el caos de la **ecuación** lenta; «a $m\ge3$ … que la Prop. 13 ya no descarta» deja leer el iterado como cerrado.
- L6203 la mitad espectral del cruce de Hopf ⊢ (par conjugado puro, $\kappa_0=0$); $l_1$ sin instancia (K.1).
- L6214 gap espectral de mutación-selección, 256 reglas por jugador, «verificado» (artefacto `rule_coadaptation_spectral_gap.json`, listado).
- L6242–6247 $\gamma=1$, $|\lambda|=1$, $\Lambda=0$ misma frontera con el mismo signo (falta $a=1$); $\kappa_0=0$ sólo en el límite $\eta_s\to0^+$, no probada.
- L6279, 6283–6287 N.10, ligadura del juego saciado: $\gamma_{\max}(1-|\lambda|_{\text{lenta}})\le\eta$ «igualdad syss la rotación anula un modo lento», y $\gamma_{\max}$ = «la pendiente de la curva de reacción medida, §3.2— satura»: **falso** (nombre de $|\lambda|_{\text{lenta}}$; la pendiente del entorno ante la persona sola llega a $0{,}21/m_G$; tramo 11 A1).
- L6280 ligadura del instrumento $\gamma R_0^2=\lambda_{\mathrm{cult}}/\mu_{\mathrm{cult}}$ para $R_0>1$ (coincide con Obs. 24).
- L6321 123 archivos con `Hypothesis`; un `Axiom` con contenido (`non_identifiability`), fuera de todo resultado numerado. L6322 promete declarar en la fila todo hecho importado (lo viola `Hqs`).
- L6364 fila de la Obs. 25: «y ahí **el** multiplicador es $1-\eta m_G$» (el `.v` da **un**).
- L6367 «hay convergencia global sin unicidad» (Prop. 25) en una fila ⊢, sin «copias congeladas».
- L6384 fila del Teorema 1: *small-gain* 24/24 euclídea, 4/24 por bloques (correcto, contra L4141).
- Referencias: 178; todas citadas en el cuerpo y toda cita del cuerpo con referencia. Sin identificador: 54 Fiez et al. 2020 (`sources/bibliografia.md` 894 da `proceedings.mlr.press/v119/fiez20a.html`), 121 Page et al. 1999 (sin entrada en la bibliografía), 68 Hautus 1969 (sin DOI confirmado, declarado).
- L6603 «Cada número citado como “regenerable” o “verificable” tiene aquí su artefacto»: **falso**. Faltan `equilibrium_max_entropy_check`, `ray_degree_law_probe`, `regularizer_degree_probe`, `null_rule_fast_stability` (sin artefacto), `bank_pairs_probe`, `reduced_slow_objective_check`, `crossing_budget.py`→`lewin_crossing_budget.json` (J; leído por `tests/test_paper_numbers_match_artifacts.py`), `h1_exploration.py` (N.1(a), sin artefacto), el guion `gamma_two_level.py`. `k11_protocol.py` sólo imprime; `delay_sign_axis_sweep.py` sin seguir en git.
- Pendientes del relevo: Obs. 25 **se repite** en N.10 (tabla y párrafo) y en la fila de O, con el nombre falso y la identificación con §3.2. «Reina Roja»: tres usos (6263, 6351 bien; 6352 título de la Prop. 11 pegado a $B_A$). «persecución»: uno (6351, el par de K.8, bien). «lineal»: quinto objeto (bilateral $a=1$). «nunca desestabiliza», «giroscóp»: no aparecen; «imposible a $m=2$»: implícito en N.1(c). Clases nuevas: **⊢ de fila más ancho que su `.v`**; **ítem de N ya resuelto o refutado**; **abierto del cuerpo que N no lista** (constante del cruce, uniformidad en $t_f$, necesidad del margen de retardo, iterado a $m=2$, pertenencia del instrumento a la clase de la Obs. 23, recongelar).
